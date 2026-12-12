import 'package:notice_101/app/providers/notice_di_providers.dart';
import 'package:notice_101/core/errors/result.dart';
import 'package:notice_101/features/notices/domain/entities/notice_entity.dart';
import 'package:notice_101/features/notices/domain/entities/notice_filter.dart';
import 'package:notice_101/features/notices/presentation/state/notice_board_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notice_board_notifier.g.dart';

Duration? _noRetry(int retryCount, Object error) => null;

/// Manages notice loading, filtering, in-place expansion, and optimistic reads.
@Riverpod(retry: _noRetry)
class NoticeBoardNotifier extends _$NoticeBoardNotifier {
  @override
  Future<NoticeBoardState> build() async {
    final result = await ref.read(getNoticesUseCaseProvider).call();
    return switch (result) {
      Success(data: final notices) => NoticeBoardState(notices: notices),
      Err(failure: final failure) => throw failure,
    };
  }

  Future<void> refresh() async {
    final current = state.value;
    state = const AsyncLoading();
    final result = await ref.read(getNoticesUseCaseProvider).call();
    switch (result) {
      case Success(data: final notices):
        state = AsyncData(
          (current ?? NoticeBoardState(notices: notices)).copyWith(
            notices: notices,
            snackbarError: null,
          ),
        );
      case Err(failure: final failure):
        state = AsyncError(failure, StackTrace.current);
    }
  }

  void setFilter(NoticeFilter filter) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(activeFilter: filter));
  }

  Future<void> tapNotice(String id) async {
    final current = state.value;
    if (current == null) return;

    final nextExpanded = current.expandedNoticeId == id ? null : id;
    final targetIndex = current.notices.indexWhere((n) => n.id == id);
    if (targetIndex == -1) return;

    final target = current.notices[targetIndex];
    if (target.isRead || current.pendingReadIds.contains(id)) {
      state = AsyncData(current.copyWith(expandedNoticeId: nextExpanded));
      return;
    }

    await _optimisticMarkRead(current, id, nextExpanded);
  }

  Future<void> retryMarkAsRead(String id) async {
    final current = state.value;
    if (current == null || current.pendingReadIds.contains(id)) return;
    await _optimisticMarkRead(current, id, current.expandedNoticeId);
  }

  Future<void> _optimisticMarkRead(
    NoticeBoardState current,
    String id,
    String? expandedId,
  ) async {
    final updatedNotices = _setNoticeRead(current.notices, id, true);
    final pending = <String>{...current.pendingReadIds, id};
    state = AsyncData(
      current.copyWith(
        notices: updatedNotices,
        expandedNoticeId: expandedId,
        pendingReadIds: pending,
        snackbarError: null,
      ),
    );

    final result = await ref.read(markNoticeReadUseCaseProvider).call(id);
    final latest = state.value;
    if (latest == null) return;

    final nextPending = <String>{...latest.pendingReadIds}..remove(id);
    switch (result) {
      case Success():
        state = AsyncData(latest.copyWith(pendingReadIds: nextPending));
      case Err():
        state = AsyncData(
          latest.copyWith(
            notices: _setNoticeRead(latest.notices, id, false),
            pendingReadIds: nextPending,
            snackbarError: NoticeActionError.markSingleRead(noticeId: id),
          ),
        );
    }
  }

  Future<void> markAllAsRead() async {
    final current = state.value;
    if (current == null ||
        current.isMarkingAllRead ||
        current.unreadCount == 0) {
      return;
    }

    final previousNotices = current.notices;
    final optimisticNotices = previousNotices
        .map((n) => n.isRead ? n : n.copyWith(isRead: true))
        .toList();

    state = AsyncData(
      current.copyWith(
        notices: optimisticNotices,
        isMarkingAllRead: true,
        snackbarError: null,
      ),
    );

    final result = await ref.read(markAllReadUseCaseProvider).call();
    final latest = state.value;
    if (latest == null) return;

    switch (result) {
      case Success():
        state = AsyncData(latest.copyWith(isMarkingAllRead: false));
      case Err():
        final previousMap = {for (final n in previousNotices) n.id: n.isRead};
        final rolledBack = latest.notices
            .map((n) => n.copyWith(isRead: previousMap[n.id] ?? n.isRead))
            .toList();
        state = AsyncData(
          latest.copyWith(
            notices: rolledBack,
            isMarkingAllRead: false,
            snackbarError: const NoticeActionError.markAllRead(),
          ),
        );
    }
  }

  void clearSnackbarError() {
    final current = state.value;
    if (current == null || current.snackbarError == null) return;
    state = AsyncData(current.copyWith(snackbarError: null));
  }

  Future<void> resetReadState() async {
    await ref.read(noticeRepositoryProvider).resetReadState();
    await refresh();
  }

  void clearAllNoticesForEmptyStateTest() {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(notices: const []));
  }

  void armLoadFailure() {
    ref.read(debugFailureSwitchProvider).armLoadFailure();
    refresh();
  }

  void armSaveFailure() {
    ref.read(debugFailureSwitchProvider).armSaveFailure();
    final current = state.value;
    if (current == null) return;
    if (current.unreadCount == 0) {
      final restored = current.notices
          .map((n) => n.copyWith(isRead: false))
          .toList();
      state = AsyncData(current.copyWith(notices: restored));
    }
  }

  List<NoticeEntity> _setNoticeRead(
    List<NoticeEntity> list,
    String id,
    bool isRead,
  ) {
    return [
      for (final n in list)
        if (n.id == id) n.copyWith(isRead: isRead) else n,
    ];
  }
}

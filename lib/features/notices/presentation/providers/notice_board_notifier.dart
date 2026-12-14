import 'package:notice_101/app/providers/notice_di_providers.dart';
import 'package:notice_101/core/errors/result.dart';
import 'package:notice_101/features/notices/domain/entities/notice_filter.dart';
import 'package:notice_101/features/notices/presentation/state/notice_board_state.dart';
import 'package:notice_101/features/notices/presentation/state/notice_list_x.dart';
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

    await _optimisticSetRead(id, targetRead: true, expandedId: nextExpanded);
  }

  Future<void> retryMarkAsRead(String id) =>
      _optimisticSetRead(id, targetRead: true);

  Future<void> swipeToggleRead(String id) async {
    final notices = state.value?.notices;
    if (notices == null) return;
    final idx = notices.indexWhere((n) => n.id == id);
    if (idx == -1) return;
    await _optimisticSetRead(
      id,
      targetRead: !notices[idx].isRead,
      showUndo: true,
    );
  }

  Future<void> undoSwipe(NoticeSwipeFeedback feedback) =>
      _optimisticSetRead(feedback.noticeId, targetRead: !feedback.markedAsRead);

  Future<void> _optimisticSetRead(
    String id, {
    required bool targetRead,
    String? expandedId,
    bool showUndo = false,
  }) async {
    final current = state.value;
    if (current == null || current.pendingReadIds.contains(id)) return;

    state = AsyncData(
      current.copyWith(
        notices: current.notices.withReadStatus(id, targetRead),
        expandedNoticeId: expandedId ?? current.expandedNoticeId,
        pendingReadIds: {...current.pendingReadIds, id},
        snackbarError: null,
        swipeFeedback: null,
      ),
    );

    final result = targetRead
        ? await ref.read(markNoticeReadUseCaseProvider).call(id)
        : await ref.read(markNoticeUnreadUseCaseProvider).call(id);
    final latest = state.value;
    if (latest == null) return;

    final nextPending = <String>{...latest.pendingReadIds}..remove(id);
    switch (result) {
      case Success():
        state = AsyncData(
          latest.copyWith(
            pendingReadIds: nextPending,
            swipeFeedback: showUndo
                ? NoticeSwipeFeedback(noticeId: id, markedAsRead: targetRead)
                : null,
          ),
        );
      case Err():
        state = AsyncData(
          latest.copyWith(
            notices: latest.notices.withReadStatus(id, !targetRead),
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
    state = AsyncData(
      current.copyWith(
        notices: previousNotices.allMarkedRead(),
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
        state = AsyncData(
          latest.copyWith(
            notices: latest.notices.rolledBackFrom(previousNotices),
            isMarkingAllRead: false,
            snackbarError: const NoticeActionError.markAllRead(),
          ),
        );
    }
  }

  void clearSnackbarError() {
    final current = state.value;
    if (current?.snackbarError != null) {
      state = AsyncData(current!.copyWith(snackbarError: null));
    }
  }

  void clearSwipeFeedback() {
    final current = state.value;
    if (current?.swipeFeedback != null) {
      state = AsyncData(current!.copyWith(swipeFeedback: null));
    }
  }

  Future<void> resetReadState() async {
    await ref.read(noticeRepositoryProvider).resetReadState();
    await refresh();
  }

  void clearAllNoticesForEmptyStateTest() {
    final current = state.value;
    if (current != null) state = AsyncData(current.copyWith(notices: const []));
  }

  void armLoadFailure() {
    ref.read(debugFailureSwitchProvider).armLoadFailure();
    refresh();
  }

  void armSaveFailure() {
    ref.read(debugFailureSwitchProvider).armSaveFailure();
    final current = state.value;
    if (current != null && current.unreadCount == 0) {
      state = AsyncData(
        current.copyWith(notices: current.notices.allMarkedUnread()),
      );
    }
  }
}

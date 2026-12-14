import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:notice_101/features/notices/domain/entities/notice_entity.dart';
import 'package:notice_101/features/notices/domain/entities/notice_filter.dart';

part 'notice_board_state.freezed.dart';

/// Represents a one-shot save error that can be retried from a snackbar.
@freezed
sealed class NoticeActionError with _$NoticeActionError {
  const factory NoticeActionError.markSingleRead({required String noticeId}) =
      MarkSingleReadError;
  const factory NoticeActionError.markAllRead() = MarkAllReadError;
}

/// Represents a one-shot swipe feedback with an undo option.
@freezed
abstract class NoticeSwipeFeedback with _$NoticeSwipeFeedback {
  const factory NoticeSwipeFeedback({
    required String noticeId,
    required bool markedAsRead,
  }) = _NoticeSwipeFeedback;
}

/// Immutable UI state for the single-screen notice board.
@Freezed(makeCollectionsUnmodifiable: false)
abstract class NoticeBoardState with _$NoticeBoardState {
  const NoticeBoardState._();

  const factory NoticeBoardState({
    required List<NoticeEntity> notices,
    @Default(NoticeFilter.all) NoticeFilter activeFilter,
    String? expandedNoticeId,
    @Default(<String>{}) Set<String> pendingReadIds,
    @Default(false) bool isMarkingAllRead,
    NoticeActionError? snackbarError,
    NoticeSwipeFeedback? swipeFeedback,
  }) = _NoticeBoardState;

  int get unreadCount => notices.where((n) => !n.isRead).length;

  List<NoticeEntity> get filteredNotices {
    return switch (activeFilter) {
      NoticeFilter.all => notices,
      NoticeFilter.unread => notices.where((n) => !n.isRead).toList(),
      NoticeFilter.exams =>
        notices.where((n) => n.category == 'exams').toList(),
      NoticeFilter.classes =>
        notices.where((n) => n.category == 'classes').toList(),
      NoticeFilter.general =>
        notices.where((n) => n.category == 'general').toList(),
    };
  }
}

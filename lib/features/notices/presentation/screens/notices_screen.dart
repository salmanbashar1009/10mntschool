import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice_101/app/providers/app_providers.dart';
import 'package:notice_101/core/errors/failure.dart';
import 'package:notice_101/core/theme/app_colors.dart';
import 'package:notice_101/core/widgets/empty_state_view.dart';
import 'package:notice_101/features/notices/presentation/providers/notice_board_notifier.dart';
import 'package:notice_101/features/notices/presentation/state/notice_board_state.dart';
import 'package:notice_101/features/notices/presentation/widgets/notice_app_bar.dart';
import 'package:notice_101/features/notices/presentation/widgets/notice_filter_bar.dart';
import 'package:notice_101/features/notices/presentation/widgets/notice_list_view.dart';
import 'package:notice_101/features/notices/presentation/widgets/notice_skeleton_list.dart';

/// Single-screen student notice board. Never imports the data layer.
class NoticesScreen extends ConsumerWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncBoard = ref.watch(noticeBoardProvider);
    final notifier = ref.read(noticeBoardProvider.notifier);

    ref.listen<AsyncValue<NoticeBoardState>>(noticeBoardProvider, (prev, next) {
      final error = next.value?.snackbarError;
      if (error != null && prev?.value?.snackbarError != error) {
        _showRollbackSnackbar(context, notifier, error);
      }
      final feedback = next.value?.swipeFeedback;
      if (feedback != null && prev?.value?.swipeFeedback != feedback) {
        _showSwipeUndoSnackbar(context, notifier, feedback);
      }
    });

    final boardState = asyncBoard.value;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            NoticeAppBar(
              unreadCount: boardState?.unreadCount ?? 0,
              isMarkingAllRead: boardState?.isMarkingAllRead ?? false,
              onMarkAllRead: notifier.markAllAsRead,
              onToggleTheme: () => ref
                  .read(themeModeProvider.notifier)
                  .toggle(Theme.of(context).brightness),
              onArmLoadFailure: () {
                notifier.armLoadFailure();
                _showInfoSnackbar(context, 'errors.debug_load_armed'.tr());
              },
              onArmSaveFailure: () {
                notifier.armSaveFailure();
                _showInfoSnackbar(context, 'errors.debug_save_armed'.tr());
              },
              onResetReadState: notifier.resetReadState,
              onShowEmptyState: notifier.clearAllNoticesForEmptyStateTest,
            ),
            if (boardState != null && boardState.notices.isNotEmpty)
              NoticeFilterBar(
                activeFilter: boardState.activeFilter,
                unreadCount: boardState.unreadCount,
                onSelectFilter: notifier.setFilter,
              ),
            Expanded(
              child: asyncBoard.when(
                loading: () => const NoticeSkeletonList(),
                error: (error, _) => _ErrorBody(
                  failure: error is Failure ? error : const Failure.server(),
                  onRetry: notifier.refresh,
                ),
                data: (data) => NoticeListView(
                  boardState: data,
                  onRefresh: notifier.refresh,
                  onTapNotice: notifier.tapNotice,
                  onSwipeToggleRead: notifier.swipeToggleRead,
                  onAttachmentTap: (notice) {
                    final label = notice.attachmentLabel ?? '';
                    _showInfoSnackbar(
                      context,
                      'errors.attachment_info'.tr(namedArgs: {'label': label}),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showRollbackSnackbar(
    BuildContext context,
    NoticeBoardNotifier notifier,
    NoticeActionError error,
  ) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();

    final message = switch (error) {
      MarkSingleReadError() => 'errors.mark_read_failed'.tr(),
      MarkAllReadError() => 'errors.mark_all_failed'.tr(),
    };

    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        action: SnackBarAction(
          label: 'actions.retry'.tr().toUpperCase(),
          textColor: AppColors.snackbarRetry,
          onPressed: () {
            switch (error) {
              case MarkSingleReadError(:final noticeId):
                notifier.retryMarkAsRead(noticeId);
              case MarkAllReadError():
                notifier.markAllAsRead();
            }
          },
        ),
      ),
    );
    Future.microtask(() => notifier.clearSnackbarError());
  }

  void _showSwipeUndoSnackbar(
    BuildContext context,
    NoticeBoardNotifier notifier,
    NoticeSwipeFeedback feedback,
  ) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    final msg = feedback.markedAsRead
        ? 'errors.marked_read'.tr()
        : 'errors.marked_unread'.tr();
    messenger.showSnackBar(
      SnackBar(
        content: Text(msg),
        action: SnackBarAction(
          label: 'actions.undo'.tr().toUpperCase(),
          textColor: AppColors.snackbarRetry,
          onPressed: () => notifier.undoSwipe(feedback),
        ),
      ),
    );
    Future.microtask(() => notifier.clearSwipeFeedback());
  }

  void _showInfoSnackbar(BuildContext context, String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }
}

class _ErrorBody extends StatelessWidget {
  const _ErrorBody({required this.failure, required this.onRetry});
  final Failure failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isNetwork = failure is NetworkFailure;

    final icon = isNetwork
        ? Icons.wifi_off_rounded
        : Icons.warning_amber_rounded;

    return EmptyStateView(
      icon: icon,
      iconColor: AppColors.error,
      iconBackgroundColor: isDark
          ? AppColors.errorSoftDark
          : AppColors.errorSoft,
      title: 'errors.load_failed_title'.tr(),
      subtitle: 'errors.load_failed_subtitle'.tr(),
      actionLabel: 'actions.retry'.tr(),
      onAction: onRetry,
    );
  }
}

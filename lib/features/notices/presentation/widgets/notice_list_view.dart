import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/core/theme/app_colors.dart';
import 'package:notice_101/core/theme/app_spacing.dart';
import 'package:notice_101/core/widgets/empty_state_view.dart';
import 'package:notice_101/features/notices/domain/entities/notice_entity.dart';
import 'package:notice_101/features/notices/domain/entities/notice_filter.dart';
import 'package:notice_101/features/notices/presentation/state/notice_board_state.dart';
import 'package:notice_101/features/notices/presentation/widgets/notice_card.dart';

/// Scrollable notice list with pull-to-refresh and contextual empty states.
class NoticeListView extends StatelessWidget {
  const NoticeListView({
    required this.boardState,
    required this.onRefresh,
    required this.onTapNotice,
    required this.onSwipeToggleRead,
    required this.onAttachmentTap,
    super.key,
  });

  final NoticeBoardState boardState;
  final Future<void> Function() onRefresh;
  final ValueChanged<String> onTapNotice;
  final ValueChanged<String> onSwipeToggleRead;
  final ValueChanged<NoticeEntity> onAttachmentTap;

  @override
  Widget build(BuildContext context) {
    final items = boardState.filteredNotices;
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: items.isEmpty
          ? _EmptyScrollWrapper(boardState: boardState)
          : ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.xxl,
              ),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
              itemBuilder: (context, index) {
                final notice = items[index];
                return Dismissible(
                  key: ValueKey('dismiss_${notice.id}'),
                  confirmDismiss: (_) async {
                    onSwipeToggleRead(notice.id);
                    return false;
                  },
                  background: _SwipeBackground(
                    isRead: notice.isRead,
                    alignment: Alignment.centerLeft,
                  ),
                  secondaryBackground: _SwipeBackground(
                    isRead: notice.isRead,
                    alignment: Alignment.centerRight,
                  ),
                  child: NoticeCard(
                    key: ValueKey(notice.id),
                    notice: notice,
                    isExpanded: boardState.expandedNoticeId == notice.id,
                    onTap: () => onTapNotice(notice.id),
                    onAttachmentTap: notice.attachmentLabel != null
                        ? () => onAttachmentTap(notice)
                        : null,
                  ),
                );
              },
            ),
    );
  }
}

class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({required this.isRead, required this.alignment});
  final bool isRead;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final label = isRead
        ? 'actions.mark_unread'.tr()
        : 'actions.mark_read'.tr();
    final icon = isRead
        ? Icons.mark_email_unread_outlined
        : Icons.mark_email_read_outlined;
    final isLeft = alignment == Alignment.centerLeft;

    return Container(
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      decoration: BoxDecoration(
        color: colorScheme.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!isLeft) ...[
            Text(
              label,
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: colorScheme.primary),
            ),
            const SizedBox(width: AppSpacing.sm),
          ],
          Icon(icon, color: colorScheme.primary, size: 20),
          if (isLeft) ...[
            const SizedBox(width: AppSpacing.sm),
            Text(
              label,
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: colorScheme.primary),
            ),
          ],
        ],
      ),
    );
  }
}

class _EmptyScrollWrapper extends StatelessWidget {
  const _EmptyScrollWrapper({required this.boardState});
  final NoticeBoardState boardState;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final iconBg = isDark ? AppColors.darkIconBg : AppColors.lightBackground;

    final isUnreadFilter = boardState.activeFilter == NoticeFilter.unread;
    final hasAnyNotices = boardState.notices.isNotEmpty;

    final (icon, title, subtitle) = !hasAnyNotices
        ? (
            Icons.campaign_outlined,
            'empty.no_notices_title'.tr(),
            'empty.no_notices_subtitle'.tr(),
          )
        : isUnreadFilter
        ? (
            Icons.check_circle_outline,
            'empty.all_caught_up_title'.tr(),
            'empty.all_caught_up_subtitle'.tr(),
          )
        : (
            Icons.filter_list_off,
            'empty.filtered_empty_title'.tr(),
            'empty.filtered_empty_subtitle'.tr(),
          );

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: EmptyStateView(
              icon: icon,
              iconColor: theme.colorScheme.primary,
              iconBackgroundColor: iconBg,
              title: title,
              subtitle: subtitle,
            ),
          ),
        );
      },
    );
  }
}

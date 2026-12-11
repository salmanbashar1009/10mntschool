import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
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
    required this.onAttachmentTap,
    super.key,
  });

  final NoticeBoardState boardState;
  final Future<void> Function() onRefresh;
  final ValueChanged<String> onTapNotice;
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
              separatorBuilder: (_, _) =>
                  const SizedBox(height: AppSpacing.md),
              itemBuilder: (context, index) {
                final notice = items[index];
                return NoticeCard(
                  key: ValueKey(notice.id),
                  notice: notice,
                  isExpanded: boardState.expandedNoticeId == notice.id,
                  onTap: () => onTapNotice(notice.id),
                  onAttachmentTap: notice.attachmentLabel != null
                      ? () => onAttachmentTap(notice)
                      : null,
                );
              },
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

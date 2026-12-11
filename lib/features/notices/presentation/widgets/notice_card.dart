import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:notice_101/core/theme/app_colors.dart';
import 'package:notice_101/core/theme/app_spacing.dart';
import 'package:notice_101/features/notices/domain/entities/notice_entity.dart';

/// Expandable notice card with clear visual distinction between read and unread.
class NoticeCard extends StatelessWidget {
  const NoticeCard({
    required this.notice,
    required this.isExpanded,
    required this.onTap,
    this.onAttachmentTap,
    super.key,
  });

  final NoticeEntity notice;
  final bool isExpanded;
  final VoidCallback onTap;
  final VoidCallback? onAttachmentTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final langCode = context.locale.languageCode;
    final title = notice.localizedTitle(langCode);
    final body = notice.localizedBody(langCode);
    final isUnread = !notice.isRead;

    final semanticLabel = isUnread
        ? 'semantics.unread_notice'.tr(namedArgs: {'title': title})
        : 'semantics.read_notice'.tr(namedArgs: {'title': title});

    return Semantics(
      button: true,
      label: semanticLabel,
      hint: isExpanded
          ? 'semantics.collapse_hint'.tr()
          : 'semantics.expand_hint'.tr(),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 220),
        opacity: isUnread ? 1.0 : 0.72,
        child: Card(
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
            side: BorderSide(
              color: isUnread
                  ? theme.colorScheme.primary.withValues(alpha: 0.45)
                  : theme.colorScheme.outline,
              width: isUnread ? 1.3 : 1.0,
            ),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _CardHeader(
                    notice: notice,
                    title: title,
                    isUnread: isUnread,
                    isDark: isDark,
                  ),
                  AnimatedCrossFade(
                    firstChild: const SizedBox.shrink(),
                    secondChild: _ExpandedBody(
                      body: body,
                      attachmentLabel: notice.attachmentLabel,
                      onAttachmentTap: onAttachmentTap,
                    ),
                    crossFadeState: isExpanded
                        ? CrossFadeState.showSecond
                        : CrossFadeState.showFirst,
                    duration: const Duration(milliseconds: 200),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CardHeader extends StatelessWidget {
  const _CardHeader({
    required this.notice,
    required this.title,
    required this.isUnread,
    required this.isDark,
  });

  final NoticeEntity notice;
  final String title;
  final bool isUnread;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final iconBg = isDark ? AppColors.darkIconBg : AppColors.lightIconBg;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: AppSpacing.iconBoxSize,
          height: AppSpacing.iconBoxSize,
          decoration: BoxDecoration(
            color: iconBg,
            borderRadius: BorderRadius.circular(AppSpacing.iconBoxRadius),
          ),
          child: Icon(
            _categoryIcon(notice.category),
            size: 20,
            color: isUnread
                ? colorScheme.primary
                : theme.textTheme.bodySmall?.color,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: isUnread ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '${notice.publishedAt} · ${_localizedCategory(notice.category)}',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
        if (isUnread) ...[
          const SizedBox(width: AppSpacing.sm),
          Text(
            'badges.new'.tr(),
            style: theme.textTheme.labelMedium?.copyWith(
              color: colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ],
    );
  }

  IconData _categoryIcon(String category) {
    return switch (category) {
      'classes' => Icons.videocam_outlined,
      'exams' => Icons.campaign_outlined,
      _ => Icons.notifications_none_outlined,
    };
  }

  String _localizedCategory(String category) {
    return switch (category) {
      'exams' => 'categories.exams'.tr(),
      'classes' => 'categories.classes'.tr(),
      _ => 'categories.general'.tr(),
    };
  }
}

class _ExpandedBody extends StatelessWidget {
  const _ExpandedBody({
    required this.body,
    this.attachmentLabel,
    this.onAttachmentTap,
  });

  final String body;
  final String? attachmentLabel;
  final VoidCallback? onAttachmentTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Divider(height: 1, color: theme.colorScheme.outline),
          const SizedBox(height: AppSpacing.md),
          Text(body, style: theme.textTheme.bodyMedium),
          if (attachmentLabel != null) ...[
            const SizedBox(height: AppSpacing.sm),
            ActionChip(
              avatar: Icon(
                Icons.attach_file,
                size: 16,
                color: theme.colorScheme.primary,
              ),
              label: Text(attachmentLabel!),
              onPressed: onAttachmentTap,
            ),
          ],
        ],
      ),
    );
  }
}

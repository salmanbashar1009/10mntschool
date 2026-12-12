import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/core/theme/app_spacing.dart';
import 'package:notice_101/features/notices/domain/entities/notice_filter.dart';

/// Filter chips bar for All, Unread, and category filters.
class NoticeFilterBar extends StatelessWidget {
  const NoticeFilterBar({
    required this.activeFilter,
    required this.unreadCount,
    required this.onSelectFilter,
    super.key,
  });

  final NoticeFilter activeFilter;
  final int unreadCount;
  final ValueChanged<NoticeFilter> onSelectFilter;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: NoticeFilter.values.map((filter) {
            final selected = filter == activeFilter;
            final label = _labelFor(filter);
            return _FilterChipItem(
              label: label,
              selected: selected,
              onTap: () => onSelectFilter(filter),
            );
          }).toList(),
        ),
      ),
    );
  }

  String _labelFor(NoticeFilter filter) {
    return switch (filter) {
      NoticeFilter.all => 'filters.all'.tr(),
      NoticeFilter.unread =>
        unreadCount > 0
            ? '${'filters.unread'.tr()} ($unreadCount)'
            : 'filters.unread'.tr(),
      NoticeFilter.exams => 'filters.exams'.tr(),
      NoticeFilter.classes => 'filters.classes'.tr(),
      NoticeFilter.general => 'filters.general'.tr(),
    };
  }
}

class _FilterChipItem extends StatelessWidget {
  const _FilterChipItem({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.chipRadius),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: selected ? colorScheme.primary : colorScheme.surface,
          borderRadius: BorderRadius.circular(AppSpacing.chipRadius),
          border: Border.all(
            color: selected ? colorScheme.primary : colorScheme.outline,
          ),
        ),
        child: Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: selected
                ? colorScheme.onPrimary
                : theme.textTheme.bodyMedium?.color,
          ),
        ),
      ),
    );
  }
}

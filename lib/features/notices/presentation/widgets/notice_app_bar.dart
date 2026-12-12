import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/core/constants/app_constants.dart';
import 'package:notice_101/core/theme/app_spacing.dart';

/// Top header bar for Notice 101 with unread badge, mark-all-read, and controls.
class NoticeAppBar extends StatelessWidget {
  const NoticeAppBar({
    required this.unreadCount,
    required this.isMarkingAllRead,
    required this.onMarkAllRead,
    required this.onToggleTheme,
    required this.onArmLoadFailure,
    required this.onArmSaveFailure,
    required this.onResetReadState,
    required this.onShowEmptyState,
    super.key,
  });

  final int unreadCount;
  final bool isMarkingAllRead;
  final VoidCallback onMarkAllRead;
  final VoidCallback onToggleTheme;
  final VoidCallback onArmLoadFailure;
  final VoidCallback onArmSaveFailure;
  final VoidCallback onResetReadState;
  final VoidCallback onShowEmptyState;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.xs,
      ),
      child: Row(
        children: [
          Text('app.title'.tr(), style: theme.textTheme.headlineSmall),
          if (unreadCount > 0) ...[
            const SizedBox(width: AppSpacing.sm),
            Semantics(
              label: 'badges.unread_count'.tr(
                namedArgs: {'count': '$unreadCount'},
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppSpacing.chipRadius),
                ),
                child: Text(
                  '$unreadCount',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colorScheme.primary,
                  ),
                ),
              ),
            ),
          ],
          const Spacer(),
          TextButton(
            onPressed: (unreadCount > 0 && !isMarkingAllRead)
                ? onMarkAllRead
                : null,
            child: Text('actions.mark_all_read'.tr()),
          ),
          _LanguageButton(
            onPressed: () {
              final isEn = context.locale.languageCode == 'en';
              context.setLocale(
                isEn ? AppConstants.bnLocale : AppConstants.enLocale,
              );
            },
          ),
          IconButton(
            tooltip: 'actions.toggle_theme'.tr(),
            icon: Icon(
              theme.brightness == Brightness.dark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
              size: 20,
            ),
            onPressed: onToggleTheme,
          ),
          PopupMenuButton<String>(
            tooltip: 'actions.debug_menu'.tr(),
            icon: const Icon(Icons.more_vert, size: 20),
            onSelected: (value) {
              switch (value) {
                case 'theme':
                  onToggleTheme();
                case 'fail_load':
                  onArmLoadFailure();
                case 'fail_save':
                  onArmSaveFailure();
                case 'empty_state':
                  onShowEmptyState();
                case 'reset':
                  onResetReadState();
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'theme',
                child: Text('actions.toggle_theme'.tr()),
              ),
              PopupMenuItem(
                value: 'fail_load',
                child: Text('actions.fail_next_load'.tr()),
              ),
              PopupMenuItem(
                value: 'fail_save',
                child: Text('actions.fail_next_save'.tr()),
              ),
              PopupMenuItem(
                value: 'empty_state',
                child: Text('actions.show_empty_state'.tr()),
              ),
              PopupMenuItem(
                value: 'reset',
                child: Text('actions.reset_read_state'.tr()),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LanguageButton extends StatelessWidget {
  const _LanguageButton({required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(AppSpacing.chipRadius),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        child: Text(
          'actions.language'.tr(),
          style: Theme.of(context).textTheme.labelMedium
              ?.copyWith(color: Theme.of(context).colorScheme.primary),
        ),
      ),
    );
  }
}

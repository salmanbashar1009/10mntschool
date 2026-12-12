import 'package:material_ui/material_ui.dart';
import 'package:notice_101/core/theme/app_spacing.dart';

/// Expandable body section for [NoticeCard], including optional attachment chip.
class NoticeCardBody extends StatelessWidget {
  const NoticeCardBody({
    required this.body,
    this.attachmentLabel,
    this.onAttachmentTap,
    super.key,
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

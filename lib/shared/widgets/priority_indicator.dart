import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../l10n/app_localizations.dart';

enum TriagePriority { low, medium, high, unknown }

class PriorityIndicator extends StatelessWidget {
  const PriorityIndicator({super.key, required this.priority});

  final TriagePriority priority;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final (label, icon, color) = switch (priority) {
      TriagePriority.low => (
        strings.low,
        Icons.arrow_downward,
        dark ? AppColors.darkSuccess : AppColors.success,
      ),
      TriagePriority.medium => (
        strings.medium,
        Icons.horizontal_rule,
        dark ? AppColors.darkWarning : AppColors.warning,
      ),
      TriagePriority.high => (
        strings.high,
        Icons.arrow_upward,
        theme.colorScheme.error,
      ),
      TriagePriority.unknown => (
        strings.unknown,
        Icons.help_outline,
        theme.colorScheme.onSurfaceVariant,
      ),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppSpacing.small),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.medium,
          vertical: AppSpacing.small,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.small,
          children: [
            Icon(icon, color: color, size: 20),
            Flexible(
              child: Text(
                label,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

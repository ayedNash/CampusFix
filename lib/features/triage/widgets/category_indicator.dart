import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';

enum TriageCategory { electrical, plumbing, facilities, unknown }

class CategoryIndicator extends StatelessWidget {
  const CategoryIndicator({super.key, required this.category});

  final TriageCategory category;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final (label, icon, color) = switch (category) {
      TriageCategory.electrical => (
        strings.electrical,
        Icons.bolt,
        dark ? AppColors.darkWarning : AppColors.warning,
      ),
      TriageCategory.plumbing => (
        strings.plumbing,
        Icons.water_drop_outlined,
        dark ? AppColors.darkInformation : AppColors.information,
      ),
      TriageCategory.facilities => (
        strings.facilities,
        Icons.apartment_outlined,
        theme.colorScheme.primary,
      ),
      TriageCategory.unknown => (
        strings.unknown,
        Icons.help_outline,
        theme.colorScheme.onSurfaceVariant,
      ),
    };
    return Row(
      spacing: AppSpacing.small,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(AppSpacing.small),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.small),
            child: Icon(icon, color: color, size: 20),
          ),
        ),
        Expanded(child: Text(label, style: theme.textTheme.bodyLarge)),
      ],
    );
  }
}

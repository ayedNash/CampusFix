import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_card.dart';

class ReportingTips extends StatelessWidget {
  const ReportingTips({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final foreground = theme.colorScheme.onPrimaryContainer;
    return AppCard(
      color: theme.colorScheme.primaryContainer,
      showBorder: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.small,
        children: [
          Semantics(
            header: true,
            child: Text(
              strings.reportingTips,
              style: theme.textTheme.titleMedium?.copyWith(
                color: foreground,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          for (final (icon, tip) in [
            (Icons.build_outlined, strings.reportingTipEquipment),
            (Icons.visibility_outlined, strings.reportingTipDamage),
            (Icons.warning_amber_outlined, strings.reportingTipSafety),
          ])
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.small,
              children: [
                Icon(icon, size: 20, color: foreground),
                Expanded(
                  child: Text(
                    tip,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: foreground,
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

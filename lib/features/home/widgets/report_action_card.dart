import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/primary_button.dart';

class ReportActionCard extends StatelessWidget {
  const ReportActionCard({super.key, required this.onReport});

  final VoidCallback onReport;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final actionStyle = FilledButton.styleFrom(
      backgroundColor: AppColors.lightPrimarySurface,
      foregroundColor: AppColors.secondary,
    );

    return AppCard(
      color: AppColors.secondary,
      showBorder: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.standard,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.medium,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.extraSmall,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        strings.reportActionHeading,
                        style: text.headlineSmall?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ),
                    Text(
                      strings.reportActionDescription,
                      style: text.bodyMedium?.copyWith(color: Colors.white),
                    ),
                  ],
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
                ),
                child: const Padding(
                  padding: EdgeInsets.all(AppSpacing.medium),
                  child: Icon(Icons.handyman_outlined, color: Colors.white),
                ),
              ),
            ],
          ),
          FilledButtonTheme(
            data: FilledButtonThemeData(
              style:
                  FilledButtonTheme.of(context).style?.merge(actionStyle) ??
                  actionStyle,
            ),
            child: PrimaryButton(
              label: strings.reportFault,
              icon: Icons.add,
              onPressed: onReport,
            ),
          ),
        ],
      ),
    );
  }
}

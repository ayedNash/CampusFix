import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/app_card.dart';
import 'widgets/report_action_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.onReport,
    this.showPlannedWorkflow = false,
  });

  final VoidCallback onReport;
  final bool showPlannedWorkflow;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return SafeArea(
      top: false,
      bottom: false,
      child: SingleChildScrollView(
        primary: false,
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 880),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.section,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.small,
                  children: [
                    Text(
                      strings.campusMaintenance,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                    Semantics(
                      header: true,
                      child: Text(
                        strings.homeHeading,
                        style: theme.textTheme.displaySmall,
                      ),
                    ),
                    Text(
                      strings.homeDescription,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                ReportActionCard(onReport: onReport),
                const _FaultCategories(),
                _HowItWorks(showPlannedWorkflow: showPlannedWorkflow),
                AppCard(
                  color: theme.colorScheme.primaryContainer,
                  showBorder: false,
                  child: _IconText(
                    icon: Icons.info_outline,
                    iconColor: theme.colorScheme.onPrimaryContainer,
                    title: strings.importantInformation,
                    description: strings.safetyNotice,
                    textColor: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FaultCategories extends StatelessWidget {
  const _FaultCategories();

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final categories = [
      (
        Icons.electrical_services_outlined,
        isDark ? AppColors.darkWarning : AppColors.warning,
        strings.electrical,
        strings.electricalDescription,
      ),
      (
        Icons.water_drop_outlined,
        isDark ? AppColors.darkInformation : AppColors.information,
        strings.plumbing,
        strings.plumbingDescription,
      ),
      (
        Icons.apartment_outlined,
        theme.colorScheme.primary,
        strings.facilities,
        strings.facilitiesDescription,
      ),
    ];
    final minCardWidth = 220 * MediaQuery.textScalerOf(context).scale(14) / 14;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.medium,
      children: [
        _SectionHeading(strings.supportedFaultCategories),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns =
                ((constraints.maxWidth + AppSpacing.medium) /
                        (minCardWidth + AppSpacing.medium))
                    .floor()
                    .clamp(1, categories.length);
            final width =
                (constraints.maxWidth - AppSpacing.medium * (columns - 1)) /
                columns;
            return Wrap(
              spacing: AppSpacing.medium,
              runSpacing: AppSpacing.medium,
              children: [
                for (final (icon, color, title, description) in categories)
                  SizedBox(
                    width: width,
                    child: AppCard(
                      child: _IconText(
                        icon: icon,
                        iconColor: color,
                        title: title,
                        description: description,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _HowItWorks extends StatelessWidget {
  const _HowItWorks({required this.showPlannedWorkflow});

  final bool showPlannedWorkflow;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.medium,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.extraSmall,
          children: [
            _SectionHeading(strings.howItWorks),
            if (showPlannedWorkflow)
              Text(
                strings.plannedWorkflow,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
        AppCard(
          child: Column(
            spacing: AppSpacing.standard,
            children: [
              for (final (icon, title, description) in [
                (
                  Icons.edit_note,
                  strings.workflowReport,
                  strings.workflowReportDescription,
                ),
                (
                  Icons.fact_check_outlined,
                  strings.workflowReview,
                  strings.workflowReviewDescription,
                ),
                (
                  Icons.alt_route,
                  strings.workflowRoute,
                  strings.workflowRouteDescription,
                ),
              ])
                _IconText(
                  icon: icon,
                  iconColor: theme.colorScheme.primary,
                  title: title,
                  description: description,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(text, style: Theme.of(context).textTheme.titleLarge),
    );
  }
}

class _IconText extends StatelessWidget {
  const _IconText({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.description,
    this.textColor,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String description;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.medium,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(AppSpacing.small),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.small),
            child: Icon(icon, size: 22, color: iconColor),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.extraSmall,
            children: [
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              Text(
                description,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: textColor ?? theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/enums/fault_category.dart';
import '../../../models/enums/fault_priority.dart';
import '../../../models/triage_result.dart';
import '../../../services/triage_service_failure.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/priority_indicator.dart';
import '../../triage/triage_state.dart';
import '../../triage/widgets/assigned_unit_card.dart';
import '../../triage/widgets/category_indicator.dart';

class ReportAnalysisFeedback extends StatelessWidget {
  const ReportAnalysisFeedback({
    super.key,
    required this.state,
    required this.showMockAnalysis,
    required this.onCancel,
    required this.onRetry,
    required this.onOpenSettings,
  });

  final TriageState state;
  final bool showMockAnalysis;
  final VoidCallback onCancel;
  final VoidCallback? onRetry;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final children = switch (state.status) {
      TriageStatus.idle => const <Widget>[],
      TriageStatus.loading => [
        LinearProgressIndicator(semanticsLabel: strings.processingReport),
        OutlinedButton.icon(
          onPressed: onCancel,
          icon: const Icon(Icons.close),
          label: Text(strings.cancelAnalysis, textAlign: TextAlign.center),
        ),
      ],
      TriageStatus.success => _result(strings, theme, state.result!),
      TriageStatus.failure => _failure(strings, theme, state.failure!),
      TriageStatus.cancelled => [
        _heading(theme, Icons.info_outline, strings.reportAnalysisCancelled),
      ],
    };

    if (children.isEmpty) return const SizedBox.shrink();
    return Semantics(
      liveRegion: true,
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.medium,
          children: children,
        ),
      ),
    );
  }

  List<Widget> _result(
    AppLocalizations strings,
    ThemeData theme,
    TriageResult result,
  ) {
    final category = switch (result.category) {
      FaultCategory.electrical => TriageCategory.electrical,
      FaultCategory.plumbing => TriageCategory.plumbing,
      FaultCategory.facilities => TriageCategory.facilities,
      FaultCategory.unknown => TriageCategory.unknown,
    };
    final priority = switch (result.priority) {
      FaultPriority.low => TriagePriority.low,
      FaultPriority.medium => TriagePriority.medium,
      FaultPriority.high => TriagePriority.high,
      FaultPriority.unknown => TriagePriority.unknown,
    };

    return [
      _heading(
        theme,
        Icons.check_circle_outline,
        showMockAnalysis
            ? strings.mockAnalysisCompleted
            : strings.analysisComplete,
      ),
      _detail(theme, strings.category, CategoryIndicator(category: category)),
      _detail(
        theme,
        strings.priority,
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: PriorityIndicator(priority: priority),
        ),
      ),
      _detail(
        theme,
        strings.suggestedMaintenanceUnit,
        Text(AssignedUnitCard.displayName(strings, result.assignedUnit)),
      ),
      _detail(theme, strings.reportSummary, Text(result.summary)),
      _heading(
        theme,
        result.needsReview
            ? Icons.warning_amber_outlined
            : Icons.check_circle_outline,
        result.needsReview
            ? strings.manualReviewRequired
            : strings.manualReviewNotRequired,
      ),
      Text(strings.routingDisclaimer, style: theme.textTheme.bodySmall),
    ];
  }

  List<Widget> _failure(
    AppLocalizations strings,
    ThemeData theme,
    TriageServiceFailure failure,
  ) {
    final detail = switch (failure) {
      TriageServiceFailure.notConfigured =>
        showMockAnalysis
            ? strings.mockConfigFailure
            : strings.notConfiguredDescription,
      TriageServiceFailure.connection =>
        showMockAnalysis
            ? strings.mockConnectionFailure
            : strings.connectionErrorDescription,
      TriageServiceFailure.timeout => strings.requestTimedOut,
      TriageServiceFailure.authentication =>
        showMockAnalysis
            ? strings.mockAuthenticationFailure
            : strings.authenticationErrorDescription,
      TriageServiceFailure.invalidResponse =>
        strings.invalidAiResponseDescription,
      TriageServiceFailure.serviceUnavailable =>
        strings.reportServiceUnavailable,
      TriageServiceFailure.unexpected => strings.reportUnexpectedFailure,
    };
    final requiresSettings =
        !showMockAnalysis &&
        (failure == TriageServiceFailure.notConfigured ||
            failure == TriageServiceFailure.authentication);
    return [
      _heading(
        theme,
        Icons.error_outline,
        showMockAnalysis ? strings.mockAnalysisFailed : strings.analysisError,
      ),
      Text(detail),
      if (requiresSettings)
        OutlinedButton.icon(
          onPressed: onOpenSettings,
          icon: const Icon(Icons.settings_outlined),
          label: Text(strings.openSettings, textAlign: TextAlign.center),
        )
      else if (onRetry != null)
        OutlinedButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh),
          label: Text(strings.tryAgain, textAlign: TextAlign.center),
        ),
    ];
  }

  Widget _heading(ThemeData theme, IconData icon, String title) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: AppSpacing.small,
    children: [
      Icon(icon, color: theme.colorScheme.primary),
      Expanded(
        child: Semantics(
          header: true,
          child: Text(title, style: theme.textTheme.titleMedium),
        ),
      ),
    ],
  );

  Widget _detail(ThemeData theme, String label, Widget child) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: AppSpacing.extraSmall,
    children: [
      Text(label, style: theme.textTheme.labelMedium),
      child,
    ],
  );
}

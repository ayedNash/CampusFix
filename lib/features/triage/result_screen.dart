import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/priority_indicator.dart';
import 'widgets/assigned_unit_card.dart';
import 'widgets/category_indicator.dart';
import 'widgets/report_summary_card.dart';
import 'widgets/review_status_card.dart';
import 'widgets/triage_page.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({
    super.key,
    required this.location,
    required this.category,
    required this.priority,
    required this.assignedUnit,
    required this.summary,
    required this.needsReview,
    required this.onEditReport,
    required this.onNewReport,
    required this.onHome,
    this.sampleDescription,
    this.showMockAnalysis = false,
    this.showBothReportActions = false,
    this.elapsed,
  });

  final String location;
  final TriageCategory category;
  final TriagePriority priority;
  final String? assignedUnit;
  final String summary;
  final bool needsReview;
  final VoidCallback onEditReport;
  final VoidCallback onNewReport;
  final VoidCallback onHome;
  final String? sampleDescription;
  final bool showMockAnalysis;
  final bool showBothReportActions;
  final Duration? elapsed;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final duration = elapsed;
    final isLive =
        duration != null && !showMockAnalysis && sampleDescription == null;
    return TriagePage(
      title: strings.triageResult,
      children: [
        if (sampleDescription != null) const PreviewNotice(),
        if (showMockAnalysis) Text(strings.mockAnalysisCompleted),
        if (isLive) ...[
          Text(strings.aiRoutingRecommendation),
          Text(
            strings.analysisElapsed(
              NumberFormat.decimalPatternDigits(
                locale: strings.localeName,
                decimalDigits: 1,
              ).format(
                duration.inMicroseconds / Duration.microsecondsPerSecond,
              ),
            ),
          ),
        ],
        ReviewStatusCard(needsReview: needsReview),
        ResultDetailCard(
          label: strings.campusLocation,
          child: Text(location, style: theme.textTheme.bodyLarge),
        ),
        if (sampleDescription case final description?)
          ResultDetailCard(
            label: strings.faultDescription,
            child: Text(description, style: theme.textTheme.bodyLarge),
          ),
        ResultDetailCard(
          label: strings.category,
          child: CategoryIndicator(category: category),
        ),
        ResultDetailCard(
          label: strings.priority,
          child: PriorityIndicator(priority: priority),
        ),
        AssignedUnitCard(assignedUnit: assignedUnit),
        ReportSummaryCard(summary: summary),
        if (isLive && priority == TriagePriority.high)
          Text(strings.safetyNotice),
        Text(
          strings.routingDisclaimer,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        PrimaryButton(
          label: needsReview ? strings.editReport : strings.reportAnotherFault,
          icon: needsReview ? Icons.edit_outlined : Icons.add,
          onPressed: needsReview ? onEditReport : onNewReport,
        ),
        if (showBothReportActions)
          OutlinedButton.icon(
            onPressed: needsReview ? onNewReport : onEditReport,
            icon: Icon(needsReview ? Icons.add : Icons.edit_outlined),
            label: Text(
              needsReview ? strings.reportAnotherFault : strings.editReport,
              textAlign: TextAlign.center,
            ),
          ),
        OutlinedButton.icon(
          onPressed: onHome,
          icon: const Icon(Icons.home_outlined),
          label: Text(strings.backToHome, textAlign: TextAlign.center),
        ),
      ],
    );
  }
}

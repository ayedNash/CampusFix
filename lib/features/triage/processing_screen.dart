import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/app_card.dart';
import 'widgets/triage_page.dart';

class ProcessingScreen extends StatelessWidget {
  const ProcessingScreen({
    super.key,
    required this.onCancel,
    this.previewControls,
    this.showMockAnalysis = false,
  });

  final VoidCallback onCancel;
  final Widget? previewControls;
  final bool showMockAnalysis;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isPreview = previewControls != null;
    final status = isPreview
        ? strings.previewWaiting
        : strings.processingReport;
    return TriagePage(
      title: strings.analyzingReportTitle,
      children: [
        if (isPreview) const PreviewNotice(),
        if (showMockAnalysis) Text(strings.mockAnalysisMode),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.medium,
            children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(
                      AppSpacing.buttonRadius,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.medium),
                    child: Icon(
                      Icons.fact_check_outlined,
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
              ),
              Semantics(
                header: true,
                child: Text(
                  strings.analyzingReport,
                  style: theme.textTheme.headlineSmall,
                ),
              ),
              Text(
                isPreview
                    ? strings.previewProcessingDescription
                    : showMockAnalysis
                    ? strings.mockAnalysisDescription
                    : strings.processingDescription,
                style: theme.textTheme.bodyLarge,
              ),
              Semantics(
                label: status,
                liveRegion: true,
                child: ExcludeSemantics(
                  child: Column(
                    spacing: AppSpacing.small,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const LinearProgressIndicator(),
                      Text(status, style: theme.textTheme.bodyMedium),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        ?previewControls,
        OutlinedButton.icon(
          onPressed: onCancel,
          icon: const Icon(Icons.close),
          label: Text(strings.cancelAnalysis, textAlign: TextAlign.center),
        ),
      ],
    );
  }
}

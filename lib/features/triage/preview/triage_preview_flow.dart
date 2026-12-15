import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/primary_button.dart';
import '../processing_screen.dart';
import '../result_screen.dart';
import '../triage_error_screen.dart';
import 'triage_preview_data.dart';

enum TriagePreviewExit { home, settings, newReport }

class TriagePreviewFlow extends StatefulWidget {
  const TriagePreviewFlow({super.key});

  @override
  State<TriagePreviewFlow> createState() => _TriagePreviewFlowState();
}

class _TriagePreviewFlowState extends State<TriagePreviewFlow> {
  int? _selectedIndex;
  bool _showOutcome = false;
  bool _closing = false;

  void _close([TriagePreviewExit? exit]) {
    if (_closing || ModalRoute.of(context)?.isCurrent != true) return;
    _closing = true;
    Navigator.pop(context, exit);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final outcomes = previewOutcomes(strings);
    final index = _selectedIndex;

    if (_showOutcome && index != null) {
      return switch (outcomes[index]) {
        final PreviewResult result => ResultScreen(
          location: result.location,
          sampleDescription: result.description,
          category: result.category,
          priority: result.priority,
          assignedUnit: result.assignedUnit,
          summary: result.summary,
          needsReview: result.needsReview,
          onEditReport: _close,
          onNewReport: () => _close(TriagePreviewExit.newReport),
          onHome: () => _close(TriagePreviewExit.home),
        ),
        final PreviewError error => TriageErrorScreen(
          error: error.error,
          showPreviewNotice: true,
          onRetry: () => setState(() => _showOutcome = false),
          onOpenSettings: () => _close(TriagePreviewExit.settings),
          onEditReport: _close,
        ),
      };
    }

    return ProcessingScreen(
      onCancel: _close,
      previewControls: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.medium,
          children: [
            DropdownButtonFormField<int>(
              initialValue: _selectedIndex,
              decoration: InputDecoration(labelText: strings.previewOutcome),
              isExpanded: true,
              itemHeight: null,
              items: [
                for (var index = 0; index < outcomes.length; index++)
                  DropdownMenuItem(
                    value: index,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: AppSpacing.touchTarget,
                      ),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(outcomes[index].label),
                      ),
                    ),
                  ),
              ],
              onChanged: (index) => setState(() => _selectedIndex = index),
            ),
            PrimaryButton(
              label: strings.showPreviewOutcome,
              onPressed: _selectedIndex == null
                  ? null
                  : () => setState(() => _showOutcome = true),
            ),
          ],
        ),
      ),
    );
  }
}

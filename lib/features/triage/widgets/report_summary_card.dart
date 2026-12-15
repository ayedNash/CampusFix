import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import 'triage_page.dart';

class ReportSummaryCard extends StatelessWidget {
  const ReportSummaryCard({super.key, required this.summary});

  final String summary;

  @override
  Widget build(BuildContext context) {
    return ResultDetailCard(
      label: AppLocalizations.of(context)!.reportSummary,
      child: Text(summary, style: Theme.of(context).textTheme.bodyLarge),
    );
  }
}

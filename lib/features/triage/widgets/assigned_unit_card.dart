import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import 'triage_page.dart';

class AssignedUnitCard extends StatelessWidget {
  const AssignedUnitCard({super.key, required this.assignedUnit});

  final String? assignedUnit;

  static String displayName(AppLocalizations strings, String? assignedUnit) =>
      switch (assignedUnit) {
        'Electrical Maintenance' => strings.electricalMaintenance,
        'Plumbing Maintenance' => strings.plumbingMaintenance,
        'Facilities Maintenance' => strings.facilitiesMaintenance,
        null => strings.notAssigned,
        final name => name,
      };

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return ResultDetailCard(
      label: strings.suggestedMaintenanceUnit,
      child: Text(
        displayName(strings, assignedUnit),
        style: Theme.of(context).textTheme.bodyLarge,
      ),
    );
  }
}

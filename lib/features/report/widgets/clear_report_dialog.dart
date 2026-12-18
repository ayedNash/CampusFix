import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';

Future<bool?> confirmClearReport(BuildContext context) {
  final strings = AppLocalizations.of(context)!;
  return showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      scrollable: true,
      title: Text(strings.clearReportTitle),
      content: Text(strings.clearReportMessage),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(strings.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(strings.clear),
        ),
      ],
    ),
  );
}

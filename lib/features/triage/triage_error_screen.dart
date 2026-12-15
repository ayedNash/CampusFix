import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../shared/widgets/error_state.dart';
import '../../shared/widgets/primary_button.dart';
import 'widgets/triage_page.dart';

enum TriageError {
  connection,
  timeout,
  authentication,
  invalidResponse,
  notConfigured;

  String heading(AppLocalizations strings) => switch (this) {
    connection => strings.unableToConnect,
    timeout => strings.requestTimedOut,
    authentication => strings.authenticationFailed,
    invalidResponse => strings.invalidAiResponse,
    notConfigured => strings.serviceNotConfigured,
  };
}

class TriageErrorScreen extends StatelessWidget {
  const TriageErrorScreen({
    super.key,
    required this.error,
    required this.onRetry,
    required this.onOpenSettings,
    required this.onEditReport,
    this.showPreviewNotice = false,
  });

  final TriageError error;
  final VoidCallback onRetry;
  final VoidCallback onOpenSettings;
  final VoidCallback onEditReport;
  final bool showPreviewNotice;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final (icon, description) = switch (error) {
      TriageError.connection => (
        Icons.wifi_off,
        strings.connectionErrorDescription,
      ),
      TriageError.timeout => (
        Icons.timer_off_outlined,
        strings.timeoutErrorDescription,
      ),
      TriageError.authentication => (
        Icons.lock_outline,
        strings.authenticationErrorDescription,
      ),
      TriageError.invalidResponse => (
        Icons.error_outline,
        strings.invalidAiResponseDescription,
      ),
      TriageError.notConfigured => (
        Icons.settings_outlined,
        strings.notConfiguredDescription,
      ),
    };

    final retry = (strings.tryAgain, Icons.refresh, onRetry);
    final settings = (
      strings.openSettings,
      Icons.settings_outlined,
      onOpenSettings,
    );
    final edit = (strings.editReport, Icons.edit_outlined, onEditReport);
    final [primary, ...others] = switch (error) {
      TriageError.connection => [retry, settings, edit],
      TriageError.timeout || TriageError.invalidResponse => [retry, edit],
      TriageError.authentication => [settings, retry, edit],
      TriageError.notConfigured => [settings, edit],
    };
    final (label, actionIcon, action) = primary;

    return TriagePage(
      title: strings.analysisError,
      children: [
        if (showPreviewNotice) const PreviewNotice(),
        ErrorState(
          icon: icon,
          heading: error.heading(strings),
          description: description,
          detail: strings.originalReportAvailable,
        ),
        PrimaryButton(label: label, icon: actionIcon, onPressed: action),
        for (final (label, icon, action) in others)
          OutlinedButton.icon(
            onPressed: action,
            icon: Icon(icon),
            label: Text(label, textAlign: TextAlign.center),
          ),
      ],
    );
  }
}

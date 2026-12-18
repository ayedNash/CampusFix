import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../services/triage_service_failure.dart';
import '../../shared/widgets/error_state.dart';
import '../../shared/widgets/primary_button.dart';
import 'widgets/triage_page.dart';

typedef TriageError = TriageServiceFailure;

extension TriageFailureHeading on TriageServiceFailure {
  String heading(AppLocalizations strings) => switch (this) {
    TriageServiceFailure.connection => strings.unableToConnect,
    TriageServiceFailure.timeout => strings.requestTimedOut,
    TriageServiceFailure.authentication => strings.authenticationFailed,
    TriageServiceFailure.invalidResponse => strings.invalidAiResponse,
    TriageServiceFailure.notConfigured => strings.serviceNotConfigured,
    TriageServiceFailure.serviceUnavailable => strings.triageUnavailableTitle,
    TriageServiceFailure.unexpected => strings.triageUnexpectedTitle,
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
    this.showMockAnalysis = false,
  });

  final TriageServiceFailure error;
  final VoidCallback? onRetry;
  final VoidCallback onOpenSettings;
  final VoidCallback onEditReport;
  final bool showPreviewNotice;
  final bool showMockAnalysis;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final (icon, description) = switch (error) {
      TriageError.connection => (
        Icons.wifi_off,
        showMockAnalysis
            ? strings.mockConnectionFailure
            : strings.connectionErrorDescription,
      ),
      TriageError.timeout => (
        Icons.timer_off_outlined,
        strings.timeoutErrorDescription,
      ),
      TriageError.authentication => (
        Icons.lock_outline,
        showMockAnalysis
            ? strings.mockAuthenticationFailure
            : strings.authenticationErrorDescription,
      ),
      TriageError.invalidResponse => (
        Icons.error_outline,
        strings.invalidAiResponseDescription,
      ),
      TriageError.notConfigured => (
        Icons.settings_outlined,
        showMockAnalysis
            ? strings.mockConfigFailure
            : strings.notConfiguredDescription,
      ),
      TriageError.serviceUnavailable => (
        Icons.hourglass_empty,
        strings.reportServiceUnavailable,
      ),
      TriageError.unexpected => (
        Icons.error_outline,
        strings.reportUnexpectedFailure,
      ),
    };

    final retry = (strings.tryAgain, Icons.refresh, onRetry);
    final settings = (
      strings.openSettings,
      Icons.settings_outlined,
      onOpenSettings,
    );
    final edit = (strings.editReport, Icons.edit_outlined, onEditReport);
    final actions = showMockAnalysis
        ? [retry, edit]
        : switch (error) {
            TriageError.connection => [retry, settings, edit],
            TriageError.authentication => [
              settings,
              if (showPreviewNotice) retry,
              edit,
            ],
            TriageError.notConfigured => [settings, edit],
            _ => [retry, edit],
          };
    final [primary, ...others] = actions
        .where((action) => action.$3 != null)
        .toList();
    final (label, actionIcon, action) = primary;

    return TriagePage(
      title: strings.analysisError,
      children: [
        if (showPreviewNotice) const PreviewNotice(),
        if (showMockAnalysis) Text(strings.mockAnalysisFailed),
        ErrorState(
          icon: icon,
          heading: showMockAnalysis
              ? switch (error) {
                  TriageError.connection => strings.mockConnectionTitle,
                  TriageError.authentication => strings.mockAuthenticationTitle,
                  TriageError.notConfigured => strings.mockConfigTitle,
                  TriageError.invalidResponse =>
                    strings.mockInvalidResponseTitle,
                  _ => error.heading(strings),
                }
              : error.heading(strings),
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

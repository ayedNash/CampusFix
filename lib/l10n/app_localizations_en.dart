// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'CampusFix';

  @override
  String get logoLabel => 'CampusFix logo';

  @override
  String get initializing => 'Initializing CampusFix...';

  @override
  String get tagline => 'Report. Review. Route.';

  @override
  String get welcome => 'Welcome to CampusFix';

  @override
  String get home => 'Home';

  @override
  String get report => 'Report';

  @override
  String get settings => 'Settings';

  @override
  String get campusMaintenance => 'CAMPUS MAINTENANCE';

  @override
  String get homeHeading => 'A better campus starts with you.';

  @override
  String get homeDescription =>
      'Report facility issues and identify the appropriate maintenance unit.';

  @override
  String get reportActionHeading => 'Notice something broken?';

  @override
  String get reportActionDescription =>
      'Describe a campus fault to get a suggested maintenance unit.';

  @override
  String get supportedFaultCategories => 'Supported Fault Categories';

  @override
  String get electricalDescription =>
      'Lights, switches, sockets and electrical equipment.';

  @override
  String get plumbingDescription =>
      'Leaking pipes, taps, toilets and drainage issues.';

  @override
  String get facilitiesDescription =>
      'Damaged doors, furniture and building fixtures.';

  @override
  String get howItWorks => 'How It Works';

  @override
  String get plannedWorkflow => 'Planned workflow';

  @override
  String get workflowReport => 'Report';

  @override
  String get workflowReportDescription => 'Describe the location and fault.';

  @override
  String get workflowReview => 'Review';

  @override
  String get workflowReviewDescription =>
      'AI assesses the category and priority.';

  @override
  String get workflowRoute => 'Route';

  @override
  String get workflowRouteDescription => 'Identify the maintenance unit.';

  @override
  String get importantInformation => 'Important Information';

  @override
  String get safetyNotice =>
      'CampusFix provides routing suggestions. For immediate hazards, contact campus security or emergency services directly.';

  @override
  String get reportComingSoon => 'The fault report form is not yet available.';

  @override
  String get interimSettings => 'Temporary settings for this session.';

  @override
  String get reportFault => 'Report a Fault';

  @override
  String get campusLocation => 'Campus Location';

  @override
  String get faultDescription => 'Fault Description';

  @override
  String get newFaultReport => 'NEW FAULT REPORT';

  @override
  String get reportHeading => 'Tell us what happened.';

  @override
  String get reportInstructions =>
      'Provide clear details to help identify the maintenance issue.';

  @override
  String get liveAnalysisDescription =>
      'Analyze Report sends this draft to the configured AI service for classification and a routing recommendation.';

  @override
  String get reportLocationHint => 'e.g. Block A, Room 204';

  @override
  String get reportLocationHelper => 'Include the building, floor or room.';

  @override
  String get reportLocationRequired => 'Please enter the campus location.';

  @override
  String get reportDescriptionHint => 'Describe the maintenance issue...';

  @override
  String get reportDescriptionHelper => 'Provide specific details.';

  @override
  String get reportDescriptionRequired => 'Please describe the fault.';

  @override
  String reportCharacterCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count characters',
      one: '$count character',
    );
    return '$_temp0';
  }

  @override
  String get reportingTips => 'Reporting Tips';

  @override
  String get reportingTipEquipment => 'Identify the affected equipment.';

  @override
  String get reportingTipDamage => 'Describe visible damage or symptoms.';

  @override
  String get reportingTipSafety => 'Mention any immediate safety concerns.';

  @override
  String get mockAnalysisMode => 'Mock Analysis Mode';

  @override
  String get mockAnalysisDescription =>
      'Reports are analyzed using offline classification rules. The live AI service is not connected.';

  @override
  String get mockAnalysisCompleted => 'Mock analysis completed';

  @override
  String get mockAnalysisFailed => 'Mock analysis failed';

  @override
  String get mockConnectionTitle => 'Simulated connection failure';

  @override
  String get mockAuthenticationTitle => 'Simulated authentication failure';

  @override
  String get mockConfigTitle => 'Simulated configuration failure';

  @override
  String get mockInvalidResponseTitle => 'Invalid mock response';

  @override
  String get triageUnavailableTitle => 'Analysis unavailable';

  @override
  String get triageUnexpectedTitle => 'Unexpected analysis failure';

  @override
  String get mockConfigFailure =>
      'The simulation returned a configuration failure.';

  @override
  String get mockConnectionFailure =>
      'The simulation returned a connection failure.';

  @override
  String get mockAuthenticationFailure =>
      'The simulation returned an authentication failure.';

  @override
  String get reportServiceUnavailable => 'Analysis is temporarily unavailable.';

  @override
  String get reportUnexpectedFailure =>
      'An unexpected service issue prevented analysis.';

  @override
  String get reportAnalysisCancelled =>
      'Analysis cancelled. Your draft is still available.';

  @override
  String get clearReport => 'Clear Report';

  @override
  String get clearReportTitle => 'Clear this report?';

  @override
  String get clearReportMessage =>
      'Your entered location and description will be removed.';

  @override
  String get cancel => 'Cancel';

  @override
  String get clear => 'Clear';

  @override
  String get analyzeReport => 'Analyze Report';

  @override
  String get analyzingReport => 'Analyzing your report';

  @override
  String get analyzingReportTitle => 'Analyzing Report';

  @override
  String get processingDescription =>
      'The AI service is assessing the fault, priority and suggested maintenance unit. Loading the model can take extra time.';

  @override
  String get processingReport => 'Processing report...';

  @override
  String get cancelAnalysis => 'Cancel Analysis';

  @override
  String get triagePreview => 'UI Preview';

  @override
  String get triagePreviewNotice =>
      'This preview uses predefined samples separately from your report.';

  @override
  String get previewWaiting => 'Waiting for a sample outcome';

  @override
  String get previewProcessingDescription =>
      'This screen previews how analysis will identify the fault category, priority and maintenance unit.';

  @override
  String get openTriagePreview => 'Open UI Preview';

  @override
  String get previewOutcome => 'Sample outcome';

  @override
  String get showPreviewOutcome => 'Show Sample Outcome';

  @override
  String get suggestedMaintenanceUnit => 'Suggested Maintenance Unit';

  @override
  String get electricalMaintenance => 'Electrical Maintenance';

  @override
  String get plumbingMaintenance => 'Plumbing Maintenance';

  @override
  String get facilitiesMaintenance => 'Facilities Maintenance';

  @override
  String get notAssigned => 'Not Assigned';

  @override
  String get manualReviewNotRequired => 'Manual Review Not Required';

  @override
  String get manualReviewExplanation =>
      'Additional information may be needed before routing this report.';

  @override
  String get editReport => 'Edit Report';

  @override
  String get routingDisclaimer =>
      'Routing suggestion only. No maintenance ticket has been submitted.';

  @override
  String get aiRoutingRecommendation => 'AI-generated routing recommendation';

  @override
  String analysisElapsed(String seconds) {
    return 'Analysis time: $seconds s';
  }

  @override
  String get analysisError => 'Analysis Error';

  @override
  String get unableToConnect => 'Unable to Connect';

  @override
  String get connectionErrorDescription =>
      'The CampusFix AI service could not be reached. Check your network connection and service settings.';

  @override
  String get requestTimedOut => 'Request Timed Out';

  @override
  String get timeoutErrorDescription =>
      'The service took too long to respond. Please try again.';

  @override
  String get authenticationErrorDescription =>
      'The service could not authenticate your request. Check the API token in Settings.';

  @override
  String get invalidAiResponse => 'Invalid AI Response';

  @override
  String get invalidAiResponseDescription =>
      'The returned result could not be validated. No classification has been displayed.';

  @override
  String get serviceNotConfigured => 'Service Not Configured';

  @override
  String get notConfiguredDescription =>
      'Save a valid service URL, API token and model in Settings. Debug builds accept HTTP or HTTPS. Profile and release builds require HTTPS.';

  @override
  String get originalReportAvailable =>
      'Your original report is still available to edit.';

  @override
  String get openSettings => 'Open Settings';

  @override
  String get previewElectricalHigh => 'Electrical · High';

  @override
  String get previewElectricalLocation => 'Block A, ground-floor corridor';

  @override
  String get previewElectricalDescription =>
      'Smoke is coming from the electrical panel beside the stairwell.';

  @override
  String get previewElectricalSummary =>
      'Smoke reported at the electrical panel beside the stairwell.';

  @override
  String get previewPlumbingMedium => 'Plumbing · Medium';

  @override
  String get previewPlumbingLocation => 'Block B, second-floor washroom';

  @override
  String get previewPlumbingDescription =>
      'Water is pooling under the sink. The pipe below it is dripping.';

  @override
  String get previewPlumbingSummary =>
      'A pipe is dripping beneath the washroom sink and water is pooling below it.';

  @override
  String get previewFacilitiesLow => 'Facilities · Low';

  @override
  String get previewFacilitiesLocation => 'Library, study room 3';

  @override
  String get previewFacilitiesDescription =>
      'A cupboard door in the study room has a loose hinge.';

  @override
  String get previewFacilitiesSummary =>
      'A study room cupboard door has a loose hinge.';

  @override
  String get previewUnknown => 'Unknown category and priority';

  @override
  String get previewUnknownLocation => 'Block C, east entrance';

  @override
  String get previewUnknownDescription =>
      'There is a problem near the east entrance. I did not see what broke.';

  @override
  String get previewUnknownSummary =>
      'A problem was reported near the east entrance. The affected equipment and symptoms were not specified.';

  @override
  String get previewUnknownPriority => 'Electrical · Unknown priority';

  @override
  String get previewUnknownPriorityLocation => 'Science block, stair landing';

  @override
  String get previewUnknownPriorityDescription =>
      'One light on the stair landing flickers. I could not check the other lights.';

  @override
  String get previewUnknownPrioritySummary =>
      'One stair landing light flickers. The condition of the other lights is unknown.';

  @override
  String get previewKnownReview => 'Facilities · Low · Manual review';

  @override
  String get previewKnownReviewLocation => 'Cafeteria, north seating area';

  @override
  String get previewKnownReviewDescription =>
      'One unoccupied chair has a loose backrest. I did not note its table number.';

  @override
  String get previewKnownReviewSummary =>
      'An unoccupied chair has a loose backrest. Its table number was not reported.';

  @override
  String get analysisComplete => 'Analysis Complete';

  @override
  String get triageResult => 'Triage Result';

  @override
  String get category => 'Category';

  @override
  String get priority => 'Priority';

  @override
  String get assignedUnit => 'Assigned Unit';

  @override
  String get reportSummary => 'Report Summary';

  @override
  String get manualReviewRequired => 'Manual Review Required';

  @override
  String get reportAnotherFault => 'Report Another Fault';

  @override
  String get backToHome => 'Back to Home';

  @override
  String get tryAgain => 'Try Again';

  @override
  String get connectionFailed => 'Connection Failed';

  @override
  String get requestTimeout => 'Request Timeout';

  @override
  String get authenticationFailed => 'Authentication Failed';

  @override
  String get invalidResponse => 'Invalid Response';

  @override
  String get language => 'Language';

  @override
  String get appearance => 'Appearance';

  @override
  String get system => 'System';

  @override
  String get light => 'Light';

  @override
  String get dark => 'Dark';

  @override
  String get saveSettings => 'Save Settings';

  @override
  String get preferencesAutoSave =>
      'Language and appearance are saved automatically.';

  @override
  String get preferencesSaved => 'Preferences saved.';

  @override
  String get preferencesSaveFailed =>
      'Unable to save preferences. Your changes apply for this session only.';

  @override
  String get preferencesLoadFailed =>
      'Saved preferences could not be loaded. Default settings will be used.';

  @override
  String get preferencesReset => 'Default preferences restored.';

  @override
  String get preferencesResetFailed =>
      'Defaults apply for this session. Saved preferences could not be reset.';

  @override
  String get settingsIntroduction =>
      'Manage your service connection and application preferences.';

  @override
  String get serviceConfiguration => 'Service Configuration';

  @override
  String get serviceBaseUrl => 'Service Base URL';

  @override
  String get serviceBaseUrlExample => 'https://campusfix.example';

  @override
  String get serviceBaseUrlHelper =>
      'Enter the base URL provided by your service host.';

  @override
  String get serviceBaseUrlRequired => 'Enter a service base URL.';

  @override
  String get serviceBaseUrlInvalid => 'Enter a valid HTTP or HTTPS base URL.';

  @override
  String get serviceBaseUrlEndpoint =>
      'Enter the base URL without /api/chat/completions.';

  @override
  String get httpServiceWarning =>
      'HTTP does not encrypt credentials or report data.';

  @override
  String get apiToken => 'API Token';

  @override
  String get apiTokenHelper => 'Enter the API token issued for this service.';

  @override
  String get apiTokenRequired => 'Enter an API token.';

  @override
  String get apiTokenInvalid =>
      'Use a token without internal spaces or control characters.';

  @override
  String get showApiToken => 'Show API token';

  @override
  String get hideApiToken => 'Hide API token';

  @override
  String get modelIdentifier => 'Model Identifier';

  @override
  String get modelIdentifierExample => 'campusfix-triage';

  @override
  String get modelIdentifierHelper =>
      'Use the exact model ID provided by your service host.';

  @override
  String get modelIdentifierRequired => 'Enter a model identifier.';

  @override
  String get serviceConfigurationSaved =>
      'Configuration saved. API token stored securely. Connection has not been tested.';

  @override
  String get serviceConfigurationSaving => 'Saving configuration…';

  @override
  String get serviceConfigurationRestoreFailed =>
      'Saved service configuration could not be restored. Check the settings and save again, or reset Settings.';

  @override
  String get serviceConfigurationSaveFailed =>
      'Configuration could not be saved. Check the settings and try again.';

  @override
  String get serviceConfigurationRecoveryRequired =>
      'Saved service configuration could not be recovered. Reset Settings or enter the configuration again.';

  @override
  String get serviceConfigurationResetFailed =>
      'Service configuration could not be fully removed. Retry Reset Settings.';

  @override
  String get serviceResetting => 'Resetting Settings…';

  @override
  String get confirmServiceDestinationTitle => 'Reuse the API token?';

  @override
  String confirmServiceDestinationMessage(String destination) {
    return 'The service address changed to $destination. Reuse the saved API token for this address, or cancel and enter a different token.';
  }

  @override
  String get confirmServiceDestination => 'Reuse Token';

  @override
  String get serviceDestinationConfirmationRequired =>
      'Confirm token reuse for the new service address or enter a different token.';

  @override
  String get connectionStatus => 'Connection Status';

  @override
  String get notConfigured => 'Not Configured';

  @override
  String get configuredNotTested => 'Configured — Not Tested';

  @override
  String get unsavedServiceChanges => 'You have unsaved configuration changes.';

  @override
  String get testConnection => 'Test Connection';

  @override
  String get testConnectionUnavailable =>
      'Test Connection is currently unavailable. You can analyze reports with a valid saved configuration.';

  @override
  String get languagePreferenceHelper =>
      'Choose the language used throughout CampusFix.';

  @override
  String get appearancePreferenceHelper =>
      'Choose a theme or follow your device settings.';

  @override
  String get systemAppearance => 'System';

  @override
  String get lightAppearance => 'Light';

  @override
  String get darkAppearance => 'Dark';

  @override
  String get aboutCampusFix => 'About CampusFix';

  @override
  String applicationVersion(String version, String buildNumber) {
    return 'Version $version ($buildNumber)';
  }

  @override
  String get campusFixCourse => 'ITT632 Mobile Computing';

  @override
  String get campusFixProject => 'Campus Fault Report Triage';

  @override
  String get aboutCampusFixDescription =>
      'CampusFix classifies campus faults and suggests a maintenance unit.';

  @override
  String get campusFixDevelopmentPreview => 'Development preview';

  @override
  String get resetSettings => 'Reset Settings';

  @override
  String get resetSettingsTitle => 'Reset settings?';

  @override
  String get resetSettingsMessage =>
      'This will remove the saved service address, model and API token, and restore the default language and appearance.';

  @override
  String get reset => 'Reset';

  @override
  String get electrical => 'Electrical';

  @override
  String get plumbing => 'Plumbing';

  @override
  String get facilities => 'Facilities';

  @override
  String get unknown => 'Unknown';

  @override
  String get low => 'Low';

  @override
  String get medium => 'Medium';

  @override
  String get high => 'High';

  @override
  String get success => 'Success';

  @override
  String get warning => 'Warning';

  @override
  String get error => 'Error';

  @override
  String get information => 'Information';

  @override
  String get previewTitle => 'Temporary UI foundation preview';

  @override
  String get english => 'English';

  @override
  String get malay => 'Bahasa Melayu';

  @override
  String get sampleInputs => 'Sample inputs';

  @override
  String get locationHint => 'Example: Block A, Level 2';

  @override
  String get faultHint => 'Example: The hallway light flickers.';

  @override
  String get locationRequired => 'Enter a campus location.';

  @override
  String get faultRequired => 'Enter a fault description.';

  @override
  String get validateSample => 'Validate Sample';

  @override
  String get previewSuccess => 'Component test passed. No AI request was sent.';

  @override
  String get statusIndicators => 'Status indicators';
}

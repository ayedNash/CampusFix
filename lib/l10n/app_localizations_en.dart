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
      'Submit a fault report for AI-assisted triage.';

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
  String get reportValidated => 'Report Validated';

  @override
  String get reportValidatedMessage =>
      'Your report is ready for analysis. No AI request has been sent.';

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

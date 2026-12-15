import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ms.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ms'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'CampusFix'**
  String get appName;

  /// No description provided for @logoLabel.
  ///
  /// In en, this message translates to:
  /// **'CampusFix logo'**
  String get logoLabel;

  /// No description provided for @initializing.
  ///
  /// In en, this message translates to:
  /// **'Initializing CampusFix...'**
  String get initializing;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Report. Review. Route.'**
  String get tagline;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome to CampusFix'**
  String get welcome;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @report.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get report;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @campusMaintenance.
  ///
  /// In en, this message translates to:
  /// **'CAMPUS MAINTENANCE'**
  String get campusMaintenance;

  /// No description provided for @homeHeading.
  ///
  /// In en, this message translates to:
  /// **'A better campus starts with you.'**
  String get homeHeading;

  /// No description provided for @homeDescription.
  ///
  /// In en, this message translates to:
  /// **'Report facility issues and identify the appropriate maintenance unit.'**
  String get homeDescription;

  /// No description provided for @reportActionHeading.
  ///
  /// In en, this message translates to:
  /// **'Notice something broken?'**
  String get reportActionHeading;

  /// No description provided for @reportActionDescription.
  ///
  /// In en, this message translates to:
  /// **'Submit a fault report for AI-assisted triage.'**
  String get reportActionDescription;

  /// No description provided for @supportedFaultCategories.
  ///
  /// In en, this message translates to:
  /// **'Supported Fault Categories'**
  String get supportedFaultCategories;

  /// No description provided for @electricalDescription.
  ///
  /// In en, this message translates to:
  /// **'Lights, switches, sockets and electrical equipment.'**
  String get electricalDescription;

  /// No description provided for @plumbingDescription.
  ///
  /// In en, this message translates to:
  /// **'Leaking pipes, taps, toilets and drainage issues.'**
  String get plumbingDescription;

  /// No description provided for @facilitiesDescription.
  ///
  /// In en, this message translates to:
  /// **'Damaged doors, furniture and building fixtures.'**
  String get facilitiesDescription;

  /// No description provided for @howItWorks.
  ///
  /// In en, this message translates to:
  /// **'How It Works'**
  String get howItWorks;

  /// No description provided for @plannedWorkflow.
  ///
  /// In en, this message translates to:
  /// **'Planned workflow'**
  String get plannedWorkflow;

  /// No description provided for @workflowReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get workflowReport;

  /// No description provided for @workflowReportDescription.
  ///
  /// In en, this message translates to:
  /// **'Describe the location and fault.'**
  String get workflowReportDescription;

  /// No description provided for @workflowReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get workflowReview;

  /// No description provided for @workflowReviewDescription.
  ///
  /// In en, this message translates to:
  /// **'AI assesses the category and priority.'**
  String get workflowReviewDescription;

  /// No description provided for @workflowRoute.
  ///
  /// In en, this message translates to:
  /// **'Route'**
  String get workflowRoute;

  /// No description provided for @workflowRouteDescription.
  ///
  /// In en, this message translates to:
  /// **'Identify the maintenance unit.'**
  String get workflowRouteDescription;

  /// No description provided for @importantInformation.
  ///
  /// In en, this message translates to:
  /// **'Important Information'**
  String get importantInformation;

  /// No description provided for @safetyNotice.
  ///
  /// In en, this message translates to:
  /// **'CampusFix provides routing suggestions. For immediate hazards, contact campus security or emergency services directly.'**
  String get safetyNotice;

  /// No description provided for @reportComingSoon.
  ///
  /// In en, this message translates to:
  /// **'The fault report form is not yet available.'**
  String get reportComingSoon;

  /// No description provided for @interimSettings.
  ///
  /// In en, this message translates to:
  /// **'Temporary settings for this session.'**
  String get interimSettings;

  /// No description provided for @reportFault.
  ///
  /// In en, this message translates to:
  /// **'Report a Fault'**
  String get reportFault;

  /// No description provided for @campusLocation.
  ///
  /// In en, this message translates to:
  /// **'Campus Location'**
  String get campusLocation;

  /// No description provided for @faultDescription.
  ///
  /// In en, this message translates to:
  /// **'Fault Description'**
  String get faultDescription;

  /// No description provided for @newFaultReport.
  ///
  /// In en, this message translates to:
  /// **'NEW FAULT REPORT'**
  String get newFaultReport;

  /// No description provided for @reportHeading.
  ///
  /// In en, this message translates to:
  /// **'Tell us what happened.'**
  String get reportHeading;

  /// No description provided for @reportInstructions.
  ///
  /// In en, this message translates to:
  /// **'Provide clear details to help identify the maintenance issue.'**
  String get reportInstructions;

  /// No description provided for @reportLocationHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Block A, Room 204'**
  String get reportLocationHint;

  /// No description provided for @reportLocationHelper.
  ///
  /// In en, this message translates to:
  /// **'Include the building, floor or room.'**
  String get reportLocationHelper;

  /// No description provided for @reportLocationRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter the campus location.'**
  String get reportLocationRequired;

  /// No description provided for @reportDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Describe the maintenance issue...'**
  String get reportDescriptionHint;

  /// No description provided for @reportDescriptionHelper.
  ///
  /// In en, this message translates to:
  /// **'Provide specific details.'**
  String get reportDescriptionHelper;

  /// No description provided for @reportDescriptionRequired.
  ///
  /// In en, this message translates to:
  /// **'Please describe the fault.'**
  String get reportDescriptionRequired;

  /// Number of user-perceived characters in the draft description
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} character} other{{count} characters}}'**
  String reportCharacterCount(int count);

  /// No description provided for @reportingTips.
  ///
  /// In en, this message translates to:
  /// **'Reporting Tips'**
  String get reportingTips;

  /// No description provided for @reportingTipEquipment.
  ///
  /// In en, this message translates to:
  /// **'Identify the affected equipment.'**
  String get reportingTipEquipment;

  /// No description provided for @reportingTipDamage.
  ///
  /// In en, this message translates to:
  /// **'Describe visible damage or symptoms.'**
  String get reportingTipDamage;

  /// No description provided for @reportingTipSafety.
  ///
  /// In en, this message translates to:
  /// **'Mention any immediate safety concerns.'**
  String get reportingTipSafety;

  /// No description provided for @reportValidated.
  ///
  /// In en, this message translates to:
  /// **'Report Validated'**
  String get reportValidated;

  /// No description provided for @reportValidatedMessage.
  ///
  /// In en, this message translates to:
  /// **'Your report is ready for analysis. No AI request has been sent.'**
  String get reportValidatedMessage;

  /// No description provided for @clearReport.
  ///
  /// In en, this message translates to:
  /// **'Clear Report'**
  String get clearReport;

  /// No description provided for @clearReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear this report?'**
  String get clearReportTitle;

  /// No description provided for @clearReportMessage.
  ///
  /// In en, this message translates to:
  /// **'Your entered location and description will be removed.'**
  String get clearReportMessage;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @analyzeReport.
  ///
  /// In en, this message translates to:
  /// **'Analyze Report'**
  String get analyzeReport;

  /// No description provided for @analyzingReport.
  ///
  /// In en, this message translates to:
  /// **'Analyzing your report'**
  String get analyzingReport;

  /// No description provided for @analysisComplete.
  ///
  /// In en, this message translates to:
  /// **'Analysis Complete'**
  String get analysisComplete;

  /// No description provided for @triageResult.
  ///
  /// In en, this message translates to:
  /// **'Triage Result'**
  String get triageResult;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @priority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get priority;

  /// No description provided for @assignedUnit.
  ///
  /// In en, this message translates to:
  /// **'Assigned Unit'**
  String get assignedUnit;

  /// No description provided for @reportSummary.
  ///
  /// In en, this message translates to:
  /// **'Report Summary'**
  String get reportSummary;

  /// No description provided for @manualReviewRequired.
  ///
  /// In en, this message translates to:
  /// **'Manual Review Required'**
  String get manualReviewRequired;

  /// No description provided for @reportAnotherFault.
  ///
  /// In en, this message translates to:
  /// **'Report Another Fault'**
  String get reportAnotherFault;

  /// No description provided for @backToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get backToHome;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// No description provided for @connectionFailed.
  ///
  /// In en, this message translates to:
  /// **'Connection Failed'**
  String get connectionFailed;

  /// No description provided for @requestTimeout.
  ///
  /// In en, this message translates to:
  /// **'Request Timeout'**
  String get requestTimeout;

  /// No description provided for @authenticationFailed.
  ///
  /// In en, this message translates to:
  /// **'Authentication Failed'**
  String get authenticationFailed;

  /// No description provided for @invalidResponse.
  ///
  /// In en, this message translates to:
  /// **'Invalid Response'**
  String get invalidResponse;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get system;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// No description provided for @saveSettings.
  ///
  /// In en, this message translates to:
  /// **'Save Settings'**
  String get saveSettings;

  /// No description provided for @electrical.
  ///
  /// In en, this message translates to:
  /// **'Electrical'**
  String get electrical;

  /// No description provided for @plumbing.
  ///
  /// In en, this message translates to:
  /// **'Plumbing'**
  String get plumbing;

  /// No description provided for @facilities.
  ///
  /// In en, this message translates to:
  /// **'Facilities'**
  String get facilities;

  /// No description provided for @unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknown;

  /// No description provided for @low.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get low;

  /// No description provided for @medium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get medium;

  /// No description provided for @high.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get high;

  /// No description provided for @success.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get success;

  /// No description provided for @warning.
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get warning;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @information.
  ///
  /// In en, this message translates to:
  /// **'Information'**
  String get information;

  /// No description provided for @previewTitle.
  ///
  /// In en, this message translates to:
  /// **'Temporary UI foundation preview'**
  String get previewTitle;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @malay.
  ///
  /// In en, this message translates to:
  /// **'Bahasa Melayu'**
  String get malay;

  /// No description provided for @sampleInputs.
  ///
  /// In en, this message translates to:
  /// **'Sample inputs'**
  String get sampleInputs;

  /// No description provided for @locationHint.
  ///
  /// In en, this message translates to:
  /// **'Example: Block A, Level 2'**
  String get locationHint;

  /// No description provided for @faultHint.
  ///
  /// In en, this message translates to:
  /// **'Example: The hallway light flickers.'**
  String get faultHint;

  /// No description provided for @locationRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a campus location.'**
  String get locationRequired;

  /// No description provided for @faultRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a fault description.'**
  String get faultRequired;

  /// No description provided for @validateSample.
  ///
  /// In en, this message translates to:
  /// **'Validate Sample'**
  String get validateSample;

  /// No description provided for @previewSuccess.
  ///
  /// In en, this message translates to:
  /// **'Component test passed. No AI request was sent.'**
  String get previewSuccess;

  /// No description provided for @statusIndicators.
  ///
  /// In en, this message translates to:
  /// **'Status indicators'**
  String get statusIndicators;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ms'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ms':
      return AppLocalizationsMs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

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
  /// **'Describe a campus fault to get a suggested maintenance unit.'**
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

  /// No description provided for @liveAnalysisDescription.
  ///
  /// In en, this message translates to:
  /// **'Analyze Report sends this draft to the configured AI service for classification and a routing recommendation.'**
  String get liveAnalysisDescription;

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

  /// No description provided for @mockAnalysisMode.
  ///
  /// In en, this message translates to:
  /// **'Mock Analysis Mode'**
  String get mockAnalysisMode;

  /// No description provided for @mockAnalysisDescription.
  ///
  /// In en, this message translates to:
  /// **'Reports are analyzed using offline classification rules. The live AI service is not connected.'**
  String get mockAnalysisDescription;

  /// No description provided for @mockAnalysisCompleted.
  ///
  /// In en, this message translates to:
  /// **'Mock analysis completed'**
  String get mockAnalysisCompleted;

  /// No description provided for @mockAnalysisFailed.
  ///
  /// In en, this message translates to:
  /// **'Mock analysis failed'**
  String get mockAnalysisFailed;

  /// No description provided for @mockConnectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Simulated connection failure'**
  String get mockConnectionTitle;

  /// No description provided for @mockAuthenticationTitle.
  ///
  /// In en, this message translates to:
  /// **'Simulated authentication failure'**
  String get mockAuthenticationTitle;

  /// No description provided for @mockConfigTitle.
  ///
  /// In en, this message translates to:
  /// **'Simulated configuration failure'**
  String get mockConfigTitle;

  /// No description provided for @mockInvalidResponseTitle.
  ///
  /// In en, this message translates to:
  /// **'Invalid mock response'**
  String get mockInvalidResponseTitle;

  /// No description provided for @triageUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Analysis unavailable'**
  String get triageUnavailableTitle;

  /// No description provided for @triageUnexpectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Unexpected analysis failure'**
  String get triageUnexpectedTitle;

  /// No description provided for @mockConfigFailure.
  ///
  /// In en, this message translates to:
  /// **'The simulation returned a configuration failure.'**
  String get mockConfigFailure;

  /// No description provided for @mockConnectionFailure.
  ///
  /// In en, this message translates to:
  /// **'The simulation returned a connection failure.'**
  String get mockConnectionFailure;

  /// No description provided for @mockAuthenticationFailure.
  ///
  /// In en, this message translates to:
  /// **'The simulation returned an authentication failure.'**
  String get mockAuthenticationFailure;

  /// No description provided for @reportServiceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Analysis is temporarily unavailable.'**
  String get reportServiceUnavailable;

  /// No description provided for @reportUnexpectedFailure.
  ///
  /// In en, this message translates to:
  /// **'An unexpected service issue prevented analysis.'**
  String get reportUnexpectedFailure;

  /// No description provided for @reportAnalysisCancelled.
  ///
  /// In en, this message translates to:
  /// **'Analysis cancelled. Your draft is still available.'**
  String get reportAnalysisCancelled;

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

  /// No description provided for @analyzingReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Analyzing Report'**
  String get analyzingReportTitle;

  /// No description provided for @processingDescription.
  ///
  /// In en, this message translates to:
  /// **'The AI service is assessing the fault, priority and suggested maintenance unit. Loading the model can take extra time.'**
  String get processingDescription;

  /// No description provided for @processingReport.
  ///
  /// In en, this message translates to:
  /// **'Processing report...'**
  String get processingReport;

  /// No description provided for @cancelAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Cancel Analysis'**
  String get cancelAnalysis;

  /// No description provided for @triagePreview.
  ///
  /// In en, this message translates to:
  /// **'UI Preview'**
  String get triagePreview;

  /// No description provided for @triagePreviewNotice.
  ///
  /// In en, this message translates to:
  /// **'This preview uses predefined samples separately from your report.'**
  String get triagePreviewNotice;

  /// No description provided for @previewWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for a sample outcome'**
  String get previewWaiting;

  /// No description provided for @previewProcessingDescription.
  ///
  /// In en, this message translates to:
  /// **'This screen previews how analysis will identify the fault category, priority and maintenance unit.'**
  String get previewProcessingDescription;

  /// No description provided for @openTriagePreview.
  ///
  /// In en, this message translates to:
  /// **'Open UI Preview'**
  String get openTriagePreview;

  /// No description provided for @previewOutcome.
  ///
  /// In en, this message translates to:
  /// **'Sample outcome'**
  String get previewOutcome;

  /// No description provided for @showPreviewOutcome.
  ///
  /// In en, this message translates to:
  /// **'Show Sample Outcome'**
  String get showPreviewOutcome;

  /// No description provided for @suggestedMaintenanceUnit.
  ///
  /// In en, this message translates to:
  /// **'Suggested Maintenance Unit'**
  String get suggestedMaintenanceUnit;

  /// No description provided for @electricalMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Electrical Maintenance'**
  String get electricalMaintenance;

  /// No description provided for @plumbingMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Plumbing Maintenance'**
  String get plumbingMaintenance;

  /// No description provided for @facilitiesMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Facilities Maintenance'**
  String get facilitiesMaintenance;

  /// No description provided for @notAssigned.
  ///
  /// In en, this message translates to:
  /// **'Not Assigned'**
  String get notAssigned;

  /// No description provided for @manualReviewNotRequired.
  ///
  /// In en, this message translates to:
  /// **'Manual Review Not Required'**
  String get manualReviewNotRequired;

  /// No description provided for @manualReviewExplanation.
  ///
  /// In en, this message translates to:
  /// **'Additional information may be needed before routing this report.'**
  String get manualReviewExplanation;

  /// No description provided for @editReport.
  ///
  /// In en, this message translates to:
  /// **'Edit Report'**
  String get editReport;

  /// No description provided for @routingDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Routing suggestion only. No maintenance ticket has been submitted.'**
  String get routingDisclaimer;

  /// No description provided for @aiRoutingRecommendation.
  ///
  /// In en, this message translates to:
  /// **'AI-generated routing recommendation'**
  String get aiRoutingRecommendation;

  /// No description provided for @analysisElapsed.
  ///
  /// In en, this message translates to:
  /// **'Analysis time: {seconds} s'**
  String analysisElapsed(String seconds);

  /// No description provided for @analysisError.
  ///
  /// In en, this message translates to:
  /// **'Analysis Error'**
  String get analysisError;

  /// No description provided for @unableToConnect.
  ///
  /// In en, this message translates to:
  /// **'Unable to Connect'**
  String get unableToConnect;

  /// No description provided for @connectionErrorDescription.
  ///
  /// In en, this message translates to:
  /// **'The CampusFix AI service could not be reached. Check your network connection and service settings.'**
  String get connectionErrorDescription;

  /// No description provided for @requestTimedOut.
  ///
  /// In en, this message translates to:
  /// **'Request Timed Out'**
  String get requestTimedOut;

  /// No description provided for @timeoutErrorDescription.
  ///
  /// In en, this message translates to:
  /// **'The service took too long to respond. Please try again.'**
  String get timeoutErrorDescription;

  /// No description provided for @authenticationErrorDescription.
  ///
  /// In en, this message translates to:
  /// **'The service could not authenticate your request. Check the API token in Settings.'**
  String get authenticationErrorDescription;

  /// No description provided for @invalidAiResponse.
  ///
  /// In en, this message translates to:
  /// **'Invalid AI Response'**
  String get invalidAiResponse;

  /// No description provided for @invalidAiResponseDescription.
  ///
  /// In en, this message translates to:
  /// **'The returned result could not be validated. No classification has been displayed.'**
  String get invalidAiResponseDescription;

  /// No description provided for @serviceNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Service Not Configured'**
  String get serviceNotConfigured;

  /// No description provided for @notConfiguredDescription.
  ///
  /// In en, this message translates to:
  /// **'Save a valid service URL, API token and model in Settings. Debug builds accept HTTP or HTTPS. Profile and release builds require HTTPS.'**
  String get notConfiguredDescription;

  /// No description provided for @originalReportAvailable.
  ///
  /// In en, this message translates to:
  /// **'Your original report is still available to edit.'**
  String get originalReportAvailable;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get openSettings;

  /// No description provided for @previewElectricalHigh.
  ///
  /// In en, this message translates to:
  /// **'Electrical · High'**
  String get previewElectricalHigh;

  /// No description provided for @previewElectricalLocation.
  ///
  /// In en, this message translates to:
  /// **'Block A, ground-floor corridor'**
  String get previewElectricalLocation;

  /// No description provided for @previewElectricalDescription.
  ///
  /// In en, this message translates to:
  /// **'Smoke is coming from the electrical panel beside the stairwell.'**
  String get previewElectricalDescription;

  /// No description provided for @previewElectricalSummary.
  ///
  /// In en, this message translates to:
  /// **'Smoke reported at the electrical panel beside the stairwell.'**
  String get previewElectricalSummary;

  /// No description provided for @previewPlumbingMedium.
  ///
  /// In en, this message translates to:
  /// **'Plumbing · Medium'**
  String get previewPlumbingMedium;

  /// No description provided for @previewPlumbingLocation.
  ///
  /// In en, this message translates to:
  /// **'Block B, second-floor washroom'**
  String get previewPlumbingLocation;

  /// No description provided for @previewPlumbingDescription.
  ///
  /// In en, this message translates to:
  /// **'Water is pooling under the sink. The pipe below it is dripping.'**
  String get previewPlumbingDescription;

  /// No description provided for @previewPlumbingSummary.
  ///
  /// In en, this message translates to:
  /// **'A pipe is dripping beneath the washroom sink and water is pooling below it.'**
  String get previewPlumbingSummary;

  /// No description provided for @previewFacilitiesLow.
  ///
  /// In en, this message translates to:
  /// **'Facilities · Low'**
  String get previewFacilitiesLow;

  /// No description provided for @previewFacilitiesLocation.
  ///
  /// In en, this message translates to:
  /// **'Library, study room 3'**
  String get previewFacilitiesLocation;

  /// No description provided for @previewFacilitiesDescription.
  ///
  /// In en, this message translates to:
  /// **'A cupboard door in the study room has a loose hinge.'**
  String get previewFacilitiesDescription;

  /// No description provided for @previewFacilitiesSummary.
  ///
  /// In en, this message translates to:
  /// **'A study room cupboard door has a loose hinge.'**
  String get previewFacilitiesSummary;

  /// No description provided for @previewUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown category and priority'**
  String get previewUnknown;

  /// No description provided for @previewUnknownLocation.
  ///
  /// In en, this message translates to:
  /// **'Block C, east entrance'**
  String get previewUnknownLocation;

  /// No description provided for @previewUnknownDescription.
  ///
  /// In en, this message translates to:
  /// **'There is a problem near the east entrance. I did not see what broke.'**
  String get previewUnknownDescription;

  /// No description provided for @previewUnknownSummary.
  ///
  /// In en, this message translates to:
  /// **'A problem was reported near the east entrance. The affected equipment and symptoms were not specified.'**
  String get previewUnknownSummary;

  /// No description provided for @previewUnknownPriority.
  ///
  /// In en, this message translates to:
  /// **'Electrical · Unknown priority'**
  String get previewUnknownPriority;

  /// No description provided for @previewUnknownPriorityLocation.
  ///
  /// In en, this message translates to:
  /// **'Science block, stair landing'**
  String get previewUnknownPriorityLocation;

  /// No description provided for @previewUnknownPriorityDescription.
  ///
  /// In en, this message translates to:
  /// **'One light on the stair landing flickers. I could not check the other lights.'**
  String get previewUnknownPriorityDescription;

  /// No description provided for @previewUnknownPrioritySummary.
  ///
  /// In en, this message translates to:
  /// **'One stair landing light flickers. The condition of the other lights is unknown.'**
  String get previewUnknownPrioritySummary;

  /// No description provided for @previewKnownReview.
  ///
  /// In en, this message translates to:
  /// **'Facilities · Low · Manual review'**
  String get previewKnownReview;

  /// No description provided for @previewKnownReviewLocation.
  ///
  /// In en, this message translates to:
  /// **'Cafeteria, north seating area'**
  String get previewKnownReviewLocation;

  /// No description provided for @previewKnownReviewDescription.
  ///
  /// In en, this message translates to:
  /// **'One unoccupied chair has a loose backrest. I did not note its table number.'**
  String get previewKnownReviewDescription;

  /// No description provided for @previewKnownReviewSummary.
  ///
  /// In en, this message translates to:
  /// **'An unoccupied chair has a loose backrest. Its table number was not reported.'**
  String get previewKnownReviewSummary;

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

  /// No description provided for @preferencesAutoSave.
  ///
  /// In en, this message translates to:
  /// **'Language and appearance are saved automatically.'**
  String get preferencesAutoSave;

  /// No description provided for @preferencesSaved.
  ///
  /// In en, this message translates to:
  /// **'Preferences saved.'**
  String get preferencesSaved;

  /// No description provided for @preferencesSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to save preferences. Your changes apply for this session only.'**
  String get preferencesSaveFailed;

  /// No description provided for @preferencesLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Saved preferences could not be loaded. Default settings will be used.'**
  String get preferencesLoadFailed;

  /// No description provided for @preferencesReset.
  ///
  /// In en, this message translates to:
  /// **'Default preferences restored.'**
  String get preferencesReset;

  /// No description provided for @preferencesResetFailed.
  ///
  /// In en, this message translates to:
  /// **'Defaults apply for this session. Saved preferences could not be reset.'**
  String get preferencesResetFailed;

  /// No description provided for @settingsIntroduction.
  ///
  /// In en, this message translates to:
  /// **'Manage your service connection and application preferences.'**
  String get settingsIntroduction;

  /// No description provided for @serviceConfiguration.
  ///
  /// In en, this message translates to:
  /// **'Service Configuration'**
  String get serviceConfiguration;

  /// No description provided for @serviceBaseUrl.
  ///
  /// In en, this message translates to:
  /// **'Service Base URL'**
  String get serviceBaseUrl;

  /// No description provided for @serviceBaseUrlExample.
  ///
  /// In en, this message translates to:
  /// **'https://campusfix.example'**
  String get serviceBaseUrlExample;

  /// No description provided for @serviceBaseUrlHelper.
  ///
  /// In en, this message translates to:
  /// **'Enter the base URL provided by your service host.'**
  String get serviceBaseUrlHelper;

  /// No description provided for @serviceBaseUrlRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a service base URL.'**
  String get serviceBaseUrlRequired;

  /// No description provided for @serviceBaseUrlInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid HTTP or HTTPS base URL.'**
  String get serviceBaseUrlInvalid;

  /// No description provided for @serviceBaseUrlEndpoint.
  ///
  /// In en, this message translates to:
  /// **'Enter the base URL without /api/chat/completions.'**
  String get serviceBaseUrlEndpoint;

  /// No description provided for @httpServiceWarning.
  ///
  /// In en, this message translates to:
  /// **'HTTP does not encrypt credentials or report data.'**
  String get httpServiceWarning;

  /// No description provided for @apiToken.
  ///
  /// In en, this message translates to:
  /// **'API Token'**
  String get apiToken;

  /// No description provided for @apiTokenHelper.
  ///
  /// In en, this message translates to:
  /// **'Enter the API token issued for this service.'**
  String get apiTokenHelper;

  /// No description provided for @apiTokenRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter an API token.'**
  String get apiTokenRequired;

  /// No description provided for @apiTokenInvalid.
  ///
  /// In en, this message translates to:
  /// **'Use a token without internal spaces or control characters.'**
  String get apiTokenInvalid;

  /// No description provided for @showApiToken.
  ///
  /// In en, this message translates to:
  /// **'Show API token'**
  String get showApiToken;

  /// No description provided for @hideApiToken.
  ///
  /// In en, this message translates to:
  /// **'Hide API token'**
  String get hideApiToken;

  /// No description provided for @modelIdentifier.
  ///
  /// In en, this message translates to:
  /// **'Model Identifier'**
  String get modelIdentifier;

  /// No description provided for @modelIdentifierExample.
  ///
  /// In en, this message translates to:
  /// **'campusfix-triage'**
  String get modelIdentifierExample;

  /// No description provided for @modelIdentifierHelper.
  ///
  /// In en, this message translates to:
  /// **'Use the exact model ID provided by your service host.'**
  String get modelIdentifierHelper;

  /// No description provided for @modelIdentifierRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a model identifier.'**
  String get modelIdentifierRequired;

  /// No description provided for @serviceConfigurationSaved.
  ///
  /// In en, this message translates to:
  /// **'Configuration saved. API token stored securely. Connection has not been tested.'**
  String get serviceConfigurationSaved;

  /// No description provided for @serviceConfigurationSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving configuration…'**
  String get serviceConfigurationSaving;

  /// No description provided for @serviceConfigurationRestoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Saved service configuration could not be restored. Check the settings and save again, or reset Settings.'**
  String get serviceConfigurationRestoreFailed;

  /// No description provided for @serviceConfigurationSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Configuration could not be saved. Check the settings and try again.'**
  String get serviceConfigurationSaveFailed;

  /// No description provided for @serviceConfigurationRecoveryRequired.
  ///
  /// In en, this message translates to:
  /// **'Saved service configuration could not be recovered. Reset Settings or enter the configuration again.'**
  String get serviceConfigurationRecoveryRequired;

  /// No description provided for @serviceConfigurationResetFailed.
  ///
  /// In en, this message translates to:
  /// **'Service configuration could not be fully removed. Retry Reset Settings.'**
  String get serviceConfigurationResetFailed;

  /// No description provided for @serviceResetting.
  ///
  /// In en, this message translates to:
  /// **'Resetting Settings…'**
  String get serviceResetting;

  /// No description provided for @confirmServiceDestinationTitle.
  ///
  /// In en, this message translates to:
  /// **'Reuse the API token?'**
  String get confirmServiceDestinationTitle;

  /// No description provided for @confirmServiceDestinationMessage.
  ///
  /// In en, this message translates to:
  /// **'The service address changed to {destination}. Reuse the saved API token for this address, or cancel and enter a different token.'**
  String confirmServiceDestinationMessage(String destination);

  /// No description provided for @confirmServiceDestination.
  ///
  /// In en, this message translates to:
  /// **'Reuse Token'**
  String get confirmServiceDestination;

  /// No description provided for @serviceDestinationConfirmationRequired.
  ///
  /// In en, this message translates to:
  /// **'Confirm token reuse for the new service address or enter a different token.'**
  String get serviceDestinationConfirmationRequired;

  /// No description provided for @connectionStatus.
  ///
  /// In en, this message translates to:
  /// **'Connection Status'**
  String get connectionStatus;

  /// No description provided for @notConfigured.
  ///
  /// In en, this message translates to:
  /// **'Not Configured'**
  String get notConfigured;

  /// No description provided for @configuredNotTested.
  ///
  /// In en, this message translates to:
  /// **'Configured — Not Tested'**
  String get configuredNotTested;

  /// No description provided for @unsavedServiceChanges.
  ///
  /// In en, this message translates to:
  /// **'You have unsaved configuration changes.'**
  String get unsavedServiceChanges;

  /// No description provided for @testConnection.
  ///
  /// In en, this message translates to:
  /// **'Test Connection'**
  String get testConnection;

  /// No description provided for @testConnectionUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Test Connection is currently unavailable. You can analyze reports with a valid saved configuration.'**
  String get testConnectionUnavailable;

  /// No description provided for @languagePreferenceHelper.
  ///
  /// In en, this message translates to:
  /// **'Choose the language used throughout CampusFix.'**
  String get languagePreferenceHelper;

  /// No description provided for @appearancePreferenceHelper.
  ///
  /// In en, this message translates to:
  /// **'Choose a theme or follow your device settings.'**
  String get appearancePreferenceHelper;

  /// No description provided for @systemAppearance.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get systemAppearance;

  /// No description provided for @lightAppearance.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get lightAppearance;

  /// No description provided for @darkAppearance.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get darkAppearance;

  /// No description provided for @aboutCampusFix.
  ///
  /// In en, this message translates to:
  /// **'About CampusFix'**
  String get aboutCampusFix;

  /// No description provided for @applicationVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version} ({buildNumber})'**
  String applicationVersion(String version, String buildNumber);

  /// No description provided for @campusFixCourse.
  ///
  /// In en, this message translates to:
  /// **'ITT632 Mobile Computing'**
  String get campusFixCourse;

  /// No description provided for @campusFixProject.
  ///
  /// In en, this message translates to:
  /// **'Campus Fault Report Triage'**
  String get campusFixProject;

  /// No description provided for @aboutCampusFixDescription.
  ///
  /// In en, this message translates to:
  /// **'CampusFix classifies campus faults and suggests a maintenance unit.'**
  String get aboutCampusFixDescription;

  /// No description provided for @campusFixDevelopmentPreview.
  ///
  /// In en, this message translates to:
  /// **'Development preview'**
  String get campusFixDevelopmentPreview;

  /// No description provided for @resetSettings.
  ///
  /// In en, this message translates to:
  /// **'Reset Settings'**
  String get resetSettings;

  /// No description provided for @resetSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset settings?'**
  String get resetSettingsTitle;

  /// No description provided for @resetSettingsMessage.
  ///
  /// In en, this message translates to:
  /// **'This will remove the saved service address, model and API token, and restore the default language and appearance.'**
  String get resetSettingsMessage;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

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

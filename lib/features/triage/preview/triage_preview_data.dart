import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/priority_indicator.dart';
import '../triage_error_screen.dart';
import '../widgets/category_indicator.dart';

sealed class PreviewOutcome {
  const PreviewOutcome(this.label);

  final String label;
}

final class PreviewResult extends PreviewOutcome {
  const PreviewResult({
    required String label,
    required this.location,
    required this.description,
    required this.category,
    required this.priority,
    required this.assignedUnit,
    required this.summary,
    required this.needsReview,
  }) : super(label);

  final String location;
  final String description;
  final TriageCategory category;
  final TriagePriority priority;
  final String? assignedUnit;
  final String summary;
  final bool needsReview;
}

final class PreviewError extends PreviewOutcome {
  const PreviewError(super.label, this.error);

  final TriageError error;
}

/// Fixed sample data for reviewing the UI. This function receives no user draft.
List<PreviewOutcome> previewOutcomes(AppLocalizations strings) => [
  PreviewResult(
    label: strings.previewElectricalHigh,
    location: strings.previewElectricalLocation,
    description: strings.previewElectricalDescription,
    category: TriageCategory.electrical,
    priority: TriagePriority.high,
    assignedUnit: 'Electrical Maintenance',
    summary: strings.previewElectricalSummary,
    needsReview: false,
  ),
  PreviewResult(
    label: strings.previewPlumbingMedium,
    location: strings.previewPlumbingLocation,
    description: strings.previewPlumbingDescription,
    category: TriageCategory.plumbing,
    priority: TriagePriority.medium,
    assignedUnit: 'Plumbing Maintenance',
    summary: strings.previewPlumbingSummary,
    needsReview: false,
  ),
  PreviewResult(
    label: strings.previewFacilitiesLow,
    location: strings.previewFacilitiesLocation,
    description: strings.previewFacilitiesDescription,
    category: TriageCategory.facilities,
    priority: TriagePriority.low,
    assignedUnit: 'Facilities Maintenance',
    summary: strings.previewFacilitiesSummary,
    needsReview: false,
  ),
  PreviewResult(
    label: strings.previewUnknown,
    location: strings.previewUnknownLocation,
    description: strings.previewUnknownDescription,
    category: TriageCategory.unknown,
    priority: TriagePriority.unknown,
    assignedUnit: null,
    summary: strings.previewUnknownSummary,
    needsReview: true,
  ),
  PreviewResult(
    label: strings.previewUnknownPriority,
    location: strings.previewUnknownPriorityLocation,
    description: strings.previewUnknownPriorityDescription,
    category: TriageCategory.electrical,
    priority: TriagePriority.unknown,
    assignedUnit: 'Electrical Maintenance',
    summary: strings.previewUnknownPrioritySummary,
    needsReview: true,
  ),
  PreviewResult(
    label: strings.previewKnownReview,
    location: strings.previewKnownReviewLocation,
    description: strings.previewKnownReviewDescription,
    category: TriageCategory.facilities,
    priority: TriagePriority.low,
    assignedUnit: 'Facilities Maintenance',
    summary: strings.previewKnownReviewSummary,
    needsReview: true,
  ),
  for (final error in const [
    TriageError.connection,
    TriageError.timeout,
    TriageError.authentication,
    TriageError.invalidResponse,
    TriageError.notConfigured,
  ])
    PreviewError(error.heading(strings), error),
];

import 'enums/fault_category.dart';
import 'enums/fault_priority.dart';

/// Typed triage output. Service response validation belongs at the boundary.
final class TriageResult {
  const TriageResult({
    required this.category,
    required this.priority,
    required this.assignedUnit,
    required this.summary,
    required this.needsReview,
  });

  final FaultCategory category;
  final FaultPriority priority;
  final String? assignedUnit;
  final String summary;
  final bool needsReview;
}

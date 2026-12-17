import '../enums/fault_category.dart';
import '../enums/fault_priority.dart';
import '../triage_result.dart';
import 'maintenance_routing_table.dart';
import 'triage_contract_violation.dart';

/// Checks the structural rules for a typed triage result.
abstract final class TriageContract {
  /// Returns all violations in assignment, category review, priority review,
  /// then summary order. Checking summary grounding requires the source report.
  static List<TriageContractViolation> validate(TriageResult result) {
    final unknownCategory = result.category == FaultCategory.unknown;

    return List.unmodifiable([
      if (!MaintenanceRoutingTable.isValidAssignment(
        result.category,
        result.assignedUnit,
      ))
        unknownCategory
            ? TriageContractViolation.unknownCategoryRequiresNullUnit
            : TriageContractViolation.incorrectAssignedUnit,
      if (!result.needsReview && unknownCategory)
        TriageContractViolation.unknownCategoryRequiresReview,
      if (!result.needsReview && result.priority == FaultPriority.unknown)
        TriageContractViolation.unknownPriorityRequiresReview,
      if (result.summary.trim().isEmpty) TriageContractViolation.emptySummary,
    ]);
  }

  static bool isValid(TriageResult result) => validate(result).isEmpty;
}

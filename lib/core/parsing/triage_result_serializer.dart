import 'dart:convert';

import '../../models/contracts/triage_contract.dart';
import '../../models/triage_result.dart';
import 'triage_parse_exception.dart';
import 'triage_parse_failure.dart';

/// Encodes the same validated response schema consumed by the parser.
abstract final class TriageResultSerializer {
  static String encode(TriageResult result) {
    final violations = TriageContract.validate(result);
    if (violations.isNotEmpty) {
      throw TriageParseException(
        TriageParseFailure.contractViolation,
        violations: violations,
      );
    }

    return jsonEncode({
      TriageJsonField.category.key: result.category.name,
      TriageJsonField.priority.key: result.priority.name,
      TriageJsonField.assignedUnit.key: result.assignedUnit,
      TriageJsonField.summary.key: result.summary,
      TriageJsonField.needsReview.key: result.needsReview,
    });
  }
}

import '../../models/contracts/triage_contract_violation.dart';
import 'triage_parse_failure.dart';

/// A structured response failure that carries only trusted identifiers.
final class TriageParseException implements Exception {
  TriageParseException(
    this.failure, {
    this.field,
    Iterable<TriageContractViolation> violations = const [],
  }) : violations = List.unmodifiable(violations);

  final TriageParseFailure failure;
  final TriageJsonField? field;
  final List<TriageContractViolation> violations;

  @override
  String toString() {
    final field = this.field;
    final details = [
      failure.name,
      if (field != null) field.key,
      ...violations.map((violation) => violation.name),
    ];
    return 'TriageParseException(${details.join(', ')})';
  }
}

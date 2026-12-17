import 'dart:convert';

import '../../models/contracts/triage_contract.dart';
import '../../models/enums/fault_category.dart';
import '../../models/enums/fault_priority.dart';
import '../../models/triage_result.dart';
import 'triage_parse_exception.dart';
import 'triage_parse_failure.dart';

/// Parses one model-generated JSON object into a structurally valid result.
abstract final class TriageResponseParser {
  static TriageResult parse(String rawJson) {
    if (rawJson.trim().isEmpty) {
      throw TriageParseException(TriageParseFailure.emptyResponse);
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(rawJson);
    } on FormatException {
      throw TriageParseException(TriageParseFailure.malformedJson);
    }

    if (decoded is! Map<String, Object?>) {
      throw TriageParseException(TriageParseFailure.invalidRootType);
    }

    for (final field in TriageJsonField.values) {
      if (!decoded.containsKey(field.key)) {
        throw TriageParseException(
          TriageParseFailure.missingField,
          field: field,
        );
      }
    }
    if (decoded.length != TriageJsonField.values.length) {
      throw TriageParseException(TriageParseFailure.unexpectedField);
    }

    final category = _read<String>(decoded, TriageJsonField.category);
    final priority = _read<String>(decoded, TriageJsonField.priority);
    final assignedUnit = _read<String?>(decoded, TriageJsonField.assignedUnit);
    final summary = _read<String>(decoded, TriageJsonField.summary);
    final needsReview = _read<bool>(decoded, TriageJsonField.needsReview);

    final result = TriageResult(
      category: _readEnum(
        category,
        FaultCategory.values,
        TriageJsonField.category,
        TriageParseFailure.unsupportedCategory,
      ),
      priority: _readEnum(
        priority,
        FaultPriority.values,
        TriageJsonField.priority,
        TriageParseFailure.unsupportedPriority,
      ),
      assignedUnit: assignedUnit,
      summary: summary,
      needsReview: needsReview,
    );

    final violations = TriageContract.validate(result);
    if (violations.isNotEmpty) {
      throw TriageParseException(
        TriageParseFailure.contractViolation,
        violations: violations,
      );
    }
    return result;
  }

  static T _read<T>(Map<String, Object?> fields, TriageJsonField field) {
    final value = fields[field.key];
    if (value is T) return value;

    throw TriageParseException(
      TriageParseFailure.invalidFieldType,
      field: field,
    );
  }

  static T _readEnum<T extends Enum>(
    String name,
    List<T> values,
    TriageJsonField field,
    TriageParseFailure failure,
  ) {
    for (final value in values) {
      if (value.name == name) return value;
    }
    throw TriageParseException(failure, field: field);
  }
}

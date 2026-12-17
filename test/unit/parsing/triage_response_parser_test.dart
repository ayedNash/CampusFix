import 'dart:convert';

import 'package:campus_fix/core/parsing/triage_parse_exception.dart';
import 'package:campus_fix/core/parsing/triage_parse_failure.dart';
import 'package:campus_fix/core/parsing/triage_response_parser.dart';
import 'package:campus_fix/models/contracts/triage_contract_violation.dart';
import 'package:campus_fix/models/enums/fault_category.dart';
import 'package:campus_fix/models/enums/fault_priority.dart';
import 'package:flutter_test/flutter_test.dart';

const _valid = <String, Object?>{
  'category': 'electrical',
  'priority': 'high',
  'assigned_unit': 'Electrical Maintenance',
  'summary': 'A burning smell was reported near an electrical switch.',
  'needs_review': false,
};

void main() {
  const examples = [
    (
      FaultCategory.electrical,
      FaultPriority.high,
      'Electrical Maintenance',
      'A burning smell was reported near an electrical switch.',
      false,
    ),
    (
      FaultCategory.plumbing,
      FaultPriority.unknown,
      'Plumbing Maintenance',
      'Paip air dilaporkan pecah di Bilik 201 Cengal 1.',
      true,
    ),
    (
      FaultCategory.unknown,
      FaultPriority.unknown,
      null,
      'Insufficient information to determine the fault type or urgency.',
      true,
    ),
    (
      FaultCategory.facilities,
      FaultPriority.low,
      'Facilities Maintenance',
      'Minor damage to chair upholstery was reported.',
      true,
    ),
    (
      FaultCategory.unknown,
      FaultPriority.medium,
      null,
      '  Ada "bunyi" near Café.\r\nCheck aras 2.  ',
      true,
    ),
  ];
  for (final (category, priority, unit, summary, review) in examples) {
    test(
      'accepts ${category.name}/${priority.name} and preserves every field',
      () {
        final raw = jsonEncode({
          'summary': summary,
          'assigned_unit': unit,
          'needs_review': review,
          'priority': priority.name,
          'category': category.name,
        });
        final result = TriageResponseParser.parse(' \t\r\n$raw\n ');
        expect(result.category, category);
        expect(result.priority, priority);
        expect(result.assignedUnit, unit);
        expect(result.summary, summary);
        expect(result.needsReview, review);
      },
    );
  }

  final validJson = jsonEncode(_valid);
  final rawCases = [
    ('empty', '', TriageParseFailure.emptyResponse),
    ('blank', ' \r\n\t', TriageParseFailure.emptyResponse),
    ('malformed', '{"summary":}', TriageParseFailure.malformedJson),
    ('array', '[]', TriageParseFailure.invalidRootType),
    ('null', 'null', TriageParseFailure.invalidRootType),
    ('number', '1', TriageParseFailure.invalidRootType),
    ('boolean', 'true', TriageParseFailure.invalidRootType),
    ('string', '"text"', TriageParseFailure.invalidRootType),
    (
      'double-encoded',
      jsonEncode(validJson),
      TriageParseFailure.invalidRootType,
    ),
    (
      'Markdown fence',
      '```json\n$validJson\n```',
      TriageParseFailure.malformedJson,
    ),
    ('preface', 'Response: $validJson', TriageParseFailure.malformedJson),
    ('epilogue', '$validJson done', TriageParseFailure.malformedJson),
    (
      'concatenated objects',
      '$validJson$validJson',
      TriageParseFailure.malformedJson,
    ),
  ];
  for (final (name, raw, failure) in rawCases) {
    test('rejects $name', () => _expectFailure(raw, failure));
  }

  for (final field in TriageJsonField.values) {
    test('requires ${field.key}, including for an unknown result', () {
      final response = {
        ..._valid,
        'category': 'unknown',
        'assigned_unit': null,
        'needs_review': true,
      }..remove(field.key);
      _expectFailure(
        jsonEncode(response),
        TriageParseFailure.missingField,
        field: field,
      );
    });
  }

  const typeCases = <TriageJsonField, List<Object?>>{
    TriageJsonField.category: [null, 1],
    TriageJsonField.priority: [null, 1],
    TriageJsonField.assignedUnit: [1, {}, []],
    TriageJsonField.summary: [null, 1],
    TriageJsonField.needsReview: [null, 'true', 1],
  };
  for (final MapEntry(key: field, value: values) in typeCases.entries) {
    for (final value in values) {
      test('rejects ${jsonEncode(value)} for ${field.key}', () {
        _expectFailure(
          jsonEncode({..._valid, field.key: value}),
          TriageParseFailure.invalidFieldType,
          field: field,
        );
      });
    }
  }

  const enumCases = [
    (
      TriageJsonField.category,
      TriageParseFailure.unsupportedCategory,
      ['mechanical', 'ELECTRICAL', ' electrical', 'electrical ', 'Elektrik'],
    ),
    (
      TriageJsonField.priority,
      TriageParseFailure.unsupportedPriority,
      ['urgent', 'HIGH', ' high', 'high ', 'Tinggi'],
    ),
  ];
  for (final (field, failure, values) in enumCases) {
    for (final value in values) {
      test('rejects noncanonical ${field.key} "$value"', () {
        _expectFailure(
          jsonEncode({..._valid, field.key: value}),
          failure,
          field: field,
        );
      });
    }
  }

  const contractCases =
      <(String, Map<String, Object?>, List<TriageContractViolation>)>[
        (
          'wrong unit',
          {'assigned_unit': 'Plumbing Maintenance'},
          [TriageContractViolation.incorrectAssignedUnit],
        ),
        (
          'null known assignment',
          {'assigned_unit': null},
          [TriageContractViolation.incorrectAssignedUnit],
        ),
        (
          'non-null unknown assignment',
          {'category': 'unknown', 'needs_review': true},
          [TriageContractViolation.unknownCategoryRequiresNullUnit],
        ),
        (
          'empty unknown assignment',
          {'category': 'unknown', 'assigned_unit': '', 'needs_review': true},
          [TriageContractViolation.unknownCategoryRequiresNullUnit],
        ),
        (
          'string null',
          {
            'category': 'unknown',
            'assigned_unit': 'null',
            'needs_review': true,
          },
          [TriageContractViolation.unknownCategoryRequiresNullUnit],
        ),
        (
          'localized unit',
          {'assigned_unit': 'Penyelenggaraan Elektrik'},
          [TriageContractViolation.incorrectAssignedUnit],
        ),
        (
          'unknown category without review',
          {'category': 'unknown', 'assigned_unit': null},
          [TriageContractViolation.unknownCategoryRequiresReview],
        ),
        (
          'unknown priority without review',
          {'priority': 'unknown'},
          [TriageContractViolation.unknownPriorityRequiresReview],
        ),
        (
          'empty summary',
          {'summary': ''},
          [TriageContractViolation.emptySummary],
        ),
        (
          'blank summary',
          {'summary': ' \t\n'},
          [TriageContractViolation.emptySummary],
        ),
        (
          'multiple violations',
          {'category': 'unknown', 'priority': 'unknown', 'summary': ' '},
          [
            TriageContractViolation.unknownCategoryRequiresNullUnit,
            TriageContractViolation.unknownCategoryRequiresReview,
            TriageContractViolation.unknownPriorityRequiresReview,
            TriageContractViolation.emptySummary,
          ],
        ),
      ];
  for (final (name, changes, violations) in contractCases) {
    test('rejects $name with typed contract violations', () {
      _expectFailure(
        jsonEncode({..._valid, ...changes}),
        TriageParseFailure.contractViolation,
        violations: violations,
      );
    });
  }

  test('uses deterministic validation order', () {
    _expectFailure(
      '{"extra": true}',
      TriageParseFailure.missingField,
      field: TriageJsonField.category,
    );
    _expectFailure(
      jsonEncode({..._valid, 'summary': 3, 'extra': true}),
      TriageParseFailure.unexpectedField,
    );
    _expectFailure(
      jsonEncode({..._valid, 'summary': 3, 'category': 2}),
      TriageParseFailure.invalidFieldType,
      field: TriageJsonField.category,
    );
    _expectFailure(
      jsonEncode({..._valid, 'category': 'unsupported', 'needs_review': 3}),
      TriageParseFailure.invalidFieldType,
      field: TriageJsonField.needsReview,
    );
    _expectFailure(
      jsonEncode({..._valid, 'category': 'unsupported', 'priority': 'urgent'}),
      TriageParseFailure.unsupportedCategory,
      field: TriageJsonField.category,
    );
  });

  test('diagnostics omit raw response and untrusted fields and values', () {
    const marker = 'DUMMY_SENSITIVE_MARKER';
    final cases = {
      '{"summary": "$marker"': 'TriageParseException(malformedJson)',
      jsonEncode({..._valid, marker: marker}):
          'TriageParseException(unexpectedField)',
      jsonEncode({..._valid, 'category': marker}):
          'TriageParseException(unsupportedCategory, category)',
      jsonEncode({..._valid, 'assigned_unit': marker, 'summary': marker}):
          'TriageParseException(contractViolation, incorrectAssignedUnit)',
    };
    for (final MapEntry(key: raw, value: diagnostic) in cases.entries) {
      expect(
        () => TriageResponseParser.parse(raw),
        throwsA(
          isA<TriageParseException>().having(
            (error) => error.toString(),
            'diagnostic',
            diagnostic,
          ),
        ),
      );
    }
  });
}

void _expectFailure(
  String raw,
  TriageParseFailure failure, {
  TriageJsonField? field,
  List<TriageContractViolation> violations = const [],
}) {
  expect(
    () => TriageResponseParser.parse(raw),
    throwsA(
      isA<TriageParseException>()
          .having((error) => error.failure, 'failure', failure)
          .having((error) => error.field, 'field', field)
          .having((error) => error.violations, 'violations', violations),
    ),
  );
}

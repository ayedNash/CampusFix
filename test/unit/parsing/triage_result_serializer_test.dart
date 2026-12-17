import 'dart:convert';

import 'package:campus_fix/core/parsing/triage_parse_exception.dart';
import 'package:campus_fix/core/parsing/triage_parse_failure.dart';
import 'package:campus_fix/core/parsing/triage_response_parser.dart';
import 'package:campus_fix/core/parsing/triage_result_serializer.dart';
import 'package:campus_fix/models/contracts/maintenance_routing_table.dart';
import 'package:campus_fix/models/contracts/triage_contract_violation.dart';
import 'package:campus_fix/models/enums/fault_category.dart';
import 'package:campus_fix/models/enums/fault_priority.dart';
import 'package:campus_fix/models/triage_result.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const cases = [
    (FaultCategory.electrical, FaultPriority.high, 'A light flickers.', false),
    (FaultCategory.plumbing, FaultPriority.medium, 'Paip bocor.', false),
    (FaultCategory.facilities, FaultPriority.low, 'Kerusi rosak.', true),
    (FaultCategory.unknown, FaultPriority.unknown, 'Unclear fault.', true),
    (FaultCategory.plumbing, FaultPriority.unknown, 'Paip pecah.', true),
    (
      FaultCategory.unknown,
      FaultPriority.high,
      '  Ada “noise” di café.\nAras 2.  ',
      true,
    ),
  ];

  for (final (category, priority, summary, review) in cases) {
    test('encodes and round-trips ${category.name}/${priority.name}', () {
      final unit = MaintenanceRoutingTable.assignedUnitFor(category);
      final result = TriageResult(
        category: category,
        priority: priority,
        assignedUnit: unit,
        summary: summary,
        needsReview: review,
      );
      final json = TriageResultSerializer.encode(result);
      expect(jsonDecode(json), {
        'category': category.name,
        'priority': priority.name,
        'assigned_unit': unit,
        'summary': summary,
        'needs_review': review,
      });

      final parsed = TriageResponseParser.parse(json);
      for (final value in [result, parsed]) {
        expect(value.category, category);
        expect(value.priority, priority);
        expect(value.assignedUnit, unit);
        expect(value.summary, summary);
        expect(value.needsReview, review);
      }
    });
  }

  test('rejects inconsistent results and exposes immutable violations', () {
    const result = TriageResult(
      category: FaultCategory.unknown,
      priority: FaultPriority.unknown,
      assignedUnit: 'Electrical Maintenance',
      summary: ' ',
      needsReview: false,
    );
    expect(
      () => TriageResultSerializer.encode(result),
      throwsA(
        isA<TriageParseException>()
            .having(
              (error) => error.failure,
              'failure',
              TriageParseFailure.contractViolation,
            )
            .having((error) => error.violations, 'violations', [
              TriageContractViolation.unknownCategoryRequiresNullUnit,
              TriageContractViolation.unknownCategoryRequiresReview,
              TriageContractViolation.unknownPriorityRequiresReview,
              TriageContractViolation.emptySummary,
            ])
            .having(
              (error) =>
                  () => error.violations.clear(),
              'mutation',
              throwsUnsupportedError,
            ),
      ),
    );
    expect(result.assignedUnit, 'Electrical Maintenance');
    expect(result.summary, ' ');
    expect(result.needsReview, isFalse);
  });
}

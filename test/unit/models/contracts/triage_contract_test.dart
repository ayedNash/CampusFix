import 'package:campus_fix/models/contracts/maintenance_routing_table.dart';
import 'package:campus_fix/models/contracts/triage_contract.dart';
import 'package:campus_fix/models/contracts/triage_contract_violation.dart';
import 'package:campus_fix/models/enums/fault_category.dart';
import 'package:campus_fix/models/enums/fault_priority.dart';
import 'package:campus_fix/models/triage_result.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('category, priority and review matrix', () {
    for (final category in FaultCategory.values) {
      for (final priority in FaultPriority.values) {
        for (final needsReview in [true, false]) {
          test('${category.name} / ${priority.name} / review $needsReview', () {
            final result = TriageResult(
              category: category,
              priority: priority,
              assignedUnit: MaintenanceRoutingTable.assignedUnitFor(category),
              summary: 'A fault was reported.',
              needsReview: needsReview,
            );
            final expected = [
              if (!needsReview && category == FaultCategory.unknown)
                TriageContractViolation.unknownCategoryRequiresReview,
              if (!needsReview && priority == FaultPriority.unknown)
                TriageContractViolation.unknownPriorityRequiresReview,
            ];

            _expectViolations(result, expected);
          });
        }
      }
    }
  });

  group('assignment violations', () {
    const cases = [
      (
        FaultCategory.electrical,
        'Plumbing Maintenance',
        TriageContractViolation.incorrectAssignedUnit,
      ),
      (
        FaultCategory.plumbing,
        null,
        TriageContractViolation.incorrectAssignedUnit,
      ),
      (
        FaultCategory.unknown,
        'Facilities Maintenance',
        TriageContractViolation.unknownCategoryRequiresNullUnit,
      ),
      (
        FaultCategory.electrical,
        'electrical maintenance',
        TriageContractViolation.incorrectAssignedUnit,
      ),
    ];

    for (final (category, unit, violation) in cases) {
      test('${category.name} rejects unit $unit with one violation', () {
        _expectViolations(
          TriageResult(
            category: category,
            priority: FaultPriority.high,
            assignedUnit: unit,
            summary: 'A fault was reported.',
            needsReview: true,
          ),
          [violation],
        );
      });
    }
  });

  group('summaries', () {
    const summaries = {
      'English': 'The pipe is dripping.',
      'Bahasa Melayu': 'Paip bocor.',
      'mixed-language Unicode': 'Lampu flickers di café — aras 2.\n⚠️',
    };

    for (final MapEntry(key: language, value: summary) in summaries.entries) {
      test('preserves a $language summary', () {
        final result = _resultWithSummary(summary);

        _expectViolations(result, []);
        expect(result.summary, summary);
      });
    }

    for (final summary in ['', ' \t\r\n\u00a0']) {
      test(
        'rejects a ${summary.isEmpty ? 'empty' : 'whitespace-only'} summary',
        () {
          _expectViolations(_resultWithSummary(summary), [
            TriageContractViolation.emptySummary,
          ]);
        },
      );
    }
  });

  test('collects all violations in stable order and preserves the result', () {
    const result = TriageResult(
      category: FaultCategory.unknown,
      priority: FaultPriority.unknown,
      assignedUnit: 'Electrical Maintenance',
      summary: ' \t',
      needsReview: false,
    );
    const expected = [
      TriageContractViolation.unknownCategoryRequiresNullUnit,
      TriageContractViolation.unknownCategoryRequiresReview,
      TriageContractViolation.unknownPriorityRequiresReview,
      TriageContractViolation.emptySummary,
    ];

    _expectViolations(result, expected);
    final violations = TriageContract.validate(result);
    expect(violations, expected);
    expect(() => violations.clear(), throwsUnsupportedError);
    expect(result.category, FaultCategory.unknown);
    expect(result.priority, FaultPriority.unknown);
    expect(result.assignedUnit, 'Electrical Maintenance');
    expect(result.summary, ' \t');
    expect(result.needsReview, isFalse);
  });
}

TriageResult _resultWithSummary(String summary) => TriageResult(
  category: FaultCategory.plumbing,
  priority: FaultPriority.medium,
  assignedUnit: 'Plumbing Maintenance',
  summary: summary,
  needsReview: false,
);

void _expectViolations(
  TriageResult result,
  List<TriageContractViolation> expected,
) {
  expect(TriageContract.validate(result), expected);
  expect(TriageContract.isValid(result), expected.isEmpty);
}

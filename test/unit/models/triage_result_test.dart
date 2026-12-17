import 'package:campus_fix/models/enums/fault_category.dart';
import 'package:campus_fix/models/enums/fault_priority.dart';
import 'package:campus_fix/models/triage_result.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('retains all five supplied values for a known classification', () {
    const result = TriageResult(
      category: FaultCategory.electrical,
      priority: FaultPriority.high,
      assignedUnit: 'Electrical Maintenance',
      summary: 'A corridor light flickers.',
      needsReview: false,
    );

    expect(result.category, FaultCategory.electrical);
    expect(result.priority, FaultPriority.high);
    expect(result.assignedUnit, 'Electrical Maintenance');
    expect(result.summary, 'A corridor light flickers.');
    expect(result.needsReview, isFalse);
  });

  test('represents uncertain classification with no assigned unit', () {
    const result = TriageResult(
      category: FaultCategory.unknown,
      priority: FaultPriority.unknown,
      assignedUnit: null,
      summary: 'A noise was reported.',
      needsReview: true,
    );

    expect(result.category, FaultCategory.unknown);
    expect(result.priority, FaultPriority.unknown);
    expect(result.assignedUnit, isNull);
    expect(result.needsReview, isTrue);
  });

  test('retains manual review and a multiline Unicode summary', () {
    const summary = 'Paip bocor di Café.\nAir bertakung — aras 2.';
    const result = TriageResult(
      category: FaultCategory.plumbing,
      priority: FaultPriority.medium,
      assignedUnit: 'Plumbing Maintenance',
      summary: summary,
      needsReview: true,
    );

    expect(result.category, FaultCategory.plumbing);
    expect(result.priority, FaultPriority.medium);
    expect(result.summary, summary);
    expect(result.needsReview, isTrue);
  });
}

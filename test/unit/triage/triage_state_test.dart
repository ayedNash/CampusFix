import 'package:campus_fix/features/triage/triage_state.dart';
import 'package:campus_fix/models/enums/fault_category.dart';
import 'package:campus_fix/models/enums/fault_priority.dart';
import 'package:campus_fix/models/triage_result.dart';
import 'package:campus_fix/services/triage_service_failure.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final state in const [
    TriageState.idle(),
    TriageState.loading(),
    TriageState.cancelled(),
  ]) {
    test('${state.status.name} has no result or failure', () {
      expect(state.result, isNull);
      expect(state.failure, isNull);
      expect(state.isLoading, state.status == TriageStatus.loading);
      expect(state.isSuccess, isFalse);
      expect(state.hasFailure, isFalse);
      expect(state.requiresReview, isFalse);
    });
  }

  for (final review in [false, true]) {
    test('success retains the result with review $review', () {
      final result = TriageResult(
        category: FaultCategory.electrical,
        priority: FaultPriority.high,
        assignedUnit: 'Electrical Maintenance',
        summary: 'Smoke was reported.',
        needsReview: review,
      );
      final state = TriageState.success(result);
      expect(state.status, TriageStatus.success);
      expect(state.isSuccess, isTrue);
      expect(state.requiresReview, review);
      expect(state.result, same(result));
      expect(state.failure, isNull);
    });
  }

  test('failure carries only the typed identifier', () {
    const state = TriageState.failure(TriageServiceFailure.authentication);
    expect(state.status, TriageStatus.failure);
    expect(state.hasFailure, isTrue);
    expect(state.failure, TriageServiceFailure.authentication);
    expect(state.result, isNull);
    expect(state.requiresReview, isFalse);
  });

  test('cannot construct successful state with an invalid result', () {
    const invalid = TriageResult(
      category: FaultCategory.unknown,
      priority: FaultPriority.high,
      assignedUnit: 'Electrical Maintenance',
      summary: 'DUMMY_PRIVATE_CONTENT',
      needsReview: true,
    );
    expect(
      () => TriageState.success(invalid),
      throwsA(
        isA<StateError>().having(
          (error) => error.message,
          'message',
          'Triage service returned a contract-invalid result.',
        ),
      ),
    );
  });

  test('state fields expose no setters', () {
    const dynamic state = TriageState.idle();
    expect(() => state.status = TriageStatus.loading, throwsNoSuchMethodError);
    expect(() => state.result = null, throwsNoSuchMethodError);
    expect(() => state.failure = null, throwsNoSuchMethodError);
    expect(state.status, TriageStatus.idle);
  });
}

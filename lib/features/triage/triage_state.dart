import '../../models/contracts/triage_contract.dart';
import '../../models/triage_result.dart';
import '../../services/triage_service_failure.dart';

enum TriageStatus { idle, loading, success, failure, cancelled }

/// Immutable state of the controller's current analysis.
final class TriageState {
  const TriageState.idle() : this._(TriageStatus.idle);
  const TriageState.loading() : this._(TriageStatus.loading);
  const TriageState.cancelled({Duration? elapsed})
    : this._(TriageStatus.cancelled, elapsed: elapsed);

  factory TriageState.success(TriageResult result, {Duration? elapsed}) {
    if (!TriageContract.isValid(result)) {
      throw StateError('Triage service returned a contract-invalid result.');
    }
    return TriageState._(
      TriageStatus.success,
      result: result,
      elapsed: elapsed,
    );
  }

  const TriageState.failure(TriageServiceFailure failure, {Duration? elapsed})
    : this._(TriageStatus.failure, failure: failure, elapsed: elapsed);

  const TriageState._(this.status, {this.result, this.failure, this.elapsed});

  final TriageStatus status;
  final TriageResult? result;
  final TriageServiceFailure? failure;
  final Duration? elapsed;

  bool get isLoading => status == TriageStatus.loading;
  bool get isSuccess => status == TriageStatus.success;
  bool get hasFailure => status == TriageStatus.failure;
  bool get requiresReview => result?.needsReview ?? false;
}

import '../models/enums/triage_language.dart';
import '../models/fault_report.dart';
import '../models/triage_result.dart';

/// Analyzes validated reports without changing or persisting their contents.
///
/// Implementations must complete successfully only with a structurally valid
/// result, including results requiring manual review. Expected operational
/// failures complete the future with a TriageServiceException. Implementations
/// are responsible for enforcing the result contract and transport timeouts.
abstract interface class TriageService {
  /// Requests a summary in [language] while retaining the original [report].
  ///
  /// The future does not provide progress, retries, fallback, or cancellation
  /// of the underlying operation. Callers own form and navigation state.
  Future<TriageResult> analyze(
    FaultReport report, {
    required TriageLanguage language,
  });
}

/// Optional support for stopping the client work of one submission.
abstract interface class CancellableTriageService implements TriageService {
  Future<TriageResult> analyzeWithCancellation(
    FaultReport report, {
    required TriageLanguage language,
    required Future<void> cancelled,
  });
}

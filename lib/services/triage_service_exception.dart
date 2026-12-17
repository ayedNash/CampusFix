import '../core/parsing/triage_parse_failure.dart';
import 'triage_service_failure.dart';

/// Carries only predefined diagnostic identifiers across the service boundary.
final class TriageServiceException implements Exception {
  const TriageServiceException(this.failure) : parseFailure = null;

  const TriageServiceException.invalidResponse(TriageParseFailure diagnostic)
    : failure = TriageServiceFailure.invalidResponse,
      parseFailure = diagnostic;

  final TriageServiceFailure failure;
  final TriageParseFailure? parseFailure;

  @override
  String toString() {
    final diagnostic = parseFailure;
    final details = [failure.name, if (diagnostic != null) diagnostic.name];
    return 'TriageServiceException(${details.join(', ')})';
  }
}

import '../core/parsing/triage_parse_exception.dart';
import 'triage_service_exception.dart';

/// Maps structured response failures without retaining their source exception.
abstract final class TriageFailureMapper {
  static TriageServiceException fromParseException(
    TriageParseException error,
  ) => TriageServiceException.invalidResponse(error.failure);
}

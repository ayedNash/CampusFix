/// Stable identifiers for expected triage service failures.
enum TriageServiceFailure {
  /// Required service configuration is missing or invalid.
  notConfigured,

  /// The configured service could not be reached.
  connection,

  /// The operation exceeded its permitted duration.
  timeout,

  /// The service refused authentication or access.
  authentication,

  /// Structured response parsing or contract validation failed.
  invalidResponse,

  /// The service or model is temporarily unable to process the request.
  serviceUnavailable,

  /// An anticipated operational failure without a more specific identifier.
  unexpected,
}

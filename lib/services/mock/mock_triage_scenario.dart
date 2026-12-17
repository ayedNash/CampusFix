/// Explicit development scenarios, independent of report content.
enum MockTriageScenario {
  normal,
  notConfigured,
  connectionFailure,
  timeout,
  authenticationFailure,
  malformedJson,
  invalidContract,
  serviceUnavailable,
  unexpectedFailure,
}

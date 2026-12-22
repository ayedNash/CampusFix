# CampusFix triage service contract

Checkpoint 3.4 adds the pure Dart service boundary that future simulated and live implementations will share.

```dart
abstract interface class TriageService {
  Future<TriageResult> analyze(
    FaultReport report, {
    required TriageLanguage language,
  });
}
```

## Input and result

`lib/services/triage_service.dart` accepts an already validated `FaultReport` and an explicit requested summary language. The future application layer will map `en` to `TriageLanguage.english` and `ms` to `TriageLanguage.malay`, defined in `lib/models/enums/triage_language.dart`. The requested language can differ from the original report language. Services preserve the validated location and report text, including mixed-language content. The preference does not add a field to the report payload or response schema and uses the existing app locale.

Successful analysis completes with a contract-valid `TriageResult`. Canonical categories are `electrical`, `plumbing`, `facilities`, and `unknown`. Priorities are `low`, `medium`, `high`, and `unknown`. Classification identifiers and maintenance unit strings stay canonical across summary languages. The provisional routing table remains subject to group confirmation.

Concrete implementations are responsible for following `TriageContract`. They must use `TriageResponseParser` for raw structured responses. Valid unknown values and results marked for manual review are successful outcomes. With an unknown category the assigned unit is null, and either unknown classification requires review. The interface relies on implementations for structural validity, and factual grounding and classification accuracy require separate evaluation. [Classification contract](classification_contract.md) · [JSON contract](json_contract.md)

## Operational failures

Expected operational failures complete the future with a `TriageServiceException`. The failure identifiers live in `lib/services/triage_service_failure.dart`.

| Identifier | Meaning |
| --- | --- |
| `notConfigured` | Required service configuration is absent or invalid |
| `connection` | The configured service cannot be reached |
| `timeout` | The operation exceeded its permitted duration |
| `authentication` | The service rejected authentication or access |
| `invalidResponse` | Response parsing or structural contract validation failed |
| `serviceUnavailable` | The service or requested model is temporarily unable to process the request |
| `unexpected` | An anticipated operational failure without a more specific identifier |

`triage_service_exception.dart` exposes immutable enum identifiers. The general constructor carries a service failure alone. The dedicated `invalidResponse` constructor carries a typed parser failure as well. `triage_failure_mapper.dart` maps every `TriageParseException` to `invalidResponse` and keeps only its `TriageParseFailure` identifier. No source exception, free-form message, report text, response body, service URL, API token, or authorization header is retained. Keep reports, responses, and credentials out of logs and persistence. Allow unrelated programming defects to surface.

The localized Phase 2 preview uses `TriageError` for connection, timeout, authentication, invalid response, and unconfigured scenarios. These cases correspond to existing service failure identifiers. Future presentation integration will choose localized feedback and recovery actions by identifier, including for `serviceUnavailable` and `unexpected`. The preview remains presentation-only.

## Asynchronous responsibilities and injection

Checkpoint 3.6 adds `TriageController` under `lib/features/triage/`. Its constructor accepts a `TriageService`, and the controller owns loading, duplicate submission prevention, retry, logical cancellation, and stale response protection. The future composition layer will select the implementation. Form state and navigation stay outside the controller. See the [triage controller](triage_controller.md).

The interface supplies a single future without progress callbacks, automatic retries, or mock fallback. A future has no guarantee of cancelling the underlying work. Concrete services own timeout enforcement and transport cancellation where available.

`test/support/fake_triage_service.dart` captures analysis calls and returns a future supplied by the test. A `Completer` gives tests deterministic control over success, failure, and pending completion without timers. A second test-local implementation returns parsed fixture data through the same interface. Tests cover client-visible behavior using fixtures.

## Future implementations

Checkpoint 3.5 adds `MockTriageService` in `lib/services/mock_triage_service.dart`. It classifies English, Bahasa Melayu, and mixed-language reports with deterministic offline rules, uses templates in the requested summary language, and passes results through canonical routing and validated serialization and parsing. Controlled failure scenarios use the typed exception. When integrated, simulated classification will be labelled explicitly. See the [mock service](mock_service.md).

Checkpoint 4.6 adds `ApiTriageService` with validated runtime configuration, authenticated `POST /api/chat/completions`, bounded transport and the existing two-stage response validation. Checkpoint 4.8 selects it for normal Report analysis. The controller uses the optional `CancellableTriageService` capability when available while keeping the original analysis signature usable by the mock and other callers. Actual Android-to-host compatibility remains pending. [Live workflow integration](live_workflow_integration.md)

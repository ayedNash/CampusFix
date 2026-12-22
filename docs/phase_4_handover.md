# CampusFix Phase 4 handover

The app runs deterministic offline mock triage. Checkpoint 4.4 adds the versioned classification prompt, non-streaming request builder and envelope parser. Checkpoint 4.5 adds secure credential storage and validated configuration restoration. Checkpoint 4.6 requires explicit approval for the live service adapter and HTTP transport. [Prompt](ai_classification_prompt.md) · [API contract](api_integration.md) · [Secure storage](secure_storage.md)

## Deployment and verification

The host operator deployed Open WebUI with Ollama over Tailscale. The confirmed protocol is HTTP, the model is `gemma4:e2b`, and the non-streaming endpoint is `POST /api/chat/completions` with Bearer authentication. The project owner reported HTTP 200 OK from an authenticated laptop smoke test and an initial response time of 17.69 seconds.

Additional authentication checks, Android reachability, live structured classification and different-network verification remain deferred. Checkpoint 4.4 unit tests exercise synthetic request and response payloads.

## Existing interfaces

`TriageService.analyze(FaultReport report, {required TriageLanguage language})` returns `Future<TriageResult>`. The locale maps `en` and `ms` to the requested summary language. Preserve the original report text. `FaultReport.toJson()` exposes the trimmed `location` and `report` payload. `TriageResult` contains category, priority, assigned unit, summary and review status. Keep `MaintenanceRoutingTable` and `TriageContract` authoritative for canonical routing and cross-field checks.

`CampusFixApp` selects the concrete implementation and owns one `TriageController`. The dedicated analysis route already observes the controller for loading, results and errors. The controller retains submitted language for retry and rejects stale completions after logical cancellation. A live implementation should use the same interface and typed service failures. Map parsing errors through `TriageFailureMapper`. Preserve unexpected programming errors as observable defects.

## Live integration plan

- Confirm the deployed Open WebUI version and authorization policy with the host operator. Use `https://service.example.invalid`, `<model-id>` and `<api-token>` as documentation placeholders.
- Coordinate private device-to-host reachability, DNS, TLS validation, access controls, and host availability before enabling a live call. Verify the Android device and emulator separately. Choose any network security changes explicitly after that review.
- Use the validated saved configuration snapshot for the adapter. Settings binds the credential to the saved destination and confirms reuse after a destination change. Keep credentials out of repository files, application logs, screenshots and test evidence.
- Reuse the Checkpoint 4.4 request builder and envelope parser in the future live adapter. Verify the deployed envelope and finish metadata with approved live synthetic reports.
- Set bounded request timeouts and decide whether transport cancellation can be guaranteed. Map connectivity, authentication, unavailable models and invalid responses to existing failure identifiers. Enable Test Connection only after defining what endpoint and authorization outcome it verifies. Live failures should remain visible to the user.
- Reuse the [bilingual fixtures](../test/fixtures/triage/classification_cases.json) after authorization. Compare canonical classification fields and assess summary grounding independently. The mock wrapper is not a live summary oracle.

Pending decisions include token authorization and retention policy, request timeout behavior and environment-specific Android networking. Production signing and distribution are separate from the current debug-signed verification build.

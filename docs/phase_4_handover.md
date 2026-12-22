# CampusFix Phase 4 handover

Checkpoint 4.8 makes the live adapter the normal Report service. Checkpoint 4.7 Test Connection and service status integration are explicitly deferred. [Live workflow integration](live_workflow_integration.md) · [API contract](api_integration.md) · [Secure storage](secure_storage.md)

## Deployment and verification

The host operator deployed Open WebUI with Ollama over Tailscale. The confirmed protocol is HTTP, the model is `gemma4:e2b`, and the non-streaming endpoint is `POST /api/chat/completions` with Bearer authentication. The project owner reported an authenticated Apidog laptop smoke test with HTTP 200, assistant content `OK`, and an initial response time of 17.69 seconds.

The project owner reported successful Android emulator browser connectivity. Authenticated Android API requests, authentication rejection, live structured classification and different-network verification remain pending. Automated workflow tests use synthetic reports, fake stores and injected HTTP responses.

## Existing interfaces

`TriageService.analyze(FaultReport report, {required TriageLanguage language})` returns `Future<TriageResult>`. The locale maps `en` and `ms` to the requested summary language. Preserve the original report text. `FaultReport.toJson()` exposes the trimmed `location` and `report` payload. `TriageResult` contains category, priority, assigned unit, summary and review status. Keep `MaintenanceRoutingTable` and `TriageContract` authoritative for canonical routing and cross-field checks.

`CampusFixApp` owns one `TriageController` and shares the saved configuration repository between Settings and the live adapter. The dedicated route observes loading, results and errors. Retry keeps the submitted language and reloads saved configuration. Cancellation invalidates stale completions and signals client abort.

## Live integration plan

- Confirm the deployed Open WebUI version and authorization policy with the host operator. Use `https://service.example.invalid`, `<model-id>` and `<api-token>` as documentation placeholders.
- Coordinate private device-to-host reachability, DNS, TLS validation, access controls, and host availability before enabling a live call. Verify the Android device and emulator separately. Choose any network security changes explicitly after that review.
- Use the validated saved configuration snapshot for the adapter. Settings binds the credential to the saved destination and confirms reuse after a destination change. Keep credentials out of repository files, application logs, screenshots and test evidence.
- Verify the deployed envelope and finish metadata with approved live synthetic reports. Keep the adapter's current 10-second connection limit and 90-second overall deadline provisional pending observed inference timings.
- Evaluate end-to-end authenticated analysis in Checkpoint 4.9 after approval. Test Connection stays disabled and is independent of that workflow.
- Reuse the [bilingual fixtures](../test/fixtures/triage/classification_cases.json) after authorization. Compare canonical classification fields and assess summary grounding independently. The mock wrapper is not a live summary oracle.

Pending decisions include token authorization and retention policy and an HTTPS endpoint for profile and release. Only a debug caller can explicitly permit one exact saved HTTP base URL. Device routing needs separate verification. Production signing and distribution are separate from the current debug-signed verification build.

# CampusFix Phase 4 handover

Phase 4 requires explicit user approval. Phase 3 runs deterministic offline mock triage and does not configure a live service.

## Existing interfaces

`TriageService.analyze(FaultReport report, {required TriageLanguage language})` returns `Future<TriageResult>`. The locale maps `en` and `ms` to the requested summary language. Preserve the original report text. `FaultReport.toJson()` exposes the trimmed `location` and `report` payload. `TriageResult` contains category, priority, assigned unit, summary and review status. Keep `MaintenanceRoutingTable` and `TriageContract` authoritative for canonical routing and cross-field checks.

`CampusFixApp` selects the concrete implementation and owns one `TriageController`. The dedicated analysis route already observes the controller for loading, results and errors. The controller retains submitted language for retry and rejects stale completions after logical cancellation. A live implementation should use the same interface and typed service failures. Map parsing errors through `TriageFailureMapper`. Preserve unexpected programming errors as observable defects.

## Live integration plan

- Confirm the deployed Open WebUI version, allowed model and authorization policy with the host operator. The intended endpoint is `POST /api/chat/completions`, subject to verification against that deployment. Use `https://service.example.invalid`, `<model-id>` and `<api-token>` as documentation placeholders.
- Coordinate private device-to-host reachability, DNS, TLS validation, access controls, and host availability before enabling a live call. Verify the Android device and emulator separately. Choose any network security changes explicitly after that review.
- Settings already validates a base URL, token and model identifier. Its current status is local validation only. Define secure credential storage and reset semantics before persisting credentials. Keep credentials out of repository files, application logs, screenshots and test evidence.
- Verify non-streaming envelope structure in the live adapter. Extract `choices[0].message.content`, then use `TriageResponseParser` for the strict five-field payload and cross-field checks. Preserve exact enum identifiers, null units and returned summary text. Keep malformed responses typed and redacted.
- Set bounded request timeouts and decide whether transport cancellation can be guaranteed. Map connectivity, authentication, unavailable models and invalid responses to existing failure identifiers. Enable Test Connection only after defining what endpoint and authorization outcome it verifies. Live failures should remain visible to the user.
- Reuse the [bilingual fixtures](../test/fixtures/triage/classification_cases.json) after authorization. Compare canonical classification fields and assess summary grounding independently. The mock wrapper is not a live summary oracle.

Pending decisions include the private connectivity model, deployed endpoint and model, token authorization and retention policy, secure storage implementation, timeout behavior, and environment-specific testing. Production signing and distribution are separate from the current debug-signed verification build.

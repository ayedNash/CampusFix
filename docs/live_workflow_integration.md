# CampusFix live Report workflow

Checkpoint 4.8 binds the normal app to one `ApiTriageService` and one app-owned `TriageController`. Settings and the adapter share the same `ServiceConfigRepository`. Tests may inject the mock or use the default composition with a fake HTTP client. The debug sample preview remains a separate presentation flow.

## From Report to result

**Analyze Report** validates the location and description, captures a trimmed immutable report and the current summary language, and opens the existing state-driven analysis route. The adapter reads the saved configuration for that attempt. The URL, bound token and model must be valid and allowed by the transport policy. Draft changes in Settings become available to the adapter after a successful save. **Configured — Not Tested** is sufficient to start an analysis.

Checkpoint 4.7 is deferred. Test Connection remains visible and disabled, with guidance in English and Bahasa Melayu. The workflow starts from an explicit Report action and has no model-list preflight, startup request or persisted connection-success flag.

Processing uses an indeterminate indicator and explains that loading the model can take extra time. A monotonic stopwatch starts when the controller accepts the attempt and stops at its terminal outcome, including cancellation. It measures end-to-end app time, including configuration retrieval and response validation. Each new attempt starts fresh. The successful live result formats elapsed seconds in the current UI locale. Timing stays in session state outside the five-field JSON contract. The adapter has a 90-second overall deadline. The native transport also has a 10-second connection limit.

The result shows the submitted location, localized category and priority, assigned unit, returned summary, and manual-review indicator. Unknown categories display the existing **Not Assigned** label. A result requiring review remains a successful result. The screen identifies the AI-generated routing recommendation, keeps the no-ticket disclosure and shows the existing safety guidance for high-priority live results.

## Failure and recovery

The existing localized error screen consumes typed service failures. Missing, inaccessible, inconsistent or transport-disallowed settings open the configuration recovery path. Configuration and authentication errors offer **Open Settings** and **Edit Report**. Connection failures also offer **Try Again**. Timeout, invalid response, service unavailability and unexpected operational failures offer retry and editing. Failures leave the draft available.

Retry uses the original submitted report and summary language and reloads the latest saved configuration for the new attempt. A configuration change cannot redirect a request already in flight. Returning from Settings requires another explicit submission. **Edit Report**, confirmed **Report Another Fault**, **Back to Home**, and Android Back follow the existing navigation.

Cancel invalidates the operation immediately. The controller signals cancellation to the live adapter, which aborts the client request where supported and closes its owned client. If cancellation happens while queued storage is being read, the completed lookup cannot start a request. Generation checks ignore late completions and protect newer results. Server-side inference cancellation is unverified.

## Automated verification

Static analysis reported no issues. All 678 Flutter tests passed, including 14 new live workflow widget tests and one new adapter cancellation test. The workflow tests exercise the default app composition using fake HTTP and saved-configuration fixtures. They cover configuration and failure recovery, localized results, retry snapshots, draft retention, cancellation and disposal. Prior mock and preview regressions use explicit test fixtures.

## Manual Android verification

Use an authorized test deployment, a synthetic report and a runtime token entered through Settings. Keep the token out of command lines, repository files and screenshots.

1. For the current HTTP-only Tailscale deployment, use a debug build. Put `CAMPUSFIX_DEBUG_HTTP_BASE_URL` in an ignored local JSON file such as `.env.debug-http.json` and set it to the operator-approved base URL. Launch with `flutter run --dart-define-from-file=.env.debug-http.json` and select the Android device. An example value is `http://service.example.invalid:8080/team`. Real credentials belong in Settings. HTTPS needs no debug opt-in. Profile and release require HTTPS.
2. Confirm the emulator is on the intended network. Save the same normalized base URL, token and model in Settings. The status should read **Configured — Not Tested**. Save changes before attempting analysis.
3. Submit a synthetic English or Malay report. Check processing, the five validated result fields, summary language, elapsed duration, review outcome and the routing disclosure. Repeat with mixed-language input and with a case expected to require review.
4. Check cancellation and Android Back during processing, then confirm the draft survives. Check an approved rejected credential and relevant recoverable failures. Confirm that retries are explicit and Settings recovery does not resubmit automatically. Verify different-network behaviour only with an approved test configuration.

The project owner reported successful browser connectivity from the Android emulator and a laptop Apidog HTTP 200 smoke test in 17.69 seconds. Browser reachability and the earlier assistant response `OK` do not establish authenticated app access or structured classification. Android authenticated API requests, authentication rejection, structured live classification and different-network verification remain pending. Checkpoint 4.9 is planned for live evaluation and requires approval. [Live service architecture](live_service_architecture.md) · [Phase 4 handover](phase_4_handover.md)

## Local Chrome verification

For Open WebUI on HTTP loopback, launch Flutter Web in debug mode with a fixed origin.

```powershell
flutter run -d chrome --web-hostname localhost --web-port 5173 --dart-define=CAMPUSFIX_DEBUG_HTTP_BASE_URL=http://localhost:3000
```

In Settings, save `http://localhost:3000`, the Open WebUI model ID (for example `campusfix-ai`), and the token entered at runtime. In Report, submit a synthetic report using **Analyze Report**. If Chrome reports a CORS error, check that the preflight allows `http://localhost:5173`, `POST`, `Authorization` and `Content-Type`, and that the POST response also permits the Flutter origin. The browser client sends the explicitly supplied Bearer header and uses the browser's default same-origin cookie policy. [Open WebUI CORS settings](https://docs.openwebui.com/reference/env-configuration/#cors)

# CampusFix live service architecture

Checkpoint 4.6 adds `ApiTriageService` behind the existing `TriageService` interface. Checkpoint 4.8 binds it to normal Report analysis. Settings shows locally validated configuration and keeps Test Connection disabled. [Live workflow integration](live_workflow_integration.md)

## Request and response

Each analysis loads one validated, immutable configuration from `ServiceConfigRepository`. The repository reads the bound credential and matching metadata from their approved stores. Settings drafts and later saves cannot change the request already in progress. The endpoint builder reuses base URL validation and appends `/api/chat/completions` to the normalized path, preserving the deployment prefix and authority.

The adapter sends one UTF-8 JSON POST with `Authorization: Bearer <api-token>`, `Content-Type: application/json; charset=utf-8` and `Accept: application/json`. It reuses the versioned prompt, saved model, summary-language preference, `stream: false` and provisional temperature `0`. Transport checks run before client creation or sending headers. A token must be representable as an HTTP header value. Credentials stay out of the URL and JSON body. The adapter disables redirects and retry middleware. The Web client uses the browser's default same-origin cookie policy. [API contract](api_integration.md) · [Secure storage](secure_storage.md)

The client streams successful responses and limits decoded body input to 256 KiB before decoding strict UTF-8. The existing envelope parser checks `choices[0].message.content` and completion metadata. The inner parser validates field types, exact fields, canonical categories and priorities, routing, summary presence and mandatory review. Valid unknown and review-required results are successful. Language accuracy and factual grounding still require model evaluation.

## Android transport policy

The project resolves `http` **1.7.0**, whose Dart constraint starts at 3.5. The project uses Flutter 3.50.3 and Dart 3.14.3. The Android application manifest provides `INTERNET` for all variants and explicitly disables cleartext for Android components that honor the manifest. The project keeps min API 24 and target API 36. [Package documentation](https://pub.dev/packages/http/versions/1.7.0) · [Android application manifest](https://developer.android.com/guide/topics/manifest/application-element#usesCleartextTraffic)

The native client is `IOClient` over Dart's `HttpClient`. Flutter Web uses the browser's Fetch API through `BrowserClient` and is subject to CORS. The adapter enforces its own URL policy on both transports. HTTPS is accepted with ordinary certificate validation. Debug builds may opt in by passing one exact normalized HTTP base URL through `allowedDebugHttpBaseUrl`. The configured scheme, host, port and deployment path must match its derived endpoint. Profile and release reject HTTP even if a caller passes an override. The Android manifest has no cleartext exception. [Flutter socket and platform policy](https://docs.flutter.dev/release/breaking-changes/network-policy-ios-android) · [BrowserClient](https://pub.dev/documentation/http/latest/browser_client/BrowserClient-class.html)

The debug exception is an explicit trusted-caller decision. It does not prove that the hostname or address routes over Tailscale. Verify the intended host and private route before an authorized development call. The HTTP-only deployment cannot be used by this release adapter until an HTTPS endpoint is available. An HTTPS gateway with a valid certificate or Tailscale HTTPS are options for the host operator to evaluate.

## Timeouts and resources

The native Dart client allows 10 seconds for new connections. On Web, the browser manages connection timing. The adapter has a 90-second overall deadline covering configuration retrieval, request sending, response headers and body receipt on both platforms. Both configured timeout values are injectable. Deadline or user cancellation during configuration lookup prevents a later send. During transport either condition completes an `AbortableRequest` trigger and closes the owned client. `Future.timeout` bounds the caller's wait. The abort and close release client resources. Local abort does not establish that the host stopped inference. The controller invalidates stale completions independently of the transport. [Dart connection timeout](https://api.dart.dev/dart-io/HttpClient/connectionTimeout.html) · [Abortable HTTP requests](https://pub.dev/packages/http/versions/1.7.0#aborting-requests)

The adapter creates one fresh client per operation and closes it in `finally`. An injected factory transfers ownership of each returned client and must honor abort or release its requests on close. Use a fresh client per call. The native transport uses a direct connection and its existing TLS validation. Chrome rejects redirects through Fetch and exposes them as HTTP client errors. Non-success bodies are cancelled without decoding unless synthetic debug diagnostics are enabled. Late transport errors after the deadline are consumed by the bounded future.

| Condition | Existing failure |
| --- | --- |
| Missing, unreadable or inconsistent saved configuration, invalid endpoint, disallowed HTTP or invalid wire token | `notConfigured` |
| DNS, refused connection, socket, TLS or HTTP client I/O failure | `connection` |
| Configured connect timeout or overall deadline | `timeout` |
| HTTP 401 or 403 | `authentication` |
| Redirect, request or endpoint rejection, rate limit, server failure or other non-2xx status | `serviceUnavailable` |
| Oversize body, bad UTF-8, bad envelope, incomplete output or structural classification failure | `invalidResponse` |
| Other operational exceptions | `unexpected` |

Diagnostics expose trusted identifiers. Programming errors remain observable. The adapter performs no fallback classification.

## Verification and follow-on checkpoints

Checkpoint 4.6 passed 663 Flutter tests, including endpoint and transport cases that use injected clients and fake local stores. Checkpoint 4.8 adds app workflow coverage. The project owner's earlier Apidog laptop smoke test returned HTTP 200 with assistant content `OK` in 17.69 seconds. That response did not exercise the structured classification contract. Authenticated Android-to-host requests, authentication rejection, structured bilingual live evaluation and different-network verification remain deferred.

Checkpoint 4.7 Test Connection is deferred. End-to-end evaluation in Checkpoint 4.9 requires explicit approval. [Phase 4 handover](phase_4_handover.md)

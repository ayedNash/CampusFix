# CampusFix live service architecture

Checkpoint 4.6 adds `ApiTriageService` behind the existing `TriageService` interface. Normal Report analysis uses the offline mock. Settings shows locally validated configuration and keeps Test Connection disabled.

## Request and response

Each analysis loads one validated, immutable configuration from `ServiceConfigRepository`. The repository reads the bound credential and matching metadata from their approved stores. Settings drafts and later saves cannot change the request already in progress. The endpoint builder reuses base URL validation and appends `/api/chat/completions` to the normalized path, preserving the deployment prefix and authority.

The adapter sends one UTF-8 JSON POST with `Authorization: Bearer <api-token>`, `Content-Type: application/json; charset=utf-8` and `Accept: application/json`. It reuses the versioned prompt, saved model, summary-language preference, `stream: false` and provisional temperature `0`. Transport checks run before client creation or sending headers. A token must be representable as an HTTP header value. Credentials stay out of the URL and JSON body. The adapter sends no cookies and disables redirects and retry middleware. [API contract](api_integration.md) · [Secure storage](secure_storage.md)

The client streams successful responses and limits decoded body input to 256 KiB before decoding strict UTF-8. The existing envelope parser checks `choices[0].message.content` and completion metadata. The inner parser validates field types, exact fields, canonical categories and priorities, routing, summary presence and mandatory review. Valid unknown and review-required results are successful. Language accuracy and factual grounding still require model evaluation.

## Android transport policy

The project resolves `http` **1.7.0**, whose Dart constraint starts at 3.5. The project uses Flutter 3.50.3 and Dart 3.14.3. The Android application manifest provides `INTERNET` for all variants and explicitly disables cleartext for Android components that honor the manifest. The project keeps min API 24 and target API 36. [Package documentation](https://pub.dev/packages/http/versions/1.7.0) · [Android application manifest](https://developer.android.com/guide/topics/manifest/application-element#usesCleartextTraffic)

The default client is `IOClient` over Dart's `HttpClient`. Android's native cleartext setting is insufficient to constrain Dart-owned sockets, so the adapter enforces its own policy. HTTPS is accepted with ordinary certificate validation. Debug builds may opt in by passing one exact normalized HTTP base URL through `allowedDebugHttpBaseUrl`. The configured scheme, host, port and deployment path must match its derived endpoint. Profile and release reject HTTP even if a caller passes an override. There is no manifest cleartext exception or host address in source. [Flutter socket and platform policy](https://docs.flutter.dev/release/breaking-changes/network-policy-ios-android)

The debug exception is an explicit trusted-caller decision. It does not prove that the hostname or address routes over Tailscale. Verify the intended host and private route before an authorized development call. The HTTP-only deployment cannot be used by this release adapter until an HTTPS endpoint is available. An HTTPS gateway with a valid certificate or Tailscale HTTPS are options for the host operator to evaluate.

## Timeouts and resources

The default Dart client allows 10 seconds for new connections. The adapter has a 90-second overall deadline covering configuration retrieval, request sending, response headers and body receipt. Both values are injectable. If the deadline expires during configuration lookup, the lookup may finish later but it cannot start a request. During transport the deadline completes an `AbortableRequest` trigger and closes the owned client. `Future.timeout` bounds the caller's wait. The abort and close are what release client resources. Local abort does not establish that the host stopped inference. The existing controller retains its generation-based cancellation and stale-result behavior. [Dart connection timeout](https://api.dart.dev/dart-io/HttpClient/connectionTimeout.html) · [Abortable HTTP requests](https://pub.dev/packages/http/versions/1.7.0#aborting-requests)

The adapter creates one fresh client per operation and closes it in `finally`. An injected factory transfers ownership of each returned client and must honor abort or release its requests on close. Use a fresh client per call. The default transport uses a direct connection and its existing TLS validation. Non-success bodies are cancelled without decoding. Late transport errors after the deadline are consumed by the bounded future.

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

All 663 Flutter tests passed, including 65 new endpoint and transport tests that use injected clients and fake local stores. Static analysis reported no issues. The project owner's earlier Apidog laptop smoke test returned HTTP 200 with assistant content `OK` in 17.69 seconds. That response did not exercise the structured classification contract. Android-to-host reachability, additional authentication, structured bilingual live evaluation and different-network verification remain deferred.

Checkpoint 4.7 is reserved for Test Connection. The planned follow-on work is live Report composition in 4.8 and end-to-end verification in 4.9, subject to their approved briefs. [Phase 4 handover](phase_4_handover.md)

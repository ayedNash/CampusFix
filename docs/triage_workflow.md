# CampusFix analysis workflow

The normal app uses one app-owned controller and the live API adapter. Analysis runs in the single state-driven route introduced in Checkpoint 3.8. Injected clients and explicit mock services support deterministic tests. [Live workflow integration](live_workflow_integration.md)

The Report form validates both fields, captures the trimmed report and summary language, and claims route ownership before starting the controller. It pushes immediately without waiting for analysis. The route reads the current state, so synchronous typed failures and zero-delay results can render directly. The Report guard stays active through the route's exit transition. The controller keeps its operation-generation protection.

`lib/features/triage/triage_analysis_flow.dart` reuses the existing processing, result, and error screens. Processing uses accessible indeterminate progress and model-loading guidance. The live result displays the service's category, priority, route suggestion, unchanged summary and manual-review flag with the submitted location and measured elapsed time. Both report actions are available, and the result discloses that no ticket was submitted.

| Exit or action | Behaviour |
| --- | --- |
| Cancel or Android Back during processing | Invalidate the pending operation and return to Report with its draft and cancellation feedback |
| Edit Report or Back from a result or error | Return to Report, preserve the draft, and reset completed state and retry context |
| Report Another Fault | Confirm within the route. Dismissal preserves the result. Confirmation clears the draft, validation, counter and controller. |
| Back to Home | Close the analysis route, reset completed state and select the existing Home tab while retaining the draft |
| Open Settings | Close the analysis route, reset completed state and select the existing Settings tab. A new submission must be explicit. |
| Try Again | Reuse the route, report, and captured summary language |

Back from the confirmation dialog dismisses the dialog. The route reacts to externally cancelled or reset state after the frame and guards pops against inactive routes. Unexpected route dismissal invalidates remaining loading work. The controller signals cancellation to the live client and ignores stale completions. Server-side inference may continue. Unexpected programming errors retain the controller's existing observable policy.

Configuration and authentication failures prioritize Settings and editing. Connection offers retry, Settings and editing. Timeout, invalid response, service unavailability and unexpected operational errors offer retry and editing. Failure text uses typed identifiers. Test Connection is deferred and a valid saved configuration suffices for analysis.

Report retains the cancellation acknowledgement. The debug preview remains gated by `kDebugMode` and uses predefined fixtures independently of the analysis route. Both flows share the presentation screens. English and Bahasa Melayu UI labels follow the current locale, and the request keeps its captured summary language.

Workflow tests use injected HTTP responses for the live composition and controlled futures and explicit mock services for regressions. They cover long results in a narrow Dark-mode viewport with increased text scaling. Android Back is exercised through Flutter's test binding. Actual Android-to-host communication remains a separate verification step.

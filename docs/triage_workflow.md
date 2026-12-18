# CampusFix analysis workflow

Checkpoint 3.8 moves actual analysis into one state-driven route above the existing app shell. The app still owns one controller and uses the normal deterministic offline mock by default.

The Report form validates both fields, captures the trimmed report and summary language, and claims route ownership before starting the controller. It pushes immediately without waiting for analysis. The route reads the current state, so synchronous typed failures and zero-delay results can render directly. The Report guard stays active through the route's exit transition. The controller keeps its operation-generation protection.

`lib/features/triage/triage_analysis_flow.dart` reuses the existing processing, result, and error screens. Processing uses accessible indeterminate progress. The result displays the service's category, priority, route suggestion, unchanged summary, and manual-review flag with the submitted location. Both report actions are available. Mock mode uses the app's explicit presentation configuration, and the result discloses that no ticket was submitted.

| Exit or action | Behaviour |
| --- | --- |
| Cancel or Android Back during processing | Invalidate the pending operation and return to Report with its draft and cancellation feedback |
| Edit Report or Back from a result or error | Return to Report, preserve the draft, and reset completed state and retry context |
| Report Another Fault | Confirm within the route. Dismissal preserves the result. Confirmation clears the draft, validation, counter and controller. |
| Back to Home | Close the analysis route, reset completed state and select the existing Home tab while retaining the draft |
| Open Settings | Close the analysis route, reset completed state and select the existing Settings tab. A new submission must be explicit. |
| Try Again | Reuse the route, report, and captured summary language |

Back from the confirmation dialog dismisses the dialog. The route reacts to externally cancelled or reset state after the frame and guards pops against inactive routes. Unexpected route dismissal invalidates remaining loading work. Cancellation is logical. The underlying operation may finish, and the controller ignores its stale completion. Unexpected programming errors retain the controller's existing observable policy.

Mock errors identify the simulation and offer retry and editing. In non-mock presentation, configuration and authentication prioritize Settings and editing. Connection offers retry, Settings and editing. Timeout, invalid response, service unavailability and unexpected operational errors offer retry and editing. Failure text uses typed identifiers. Settings remains independent of the offline mock, and Test Connection is disabled.

The temporary inline result and error panel has been retired. Report retains the mock notice and cancellation acknowledgement. The debug preview remains gated by `kDebugMode` and uses its existing five error fixtures independently of the analysis route. Both flows share the presentation screens. English and Bahasa Melayu UI labels follow the current locale, and the returned summary keeps its captured language.

Workflow tests use controlled futures for duplicate submissions, back, cancellation, recovery and repeated retry, and the real mock for cases A–F. They cover long results in a narrow Dark-mode viewport with increased text scaling. Android Back is exercised through Flutter's test binding. Release exclusion is checked through the debug gate. Live inference, transport cancellation and maintenance dispatch remain outside this checkpoint.

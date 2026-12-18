# CampusFix triage controller

Checkpoint 3.6 adds a `ChangeNotifier` for one analysis lifecycle. The application layer can inject either service implementation through `TriageController(service: ...)`. The controller depends on the `TriageService` interface and leaves the injected service's lifetime to its owner.

| File | Responsibility |
| --- | --- |
| `lib/features/triage/triage_controller.dart` | Submission, retry, cancellation, reset, and disposal |
| `lib/features/triage/triage_state.dart` | Immutable snapshots and `TriageStatus` |
| `test/unit/triage/triage_state_test.dart` | Snapshot invariants and read-only fields |
| `test/unit/triage/triage_controller_test.dart` | Controlled asynchronous operations, lifecycle, and notifications |
| `test/unit/triage/triage_controller_integration_test.dart` | Results and typed failures from the actual mock |

## State and transitions

| Status | Payload |
| --- | --- |
| `idle` | No result or failure |
| `loading` | No result or failure. An accepted operation is pending. |
| `success` | The original contract-valid `TriageResult` |
| `failure` | A `TriageServiceFailure` identifier |
| `cancelled` | No result or failure. An active operation was logically invalidated. |

Named constructors enforce valid payload combinations. The success factory checks the existing `TriageContract` and retains the exact returned object. `requiresReview` reflects the result's `needsReview` value. Valid uncertain classifications and manual-review results are successful outcomes.

An accepted submission captures the validated `FaultReport` and requested `TriageLanguage`, assigns a new generation, and publishes loading before invoking the service. Success clears the submission reference. An expected typed failure publishes the service failure identifier and retains the original submission as retry context. Calls to `analyze` during loading complete immediately and leave the active report and language in place. Each accepted operation invokes the service at most once.

`canRetry` is true only for an active controller with a failure and a retained submission. `retry()` starts a new generation with the same report and language. The controller performs no automatic retry. A new accepted submission can use a different language, independently of any external locale changes. A future presentation layer will choose the summary language and guide users to Settings for configuration and authentication failures.

## Cancellation, reset, and stale work

Cancelling during loading increments the generation, discards retry context, and publishes cancelled. Cancelling in another state is a no-op. Reset returns to idle and releases the controller's submission and result. A repeated idle reset is a no-op.

Each asynchronous completion checks its generation and the disposal flag. A stale success or typed failure has no effect on the newer state, including while the newer operation is still loading. Logical cancellation does not guarantee that the underlying operation stops. It can finish while a newer analysis is active. Timeout enforcement and transport cancellation belong to concrete services.

An unexpected thrown error stays observable to the caller with its original stack. A current operation clears its retry context and returns to idle before rethrowing. A stale operation rethrows without changing the current state. A structurally invalid result is treated as a service programming defect and raises a StateError with a fixed message. Raw exceptions and stack traces are excluded from analysis state.

## Notifications, disposal, and ownership

Each meaningful transition publishes one notification. Ignored actions and stale completions leave listeners untouched. The controller checks the generation again after loading listeners return, so a listener can cancel or reset before service invocation. Reentrant actions publish their own transitions, and listeners read the current snapshot.

Disposal immediately invalidates work, releases controller-held submission and result references, and prevents further service invocations or state publications. If a listener initiates disposal, the controller defers Flutter's `super.dispose()` until the active notification dispatch unwinds. An already-started dispatch may finish. Calls to `analyze`, `retry`, `cancel`, `reset`, or `dispose` after logical disposal throw StateError. `state` reads as idle, and `canRetry` reads as false.

The controller retains report and language references in memory during loading and expected failure. Success, cancellation, reset, unexpected failure, and disposal release those references. An in-flight service may still hold its own copy after logical cancellation. The controller stores no reports, results, retry history, or diagnostic details on disk and performs no logging. Report drafts, navigation, configuration, and preferences belong to their existing owners.

Controlled completers cover notification order, duplicate handling, retry, reentrant invalidation, disposal, and late completion. Tests against the mock verify canonical routing, bilingual summary templates, manual-review success, and typed failures. Checkpoint 3.7 connects the Report form to the app-owned controller and Checkpoint 3.8 renders its state on a dedicated route. The debug preview still uses separate sample fixtures. See the [Report integration](report_integration.md).

# CampusFix architecture

## Checkpoint 4.8 live Report workflow

`CampusFixApp` owns the triage controller and selects the live API adapter for normal analysis. Settings and the adapter share the saved configuration repository. The adapter obtains a snapshot per attempt. The controller tracks elapsed time and signals client cancellation without changing the five-field result contract. [Live workflow integration](live_workflow_integration.md)

## Checkpoint 3.10 verification

The app composition owns one controller and selects the offline service. The final check covers both Android build modes, the bilingual dataset, and the UI regressions. See the [completion report](testing/phase_3_completion_report.md) and [Phase 4 handover](phase_4_handover.md).

## Checkpoint 3.9 evaluation

`test/fixtures/triage/classification_cases.json` defines independent canonical expectations for English, Malay and mixed-language reports. Service tests evaluate both summary preferences, while workflow tests use representative reports. See the [Phase 3 test plan](testing/phase_3_test_plan.md).

## Checkpoint 3.8 analysis route

`TriageAnalysisFlow` observes the app-owned controller on a single route above `AppShell`. The Report destination owns route entry and the editable draft. Retry changes the content in place. Completed exits reset analysis state after the route transition and reuse the existing destinations. See the [triage workflow](triage_workflow.md).

## Checkpoint 3.7 Report integration

The `CampusFixApp` state owns one `TriageController`, selects the normal zero-delay mock by default, and accepts an optional externally owned service at construction. `AppShell` passes the controller and explicit presentation configuration to its existing Report destination. `ReportScreen` validates and prepares a `FaultReport`, maps the locale at submission, and opens the analysis route for dedicated feedback. See the [Report integration](report_integration.md).

## Checkpoint 3.6 triage controller

`lib/features/triage/triage_controller.dart` injects `TriageService` and publishes immutable snapshots from `triage_state.dart`. Each accepted submission captures the original report and requested summary language. An operation generation guards asynchronous success, failure, and error cleanup. Cancel, reset, and disposal invalidate pending completions. The tests in `test/unit/triage/` use controlled futures and the actual mock service.

Checkpoint 3.8 presents analysis state on one dedicated route. See the [triage controller](triage_controller.md).

## Checkpoint 3.5 offline mock triage

`lib/services/mock_triage_service.dart` implements `TriageService` using the bounded English and Malay classifier, templates, and scenarios in `lib/services/mock/`. Normal responses use the existing routing table and pass through validated serialization and parsing. Failure scenarios are selected during construction. The optional delay defaults to zero.

`test/unit/services/mock_triage_service_test.dart` exercises the full service and the required dataset. `test/unit/services/mock/` covers classification and templates. The controller accepts the service through constructor injection. The app shell and debug preview keep their current paths. See the [mock service](mock_service.md).

## Checkpoint 3.4 triage service boundary

`lib/services/triage_service.dart` defines asynchronous analysis over validated reports and results. `triage_service_failure.dart`, `triage_service_exception.dart`, and `triage_failure_mapper.dart` expose typed operational failures and translate parser failures to `invalidResponse`. `lib/models/enums/triage_language.dart` defines the summary preference independently of Flutter.

The controller receives the service through its constructor. The composition layer will select the concrete implementation. The service boundary tests use a reusable fake in `test/support/fake_triage_service.dart` and service tests in `test/unit/services/`. See the [service contract](service_contract.md).

## Checkpoint 3.3 JSON boundary

`FaultReport.toJson()` in `lib/models/fault_report.dart` maps validated input to the report payload. In `lib/core/parsing/`, `triage_response_parser.dart` decodes model content and checks its schema before invoking `TriageContract`. `triage_result_serializer.dart` applies the same contract before encoding. `triage_parse_failure.dart` and `triage_parse_exception.dart` expose safe diagnostics. Tests live in `test/unit/parsing/`.

The Report form reaches the JSON boundary through the controller and mock service. The debug preview uses separate presentation fixtures. Future live transport will pass the extracted content string to the parser. See the [JSON contract](json_contract.md).

## Checkpoint 3.2 routing and structural validation

`lib/models/contracts/maintenance_routing_table.dart` is the authoritative domain lookup for provisional logical maintenance units. Its exhaustive category switch and exact string comparison keep routing independent of translations. Official campus department names remain subject to group confirmation.

`lib/models/contracts/triage_contract.dart` uses that lookup to validate typed `TriageResult` values and returns ordered, unmodifiable violations defined in `triage_contract_violation.dart`. Assignment, manual review and non-blank summary checks preserve the supplied result. The contract checks structure. Summary grounding still requires semantic judgment. The six existing debug result fixtures satisfy these structural rules in both locales. See the [classification contract](classification_contract.md) and tests in `test/unit/models/contracts/`.

## Checkpoint 3.1 domain models

Phase 3 is authorized through Checkpoint 3.10. Final Phase 2 manual QA is tracked independently by the user.

- `lib/models/fault_report.dart` defines an immutable input with required `String location` and `String report`. Construction trims surrounding whitespace and rejects either blank field with an `ArgumentError` that identifies the field without including user text. It preserves internal whitespace, line breaks, punctuation, and Unicode. Any non-blank description is accepted regardless of length or language.
- `lib/models/enums/fault_category.dart` defines `electrical`, `plumbing`, `facilities`, and `unknown`. `lib/models/enums/fault_priority.dart` defines `low`, `medium`, `high`, and `unknown`. The lowercase enum names are the canonical identifiers. `unknown` expresses uncertainty. The future parser must reject unsupported identifiers.
- `lib/models/triage_result.dart` defines an immutable typed output. Its constructor retains all supplied values. Validating a service response requires a separate boundary check.

| Dart property | Type | JSON field |
| --- | --- | --- |
| `category` | `FaultCategory` | `category` |
| `priority` | `FaultPriority` | `priority` |
| `assignedUnit` | `String?` | `assigned_unit` |
| `summary` | `String` | `summary` |
| `needsReview` | `bool` | `needs_review` |

The contract requires a null assigned unit for an unknown category and the approved unit for each known category. Either unknown classification requires manual review. A known category and priority can also require review. The summary must be non-empty and grounded in the original report. The JSON boundary applies the structural checks after decoding the response.

The models are pure Dart, independent of Flutter, localization, navigation, settings, storage, service communication, and preview controls. The offline mock uses explicit heuristics. Live inference and report persistence are deferred. Unit tests live in `test/unit/models/`.

`PreviewResult` and the presentation enums `TriageCategory` and `TriagePriority` temporarily duplicate the domain output fields and classifications. `ResultScreen` takes those presentation fields individually, and the Report form performs its own localized validation. Checkpoint 3.7 displays domain-backed inline feedback. Checkpoint 3.8 covers the dedicated result path. The debug preview still draws from fixed localized fixtures independently of the user draft.

## Checkpoint 2.9

`lib/main.dart` initializes Flutter bindings and supplies a `PreferencesService` to `CampusFixApp`. The root owns one `SettingsController` and listens for settings changes. The existing Flutter splash covers preference loading. The first Home frame uses the restored locale and theme, with a three-second read limit and English/System fallback on failure. The localized storage notice appears after startup.

After startup, one `AppShell` starts on Home and uses an `IndexedStack` to preserve tab state. Shortcuts and error recovery select the existing destination. The shell uses `PopScope` to return from Report or Settings to Home. Home follows the platform Back behavior. Android opts in to Flutter predictive Back callbacks through `android:enableOnBackInvokedCallback`.

`lib/features/home` presents the welcome, reporting action, informational categories, planned workflow and safety notice. `lib/features/report` owns the text controllers, focus nodes and validation state for the `location` and `report` fields. The shell retains the same Report screen for both entry points. Leaving Report dismisses the keyboard, and the draft stays in memory until the user confirms Clear or ends the session.

The Report form validates required text, prepares edge-trimmed strings, and submits to the offline mock while retaining the original multiline draft. `lib/features/triage` contains presentation widgets for processing, results and errors. Results receive the supplied category, priority, maintenance unit, summary and manual review status. The widgets display those values directly and localize known unit names for presentation.

`lib/features/triage/preview` provides six predefined results and five error cases. The debug-only entry opens one guarded route, which replaces its contents when a user selects an outcome or retries. No report text is passed to the fixture code. Cancel, Android Back and Edit return to Report. Recovery waits for the preview route's exit transition to finish and verifies the report route is still current before acting on the exit. A future asynchronous service will need to guard results after cancellation or disposal. The current preview runs without requests or timers.

`CampusFixApp` owns the `ServiceConfigController` and restores service configuration before opening the shell. The controller owns three draft text controllers and an optional immutable snapshot of the last valid save. It normalizes base URLs and trims token and model input before persistence. Invalid saves leave the previous snapshot available. Connection status derives from the snapshot, and an unsaved indicator compares the current draft to it.

### Preference storage

`lib/services/preferences_service.dart` uses `SharedPreferencesAsync` with Android's default DataStore backend. Language and appearance operations filter reads and resets to these two keys:

| Key | Values | Default |
| --- | --- | --- |
| `campusfix.locale` | `en`, `ms` | `en` |
| `campusfix.theme_mode` | `system`, `light`, `dark` | `system` |

Each invalid or missing value falls back independently. The controller applies changes in memory immediately and queues a snapshot of both preferences. Each operation completes before the next begins. A confirmed reset clears the approved keys after all earlier writes, restores English and System, and clears the session service form. The latest operation reports its result in the active language. A failed write leaves the current UI usable and does not establish that the new choices will survive restart.

The service configuration repository stores a non-secret URL and model record through the preferences service. It stores the corresponding token only through secure storage. Home and a blank report are recreated on process restart. The editor redacts its diagnostic description, disables token text assistance, and masks the value by default and after save or reset. See the [Checkpoint 4.5 storage design](secure_storage.md).

`lib/core/theme` contains the palette, spacing and Material 3 theme definitions. Shared widgets use the active theme. Screen strings come from generated `AppLocalizations`, with English and Bahasa Melayu resources in `lib/l10n`. The foundation preview is kept for regression tests of form text retention and local sample validation.

## Planned triage architecture

Later phases will separate the report screens, triage logic and service communication. The private AI service will use Open WebUI and Ollama in Docker over a private network. Phase 4 will append `/api/chat/completions` to the runtime base URL and send a POST request with Bearer authentication and the configured model identifier. The client will send `location` and `report`, decode the structured response, validate it against the assignment contract, and display the result. English and Bahasa Melayu are the planned report languages. See [project instructions](../AGENTS.md) for the response fields, routing table and credential handling.

The Home workflow describes planned triage. Live service integration and maintenance dispatch belong to later phases.

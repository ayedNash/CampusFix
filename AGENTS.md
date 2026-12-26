# CampusFix project instructions

## Project identity

- Course and option are ITT632 Mobile Computing and Option 1 (Campus Fault Report Triage).
- Use CampusFix as the application name, `campus_fix` as the Flutter package name, and `com.campusfix.campus_fix` as the Android package ID.
- Use the tagline “Report. Review. Route.” Use Material 3 and `#0F766E` as the primary brand colour when UI work is authorized.
- Target Android with Flutter and null-safe Dart. The baseline environment is Windows and VS Code with Git, workspace `C:\Projects\CampusFix`, Flutter SDK `C:\src\flutter`, Android SDK `C:\src\Android\Sdk`, and the Pixel 7 emulator on Android 16 (API 36).

## Product requirements

CampusFix is a task-specific mobile app for campus facility fault triage. It accepts a campus user's location and fault description. The AI service classifies and prioritizes the report, summarizes its contents, and routes it to a maintenance unit. Keep the experience focused on fault reports and exclude general-purpose chat.

### Input and response contract

- Require `location` and `report` as non-empty strings. Validate both fields before submitting a report.
- Require the response to be a JSON object with all five fields and validate their types before displaying it. Reject unsupported categories and priorities.

| Field | Required type and values |
| --- | --- |
| `category` | String. One of `electrical`, `plumbing`, `facilities`, `unknown`. |
| `priority` | String. One of `low`, `medium`, `high`, `unknown`. |
| `assigned_unit` | String matching the agreed routing table for a known category. JSON `null` for `unknown`. |
| `summary` | Non-empty string grounded in the original fault report. Preserve source facts and omit any details the user did not supply. |
| `needs_review` | JSON boolean. Must be `true` when `category` or `priority` is `unknown`. |

### Proposed maintenance routing

Confirm these assignments with the group before treating them as final.

| Category | `assigned_unit` |
| --- | --- |
| `electrical` | `Electrical Maintenance` |
| `plumbing` | `Plumbing Maintenance` |
| `facilities` | `Facilities Maintenance` |
| `unknown` | `null` |

## Planned client and service architecture

- Separate Flutter UI, business logic, and service communication. The planned service uses Open WebUI and Ollama in Docker containers and is reachable over a private network.
- When live integration is authorized, use `POST /api/chat/completions` with `Authorization: Bearer <token>`. Allow the service URL and API token to be configured at runtime.
- Extract `choices[0].message.content`. Decode and validate the structured JSON response before showing its contents.
- Handle loading, timeouts, unreachable hosts, authentication failures, and invalid AI responses.

## Development standards

- Follow Flutter and Dart conventions. Keep code readable, modular, and testable, with meaningful file, class, and variable names. Minimize dependencies and document important architectural decisions.
- Keep real API tokens out of source code, build-time configuration, logs, shared output, and commits. Use placeholders in shared examples and keep local configuration and credentials ignored by Git.
- Limit changes to relevant project files. Obtain approval before modifying files outside the CampusFix workspace or changing the existing Android build configuration. Leave the installed Flutter and Android SDK files untouched. Keep Flutter, Dart, Gradle, and Android SDK components at the existing versions during Phase 1.
- Preserve Git history. Do not make destructive Git changes or commit or push automatically.
- Execute any command or test before reporting it as successful. Report actual results, warnings, and blockers.

## Phase authorization

Implement only the phase and checkpoint explicitly authorized by the user. Stop after completing the authorized checkpoint and wait for explicit approval before advancing. Checkpoint 4.8 is authorized and Checkpoint 4.7 is explicitly deferred. Final Phase 2 manual QA is tracked independently by the user.

| Phase | Scope |
| --- | --- |
| 1 | Project foundation and environment setup |
| 2 | UI/UX, branding, navigation, and screens |
| 3 | Mock service, application logic, structured data models, and validation |
| 4 | Live AI service integration, authentication, and private connectivity |
| 5 | Testing, documentation, demonstration, and final submission |

During Phase 1, preserve the Flutter counter app and its default widget test. Limit work to inspecting the project and Git baseline, verifying Flutter, Dart, the Android toolchain and testing devices, updating the project documentation, and reviewing ignore rules for local settings and credentials. Do not build CampusFix screens, data models, or service classes, implement mock or live services, or set up Docker, Open WebUI, Ollama, or Tailscale. Preserve the baseline dependencies and Android build configuration.

Run `flutter pub get`, `flutter analyze`, and `flutter test`, then review the final Git diff. Report completed work, files created and modified, commands and results, warnings or blockers, Git working tree status, remaining tasks, and whether Phase 1 is ready for approval.

## Phase 2 foundation

- Use the global Material 3 light and dark themes in `lib/core/theme`. Default to System appearance and English. Support English and Bahasa Melayu, including the localized tagline “Lapor. Semak. Salur.”
- Use `AppLocalizations` for user-facing copy. Update both ARB files, run `flutter gen-l10n`, and include the generated files with translation changes. Keep API fields, enum values and routing identifiers in English.
- Use one `SettingsController` for language and appearance. Apply changes immediately and serialize automatic saves through `PreferencesService` using `SharedPreferencesAsync`. The language and appearance operations own only `campusfix.locale` (`en` or `ms`) and `campusfix.theme_mode` (`system`, `light`, or `dark`).
- Restore preferences before showing Home. Use English and System when stored values are missing or invalid, and fall back with localized feedback if the startup read fails or times out. Preserve entered text when settings change. Keep unsaved service drafts, report drafts, triage state and the selected tab in session memory.
- The application shell owns the localized Home, Report and Settings navigation. The foundation preview is retained for component and local validation regression tests. See [architecture](docs/architecture.md) and [UI design](docs/ui_design.md).
- Keep the Report draft in memory for the app session. Require non-blank `location` and `report`, trim their edges for the prepared values, and preserve what the user typed. Analyze validates the draft before submission. Clear requires confirmation and resets both fields and their feedback.
- Keep the Checkpoint 2.7 processing, result, and error screens presentation-only. Restrict the explicitly labelled sample workflow to debug builds and keep its fixtures separate from report drafts. Display the supplied result fields and treat unknown category or priority as a review state in the fixtures.
- Keep the Settings configuration draft separate from the last validated save. Validate an HTTP or HTTPS base URL, an API token, and a model identifier before replacing a save. Keep the token masked by default, use dummy credentials for development, and keep token values out of diagnostics, source files, and screenshots.
- Settings displays Not Configured or Configured — Not Tested. Keep Test Connection disabled until Checkpoint 4.7. Confirm before resetting Settings, restore English and System, and preserve the Report draft.
- Within the shell, Android Back from Report or Settings selects Home and preserves the tab state. Back on Home follows Android behavior. Back dismisses the current preview or dialog first. The preview uses one route and returns to the existing Report or Settings tab.
- Checkpoint 2.10 requires explicit approval and its own brief. Production response validation, mock services, live requests, connection testing, and secure token storage belong to their authorized phases.

## Phase 3 domain models

- Checkpoint 3.1 adds pure Dart models in `lib/models/` and unit tests in `test/unit/models/`. `FaultReport` trims the edges of required `location` and `report` strings and rejects blank values without exposing input in errors.
- Use the canonical lowercase `FaultCategory` and `FaultPriority` enum names. `TriageResult` stores the supplied typed fields, including nullable `assignedUnit`. Checkpoint 3.2 centralizes provisional routing in `lib/models/contracts/maintenance_routing_table.dart` and validates typed output in `triage_contract.dart`, with identifiers in `triage_contract_violation.dart`. Confirm official department names with the group. See the [classification contract](docs/classification_contract.md).
- Checkpoint 3.3 adds `FaultReport.toJson()` and strict response parsing and validated result serialization in `lib/core/parsing/`. Keep diagnostics limited to trusted identifiers. See the [JSON contract](docs/json_contract.md).
- Checkpoint 3.4 adds `lib/services/triage_service.dart` with typed failures, safe parser failure mapping, and an explicit summary language defined in `lib/models/enums/triage_language.dart`. The controller receives the service through constructor injection. See the [service contract](docs/service_contract.md).
- Checkpoint 3.5 adds the deterministic offline `MockTriageService` in `lib/services/mock_triage_service.dart`. Its rules and templates in `lib/services/mock/` reuse canonical routing, validated serialization, and parsing. Identify the service as simulated when UI integration is authorized. See the [mock service](docs/mock_service.md).
- Checkpoint 3.6 adds `lib/features/triage/triage_controller.dart` and immutable state in `triage_state.dart`. Use generation checks for logical cancellation and stale completions. See the [triage controller](docs/triage_controller.md).
- Checkpoint 3.7 connects the Report form to the app-owned controller and clearly labelled offline mock with inline feedback. Keep the debug preview separate. Checkpoint 3.8 uses one state-driven route above the existing shell for processing, results and errors. Checkpoint 3.9 preserves a versioned bilingual test dataset and separately reports mismatches in proposed wording. Checkpoint 3.10 runs the final architecture, privacy, coverage and Android build audit. Use `flutter analyze`, `flutter test --coverage`, and both APK build modes for verification. Keep evidence sanitized. User acceptance and explicit approval are required before Phase 4. See the [completion report](docs/testing/phase_3_completion_report.md). See the [Phase 3 test plan](docs/testing/phase_3_test_plan.md). See the [Report integration](docs/report_integration.md).

## Phase 4 API preparation

- Checkpoint 4.4 adds a versioned classification prompt and pure Dart non-streaming request and response handling. Build request data from the validated report, explicit summary language and runtime model ID. Validate the first completion's content through the strict triage parser and use safe failure identifiers. See the [prompt](docs/ai_classification_prompt.md), [API contract](docs/api_integration.md) and [handover](docs/phase_4_handover.md).
- Checkpoint 4.5 stores the base URL and model in a revisioned non-secret record and the bound API token in platform secure storage. Validate and match both records before publishing restored configuration. Confirm saved token reuse for changed destinations. Reset only owned keys, preserve report drafts and expose safe localized recovery guidance. See [secure storage](docs/secure_storage.md).
- Checkpoint 4.6 adds the opt-in HTTP adapter with saved configuration snapshots, strict responses, bounded deadlines, per-request client ownership and redirect rejection. HTTPS is the default. Debug accepts validated HTTP base URLs saved in Settings. Profile and release require HTTPS. Keep actual hosts and credentials out of source and diagnostics. See [live service architecture](docs/live_service_architecture.md).
- Checkpoint 4.8 binds Report to the live adapter and shares the validated saved configuration repository with Settings. Keep the draft in memory, preserve retry snapshots, measure actual elapsed time outside the classification JSON and cancel stale UI work. Test Connection stays disabled. Keep the offline mock available through explicit test injection. See [live workflow integration](docs/live_workflow_integration.md).

## Branding and startup

- The official CampusFix mark is the original white campus building and maintenance wrench on teal. Reuse the existing assets, launcher icon, and shared `CampusFixLogo` widget.
- Edit the SVG masters and rerun `assets/branding/export_branding.ps1` to refresh the Flutter PNG, legacy launcher PNGs and Android vectors. See [UI design](docs/ui_design.md) for the export command and resource locations.
- Use the native Android splash for cold startup. Display the Flutter startup screen only while real initialization is pending, then open Home in the application shell. Retain the localized English and Bahasa Melayu taglines.

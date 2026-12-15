# CampusFix architecture

## Checkpoint 2.9

`lib/main.dart` initializes Flutter bindings and supplies a `PreferencesService` to `CampusFixApp`. The root owns one `SettingsController` and listens for settings changes. The existing Flutter splash covers preference loading. The first Home frame uses the restored locale and theme, with a three-second read limit and English/System fallback on failure. The localized storage notice appears after startup.

After startup, one `AppShell` starts on Home and uses an `IndexedStack` to preserve tab state. Shortcuts and error recovery select the existing destination. The shell uses `PopScope` to return from Report or Settings to Home. Home follows the platform Back behavior. Android opts in to Flutter predictive Back callbacks through `android:enableOnBackInvokedCallback`.

`lib/features/home` presents the welcome, reporting action, informational categories, planned workflow and safety notice. `lib/features/report` owns the text controllers, focus nodes and validation state for the `location` and `report` fields. The shell retains the same Report screen for both entry points. Leaving Report dismisses the keyboard, and the draft stays in memory until the user confirms Clear or ends the session.

The Report form validates required text, prepares edge-trimmed strings, and shows local confirmation while retaining the original multiline draft. `lib/features/triage` contains presentation widgets for processing, results and errors. Results receive the supplied category, priority, maintenance unit, summary and manual review status. The widgets display those values directly and localize known unit names for presentation.

`lib/features/triage/preview` provides six predefined results and five error cases. The debug-only entry opens one guarded route, which replaces its contents when a user selects an outcome or retries. No report text is passed to the fixture code. Cancel, Android Back and Edit return to Report. Recovery waits for the preview route's exit transition to finish and verifies the report route is still current before acting on the exit. A future asynchronous service will need to guard results after cancellation or disposal. The current preview runs without requests or timers.

`SettingsScreen` owns a `ServiceConfigController` for the lifetime of the shell destination. The controller owns three draft text controllers and an optional immutable snapshot of the last valid save. It normalizes base URLs and trims token and model input before replacing that snapshot. Invalid saves leave the previous snapshot available. Connection status derives from the snapshot, and an unsaved indicator compares the current draft to it.

### Preference storage

`lib/services/preferences_service.dart` uses `SharedPreferencesAsync` with Android's default DataStore backend. The service filters reads and resets to the same two keys and accepts only these stored values:

| Key | Values | Default |
| --- | --- | --- |
| `campusfix.locale` | `en`, `ms` | `en` |
| `campusfix.theme_mode` | `system`, `light`, `dark` | `system` |

Each invalid or missing value falls back independently. The controller applies changes in memory immediately and queues a snapshot of both preferences. Each operation completes before the next begins. A confirmed reset clears the approved keys after all earlier writes, restores English and System, and clears the session service form. The latest operation reports its result in the active language. A failed write leaves the current UI usable and does not establish that the new choices will survive restart.

The storage service never receives the API token, URL, model identifier, report input, triage state, or tab selection. The Home destination, blank report, and unconfigured service are recreated on process restart.

Token values exist in session memory only. The editing controller redacts its diagnostic description. The UI masks the token by default and after a save, disables text assistance, and clears the draft and saved reference on reset. Secure token storage and connection testing are Phase 4 work.

`lib/core/theme` contains the palette, spacing and Material 3 theme definitions. Shared widgets use the active theme. Screen strings come from generated `AppLocalizations`, with English and Bahasa Melayu resources in `lib/l10n`. The foundation preview is kept for regression tests of form text retention and local sample validation.

## Planned triage architecture

Later phases will separate the report screens, triage logic and service communication. The private AI service will use Open WebUI and Ollama in Docker over a private network. Phase 4 will append `/api/chat/completions` to the runtime base URL and send a POST request with Bearer authentication and the configured model identifier. The client will send `location` and `report`, decode the structured response, validate it against the assignment contract, and display the result. English and Bahasa Melayu are the planned report languages. See [project instructions](../AGENTS.md) for the response fields, routing table and credential handling.

The Home workflow describes planned triage. Live service integration and maintenance routing belong to later phases.

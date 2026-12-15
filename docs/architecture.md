# CampusFix architecture

## Checkpoint 2.8

`lib/main.dart` starts `CampusFixApp`. The application root owns a `SettingsController` and uses a `ListenableBuilder` to apply its locale and appearance to `MaterialApp`. The controller defaults to English and system appearance, rejects unsupported locales, and notifies listeners only when a setting changes.

After startup, `CampusFixApp` renders a single `AppShell`. The shell owns the selected destination and uses an `IndexedStack` to preserve each destination's widget state. Report and Settings shortcuts select a destination in the shell. Theme and locale changes rebuild the inherited configuration while preserving the selected destination. Preference persistence and final navigation are planned for Checkpoint 2.9.

`lib/features/home` presents the welcome, reporting action, informational categories, planned workflow and safety notice. `lib/features/report` owns the text controllers, focus nodes and validation state for the `location` and `report` fields. The shell retains the same Report screen for both entry points. Leaving Report dismisses the keyboard, and the draft stays in memory until the user confirms Clear or ends the session.

The Report form validates required text, prepares edge-trimmed strings, and shows local confirmation while retaining the original multiline draft. `lib/features/triage` contains presentation widgets for processing, results and errors. Results receive the supplied category, priority, maintenance unit, summary and manual review status. The widgets display those values directly and localize known unit names for presentation.

`lib/features/triage/preview` provides six predefined results and five error cases. The debug-only entry opens one guarded route, which replaces its contents when a user selects an outcome or retries. No report text is passed to the fixture code. Cancel, Android Back and Edit return to the existing Report screen. Home and Settings actions select tabs through the shell. The processing screen is a presentation for future asynchronous work. The current route has no requests or timers.

`SettingsScreen` owns a `ServiceConfigController` for the lifetime of the shell destination. The controller owns three draft text controllers and an optional immutable snapshot of the last valid save. It normalizes base URLs and trims token and model input before replacing that snapshot. Invalid saves leave the previous snapshot available. Connection status derives from the snapshot, and an unsaved indicator compares the current draft to it.

`SettingsController` continues to own language and appearance. Applying preferences keeps the active tab, report draft, and service configuration. Confirmed reset clears Settings state and restores English and System. The report has its own controllers and is unaffected.

Token values exist in session memory only. The editing controller redacts its diagnostic description. The UI masks the token by default and after a save, disables text assistance, and clears the draft and saved reference on reset. Secure token storage and connection testing are Phase 4 work.

`lib/core/theme` contains the palette, spacing and Material 3 theme definitions. Shared widgets use the active theme. Screen strings come from generated `AppLocalizations`, with English and Bahasa Melayu resources in `lib/l10n`. The foundation preview is kept for regression tests of form text retention and local sample validation.

## Planned triage architecture

Later phases will separate the report screens, triage logic and service communication. The private AI service will use Open WebUI and Ollama in Docker over a private network. Phase 4 will append `/api/chat/completions` to the runtime base URL and send a POST request with Bearer authentication and the configured model identifier. The client will send `location` and `report`, decode the structured response, validate it against the assignment contract, and display the result. English and Bahasa Melayu are the planned report languages. See [project instructions](../AGENTS.md) for the response fields, routing table and credential handling.

The Home workflow describes planned triage. Live service integration and maintenance routing belong to later phases.

# CampusFix architecture

## Checkpoint 2.6

`lib/main.dart` starts `CampusFixApp`. The application root owns a `SettingsController` and uses a `ListenableBuilder` to apply its locale and appearance to `MaterialApp`. The controller defaults to English and system appearance, rejects unsupported locales, and notifies listeners only when a setting changes.

After startup, `CampusFixApp` renders a single `AppShell`. The shell owns the selected destination and uses an `IndexedStack` to preserve each destination's widget state. Report and Settings shortcuts select a destination in the shell. Theme and locale changes rebuild the inherited configuration while preserving the selected destination. Preference persistence and final navigation are planned for Checkpoint 2.9.

`lib/features/home` presents the welcome, reporting action, informational categories, planned workflow and safety notice. `lib/features/report` owns the text controllers, focus nodes and validation state for the `location` and `report` fields. The shell retains the same Report screen for both entry points. Leaving Report dismisses the keyboard, and the draft stays in memory until the user confirms Clear or ends the session.

The Report form validates required text, prepares edge-trimmed strings, and shows local confirmation while retaining the original multiline draft. Checkpoint 2.7 is planned to add processing and result presentation. Service calls and triage models remain in later phases. `lib/features/settings` contains interim controls and the shared settings controller, with the full Settings screen planned for Checkpoint 2.8.

`lib/core/theme` contains the palette, spacing and Material 3 theme definitions. Shared widgets use the active theme. Screen strings come from generated `AppLocalizations`, with English and Bahasa Melayu resources in `lib/l10n`. The foundation preview is kept for regression tests of form text retention and local sample validation.

## Planned triage architecture

Later phases will separate the report screens, triage logic and service communication. The private AI service will use Open WebUI and Ollama in Docker over a private network. The client will send `location` and `report`, decode the structured response, validate it against the assignment contract, and display the result. English and Bahasa Melayu are the planned report languages. See [project instructions](../AGENTS.md) for the response fields, routing table and credential handling.

The Home workflow describes planned triage. Live service integration and maintenance routing belong to later phases.

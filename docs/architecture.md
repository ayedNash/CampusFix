# CampusFix architecture

## Checkpoint 2.3

`lib/main.dart` starts `CampusFixApp`. The application root owns a `SettingsController` and uses a `ListenableBuilder` to apply its locale and appearance to `MaterialApp`. The controller defaults to English and system appearance, rejects unsupported locales, and notifies listeners only when a setting changes.

The preview owns its form and text controllers. The application keeps the preview in the same widget tree position, so locale and theme updates preserve form input. Settings and sample input live in memory for the current app session. Preference storage is planned for Checkpoint 2.9.

`lib/core/theme` contains the palette, spacing and Material 3 theme definitions. Shared widgets use the active theme. Preview strings come from generated `AppLocalizations`, with English and Bahasa Melayu resources in `lib/l10n`.

## Planned triage architecture

Later phases will separate the report screens, triage logic and service communication. The private AI service will use Open WebUI and Ollama in Docker over a private network. The client will send `location` and `report`, decode the structured response, validate it against the assignment contract, and display the result. English and Bahasa Melayu are the planned report languages. See [project instructions](../AGENTS.md) for the response fields, routing table and credential handling.

The preview checks only whether the sample fields contain text. Navigation, final screens, triage and service integration belong to later checkpoints or phases.

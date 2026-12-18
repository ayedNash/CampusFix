# CampusFix Report integration

Checkpoint 3.7 connects Analyze Report to deterministic offline mock triage and originally displayed feedback within the Report tab. The app performs rule-based classification with bilingual templates. Checkpoint 3.8 replaces inline feedback with one dedicated route. See the [triage workflow](triage_workflow.md). Settings remains available for local service configuration, with Test Connection disabled.

## Composition and lifetime

`CampusFixApp` in `lib/app/app.dart` captures the optional `triageService` and mock presentation configuration in `initState`. It selects the normal, zero-delay `MockTriageService` by default and always identifies that default as mock analysis. An injected service can opt into non-mock presentation. To change the implementation for an existing app instance, mount a new app state. The app owns one `TriageController` and disposes it when the app state is removed. An injected service remains owned by its caller.

`lib/app/app_shell.dart` passes the controller and presentation mode to Report. The shell retains one Report destination in its existing indexed stack. Tab, theme, locale, and ordinary rebuilds reuse the controller and editable draft. The dedicated route sits above the existing tabs. Completion replaces its content without changing the selected tab. Android Back returns to the existing Report destination.

## Submission and feedback

`lib/features/report/report_screen.dart` owns the editable text and focus controllers and uses the existing localized non-blank field validators. After successful validation, it constructs `FaultReport` from the raw field values. The model trims the edges of the submitted snapshot while the editable text, Unicode, punctuation, and internal whitespace stay intact. The submission maps `ms` to `TriageLanguage.malay`, and `en` or an unsupported code to `TriageLanguage.english`.

The form observes the controller and disables Analyze, both fields, and Clear while the analysis route is active. The dedicated Processing screen exposes an indeterminate progress bar and Cancel Analysis while the request is pending. The controller also suppresses duplicate submissions. A zero-delay mock can complete between frames. Retry uses the captured report and summary language. The surrounding interface follows the current locale.

The dedicated result screen renders the service's category, priority, maintenance unit, summary, and review status. An unknown category displays the localized unassigned label. Valid uncertain results remain successes, and known assignments are retained when priority is unknown. The result identifies mock analysis and says that no ticket was submitted. Status uses icons and text, a live region, wrapping labels, and the existing Material 3 theme.

All seven typed failures have safe localized feedback. Mock failures are presented as simulated and allow explicit retry. Configuration and authentication failures outside mock presentation direct users to Settings. The controller's existing policy keeps unexpected defects observable. Raw exceptions and service response bodies are excluded from feedback.

## Drafts and preview

Cancel logically invalidates the request, restores form interaction, and keeps the editable draft. Underlying work can still finish, and stale completions are ignored. Editing either input invalidates existing feedback and retry context. Confirmed Clear resets the form and controller. Dismissing the confirmation keeps both. Reports, results, and retry state stay in memory for the session.

The debug preview remains a separate flow using fixed sample data. It is available after a valid submission while analysis is inactive and never substitutes sample results for controller output. Its existing New Report action uses the same explicit Clear confirmation. Release-mode development displays the labelled mock analysis independently of the preview.

## Coverage and limits

`test/report_submission_test.dart` verifies real app submission using controlled futures and the actual mock cases A–F. Existing Report and preview tests cover input errors, the counter, tab retention, debug navigation, and narrow layouts with the keyboard and increased text scaling. The mock requires no URL, credentials, model configuration, or network. It performs no live inference or maintenance dispatch. Final Phase 2 manual QA continues to be tracked independently.

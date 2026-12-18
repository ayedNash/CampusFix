# CampusFix

**Report. Review. Route.**

CampusFix is an Android application for ITT632 Mobile Computing, Option 1 (Campus Fault Report Triage). A campus user enters a location and describes a facility fault. The planned AI service classifies and prioritizes the fault, summarizes the submitted report, routes it to the appropriate maintenance unit, and flags cases that need human review. CampusFix is scoped to facility fault triage and excludes general-purpose chat.

## Technology and planned architecture

- **Mobile app** uses Flutter, null-safe Dart, and Material 3 with primary colour `#0F766E`.
- **Private AI service** uses Open WebUI and Ollama in Docker containers. The Android app reaches Open WebUI over a private network and sends an authenticated `POST /api/chat/completions` request. The service URL and Bearer token will be configurable at runtime.
- **Response handling** extracts `choices[0].message.content`, decodes it as JSON, and validates `category`, `priority`, `assigned_unit`, `summary`, and `needs_review` before display. The summary must reflect the submitted report. Unknown categories or priorities require human review, and an unknown category has no assigned unit. The maintenance routing table is provisional pending group confirmation.

## Development environment

| Item | Project baseline |
| --- | --- |
| Host and workspace | Windows, `C:\Projects\CampusFix` |
| Editor and version control | Visual Studio Code with Flutter and Dart extensions, Git |
| Flutter SDK | `C:\src\flutter`, Flutter 3.50.3 stable |
| Dart SDK | Dart 3.14.3, bundled with Flutter |
| Android SDK | `C:\src\Android\Sdk` |
| Test device | Pixel 7 emulator, Android 16 (API 36) |
| Flutter package | `campus_fix` |
| Android application ID | `com.campusfix.campus_fix` |

## Install and run

1. Install the project baseline Flutter SDK, Android Studio with the Android SDK and emulator, and Git. Add the Flutter SDK `bin` directory to `PATH`. Set `ANDROID_HOME` to your local Android SDK path. If `flutter doctor -v` reports pending Android SDK licences, run `flutter doctor --android-licenses` and review them.
2. Open the project root in VS Code. In PowerShell, verify the toolchain and resolve the project's dependencies.

   ```powershell
   flutter doctor -v
   flutter pub get
   flutter gen-l10n
   ```

3. Start the Pixel 7 Android 16 (API 36) virtual device in Android Studio Device Manager. Use the Android device ID reported by Flutter, such as `emulator-5554`, in the run command.

   ```powershell
   flutter devices
   flutter run -d emulator-5554
   ```

4. Run static analysis and the widget and regression tests.

   ```powershell
   flutter analyze
   flutter test
   ```

## Development phases

| Phase | Scope |
| --- | --- |
| 1 | Project foundation and environment verification |
| 2 | UI/UX, Material 3 branding, navigation, and application screens |
| 3 | Mock service, application logic, structured data models, and validation |
| 4 | Live AI service integration, authentication, and private connectivity |
| 5 | Testing, documentation, demonstration, and final submission |

## Security guidelines

- Keep real API tokens out of source, build-time configuration, logs, screenshots, and commits. For live integration, supply the service URL and token at runtime and keep credentials local.
- Keep local environment and secret files out of Git. Use placeholder values in any shared configuration examples.
- Use the private network and Bearer authentication for live API requests. Validate every service response before displaying it.

## Current status

Phase 2, Checkpoint 2.9 restores saved language and appearance at startup and always opens Home. Settings automatically saves the selected language and appearance in Android DataStore. When preference storage fails, the app shows localized feedback and remains usable for the session.

Enter a service base URL such as `https://campusfix.example`, a dummy API token, and a model identifier in Settings. **Save Settings** validates the three fields and keeps the last valid save in session memory. HTTP shows an encryption warning. **Configured — Not Tested** means local validation passed. **Test Connection** is disabled.

**Reset Settings** asks before clearing session service configuration and restoring English and System. It also removes the two saved preference keys. Report drafts survive Settings changes, Back navigation, and reset within a session. Restarting the process clears the report draft, service configuration, and tab selection.

In a debug build, analyze a valid report and tap **Open UI Preview** to choose a predefined result or error. Android Back closes the preview and returns to the original report. Connection, authentication, and configuration errors can open the same Settings tab. Back from Report or Settings selects Home. Development release builds also provide labelled offline mock analysis.

Phase 3 authorization covers Checkpoint 3.9. The pure Dart code in `lib/models/contracts/` defines provisional maintenance routing and validates typed results for exact assignment, required review, and non-blank summaries. Official department names remain subject to group confirmation. The Report form submits to the offline mock and opens the dedicated processing, result and error presentations on one route. The debug preview uses separate sample fixtures. Final Phase 2 manual QA is being handled independently by the user. The pure Dart code in `lib/core/parsing/` parses strict JSON responses and encodes validated results. `FaultReport.toJson()` provides the report payload. The pure Dart `TriageService` boundary in `lib/services/` defines async analysis, a summary language preference, and typed service failures. `MockTriageService` provides deterministic offline classification, English and Bahasa Melayu summary templates, and controlled failure scenarios for development. `TriageController` manages immutable analysis state, explicit retry, and logical cancellation using an injected service. Checkpoint 3.9 evaluates the bilingual mock dataset and reports measured results. Checkpoint 3.10 requires explicit approval. See the [Phase 3 results](docs/testing/phase_3_test_results.md). See the [triage workflow](docs/triage_workflow.md). See the [Report integration](docs/report_integration.md). See the [triage controller](docs/triage_controller.md). See the [mock service](docs/mock_service.md). See the [classification contract](docs/classification_contract.md), [JSON contract](docs/json_contract.md), and [service contract](docs/service_contract.md).

The official CampusFix logo remains the original campus building and maintenance wrench from Checkpoint 2.4. Home reuses the logo and the native Android splash. The localized tagline is **Report. Review. Route.** in English and **Lapor. Semak. Salur.** in Bahasa Melayu. Find the existing masters, exports, and launcher resources in the [UI design](docs/ui_design.md).

Edit matching translation keys in `lib/l10n/app_en.arb` and `lib/l10n/app_ms.arb`, then run `flutter gen-l10n` and include the generated Dart files with the change. [Project instructions](AGENTS.md) · [Architecture](docs/architecture.md) · [UI design](docs/ui_design.md)

## Verify preferences on Android

1. Enter a sample report and dummy service configuration. Choose Bahasa Melayu and Dark and wait for the save confirmation.
2. Run `adb shell am force-stop com.campusfix.campus_fix`. Use `adb shell pidof com.campusfix.campus_fix` to confirm the process stopped. Launch CampusFix again from the launcher.
3. Check that Home opens in Malay with Dark appearance. Open Report and Settings and check for empty form fields and the **Belum Dikonfigurasi** status.
4. Confirm **Tetapkan Semula Tetapan**, wait for the reset confirmation, and repeat the process restart. Check for English and System. Press Android Back from Report or Settings to check that it returns to Home with drafts intact within the session.

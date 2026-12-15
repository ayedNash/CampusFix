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

Phase 2, Checkpoint 2.7 adds bilingual processing, triage result, and recovery screens. Open **Report a Fault**, enter a campus location and fault description, and tap **Analyze Report** to check both fields locally. In a debug build, **Open UI Preview** then opens the processing screen. Choose a predefined result or error and tap **Show Sample Outcome**. The preview uses its own sample reports and keeps the actual draft in memory.

The result displays category, priority, suggested maintenance unit, summary, and manual review status. The error screens offer recovery actions appropriate to each error type. Returning from the preview, opening Settings, and retrying preserve the report. **Report Another Fault** asks before clearing the draft. Release builds provide the existing local validation confirmation. The draft and preferences reset when the app restarts.

Checkpoint 2.8 covers the full Settings screen and requires explicit approval. Classification, response validation, and service integration are scheduled for later phases.

The official CampusFix logo remains the original campus building and maintenance wrench from Checkpoint 2.4. Home reuses the logo and the native Android splash. The localized tagline is **Report. Review. Route.** in English and **Lapor. Semak. Salur.** in Bahasa Melayu. Find the existing masters, exports, and launcher resources in the [UI design](docs/ui_design.md).

Edit matching translation keys in `lib/l10n/app_en.arb` and `lib/l10n/app_ms.arb`, then run `flutter gen-l10n` and include the generated Dart files with the change. [Project instructions](AGENTS.md) · [Architecture](docs/architecture.md) · [UI design](docs/ui_design.md)

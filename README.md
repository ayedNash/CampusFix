# CampusFix

**Report. Review. Route.**

CampusFix is an Android application for ITT632 Mobile Computing, Option 1 (Campus Fault Report Triage). A campus user enters a location and describes a facility fault. The planned AI service classifies and prioritizes the fault, summarizes the submitted report, routes it to the appropriate maintenance unit, and flags cases that need human review. CampusFix is scoped to facility fault triage and excludes general-purpose chat.

## Technology and planned architecture

- **Mobile app** uses Flutter, null-safe Dart, and Material 3 with primary colour `#0F766E`.
- **Private AI service** uses Open WebUI and Ollama over Tailscale. The Android and Web clients send an authenticated `POST /api/chat/completions` request using a runtime service URL and Bearer token.
- **Response handling** extracts `choices[0].message.content` and validates `category`, `priority`, `assigned_unit`, `summary`, and `needs_review`. The summary must reflect the submitted report. Unknown categories or priorities require human review, and an unknown category has no assigned unit. The maintenance routing table is provisional pending group confirmation.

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
   flutter test --coverage
   flutter build apk --debug
   flutter build apk --release
   ```

   APKs are generated under `build/app/outputs/flutter-apk/`. The current release build uses debug signing for local verification. See the [Phase 4 handover](docs/phase_4_handover.md) for the future live integration.

### Run in Chrome with Open WebUI

Run these commands from the project root.

```powershell
flutter pub get
flutter run -d chrome
```

For a shared Open WebUI server, connect to the tailnet and use the HTTPS URL provided by the server operator, such as `https://your-server.your-tailnet.ts.net`. If you host Open WebUI yourself, enable MagicDNS and HTTPS certificates for the tailnet, then run `tailscale serve --bg http://127.0.0.1:3000` on the Open WebUI host. Use the URL shown by `tailscale serve status`. [Tailscale Serve setup](https://tailscale.com/docs/features/tailscale-serve)

1. Open **Settings** and enter the HTTPS base URL, your Open WebUI API token and the model ID provided by the server operator, such as `campusfix-ai`.
2. Select **Save Settings**, then open **Report**, enter a location and description, and select **Analyze Report**. CampusFix adds `/api/chat/completions` to the base URL.

## Security guidelines

- Keep real API tokens out of source, build-time configuration, logs, screenshots, and commits. For live integration, supply the service URL and token at runtime and keep credentials local.
- Keep local environment and secret files out of Git. Use placeholder values in any shared configuration examples.
- Use the private network and Bearer authentication for live API requests. Validate every service response before displaying it.

## Verify preferences on Android

1. Enter a sample report and dummy service configuration. Choose Bahasa Melayu and Dark and wait for the save confirmation.
2. Run `adb shell am force-stop com.campusfix.campus_fix`. Use `adb shell pidof com.campusfix.campus_fix` to confirm the process stopped. Launch CampusFix again from the launcher.
3. Check that Home opens in Malay with Dark appearance. Report starts empty. Settings restores the saved address and model, masks the token and displays **Dikonfigurasi — Belum Diuji**.
4. Confirm **Tetapkan Semula Tetapan**, wait for the reset confirmation, and repeat the process restart. Check for English and System. Press Android Back from Report or Settings to check that it returns to Home with drafts intact within the session.

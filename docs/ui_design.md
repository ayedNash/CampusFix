# CampusFix UI design

## Home and navigation

CampusFix uses a teal Material 3 palette anchored by `#0F766E`. Light and dark colour schemes control text, surfaces, interactive states and component styling. The theme uses the default Material font, with 32sp display, 24sp screen and 20sp section heading styles. The spacing scale and component radii live in `AppSpacing`. The primary action uses a 52dp minimum height.

Checkpoint 2.5 uses the original campus building and maintenance wrench in the Home app bar. The app bar includes the localized tagline where it fits and a Settings shortcut. The welcome copy leads into a teal reporting card with a 52dp primary action. Electrical, Plumbing and Facilities cards wrap into fewer columns on narrower screens and at larger text sizes. The workflow is marked as planned, followed by a notice that directs users to campus security or emergency services for immediate hazards.

The Material 3 navigation bar starts on Home after a process restart. Each shortcut and navigation item selects the existing tab. Android Back dismisses the keyboard or topmost route as appropriate. In the shell, Back selects Home from Report or Settings, and Home follows Android's default Back behavior. Controls wrap, pages scroll, and system text scaling remains enabled.

## Fault report form

Checkpoint 2.6 uses a single-line location field with a Next keyboard action and a five-line description field that scrolls for longer input. The live counter counts grapheme clusters without imposing a character limit. A reporting tips card covers equipment, visible damage or symptoms, and immediate safety concerns. Home carries the emergency guidance.

Analyze focuses the first empty or whitespace-only field and shows a localized error. Valid input starts labelled offline mock analysis and opens the dedicated analysis route. The route displays indeterminate progress, then the result or error. Cancel and Android Back restore the existing form. Results show the service fields and manual-review status. Failures offer localized feedback and explicit recovery. Clear asks for confirmation, then resets the draft, counter, validation, and analysis state. Field labels, hints, validation, and dialog actions are available in English and Bahasa Melayu. The page scrolls with the keyboard open and respects system text scaling.

## Translations

Update matching keys in `lib/l10n/app_en.arb` and `lib/l10n/app_ms.arb`. Add placeholders and descriptions to the English template where needed. Run `flutter gen-l10n` from the project root and include the regenerated `app_localizations*.dart` files with ARB changes. Widgets retrieve copy from `AppLocalizations`. Keep API field names and routing identifiers in English.

Flutter generates the application localizations and the framework delegates together. [Flutter internationalization guide](https://docs.flutter.dev/ui/internationalization)

## Processing, results and recovery

Checkpoint 2.7 provides an indeterminate progress indicator, a spoken status label, and a Cancel action. The debug-only preview explains that it uses predefined sample reports. Choosing an outcome replaces the processing screen on the same route.

The result uses text and icons alongside category and priority colours. It shows the supplied suggested maintenance unit, a wrapping summary, and whether manual review is needed. Unknown values and unassigned units have explicit labels. The routing disclaimer explains that no maintenance ticket was submitted.

Connection, timeout, authentication, invalid response, and service setup previews show localized explanations and relevant recovery actions. Retry returns to the preview selector. The connection, authentication and service setup previews open the same Settings tab from their recovery action. Edit and Settings preserve the existing report. Report Another Fault asks for confirmation before clearing it.

## Settings

The Settings page scrolls within the shell and constrains its width on wider screens. Service fields use single-line inputs and localized validation. The token has a localized visibility toggle and returns to masked mode after a successful save. HTTP displays a text warning alongside its icon. Status uses text and a live region, and the disabled Test Connection action includes an explanation.

English and Bahasa Melayu use native language names. System, Light, and Dark share the global appearance state, with wrapping selection chips for narrow screens and larger text. About reuses the original logo and shows the version from Flutter's `FLUTTER_BUILD_NAME` and `FLUTTER_BUILD_NUMBER` defines. Keep the test and fallback values consistent with `pubspec.yaml` when changing the version.

Language and appearance save automatically. Settings explains this separately from saving service configuration for the session. Localized feedback reports saves, defaults restored, and storage failures.

Reset Settings asks for confirmation, clears the draft and saved service configuration, hides the token, restores English and System, and clears the saved preference keys. Cancel and Android Back dismiss the confirmation and leave settings intact. The unfinished report stays in its own tab throughout.

## Branding and startup

The Checkpoint 2.4 mark uses a white campus building with a triangular roof and three columns, a white wrench, a dark teal accent, and a primary teal tile. The English tagline is “Report. Review. Route.” The Bahasa Melayu tagline is “Lapor. Semak. Salur.”

Edit the SVG masters in `assets/branding`. The variants cover the rounded presentation logo, legacy launcher tile, transparent adaptive foreground, background, monochrome silhouette and centered splash symbol. From the project root, regenerate the PNG and Android vector exports with Windows PowerShell and its built-in WPF renderer.

```powershell
powershell.exe -NoProfile -STA -File assets/branding/export_branding.ps1
```

Only `campusfix_logo.png` is bundled as a Flutter asset. `CampusFixLogo` sizes it proportionally and reads its accessibility label from the active locale when the image stands alone. The Home app bar and startup screen use that widget.

The Android manifest points to `@mipmap/ic_launcher`. Density-specific PNGs cover older devices, `mipmap-anydpi-v26` provides adaptive layers, and `mipmap-anydpi-v33` adds a monochrome layer for themed launchers. The central artwork fits within the adaptive mask safe area. [Android adaptive icon guide](https://developer.android.com/develop/ui/views/launch/icon_design_adaptive)

Android 12 and later use the system splash attributes in `values-v31`. Older devices use the centered vector layer in `drawable/launch_background.xml`. Both use the same brand teal across light and dark appearance, including the Flutter normal window background during handoff. Native splash artwork is text-free. [Android splash guide](https://developer.android.com/develop/ui/views/launch/splash-screen) · [Flutter Android splash guide](https://docs.flutter.dev/platform-integration/android/splash-screen)

The Flutter startup screen contains the localized name, tagline and initialization status. `CampusFixApp` can receive a readiness listenable when there is initialization work. A ready app opens Home on the first frame. While readiness is pending, the splash occupies the same route that will contain the shell, so Back cannot reopen it.

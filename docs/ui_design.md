# CampusFix UI design

## Home and navigation

CampusFix uses a teal Material 3 palette anchored by `#0F766E`. Light and dark colour schemes control text, surfaces, interactive states and component styling. The theme uses the default Material font, with 32sp display, 24sp screen and 20sp section heading styles. The spacing scale and component radii live in `AppSpacing`. The primary action uses a 52dp minimum height.

Checkpoint 2.5 uses the original campus building and maintenance wrench in the Home app bar. The app bar includes the localized tagline where it fits and a Settings shortcut. The welcome copy leads into a teal reporting card with a 52dp primary action. Electrical, Plumbing and Facilities cards wrap into fewer columns on narrower screens and at larger text sizes. The workflow is marked as planned, followed by a notice that directs users to campus security or emergency services for immediate hazards.

The Material 3 navigation bar defaults to Home. Report links and the reporting card select the same temporary Report destination. Temporary Settings applies language and appearance immediately using session state. Controls wrap, pages scroll, and system text scaling remains enabled. The foundation preview is retained for tests.

## Translations

Update matching keys in `lib/l10n/app_en.arb` and `lib/l10n/app_ms.arb`. Add placeholders and descriptions to the English template where needed. Run `flutter gen-l10n` from the project root and include the regenerated `app_localizations*.dart` files with ARB changes. Widgets retrieve copy from `AppLocalizations`. Keep API field names and routing identifiers in English.

Flutter generates the application localizations and the framework delegates together. [Flutter internationalization guide](https://docs.flutter.dev/ui/internationalization)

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

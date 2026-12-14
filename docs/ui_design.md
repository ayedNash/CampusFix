# CampusFix UI design

## Foundation preview

CampusFix uses a teal Material 3 palette anchored by `#0F766E`. Light and dark colour schemes control text, surfaces, interactive states and component styling. The theme uses the default Material font, with 32sp display, 24sp screen and 20sp section heading styles. The spacing scale and component radii live in `AppSpacing`. The primary action uses a 52dp minimum height.

The temporary preview includes a localized welcome, language and appearance controls, two sample inputs with localized validation, and four labelled status examples. Controls wrap on narrow screens, content scrolls, and system text scaling remains enabled. Filled buttons, text fields and cards are available as small shared widgets. The future Home, Report and Settings navigation is outside this checkpoint.

## Translations

Update matching keys in `lib/l10n/app_en.arb` and `lib/l10n/app_ms.arb`. Add placeholders and descriptions to the English template where needed. Run `flutter gen-l10n` from the project root and include the regenerated `app_localizations*.dart` files with ARB changes. Widgets retrieve copy from `AppLocalizations`. Keep API field names and routing identifiers in English.

Flutter generates the application localizations and the framework delegates together. [Flutter internationalization guide](https://docs.flutter.dev/ui/internationalization)

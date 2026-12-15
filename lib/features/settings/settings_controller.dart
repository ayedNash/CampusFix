import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

class SettingsController extends ChangeNotifier {
  static const _defaultLocale = Locale('en');
  Locale _locale = _defaultLocale;
  ThemeMode _themeMode = ThemeMode.system;

  Locale get locale => _locale;
  ThemeMode get themeMode => _themeMode;

  void setLocale(Locale locale) {
    if (!AppLocalizations.supportedLocales.contains(locale)) {
      throw ArgumentError.value(locale, 'locale', 'Unsupported locale');
    }
    if (_locale == locale) return;
    _locale = locale;
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
  }

  void reset() {
    if (_locale == _defaultLocale && _themeMode == ThemeMode.system) return;
    _locale = _defaultLocale;
    _themeMode = ThemeMode.system;
    notifyListeners();
  }
}

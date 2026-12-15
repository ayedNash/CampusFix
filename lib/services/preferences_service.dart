import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Stores the two non-sensitive settings supported by CampusFix.
class PreferencesService {
  PreferencesService({SharedPreferencesAsync? storage})
    : _storage = storage ?? SharedPreferencesAsync();

  static const defaultLocale = Locale('en');
  static const defaultThemeMode = ThemeMode.system;
  static const _localeKey = 'campusfix.locale';
  static const _themeModeKey = 'campusfix.theme_mode';
  static const _keys = {_localeKey, _themeModeKey};

  final SharedPreferencesAsync _storage;

  Future<({Locale locale, ThemeMode themeMode})> load() async {
    final values = await _storage.getAll(allowList: _keys);
    return (
      locale: switch (values[_localeKey]) {
        'ms' => const Locale('ms'),
        _ => defaultLocale,
      },
      themeMode: switch (values[_themeModeKey]) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => defaultThemeMode,
      },
    );
  }

  Future<void> save({
    required Locale locale,
    required ThemeMode themeMode,
  }) async {
    await Future.wait([
      _storage.setString(_localeKey, locale.languageCode == 'ms' ? 'ms' : 'en'),
      _storage.setString(_themeModeKey, themeMode.name),
    ]);
  }

  Future<void> reset() => _storage.clear(allowList: _keys);
}

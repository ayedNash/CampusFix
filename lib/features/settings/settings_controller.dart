import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../services/preferences_service.dart';

enum PreferenceNotice { loadFailed, saved, saveFailed, reset, resetFailed }

class SettingsController extends ChangeNotifier {
  SettingsController({PreferencesService? preferences})
    : _preferences = preferences,
      _isInitialized = preferences == null;

  final PreferencesService? _preferences;
  Locale _locale = PreferencesService.defaultLocale;
  ThemeMode _themeMode = PreferencesService.defaultThemeMode;
  bool _isInitialized;
  bool _disposed = false;
  PreferenceNotice? _notice;
  Future<void>? _initialization;
  Future<void> _pendingWrite = Future<void>.value();
  int _writeRevision = 0;

  Locale get locale => _locale;
  ThemeMode get themeMode => _themeMode;
  bool get isInitialized => _isInitialized;
  PreferenceNotice? get notice => _notice;

  Future<void> initialize() {
    if (_isInitialized || _disposed) return Future<void>.value();
    return _initialization ??= _restore(_preferences!);
  }

  Future<void> _restore(PreferencesService preferences) async {
    try {
      final saved = await preferences.load().timeout(
        const Duration(seconds: 3),
      );
      if (_disposed) return;
      if (_writeRevision == 0) {
        _locale = saved.locale;
        _themeMode = saved.themeMode;
      }
    } catch (_) {
      if (_disposed) return;
      if (_writeRevision == 0) _notice = PreferenceNotice.loadFailed;
    }
    _isInitialized = true;
    notifyListeners();
  }

  Future<void> setLocale(Locale locale) {
    if (!AppLocalizations.supportedLocales.contains(locale)) {
      throw ArgumentError.value(locale, 'locale', 'Unsupported locale');
    }
    if (_disposed ||
        (_locale == locale && _notice != PreferenceNotice.saveFailed)) {
      return _pendingWrite;
    }
    _locale = locale;
    return _saveCurrent();
  }

  Future<void> setThemeMode(ThemeMode mode) {
    if (_disposed ||
        (_themeMode == mode && _notice != PreferenceNotice.saveFailed)) {
      return _pendingWrite;
    }
    _themeMode = mode;
    return _saveCurrent();
  }

  Future<void> _saveCurrent() {
    final locale = _locale;
    final themeMode = _themeMode;
    return _updatePreferences(
      (storage) => storage.save(locale: locale, themeMode: themeMode),
      success: PreferenceNotice.saved,
      failure: PreferenceNotice.saveFailed,
    );
  }

  Future<void> reset({bool showSuccess = true}) {
    if (_disposed ||
        (_preferences == null &&
            _locale == PreferencesService.defaultLocale &&
            _themeMode == PreferencesService.defaultThemeMode)) {
      return _pendingWrite;
    }
    _locale = PreferencesService.defaultLocale;
    _themeMode = PreferencesService.defaultThemeMode;
    return _updatePreferences(
      (storage) => storage.reset(),
      success: showSuccess ? PreferenceNotice.reset : null,
      failure: PreferenceNotice.resetFailed,
    );
  }

  Future<void> _updatePreferences(
    Future<void> Function(PreferencesService) operation, {
    required PreferenceNotice? success,
    required PreferenceNotice failure,
  }) {
    final storage = _preferences;
    if (storage != null) {
      final revision = ++_writeRevision;
      _notice = null;
      // Queue whole operations so a reset always follows earlier writes.
      _pendingWrite = _pendingWrite.then((_) async {
        var result = success;
        try {
          await operation(storage);
        } catch (_) {
          result = failure;
        }
        if (_disposed || revision != _writeRevision) return;
        _notice = result;
        notifyListeners();
      });
    }
    notifyListeners();
    return _pendingWrite;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

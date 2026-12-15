import 'dart:async';

import 'package:campus_fix/features/settings/settings_controller.dart';
import 'package:campus_fix/services/preferences_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fake_preferences_storage.dart';

void main() {
  test('Restores preferences once and applies disk-independent changes immediately', () async {
    final storage = FakePreferencesStorage({
      'campusfix.locale': 'ms',
      'campusfix.theme_mode': 'dark',
    });
    final read = Completer<void>();
    storage.hooks.beforeRead = () => read.future;
    final settings = SettingsController(
      preferences: PreferencesService(storage: storage),
    );
    addTearDown(settings.dispose);
    final initialization = settings.initialize();
    expect(settings.initialize(), same(initialization));
    expect(settings.isInitialized, isFalse);
    read.complete();
    await initialization;
    expect(settings.isInitialized, isTrue);
    expect(settings.locale, const Locale('ms'));
    expect(settings.themeMode, ThemeMode.dark);
    await settings.initialize();
    expect(storage.reads, hasLength(1));

    final write = Completer<void>();
    storage.hooks.beforeWrite = () => write.future;
    final language = settings.setLocale(const Locale('en'));
    final appearance = settings.setThemeMode(ThemeMode.light);
    expect(settings.locale, const Locale('en'));
    expect(settings.themeMode, ThemeMode.light);
    expect(settings.notice, isNull);
    expect(storage.values['campusfix.locale'], 'ms');
    write.complete();
    await Future.wait([language, appearance]);
    expect(settings.notice, PreferenceNotice.saved);
    expect(storage.values['campusfix.theme_mode'], 'light');
  });

  test(
    'Serializes rapid changes and prevents a pending write from undoing reset',
    () async {
      final storage = FakePreferencesStorage({'other.setting': 42});
      final started = Completer<void>();
      final firstWrite = Completer<void>();
      storage.hooks.beforeWrite = () {
        if (!started.isCompleted) started.complete();
        return firstWrite.future;
      };
      final settings = SettingsController(
        preferences: PreferencesService(storage: storage),
      );
      addTearDown(settings.dispose);
      await settings.initialize();

      final first = settings.setLocale(const Locale('ms'));
      await started.future;
      final dark = settings.setThemeMode(ThemeMode.dark);
      final light = settings.setThemeMode(ThemeMode.light);
      final reset = settings.reset();
      expect(storage.writes, hasLength(2));
      expect(storage.resets, isEmpty);
      expect(settings.locale, const Locale('en'));
      expect(settings.themeMode, ThemeMode.system);
      firstWrite.complete();

      await Future.wait([first, dark, light, reset]);
      expect(settings.notice, PreferenceNotice.reset);
      expect(storage.values, {'other.setting': 42});

      storage.hooks.beforeWrite = null;
      final selections = [
        settings.setLocale(const Locale('ms')),
        settings.setThemeMode(ThemeMode.dark),
        settings.setThemeMode(ThemeMode.light),
        settings.setLocale(const Locale('en')),
      ];
      await Future.wait(selections);
      expect(storage.values, {
        'other.setting': 42,
        'campusfix.locale': 'en',
        'campusfix.theme_mode': 'light',
      });
    },
  );

  test('Read, save and reset failures keep the controller usable', () async {
    final storage = FakePreferencesStorage();
    Future<void> fail() async => throw StateError('Test storage error');
    storage.hooks.beforeRead = fail;
    storage.hooks.beforeWrite = fail;
    storage.hooks.beforeReset = fail;
    final settings = SettingsController(
      preferences: PreferencesService(storage: storage),
    );
    addTearDown(settings.dispose);

    await settings.initialize();
    expect(settings.isInitialized, isTrue);
    expect(settings.notice, PreferenceNotice.loadFailed);
    expect(settings.locale, const Locale('en'));
    expect(settings.themeMode, ThemeMode.system);

    await settings.setLocale(const Locale('ms'));
    expect(settings.locale, const Locale('ms'));
    expect(settings.notice, PreferenceNotice.saveFailed);
    storage.hooks.beforeWrite = null;
    await settings.setLocale(const Locale('ms'));
    expect(settings.notice, PreferenceNotice.saved);

    await settings.reset();
    expect(settings.locale, const Locale('en'));
    expect(settings.themeMode, ThemeMode.system);
    expect(settings.notice, PreferenceNotice.resetFailed);
    expect(storage.values['campusfix.locale'], 'ms');
    storage.hooks.beforeReset = null;
    await settings.reset();
    expect(settings.notice, PreferenceNotice.reset);
    expect(storage.values, isEmpty);
  });

  test(
    'Async initialization and writes do not notify after disposal',
    () async {
      final storage = FakePreferencesStorage();
      final read = Completer<void>();
      final write = Completer<void>();
      storage.hooks.beforeRead = () => read.future;
      storage.hooks.beforeWrite = () => write.future;
      final settings = SettingsController(
        preferences: PreferencesService(storage: storage),
      );
      var notifications = 0;
      settings.addListener(() => notifications++);
      final initialization = settings.initialize();
      final pending = settings.setThemeMode(ThemeMode.dark);
      expect(notifications, 1);
      settings.dispose();
      read.complete();
      write.complete();
      await Future.wait([initialization, pending]);
      expect(notifications, 1);
      expect(storage.values['campusfix.theme_mode'], 'dark');
    },
  );
}

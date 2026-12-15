import 'package:campus_fix/services/preferences_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fake_preferences_storage.dart';

const _keys = {'campusfix.locale', 'campusfix.theme_mode'};

void main() {
  test('Missing, unsupported and non-string values use the defaults', () async {
    for (final values in <Map<String, Object>>[
      {},
      {'campusfix.locale': 'fr', 'campusfix.theme_mode': 'invalid'},
      {'campusfix.locale': 7, 'campusfix.theme_mode': false},
    ]) {
      final storage = FakePreferencesStorage(values);
      final service = PreferencesService(storage: storage);
      expect(await service.load(), (
        locale: const Locale('en'),
        themeMode: ThemeMode.system,
      ));
      expect(storage.reads.single, _keys);
      expect(storage.writes, isEmpty);
    }
  });

  test(
    'A malformed value does not replace the other valid preference',
    () async {
      final storage = FakePreferencesStorage({
        'campusfix.locale': true,
        'campusfix.theme_mode': 'dark',
      });
      final service = PreferencesService(storage: storage);
      expect(await service.load(), (
        locale: const Locale('en'),
        themeMode: ThemeMode.dark,
      ));
    },
  );

  for (final (languageCode, mode) in [
    ('en', ThemeMode.system),
    ('ms', ThemeMode.light),
    ('en', ThemeMode.dark),
  ]) {
    test(
      'Round-trips $languageCode and ${mode.name} on the approved keys',
      () async {
        final storage = FakePreferencesStorage();
        final service = PreferencesService(storage: storage);
        final locale = Locale(languageCode);
        await service.save(locale: locale, themeMode: mode);
        expect(await service.load(), (locale: locale, themeMode: mode));
        expect(storage.values, {
          'campusfix.locale': languageCode,
          'campusfix.theme_mode': mode.name,
        });
      },
    );
  }

  test('Reset removes only the approved keys', () async {
    final storage = FakePreferencesStorage({
      'campusfix.locale': 'ms',
      'campusfix.theme_mode': 'light',
      'other.setting': 'untouched',
    });
    final service = PreferencesService(storage: storage);
    await service.reset();
    expect(storage.resets.single, _keys);
    expect(storage.values, {'other.setting': 'untouched'});
    expect(await service.load(), (
      locale: const Locale('en'),
      themeMode: ThemeMode.system,
    ));
  });
}

import 'dart:async';

import 'package:campus_fix/app/app.dart';
import 'package:campus_fix/features/home/home_screen.dart';
import 'package:campus_fix/features/splash/splash_screen.dart';
import 'package:campus_fix/services/preferences_service.dart';
import 'package:campus_fix/shared/widgets/app_text_field.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'home_navigation_test.dart'
    show selectDestination, selectedDestination, tapVisible;
import 'support/fake_preferences_storage.dart';
import 'support/fake_service_config_storage.dart';

import 'package:campus_fix/services/secure_storage_service.dart';

Finder _field(String name) => find.byKey(ValueKey(name));
String _value(WidgetTester tester, String name) =>
    tester.widget<AppTextField>(_field(name)).controller.text;

Future<void> _enter(WidgetTester tester, String name, String value) async {
  await tester.ensureVisible(_field(name));
  await tester.enterText(_field(name), value);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'Service startup timeout opens Home and offers Settings recovery',
    (tester) async {
      final storage = FakeServiceConfigStorage();
      storage.credentials.beforeRead = () => Completer<void>().future;
      await tester.pumpWidget(
        CampusFixApp(serviceConfigRepository: storage.repository()),
      );
      expect(find.byType(SplashScreen), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(selectedDestination(tester), 0);
      await selectDestination(tester, 'Settings');
      expect(find.text('Not Configured'), findsOneWidget);
      expect(
        find.text(
          'Saved service configuration could not be restored. Check the settings and save again, or reset Settings.',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('The first Home frame uses restored language and appearance', (
    tester,
  ) async {
    final pending = Completer<void>();
    final storage = FakePreferencesStorage({
      'campusfix.locale': 'ms',
      'campusfix.theme_mode': 'dark',
    })..hooks.beforeRead = () => pending.future;
    await tester.pumpWidget(
      CampusFixApp(
        preferences: PreferencesService(storage: storage),
        serviceConfigRepository: FakeServiceConfigStorage().repository(),
      ),
    );
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);

    pending.complete();
    await tester.pump();
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Lapor Kerosakan'), findsOneWidget);
    expect(
      Theme.of(tester.element(find.byType(HomeScreen))).brightness,
      Brightness.dark,
    );
    expect(selectedDestination(tester), 0);
    expect(find.byType(SplashScreen), findsNothing);
    expect(await tester.binding.handlePopRoute(), isFalse);
    await tester.pump();
    expect(find.byType(SplashScreen), findsNothing);
  });

  for (final stalls in [false, true]) {
    testWidgets(
      'Storage ${stalls ? 'timeout' : 'failure'} opens Home with localized fallback feedback',
      (tester) async {
        final storage = FakePreferencesStorage()
          ..hooks.beforeRead = stalls
              ? (() => Completer<void>().future)
              : (() async {
                  throw StateError('Private storage error details');
                });
        await tester.pumpWidget(
          CampusFixApp(preferences: PreferencesService(storage: storage)),
        );
        if (stalls) {
          expect(find.byType(SplashScreen), findsOneWidget);
          await tester.pump(const Duration(seconds: 3));
        }
        await tester.pumpAndSettle();
        expect(selectedDestination(tester), 0);
        expect(
          find.text(
            'Saved preferences could not be loaded. Default settings will be used.',
          ),
          findsOneWidget,
        );
        expect(find.textContaining('Private storage error'), findsNothing);
        final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
        expect(app.locale, const Locale('en'));
        expect(app.themeMode, ThemeMode.system);
      },
    );
  }

  testWidgets(
    'Saved settings and credentials restore while report drafts stay in memory',
    (tester) async {
      final storage = FakePreferencesStorage();
      final preferences = PreferencesService(storage: storage);
      final serviceStorage = FakeServiceConfigStorage(preferences: storage);
      CampusFixApp appWithSavedSettings() => CampusFixApp(
        preferences: preferences,
        serviceConfigRepository: serviceStorage.repository(),
      );
      await tester.pumpWidget(appWithSavedSettings());
      await tester.pumpAndSettle();
      expect(selectedDestination(tester), 0);
      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.locale, const Locale('en'));
      expect(app.themeMode, ThemeMode.system);
      await selectDestination(tester, 'Report');
      await _enter(tester, 'location', 'Fixture Hall');
      await _enter(tester, 'report', 'Loose handle.');
      await selectDestination(tester, 'Settings');
      await _enter(tester, 'baseUrl', 'https://campusfix.example');
      await _enter(tester, 'apiToken', 'dummy-startup-fixture');
      await _enter(tester, 'modelId', 'CampusFix/fixture:Preview');
      await tapVisible(tester, find.text('Save Settings'));
      await tapVisible(tester, find.text('Bahasa Melayu'));
      await tapVisible(tester, find.text('Mod Gelap'));
      expect(selectedDestination(tester), 2);
      expect(find.text('Dikonfigurasi — Belum Diuji'), findsOneWidget);
      expect(storage.values, {
        'campusfix.locale': 'ms',
        'campusfix.theme_mode': 'dark',
        PreferencesService.serviceKey: isA<String>(),
      });
      expect(
        storage.values[PreferencesService.serviceKey].toString().contains(
          'dummy-startup-fixture',
        ),
        isFalse,
      );
      expect(serviceStorage.credentials.values.keys, [
        SecureStorageService.tokenKey,
      ]);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(appWithSavedSettings());
      await tester.pumpAndSettle();
      expect(selectedDestination(tester), 0);
      expect(find.text('Lapor Kerosakan'), findsOneWidget);
      expect(
        Theme.of(tester.element(find.byType(HomeScreen))).brightness,
        Brightness.dark,
      );
      await selectDestination(tester, 'Laporan');
      expect(_value(tester, 'location'), isEmpty);
      expect(_value(tester, 'report'), isEmpty);
      await selectDestination(tester, 'Tetapan');
      expect(_value(tester, 'baseUrl'), 'https://campusfix.example');
      expect(_value(tester, 'apiToken') == 'dummy-startup-fixture', isTrue);
      final editor = find.descendant(
        of: _field('apiToken'),
        matching: find.byType(EditableText),
      );
      expect(tester.widget<EditableText>(editor).obscureText, isTrue);
      expect(_value(tester, 'modelId'), 'CampusFix/fixture:Preview');
      expect(find.text('Dikonfigurasi — Belum Diuji'), findsOneWidget);
    },
  );

  testWidgets(
    'Save and reset failures show localized feedback without rolling back the UI',
    (tester) async {
      Future<void> fail() async =>
          throw StateError('Private storage error details');
      final storage = FakePreferencesStorage()..hooks.beforeWrite = fail;
      await tester.pumpWidget(
        CampusFixApp(
          preferences: PreferencesService(storage: storage),
          serviceConfigRepository: FakeServiceConfigStorage().repository(),
        ),
      );
      await tester.pumpAndSettle();
      await selectDestination(tester, 'Settings');
      await tapVisible(tester, find.text('Bahasa Melayu'));
      expect(
        find.text(
          'Keutamaan tidak dapat disimpan. Perubahan anda hanya digunakan untuk sesi ini.',
        ),
        findsOneWidget,
      );

      storage.hooks.beforeReset = fail;
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      await tapVisible(tester, find.text('Tetapkan Semula Tetapan'));
      await tapVisible(tester, find.text('Tetapkan Semula'));
      expect(selectedDestination(tester), 2);
      expect(
        find.text(
          'Defaults apply for this session. Saved preferences could not be reset.',
        ),
        findsOneWidget,
      );
      expect(find.textContaining('Private storage error'), findsNothing);
    },
  );
}

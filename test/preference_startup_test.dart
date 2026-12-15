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

Finder _field(String name) => find.byKey(ValueKey(name));
String _value(WidgetTester tester, String name) =>
    tester.widget<AppTextField>(_field(name)).controller.text;

Future<void> _enter(WidgetTester tester, String name, String value) async {
  await tester.ensureVisible(_field(name));
  await tester.enterText(_field(name), value);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('The first Home frame uses restored language and appearance', (
    tester,
  ) async {
    final pending = Completer<void>();
    final storage = FakePreferencesStorage({
      'campusfix.locale': 'ms',
      'campusfix.theme_mode': 'dark',
    })..hooks.beforeRead = () => pending.future;
    await tester.pumpWidget(
      CampusFixApp(preferences: PreferencesService(storage: storage)),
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
    'Only preferences carry over to a new app instance using the same store',
    (tester) async {
      final storage = FakePreferencesStorage();
      final preferences = PreferencesService(storage: storage);
      await tester.pumpWidget(CampusFixApp(preferences: preferences));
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
      });

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(CampusFixApp(preferences: preferences));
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
      expect(_value(tester, 'baseUrl'), isEmpty);
      expect(_value(tester, 'apiToken').isEmpty, isTrue);
      expect(_value(tester, 'modelId'), isEmpty);
      expect(find.text('Belum Dikonfigurasi'), findsOneWidget);
    },
  );

  testWidgets(
    'Save and reset failures show localized feedback without rolling back the UI',
    (tester) async {
      Future<void> fail() async =>
          throw StateError('Private storage error details');
      final storage = FakePreferencesStorage()..hooks.beforeWrite = fail;
      await tester.pumpWidget(
        CampusFixApp(preferences: PreferencesService(storage: storage)),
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

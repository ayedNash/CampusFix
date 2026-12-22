import 'dart:io';

import 'package:campus_fix/app/app.dart';
import 'package:campus_fix/features/settings/settings_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'home_navigation_test.dart'
    show selectDestination, selectedDestination, tapVisible;

import 'support/fake_service_config_storage.dart';

const _dummyToken = 'dummy-settings-fixture';
const _exampleUrl = 'https://campusfix.example';
const _model = 'Team/model.v2:Preview';
const _configured = 'Configured — Not Tested';
const _unsaved = 'You have unsaved configuration changes.';

Finder _field(String name) => find.descendant(
  of: find.byKey(ValueKey(name)),
  matching: find.byType(EditableText),
);

EditableText _editor(WidgetTester tester, String name) =>
    tester.widget<EditableText>(_field(name));

Future<void> _enter(WidgetTester tester, String name, String value) async {
  final field = _field(name);
  await tester.ensureVisible(field);
  await tester.enterText(field, value);
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String label) =>
    tapVisible(tester, find.text(label));

Future<void> _openSettings(
  WidgetTester tester, {
  FakeServiceConfigStorage? storage,
}) async {
  await tester.pumpWidget(
    CampusFixApp(
      serviceConfigRepository: (storage ?? FakeServiceConfigStorage())
          .repository(),
    ),
  );
  await tester.pumpAndSettle();
  await selectDestination(tester, 'Settings');
}

Future<void> _fill(WidgetTester tester, {String url = _exampleUrl}) async {
  await _enter(tester, 'baseUrl', url);
  await _enter(tester, 'apiToken', _dummyToken);
  await _enter(tester, 'modelId', _model);
}

void main() {
  testWidgets('Changing address asks before reusing a saved token', (
    tester,
  ) async {
    final storage = FakeServiceConfigStorage();
    await _openSettings(tester, storage: storage);
    await _fill(tester);
    await _tap(tester, 'Save Settings');
    await _enter(tester, 'baseUrl', 'https://other.example.invalid');
    await _tap(tester, 'Save Settings');
    expect(find.text('Reuse the API token?'), findsOneWidget);
    await _tap(tester, 'Cancel');
    expect((await storage.repository().load())?.baseUrl, _exampleUrl);
    expect(find.text(_unsaved), findsOneWidget);
    await _tap(tester, 'Save Settings');
    await _tap(tester, 'Reuse Token');
    expect(
      (await storage.repository().load())?.baseUrl,
      'https://other.example.invalid',
    );
    expect(_editor(tester, 'apiToken').obscureText, isTrue);
    expect(find.text(_configured), findsOneWidget);
  });

  testWidgets(
    'Storage failure shows localized recovery without false confirmation',
    (tester) async {
      final storage = FakeServiceConfigStorage();
      await _openSettings(tester, storage: storage);
      await _fill(tester);
      storage.credentials.beforeWrite = () async =>
          throw StateError('private platform details');
      await _tap(tester, 'Save Settings');
      expect(
        find.text(
          'Configuration could not be saved. Check the settings and try again.',
        ),
        findsOneWidget,
      );
      expect(
        find.text(
          'Configuration saved. API token stored securely. Connection has not been tested.',
        ),
        findsNothing,
      );
      expect(find.text('Not Configured'), findsOneWidget);
      expect(find.textContaining('private platform details'), findsNothing);
      await _tap(tester, 'Bahasa Melayu');
      expect(
        find.text(
          'Konfigurasi tidak dapat disimpan. Semak tetapan dan cuba lagi.',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Settings shows local status, preferences, About and a disabled connection action',
    (tester) async {
      await _openSettings(tester);

      for (final label in [
        'Service Configuration',
        'Service Base URL',
        'API Token',
        'Model Identifier',
        'Not Configured',
        'Test Connection is currently unavailable. You can analyze reports with a valid saved configuration.',
        'About CampusFix',
        'Report. Review. Route.',
        'Version 1.0.0 (1)',
        'ITT632 Mobile Computing',
        'Campus Fault Report Triage',
        'Development preview',
        'Routing suggestion only. No maintenance ticket has been submitted.',
        'Reset Settings',
      ]) {
        expect(find.text(label), findsOneWidget);
      }
      expect(find.text(_unsaved), findsNothing);
      expect(find.text('Connected'), findsNothing);
      expect(
        find.widgetWithText(ChoiceChip, 'English').evaluate().single.widget,
        isA<ChoiceChip>().having((chip) => chip.selected, 'selected', true),
      );
      expect(
        tester
            .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'System'))
            .selected,
        isTrue,
      );
      expect(
        tester
            .widget<OutlinedButton>(
              find.widgetWithText(OutlinedButton, 'Test Connection'),
            )
            .onPressed,
        isNull,
      );
      expect(_editor(tester, 'baseUrl').keyboardType, TextInputType.url);
      expect(_editor(tester, 'apiToken').obscureText, isTrue);
    },
  );

  testWidgets(
    'Saving masks the token, reports local validation only, and retains the last valid save',
    (tester) async {
      await _openSettings(tester);
      await _tap(tester, 'Save Settings');
      for (final label in [
        'Enter a service base URL.',
        'Enter an API token.',
        'Enter a model identifier.',
      ]) {
        expect(find.text(label), findsOneWidget);
      }

      await _fill(tester, url: 'http://campusfix.example:8080/team/');
      expect(
        find.text('HTTP does not encrypt credentials or report data.'),
        findsOneWidget,
      );
      expect(find.text(_unsaved), findsOneWidget);
      await tapVisible(tester, find.byTooltip('Show API token'));
      final revealed = _editor(tester, 'apiToken');
      expect(revealed.obscureText, isFalse);
      expect(revealed.autocorrect, isFalse);
      expect(revealed.enableSuggestions, isFalse);
      expect(revealed.enableIMEPersonalizedLearning, isFalse);
      expect(revealed.controller.toString().contains(_dummyToken), isFalse);
      expect(
        revealed.toString(minLevel: DiagnosticLevel.fine).contains(_dummyToken),
        isFalse,
      );
      expect(find.byTooltip('Hide API token'), findsOneWidget);

      var networkClients = 0;
      await HttpOverrides.runZoned(
        () => _tap(tester, 'Save Settings'),
        createHttpClient: (_) {
          networkClients++;
          throw StateError('Settings must validate locally.');
        },
      );
      expect(networkClients, 0);
      expect(_editor(tester, 'apiToken').obscureText, isTrue);
      expect(
        find.text(
          'Configuration saved. API token stored securely. Connection has not been tested.',
        ),
        findsOneWidget,
      );
      final visibleLabels = tester.widgetList<Text>(find.byType(Text));
      expect(
        visibleLabels.any(
          (label) => label.data?.contains(_dummyToken) ?? false,
        ),
        isFalse,
      );
      expect(find.text(_configured), findsOneWidget);
      expect(find.text(_unsaved), findsNothing);
      expect(find.text('Connected'), findsNothing);

      const endpoint = 'https://campusfix.example/api/chat/completions';
      await _enter(tester, 'baseUrl', endpoint);
      await _tap(tester, 'Save Settings');
      expect(
        find.text('Enter the base URL without /api/chat/completions.'),
        findsOneWidget,
      );
      expect(_editor(tester, 'baseUrl').controller.text, endpoint);
      expect(_editor(tester, 'modelId').controller.text, _model);
      expect(
        _editor(tester, 'apiToken').controller.text == _dummyToken,
        isTrue,
      );
      expect(find.text(_configured), findsOneWidget);
      expect(find.text(_unsaved), findsOneWidget);
    },
  );

  testWidgets(
    'Preferences and reset preserve the tab and report while reset clears service state',
    (tester) async {
      await _openSettings(tester);
      await selectDestination(tester, 'Report');
      await _enter(tester, 'location', 'Blok A');
      await _enter(tester, 'report', 'Lampu padam.');
      await selectDestination(tester, 'Settings');
      await _fill(tester);
      await _tap(tester, 'Save Settings');
      await _enter(tester, 'modelId', ' ');
      await _tap(tester, 'Save Settings');

      await _tap(tester, 'Bahasa Melayu');
      expect(find.text('Masukkan pengecam model.'), findsOneWidget);
      await tapVisible(tester, find.byTooltip('Tunjukkan token API'));
      expect(find.byTooltip('Sembunyikan token API'), findsOneWidget);
      await _tap(tester, 'Mod Gelap');
      final settings = tester.element(find.byType(SettingsScreen));
      expect(Theme.of(settings).brightness, Brightness.dark);
      expect(selectedDestination(tester), 2);
      expect(_editor(tester, 'baseUrl').controller.text, _exampleUrl);
      expect(_editor(tester, 'modelId').controller.text, ' ');
      expect(
        _editor(tester, 'apiToken').controller.text == _dummyToken,
        isTrue,
      );
      expect(find.text('Dikonfigurasi — Belum Diuji'), findsOneWidget);

      await _tap(tester, 'Tetapkan Semula Tetapan');
      expect(find.text('Tetapkan semula tetapan?'), findsOneWidget);
      await _tap(tester, 'Batal');
      expect(find.text('Dikonfigurasi — Belum Diuji'), findsOneWidget);
      expect(_editor(tester, 'apiToken').obscureText, isFalse);
      expect(Theme.of(settings).brightness, Brightness.dark);
      expect(_editor(tester, 'modelId').controller.text, ' ');

      await _tap(tester, 'Tetapkan Semula Tetapan');
      await _tap(tester, 'Tetapkan Semula');
      expect(selectedDestination(tester), 2);
      expect(find.text('Not Configured'), findsOneWidget);
      expect(find.text(_unsaved), findsNothing);
      expect(find.text('Enter a model identifier.'), findsNothing);
      expect(_editor(tester, 'apiToken').obscureText, isTrue);
      for (final name in ['baseUrl', 'apiToken', 'modelId']) {
        expect(_editor(tester, name).controller.text.isEmpty, isTrue);
      }
      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
        ThemeMode.system,
      );
      await selectDestination(tester, 'Report');
      expect(_editor(tester, 'location').controller.text, 'Blok A');
      expect(_editor(tester, 'report').controller.text, 'Lampu padam.');
    },
  );

  for (final (language, saveLabel, confirmation) in [
    ('English', 'Save Settings', _configured),
    ('Bahasa Melayu', 'Simpan Tetapan', 'Dikonfigurasi — Belum Diuji'),
  ]) {
    testWidgets(
      'Settings remains usable at 320 dp and 200 percent text in $language with a keyboard',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(320, 640);
        tester.binding.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.view.resetViewInsets);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(
          tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
        );
        await _openSettings(tester);
        await _tap(tester, language);
        await _enter(tester, 'baseUrl', _exampleUrl);
        tester.view.viewInsets = const FakeViewPadding(bottom: 260);
        await tester.pumpAndSettle();
        await _enter(tester, 'apiToken', _dummyToken);
        await _enter(tester, 'modelId', _model);
        await _tap(tester, saveLabel);
        tester.view.resetViewInsets();
        await tester.pumpAndSettle();
        expect(find.text(confirmation), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}

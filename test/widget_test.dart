import 'package:campus_fix/core/theme/app_theme.dart';
import 'package:campus_fix/l10n/app_localizations.dart';
import 'package:campus_fix/shared/foundation_preview.dart';
import 'package:campus_fix/features/settings/settings_controller.dart';
import 'package:campus_fix/shared/widgets/primary_button.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> pumpFoundationPreview(WidgetTester tester) async {
  final settings = SettingsController();
  addTearDown(settings.dispose);
  await tester.pumpWidget(
    ListenableBuilder(
      listenable: settings,
      child: FoundationPreview(settings: settings),
      builder: (context, child) => MaterialApp(
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: settings.themeMode,
        locale: settings.locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: child,
      ),
    ),
  );
}

Future<void> tapLabel(WidgetTester tester, String label) async {
  final target = find.text(label);
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Starts in English with system appearance', (tester) async {
    tester.binding.platformDispatcher.localeTestValue = const Locale('ms');
    tester.binding.platformDispatcher.platformBrightnessTestValue =
        Brightness.dark;
    addTearDown(tester.binding.platformDispatcher.clearLocaleTestValue);
    addTearDown(
      tester.binding.platformDispatcher.clearPlatformBrightnessTestValue,
    );
    await pumpFoundationPreview(tester);
    expect(find.text('Welcome to CampusFix'), findsOneWidget);
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).locale,
      const Locale('en'),
    );
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.system,
    );
    expect(
      Theme.of(tester.element(find.byType(Scaffold))).brightness,
      Brightness.dark,
    );
  });

  testWidgets('Switches between English and Bahasa Melayu', (tester) async {
    await pumpFoundationPreview(tester);
    await tapLabel(tester, 'Bahasa Melayu');
    expect(find.text('Selamat datang ke CampusFix'), findsOneWidget);
    await tapLabel(tester, 'English');
    expect(find.text('Welcome to CampusFix'), findsOneWidget);
  });

  testWidgets('Applies light, dark and restored system appearance', (
    tester,
  ) async {
    tester.binding.platformDispatcher.platformBrightnessTestValue =
        Brightness.dark;
    addTearDown(
      tester.binding.platformDispatcher.clearPlatformBrightnessTestValue,
    );
    await pumpFoundationPreview(tester);
    for (final (label, mode, brightness) in [
      ('Light', ThemeMode.light, Brightness.light),
      ('Dark', ThemeMode.dark, Brightness.dark),
      ('System', ThemeMode.system, Brightness.dark),
    ]) {
      await tapLabel(tester, label);
      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
        mode,
      );
      expect(
        Theme.of(tester.element(find.byType(Scaffold))).brightness,
        brightness,
      );
    }
  });

  testWidgets('Preserves report fields across locale and appearance changes', (
    tester,
  ) async {
    await pumpFoundationPreview(tester);
    final inputs = find.byType(TextFormField);
    for (final (index, value) in [(0, 'Block A'), (1, 'The light flickers.')]) {
      await tester.ensureVisible(inputs.at(index));
      await tester.enterText(inputs.at(index), value);
    }
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tapLabel(tester, 'Bahasa Melayu');
    await tapLabel(tester, 'Gelap');
    expect(
      tester
          .widget<EditableText>(find.byType(EditableText).at(0))
          .controller
          .text,
      'Block A',
    );
    expect(
      tester
          .widget<EditableText>(find.byType(EditableText).at(1))
          .controller
          .text,
      'The light flickers.',
    );
  });

  testWidgets('Validates empty and whitespace inputs in both languages', (
    tester,
  ) async {
    await pumpFoundationPreview(tester);
    await tapLabel(tester, 'Validate Sample');
    expect(find.text('Enter a campus location.'), findsOneWidget);
    expect(find.text('Enter a fault description.'), findsOneWidget);
    await tapLabel(tester, 'Bahasa Melayu');
    final location = find.byType(TextFormField).first;
    await tester.ensureVisible(location);
    await tester.enterText(location, '   ');
    await tapLabel(tester, 'Semak Contoh');
    expect(find.text('Masukkan lokasi kampus.'), findsOneWidget);
    expect(find.text('Masukkan butiran kerosakan.'), findsOneWidget);
  });

  testWidgets('Shows preview-only feedback for valid samples', (tester) async {
    await pumpFoundationPreview(tester);
    final inputs = find.byType(TextFormField);
    for (final (index, value) in [(0, 'Block A'), (1, 'The light flickers.')]) {
      await tester.ensureVisible(inputs.at(index));
      await tester.enterText(inputs.at(index), value);
    }
    await tapLabel(tester, 'Validate Sample');
    expect(
      find.text('Component test passed. No AI request was sent.'),
      findsOneWidget,
    );
  });

  testWidgets('Primary button supports disabled state', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: PrimaryButton(label: 'Preview', onPressed: null)),
      ),
    );
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
  });

  test(
    'Settings controller validates locales and notifies only on changes',
    () {
      final settings = SettingsController();
      addTearDown(settings.dispose);
      var notifications = 0;
      settings.addListener(() => notifications++);
      expect(settings.locale, const Locale('en'));
      expect(settings.themeMode, ThemeMode.system);
      settings.setLocale(const Locale('en'));
      settings.setThemeMode(ThemeMode.system);
      expect(notifications, 0);
      expect(() => settings.setLocale(const Locale('fr')), throwsArgumentError);
      expect(notifications, 0);
      settings.setLocale(const Locale('ms'));
      settings.setThemeMode(ThemeMode.light);
      settings.setThemeMode(ThemeMode.dark);
      settings.setThemeMode(ThemeMode.system);
      settings.setLocale(const Locale('en'));
      expect(settings.locale, const Locale('en'));
      expect(settings.themeMode, ThemeMode.system);
      expect(notifications, 5);
    },
  );

  testWidgets('Both locales fit a narrow scrolled viewport with large text', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 600);
    tester.binding.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(
      tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
    );
    await pumpFoundationPreview(tester);
    for (final (button, status) in [
      ('Validate Sample', 'Status indicators'),
      ('Semak Contoh', 'Penunjuk status'),
    ]) {
      await tapLabel(tester, button);
      await tester.ensureVisible(find.text(status));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      if (button == 'Validate Sample') await tapLabel(tester, 'Bahasa Melayu');
    }
  });
}

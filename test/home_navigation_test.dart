import 'package:campus_fix/app/app.dart';
import 'package:campus_fix/features/home/home_screen.dart';
import 'package:campus_fix/features/report/report_screen.dart';
import 'package:campus_fix/features/settings/settings_screen.dart';
import 'package:campus_fix/shared/widgets/app_text_field.dart';
import 'package:campus_fix/shared/widgets/campusfix_logo.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

int selectedDestination(WidgetTester tester) =>
    tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex;

Future<void> selectDestination(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
  );
  await tester.pumpAndSettle();
}

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'Android Back returns to Home and preserves both forms and the shell route',
    (tester) async {
      await tester.pumpWidget(const CampusFixApp());
      await selectDestination(tester, 'Report');
      await selectDestination(tester, 'Report');
      final location = find.byKey(const ValueKey('location'));
      await tester.enterText(location, 'Fixture Hall');
      await tester.pumpAndSettle();
      final report = tester.state(find.byType(ReportScreen));

      await tapVisible(tester, find.text('Clear Report'));
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(await tester.binding.handlePopRoute(), isTrue);
      await tester.pumpAndSettle();
      expect(selectedDestination(tester), 1);
      expect(
        tester.widget<AppTextField>(location).controller.text,
        'Fixture Hall',
      );

      expect(await tester.binding.handlePopRoute(), isTrue);
      await tester.pumpAndSettle();
      expect(selectedDestination(tester), 0);
      await selectDestination(tester, 'Report');
      expect(tester.state(find.byType(ReportScreen)), same(report));
      expect(
        tester.widget<AppTextField>(location).controller.text,
        'Fixture Hall',
      );

      await selectDestination(tester, 'Settings');
      await selectDestination(tester, 'Settings');
      final settings = tester.state(find.byType(SettingsScreen));
      final baseUrl = find.byKey(const ValueKey('baseUrl'));
      await tester.enterText(baseUrl, 'https://campusfix.example');
      await tester.pumpAndSettle();

      final reset = find.text('Reset Settings');
      await tester.ensureVisible(reset);
      await tester.tap(reset);
      await tester.tap(reset, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog, skipOffstage: false), findsOneWidget);
      expect(await tester.binding.handlePopRoute(), isTrue);
      await tester.pumpAndSettle();
      expect(selectedDestination(tester), 2);
      expect(
        tester.widget<AppTextField>(baseUrl).controller.text,
        'https://campusfix.example',
      );
      expect(await tester.binding.handlePopRoute(), isTrue);
      await tester.pumpAndSettle();
      expect(selectedDestination(tester), 0);

      await selectDestination(tester, 'Settings');
      expect(tester.state(find.byType(SettingsScreen)), same(settings));
      expect(
        tester.widget<AppTextField>(baseUrl).controller.text,
        'https://campusfix.example',
      );
      expect(await tester.binding.handlePopRoute(), isTrue);
      await tester.pumpAndSettle();
      expect(await tester.binding.handlePopRoute(), isFalse);
    },
  );

  testWidgets(
    'Home opens with the original brand, reporting action, and guidance',
    (tester) async {
      await tester.pumpWidget(const CampusFixApp());

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(selectedDestination(tester), 0);
      expect(find.byType(NavigationDestination), findsNWidgets(3));
      expect(find.byType(CampusFixLogo), findsOneWidget);
      final logo = tester.widget<Image>(
        find.descendant(
          of: find.byType(CampusFixLogo),
          matching: find.byType(Image),
        ),
      );
      expect((logo.image as AssetImage).assetName, CampusFixLogo.asset);
      expect(find.text('CampusFix'), findsOneWidget);
      expect(find.text('Report. Review. Route.'), findsOneWidget);
      expect(find.text('A better campus starts with you.'), findsOneWidget);
      expect(find.text('Electrical'), findsOneWidget);
      expect(find.text('Plumbing'), findsOneWidget);
      expect(find.text('Facilities'), findsOneWidget);
      expect(find.text('How It Works'), findsOneWidget);
      expect(find.text('Planned workflow'), findsOneWidget);
      expect(find.text('Important Information'), findsOneWidget);
      final action = find.widgetWithText(FilledButton, 'Report a Fault');
      expect(action, findsOneWidget);
      expect(tester.getSize(action).height, greaterThanOrEqualTo(52));
    },
  );

  testWidgets('Home action and Report tab open the same fault form', (
    tester,
  ) async {
    await tester.pumpWidget(const CampusFixApp());
    await tapVisible(
      tester,
      find.widgetWithText(FilledButton, 'Report a Fault'),
    );
    expect(selectedDestination(tester), 1);
    expect(find.byType(ReportScreen), findsOneWidget);
    expect(find.text('Tell us what happened.'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
    final reportState = tester.state(find.byType(ReportScreen));
    await selectDestination(tester, 'Home');
    expect(selectedDestination(tester), 0);
    await selectDestination(tester, 'Report');
    expect(find.byType(ReportScreen), findsOneWidget);
    expect(tester.state(find.byType(ReportScreen)), same(reportState));
    expect(
      Navigator.of(tester.element(find.byType(ReportScreen))).canPop(),
      isFalse,
    );
    await selectDestination(tester, 'Home');
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets(
    'Settings shortcut and Settings tab select the same destination',
    (tester) async {
      await tester.pumpWidget(const CampusFixApp());
      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      expect(selectedDestination(tester), 2);
      expect(find.byType(SettingsScreen), findsOneWidget);
      expect(
        find.text(
          'Manage your service connection and application preferences.',
        ),
        findsOneWidget,
      );
      await selectDestination(tester, 'Home');
      await selectDestination(tester, 'Settings');
      expect(find.byType(SettingsScreen), findsOneWidget);
    },
  );

  testWidgets(
    'Changing language retains Settings and localizes Home and Report',
    (tester) async {
      await tester.pumpWidget(const CampusFixApp());
      await selectDestination(tester, 'Settings');
      await tapVisible(tester, find.text('Bahasa Melayu'));
      expect(selectedDestination(tester), 2);
      expect(
        find.text('Urus sambungan perkhidmatan dan keutamaan aplikasi anda.'),
        findsOneWidget,
      );
      await selectDestination(tester, 'Utama');
      expect(
        find.text('Kampus yang lebih baik bermula dengan anda.'),
        findsOneWidget,
      );
      expect(find.text('Lapor. Semak. Salur.'), findsOneWidget);
      expect(find.text('Lapor Kerosakan'), findsOneWidget);
      expect(find.text('Elektrik'), findsOneWidget);
      expect(find.text('Sistem Paip'), findsOneWidget);
      expect(find.text('Kemudahan'), findsOneWidget);
      expect(find.text('Cara Ia Berfungsi'), findsOneWidget);
      expect(find.text('Maklumat Penting'), findsOneWidget);
      await selectDestination(tester, 'Laporan');
      expect(find.text('Beritahu kami apa yang berlaku.'), findsOneWidget);
      await selectDestination(tester, 'Tetapan');
      await tapVisible(tester, find.text('English'));
      expect(selectedDestination(tester), 2);
      await selectDestination(tester, 'Home');
      expect(find.text('A better campus starts with you.'), findsOneWidget);
    },
  );

  testWidgets(
    'Light, Dark and System apply without changing the selected tab',
    (tester) async {
      final platform = tester.binding.platformDispatcher;
      platform.platformBrightnessTestValue = Brightness.dark;
      addTearDown(platform.clearPlatformBrightnessTestValue);
      await tester.pumpWidget(const CampusFixApp());
      expect(
        Theme.of(tester.element(find.byType(HomeScreen))).brightness,
        Brightness.dark,
      );
      await selectDestination(tester, 'Settings');
      for (final (label, mode, brightness) in [
        ('Light', ThemeMode.light, Brightness.light),
        ('Dark', ThemeMode.dark, Brightness.dark),
        ('System', ThemeMode.system, Brightness.dark),
      ]) {
        await tapVisible(tester, find.text(label));
        expect(selectedDestination(tester), 2);
        expect(
          tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
          mode,
        );
        expect(
          Theme.of(tester.element(find.byType(SettingsScreen))).brightness,
          brightness,
        );
      }
      platform.platformBrightnessTestValue = Brightness.light;
      await tester.pumpAndSettle();
      await selectDestination(tester, 'Home');
      expect(
        Theme.of(tester.element(find.byType(HomeScreen))).brightness,
        Brightness.light,
      );
    },
  );

  testWidgets(
    'Home scrolls at 320 dp with 200 percent text in both languages',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 640);
      final platform = tester.binding.platformDispatcher;
      platform.textScaleFactorTestValue = 2;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(platform.clearTextScaleFactorTestValue);

      await tester.pumpWidget(const CampusFixApp());
      await tester.ensureVisible(find.text('Important Information'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await selectDestination(tester, 'Settings');
      await tapVisible(tester, find.text('Bahasa Melayu'));
      await selectDestination(tester, 'Utama');
      await tester.ensureVisible(find.text('Maklumat Penting'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );
}

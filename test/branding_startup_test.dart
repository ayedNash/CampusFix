import 'dart:ui' as ui;

import 'package:campus_fix/features/home/home_screen.dart';
import 'package:campus_fix/features/splash/splash_screen.dart';
import 'package:campus_fix/l10n/app_localizations.dart';
import 'package:campus_fix/shared/widgets/campusfix_logo.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/campus_fix_app_fixture.dart';

Widget localizedApp(Widget child, {Locale locale = const Locale('en')}) {
  return MaterialApp(
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Scaffold(body: Center(child: child)),
  );
}

void main() {
  test('Bundled CampusFix logo decodes as a square PNG', () async {
    final data = await rootBundle.load(CampusFixLogo.asset);
    final codec = await ui.instantiateImageCodec(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
    );
    addTearDown(codec.dispose);
    final frame = await codec.getNextFrame();
    addTearDown(frame.image.dispose);
    expect(frame.image.width, 512);
    expect(frame.image.height, 512);
  });

  testWidgets('Logo renders at the requested size with its localized label', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    try {
      await tester.pumpWidget(
        localizedApp(const CampusFixLogo(size: 76), locale: const Locale('ms')),
      );
      final logo = find.byType(Image);
      expect(tester.getSize(logo), const Size.square(76));
      expect(tester.widget<Image>(logo).fit, BoxFit.contain);
      expect(find.bySemanticsLabel('Logo CampusFix'), findsOneWidget);
      expect(tester.takeException(), isNull);
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('Pending startup shows the English branding and progress', (
    tester,
  ) async {
    final ready = ValueNotifier(false);
    addTearDown(ready.dispose);
    await tester.pumpWidget(campusFixAppFixture(startupReady: ready));
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(CampusFixLogo), findsOneWidget);
    expect(find.text('CampusFix'), findsOneWidget);
    expect(find.text('Report. Review. Route.'), findsOneWidget);
    expect(find.text('Initializing CampusFix...'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);
  });

  testWidgets('Malay startup fits a narrow viewport with scaled text', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(280, 320);
    tester.binding.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(
      tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
    );
    await tester.pumpWidget(
      localizedApp(const SplashScreen(), locale: const Locale('ms')),
    );
    expect(find.text('CampusFix'), findsOneWidget);
    expect(find.text('Lapor. Semak. Salur.'), findsOneWidget);
    expect(find.text('Memulakan CampusFix...'), findsOneWidget);
    await tester.ensureVisible(find.text('Memulakan CampusFix...'));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Completing initialization replaces the splash on the sole route',
    (tester) async {
      final ready = ValueNotifier(false);
      addTearDown(ready.dispose);
      await tester.pumpWidget(campusFixAppFixture(startupReady: ready));
      ready.value = true;
      await tester.pumpAndSettle();
      final home = find.byType(HomeScreen);
      expect(home, findsOneWidget);
      expect(find.byType(SplashScreen, skipOffstage: false), findsNothing);
      expect(Navigator.of(tester.element(home)).canPop(), isFalse);
    },
  );

  testWidgets(
    'Ready and default startup open Home after configuration restoration',
    (tester) async {
      final ready = ValueNotifier(true);
      addTearDown(ready.dispose);
      for (final app in [
        campusFixAppFixture(startupReady: ready),
        campusFixAppFixture(),
      ]) {
        await tester.pumpWidget(app);
        await tester.pumpAndSettle();
        expect(find.byType(HomeScreen), findsOneWidget);
        expect(find.byType(SplashScreen), findsNothing);
      }
    },
  );

  testWidgets('Initialization completion is safe after disposal', (
    tester,
  ) async {
    final ready = ValueNotifier(false);
    addTearDown(ready.dispose);
    await tester.pumpWidget(campusFixAppFixture(startupReady: ready));
    await tester.pumpWidget(const SizedBox.shrink());
    ready.value = true;
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}

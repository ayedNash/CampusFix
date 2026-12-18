import 'dart:io';

import 'package:campus_fix/app/app.dart';
import 'package:campus_fix/shared/widgets/app_text_field.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder _input(String key) => find.byKey(ValueKey(key));

String _value(WidgetTester tester, String key) =>
    tester.widget<AppTextField>(_input(key)).controller.text;

Future<void> _selectTab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
  );
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String label) async {
  final target = find.text(label);
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> _openReport(WidgetTester tester, {bool malay = false}) async {
  await tester.pumpWidget(const CampusFixApp());
  if (malay) {
    await _selectTab(tester, 'Settings');
    await _tap(tester, 'Bahasa Melayu');
  }
  await _selectTab(tester, malay ? 'Laporan' : 'Report');
}

Future<void> _enter(WidgetTester tester, String key, String text) async {
  await tester.ensureVisible(_input(key));
  await tester.enterText(_input(key), text);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Report starts with two labelled inputs, tips and actions', (
    tester,
  ) async {
    await _openReport(tester);

    expect(find.text('Report a Fault'), findsOneWidget);
    expect(find.text('Tell us what happened.'), findsOneWidget);
    expect(find.text('Campus Location'), findsOneWidget);
    expect(find.text('Fault Description'), findsOneWidget);
    expect(find.text('Reporting Tips'), findsOneWidget);
    expect(find.text('Analyze Report'), findsOneWidget);
    expect(find.text('0 characters'), findsOneWidget);
    expect(find.text('Please enter the campus location.'), findsNothing);
    expect(find.text('Please describe the fault.'), findsNothing);

    final clear = tester.widget<OutlinedButton>(
      find.widgetWithText(OutlinedButton, 'Clear Report'),
    );
    expect(clear.onPressed, isNull);
    final action = find.widgetWithText(FilledButton, 'Analyze Report');
    expect(tester.getSize(action).height, greaterThanOrEqualTo(52));
    expect(tester.widget<AppTextField>(_input('location')).maxLines, 1);
    expect(tester.widget<AppTextField>(_input('report')).maxLines, 5);
  });

  testWidgets(
    'Analysis rejects empty and whitespace fields and focuses the first error',
    (tester) async {
      await _openReport(tester);
      await _tap(tester, 'Analyze Report');
      expect(find.text('Please enter the campus location.'), findsOneWidget);
      expect(find.text('Please describe the fault.'), findsOneWidget);
      expect(
        tester.widget<AppTextField>(_input('location')).focusNode!.hasFocus,
        isTrue,
      );

      await _enter(tester, 'location', '  ');
      await _enter(tester, 'report', ' \n  ');
      await _tap(tester, 'Analyze Report');
      expect(find.text('Please enter the campus location.'), findsOneWidget);
      expect(find.text('Please describe the fault.'), findsOneWidget);
      expect(_value(tester, 'report'), ' \n  ');

      await _enter(tester, 'location', 'Block A, Room 204');
      expect(find.text('Please enter the campus location.'), findsNothing);
      await _tap(tester, 'Analyze Report');
      expect(
        tester.widget<AppTextField>(_input('report')).focusNode!.hasFocus,
        isTrue,
      );
      expect(find.text('Please describe the fault.'), findsOneWidget);

      await _enter(tester, 'location', '');
      await _enter(tester, 'report', 'Broken.');
      await _tap(tester, 'Analyze Report');
      expect(find.text('Please enter the campus location.'), findsOneWidget);
      expect(find.text('Please describe the fault.'), findsNothing);
    },
  );

  for (final (label, malay, location, report) in [
    (
      'English',
      false,
      '  Block A, Room 204.  ',
      '  The light flickers.\nIt turns off.  ',
    ),
    (
      'Bahasa Melayu',
      true,
      '  Blok A, Bilik 204  ',
      '  Lampu berkelip.\nSuis rosak.  ',
    ),
    ('short mixed-language', false, '  Blok A / Room 204  ', '  Lampu off?  '),
  ]) {
    testWidgets('A valid $label draft is analyzed offline and kept verbatim', (
      tester,
    ) async {
      await _openReport(tester, malay: malay);
      await _enter(tester, 'location', location);
      await _enter(tester, 'report', report);
      var networkClients = 0;
      await HttpOverrides.runZoned(
        () => _tap(tester, malay ? 'Analisis Laporan' : 'Analyze Report'),
        createHttpClient: (_) {
          networkClients++;
          throw StateError('Mock analysis should not create an HTTP client.');
        },
      );
      expect(networkClients, 0);
      expect(
        find.text(
          malay ? 'Analisis simulasi selesai' : 'Mock analysis completed',
        ),
        findsOneWidget,
      );
      expect(
        find.text(
          '${malay ? 'Kerosakan dilaporkan di' : 'Fault reported at'} '
          '${location.trim()}: "${report.trim()}"',
        ),
        findsOneWidget,
      );
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(_value(tester, 'location'), location);
      expect(_value(tester, 'report'), report);
      expect(tester.testTextInput.isVisible, isFalse);
    });
  }

  testWidgets(
    'Counter counts graphemes and draft survives tabs, language and theme',
    (tester) async {
      await _openReport(tester);
      await _enter(tester, 'location', '  Blok A / Room 204  ');
      await _enter(tester, 'report', '👩‍🔧');
      expect(find.text('1 character'), findsOneWidget);
      const description = '👩‍🔧e\u0301\n';
      await _enter(tester, 'report', description);
      expect(find.text('3 characters'), findsOneWidget);

      await _selectTab(tester, 'Home');
      await _tap(tester, 'Report a Fault');
      expect(_value(tester, 'report'), description);
      await _selectTab(tester, 'Settings');
      await _tap(tester, 'Bahasa Melayu');
      await _tap(tester, 'Mod Gelap');
      await _selectTab(tester, 'Laporan');

      expect(_value(tester, 'location'), '  Blok A / Room 204  ');
      expect(_value(tester, 'report'), description);
      expect(find.text('3 aksara'), findsOneWidget);
      expect(
        Theme.of(tester.element(_input('report'))).brightness,
        Brightness.dark,
      );
    },
  );

  testWidgets('Validation messages update after a language change', (
    tester,
  ) async {
    await _openReport(tester);
    await _tap(tester, 'Analyze Report');
    await _selectTab(tester, 'Settings');
    await _tap(tester, 'Bahasa Melayu');
    await _selectTab(tester, 'Laporan');
    expect(find.text('Sila masukkan lokasi kampus.'), findsOneWidget);
    expect(find.text('Sila terangkan kerosakan.'), findsOneWidget);
    expect(find.text('Please describe the fault.'), findsNothing);
  });

  testWidgets(
    'Cancel retains the draft and confirmed clear resets errors and feedback',
    (tester) async {
      await _openReport(tester);
      await _enter(tester, 'location', 'Block A');
      await _tap(tester, 'Analyze Report');
      expect(find.text('Please describe the fault.'), findsOneWidget);
      await _tap(tester, 'Clear Report');
      expect(find.text('Clear this report?'), findsOneWidget);
      await _tap(tester, 'Cancel');
      expect(_value(tester, 'location'), 'Block A');
      expect(find.text('Please describe the fault.'), findsOneWidget);
      await _tap(tester, 'Clear Report');
      await _tap(tester, 'Clear');
      expect(_value(tester, 'location'), isEmpty);
      expect(find.text('Please describe the fault.'), findsNothing);

      await _enter(tester, 'location', 'Block B');
      await _enter(tester, 'report', 'Lampu off');
      await _tap(tester, 'Analyze Report');
      expect(find.text('Mock analysis completed'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await _tap(tester, 'Clear Report');
      await _tap(tester, 'Clear');
      expect(_value(tester, 'location'), isEmpty);
      expect(_value(tester, 'report'), isEmpty);
      expect(find.text('0 characters'), findsOneWidget);
      expect(find.text('Mock analysis completed'), findsNothing);
      expect(find.text('Please enter the campus location.'), findsNothing);
    },
  );

  for (final malay in [false, true]) {
    testWidgets(
      'Report fits 320 dp at 200 percent text with ${malay ? 'Malay' : 'English'} and keyboard',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(320, 640);
        tester.binding.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetViewInsets);
        addTearDown(
          tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
        );
        await _openReport(tester, malay: malay);
        await _enter(tester, 'location', 'Blok A');
        tester.view.viewInsets = const FakeViewPadding(bottom: 260);
        await tester.pumpAndSettle();
        await tester.testTextInput.receiveAction(TextInputAction.next);
        await tester.pumpAndSettle();
        expect(
          tester.widget<AppTextField>(_input('report')).focusNode!.hasFocus,
          isTrue,
        );
        await _enter(tester, 'report', 'Lampu padam.');
        await _tap(tester, malay ? 'Analisis Laporan' : 'Analyze Report');
        expect(
          find.text(
            malay ? 'Analisis simulasi selesai' : 'Mock analysis completed',
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }
}

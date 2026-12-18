import 'package:campus_fix/app/app.dart';
import 'package:campus_fix/features/settings/settings_screen.dart';
import 'package:campus_fix/features/triage/preview/triage_preview_flow.dart';
import 'package:campus_fix/features/triage/processing_screen.dart';
import 'package:campus_fix/features/triage/result_screen.dart';
import 'package:campus_fix/shared/widgets/app_text_field.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _location = '  Real draft, Block D  ';
const _description = '  Door sticks.\nIt closes slowly.  ';
const _openPreview = 'Open UI Preview';

Finder _field(String name) => find.byKey(ValueKey(name));

Future<void> _finishTransition(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 650));
  await tester.pump();
}

Future<void> _tap(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pump();
  await tester.tap(target);
  await _finishTransition(tester);
}

Future<void> _open(WidgetTester tester) async {
  await tester.pumpAndSettle();
  final entry = find.widgetWithText(OutlinedButton, _openPreview);
  await tester.ensureVisible(entry);
  await tester.pumpAndSettle();
  await tester.tap(entry.hitTestable());
  await _finishTransition(tester);
  expect(find.byType(ProcessingScreen), findsOneWidget);
}

Future<void> _tab(WidgetTester tester, String label) => _tap(
  tester,
  find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
);

Future<void> _validateDraft(WidgetTester tester) async {
  await tester.pumpWidget(const CampusFixApp());
  await _tab(tester, 'Report');
  for (final (name, value) in [
    ('location', _location),
    ('report', _description),
  ]) {
    await tester.ensureVisible(_field(name));
    await tester.enterText(_field(name), value);
    await tester.pump();
  }
  await _tap(tester, find.text('Analyze Report'));
  expect(find.byType(ResultScreen), findsOneWidget);
  await tester.binding.handlePopRoute();
  await _finishTransition(tester);
}

void _expectDraft(WidgetTester tester) {
  expect(
    tester.widget<AppTextField>(_field('location')).controller.text,
    _location,
  );
  expect(
    tester.widget<AppTextField>(_field('report')).controller.text,
    _description,
  );
}

Future<void> _choose(WidgetTester tester, String label) async {
  await _tap(tester, find.byType(DropdownButtonFormField<int>));
  await _tap(tester, find.text(label).last);
  await _tap(tester, find.text('Show Sample Outcome'));
}

void main() {
  for (final outcome in [
    'Electrical · High',
    'Unknown category and priority',
    'Unable to Connect',
  ]) {
    testWidgets(
      'Android Back from $outcome returns directly to the original report',
      (tester) async {
        await _validateDraft(tester);
        await _open(tester);
        await _choose(tester, outcome);
        expect(await tester.binding.handlePopRoute(), isTrue);
        await _finishTransition(tester);
        expect(
          find.byType(TriagePreviewFlow, skipOffstage: false),
          findsNothing,
        );
        _expectDraft(tester);
        expect(
          tester
              .widget<NavigationBar>(find.byType(NavigationBar))
              .selectedIndex,
          1,
        );
      },
      skip: !kDebugMode,
    );
  }

  testWidgets(
    'Preview entry follows the debug-only policy and requires valid input',
    (tester) async {
      await tester.pumpWidget(const CampusFixApp());
      await _tab(tester, 'Report');
      expect(find.text(_openPreview), findsNothing);
      await _tap(tester, find.text('Analyze Report'));
      expect(find.text(_openPreview), findsNothing);
      await _validateDraft(tester);
      expect(find.text('Mock analysis completed'), findsNothing);
      expect(
        find.text(_openPreview),
        kDebugMode ? findsOneWidget : findsNothing,
      );
    },
  );

  testWidgets(
    'Repeated preview taps open one route and Cancel and Back retain the draft',
    (tester) async {
      await _validateDraft(tester);
      final entry = find.text(_openPreview);
      await tester.ensureVisible(entry);
      await tester.tap(entry);
      await tester.tap(entry, warnIfMissed: false);
      await _finishTransition(tester);
      expect(
        find.byType(TriagePreviewFlow, skipOffstage: false),
        findsOneWidget,
      );
      expect(find.byType(ProcessingScreen), findsOneWidget);
      expect(find.text('Waiting for a sample outcome'), findsOneWidget);
      expect(find.text('UI Preview'), findsOneWidget);

      await _tap(tester, find.text('Cancel Analysis'));
      _expectDraft(tester);
      await _open(tester);
      await tester.binding.handlePopRoute();
      await _finishTransition(tester);
      expect(find.byType(TriagePreviewFlow, skipOffstage: false), findsNothing);
      _expectDraft(tester);
    },
    skip: !kDebugMode,
  );

  testWidgets(
    'Retry stays on one route and Settings and Edit retain the original draft',
    (tester) async {
      await _validateDraft(tester);
      await _open(tester);
      await _choose(tester, 'Unable to Connect');
      expect(
        find.text('Your original report is still available to edit.'),
        findsOneWidget,
      );
      await _tap(tester, find.text('Try Again'));
      expect(find.byType(ProcessingScreen), findsOneWidget);
      expect(
        find.byType(TriagePreviewFlow, skipOffstage: false),
        findsOneWidget,
      );
      await _tap(tester, find.text('Show Sample Outcome'));
      await _tap(tester, find.text('Open Settings'));
      expect(find.byType(SettingsScreen), findsOneWidget);
      expect(find.text('Service Configuration'), findsOneWidget);
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        2,
      );
      await _tab(tester, 'Report');
      _expectDraft(tester);

      await _open(tester);
      await _choose(tester, 'Unknown category and priority');
      expect(find.text('Manual Review Required'), findsOneWidget);
      expect(find.text('Not Assigned'), findsOneWidget);
      await _tap(tester, find.text('Edit Report'));
      _expectDraft(tester);
    },
    skip: !kDebugMode,
  );

  for (final outcome in ['Authentication Failed', 'Service Not Configured']) {
    testWidgets(
      '$outcome opens the existing Settings screen and keeps the report',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(900, 1000);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        await _validateDraft(tester);
        await _open(tester);
        await _choose(tester, outcome);
        await _tap(tester, find.text('Open Settings'));
        expect(find.byType(SettingsScreen), findsOneWidget);
        expect(find.text('Service Configuration'), findsOneWidget);
        expect(
          Navigator.of(tester.element(find.byType(SettingsScreen))).canPop(),
          isFalse,
        );
        await _tab(tester, 'Report');
        _expectDraft(tester);
      },
      skip: !kDebugMode,
    );
  }

  testWidgets(
    'Samples stay separate and Home and confirmed New Report handle the draft',
    (tester) async {
      await _validateDraft(tester);
      await _open(tester);
      await _choose(tester, 'Electrical · High');
      final result = tester.widget<ResultScreen>(find.byType(ResultScreen));
      expect(result.location, 'Block A, ground-floor corridor');
      expect(result.sampleDescription, isNot(_description));
      expect(find.text(_location), findsNothing);
      await _tap(tester, find.text('Back to Home'));
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        0,
      );
      await _tab(tester, 'Report');
      _expectDraft(tester);

      for (final confirmation in ['Cancel', 'Clear']) {
        await _open(tester);
        await _choose(tester, 'Electrical · High');
        await _tap(tester, find.text('Report Another Fault'));
        expect(find.text('Clear this report?'), findsOneWidget);
        await _tap(tester, find.text(confirmation));
        if (confirmation == 'Cancel') {
          _expectDraft(tester);
          expect(find.text('Mock analysis completed'), findsNothing);
        }
      }
      for (final field in ['location', 'report']) {
        expect(
          tester.widget<AppTextField>(_field(field)).controller.text,
          isEmpty,
        );
      }
      expect(find.text('Mock analysis completed'), findsNothing);
    },
    skip: !kDebugMode,
  );
}

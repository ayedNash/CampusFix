import 'package:campus_fix/features/triage/result_screen.dart';
import 'package:campus_fix/shared/widgets/app_text_field.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/campus_fix_app_fixture.dart';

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

Future<void> _tab(WidgetTester tester, String label) => _tap(
  tester,
  find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
);

Future<void> _validateDraft(WidgetTester tester) async {
  await pumpCampusFixApp(tester);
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

void main() {
  testWidgets('Report has no preview entry before or after analysis', (
    tester,
  ) async {
    await pumpCampusFixApp(tester);
    await _tab(tester, 'Report');
    expect(find.text(_openPreview), findsNothing);
    await _tap(tester, find.text('Analyze Report'));
    expect(find.text(_openPreview), findsNothing);

    await _validateDraft(tester);
    expect(find.text(_openPreview), findsNothing);
    expect(find.text('Analyze Report'), findsOneWidget);
    expect(find.text('Clear Report'), findsOneWidget);
    _expectDraft(tester);
  });
}

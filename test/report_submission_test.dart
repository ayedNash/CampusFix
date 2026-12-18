import 'dart:async';

import 'package:campus_fix/app/app.dart';
import 'package:campus_fix/features/report/report_screen.dart';
import 'package:campus_fix/app/app_shell.dart';
import 'package:campus_fix/features/triage/triage_analysis_flow.dart';
import 'package:campus_fix/features/triage/triage_error_screen.dart';
import 'package:campus_fix/features/triage/processing_screen.dart';
import 'package:campus_fix/features/triage/result_screen.dart';
import 'package:campus_fix/features/triage/triage_state.dart';
import 'package:campus_fix/l10n/app_localizations.dart';
import 'package:campus_fix/models/enums/fault_category.dart';
import 'package:campus_fix/models/enums/fault_priority.dart';
import 'package:campus_fix/models/enums/triage_language.dart';
import 'package:campus_fix/models/fault_report.dart';
import 'package:campus_fix/models/triage_result.dart';
import 'package:campus_fix/services/triage_service.dart';
import 'package:campus_fix/services/triage_service_exception.dart';
import 'package:campus_fix/services/triage_service_failure.dart';
import 'package:campus_fix/shared/widgets/app_text_field.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _electrical = TriageResult(
  category: FaultCategory.electrical,
  priority: FaultPriority.high,
  assignedUnit: 'Electrical Maintenance',
  summary: 'Actual response: “Light flickers”.\nSecond line.',
  needsReview: false,
);

const _review = TriageResult(
  category: FaultCategory.plumbing,
  priority: FaultPriority.unknown,
  assignedUnit: 'Plumbing Maintenance',
  summary: 'Paip pecah.',
  needsReview: true,
);

Finder get _feedback => find.byType(TriageAnalysisFlow);
Finder _field(String name) => find.byKey(ValueKey(name));
Finder _inside(String label) =>
    find.descendant(of: _feedback, matching: find.text(label));
ReportScreen _screen(WidgetTester tester) =>
    tester.widget<ReportScreen>(find.byType(ReportScreen, skipOffstage: false));
AppLocalizations _strings(WidgetTester tester) =>
    AppLocalizations.of(tester.element(find.byType(AppBar).first))!;
String _text(WidgetTester tester, String name) =>
    tester.widget<AppTextField>(_field(name)).controller.text;

Future<void> _tap(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 350));
}

Future<void> _back(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}

Future<void> _tab(WidgetTester tester, String label) => _tap(
  tester,
  find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
);

Future<void> _open(
  WidgetTester tester, {
  _PendingService? service,
  bool mock = true,
}) async {
  await tester.pumpWidget(
    CampusFixApp(triageService: service, showMockAnalysis: mock),
  );
  await tester.pumpAndSettle();
  await _tab(tester, 'Report');
}

Future<void> _entry(WidgetTester tester, String key, String text) async {
  await tester.ensureVisible(_field(key));
  await tester.enterText(_field(key), text);
  await tester.pump();
}

Future<void> _fill(
  WidgetTester tester,
  String location,
  String description,
) async {
  await _entry(tester, 'location', location);
  await _entry(tester, 'report', description);
}

Future<void> _submit(WidgetTester tester) => _tap(
  tester,
  find.widgetWithText(FilledButton, _strings(tester).analyzeReport),
);

Future<void> _changeLanguageAndTheme(WidgetTester tester) async {
  await _tab(tester, 'Settings');
  await _tap(tester, find.text('Bahasa Melayu'));
  await _tap(tester, find.text('Mod Gelap'));
}

void main() {
  test('maps application locale codes and falls back to English', () {
    expect(
      ReportScreen.summaryLanguageFor(const Locale('en')),
      TriageLanguage.english,
    );
    expect(
      ReportScreen.summaryLanguageFor(const Locale('ms', 'MY')),
      TriageLanguage.malay,
    );
    expect(
      ReportScreen.summaryLanguageFor(const Locale('fr')),
      TriageLanguage.english,
    );
  });

  testWidgets('missing and whitespace-only fields never invoke the service', (
    tester,
  ) async {
    final service = _PendingService();
    await _open(tester, service: service);
    await _submit(tester);
    expect(find.text(_strings(tester).reportLocationRequired), findsOneWidget);
    expect(
      find.text(_strings(tester).reportDescriptionRequired),
      findsOneWidget,
    );
    await _fill(tester, ' \t ', 'Pipe leaks.');
    await _submit(tester);
    expect(find.text(_strings(tester).reportLocationRequired), findsOneWidget);
    await _fill(tester, 'Block A', ' \n ');
    await _submit(tester);
    expect(
      find.text(_strings(tester).reportDescriptionRequired),
      findsOneWidget,
    );
    expect(service.calls, isEmpty);
    expect(_feedback, findsNothing);
  });

  for (final (name, description, malay) in [
    ('English', 'The window sticks.', false),
    ('Bahasa Melayu', 'Paip bocor.', true),
    ('mixed Unicode', 'Lampu “flickers” ⚠️.\nAras 2!', false),
    ('short ambiguous', '?', false),
  ]) {
    testWidgets(
      'submits $name with captured locale and preserves the editable draft',
      (tester) async {
        final service = _PendingService();
        await _open(tester, service: service);
        if (malay) {
          await _tab(tester, 'Settings');
          await _tap(tester, find.text('Bahasa Melayu'));
          await _tab(tester, 'Laporan');
        }
        const location = '  Café  aras 2  ';
        final report = '  $description  ';
        await _fill(tester, location, report);
        await _submit(tester);

        expect(service.calls, hasLength(1));
        expect(service.calls.single.report.location, location.trim());
        expect(service.calls.single.report.report, description);
        expect(
          service.calls.single.language,
          malay ? TriageLanguage.malay : TriageLanguage.english,
        );
        service.calls.single.completion.complete(_electrical);
        await tester.pumpAndSettle();

        expect(_inside(_electrical.summary), findsOneWidget);
        expect(_inside(_strings(tester).mockAnalysisCompleted), findsOneWidget);
        expect(find.text('Report Validated'), findsNothing);
        expect(find.byType(ResultScreen), findsOneWidget);
        expect(find.byType(ProcessingScreen), findsNothing);
        await _back(tester);
        expect(_text(tester, 'location'), location);
        expect(_text(tester, 'report'), report);
      },
    );
  }

  testWidgets(
    'loading locks fields and actions and rapid double taps call the service once',
    (tester) async {
      final service = _PendingService();
      await _open(tester, service: service);
      await _fill(tester, 'Block A', 'Light flickers.');
      final submit = find.widgetWithText(FilledButton, 'Analyze Report');
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.tap(submit, warnIfMissed: false);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(service.calls, hasLength(1));
      expect(service.calls.single.language, TriageLanguage.english);
      expect(service.calls.single.report.report, 'Light flickers.');
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(find.byType(ProcessingScreen), findsOneWidget);
      expect(_feedback, findsOneWidget);
      expect(submit.hitTestable(), findsNothing);
      expect(tester.widget<FilledButton>(submit).onPressed, isNull);
      expect(tester.widget<AppTextField>(_field('report')).enabled, isFalse);
      expect(_inside(_strings(tester).cancelAnalysis), findsOneWidget);

      service.calls.single.completion.complete(_electrical);
      await tester.pumpAndSettle();
      expect(find.byType(LinearProgressIndicator), findsNothing);
      await _back(tester);
      expect(tester.widget<AppTextField>(_field('report')).enabled, isTrue);
    },
  );

  testWidgets(
    'navigation, appearance and locale changes preserve the active controller',
    (tester) async {
      final service = _PendingService();
      await _open(tester, service: service);
      final controller = _screen(tester).triage;
      await _fill(tester, 'Block A', 'Light flickers.');
      await _submit(tester);

      final settings = tester
          .widget<AppShell>(find.byType(AppShell, skipOffstage: false))
          .settings;
      await settings.setLocale(const Locale('ms'));
      await settings.setThemeMode(ThemeMode.dark);
      await tester.pump();
      expect(_screen(tester).triage, same(controller));
      expect(service.calls, hasLength(1));
      expect(service.calls.single.language, TriageLanguage.english);
      expect(controller.state.status, TriageStatus.loading);

      service.calls.single.completion.complete(_electrical);
      await tester.pumpAndSettle();
      expect(find.byType(NavigationBar), findsNothing);
      expect(_screen(tester).triage, same(controller));
      expect(_inside('Analisis simulasi selesai'), findsOneWidget);
      expect(_inside(_electrical.summary), findsOneWidget);
      await _back(tester);
      expect(_text(tester, 'report'), 'Light flickers.');
      expect(
        Theme.of(tester.element(_field('report'))).brightness,
        Brightness.dark,
      );

      await tester.pumpWidget(CampusFixApp(triageService: service));
      await tester.pumpAndSettle();
      expect(_screen(tester).triage, same(controller));
      expect(service.calls, hasLength(1));
      await _submit(tester);
      expect(service.calls.last.language, TriageLanguage.malay);
      service.calls.last.completion.complete(_review);
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'retry uses the original report and language after a locale change',
    (tester) async {
      final service = _PendingService();
      await _open(tester, service: service);
      await _fill(tester, 'Café', 'Paip pecah.');
      await _submit(tester);
      service.calls.single.completion.completeError(
        const TriageServiceException(TriageServiceFailure.connection),
      );
      await tester.pumpAndSettle();
      expect(
        _inside('The simulation returned a connection failure.'),
        findsOneWidget,
      );
      final settings = tester
          .widget<AppShell>(find.byType(AppShell, skipOffstage: false))
          .settings;
      await settings.setLocale(const Locale('ms'));
      await tester.pump();
      await _tap(tester, _inside(_strings(tester).tryAgain));
      expect(service.calls, hasLength(2));
      expect(service.calls.last.report, same(service.calls.first.report));
      expect(service.calls.last.language, TriageLanguage.english);
      expect(_inside(_strings(tester).mockAnalysisFailed), findsNothing);
      expect(_inside(_strings(tester).tryAgain), findsNothing);
      service.calls.last.completion.complete(_review);
      await tester.pumpAndSettle();
      expect(_inside(_strings(tester).plumbingMaintenance), findsOneWidget);
      expect(_inside(_strings(tester).unknown), findsOneWidget);
      expect(_inside(_strings(tester).manualReviewRequired), findsOneWidget);
      await _back(tester);
      expect(_text(tester, 'report'), 'Paip pecah.');
    },
  );

  for (final (failure, english, malay) in [
    (
      TriageServiceFailure.notConfigured,
      'The simulation returned a configuration failure.',
      'Simulasi menghasilkan kegagalan konfigurasi.',
    ),
    (
      TriageServiceFailure.connection,
      'The simulation returned a connection failure.',
      'Simulasi menghasilkan kegagalan sambungan.',
    ),
    (
      TriageServiceFailure.timeout,
      'Request Timed Out',
      'Permintaan Melebihi Had Masa',
    ),
    (
      TriageServiceFailure.authentication,
      'The simulation returned an authentication failure.',
      'Simulasi menghasilkan kegagalan pengesahan.',
    ),
    (
      TriageServiceFailure.invalidResponse,
      'The returned result could not be validated. No classification has been displayed.',
      'Hasil yang diterima tidak dapat disahkan. Tiada pengelasan dipaparkan.',
    ),
    (
      TriageServiceFailure.serviceUnavailable,
      'Analysis is temporarily unavailable.',
      'Analisis tidak tersedia buat sementara waktu.',
    ),
    (
      TriageServiceFailure.unexpected,
      'An unexpected service issue prevented analysis.',
      'Masalah perkhidmatan yang tidak dijangka menghalang analisis.',
    ),
  ]) {
    testWidgets(
      'localizes mock ${failure.name} safely and invalidates retry on edit',
      (tester) async {
        final service = _PendingService();
        await _open(tester, service: service);
        await _fill(tester, 'Block A', 'DUMMY_PRIVATE_MARKER');
        await _submit(tester);
        service.calls.single.completion.completeError(
          TriageServiceException(failure),
        );
        await tester.pumpAndSettle();
        expect(_inside('Mock analysis failed'), findsOneWidget);
        expect(_inside(english), findsOneWidget);
        expect(_inside('DUMMY_PRIVATE_MARKER'), findsNothing);
        expect(_inside('Open Settings'), findsNothing);
        expect(_inside('Try Again'), findsOneWidget);
        expect(find.byType(TriageErrorScreen), findsOneWidget);
        final settings = tester
            .widget<AppShell>(find.byType(AppShell, skipOffstage: false))
            .settings;
        await settings.setLocale(const Locale('ms'));
        await tester.pump();
        expect(_inside('Analisis simulasi gagal'), findsOneWidget);
        expect(_inside(malay), findsOneWidget);
        await _tap(tester, _inside(_strings(tester).editReport));
        await tester.pumpAndSettle();
        expect(_text(tester, 'report'), 'DUMMY_PRIVATE_MARKER');
        await _entry(tester, 'report', 'Paip bocor.');
        expect(_feedback, findsNothing);
        expect(_screen(tester).triage.canRetry, isFalse);
        expect(service.calls, hasLength(1));
      },
    );
  }

  testWidgets('non-mock configuration failure points to Settings', (
    tester,
  ) async {
    final service = _PendingService();
    await _open(tester, service: service, mock: false);
    expect(find.text('Mock Analysis Mode'), findsNothing);
    await _fill(tester, 'Block A', 'Light flickers.');
    await _submit(tester);
    service.calls.single.completion.completeError(
      const TriageServiceException(TriageServiceFailure.notConfigured),
    );
    await tester.pumpAndSettle();
    expect(_inside('Analysis Error'), findsOneWidget);
    expect(_inside('Try Again'), findsNothing);
    await _tap(tester, _inside('Open Settings'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      2,
    );
    await _tab(tester, 'Report');
    expect(_text(tester, 'report'), 'Light flickers.');
    expect(service.calls, hasLength(1));
    expect(_screen(tester).triage.canRetry, isFalse);
  });

  for (final lateFailure in [false, true]) {
    testWidgets(
      'cancel preserves the draft and ignores late completion (failure: $lateFailure)',
      (tester) async {
        final service = _PendingService();
        await _open(tester, service: service);
        await _fill(tester, 'Block A', 'Light flickers.');
        await _submit(tester);
        if (lateFailure) {
          await _back(tester);
        } else {
          await _tap(tester, _inside(_strings(tester).cancelAnalysis));
          await tester.pumpAndSettle();
        }
        expect(
          find.text(_strings(tester).reportAnalysisCancelled),
          findsOneWidget,
        );
        expect(_text(tester, 'location'), 'Block A');
        expect(_text(tester, 'report'), 'Light flickers.');
        expect(find.text('15 characters'), findsOneWidget);

        await _entry(tester, 'location', 'Block B');
        expect(_feedback, findsNothing);
        await _submit(tester);
        service.calls.last.completion.complete(_review);
        await tester.pumpAndSettle();
        if (lateFailure) {
          service.calls.first.completion.completeError(
            const TriageServiceException(TriageServiceFailure.timeout),
          );
        } else {
          service.calls.first.completion.complete(_electrical);
        }
        await tester.pumpAndSettle();
        expect(_inside(_review.summary), findsOneWidget);
        expect(_inside(_electrical.summary), findsNothing);
        expect(_inside(_strings(tester).mockAnalysisFailed), findsNothing);
      },
    );
  }

  testWidgets('editing a completed result clears it without submitting', (
    tester,
  ) async {
    final service = _PendingService();
    await _open(tester, service: service);
    await _fill(tester, 'Block A', 'Light flickers.');
    await _submit(tester);
    service.calls.single.completion.complete(_electrical);
    await tester.pumpAndSettle();
    expect(_inside(_electrical.summary), findsOneWidget);
    await _tap(tester, _inside(_strings(tester).editReport));
    await tester.pumpAndSettle();
    await _entry(tester, 'location', 'Block B');
    expect(_feedback, findsNothing);
    expect(service.calls, hasLength(1));
  });

  testWidgets(
    'cancelling Clear preserves analysis and confirming Clear resets it',
    (tester) async {
      final service = _PendingService();
      await _open(tester, service: service);
      await _fill(tester, 'Block A', 'Light flickers.');
      await _submit(tester);
      service.calls.single.completion.complete(_electrical);
      await tester.pumpAndSettle();

      for (final confirm in [false, false, true].asMap().entries) {
        await _tap(tester, _inside(_strings(tester).reportAnotherFault));
        await tester.pumpAndSettle();
        if (confirm.key == 1) {
          await _back(tester);
        } else {
          await _tap(
            tester,
            find.widgetWithText(TextButton, confirm.value ? 'Clear' : 'Cancel'),
          );
        }
        await tester.pumpAndSettle();
        if (!confirm.value) {
          expect(_inside(_electrical.summary), findsOneWidget);
          expect(find.byType(ResultScreen), findsOneWidget);
        }
      }
      expect(_feedback, findsNothing);
      expect(_text(tester, 'location'), isEmpty);
      expect(_text(tester, 'report'), isEmpty);
      expect(find.text('0 characters'), findsOneWidget);
      expect(_screen(tester).triage.state.status, TriageStatus.idle);
    },
  );

  testWidgets(
    'app disposal invalidates a pending analysis and keeps the injected service owned by its caller',
    (tester) async {
      final service = _PendingService();
      await _open(tester, service: service);
      final controller = _screen(tester).triage;
      await _fill(tester, 'Block A', 'Light flickers.');
      await _submit(tester);
      await tester.pumpWidget(const SizedBox.shrink());
      expect(controller.retry, throwsStateError);
      service.calls.single.completion.complete(_electrical);
      await tester.pumpAndSettle();
      expect(service.disposed, isFalse);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('long mock feedback fits 320 dp with large text in Dark mode', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    tester.binding.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(
      tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
    );

    await _open(tester);
    await _changeLanguageAndTheme(tester);
    await _tab(tester, 'Laporan');
    final description = List.filled(
      20,
      'Lampu tidak berfungsi di bilik ini.',
    ).join('\n');
    await _fill(tester, 'Blok A', description);
    await _submit(tester);
    await tester.pumpAndSettle();

    expect(
      _inside('Kerosakan dilaporkan di Blok A: "$description"'),
      findsOneWidget,
    );
    await tester.ensureVisible(_inside(_strings(tester).routingDisclaimer));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await _back(tester);
    expect(_text(tester, 'report'), description);
  });

  testWidgets('synchronous typed failure supports Back without resubmitting', (
    tester,
  ) async {
    final service = _PendingService(
      synchronousFailure: TriageServiceFailure.timeout,
    );
    await _open(tester, service: service);
    await _fill(tester, 'Block A', 'Light flickers.');
    await _submit(tester);
    await tester.pumpAndSettle();
    expect(find.byType(TriageErrorScreen), findsOneWidget);
    expect(find.byType(ProcessingScreen), findsNothing);
    expect(service.calls, hasLength(1));
    await _back(tester);
    expect(_feedback, findsNothing);
    expect(_text(tester, 'report'), 'Light flickers.');
    expect(_screen(tester).triage.canRetry, isFalse);
  });

  testWidgets(
    'multiple retries reuse one route, then Home preserves the draft',
    (tester) async {
      final service = _PendingService();
      await _open(tester, service: service);
      await _fill(tester, 'Block A', 'Light flickers.');
      await _submit(tester);
      final flow = tester.element(_feedback);
      for (final failure in [
        TriageServiceFailure.timeout,
        TriageServiceFailure.serviceUnavailable,
      ]) {
        final count = service.calls.length;
        service.calls.last.completion.completeError(
          TriageServiceException(failure),
        );
        await tester.pumpAndSettle();
        final retry = _inside('Try Again');
        await tester.ensureVisible(retry);
        await tester.tap(retry);
        await tester.tap(retry, warnIfMissed: false);
        await tester.pump();
        expect(service.calls, hasLength(count + 1));
        expect(service.calls.last.report, same(service.calls.first.report));
        expect(tester.element(_feedback), same(flow));
        expect(find.byType(ProcessingScreen), findsOneWidget);
      }
      service.calls.last.completion.complete(_electrical);
      await tester.pumpAndSettle();
      await _tap(tester, _inside(_strings(tester).backToHome));
      await tester.pumpAndSettle();
      expect(_feedback, findsNothing);
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        0,
      );
      await _tab(tester, 'Report');
      expect(_text(tester, 'report'), 'Light flickers.');
      expect(service.calls, hasLength(3));
    },
  );

  for (final (category, unit) in [
    (FaultCategory.unknown, null),
    (FaultCategory.electrical, 'Electrical Maintenance'),
  ]) {
    testWidgets(
      'known priority with review preserves the ${category.name} assignment',
      (tester) async {
        final service = _PendingService();
        await _open(tester, service: service);
        await _fill(tester, 'Block A', 'Sparks reported.');
        await _submit(tester);
        service.calls.single.completion.complete(
          TriageResult(
            category: category,
            priority: FaultPriority.high,
            assignedUnit: unit,
            summary: 'Sparks reported.',
            needsReview: true,
          ),
        );
        await tester.pumpAndSettle();
        expect(_inside(unit ?? 'Not Assigned'), findsOneWidget);
        expect(_inside('High'), findsOneWidget);
        expect(_inside('Manual Review Required'), findsOneWidget);
        expect(find.byType(TriageErrorScreen), findsNothing);
      },
    );
  }

  const cases = [
    (
      'A',
      'Block A, Room 204',
      'Sparks are coming from the electrical socket.',
      'Electrical',
      'High',
      'Electrical Maintenance',
      false,
    ),
    (
      'B',
      'Library, Ground Floor',
      'Water is leaking continuously from the pipe.',
      'Plumbing',
      'Medium',
      'Plumbing Maintenance',
      false,
    ),
    (
      'C',
      'Lecture Hall B',
      'Minor scratches on the classroom table.',
      'Facilities',
      'Low',
      'Facilities Maintenance',
      false,
    ),
    (
      'D',
      'Bilik 201 Cengal 1',
      'Air paip pecah',
      'Plumbing',
      'Unknown',
      'Plumbing Maintenance',
      true,
    ),
    (
      'E',
      'Near the library',
      'Something is wrong.',
      'Unknown',
      'Unknown',
      'Not Assigned',
      true,
    ),
    (
      'F',
      'Makmal Komputer 2',
      'Air conditioner tidak berfungsi.',
      'Electrical',
      'Medium',
      'Electrical Maintenance',
      false,
    ),
  ];

  for (final (id, location, description, category, priority, unit, review)
      in cases) {
    testWidgets(
      'actual mock case $id displays the report-specific result without configuration',
      (tester) async {
        await _open(tester);
        expect(find.text('Mock Analysis Mode'), findsOneWidget);
        await _fill(tester, location, description);
        await _submit(tester);
        await tester.pumpAndSettle();

        expect(_inside('Mock analysis completed'), findsOneWidget);
        expect(_inside(category), findsNWidgets(category == priority ? 2 : 1));
        expect(_inside(priority), findsNWidgets(category == priority ? 2 : 1));
        expect(_inside(unit), findsOneWidget);
        expect(
          _inside('Fault reported at $location: "$description"'),
          findsOneWidget,
        );
        expect(
          _inside(
            review ? 'Manual Review Required' : 'Manual Review Not Required',
          ),
          findsOneWidget,
        );
        expect(
          _inside(
            'Routing suggestion only. No maintenance ticket has been submitted.',
          ),
          findsOneWidget,
        );
        expect(_inside('null'), findsNothing);
        expect(find.byType(ResultScreen), findsOneWidget);
      },
    );
  }
}

final class _PendingService implements TriageService {
  _PendingService({this.synchronousFailure});

  final TriageServiceFailure? synchronousFailure;
  final calls = <_Call>[];
  bool disposed = false;

  @override
  Future<TriageResult> analyze(
    FaultReport report, {
    required TriageLanguage language,
  }) {
    final call = _Call(report, language);
    calls.add(call);
    if (synchronousFailure case final failure?) {
      throw TriageServiceException(failure);
    }
    return call.completion.future;
  }

  void dispose() => disposed = true;
}

final class _Call {
  _Call(this.report, this.language);
  final FaultReport report;
  final TriageLanguage language;
  final completion = Completer<TriageResult>();
}

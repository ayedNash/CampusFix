import 'package:campus_fix/core/theme/app_theme.dart';
import 'package:campus_fix/features/triage/preview/triage_preview_data.dart';
import 'package:campus_fix/features/triage/preview/triage_preview_flow.dart';
import 'package:campus_fix/features/triage/processing_screen.dart';
import 'package:campus_fix/features/triage/result_screen.dart';
import 'package:campus_fix/features/triage/triage_error_screen.dart';
import 'package:campus_fix/features/triage/widgets/category_indicator.dart';
import 'package:campus_fix/features/triage/widgets/triage_page.dart';
import 'package:campus_fix/l10n/app_localizations.dart';
import 'package:campus_fix/shared/widgets/priority_indicator.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _app(
  WidgetBuilder builder, {
  Locale locale = const Locale('en'),
  ThemeMode mode = ThemeMode.light,
}) {
  return MaterialApp(
    locale: locale,
    theme: AppTheme.light,
    darkTheme: AppTheme.dark,
    themeMode: mode,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Builder(builder: builder),
  );
}

void _noAction() {}

Finder _cardValue(String heading, String value) => find.descendant(
  of: find.widgetWithText(ResultDetailCard, heading),
  matching: find.text(value),
);

void main() {
  testWidgets(
    'Processing is localized and indeterminate with a labelled status',
    (tester) async {
      await tester.pumpWidget(
        _app(
          (_) => const ProcessingScreen(onCancel: _noAction),
          locale: const Locale('ms'),
        ),
      );
      expect(find.text('Analisis Laporan'), findsOneWidget);
      expect(find.text('Sedang menganalisis laporan anda'), findsOneWidget);
      expect(find.text('Sedang memproses laporan...'), findsOneWidget);
      expect(find.text('Batalkan Analisis'), findsOneWidget);
      expect(
        tester
            .widget<LinearProgressIndicator>(
              find.byType(LinearProgressIndicator),
            )
            .value,
        isNull,
      );
      expect(find.textContaining(RegExp(r'\d+\s*%')), findsNothing);
    },
  );

  for (final (index, category, priority, unit, review) in [
    (0, 'Electrical', 'High', 'Electrical Maintenance', false),
    (1, 'Plumbing', 'Medium', 'Plumbing Maintenance', false),
    (2, 'Facilities', 'Low', 'Facilities Maintenance', false),
    (3, 'Unknown', 'Unknown', 'Not Assigned', true),
    (4, 'Electrical', 'Unknown', 'Electrical Maintenance', true),
    (5, 'Facilities', 'Low', 'Facilities Maintenance', true),
  ]) {
    final name = review
        ? 'requires manual review'
        : 'completes without manual review';
    testWidgets('$category with $priority priority $name', (tester) async {
      await tester.pumpWidget(
        _app((context) {
          final strings = AppLocalizations.of(context)!;
          final sample = previewOutcomes(strings)[index] as PreviewResult;
          return ResultScreen(
            location: sample.location,
            sampleDescription: sample.description,
            category: sample.category,
            priority: sample.priority,
            assignedUnit: sample.assignedUnit,
            summary: sample.summary,
            needsReview: sample.needsReview,
            onEditReport: _noAction,
            onNewReport: _noAction,
            onHome: _noAction,
          );
        }),
      );

      expect(find.text('UI Preview'), findsOneWidget);
      expect(find.text('Triage Result'), findsOneWidget);
      expect(_cardValue('Category', category), findsOneWidget);
      expect(_cardValue('Priority', priority), findsOneWidget);
      expect(_cardValue('Suggested Maintenance Unit', unit), findsOneWidget);
      final result = tester.widget<ResultScreen>(find.byType(ResultScreen));
      expect(_cardValue('Campus Location', result.location), findsOneWidget);
      expect(_cardValue('Report Summary', result.summary), findsOneWidget);
      expect(
        find.text(
          review ? 'Manual Review Required' : 'Manual Review Not Required',
        ),
        findsOneWidget,
      );
      expect(
        find.text(review ? 'Edit Report' : 'Report Another Fault'),
        findsOneWidget,
      );
      expect(find.text('Back to Home'), findsOneWidget);
      expect(
        find.text(
          'Routing suggestion only. No maintenance ticket has been submitted.',
        ),
        findsOneWidget,
      );
      expect(find.byType(TriageErrorScreen), findsNothing);
    });
  }

  testWidgets(
    'Result displays the supplied unit and wraps a long Malay summary in Dark',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 640);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      tester.binding.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(
        tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
      );
      final repeated = List.filled(
        12,
        'Terdapat kerosakan pada paip di bawah singki.',
      ).join(' ');
      final summary = '$repeated\nLokasi telah dinyatakan.';
      final location = 'Blok A, tingkat dua, bilik 204';
      await tester.pumpWidget(
        _app(
          (context) => ResultScreen(
            location: location,
            category: TriageCategory.electrical,
            priority: TriagePriority.unknown,
            assignedUnit: 'Facilities Maintenance',
            summary: summary,
            needsReview: true,
            onEditReport: _noAction,
            onNewReport: _noAction,
            onHome: _noAction,
          ),
          locale: const Locale('ms'),
          mode: ThemeMode.dark,
        ),
      );
      expect(find.text('Hasil Penilaian'), findsOneWidget);
      expect(find.text('Semakan Manual Diperlukan'), findsOneWidget);
      expect(
        _cardValue(
          'Cadangan Unit Penyelenggaraan',
          'Penyelenggaraan Kemudahan',
        ),
        findsOneWidget,
      );
      expect(_cardValue('Ringkasan Laporan', summary), findsOneWidget);
      expect(find.text('Pratonton Antara Muka'), findsNothing);
      await tester.ensureVisible(find.text('Kembali ke Laman Utama'));
      await tester.pumpAndSettle();
      expect(
        Theme.of(tester.element(find.byType(ResultScreen))).brightness,
        Brightness.dark,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Malay preview selector fits 320 dp at 200 percent text size', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    tester.binding.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(
      tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
    );
    await tester.pumpWidget(
      _app((_) => const TriagePreviewFlow(), locale: const Locale('ms')),
    );
    final selector = find.byType(DropdownButtonFormField<int>);
    await tester.ensureVisible(selector);
    await tester.pump();
    await tester.tap(selector);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 650));
    final choice = find.text('Kategori dan keutamaan tidak diketahui').last;
    await tester.ensureVisible(choice);
    await tester.pump();
    await tester.tap(choice);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 650));
    expect(tester.takeException(), isNull);
    final show = find.text('Papar Hasil Contoh');
    await tester.ensureVisible(show);
    await tester.pump();
    await tester.tap(show);
    await tester.pump();
    expect(find.text('Semakan Manual Diperlukan'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final (failure, heading, description, buttons) in [
    (
      TriageError.connection,
      'Unable to Connect',
      'The CampusFix AI service could not be reached. Check your network connection and service settings.',
      ['Try Again', 'Open Settings', 'Edit Report'],
    ),
    (
      TriageError.timeout,
      'Request Timed Out',
      'The service took too long to respond. Please try again.',
      ['Try Again', 'Edit Report'],
    ),
    (
      TriageError.authentication,
      'Authentication Failed',
      'The service could not authenticate your request. Check the API token in Settings.',
      ['Open Settings', 'Try Again', 'Edit Report'],
    ),
    (
      TriageError.invalidResponse,
      'Invalid AI Response',
      'The returned result could not be validated. No classification has been displayed.',
      ['Try Again', 'Edit Report'],
    ),
    (
      TriageError.notConfigured,
      'Service Not Configured',
      'Save a valid service URL, API token and model in Settings. Debug builds accept HTTP or HTTPS. Profile and release builds require HTTPS.',
      ['Open Settings', 'Edit Report'],
    ),
  ]) {
    testWidgets(
      '$heading shows only its safe explanation and recovery actions',
      (tester) async {
        await tester.pumpWidget(
          _app(
            (context) => TriageErrorScreen(
              error: failure,
              onRetry: _noAction,
              onOpenSettings: _noAction,
              onEditReport: _noAction,
              showPreviewNotice: true,
            ),
          ),
        );
        expect(find.text(heading), findsOneWidget);
        expect(find.text(description), findsOneWidget);
        expect(
          find.text('Your original report is still available to edit.'),
          findsOneWidget,
        );
        expect(find.text('UI Preview'), findsOneWidget);
        for (final action in ['Try Again', 'Open Settings', 'Edit Report']) {
          expect(
            find.text(action),
            buttons.contains(action) ? findsOneWidget : findsNothing,
          );
        }
        expect(find.textContaining('Bearer '), findsNothing);
        expect(find.textContaining('StackTrace'), findsNothing);
        expect(find.byType(ResultScreen), findsNothing);
      },
    );
  }
}

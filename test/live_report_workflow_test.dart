import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:campus_fix/app/app.dart';
import 'package:campus_fix/features/triage/processing_screen.dart';
import 'package:campus_fix/features/triage/result_screen.dart';
import 'package:campus_fix/features/triage/triage_error_screen.dart';
import 'package:campus_fix/l10n/app_localizations.dart';
import 'package:campus_fix/models/service_configuration.dart';
import 'package:campus_fix/services/preferences_service.dart';
import 'package:campus_fix/services/service_config_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'home_navigation_test.dart' show selectDestination, tapVisible;
import 'support/fake_preferences_storage.dart';
import 'support/fake_service_config_storage.dart';

const _location = 'Blok A – café';
const _report = 'Lampu tidak berfungsi.\nNo sparks ⚡.';
const _summary = 'Lampu di Blok A tidak berfungsi.';
const _token = 'dummy-workflow-token';

class _Transport {
  final requests = <http.AbortableRequest>[];
  final responses = <Completer<http.StreamedResponse>>[];
  var creates = 0;
  var closes = 0;

  http.Client create() {
    creates++;
    return _Client(this);
  }

  void reply(
    int index, {
    int status = 200,
    String? body,
    bool unknown = false,
  }) {
    responses[index].complete(
      http.StreamedResponse(
        Stream.value(utf8.encode(body ?? _classification(unknown: unknown))),
        status,
      ),
    );
  }
}

class _Client extends http.BaseClient {
  _Client(this.transport);

  final _Transport transport;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    transport.requests.add(request as http.AbortableRequest);
    final response = Completer<http.StreamedResponse>();
    transport.responses.add(response);
    return response.future;
  }

  @override
  void close() => transport.closes++;
}

String _classification({required bool unknown}) => jsonEncode({
  'choices': [
    {
      'finish_reason': 'stop',
      'message': {
        'content': jsonEncode({
          'category': unknown ? 'unknown' : 'electrical',
          'priority': unknown ? 'unknown' : 'medium',
          'assigned_unit': unknown ? null : 'Electrical Maintenance',
          'summary': _summary,
          'needs_review': unknown,
        }),
      },
    },
  ],
});

Future<void> _save(
  ServiceConfigRepository repository, {
  bool updated = false,
}) => repository.save(
  ServiceConfigurationValidation.prepare(
    baseUrl: updated
        ? 'https://updated.example.invalid'
        : 'https://initial.example.invalid/team',
    apiToken: updated ? 'dummy-updated-token' : _token,
    modelId: updated ? 'fixture:new' : 'fixture:initial',
  )!,
);

AppLocalizations _strings(WidgetTester tester) => AppLocalizations.of(
  tester.element(find.byType(NavigationBar, skipOffstage: false)),
)!;

Finder _field(String key) => find.byKey(ValueKey(key));

Future<void> _draft(WidgetTester tester) async {
  await selectDestination(tester, _strings(tester).report);
  await tester.enterText(_field('location'), _location);
  await tester.enterText(_field('report'), _report);
  await tester.pumpAndSettle();
}

Future<void> _start(WidgetTester tester) async {
  final button = find.text(_strings(tester).analyzeReport);
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 350));
}

Map<String, dynamic> _userData(http.AbortableRequest request) {
  final payload =
      jsonDecode(utf8.decode(request.bodyBytes)) as Map<String, dynamic>;
  final messages = payload['messages'] as List<dynamic>;
  return jsonDecode(messages.last['content'] as String) as Map<String, dynamic>;
}

void _expectDraft(WidgetTester tester) {
  expect(
    tester
        .widget<TextFormField>(
          find.descendant(
            of: _field('location'),
            matching: find.byType(TextFormField),
          ),
        )
        .controller
        ?.text,
    _location,
  );
  expect(
    tester
        .widget<TextFormField>(
          find.descendant(
            of: _field('report'),
            matching: find.byType(TextFormField),
          ),
        )
        .controller
        ?.text,
    _report,
  );
}

void main() {
  late _Transport transport;
  late FakeServiceConfigStorage storage;
  late ServiceConfigRepository repository;
  late FakePreferencesStorage preferences;

  setUp(() {
    transport = _Transport();
    storage = FakeServiceConfigStorage();
    preferences = FakePreferencesStorage();
  });

  Future<void> open(WidgetTester tester, {bool configured = true}) async {
    repository = storage.repository();
    if (configured) await _save(repository);
    await tester.pumpWidget(
      CampusFixApp(
        preferences: PreferencesService(storage: preferences),
        serviceConfigRepository: repository,
        triageClientFactory: transport.create,
      ),
    );
    await tester.pumpAndSettle();
    expect(transport.creates, 0);
  }

  testWidgets(
    'default app sends a live POST with saved values and displays the validated result',
    (tester) async {
      await open(tester);
      await selectDestination(tester, _strings(tester).settings);
      expect(find.text(_strings(tester).configuredNotTested), findsOneWidget);
      expect(
        tester
            .widget<OutlinedButton>(
              find.widgetWithText(
                OutlinedButton,
                _strings(tester).testConnection,
              ),
            )
            .onPressed,
        isNull,
      );
      await tester.enterText(
        _field('baseUrl'),
        'https://draft.example.invalid',
      );
      await tester.enterText(_field('apiToken'), 'dummy-unsaved-token');
      await tester.enterText(_field('modelId'), 'draft-model');
      await _draft(tester);
      expect(find.text(_strings(tester).mockAnalysisMode), findsNothing);
      expect(transport.creates, 0);

      await _start(tester);
      expect(find.byType(ProcessingScreen), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(transport.requests, hasLength(1));
      final request = transport.requests.single;
      expect(request.method, 'POST');
      expect(
        request.url.toString(),
        'https://initial.example.invalid/team/api/chat/completions',
      );
      expect(request.headers['authorization'] == 'Bearer $_token', isTrue);
      expect((jsonDecode(request.body) as Map)['model'], 'fixture:initial');
      expect(_userData(request), {
        'location': _location,
        'report': _report,
        'summary_language': 'en',
      });
      transport.reply(0);
      await tester.pumpAndSettle();

      final strings = _strings(tester);
      final result = tester.widget<ResultScreen>(find.byType(ResultScreen));
      final elapsed = result.elapsed!;
      expect(elapsed, greaterThanOrEqualTo(Duration.zero));
      expect(find.text(_summary), findsOneWidget);
      expect(find.text(strings.electricalMaintenance), findsOneWidget);
      expect(find.text(strings.aiRoutingRecommendation), findsOneWidget);
      expect(
        find.text(
          strings.analysisElapsed(
            NumberFormat.decimalPatternDigits(
              locale: strings.localeName,
              decimalDigits: 1,
            ).format(elapsed.inMicroseconds / Duration.microsecondsPerSecond),
          ),
        ),
        findsOneWidget,
      );
      expect(find.text(strings.routingDisclaimer), findsOneWidget);
      expect(find.text(strings.mockAnalysisCompleted), findsNothing);
      expect(transport.closes, 1);
      await tapVisible(tester, find.text(strings.editReport));
      _expectDraft(tester);
    },
  );

  testWidgets('valid unknown result in Malay and Dark mode offers review', (
    tester,
  ) async {
    preferences.values.addAll({
      'campusfix.locale': 'ms',
      'campusfix.theme_mode': 'dark',
    });
    await open(tester);
    await _draft(tester);
    await _start(tester);
    expect(_userData(transport.requests.single)['summary_language'], 'ms');
    transport.reply(0, unknown: true);
    await tester.pumpAndSettle();
    final strings = _strings(tester);
    final result = find.byType(ResultScreen);
    expect(tester.widget<ResultScreen>(result).needsReview, isTrue);
    expect(Theme.of(tester.element(result)).brightness, Brightness.dark);
    expect(find.text(strings.notAssigned), findsOneWidget);
    expect(find.text(strings.aiRoutingRecommendation), findsOneWidget);
    expect(find.text(_summary), findsOneWidget);
  });

  for (final secureFailure in [false, true]) {
    testWidgets(
      '${secureFailure ? 'Unreadable' : 'Missing'} configuration opens Settings with the draft intact',
      (tester) async {
        await open(tester, configured: secureFailure);
        if (secureFailure) {
          storage.credentials.beforeRead = () async =>
              throw StateError('private fixture');
        }
        await _draft(tester);
        await _start(tester);
        await tester.pumpAndSettle();
        final strings = _strings(tester);
        expect(find.text(strings.notConfiguredDescription), findsOneWidget);
        expect(find.textContaining('private fixture'), findsNothing);
        expect(transport.creates, 0);
        await tapVisible(tester, find.text(strings.openSettings));
        expect(find.text(strings.serviceConfiguration), findsOneWidget);
        await selectDestination(tester, strings.report);
        _expectDraft(tester);
        expect(transport.creates, 0);
      },
    );
  }

  for (final (status, error, heading) in [
    (401, null, 'Authentication Failed'),
    (503, null, 'Analysis unavailable'),
    (200, null, 'Invalid AI Response'),
    (null, const SocketException('private fixture'), 'Unable to Connect'),
    (null, TimeoutException('private fixture'), 'Request Timed Out'),
    (null, Exception('private fixture'), 'Unexpected analysis failure'),
  ]) {
    testWidgets('live failure shows $heading without producing a result', (
      tester,
    ) async {
      await open(tester);
      await _draft(tester);
      await _start(tester);
      if (status != null) {
        transport.reply(0, status: status, body: '{"private fixture":');
      } else {
        transport.responses.single.completeError(error!);
      }
      await tester.pumpAndSettle();
      expect(find.byType(TriageErrorScreen), findsOneWidget);
      expect(find.text(heading), findsOneWidget);
      expect(find.textContaining('private fixture'), findsNothing);
      expect(find.byType(ResultScreen), findsNothing);
      expect(transport.requests, hasLength(1));
      expect(transport.closes, 1);
    });
  }

  testWidgets(
    'explicit retry uses a new saved configuration with the original snapshot',
    (tester) async {
      preferences.values['campusfix.locale'] = 'ms';
      await open(tester);
      await _draft(tester);
      await _start(tester);
      transport.reply(0, status: 503, body: '');
      await tester.pumpAndSettle();
      await _save(repository, updated: true);
      final retry = find.text(_strings(tester).tryAgain);
      await tester.ensureVisible(retry);
      await tester.tap(retry);
      await tester.pump();
      expect(find.byType(ProcessingScreen), findsOneWidget);
      expect(transport.requests, hasLength(2));
      expect(transport.requests.last.url.host, 'updated.example.invalid');
      expect(
        _userData(transport.requests.last),
        _userData(transport.requests.first),
      );
      transport.reply(1);
      await tester.pumpAndSettle();
      expect(find.byType(ResultScreen), findsOneWidget);
      expect(transport.closes, 2);
    },
  );

  for (final lateFailure in [false, true]) {
    testWidgets(
      'cancel aborts the client and ignores a late ${lateFailure ? 'failure' : 'result'}',
      (tester) async {
        await open(tester);
        await _draft(tester);
        await _start(tester);
        var aborted = false;
        unawaited(
          transport.requests.first.abortTrigger!.then((_) => aborted = true),
        );
        await tapVisible(tester, find.text(_strings(tester).cancelAnalysis));
        expect(aborted, isTrue);
        expect(transport.closes, 1);
        _expectDraft(tester);
        await _start(tester);
        if (lateFailure) {
          transport.responses.first.completeError(
            const SocketException('late fixture'),
          );
        } else {
          transport.reply(0, unknown: true);
        }
        await tester.pump();
        expect(find.byType(ProcessingScreen), findsOneWidget);
        transport.reply(1);
        await tester.pumpAndSettle();
        expect(
          tester.widget<ResultScreen>(find.byType(ResultScreen)).needsReview,
          isFalse,
        );
        expect(transport.closes, 2);
      },
    );
  }

  testWidgets('disposing the app aborts an active live request', (
    tester,
  ) async {
    await open(tester);
    await _draft(tester);
    await _start(tester);
    var aborted = false;
    unawaited(
      transport.requests.single.abortTrigger!.then((_) => aborted = true),
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    expect(aborted, isTrue);
    expect(transport.closes, 1);
    transport.reply(0);
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:campus_fix/core/network/api_timeouts.dart';
import 'package:campus_fix/core/prompts/triage_system_prompt.dart';
import 'package:campus_fix/features/settings/service_config_controller.dart';
import 'package:campus_fix/models/enums/fault_category.dart';
import 'package:campus_fix/models/enums/fault_priority.dart';
import 'package:campus_fix/models/enums/triage_language.dart';
import 'package:campus_fix/models/fault_report.dart';
import 'package:campus_fix/models/service_configuration.dart';
import 'package:campus_fix/services/api_triage_service.dart';
import 'package:campus_fix/services/preferences_service.dart';
import 'package:campus_fix/services/secure_storage_service.dart';
import 'package:campus_fix/services/service_config_repository.dart';
import 'package:campus_fix/services/triage_service_exception.dart';
import 'package:campus_fix/services/triage_service_failure.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../support/fake_service_config_storage.dart';
import '../network/chat_completion_response_parser_test.dart'
    show classification, envelope;

const _url = 'https://service.example.invalid:8443/tenant';
const _token = 'dummy-service-token';
const _model = 'Fixture/model:Preview';

class _Client extends http.BaseClient {
  _Client(this.handler);

  final Future<http.StreamedResponse> Function(http.AbortableRequest) handler;
  var sends = 0;
  var closes = 0;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    sends++;
    return handler(request as http.AbortableRequest);
  }

  @override
  void close() => closes++;
}

http.StreamedResponse _response(String body, {int status = 200}) =>
    http.StreamedResponse(Stream.value(utf8.encode(body)), status);

final _valid = classification(FaultCategory.electrical);
final _validBody = envelope(jsonEncode(_valid));

Matcher _fails(TriageServiceFailure failure) => throwsA(
  isA<TriageServiceException>()
      .having((error) => error.failure, 'failure', failure)
      .having(
        (error) => error.toString(),
        'safe diagnostic',
        startsWith('TriageServiceException(${failure.name}'),
      )
      .having(
        (error) => error.toString(),
        'redacted',
        isNot(
          anyOf(contains(_token), contains('private-marker'), contains(_url)),
        ),
      ),
);

void main() {
  late FakeServiceConfigStorage storage;
  late ServiceConfigRepository repository;
  late FaultReport report;

  setUp(() {
    storage = FakeServiceConfigStorage();
    repository = storage.repository();
    report = FaultReport(
      location: 'Blok α',
      report: 'Lampu "utama" padam.\nNo sparks ⚡.',
    );
  });

  Future<void> save({
    String url = _url,
    String model = _model,
    String token = _token,
  }) => repository.save(
    ServiceConfigurationValidation.prepare(
      baseUrl: url,
      apiToken: token,
      modelId: model,
    )!,
  );

  for (final (body, status, expected, stage) in [
    (_validBody, 200, 'passed', null),
    ('{"choices":', 200, 'failed', 'envelope'),
    (envelope('{"category":'), 200, 'failed', 'classification'),
    (
      envelope(jsonEncode({..._valid, 'assigned_unit': null})),
      200,
      'failed',
      null,
    ),
    (
      '{"error":"Bearer $_token; cookie=private-cookie; $_url"}',
      401,
      'failed',
      null,
    ),
  ]) {
    test(
      'diagnostic capture for $expected response at HTTP $status ($stage)',
      () async {
        await save();
        final logs = <String>[];
        final previous = debugPrint;
        debugPrint = (message, {wrapWidth}) => logs.add(message!);
        addTearDown(() => debugPrint = previous);
        final client = _Client((_) async => _response(body, status: status));
        final service = ApiTriageService(
          repository: repository,
          clientFactory: () => client,
        );
        final result = service.analyze(
          FaultReport(
            location: 'Synthetic Test Block A',
            report: 'The classroom lights are not working.',
          ),
          language: TriageLanguage.english,
        );
        if (expected == 'passed') {
          await result;
        } else {
          await expectLater(
            result,
            _fails(
              status == 401
                  ? TriageServiceFailure.authentication
                  : TriageServiceFailure.invalidResponse,
            ),
          );
        }
        if (!const bool.fromEnvironment('CAMPUSFIX_API_DIAGNOSTICS')) {
          expect(logs, isEmpty);
          return;
        }
        final log = logs.single;
        expect(log, isNot(contains(_token)));
        expect(log, isNot(contains(_url)));
        expect(log, isNot(contains('private-cookie')));
        final data = jsonDecode(log.substring(log.indexOf('{'))) as Map;
        expect(data['http_status'], status);
        expect(data['body_capture'], 'complete');
        expect(data['validation_status'], expected);
        expect(data['request_duration_ms'], isNonNegative);
        expect((data['json_decoding_error'] as Map?)?['stage'], stage);
        if (status == 200 && body.startsWith('{"id"')) {
          expect(data['message_content_chunks'], isNotNull);
          if (expected == 'failed' && stage == null) {
            expect(
              (data['classification_error'] as Map)['violations'],
              isNotEmpty,
            );
          }
        }

        final otherClient = _Client((_) async => _response(_validBody));
        await ApiTriageService(
          repository: repository,
          clientFactory: () => otherClient,
        ).analyze(report, language: TriageLanguage.english);
        expect(logs, hasLength(1));
      },
    );
  }

  for (final (language, code) in [
    (TriageLanguage.english, 'en'),
    (TriageLanguage.malay, 'ms'),
  ]) {
    test('builds one authenticated UTF-8 POST for $code', () async {
      await save();
      final client = _Client((request) async {
        expect(request.method, 'POST');
        expect(request.url.toString(), '$_url/api/chat/completions');
        expect(request.followRedirects, isFalse);
        expect(request.headers['authorization'], 'Bearer $_token');
        expect(
          request.headers['content-type'],
          'application/json; charset=utf-8',
        );
        expect(request.headers['accept'], 'application/json');
        expect(
          request.headers.keys.map((header) => header.toLowerCase()),
          unorderedEquals(['authorization', 'accept', 'content-type']),
        );
        expect(request.url.toString(), isNot(contains(_token)));
        final body = utf8.decode(request.bodyBytes);
        expect(body, isNot(contains(_token)));
        final decoded = jsonDecode(body) as Map<String, dynamic>;
        expect(decoded['model'], _model);
        expect(decoded['stream'], false);
        expect(decoded['temperature'], 0);
        final messages = decoded['messages'] as List<dynamic>;
        expect(messages[0], {
          'role': 'system',
          'content': TriageSystemPrompt.text,
        });
        expect(messages[1]['role'], 'user');
        expect(jsonDecode(messages[1]['content'] as String), {
          ...report.toJson(),
          'summary_language': code,
        });
        return _response(_validBody);
      });
      final result = await ApiTriageService(
        repository: repository,
        clientFactory: () => client,
      ).analyze(report, language: language);
      expect(result.category, FaultCategory.electrical);
      expect(client.sends, 1);
      expect(client.closes, 1);
    });
  }

  for (final (category, priority, review) in [
    (FaultCategory.plumbing, FaultPriority.medium, false),
    (FaultCategory.facilities, FaultPriority.low, true),
    (FaultCategory.unknown, FaultPriority.high, true),
    (FaultCategory.electrical, FaultPriority.unknown, true),
  ]) {
    test(
      'returns the validated ${category.name}/${priority.name} outcome',
      () async {
        await save();
        final fields = classification(
          category,
          priority: priority,
          review: review,
        );
        final client = _Client(
          (_) async => _response(envelope(jsonEncode(fields))),
        );
        final result = await ApiTriageService(
          repository: repository,
          clientFactory: () => client,
        ).analyze(report, language: TriageLanguage.malay);
        expect(result.category, category);
        expect(result.priority, priority);
        expect(result.needsReview, review);
        expect(result.assignedUnit, fields['assigned_unit']);
        expect(result.summary, fields['summary']);
      },
    );
  }

  test('reloads saved configuration while each in-flight request keeps its snapshot', () async {
    await save();
    final settings = ServiceConfigController(repository: repository);
    addTearDown(settings.dispose);
    await settings.initialize();
    settings.baseUrl.text = 'https://draft.example.invalid';
    settings.apiToken.text = 'dummy-unsaved-token';
    final started = Completer<http.AbortableRequest>();
    final response = Completer<http.StreamedResponse>();
    final first = _Client((request) {
      started.complete(request);
      return response.future;
    });
    final second = _Client((request) async {
      expect(request.url.host, 'updated.example.invalid');
      expect(request.headers['authorization'], 'Bearer dummy-updated-token');
      expect((jsonDecode(request.body) as Map)['model'], 'fixture:new');
      return _response(_validBody);
    });
    final clients = [first, second].iterator;
    final service = ApiTriageService(
      repository: repository,
      clientFactory: () {
        clients.moveNext();
        return clients.current;
      },
    );
    final pending = service.analyze(report, language: TriageLanguage.english);
    final initialRequest = await started.future;
    await save(
      url: 'https://updated.example.invalid',
      token: 'dummy-updated-token',
      model: 'fixture:new',
    );
    expect(initialRequest.url.toString(), '$_url/api/chat/completions');
    expect(initialRequest.headers['authorization'], 'Bearer $_token');
    response.complete(_response(_validBody));
    await pending;
    await service.analyze(report, language: TriageLanguage.english);
    expect([first.closes, second.closes], [1, 1]);
  });

  for (final reason in [
    'missing',
    'partial',
    'corrupted',
    'secure read failure',
    'HTTP not approved',
    'different HTTP path',
    'non-ASCII header',
  ]) {
    test('rejects $reason before allocating a network client', () async {
      switch (reason) {
        case 'partial':
          await save();
          storage.credentials.values.remove(SecureStorageService.tokenKey);
        case 'corrupted':
          await save();
          storage.preferences.values[PreferencesService.serviceKey] =
              'private-marker';
        case 'secure read failure':
          storage.credentials.beforeRead = () async =>
              throw StateError('private-marker');
        case 'HTTP not approved':
          await save(url: 'http://192.168.0.2');
        case 'different HTTP path':
          await save(url: 'http://service.example.invalid/other');
        case 'non-ASCII header':
          await save(token: 'dummy-⚡');
      }
      final service = ApiTriageService(
        repository: repository,
        allowedDebugHttpBaseUrl: reason == 'different HTTP path'
            ? 'http://service.example.invalid/approved/'
            : null,
        clientFactory: () => throw StateError('Unexpected client allocation'),
      );
      await expectLater(
        service.analyze(report, language: TriageLanguage.english),
        _fails(TriageServiceFailure.notConfigured),
      );
    });
  }

  test('permits exactly the approved HTTP base in debug', () async {
    await save(url: 'http://service.example.invalid:8080/approved');
    final client = _Client((request) async {
      expect(
        request.url.toString(),
        'http://service.example.invalid:8080/approved/api/chat/completions',
      );
      return _response(_validBody);
    });
    final service = ApiTriageService(
      repository: repository,
      allowedDebugHttpBaseUrl:
          'http://SERVICE.example.invalid:8080/approved///',
      clientFactory: () => client,
    );
    await service.analyze(report, language: TriageLanguage.english);
    expect(client.sends, 1);
  });

  for (final status in [
    302,
    307,
    400,
    401,
    403,
    404,
    429,
    500,
    502,
    503,
    504,
  ]) {
    test(
      'maps HTTP $status safely, cancels the body, and sends once',
      () async {
        await save();
        var cancelled = false;
        final stream = StreamController<List<int>>(
          onCancel: () => cancelled = true,
        );
        final client = _Client((request) async {
          expect(request.followRedirects, isFalse);
          return http.StreamedResponse(
            stream.stream,
            status,
            headers: {
              'location': 'https://unapproved.example.invalid/private-marker',
            },
          );
        });
        final service = ApiTriageService(
          repository: repository,
          clientFactory: () => client,
        );
        await expectLater(
          service.analyze(report, language: TriageLanguage.english),
          _fails(
            status == 401 || status == 403
                ? TriageServiceFailure.authentication
                : TriageServiceFailure.serviceUnavailable,
          ),
        );
        await stream.close();
        expect(cancelled, isTrue);
        expect(client.sends, 1);
        expect(client.closes, 1);
      },
    );
  }

  final badBodies = {
    'malformed outer JSON': '{"private-marker":',
    'invalid choices': '{"choices":[]}',
    'invalid content': envelope(123),
    'truncated output': envelope(jsonEncode(_valid), finishReason: 'length'),
    'invalid inner JSON': envelope('{"private-marker":'),
    'invalid enum': envelope(
      jsonEncode({..._valid, 'category': 'private-marker'}),
    ),
    'invalid routing': envelope(jsonEncode({..._valid, 'assigned_unit': null})),
    'invalid review': envelope(jsonEncode({..._valid, 'priority': 'unknown'})),
    'extra inner field': envelope(jsonEncode({..._valid, 'private-marker': 1})),
    'Markdown wrapper': envelope('```json\n${jsonEncode(_valid)}\n```'),
  };
  for (final entry in badBodies.entries) {
    test('rejects ${entry.key} at the adapter boundary', () async {
      await save();
      final client = _Client((_) async => _response(entry.value));
      final service = ApiTriageService(
        repository: repository,
        clientFactory: () => client,
      );
      await expectLater(
        service.analyze(report, language: TriageLanguage.english),
        _fails(TriageServiceFailure.invalidResponse),
      );
      expect(client.sends, 1);
      expect(client.closes, 1);
    });
  }

  for (final (error, expected) in [
    (const SocketException('private-marker'), TriageServiceFailure.connection),
    (
      const SocketException(
        'HTTP connection timed out after 0:00:10.000000, host: private-marker',
      ),
      TriageServiceFailure.timeout,
    ),
    (
      http.ClientException('private-marker', Uri.parse(_url)),
      TriageServiceFailure.connection,
    ),
    (TimeoutException('private-marker'), TriageServiceFailure.timeout),
    (Exception('private-marker'), TriageServiceFailure.unexpected),
  ]) {
    test('maps ${error.runtimeType} to ${expected.name}', () async {
      await save();
      final client = _Client((_) async => throw error);
      final service = ApiTriageService(
        repository: repository,
        clientFactory: () => client,
      );
      await expectLater(
        service.analyze(report, language: TriageLanguage.english),
        _fails(expected),
      );
      expect(client.sends, 1);
      expect(client.closes, 1);
    });
  }

  test('programming errors remain observable with client cleanup', () async {
    await save();
    final error = StateError('synthetic programming error');
    final client = _Client((_) async => throw error);
    final service = ApiTriageService(
      repository: repository,
      clientFactory: () => client,
    );
    await expectLater(
      service.analyze(report, language: TriageLanguage.english),
      throwsA(same(error)),
    );
    expect(client.closes, 1);
  });

  for (final (description, bytes, contentLength) in [
    ('invalid UTF-8', [0xff], null),
    ('oversize declared body', <int>[], ApiTriageService.maxResponseBytes + 1),
    (
      'oversize streamed body',
      List<int>.filled(ApiTriageService.maxResponseBytes + 1, 0),
      null,
    ),
  ]) {
    test('rejects $description', () async {
      await save();
      final client = _Client(
        (_) async => http.StreamedResponse(
          Stream.value(bytes),
          200,
          contentLength: contentLength,
        ),
      );
      final service = ApiTriageService(
        repository: repository,
        clientFactory: () => client,
      );
      await expectLater(
        service.analyze(report, language: TriageLanguage.english),
        _fails(TriageServiceFailure.invalidResponse),
      );
      expect(client.closes, 1);
    });
  }

  test('deadline aborts a delayed body and closes its owned client', () async {
    await save();
    final aborted = Completer<void>();
    final body = StreamController<List<int>>();
    final client = _Client((request) async {
      unawaited(
        request.abortTrigger!.then((_) {
          body.addError(http.RequestAbortedException(request.url));
          unawaited(body.close());
          aborted.complete();
        }),
      );
      return http.StreamedResponse(body.stream, 200);
    });
    final service = ApiTriageService(
      repository: repository,
      clientFactory: () => client,
      timeouts: const ApiTimeouts(request: Duration(milliseconds: 25)),
    );
    await expectLater(
      service.analyze(report, language: TriageLanguage.english),
      _fails(TriageServiceFailure.timeout),
    );
    await aborted.future;
    expect(client.closes, 1);
  });

  test(
    'cancellation during storage lookup prevents any client allocation',
    () async {
      await save();
      final readStarted = Completer<void>();
      final read = Completer<void>();
      final cancel = Completer<void>();
      storage.credentials.beforeRead = () {
        if (!readStarted.isCompleted) readStarted.complete();
        return read.future;
      };
      final service = ApiTriageService(
        repository: repository,
        clientFactory: () => throw StateError('Unexpected client allocation'),
      );
      final pending = service.analyzeWithCancellation(
        report,
        language: TriageLanguage.english,
        cancelled: cancel.future,
      );
      await readStarted.future;
      cancel.complete();
      await expectLater(pending, _fails(TriageServiceFailure.connection));
      read.complete();
      await repository.load();
    },
  );

  test('deadline also bounds waiting for saved configuration', () async {
    await save();
    final read = Completer<void>();
    storage.credentials.beforeRead = () => read.future;
    final service = ApiTriageService(
      repository: repository,
      clientFactory: () => throw StateError('Unexpected client allocation'),
      timeouts: const ApiTimeouts(request: Duration(milliseconds: 25)),
    );
    await expectLater(
      service.analyze(report, language: TriageLanguage.english),
      _fails(TriageServiceFailure.timeout),
    );
    read.complete();
    await repository.load();
  });

  test(
    'cancels a late response body from a client that ignored abort',
    () async {
      await save();
      final pending = Completer<http.StreamedResponse>();
      final cancelled = Completer<void>();
      final stream = StreamController<List<int>>(onCancel: cancelled.complete);
      final client = _Client((_) => pending.future);
      final service = ApiTriageService(
        repository: repository,
        clientFactory: () => client,
        timeouts: const ApiTimeouts(request: Duration(milliseconds: 25)),
      );
      await expectLater(
        service.analyze(report, language: TriageLanguage.english),
        _fails(TriageServiceFailure.timeout),
      );
      pending.complete(http.StreamedResponse(stream.stream, 200));
      await cancelled.future;
      await stream.close();
      expect(client.closes, 1);
    },
  );

  test(
    'deadline closes the client and consumes a late transport failure',
    () async {
      await save();
      final pending = Completer<http.StreamedResponse>();
      final client = _Client((_) => pending.future);
      final service = ApiTriageService(
        repository: repository,
        clientFactory: () => client,
        timeouts: const ApiTimeouts(request: Duration(milliseconds: 25)),
      );
      await expectLater(
        service.analyze(report, language: TriageLanguage.english),
        _fails(TriageServiceFailure.timeout),
      );
      expect(client.closes, 1);
      pending.completeError(http.ClientException('private-marker'));
      await Future<void>.delayed(Duration.zero);
    },
  );
}

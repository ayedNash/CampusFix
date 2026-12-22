import 'dart:async';

import 'package:campus_fix/core/parsing/triage_parse_failure.dart';
import 'package:campus_fix/features/triage/triage_controller.dart';
import 'package:campus_fix/features/triage/triage_state.dart';
import 'package:campus_fix/models/enums/fault_category.dart';
import 'package:campus_fix/models/enums/fault_priority.dart';
import 'package:campus_fix/models/enums/triage_language.dart';
import 'package:campus_fix/models/fault_report.dart';
import 'package:campus_fix/models/triage_result.dart';
import 'package:campus_fix/services/triage_service.dart';
import 'package:campus_fix/services/triage_service_exception.dart';
import 'package:campus_fix/services/triage_service_failure.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_triage_service.dart';

const _electrical = TriageResult(
  category: FaultCategory.electrical,
  priority: FaultPriority.high,
  assignedUnit: 'Electrical Maintenance',
  summary: 'Reported smoke.',
  needsReview: false,
);

const _uncertain = TriageResult(
  category: FaultCategory.unknown,
  priority: FaultPriority.unknown,
  assignedUnit: null,
  summary: 'Jenis kerosakan tidak jelas.',
  needsReview: true,
);

const _knownCategory = TriageResult(
  category: FaultCategory.plumbing,
  priority: FaultPriority.unknown,
  assignedUnit: 'Plumbing Maintenance',
  summary: 'Paip pecah.',
  needsReview: true,
);

const _timeout = TriageServiceException(TriageServiceFailure.timeout);
const _connection = TriageServiceException(TriageServiceFailure.connection);

void main() {
  late _ControlledService service;
  late TriageController controller;
  late FaultReport first;
  late FaultReport second;
  late List<TriageStatus> notifications;
  late bool disposed;

  setUp(() {
    service = _ControlledService();
    controller = TriageController(service: service);
    first = FaultReport(
      location: 'Café, aras 2',
      report: 'Lampu “flickers”.\n⚠️',
    );
    second = FaultReport(location: 'Library', report: 'A pipe is broken.');
    notifications = [];
    disposed = false;
    controller.addListener(() => notifications.add(controller.state.status));
  });

  tearDown(() {
    if (!disposed) controller.dispose();
  });

  Future<void> start(
    FaultReport report, [
    TriageLanguage language = TriageLanguage.english,
  ]) => controller.analyze(report, language: language);

  test('starts idle and ignores unavailable actions', () async {
    expect(controller.state.status, TriageStatus.idle);
    expect(controller.canRetry, isFalse);
    await controller.retry();
    controller.cancel();
    controller.reset();
    controller.reset();
    expect(service.calls, isEmpty);
    expect(notifications, isEmpty);
  });

  test(
    'publishes loading before invoking service and keeps the returned result',
    () async {
      controller.addListener(() {
        if (controller.state.isLoading) expect(service.calls, isEmpty);
      });

      final analysis = start(first, TriageLanguage.malay);
      expect(controller.state.isLoading, isTrue);
      expect(service.calls.single.report, same(first));
      expect(service.calls.single.language, TriageLanguage.malay);
      expect(first.location, 'Café, aras 2');
      expect(first.report, 'Lampu “flickers”.\n⚠️');
      service.calls.single.completion.complete(_electrical);
      await analysis;
      expect(controller.state.result, same(_electrical));
      expect(controller.state.failure, isNull);
      expect(controller.canRetry, isFalse);
      await controller.retry();
      controller.cancel();
      expect(service.calls, hasLength(1));
      expect(notifications, [TriageStatus.loading, TriageStatus.success]);
    },
  );

  for (final result in [_uncertain, _knownCategory]) {
    test(
      'publishes manual review as success for ${result.category.name}',
      () async {
        final fake = FakeTriageService(Future.value(result));
        final local = TriageController(service: fake);
        addTearDown(local.dispose);
        await local.analyze(first, language: TriageLanguage.malay);
        expect(local.state.isSuccess, isTrue);
        expect(local.state.requiresReview, isTrue);
        expect(local.state.result, same(result));
      },
    );
  }

  test('new requests clear earlier success and failure snapshots', () async {
    final a = start(first);
    expect(controller.state.elapsed, isNull);
    service.calls.last.completion.complete(_electrical);
    await a;
    expect(controller.state.elapsed, isA<Duration>());

    final b = start(second);
    expect(controller.state.result, isNull);
    expect(controller.state.elapsed, isNull);
    expect(controller.state.failure, isNull);
    service.calls.last.completion.completeError(_timeout);
    await b;
    expect(controller.state.failure, TriageServiceFailure.timeout);

    final c = start(first, TriageLanguage.malay);
    expect(controller.state.isLoading, isTrue);
    expect(controller.state.failure, isNull);
    expect(controller.canRetry, isFalse);
    expect(service.calls.last.language, TriageLanguage.malay);
    service.calls.last.completion.complete(_uncertain);
    await c;
    expect(controller.state.result, same(_uncertain));
  });

  for (final failure in TriageServiceFailure.values) {
    test('stores only the identifier for ${failure.name}', () async {
      final analysis = start(first);
      final exception = failure == TriageServiceFailure.invalidResponse
          ? const TriageServiceException.invalidResponse(
              TriageParseFailure.malformedJson,
            )
          : TriageServiceException(failure);
      service.calls.single.completion.completeError(exception);
      await analysis;
      expect(controller.state.failure, failure);
      expect(controller.state.result, isNull);
      expect(controller.canRetry, isTrue);
      expect(service.calls, hasLength(1));
      expect(notifications, [TriageStatus.loading, TriageStatus.failure]);
    });
  }

  test('handles a synchronous typed exception', () async {
    service.synchronousError = _timeout;
    await start(first);
    expect(controller.state.failure, TriageServiceFailure.timeout);
    expect(controller.canRetry, isTrue);
    expect(notifications, [TriageStatus.loading, TriageStatus.failure]);
  });

  for (final synchronous in [true, false]) {
    test(
      'rethrows an untyped defect and clears loading (synchronous: $synchronous)',
      () async {
        final error = StateError('DUMMY_PRIVATE_CONTENT');
        if (synchronous) service.synchronousError = error;
        final analysis = start(first);
        if (!synchronous) service.calls.single.completion.completeError(error);
        await expectLater(analysis, throwsA(same(error)));

        expect(controller.state.status, TriageStatus.idle);
        expect(controller.state.result, isNull);
        expect(controller.state.failure, isNull);
        expect(controller.canRetry, isFalse);
        expect(notifications, [TriageStatus.loading, TriageStatus.idle]);
      },
    );
  }

  test(
    'a service contract defect clears loading and stays observable',
    () async {
      const result = TriageResult(
        category: FaultCategory.unknown,
        priority: FaultPriority.high,
        assignedUnit: null,
        summary: 'DUMMY_PRIVATE_CONTENT',
        needsReview: false,
      );
      final analysis = start(first);
      service.calls.single.completion.complete(result);
      await expectLater(analysis, throwsStateError);
      expect(controller.state.status, TriageStatus.idle);
      expect(controller.canRetry, isFalse);
    },
  );

  test(
    'duplicates cannot replace a submission or its retry language',
    () async {
      final a = start(first, TriageLanguage.malay);
      await start(first, TriageLanguage.english);
      await start(second, TriageLanguage.english);
      await controller.retry();
      expect(service.calls, hasLength(1));
      expect(notifications, [TriageStatus.loading]);

      service.calls.single.completion.completeError(_timeout);
      await a;
      final retry = controller.retry();
      expect(controller.state.isLoading, isTrue);
      expect(controller.state.failure, isNull);
      expect(service.calls, hasLength(2));
      expect(service.calls.last.report, same(first));
      expect(service.calls.last.language, TriageLanguage.malay);
      service.calls.last.completion.complete(_uncertain);
      await retry;
      expect(controller.state.result, same(_uncertain));
      expect(notifications, [
        TriageStatus.loading,
        TriageStatus.failure,
        TriageStatus.loading,
        TriageStatus.success,
      ]);
    },
  );

  test('multiple failures retain the same explicit retry context', () async {
    var analysis = start(first, TriageLanguage.malay);
    for (final failure in [_timeout, _connection, _timeout]) {
      final call = service.calls.last;
      expect(call.report, same(first));
      expect(call.language, TriageLanguage.malay);
      call.completion.completeError(failure);
      await analysis;
      expect(controller.canRetry, isTrue);
      expect(controller.state.failure, failure.failure);
      if (service.calls.length < 3) analysis = controller.retry();
    }
    expect(service.calls, hasLength(3));
    controller.reset();
    await controller.retry();
    expect(service.calls, hasLength(3));
    expect(controller.state.status, TriageStatus.idle);
    expect(controller.canRetry, isFalse);
    expect(notifications, [
      TriageStatus.loading,
      TriageStatus.failure,
      TriageStatus.loading,
      TriageStatus.failure,
      TriageStatus.loading,
      TriageStatus.failure,
      TriageStatus.idle,
    ]);
  });

  group('concurrency and lifecycle', () {
    for (final fail in [false, true]) {
      test(
        'cancellation ignores completion with no replacement (failure: $fail)',
        () async {
          final analysis = start(first);
          controller.cancel();
          if (fail) {
            service.calls.single.completion.completeError(_timeout);
          } else {
            service.calls.single.completion.complete(_electrical);
          }

          await analysis;
          expect(controller.state.status, TriageStatus.cancelled);
          expect(controller.canRetry, isFalse);
          expect(notifications, [TriageStatus.loading, TriageStatus.cancelled]);
        },
      );
    }
    for (final terminal in [
      TriageStatus.loading,
      TriageStatus.success,
      TriageStatus.failure,
    ]) {
      for (final lateFailure in [false, true]) {
        test(
          'late A (failure: $lateFailure) cannot change B in ${terminal.name}',
          () async {
            final a = start(first);
            controller.cancel();
            expect(controller.state.status, TriageStatus.cancelled);
            expect(controller.state.result, isNull);
            expect(controller.state.failure, isNull);
            expect(controller.canRetry, isFalse);
            controller.cancel();
            await controller.retry();
            expect(service.calls, hasLength(1));
            expect(notifications, [
              TriageStatus.loading,
              TriageStatus.cancelled,
            ]);

            final b = start(second);
            final bCompletion = service.calls.last.completion;
            if (terminal == TriageStatus.success) {
              bCompletion.complete(_knownCategory);
              await b;
            } else if (terminal == TriageStatus.failure) {
              bCompletion.completeError(_connection);
              await b;
            }
            final current = controller.state;
            final count = notifications.length;
            if (lateFailure) {
              service.calls.first.completion.completeError(_timeout);
            } else {
              service.calls.first.completion.complete(_electrical);
            }
            await a;
            expect(controller.state.status, terminal);
            expect(controller.state, same(current));
            expect(notifications, hasLength(count));
            if (terminal == TriageStatus.loading) {
              bCompletion.complete(_knownCategory);
              await b;
              expect(controller.state.result, same(_knownCategory));
            }
          },
        );
      }
    }

    test(
      'a stale programming error is rethrown without clearing newer loading',
      () async {
        final a = start(first);
        controller.cancel();
        final b = start(second);
        final current = controller.state;
        final error = StateError('DUMMY_PRIVATE_CONTENT');
        service.calls.first.completion.completeError(error);
        await expectLater(a, throwsA(same(error)));
        expect(controller.state, same(current));
        expect(notifications, [
          TriageStatus.loading,
          TriageStatus.cancelled,
          TriageStatus.loading,
        ]);
        service.calls.last.completion.complete(_knownCategory);
        await b;
        expect(controller.state.result, same(_knownCategory));
      },
    );

    test('reset invalidates pending work, allows a fresh analysis and suppresses idle resets', () async {
      final a = start(first);
      controller.reset();
      controller.reset();
      await controller.retry();
      expect(notifications, [TriageStatus.loading, TriageStatus.idle]);

      final b = start(second);
      service.calls.last.completion.complete(_knownCategory);
      await b;
      service.calls.first.completion.complete(_electrical);
      await a;
      expect(controller.state.result, same(_knownCategory));
      controller.reset();
      expect(controller.state.result, isNull);
      expect(notifications, [
        TriageStatus.loading,
        TriageStatus.idle,
        TriageStatus.loading,
        TriageStatus.success,
        TriageStatus.idle,
      ]);
    });

    test(
      'multiple cancelled generations leave the latest result intact',
      () async {
        final a = start(first);
        controller.cancel();
        final b = start(second);
        controller.cancel();
        final c = start(first, TriageLanguage.malay);
        service.calls[2].completion.complete(_uncertain);
        await c;
        final count = notifications.length;
        service.calls[1].completion.completeError(_connection);
        service.calls[0].completion.complete(_electrical);
        await Future.wait([a, b]);
        expect(controller.state.result, same(_uncertain));
        expect(notifications, hasLength(count));
      },
    );

    for (final reset in [false, true]) {
      test(
        'reentrant ${reset ? 'reset' : 'cancellation'} prevents invocation',
        () async {
          controller.addListener(() {
            if (!controller.state.isLoading) return;
            if (reset) {
              controller.reset();
            } else {
              controller.cancel();
            }
          });

          await start(first);
          expect(service.calls, isEmpty);
          expect(controller.canRetry, isFalse);
          expect(notifications, [
            TriageStatus.loading,
            reset ? TriageStatus.idle : TriageStatus.cancelled,
          ]);
        },
      );
    }

    test(
      'reentrant disposal invalidates loading before invoking the service',
      () async {
        controller.addListener(() {
          if (controller.state.isLoading) {
            controller.dispose();
            disposed = true;
          }
        });

        await start(first);
        expect(service.calls, isEmpty);
        expect(notifications, [TriageStatus.loading]);
        expect(controller.state.status, TriageStatus.idle);
        expect(() => start(second), throwsStateError);
      },
    );

    for (final fail in [false, true]) {
      test(
        'disposal ignores late ${fail ? 'typed failure' : 'success'} and keeps the service owned externally',
        () async {
          final analysis = start(first);
          controller.dispose();
          disposed = true;
          expect(controller.state.status, TriageStatus.idle);
          expect(controller.canRetry, isFalse);
          expect(() => start(second), throwsStateError);
          expect(controller.retry, throwsStateError);
          expect(controller.cancel, throwsStateError);
          expect(controller.reset, throwsStateError);
          expect(controller.dispose, throwsStateError);

          if (fail) {
            service.calls.single.completion.completeError(_timeout);
          } else {
            service.calls.single.completion.complete(_electrical);
          }
          await analysis;
          expect(controller.state.status, TriageStatus.idle);
          expect(notifications, [TriageStatus.loading]);
          expect(service.calls, hasLength(1));
          expect(service.disposed, isFalse);
        },
      );
    }
  });

  const bilingual = [
    ('Library', 'The light flickers.', TriageLanguage.english),
    ('Makmal', 'Lampu berkelip.', TriageLanguage.malay),
    ('Library', 'The light flickers.', TriageLanguage.malay),
    ('Makmal', 'Lampu berkelip.', TriageLanguage.english),
    ('Café', 'Lampu “flickers”.\n⚠️', TriageLanguage.malay),
  ];
  for (final (location, description, language) in bilingual) {
    test('preserves $description with ${language.name} preference', () async {
      final report = FaultReport(location: location, report: description);
      final analysis = start(report, language);
      final call = service.calls.single;
      expect(call.report, same(report));
      expect(call.report.location, location);
      expect(call.report.report, description);
      expect(call.language, language);
      call.completion.complete(_electrical);
      await analysis;
    });
  }
}

final class _ControlledService implements TriageService {
  final calls = <_AnalysisCall>[];
  Object? synchronousError;
  bool disposed = false;

  @override
  Future<TriageResult> analyze(
    FaultReport report, {
    required TriageLanguage language,
  }) {
    final call = _AnalysisCall(report, language);
    calls.add(call);
    final error = synchronousError;
    if (error != null) throw error;
    return call.completion.future;
  }

  void dispose() => disposed = true;
}

final class _AnalysisCall {
  _AnalysisCall(this.report, this.language);

  final FaultReport report;
  final TriageLanguage language;
  final completion = Completer<TriageResult>();
}

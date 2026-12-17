import 'dart:async';

import 'package:campus_fix/core/parsing/triage_response_parser.dart';
import 'package:campus_fix/models/contracts/maintenance_routing_table.dart';
import 'package:campus_fix/models/contracts/triage_contract.dart';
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

void main() {
  const cases = [
    (
      'Library',
      'A light flickers.',
      TriageLanguage.malay,
      FaultCategory.electrical,
      FaultPriority.low,
      'Lampu berkelip.',
      false,
    ),
    (
      'Blok B',
      'Paip pecah.',
      TriageLanguage.english,
      FaultCategory.plumbing,
      FaultPriority.unknown,
      'A pipe broke.',
      true,
    ),
    (
      'Café  aras 2',
      'Ada bunyi near the lift.\n⚠️',
      TriageLanguage.malay,
      FaultCategory.unknown,
      FaultPriority.unknown,
      'Ada bunyi berhampiran lif.',
      true,
    ),
  ];

  for (final (location, text, language, category, priority, summary, review)
      in cases) {
    test(
      'preserves the report from $location with a ${language.name} preference',
      () async {
        final report = FaultReport(location: location, report: text);
        final result = TriageResult(
          category: category,
          priority: priority,
          assignedUnit: MaintenanceRoutingTable.assignedUnitFor(category),
          summary: summary,
          needsReview: review,
        );
        expect(TriageContract.isValid(result), isTrue);
        final fake = FakeTriageService(Future.value(result));
        final TriageService service = fake;
        final Future<TriageResult> analysis = service.analyze(
          report,
          language: language,
        );

        expect(await analysis, same(result));
        expect(fake.receivedReport, same(report));
        expect(fake.receivedReport?.location, location);
        expect(fake.receivedReport?.report, text);
        expect(fake.requestedLanguage, language);
        expect(fake.callCount, 1);
      },
    );
  }

  test('supports a pending analysis through the common interface', () async {
    final completion = Completer<TriageResult>();
    final TriageService service = FakeTriageService(completion.future);
    final report = FaultReport(location: 'Block A', report: 'Smoke reported.');
    final analysis = service.analyze(report, language: TriageLanguage.english);
    var completed = false;
    final observed = analysis.then((result) {
      completed = true;
      return result;
    });

    await Future<void>.value();
    expect(completed, isFalse);
    final result = TriageResponseParser.parse(_uncertainResponse);
    completion.complete(result);
    expect(await observed, same(result));
    expect(completed, isTrue);
  });

  test(
    'supports a second implementation returning parsed fixture data',
    () async {
      final TriageService service = _FixtureResponseService();
      final result = await service.analyze(
        FaultReport(location: 'Block A', report: 'Smoke reported.'),
        language: TriageLanguage.english,
      );
      expect(TriageContract.isValid(result), isTrue);
      expect(result.category, FaultCategory.unknown);
      expect(result.priority, FaultPriority.high);
      expect(result.assignedUnit, isNull);
      expect(result.needsReview, isTrue);
    },
  );

  test('propagates expected typed exceptions asynchronously', () async {
    final completion = Completer<TriageResult>();
    final TriageService service = FakeTriageService(completion.future);
    const failure = TriageServiceException(TriageServiceFailure.timeout);
    final analysis = service.analyze(
      FaultReport(location: 'Library', report: 'A window is loose.'),
      language: TriageLanguage.english,
    );
    final assertion = expectLater(analysis, throwsA(same(failure)));
    completion.completeError(failure);
    await assertion;
  });
}

const _uncertainResponse =
    '{"category":"unknown","priority":"high","assigned_unit":null,'
    '"summary":"Smoke was reported.","needs_review":true}';

final class _FixtureResponseService implements TriageService {
  @override
  Future<TriageResult> analyze(
    FaultReport report, {
    required TriageLanguage language,
  }) async => TriageResponseParser.parse(_uncertainResponse);
}

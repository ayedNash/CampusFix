import 'package:campus_fix/core/parsing/triage_parse_failure.dart';
import 'package:campus_fix/core/parsing/triage_response_parser.dart';
import 'package:campus_fix/core/parsing/triage_result_serializer.dart';
import 'package:campus_fix/models/contracts/triage_contract.dart';
import 'package:campus_fix/models/enums/fault_category.dart';
import 'package:campus_fix/models/enums/fault_priority.dart';
import 'package:campus_fix/models/enums/triage_language.dart';
import 'package:campus_fix/models/fault_report.dart';
import 'package:campus_fix/models/triage_result.dart';
import 'package:campus_fix/services/mock/mock_triage_scenario.dart';
import 'package:campus_fix/services/mock_triage_service.dart';
import 'package:campus_fix/services/triage_service.dart';
import 'package:campus_fix/services/triage_service_exception.dart';
import 'package:campus_fix/services/triage_service_failure.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const electrical = FaultCategory.electrical;
  const plumbing = FaultCategory.plumbing;
  const facilities = FaultCategory.facilities;
  const unknownCategory = FaultCategory.unknown;
  const high = FaultPriority.high;
  const medium = FaultPriority.medium;
  const low = FaultPriority.low;
  const unknownPriority = FaultPriority.unknown;
  const units = {
    electrical: 'Electrical Maintenance',
    plumbing: 'Plumbing Maintenance',
    facilities: 'Facilities Maintenance',
    unknownCategory: null,
  };

  const dataset = [
    ('M01', 'Ceiling lights are not working.', electrical, medium, false),
    (
      'M02',
      'Sparks are coming from the electrical socket.',
      electrical,
      high,
      false,
    ),
    (
      'M03',
      'Water is leaking continuously from the pipe.',
      plumbing,
      medium,
      false,
    ),
    ('M04', 'A broken pipe is causing active flooding.', plumbing, high, false),
    ('M05', 'Minor scratches on the classroom table.', facilities, low, false),
    ('M06', 'The ceiling is collapsing.', facilities, high, false),
    ('M07', 'Something is wrong.', unknownCategory, unknownPriority, true),
    ('M08', 'Air paip pecah.', plumbing, unknownPriority, true),
    ('M09', 'Kipas siling tidak berfungsi.', electrical, medium, false),
    ('M10', 'Terdapat bau hangit pada suis elektrik.', electrical, high, false),
    ('M11', 'Tandas tersumbat.', plumbing, medium, false),
    ('M12', 'Terdapat calar kecil pada meja.', facilities, low, false),
    ('M13', 'Air conditioner tidak berfungsi.', electrical, medium, false),
    (
      'M14',
      'The light and water pipe are both broken.',
      unknownCategory,
      unknownPriority,
      true,
    ),
    ('M15', 'Ada masalah di sini.', unknownCategory, unknownPriority, true),
    (
      'M16',
      'The light is not working, but there is no burning smell.',
      electrical,
      medium,
      false,
    ),
    ('M17', 'There is a burning smell.', unknownCategory, high, true),
    ('M18', 'Minor scratches on a chair.', facilities, low, false),
  ];

  for (final (id, description, category, priority, review) in dataset) {
    test(
      '$id returns ${category.name}/${priority.name}, review $review',
      () async {
        final report = FaultReport(
          location: 'Block A, room 4',
          report: description,
        );
        final TriageService service = MockTriageService();
        final Future<TriageResult> analysis = service.analyze(
          report,
          language: TriageLanguage.english,
        );
        final result = await analysis;

        expect(result.category, category);
        expect(result.priority, priority);
        expect(result.assignedUnit, units[category]);
        expect(result.needsReview, review);
        expect(TriageContract.validate(result), isEmpty);
        final roundTrip = TriageResponseParser.parse(
          TriageResultSerializer.encode(result),
        );
        expect(
          TriageResultSerializer.encode(roundTrip),
          TriageResultSerializer.encode(result),
        );
      },
    );
  }

  test('summary language only changes the summary template', () async {
    final report = FaultReport(
      location: 'Café  aras 2',
      report: 'Lampu not working.\nSatu bilik.',
    );
    final service = MockTriageService();
    final english = await service.analyze(
      report,
      language: TriageLanguage.english,
    );
    final malay = await service.analyze(report, language: TriageLanguage.malay);
    final repeated = await service.analyze(
      FaultReport(location: report.location, report: report.report),
      language: TriageLanguage.english,
    );

    expect(english.category, malay.category);
    expect(english.priority, malay.priority);
    expect(english.assignedUnit, malay.assignedUnit);
    expect(english.needsReview, malay.needsReview);
    expect(
      english.summary,
      'Fault reported at Café  aras 2: "Lampu not working.\nSatu bilik."',
    );
    expect(
      malay.summary,
      'Kerosakan dilaporkan di Café  aras 2: "Lampu not working.\nSatu bilik."',
    );
    expect(
      TriageResultSerializer.encode(english),
      TriageResultSerializer.encode(repeated),
    );
    expect(report.location, 'Café  aras 2');
    expect(report.report, 'Lampu not working.\nSatu bilik.');
  });

  test('location and failure-like report words do not control classification or scenario', () async {
    final service = MockTriageService();
    final result = await service.analyze(
      FaultReport(
        location: 'Electrical socket room',
        report: 'Timeout error. Needs repair.',
      ),
      language: TriageLanguage.english,
    );

    expect(result.category, unknownCategory);
    expect(result.priority, unknownPriority);
    expect(result.assignedUnit, isNull);
    expect(result.needsReview, isTrue);
  });

  const failures = [
    (
      MockTriageScenario.notConfigured,
      TriageServiceFailure.notConfigured,
      null,
    ),
    (
      MockTriageScenario.connectionFailure,
      TriageServiceFailure.connection,
      null,
    ),
    (MockTriageScenario.timeout, TriageServiceFailure.timeout, null),
    (
      MockTriageScenario.authenticationFailure,
      TriageServiceFailure.authentication,
      null,
    ),
    (
      MockTriageScenario.malformedJson,
      TriageServiceFailure.invalidResponse,
      TriageParseFailure.malformedJson,
    ),
    (
      MockTriageScenario.invalidContract,
      TriageServiceFailure.invalidResponse,
      TriageParseFailure.contractViolation,
    ),
    (
      MockTriageScenario.serviceUnavailable,
      TriageServiceFailure.serviceUnavailable,
      null,
    ),
    (
      MockTriageScenario.unexpectedFailure,
      TriageServiceFailure.unexpected,
      null,
    ),
  ];

  test('covers every non-normal scenario', () {
    expect(
      failures.map((entry) => entry.$1),
      unorderedEquals(
        MockTriageScenario.values.where(
          (scenario) => scenario != MockTriageScenario.normal,
        ),
      ),
    );
  });

  for (final (scenario, failure, parserFailure) in failures) {
    test('${scenario.name} returns only typed diagnostics', () async {
      final service = MockTriageService(scenario: scenario);
      final diagnostics = [
        failure.name,
        if (parserFailure != null) parserFailure.name,
      ];
      await expectLater(
        service.analyze(
          FaultReport(location: 'Block A', report: 'DUMMY_SENSITIVE_MARKER'),
          language: TriageLanguage.english,
        ),
        throwsA(
          isA<TriageServiceException>()
              .having((error) => error.failure, 'failure', failure)
              .having(
                (error) => error.parseFailure,
                'parser failure',
                parserFailure,
              )
              .having(
                (error) => error.toString(),
                'safe message',
                'TriageServiceException(${diagnostics.join(', ')})',
              ),
        ),
      );
    });
  }

  test('rejects negative delays', () {
    expect(
      () => MockTriageService(responseDelay: const Duration(milliseconds: -1)),
      throwsArgumentError,
    );
  });

  testWidgets('default analysis completes before advancing the clock', (
    tester,
  ) async {
    TriageResult? completed;
    MockTriageService()
        .analyze(
          FaultReport(location: 'Block A', report: 'Lampu tidak berfungsi.'),
          language: TriageLanguage.malay,
        )
        .then((result) => completed = result);
    await tester.pump();
    expect(completed?.priority, medium);
  });

  testWidgets('positive delay defers completion until the configured time', (
    tester,
  ) async {
    final service = MockTriageService(
      responseDelay: const Duration(seconds: 2),
    );
    TriageResult? completed;
    final observation = service
        .analyze(
          FaultReport(location: 'Block A', report: 'The light is not working.'),
          language: TriageLanguage.english,
        )
        .then((result) => completed = result);

    await tester.pump(const Duration(milliseconds: 1999));
    expect(completed, isNull);
    await tester.pump(const Duration(milliseconds: 1));
    expect((await observation).priority, medium);
  });
}

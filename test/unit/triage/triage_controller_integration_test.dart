import 'package:campus_fix/features/triage/triage_controller.dart';
import 'package:campus_fix/features/triage/triage_state.dart';
import 'package:campus_fix/models/contracts/maintenance_routing_table.dart';
import 'package:campus_fix/models/contracts/triage_contract.dart';
import 'package:campus_fix/models/enums/fault_category.dart';
import 'package:campus_fix/models/enums/fault_priority.dart';
import 'package:campus_fix/models/enums/triage_language.dart';
import 'package:campus_fix/models/fault_report.dart';
import 'package:campus_fix/services/mock/mock_triage_scenario.dart';
import 'package:campus_fix/services/mock_triage_service.dart';
import 'package:campus_fix/services/triage_service.dart';
import 'package:campus_fix/services/triage_service_failure.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const results = [
    (
      'Sparks are coming from the electrical socket.',
      FaultCategory.electrical,
      FaultPriority.high,
      false,
      TriageLanguage.english,
    ),
    (
      'Water is leaking continuously from the pipe.',
      FaultCategory.plumbing,
      FaultPriority.medium,
      false,
      TriageLanguage.malay,
    ),
    (
      'Minor scratches on the classroom table.',
      FaultCategory.facilities,
      FaultPriority.low,
      false,
      TriageLanguage.english,
    ),
    (
      'Air paip pecah.',
      FaultCategory.plumbing,
      FaultPriority.unknown,
      true,
      TriageLanguage.malay,
    ),
    (
      'Something is wrong.',
      FaultCategory.unknown,
      FaultPriority.unknown,
      true,
      TriageLanguage.english,
    ),
    (
      'Air conditioner tidak berfungsi.',
      FaultCategory.electrical,
      FaultPriority.medium,
      false,
      TriageLanguage.malay,
    ),
  ];
  for (final (description, category, priority, review, language) in results) {
    test(
      'actual mock classifies "$description" through the controller',
      () async {
        final TriageService service = MockTriageService();
        final controller = TriageController(service: service);
        addTearDown(controller.dispose);
        const location = 'Block A';
        final analysis = controller.analyze(
          FaultReport(location: location, report: description),
          language: language,
        );
        expect(controller.state.status, TriageStatus.loading);
        await analysis;

        expect(controller.state.status, TriageStatus.success);
        expect(controller.state.requiresReview, review);
        final result = controller.state.result!;
        expect(TriageContract.validate(result), isEmpty);
        expect(result.category, category);
        expect(result.priority, priority);
        expect(
          result.assignedUnit,
          MaintenanceRoutingTable.assignedUnitFor(category),
        );
        final prefix = language == TriageLanguage.malay
            ? 'Kerosakan dilaporkan di'
            : 'Fault reported at';
        expect(result.summary, '$prefix $location: "$description"');
      },
    );
  }

  const failures = {
    MockTriageScenario.notConfigured: TriageServiceFailure.notConfigured,
    MockTriageScenario.connectionFailure: TriageServiceFailure.connection,
    MockTriageScenario.timeout: TriageServiceFailure.timeout,
    MockTriageScenario.authenticationFailure:
        TriageServiceFailure.authentication,
    MockTriageScenario.malformedJson: TriageServiceFailure.invalidResponse,
    MockTriageScenario.invalidContract: TriageServiceFailure.invalidResponse,
    MockTriageScenario.serviceUnavailable:
        TriageServiceFailure.serviceUnavailable,
    MockTriageScenario.unexpectedFailure: TriageServiceFailure.unexpected,
  };
  for (final MapEntry(key: scenario, value: failure) in failures.entries) {
    test('actual mock maps ${scenario.name} to controller failure', () async {
      final controller = TriageController(
        service: MockTriageService(scenario: scenario),
      );
      addTearDown(controller.dispose);
      final analysis = controller.analyze(
        FaultReport(location: 'Block A', report: 'Lampu tidak berfungsi.'),
        language: TriageLanguage.malay,
      );
      expect(controller.state.isLoading, isTrue);
      await analysis;
      expect(controller.state.status, TriageStatus.failure);
      expect(controller.state.failure, failure);
      expect(controller.state.result, isNull);
      expect(controller.canRetry, isTrue);
    });
  }
}

import '../core/parsing/triage_parse_exception.dart';
import '../core/parsing/triage_response_parser.dart';
import '../core/parsing/triage_result_serializer.dart';
import '../models/contracts/maintenance_routing_table.dart';
import '../models/enums/triage_language.dart';
import '../models/fault_report.dart';
import '../models/triage_result.dart';
import 'mock/mock_fault_classifier.dart';
import 'mock/mock_summary_builder.dart';
import 'mock/mock_triage_scenario.dart';
import 'triage_failure_mapper.dart';
import 'triage_service.dart';
import 'triage_service_exception.dart';
import 'triage_service_failure.dart';

/// Deterministic offline simulation used for development and testing.
final class MockTriageService implements TriageService {
  MockTriageService({
    this.scenario = MockTriageScenario.normal,
    this.responseDelay = Duration.zero,
  }) {
    if (responseDelay.isNegative) {
      throw ArgumentError.value(
        responseDelay,
        'responseDelay',
        'Must be non-negative',
      );
    }
  }

  final MockTriageScenario scenario;
  final Duration responseDelay;

  // Intentionally invalid fixtures exercise the parser rather than the
  // validated serializer used by normal results.
  static const _malformedResponse = '{"category":';
  static const _invalidContractResponse =
      '{"category":"electrical","priority":"medium",'
      '"assigned_unit":null,"summary":"A fault was reported.",'
      '"needs_review":false}';

  @override
  Future<TriageResult> analyze(
    FaultReport report, {
    required TriageLanguage language,
  }) async {
    if (responseDelay > Duration.zero) {
      await Future<void>.delayed(responseDelay);
    }

    try {
      final response = switch (scenario) {
        MockTriageScenario.normal => _encodeResult(report, language),
        MockTriageScenario.malformedJson => _malformedResponse,
        MockTriageScenario.invalidContract => _invalidContractResponse,
        MockTriageScenario.notConfigured => throw const TriageServiceException(
          TriageServiceFailure.notConfigured,
        ),
        MockTriageScenario.connectionFailure =>
          throw const TriageServiceException(TriageServiceFailure.connection),
        MockTriageScenario.timeout => throw const TriageServiceException(
          TriageServiceFailure.timeout,
        ),
        MockTriageScenario.authenticationFailure =>
          throw const TriageServiceException(
            TriageServiceFailure.authentication,
          ),
        MockTriageScenario.serviceUnavailable =>
          throw const TriageServiceException(
            TriageServiceFailure.serviceUnavailable,
          ),
        MockTriageScenario.unexpectedFailure =>
          throw const TriageServiceException(TriageServiceFailure.unexpected),
      };
      return TriageResponseParser.parse(response);
    } on TriageParseException catch (error) {
      throw TriageFailureMapper.fromParseException(error);
    }
  }

  String _encodeResult(FaultReport report, TriageLanguage language) {
    final classification = MockFaultClassifier.classify(report.report);
    return TriageResultSerializer.encode(
      TriageResult(
        category: classification.category,
        priority: classification.priority,
        assignedUnit: MaintenanceRoutingTable.assignedUnitFor(
          classification.category,
        ),
        summary: MockSummaryBuilder.build(report, language),
        needsReview: classification.needsReview,
      ),
    );
  }
}

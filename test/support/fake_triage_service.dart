import 'package:campus_fix/models/enums/triage_language.dart';
import 'package:campus_fix/models/fault_report.dart';
import 'package:campus_fix/models/triage_result.dart';
import 'package:campus_fix/services/triage_service.dart';

/// Captures a call and returns a future controlled by the test.
final class FakeTriageService implements TriageService {
  FakeTriageService(this._completion);

  final Future<TriageResult> _completion;

  FaultReport? receivedReport;
  TriageLanguage? requestedLanguage;
  int callCount = 0;

  @override
  Future<TriageResult> analyze(
    FaultReport report, {
    required TriageLanguage language,
  }) {
    receivedReport = report;
    requestedLanguage = language;
    callCount++;
    return _completion;
  }
}

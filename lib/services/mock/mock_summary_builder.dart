import '../../models/enums/triage_language.dart';
import '../../models/fault_report.dart';

/// Wraps the original report in a localized template for the simulation.
abstract final class MockSummaryBuilder {
  static String build(FaultReport report, TriageLanguage language) {
    final introduction = switch (language) {
      TriageLanguage.english => 'Fault reported at',
      TriageLanguage.malay => 'Kerosakan dilaporkan di',
    };
    return '$introduction ${report.location}: "${report.report}"';
  }
}

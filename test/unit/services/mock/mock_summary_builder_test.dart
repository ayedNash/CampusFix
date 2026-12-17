import 'package:campus_fix/models/enums/triage_language.dart';
import 'package:campus_fix/models/fault_report.dart';
import 'package:campus_fix/services/mock/mock_summary_builder.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const cases = [
    (
      TriageLanguage.english,
      'Library',
      'A lamp flickers.',
      'Fault reported at',
    ),
    (TriageLanguage.malay, 'Blok B', 'Paip bocor.', 'Kerosakan dilaporkan di'),
    (
      TriageLanguage.malay,
      'Café  aras 2',
      'There is a "click".\n⚠️',
      'Kerosakan dilaporkan di',
    ),
    (TriageLanguage.english, 'Makmal', 'Pintu rosak.', 'Fault reported at'),
    (
      TriageLanguage.english,
      'Café',
      'Lampu flickers di sini.\nAras 2!',
      'Fault reported at',
    ),
  ];
  for (final (language, location, description, introduction) in cases) {
    test(
      'preserves the original report at $location in the ${language.name} template',
      () {
        final report = FaultReport(location: location, report: description);
        final expected = '$introduction $location: "$description"';

        expect(MockSummaryBuilder.build(report, language), expected);
        expect(MockSummaryBuilder.build(report, language), expected);
        expect(report.location, location);
        expect(report.report, description);
      },
    );
  }
}

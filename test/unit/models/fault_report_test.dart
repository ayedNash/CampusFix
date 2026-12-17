import 'package:campus_fix/models/fault_report.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('accepts an English report', () {
    final fault = FaultReport(location: 'Library', report: 'Light flickers.');

    expect(fault.location, 'Library');
    expect(fault.report, 'Light flickers.');
  });

  test('accepts a Bahasa Melayu report', () {
    final fault = FaultReport(location: 'Blok A', report: 'Paip bocor.');

    expect(fault.location, 'Blok A');
    expect(fault.report, 'Paip bocor.');
  });

  test('accepts a mixed-language report', () {
    final fault = FaultReport(
      location: 'Makmal 3',
      report: 'Lampu flickers bila suis on.',
    );

    expect(fault.location, 'Makmal 3');
    expect(fault.report, 'Lampu flickers bila suis on.');
  });

  test('trims edges and preserves internal spaces', () {
    final fault = FaultReport(
      location: '\t Block  C \n',
      report: ' \n Water  pooling.\t ',
    );

    expect(fault.location, 'Block  C');
    expect(fault.report, 'Water  pooling.');
  });

  test('preserves line breaks, Unicode and punctuation', () {
    const description = '“Lampu padam!”\r\nCafé — aras 2.\n⚠️';
    final fault = FaultReport(location: 'Café', report: description);

    expect(fault.location, 'Café');
    expect(fault.report, description);
  });

  for (final blank in ['', ' \t\n']) {
    final kind = blank.isEmpty ? 'empty' : 'whitespace-only';

    test('rejects a $kind location without exposing the report', () {
      const report = 'Water pooling by the door.';

      expect(
        () => FaultReport(location: blank, report: report),
        throwsA(
          isA<ArgumentError>()
              .having((error) => error.name, 'name', 'location')
              .having(
                (error) => error.toString(),
                'text',
                isNot(contains(report)),
              ),
        ),
      );
    });

    test('rejects a $kind report without exposing the location', () {
      const location = 'Library basement';

      expect(
        () => FaultReport(location: location, report: blank),
        throwsA(
          isA<ArgumentError>()
              .having((error) => error.name, 'name', 'report')
              .having(
                (error) => error.toString(),
                'text',
                isNot(contains(location)),
              ),
        ),
      );
    });
  }

  test('accepts a short ambiguous report', () {
    expect(FaultReport(location: 'A', report: '?').report, '?');
  });
}

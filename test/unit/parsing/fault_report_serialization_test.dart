import 'dart:convert';

import 'package:campus_fix/models/fault_report.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const cases = [
    (
      'English',
      '  Library ',
      ' Light flickers. ',
      'Library',
      'Light flickers.',
    ),
    ('Bahasa Melayu', ' Blok A ', 'Paip bocor.', 'Blok A', 'Paip bocor.'),
    (
      'mixed-language Unicode',
      ' Café  aras 2\t',
      ' \nLampu "flickers".\nLaluan A\\B ⚠️\t',
      'Café  aras 2',
      'Lampu "flickers".\nLaluan A\\B ⚠️',
    ),
  ];
  for (final (language, location, report, expectedLocation, expectedReport)
      in cases) {
    test('serializes only the validated $language report payload', () {
      final fault = FaultReport(location: location, report: report);
      final expected = {'location': expectedLocation, 'report': expectedReport};
      expect(fault.toJson(), expected);
      expect(jsonDecode(jsonEncode(fault.toJson())), expected);
    });
  }
}

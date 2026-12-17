import 'package:campus_fix/models/enums/fault_category.dart';
import 'package:campus_fix/models/enums/fault_priority.dart';
import 'package:campus_fix/services/mock/mock_fault_classifier.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const cases = [
    (
      '  CEILING  LIGHTS,\nARE NOT WORKING!',
      FaultCategory.electrical,
      FaultPriority.medium,
      false,
    ),
    (
      'light not working',
      FaultCategory.electrical,
      FaultPriority.medium,
      false,
    ),
    (
      'Ceiling-Fan not working.',
      FaultCategory.electrical,
      FaultPriority.medium,
      false,
    ),
    (
      'KiPaS siling TAK BERFUNGSI.',
      FaultCategory.electrical,
      FaultPriority.medium,
      false,
    ),
    (
      'Air-Conditioner tidak berfungsi.',
      FaultCategory.electrical,
      FaultPriority.medium,
      false,
    ),
    (
      'Penyaman udara tak berfungsi.',
      FaultCategory.electrical,
      FaultPriority.medium,
      false,
    ),
    (
      'Ceiling fan mounting bracket damaged.',
      FaultCategory.facilities,
      FaultPriority.unknown,
      true,
    ),
    (
      'Pendakap kipas siling rosak.',
      FaultCategory.facilities,
      FaultPriority.unknown,
      true,
    ),
    (
      'The light in the toilet is broken.',
      FaultCategory.electrical,
      FaultPriority.unknown,
      true,
    ),
    (
      'Light not working in the toilet.',
      FaultCategory.electrical,
      FaultPriority.medium,
      false,
    ),
    (
      'Lampu tandas tidak berfungsi.',
      FaultCategory.electrical,
      FaultPriority.medium,
      false,
    ),
    (
      'Toilet door cannot be used.',
      FaultCategory.facilities,
      FaultPriority.medium,
      false,
    ),
    (
      'Minor scratch on a chair.',
      FaultCategory.facilities,
      FaultPriority.low,
      false,
    ),
    (
      'Minor scratch on a fire door.',
      FaultCategory.facilities,
      FaultPriority.low,
      false,
    ),
    ('Needs repair. Air.', FaultCategory.unknown, FaultPriority.unknown, true),
    (
      'Light not working and toilet blocked.',
      FaultCategory.unknown,
      FaultPriority.medium,
      true,
    ),
    (
      'Light not working near a toilet that might be leaking; maybe two faults.',
      FaultCategory.electrical,
      FaultPriority.medium,
      true,
    ),
    (
      'The light might be involved. Not sure. It is not working.',
      FaultCategory.electrical,
      FaultPriority.medium,
      true,
    ),
    (
      'Minor scratches and active flooding near the pipe.',
      FaultCategory.plumbing,
      FaultPriority.high,
      false,
    ),
    (
      'A window has cosmetic damage and cannot be used.',
      FaultCategory.facilities,
      FaultPriority.medium,
      false,
    ),
    (
      'No sparks, but there is a burning smell near the socket.',
      FaultCategory.electrical,
      FaultPriority.high,
      false,
    ),
    (
      'No sparks, but sparks are now visible at the socket.',
      FaultCategory.electrical,
      FaultPriority.high,
      true,
    ),
    (
      'Socket not working. No sparks or burning smell.',
      FaultCategory.electrical,
      FaultPriority.medium,
      false,
    ),
    (
      'Suis tidak berfungsi. Tiada bau hangit atau percikan api.',
      FaultCategory.electrical,
      FaultPriority.medium,
      false,
    ),
  ];
  for (final (report, category, priority, review) in cases) {
    test('classifies "$report" deterministically', () {
      final expected = (
        category: category,
        priority: priority,
        needsReview: review,
      );
      expect(MockFaultClassifier.classify(report), expected);
      expect(MockFaultClassifier.classify(report), expected);
    });
  }

  for (final (equipment, hazard) in [
    ('light not working', 'no burning smell'),
    ('socket not working', 'no sparks'),
    ('pipe leaking continuously', 'not flooding'),
    ('lampu tidak berfungsi', 'tiada bau hangit'),
    ('soket tak berfungsi', 'tiada percikan api'),
    ('paip bocor berterusan', 'tidak berlaku banjir'),
  ]) {
    test('keeps functional priority when "$hazard" is reported', () {
      final result = MockFaultClassifier.classify('$equipment; $hazard.');
      expect(result.priority, FaultPriority.medium);
      expect(result.needsReview, isFalse);
    });
  }
}

import 'package:campus_fix/models/enums/fault_category.dart';
import 'package:campus_fix/models/enums/fault_priority.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('FaultCategory has exactly the canonical category names', () {
    expect(FaultCategory.values.map((value) => value.name), [
      'electrical',
      'plumbing',
      'facilities',
      'unknown',
    ]);
  });

  test('FaultPriority has exactly the canonical priority names', () {
    expect(FaultPriority.values.map((value) => value.name), [
      'low',
      'medium',
      'high',
      'unknown',
    ]);
  });
}

import 'package:campus_fix/models/contracts/maintenance_routing_table.dart';
import 'package:campus_fix/models/enums/fault_category.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const expectedUnits = {
    FaultCategory.electrical: 'Electrical Maintenance',
    FaultCategory.plumbing: 'Plumbing Maintenance',
    FaultCategory.facilities: 'Facilities Maintenance',
    FaultCategory.unknown: null,
  };

  test('has an explicit routing expectation for every category', () {
    expect(expectedUnits.keys, unorderedEquals(FaultCategory.values));
  });

  for (final MapEntry(key: category, value: unit) in expectedUnits.entries) {
    test('${category.name} routes to $unit', () {
      expect(MaintenanceRoutingTable.assignedUnitFor(category), unit);
    });

    test('${category.name} accepts only its canonical unit', () {
      for (final candidate in expectedUnits.values) {
        expect(
          MaintenanceRoutingTable.isValidAssignment(category, candidate),
          candidate == unit,
          reason: 'Candidate: $candidate',
        );
      }
    });
  }

  const nonCanonicalUnits = [
    '',
    'null',
    'IT Support',
    'electrical maintenance',
    ' Electrical Maintenance',
    'Electrical Maintenance ',
    'Penyelenggaraan Elektrik',
    'Penyelenggaraan Sistem Paip',
    'Penyelenggaraan Kemudahan',
    'Not Assigned',
    'Belum Ditugaskan',
  ];

  for (final unit in nonCanonicalUnits) {
    test('rejects "$unit" for every category', () {
      for (final category in FaultCategory.values) {
        expect(
          MaintenanceRoutingTable.isValidAssignment(category, unit),
          isFalse,
        );
      }
    });
  }
}

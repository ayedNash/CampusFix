import '../enums/fault_category.dart';

/// Canonical routing to provisional logical maintenance units.
abstract final class MaintenanceRoutingTable {
  static String? assignedUnitFor(FaultCategory category) => switch (category) {
    FaultCategory.electrical => 'Electrical Maintenance',
    FaultCategory.plumbing => 'Plumbing Maintenance',
    FaultCategory.facilities => 'Facilities Maintenance',
    FaultCategory.unknown => null,
  };

  static bool isValidAssignment(FaultCategory category, String? assignedUnit) =>
      assignedUnitFor(category) == assignedUnit;
}

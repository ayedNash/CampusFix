/// Machine-readable reasons for rejecting structured triage data.
enum TriageParseFailure {
  emptyResponse,
  malformedJson,
  invalidRootType,
  missingField,
  unexpectedField,
  invalidFieldType,
  unsupportedCategory,
  unsupportedPriority,
  contractViolation,
}

/// Canonical field names in schema validation order.
enum TriageJsonField {
  category('category'),
  priority('priority'),
  assignedUnit('assigned_unit'),
  summary('summary'),
  needsReview('needs_review');

  const TriageJsonField(this.key);

  final String key;
}

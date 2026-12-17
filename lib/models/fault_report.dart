/// A campus location and fault description with surrounding whitespace removed.
final class FaultReport {
  FaultReport({required String location, required String report})
    : location = _requireText(location, 'location'),
      report = _requireText(report, 'report');

  final String location;
  final String report;

  /// The validated report payload for JSON encoding.
  Map<String, String> toJson() => {'location': location, 'report': report};

  static String _requireText(String value, String argumentName) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Must contain non-whitespace text', argumentName);
    }
    return trimmed;
  }
}

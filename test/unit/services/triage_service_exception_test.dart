import 'package:campus_fix/core/parsing/triage_parse_failure.dart';
import 'package:campus_fix/services/triage_service_exception.dart';
import 'package:campus_fix/services/triage_service_failure.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const expected = [
    'notConfigured',
    'connection',
    'timeout',
    'authentication',
    'invalidResponse',
    'serviceUnavailable',
    'unexpected',
  ];

  test('exposes the stable service failure identifiers', () {
    expect(
      TriageServiceFailure.values.map((failure) => failure.name),
      expected,
    );
  });

  for (final failure in TriageServiceFailure.values) {
    test('represents ${failure.name} without additional details', () {
      final exception = TriageServiceException(failure);
      expect(exception, isA<Exception>());
      expect(exception.failure, failure);
      expect(exception.parseFailure, isNull);
      expect(exception.toString(), 'TriageServiceException(${failure.name})');
    });
  }

  test('associates a typed parser diagnostic with invalidResponse', () {
    const exception = TriageServiceException.invalidResponse(
      TriageParseFailure.invalidFieldType,
    );

    expect(exception.failure, TriageServiceFailure.invalidResponse);
    expect(exception.parseFailure, TriageParseFailure.invalidFieldType);
    expect(
      exception.toString(),
      'TriageServiceException(invalidResponse, invalidFieldType)',
    );
  });
}

import 'package:campus_fix/core/parsing/triage_parse_exception.dart';
import 'package:campus_fix/core/parsing/triage_parse_failure.dart';
import 'package:campus_fix/core/parsing/triage_response_parser.dart';
import 'package:campus_fix/models/enums/fault_category.dart';
import 'package:campus_fix/services/triage_failure_mapper.dart';
import 'package:campus_fix/services/triage_service_exception.dart';
import 'package:campus_fix/services/triage_service_failure.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final failure in TriageParseFailure.values) {
    test('maps ${failure.name} to invalidResponse deterministically', () {
      final source = TriageParseException(failure);
      final expected =
          'TriageServiceException(invalidResponse, ${failure.name})';

      for (final result in [
        TriageFailureMapper.fromParseException(source),
        TriageFailureMapper.fromParseException(source),
      ]) {
        expect(result.failure, TriageServiceFailure.invalidResponse);
        expect(result.parseFailure, failure);
        expect(result.toString(), expected);
      }
    });
  }

  test('maps actual malformed input without retaining its source text', () {
    const marker = 'DUMMY_SENSITIVE_MARKER';

    expect(
      () {
        try {
          TriageResponseParser.parse('{"summary":"$marker"');
        } on TriageParseException catch (error) {
          throw TriageFailureMapper.fromParseException(error);
        }
      },
      throwsA(
        isA<TriageServiceException>().having(
          (error) => error.toString(),
          'diagnostic',
          'TriageServiceException(invalidResponse, malformedJson)',
        ),
      ),
    );
  });

  test('keeps valid unknown classifications on the success path', () {
    final result = TriageResponseParser.parse(
      '{"category":"unknown","priority":"unknown","assigned_unit":null,'
      '"needs_review":true,"summary":"Fault details are unclear."}',
    );
    expect(result.category, FaultCategory.unknown);
    expect(result.needsReview, isTrue);
  });
}

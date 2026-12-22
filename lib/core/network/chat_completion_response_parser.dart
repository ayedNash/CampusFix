import 'dart:convert';

import '../../models/triage_result.dart';
import '../../services/triage_failure_mapper.dart';
import '../../services/triage_service_exception.dart';
import '../../services/triage_service_failure.dart';
import '../parsing/triage_parse_exception.dart';
import '../parsing/triage_response_parser.dart';

/// Extracts and validates a non-streaming chat completion response.
abstract final class ChatCompletionResponseParser {
  static TriageResult parse(
    String responseBody, {
    void Function(String content)? onContent,
    void Function(int? offset)? onEnvelopeDecodeError,
    void Function(TriageParseException error)? onClassificationError,
  }) {
    try {
      final Object? envelope = jsonDecode(responseBody);
      if (envelope case {'choices': [final Map<String, Object?> choice, ...]}) {
        if (choice case {'message': {'content': final String content}}) {
          onContent?.call(content);
        }
        // Some gateways omit finish_reason. An explicit reason must confirm
        // normal completion before the model content can be accepted.
        if (choice.containsKey('finish_reason') &&
            choice['finish_reason'] != 'stop') {
          throw _invalidEnvelope;
        }
        if (choice case {'message': {'content': final String content}}
            when content.trim().isNotEmpty) {
          return TriageResponseParser.parse(content);
        }
      }
    } on FormatException catch (error) {
      onEnvelopeDecodeError?.call(error.offset);
      throw _invalidEnvelope;
    } on TriageParseException catch (error) {
      onClassificationError?.call(error);
      throw TriageFailureMapper.fromParseException(error);
    }
    throw _invalidEnvelope;
  }

  static const _invalidEnvelope = TriageServiceException(
    TriageServiceFailure.invalidResponse,
  );
}

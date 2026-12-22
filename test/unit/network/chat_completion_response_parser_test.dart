import 'dart:convert';

import 'package:campus_fix/core/network/chat_completion_response_parser.dart';
import 'package:campus_fix/core/parsing/triage_parse_failure.dart';
import 'package:campus_fix/models/contracts/maintenance_routing_table.dart';
import 'package:campus_fix/models/enums/fault_category.dart';
import 'package:campus_fix/models/enums/fault_priority.dart';
import 'package:campus_fix/services/triage_service_exception.dart';
import 'package:campus_fix/services/triage_service_failure.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, Object?> classification(
  FaultCategory category, {
  FaultPriority priority = FaultPriority.medium,
  bool review = false,
}) => {
  'category': category.name,
  'priority': priority.name,
  'assigned_unit': MaintenanceRoutingTable.assignedUnitFor(category),
  'summary': 'Lampu di Blok A tidak berfungsi.',
  'needs_review': review,
};

String envelope(Object? content, {Object? finishReason = 'stop'}) =>
    jsonEncode({
      'id': 'synthetic-completion',
      'usage': {'completion_tokens': 25},
      'choices': [
        {
          'index': 0,
          'finish_reason': finishReason,
          'message': {'role': 'assistant', 'content': content},
        },
      ],
    });

void main() {
  final valid = classification(FaultCategory.electrical);
  final invalidResponse = isA<TriageServiceException>().having(
    (error) => error.failure,
    'failure',
    TriageServiceFailure.invalidResponse,
  );

  for (final (category, priority, review) in [
    (FaultCategory.electrical, FaultPriority.medium, false),
    (FaultCategory.plumbing, FaultPriority.unknown, true),
    (FaultCategory.facilities, FaultPriority.low, true),
    (FaultCategory.unknown, FaultPriority.high, true),
  ]) {
    test('accepts ${category.name}/${priority.name} with outer metadata', () {
      final fields = classification(
        category,
        priority: priority,
        review: review,
      );
      final result = ChatCompletionResponseParser.parse(
        envelope(jsonEncode(fields)),
      );
      expect(result.category, category);
      expect(result.priority, priority);
      expect(result.needsReview, review);
      expect(result.assignedUnit, fields['assigned_unit']);
      expect(result.summary, fields['summary']);
    });
  }

  test('accepts valid content without optional completion metadata', () {
    final response = jsonEncode({
      'choices': [
        {
          'message': {'content': jsonEncode(valid)},
        },
      ],
    });
    expect(
      ChatCompletionResponseParser.parse(response).category,
      FaultCategory.electrical,
    );
  });

  final invalidEnvelopes = {
    'malformed outer JSON': '{"private marker":',
    'invalid root': '[]',
    'missing choices': '{}',
    'non-list choices': '{"choices":{}}',
    'empty choices': '{"choices":[]}',
    'invalid first choice': '{"choices":[null]}',
    'missing message': '{"choices":[{}]}',
    'invalid message': '{"choices":[{"message":[]}]}',
    'missing content': '{"choices":[{"message":{}}]}',
    'null content': envelope(null),
    'non-string content': envelope(valid),
    'empty content': envelope(''),
    'blank content': envelope(' \n '),
    'explicit truncation with otherwise valid content': envelope(
      jsonEncode(valid),
      finishReason: 'length',
    ),
    'explicit incomplete completion': envelope(
      jsonEncode(valid),
      finishReason: null,
    ),
    'filtered completion': envelope(
      jsonEncode(valid),
      finishReason: 'content_filter',
    ),
  };
  for (final entry in invalidEnvelopes.entries) {
    test('rejects ${entry.key} safely', () {
      expect(
        () => ChatCompletionResponseParser.parse(entry.value),
        throwsA(
          invalidResponse.having(
            (error) => error.toString(),
            'diagnostic',
            'TriageServiceException(invalidResponse)',
          ),
        ),
      );
    });
  }

  final invalidContents = {
    'invalid inner JSON': (
      '{"summary":"private marker"',
      TriageParseFailure.malformedJson,
    ),
    'invalid category': (
      jsonEncode({...valid, 'category': 'private marker'}),
      TriageParseFailure.unsupportedCategory,
    ),
    'invalid priority': (
      jsonEncode({...valid, 'priority': 'urgent'}),
      TriageParseFailure.unsupportedPriority,
    ),
    'wrong routing': (
      jsonEncode({...valid, 'assigned_unit': 'Plumbing Maintenance'}),
      TriageParseFailure.contractViolation,
    ),
    'unknown category without review': (
      jsonEncode(classification(FaultCategory.unknown)),
      TriageParseFailure.contractViolation,
    ),
    'unknown priority without review': (
      jsonEncode({...valid, 'priority': 'unknown'}),
      TriageParseFailure.contractViolation,
    ),
    'extra field': (
      jsonEncode({...valid, 'extra': 'private marker'}),
      TriageParseFailure.unexpectedField,
    ),
    'Markdown': (
      '```json\n${jsonEncode(valid)}\n```',
      TriageParseFailure.malformedJson,
    ),
  };
  for (final entry in invalidContents.entries) {
    final (content, failure) = entry.value;
    test('rejects ${entry.key} through the strict parser', () {
      expect(
        () => ChatCompletionResponseParser.parse(envelope(content)),
        throwsA(
          invalidResponse
              .having((error) => error.parseFailure, 'parse failure', failure)
              .having(
                (error) => error.toString(),
                'diagnostic',
                'TriageServiceException(invalidResponse, ${failure.name})',
              ),
        ),
      );
    });
  }
}

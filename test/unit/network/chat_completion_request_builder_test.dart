import 'dart:convert';

import 'package:campus_fix/core/network/chat_completion_request_builder.dart';
import 'package:campus_fix/core/prompts/triage_system_prompt.dart';
import 'package:campus_fix/models/enums/triage_language.dart';
import 'package:campus_fix/models/fault_report.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final report = FaultReport(
    location: 'Blok A – café',
    report: 'Lampu "utama" tidak berfungsi.\nNo sparks ⚡.',
  );

  for (final (language, code) in [
    (TriageLanguage.english, 'en'),
    (TriageLanguage.malay, 'ms'),
  ]) {
    test('encodes a non-streaming request with $code summary preference', () {
      final request = ChatCompletionRequestBuilder.build(
        report,
        language: language,
        modelId: 'test-model:small',
      );
      final decoded = jsonDecode(jsonEncode(request)) as Map<String, dynamic>;
      expect(
        decoded.keys,
        unorderedEquals(['model', 'messages', 'stream', 'temperature']),
      );
      expect(decoded['model'], 'test-model:small');
      expect(decoded['stream'], false);
      expect(decoded['temperature'], 0);
      final messages = decoded['messages'] as List<dynamic>;
      expect(messages, [
        {'role': 'system', 'content': TriageSystemPrompt.text},
        {'role': 'user', 'content': isA<String>()},
      ]);
      expect(jsonDecode(messages[1]['content'] as String), {
        'location': report.location,
        'report': report.report,
        'summary_language': code,
      });
    });
  }

  test('accepts a temperature override', () {
    expect(
      ChatCompletionRequestBuilder.build(
        report,
        language: TriageLanguage.english,
        modelId: 'another-test-model',
        temperature: 0.2,
      )['temperature'],
      0.2,
    );
  });

  test('rejects blank models and non-finite temperatures', () {
    expect(
      () => ChatCompletionRequestBuilder.build(
        report,
        language: TriageLanguage.english,
        modelId: '  ',
      ),
      throwsArgumentError,
    );
    expect(
      () => ChatCompletionRequestBuilder.build(
        report,
        language: TriageLanguage.english,
        modelId: 'test-model',
        temperature: double.nan,
      ),
      throwsArgumentError,
    );
  });
}

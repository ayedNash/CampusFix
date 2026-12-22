import 'dart:convert';

import '../../models/enums/triage_language.dart';
import '../../models/fault_report.dart';
import '../prompts/triage_system_prompt.dart';

/// Builds a non-streaming chat completion payload for a validated report.
abstract final class ChatCompletionRequestBuilder {
  static Map<String, Object> build(
    FaultReport report, {
    required TriageLanguage language,
    required String modelId,
    double temperature = 0,
  }) {
    final model = modelId.trim();
    if (model.isEmpty) {
      throw ArgumentError('Must contain non-whitespace text', 'modelId');
    }
    if (!temperature.isFinite) {
      throw ArgumentError('Must be finite', 'temperature');
    }
    final languageCode = switch (language) {
      TriageLanguage.english => 'en',
      TriageLanguage.malay => 'ms',
    };
    return {
      'model': model,
      'messages': [
        {'role': 'system', 'content': TriageSystemPrompt.text},
        {
          'role': 'user',
          'content': jsonEncode({
            ...report.toJson(),
            'summary_language': languageCode,
          }),
        },
      ],
      'stream': false,
      'temperature': temperature,
    };
  }
}

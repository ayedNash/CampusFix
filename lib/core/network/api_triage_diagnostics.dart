import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../models/fault_report.dart';
import '../parsing/triage_parse_exception.dart';

/// Temporary, console-only diagnostics. Untrusted text is masked by default.
final class ApiTriageDiagnostics {
  ApiTriageDiagnostics(this._token);

  static const enabled =
      kDebugMode && bool.fromEnvironment('CAMPUSFIX_API_DIAGNOSTICS');

  static bool accepts(FaultReport report) =>
      report.location == 'Synthetic Test Block A' &&
      report.report == 'The classroom lights are not working.';

  final String _token;
  int? httpStatus;
  String? failure;
  String? bodyCapture;
  Object? jsonError;
  Object? classificationError;
  List<String>? _body;
  List<String>? _content;
  bool _finished = false;

  void captureBody(String body) {
    if (_finished) return;
    _body = _sanitize(body);
    bodyCapture = 'complete';
  }

  void captureContent(String content) {
    if (!_finished) _content = _sanitize(content);
  }

  void captureClassificationError(TriageParseException error) {
    classificationError = {
      'reason': error.failure.name,
      'field': error.field?.key,
      'violations': error.violations
          .map((violation) => violation.name)
          .toList(),
    };
    if (error.failure.name == 'malformedJson') {
      jsonError = {'stage': 'classification', 'reason': 'malformedJson'};
    }
  }

  static const _safeWords = {
    'choices',
    'message',
    'content',
    'finish_reason',
    'stop',
    'length',
    'category',
    'priority',
    'assigned_unit',
    'summary',
    'needs_review',
    'electrical',
    'plumbing',
    'facilities',
    'unknown',
    'low',
    'medium',
    'high',
    'true',
    'false',
    'null',
    'Electrical',
    'Plumbing',
    'Facilities',
    'Maintenance',
    'assistant',
    'role',
    'json',
  };
  static final _parts = RegExp(
    r'[A-Za-z_]+|[{}\[\]:,."\\` \t\r\n]+|.',
    dotAll: true,
  );
  static final _structure = RegExp(r'^[{}\[\]:,."\\` \t\r\n]+$');
  static final _escapes = RegExp(r'\\(?:u[0-9a-fA-F]{4}|.)');
  static final _address = RegExp(
    r'(?:https?://|www\.)[^\s"<>\\]+',
    caseSensitive: false,
  );

  List<String> _sanitize(String text) {
    final redacted = text
        .replaceAll(_token, '\u0000')
        .replaceAllMapped(_escapes, (match) {
          final escape = match[0]!;
          return escape.length == 6 ? '\u0000' : escape;
        })
        .replaceAll(_address, '\u0000');
    final safe = _parts
        .allMatches(redacted)
        .map((match) {
          final part = match[0]!;
          return _safeWords.contains(part) || _structure.hasMatch(part)
              ? part
              : '\u0000';
        })
        .join()
        .replaceAll(RegExp(r'\x00+'), '[redacted]');
    return [
      for (var offset = 0; offset < safe.length; offset += 400)
        safe.substring(offset, (offset + 400).clamp(0, safe.length)),
    ];
  }

  void finish(Duration elapsed, {required bool validated}) {
    _finished = true;
    debugPrint(
      'CampusFix API diagnostic ${const JsonEncoder.withIndent('  ').convert({'http_status': httpStatus, 'raw_response_body_chunks': _body, 'message_content_chunks': _content, 'body_capture': bodyCapture ?? 'unavailable', 'json_decoding_error': jsonError, 'classification_error': classificationError, 'request_duration_ms': elapsed.inMicroseconds / 1000, 'request_duration_seconds': elapsed.inMicroseconds / 1000000, 'validation_status': validated ? 'passed' : 'failed', 'failure': failure})}',
    );
  }
}

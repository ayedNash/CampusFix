import 'package:campus_fix/core/network/api_endpoints.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final (base, endpoint) in [
    (
      'http://service.example.invalid',
      'http://service.example.invalid/api/chat/completions',
    ),
    (
      ' https://SERVICE.example.invalid/// ',
      'https://service.example.invalid/api/chat/completions',
    ),
    (
      'https://service.example.invalid:9443/team/pilot/',
      'https://service.example.invalid:9443/team/pilot/api/chat/completions',
    ),
    (
      'http://192.0.2.2:8080/team%2Fpilot',
      'http://192.0.2.2:8080/team%2Fpilot/api/chat/completions',
    ),
    (
      'http://[2001:db8::2]:8080/team',
      'http://[2001:db8::2]:8080/team/api/chat/completions',
    ),
  ]) {
    test('builds the endpoint for $base', () {
      expect(ApiEndpoints.chatCompletions(base).toString(), endpoint);
    });
  }

  for (final base in [
    '',
    '/relative',
    'ftp://service.example.invalid',
    'https://private-marker@service.example.invalid',
    'https://service.example.invalid?foo=bar',
    'https://service.example.invalid#fragment',
    'https://service.example.invalid:65536',
    'https://service.example.invalid/p a',
    'https://service.example.invalid/p%xx',
    'https://service.example.invalid/api/chat/completions/',
    'https://service.example.invalid/tenant/api%2Fchat%2Fcompletions',
  ]) {
    test('rejects invalid fixture base URL $base safely', () {
      expect(
        () => ApiEndpoints.chatCompletions(base),
        throwsA(
          isA<FormatException>().having(
            (error) => error.toString(),
            'diagnostic',
            'FormatException: Invalid service base URL',
          ),
        ),
      );
    });
  }
}

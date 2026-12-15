import 'package:campus_fix/features/settings/service_config_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Service base URL validation', () {
    for (final (input, issue) in [
      (' ', ServiceUrlIssue.required),
      ('not a URL', ServiceUrlIssue.invalid),
      ('ftp://service.example', ServiceUrlIssue.invalid),
      ('https:///deployment', ServiceUrlIssue.invalid),
      ('https://user:password@service.example', ServiceUrlIssue.invalid),
      ('https://@service.example', ServiceUrlIssue.invalid),
      ('https://service.example:65536', ServiceUrlIssue.invalid),
      ('https://service.example:0', ServiceUrlIssue.invalid),
      ('https://service.example:abc', ServiceUrlIssue.invalid),
      ('https://service.example:', ServiceUrlIssue.invalid),
      ('https://service.example?param=1', ServiceUrlIssue.invalid),
      ('https://service.example#fragment', ServiceUrlIssue.invalid),
      ('https://service.example?', ServiceUrlIssue.invalid),
      ('https://service.example#', ServiceUrlIssue.invalid),
      ('https://service.example/a b', ServiceUrlIssue.invalid),
      ('https://service.example/%oops', ServiceUrlIssue.invalid),
      ('https://bad-_host.example', ServiceUrlIssue.invalid),
      ('https://192.168.1.999', ServiceUrlIssue.invalid),
      (
        'https://service.example/api/chat/completions',
        ServiceUrlIssue.fullEndpoint,
      ),
      (
        'https://service.example/deploy/api/chat/completions///',
        ServiceUrlIssue.fullEndpoint,
      ),
    ]) {
      test('rejects [$input] with ${issue.name}', () {
        expect(ServiceConfigController.baseUrlIssue(input), issue);
      });
    }
  });

  late ServiceConfigController controller;
  const token = 'dummy-fixture-token';
  setUp(() => controller = ServiceConfigController());
  tearDown(() => controller.dispose());

  test('saves normalized HTTP and HTTPS URLs with ports and base paths', () {
    controller.apiToken.text = '  $token  ';
    controller.modelId.text = '  CampusFix/team.model-v2:Preview  ';
    for (final (input, expected, insecure) in [
      (
        ' https://service.example:8443/team%2Fpilot/// ',
        'https://service.example:8443/team%2Fpilot',
        false,
      ),
      (' http://localhost:8080/// ', 'http://localhost:8080', true),
      ('http://[::1]:8080/team/', 'http://[::1]:8080/team', true),
      ('https://192.0.2.5:8443/', 'https://192.0.2.5:8443', false),
    ]) {
      controller.baseUrl.text = input;
      expect(controller.draftUsesHttp, insecure);
      expect(controller.save(), isTrue);
      expect(controller.saved?.baseUrl, expected);
      expect(controller.saved?.apiToken == token, isTrue);
      expect(controller.saved?.modelId, 'CampusFix/team.model-v2:Preview');
      expect(controller.hasUnsavedChanges, isFalse);
    }
  });

  test(
    'requires token and model, and rejects token whitespace and controls',
    () {
      controller.baseUrl.text = 'https://service.example';
      controller.modelId.text = 'Team/model:Dev';
      for (final (input, issue) in [
        ('', ApiTokenIssue.required),
        ('  ', ApiTokenIssue.required),
        ('dummy fixture', ApiTokenIssue.invalid),
        ('dummy\u007ffixture', ApiTokenIssue.invalid),
      ]) {
        controller.apiToken.text = input;
        expect(ServiceConfigController.tokenIssue(input), issue);
        expect(controller.save(), isFalse);
        expect(controller.saved, isNull);
      }
      controller.apiToken.text = token;
      controller.modelId.text = '  ';
      expect(controller.save(), isFalse);
    },
  );

  test(
    'invalid edits retain the last save and reset clears draft and saved state',
    () {
      expect(controller.hasUnsavedChanges, isFalse);
      controller.baseUrl.text = 'https://service.example';
      controller.apiToken.text = token;
      controller.modelId.text = 'Team/model:Dev';
      expect(controller.hasUnsavedChanges, isTrue);
      expect(controller.save(), isTrue);
      final saved = controller.saved;
      for (final object in [controller, controller.apiToken, saved]) {
        expect(object.toString().contains(token), isFalse);
      }

      controller.modelId.text = '';
      expect(controller.save(), isFalse);
      expect(controller.saved, same(saved));
      expect(controller.hasUnsavedChanges, isTrue);

      controller.reset();
      expect(controller.baseUrl.text, isEmpty);
      expect(controller.apiToken.text.isEmpty, isTrue);
      expect(controller.modelId.text, isEmpty);
      expect(controller.hasUnsavedChanges, isFalse);
      expect(controller.saved, isNull);
    },
  );
}

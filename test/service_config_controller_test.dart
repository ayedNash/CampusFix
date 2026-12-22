import 'dart:async';

import 'package:campus_fix/features/settings/service_config_controller.dart';
import 'package:campus_fix/services/service_config_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_service_config_storage.dart';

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
  setUp(() async {
    controller = ServiceConfigController(
      repository: FakeServiceConfigStorage().repository(),
    );
    await controller.initialize();
  });
  tearDown(() => controller.dispose());

  test(
    'saves normalized HTTP and HTTPS URLs with ports and base paths',
    () async {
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
        expect(await controller.save(confirmedDestination: expected), isTrue);
        expect(controller.saved?.baseUrl, expected);
        expect(controller.saved?.apiToken == token, isTrue);
        expect(controller.saved?.modelId, 'CampusFix/team.model-v2:Preview');
        expect(controller.hasUnsavedChanges, isFalse);
      }
    },
  );

  test(
    'requires token and model, and rejects token whitespace and controls',
    () async {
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
        expect(await controller.save(), isFalse);
        expect(controller.saved, isNull);
      }
      controller.apiToken.text = token;
      controller.modelId.text = '  ';
      expect(await controller.save(), isFalse);
    },
  );

  test(
    'invalid edits retain the last save and reset clears draft and saved state',
    () async {
      expect(controller.hasUnsavedChanges, isFalse);
      controller.baseUrl.text = 'https://service.example';
      controller.apiToken.text = token;
      controller.modelId.text = 'Team/model:Dev';
      expect(controller.hasUnsavedChanges, isTrue);
      expect(await controller.save(), isTrue);
      final saved = controller.saved;
      for (final object in [controller, controller.apiToken, saved]) {
        expect(object.toString().contains(token), isFalse);
      }

      controller.modelId.text = '';
      expect(await controller.save(), isFalse);
      expect(controller.saved, same(saved));
      expect(controller.hasUnsavedChanges, isTrue);

      expect(await controller.reset(), isTrue);
      expect(controller.baseUrl.text, isEmpty);
      expect(controller.apiToken.text.isEmpty, isTrue);
      expect(controller.modelId.text, isEmpty);
      expect(controller.hasUnsavedChanges, isFalse);
      expect(controller.saved, isNull);
    },
  );

  test('waits for restoration and prevents overlapping operations', () async {
    final storage = FakeServiceConfigStorage();
    final initialRead = Completer<void>();
    storage.credentials.beforeRead = () => initialRead.future;
    final loading = ServiceConfigController(repository: storage.repository());
    addTearDown(loading.dispose);
    final restoration = loading.initialize();
    expect(loading.activity, ServiceConfigActivity.loading);
    expect(await loading.save(), isFalse);
    initialRead.complete();
    await restoration;
    expect(loading.saved, isNull);

    loading.baseUrl.text = 'https://service.example.invalid';
    loading.apiToken.text = token;
    loading.modelId.text = 'fixture';
    final writing = Completer<void>();
    storage.credentials.beforeWrite = () => writing.future;
    final saving = loading.save();
    expect(loading.activity, ServiceConfigActivity.saving);
    expect(await loading.save(), isFalse);
    expect(await loading.reset(), isFalse);
    writing.complete();
    expect(await saving, isTrue);

    final reopened = ServiceConfigController(repository: storage.repository());
    addTearDown(reopened.dispose);
    await reopened.initialize();
    expect(reopened.saved?.baseUrl, loading.baseUrl.text);
    expect(reopened.apiToken.text == token, isTrue);
    expect(reopened.hasUnsavedChanges, isFalse);
  });

  test('redacts restore failures and stays idle for recovery', () async {
    final storage = FakeServiceConfigStorage();
    storage.credentials.beforeRead = () async =>
        throw StateError('private details');
    final loading = ServiceConfigController(repository: storage.repository());
    addTearDown(loading.dispose);
    await loading.initialize();
    expect(loading.failure, ServiceConfigFailure.readFailed);
    expect(loading.saved, isNull);
    expect(loading.isBusy, isFalse);
  });

  test('keeps the saved snapshot on recoverable failure and clears it on failed reset', () async {
    final storage = FakeServiceConfigStorage();
    final settings = ServiceConfigController(repository: storage.repository());
    addTearDown(settings.dispose);
    await settings.initialize();
    settings.baseUrl.text = 'https://service.example.invalid';
    settings.apiToken.text = token;
    settings.modelId.text = 'fixture';
    expect(await settings.save(), isTrue);
    final original = settings.saved;
    settings.modelId.text = 'new-model';
    storage.credentials.beforeWrite = () async =>
        throw StateError('private details');
    expect(await settings.save(), isFalse);
    expect(settings.saved, same(original));
    expect(settings.failure, ServiceConfigFailure.saveFailed);
    expect(settings.hasUnsavedChanges, isTrue);

    storage.credentials.beforeDelete = () async =>
        throw StateError('private details');
    expect(await settings.reset(), isFalse);
    expect(settings.failure, ServiceConfigFailure.resetFailed);
    expect(settings.saved, isNull);
    expect(settings.apiToken.text.isEmpty, isTrue);
    storage.credentials.beforeDelete = null;
    expect(await settings.reset(), isTrue);
    expect(settings.failure, isNull);
  });

  test('can dispose while initialization or a save is pending', () async {
    final storage = FakeServiceConfigStorage();
    final read = Completer<void>();
    storage.credentials.beforeRead = () => read.future;
    final loading = ServiceConfigController(repository: storage.repository());
    final restoring = loading.initialize();
    loading.dispose();
    read.complete();
    await restoring;

    final saving = ServiceConfigController(repository: storage.repository());
    await saving.initialize();
    saving.baseUrl.text = 'https://service.example.invalid';
    saving.apiToken.text = token;
    saving.modelId.text = 'fixture';
    final writing = Completer<void>();
    storage.credentials.beforeWrite = () => writing.future;
    final pending = saving.save();
    saving.dispose();
    writing.complete();
    expect(await pending, isFalse);
    expect((await storage.repository().load())?.modelId, 'fixture');
  });
}

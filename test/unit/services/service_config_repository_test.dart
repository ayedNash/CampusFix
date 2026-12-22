import 'dart:async';
import 'dart:convert';

import 'package:campus_fix/models/service_configuration.dart';
import 'package:campus_fix/services/preferences_service.dart';
import 'package:campus_fix/services/secure_storage_service.dart';
import 'package:campus_fix/services/service_config_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_service_config_storage.dart';

const _token = 'dummy-repository-fixture';
const _settingsKey = PreferencesService.serviceKey;
const _tokenKey = SecureStorageService.tokenKey;

ServiceConfiguration configuration({
  String url = 'https://service.example.invalid/team',
  String token = _token,
  String model = 'Team/model:Preview',
}) => ServiceConfigurationValidation.prepare(
  baseUrl: url,
  apiToken: token,
  modelId: model,
)!;

Future<void> fail() async => throw StateError('private storage details');

void main() {
  late FakeServiceConfigStorage storage;
  late ServiceConfigRepository repository;

  setUp(() {
    storage = FakeServiceConfigStorage();
    repository = storage.repository();
  });

  test(
    'missing records are unconfigured, then restore across repositories',
    () async {
      expect(await repository.load(), isNull);
      final saved = configuration();
      await repository.save(saved);
      final restored = await storage.repository().load();
      expect(restored?.baseUrl, saved.baseUrl);
      expect(restored?.modelId, saved.modelId);
      expect(restored?.apiToken == _token, isTrue);
      expect(restored.toString().contains(_token), isFalse);
      expect(storage.preferences.values.keys, [_settingsKey]);
      expect(storage.preferences.writes.toString().contains(_token), isFalse);
      expect(storage.credentials.values.keys, [_tokenKey]);
    },
  );

  for (final field in ['base_url', 'model_id', 'revision']) {
    test('rejects metadata without $field', () async {
      await repository.save(configuration());
      final metadata = jsonDecode(
        storage.preferences.values[_settingsKey]! as String,
      ) as Map<String, dynamic>;
      metadata.remove(field);
      storage.preferences.values[_settingsKey] = jsonEncode(metadata);
      await expectLater(
        repository.load(),
        throwsA(ServiceConfigFailure.invalidStoredConfiguration),
      );
    });
  }

  test(
    'rejects missing metadata or token, and never pairs mismatched records',
    () async {
      await repository.save(configuration());
      final firstMetadata = storage.preferences.values.remove(_settingsKey)!;
      await expectLater(
        repository.load(),
        throwsA(ServiceConfigFailure.invalidStoredConfiguration),
      );
      storage.preferences.values[_settingsKey] = firstMetadata;
      final firstCredential = storage.credentials.values.remove(_tokenKey)!;
      await expectLater(
        repository.load(),
        throwsA(ServiceConfigFailure.invalidStoredConfiguration),
      );
      await repository.save(
        configuration(
          url: 'https://other.example.invalid',
          token: 'dummy-new-token',
        ),
      );
      storage.credentials.values[_tokenKey] = firstCredential;
      await expectLater(
        storage.repository().load(),
        throwsA(ServiceConfigFailure.invalidStoredConfiguration),
      );
    },
  );

  test('rejects invalid configuration even when both records agree', () async {
    final metadata = {
      'base_url': 'ftp://service.example.invalid',
      'model_id': 'fixture',
      'revision': 'fixture',
    };
    storage.preferences.values[_settingsKey] = jsonEncode(metadata);
    storage.credentials.values[_tokenKey] = jsonEncode({
      ...metadata,
      'token': _token,
    });
    await expectLater(
      repository.load(),
      throwsA(ServiceConfigFailure.invalidStoredConfiguration),
    );
  });

  test('maps both backend read failures safely', () async {
    storage.credentials.beforeRead = fail;
    await expectLater(
      repository.load(),
      throwsA(ServiceConfigFailure.readFailed),
    );
    storage.credentials.beforeRead = null;
    storage.preferences.hooks.beforeRead = fail;
    await expectLater(
      repository.save(configuration()),
      throwsA(ServiceConfigFailure.readFailed),
    );
    expect(storage.preferences.writes, isEmpty);
  });

  test(
    'requires explicit token reuse approval for a different destination',
    () async {
      await repository.save(configuration());
      await repository.save(
        configuration(
          url: 'https://SERVICE.example.invalid:443/team///',
          model: 'model:new',
        ),
      );
      final changed = configuration(
        url: 'https://service.example.invalid/other',
      );
      await expectLater(
        repository.save(
          changed,
          confirmedDestination: 'https://unrelated.example.invalid',
        ),
        throwsA(ServiceConfigFailure.confirmationRequired),
      );
      expect((await repository.load())?.modelId, 'model:new');
      await repository.save(changed, confirmedDestination: changed.baseUrl);
      expect((await repository.load())?.baseUrl, changed.baseUrl);
    },
  );

  test('preserves a confirmed save if preferences rejects a write', () async {
    final old = configuration();
    await repository.save(old);
    storage.preferences.hooks.beforeWrite = fail;
    await expectLater(
      repository.save(configuration(model: 'model:new')),
      throwsA(ServiceConfigFailure.saveFailed),
    );
    expect((await repository.load())?.modelId, old.modelId);
  });

  test(
    'rolls back metadata and credential after a partially applied write',
    () async {
      final old = configuration();
      await repository.save(old);
      final oldCredential = storage.credentials.values[_tokenKey]!;
      storage.credentials.beforeWrite = () async {
        storage.credentials.beforeWrite = null;
        storage.credentials.values[_tokenKey] = 'partially applied fixture';
        await fail();
      };
      await expectLater(
        repository.save(configuration(model: 'model:new')),
        throwsA(ServiceConfigFailure.saveFailed),
      );
      expect(storage.credentials.values[_tokenKey], oldCredential);
      expect((await storage.repository().load())?.modelId, old.modelId);
    },
  );

  test('invalidates the saved configuration if rollback fails', () async {
    await repository.save(configuration());
    storage.credentials.beforeWrite = () async {
      storage.credentials.values[_tokenKey] = 'partially applied fixture';
      await fail();
    };
    await expectLater(
      repository.save(configuration(model: 'model:new')),
      throwsA(ServiceConfigFailure.recoveryRequired),
    );
    await expectLater(
      repository.load(),
      throwsA(ServiceConfigFailure.recoveryRequired),
    );
    await expectLater(
      storage.repository().load(),
      throwsA(ServiceConfigFailure.invalidStoredConfiguration),
    );
    await repository.clear();
    expect(await repository.load(), isNull);
  });

  test(
    'serializes save, reset and load and preserves unrelated keys',
    () async {
      storage.preferences.values['campusfix.locale'] = 'ms';
      storage.credentials.values['unrelated'] = 'fixture';
      final writeStarted = Completer<void>();
      final writeGate = Completer<void>();
      storage.credentials.beforeWrite = () {
        writeStarted.complete();
        return writeGate.future;
      };
      final save = repository.save(configuration());
      await writeStarted.future;
      final clear = repository.clear();
      final load = repository.load();
      writeGate.complete();
      await save;
      await clear;
      expect(await load, isNull);
      expect(storage.preferences.values, {'campusfix.locale': 'ms'});
      expect(storage.credentials.values, {'unrelated': 'fixture'});
    },
  );

  for (final failDeletion in [false, true]) {
    test(
      'partial reset failure on ${failDeletion ? 'credential' : 'preferences'} can be retried',
      () async {
        await repository.save(configuration());
        if (failDeletion) {
          storage.credentials.beforeDelete = fail;
        } else {
          storage.preferences.hooks.beforeReset = fail;
        }
        await expectLater(
          repository.clear(),
          throwsA(ServiceConfigFailure.resetFailed),
        );
        await expectLater(
          storage.repository().load(),
          throwsA(ServiceConfigFailure.invalidStoredConfiguration),
        );
        storage.credentials.beforeDelete = null;
        storage.preferences.hooks.beforeReset = null;
        await repository.clear();
        expect(await repository.load(), isNull);
      },
    );
  }
}

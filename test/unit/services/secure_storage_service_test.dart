import 'package:campus_fix/services/secure_storage_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_service_config_storage.dart';

void main() {
  late FakeCredentialStorage backend;
  late SecureStorageService storage;

  setUp(() {
    backend = FakeCredentialStorage();
    storage = SecureStorageService(storage: backend);
  });

  test(
    'reads missing, writes, replaces and deletes only the owned token',
    () async {
      backend.values['unrelated'] = 'fixture';
      expect(await storage.readToken(), isNull);
      await storage.writeToken('dummy-first');
      expect(await storage.readToken(), 'dummy-first');
      await storage.writeToken('dummy-second');
      expect(await storage.readToken(), 'dummy-second');
      await storage.deleteToken();
      expect(await storage.readToken(), isNull);
      expect(backend.values, {'unrelated': 'fixture'});
    },
  );

  for (final failure in SecureStorageFailure.values) {
    test('${failure.name} failure exposes only a trusted identifier', () async {
      Future<void> fail() async => throw StateError('private platform details');
      final Future<void> operation;
      switch (failure) {
        case SecureStorageFailure.read:
          backend.beforeRead = fail;
          operation = storage.readToken().then<void>((_) {});
        case SecureStorageFailure.write:
          backend.beforeWrite = fail;
          operation = storage.writeToken('dummy-token');
        case SecureStorageFailure.delete:
          backend.beforeDelete = fail;
          operation = storage.deleteToken();
      }
      await expectLater(operation, throwsA(same(failure)));
      expect(failure.toString(), 'SecureStorageFailure.${failure.name}');
      expect(backend.values, isEmpty);
    });
  }
}

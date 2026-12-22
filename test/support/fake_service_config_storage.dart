import 'package:campus_fix/services/preferences_service.dart';
import 'package:campus_fix/services/secure_storage_service.dart';
import 'package:campus_fix/services/service_config_repository.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'fake_preferences_storage.dart';

class FakeCredentialStorage extends FlutterSecureStorage {
  final values = <String, String>{};
  Future<void> Function()? beforeRead;
  Future<void> Function()? beforeWrite;
  Future<void> Function()? beforeDelete;

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
    WebOptions? webOptions,
  }) async {
    await beforeRead?.call();
    return values[key];
  }

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
    WebOptions? webOptions,
  }) async {
    await beforeWrite?.call();
    if (value == null) {
      values.remove(key);
    } else {
      values[key] = value;
    }
  }

  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
    WebOptions? webOptions,
  }) async {
    await beforeDelete?.call();
    values.remove(key);
  }
}

class FakeServiceConfigStorage {
  FakeServiceConfigStorage({FakePreferencesStorage? preferences})
    : preferences = preferences ?? FakePreferencesStorage();

  final FakePreferencesStorage preferences;
  final credentials = FakeCredentialStorage();

  ServiceConfigRepository repository() => ServiceConfigRepository(
    preferences: PreferencesService(storage: preferences),
    credentials: SecureStorageService(storage: credentials),
  );
}

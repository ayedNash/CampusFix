import 'package:flutter_secure_storage/flutter_secure_storage.dart';

enum SecureStorageFailure implements Exception { read, write, delete }

/// Stores the opaque, destination-bound CampusFix credential record.
final class SecureStorageService {
  const SecureStorageService({
    this._storage = const FlutterSecureStorage(
      aOptions: AndroidOptions(
        storageNamespace: 'CampusFixCredentials',
        resetOnError: false,
      ),
    ),
  });

  static const tokenKey = 'campusfix.service.api_token';
  final FlutterSecureStorage _storage;

  Future<String?> readToken() =>
      _perform(SecureStorageFailure.read, () => _storage.read(key: tokenKey));

  Future<void> writeToken(String value) => _perform(
    SecureStorageFailure.write,
    () => _storage.write(key: tokenKey, value: value),
  );

  Future<void> deleteToken() => _perform(
    SecureStorageFailure.delete,
    () => _storage.delete(key: tokenKey),
  );

  Future<T> _perform<T>(
    SecureStorageFailure failure,
    Future<T> Function() operation,
  ) async {
    try {
      return await operation();
    } catch (_) {
      throw failure;
    }
  }
}

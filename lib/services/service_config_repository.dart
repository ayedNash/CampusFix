import 'dart:convert';
import 'dart:math';

import '../models/service_configuration.dart';
import 'preferences_service.dart';
import 'secure_storage_service.dart';

enum ServiceConfigFailure implements Exception {
  readFailed,
  invalidStoredConfiguration,
  confirmationRequired,
  saveFailed,
  recoveryRequired,
  resetFailed,
}

typedef _StoredRecords = ({Object? settings, String? credential});

/// Owns all accesses to the paired configuration records in this app session.
final class ServiceConfigRepository {
  ServiceConfigRepository({
    required this._preferences,
    this._credentials = const SecureStorageService(),
  });

  final PreferencesService _preferences;
  final SecureStorageService _credentials;
  Future<void> _pending = Future<void>.value();
  bool _invalidated = false;

  Future<ServiceConfiguration?> load() => _serialize(() async {
    if (_invalidated) throw ServiceConfigFailure.recoveryRequired;
    final records = await _read();
    if (records.settings == null && records.credential == null) return null;
    return _validated(records) ??
        (throw ServiceConfigFailure.invalidStoredConfiguration);
  });

  Future<void> save(
    ServiceConfiguration configuration, {
    String? confirmedDestination,
  }) => _serialize(() async {
    final previous = await _read();
    final oldBinding = _decode(previous.credential);
    if (oldBinding
        case {
          'base_url': final String oldDestination,
          'token': final String oldToken,
        }
        when oldDestination != configuration.baseUrl &&
            oldToken == configuration.apiToken &&
            confirmedDestination != configuration.baseUrl) {
      throw ServiceConfigFailure.confirmationRequired;
    }

    final random = Random.secure();
    final metadata = {
      'base_url': configuration.baseUrl,
      'model_id': configuration.modelId,
      'revision': base64UrlEncode(
        List.generate(16, (_) => random.nextInt(256)),
      ),
    };
    final next = (
      settings: jsonEncode(metadata),
      credential: jsonEncode({...metadata, 'token': configuration.apiToken}),
    );
    try {
      await _preferences.saveServiceRecord(next.settings);
      await _credentials.writeToken(next.credential);
      if (await _read() != next) throw ServiceConfigFailure.saveFailed;
      _invalidated = false;
    } catch (_) {
      if (await _restore(previous)) throw ServiceConfigFailure.saveFailed;
      _invalidated = true;
      try {
        await _preferences.clearServiceRecord();
      } catch (_) {
        // Keep the session invalidated even if storage cannot be reached.
      }
      throw ServiceConfigFailure.recoveryRequired;
    }
  });

  Future<void> clear() => _serialize(() async {
    _invalidated = true;
    try {
      // Attempt both removals even if one backend fails.
      await Future.wait([
        _preferences.clearServiceRecord(),
        _credentials.deleteToken(),
      ]);
      final remaining = await _read();
      if (remaining.settings != null || remaining.credential != null) {
        throw ServiceConfigFailure.resetFailed;
      }
    } catch (_) {
      throw ServiceConfigFailure.resetFailed;
    }
    _invalidated = false;
  });

  Future<T> _serialize<T>(Future<T> Function() operation) {
    final result = _pending.then((_) => operation());
    _pending = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  Future<_StoredRecords> _read() async {
    try {
      final values = await Future.wait<Object?>([
        _preferences.loadServiceRecord(),
        _credentials.readToken(),
      ]).timeout(const Duration(seconds: 3));
      return (settings: values[0], credential: values[1] as String?);
    } catch (_) {
      throw ServiceConfigFailure.readFailed;
    }
  }

  Future<bool> _restore(_StoredRecords previous) async {
    _StoredRecords? current;
    try {
      current = await _read();
    } on ServiceConfigFailure {
      // Attempt rollback even if the read-back failed.
    }
    try {
      await Future.wait([
        if (current == null || current.settings != previous.settings)
          if (previous.settings case final String settings)
            _preferences.saveServiceRecord(settings)
          else
            _preferences.clearServiceRecord(),
        if (current == null || current.credential != previous.credential)
          if (previous.credential case final String credential)
            _credentials.writeToken(credential)
          else
            _credentials.deleteToken(),
      ]);
      return await _read() == previous;
    } catch (_) {
      return false;
    }
  }

  static ServiceConfiguration? _validated(_StoredRecords records) {
    final settings = _decode(records.settings);
    final credential = _decode(records.credential);
    if (settings
        case {
          'base_url': final String url,
          'model_id': final String model,
          'revision': final String revision,
        }
        when revision.isNotEmpty &&
            credential?['base_url'] == url &&
            credential?['model_id'] == model &&
            credential?['revision'] == revision &&
            credential?['token'] is String) {
      final token = credential!['token'] as String;
      final configuration = ServiceConfigurationValidation.prepare(
        baseUrl: url,
        apiToken: token,
        modelId: model,
      );
      if (configuration?.baseUrl == url &&
          configuration?.modelId == model &&
          configuration?.apiToken == token) {
        return configuration;
      }
    }
    return null;
  }

  static Map<String, Object?>? _decode(Object? record) {
    if (record is! String) return null;
    try {
      final value = jsonDecode(record);
      return value is Map<String, Object?> ? value : null;
    } on FormatException {
      return null;
    }
  }
}

import 'package:shared_preferences/shared_preferences.dart';

class FakePreferencesStorage implements SharedPreferencesAsync {
  FakePreferencesStorage([Map<String, Object> initial = const {}])
    : values = {...initial};

  final Map<String, Object> values;
  final reads = <Set<String>?>[];
  final resets = <Set<String>?>[];
  final writes = <(String, String)>[];
  final hooks = StorageHooks();

  @override
  Future<Map<String, Object>> getAll({Set<String>? allowList}) async {
    reads.add(allowList);
    await hooks.beforeRead?.call();
    return {
      for (final entry in values.entries)
        if (allowList == null || allowList.contains(entry.key))
          entry.key: entry.value,
    };
  }

  @override
  Future<void> setString(String key, String value) async {
    writes.add((key, value));
    await hooks.beforeWrite?.call();
    values[key] = value;
  }

  @override
  Future<void> clear({Set<String>? allowList}) async {
    resets.add(allowList);
    await hooks.beforeReset?.call();
    values.removeWhere(
      (key, _) => allowList == null || allowList.contains(key),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class StorageHooks {
  Future<void> Function()? beforeRead;
  Future<void> Function()? beforeWrite;
  Future<void> Function()? beforeReset;
}

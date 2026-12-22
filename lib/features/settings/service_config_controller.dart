import 'package:material_ui/material_ui.dart';

import '../../models/service_configuration.dart';
import '../../services/service_config_repository.dart';

export '../../models/service_configuration.dart'
    show ApiTokenIssue, ServiceConfiguration, ServiceUrlIssue;

enum ServiceConfigActivity { loading, idle, saving, resetting }

class ServiceConfigController extends ChangeNotifier {
  ServiceConfigController({required this._repository}) {
    for (final field in _fields) {
      field.addListener(notifyListeners);
    }
  }

  final ServiceConfigRepository _repository;
  final TextEditingController baseUrl = TextEditingController();
  final TextEditingController apiToken = _TokenEditingController();
  final TextEditingController modelId = TextEditingController();
  List<TextEditingController> get _fields => [baseUrl, apiToken, modelId];

  bool _disposed = false;
  Future<void>? _initialization;
  ServiceConfigActivity _activity = ServiceConfigActivity.loading;
  ServiceConfiguration? _saved;
  ServiceConfigFailure? _failure;

  ServiceConfigActivity get activity => _activity;
  bool get isBusy => _activity != ServiceConfigActivity.idle;
  ServiceConfiguration? get saved => _saved;
  ServiceConfigFailure? get failure => _failure;

  static ServiceUrlIssue? baseUrlIssue(String value) =>
      ServiceConfigurationValidation.baseUrlIssue(value);

  static ApiTokenIssue? tokenIssue(String value) =>
      ServiceConfigurationValidation.tokenIssue(value);

  Uri? get _draftUrl =>
      ServiceConfigurationValidation.parseBaseUrl(baseUrl.text).$1;

  bool get draftUsesHttp => _draftUrl?.scheme == 'http';

  bool get hasUnsavedChanges {
    final previous = _saved;
    if (previous == null) return _fields.any((field) => field.text.isNotEmpty);
    return _draftUrl?.toString() != previous.baseUrl ||
        tokenIssue(apiToken.text) != null ||
        apiToken.text.trim() != previous.apiToken ||
        modelId.text.trim() != previous.modelId;
  }

  String? get destinationRequiringConfirmation {
    final previous = _saved;
    final target = _draftUrl?.toString();
    if (previous != null &&
        target != null &&
        previous.baseUrl != target &&
        previous.apiToken == apiToken.text.trim()) {
      return target;
    }
    return null;
  }

  Future<void> initialize() => _initialization ??= _restore();

  Future<void> _restore() async {
    if (_disposed) return;
    try {
      final configuration = await _repository.load();
      if (_disposed) return;
      _saved = configuration;
      if (configuration != null) {
        baseUrl.text = configuration.baseUrl;
        apiToken.text = configuration.apiToken;
        modelId.text = configuration.modelId;
      }
    } on ServiceConfigFailure catch (failure) {
      if (!_disposed) _failure = failure;
    } finally {
      _finish();
    }
  }

  Future<bool> save({String? confirmedDestination}) async {
    if (_disposed || isBusy) return false;
    final configuration = ServiceConfigurationValidation.prepare(
      baseUrl: baseUrl.text,
      apiToken: apiToken.text,
      modelId: modelId.text,
    );
    if (configuration == null) return false;
    if (destinationRequiringConfirmation case final String destination
        when destination != confirmedDestination) {
      _failure = ServiceConfigFailure.confirmationRequired;
      notifyListeners();
      return false;
    }
    _begin(ServiceConfigActivity.saving);
    try {
      await _repository.save(
        configuration,
        confirmedDestination: confirmedDestination,
      );
      if (_disposed) return false;
      _saved = configuration;
      return true;
    } on ServiceConfigFailure catch (failure) {
      if (_disposed) return false;
      _failure = failure;
      if (failure == ServiceConfigFailure.recoveryRequired) {
        _saved = null;
        apiToken.clear();
      }
      return false;
    } finally {
      _finish();
    }
  }

  Future<bool> reset() async {
    if (_disposed || isBusy) return false;
    _begin(ServiceConfigActivity.resetting);
    _saved = null;
    for (final field in _fields) {
      field.clear();
    }
    try {
      await _repository.clear();
      return !_disposed;
    } on ServiceConfigFailure catch (failure) {
      if (!_disposed) _failure = failure;
      return false;
    } finally {
      _finish();
    }
  }

  void _begin(ServiceConfigActivity activity) {
    _activity = activity;
    _failure = null;
    notifyListeners();
  }

  void _finish() {
    if (_disposed) return;
    _activity = ServiceConfigActivity.idle;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    for (final field in _fields) {
      field.dispose();
    }
    super.dispose();
  }
}

/// Flutter diagnostics for a normal TextEditingController include its text.
class _TokenEditingController extends TextEditingController {
  @override
  String toString() => 'TokenEditingController(<redacted>)';
}

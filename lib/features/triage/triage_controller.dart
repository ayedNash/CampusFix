import 'package:flutter/foundation.dart';

import '../../models/enums/triage_language.dart';
import '../../models/fault_report.dart';
import '../../services/triage_service.dart';
import '../../services/triage_service_exception.dart';
import 'triage_state.dart';

/// Manages analysis state and logically invalidates superseded operations.
final class TriageController extends ChangeNotifier {
  TriageController({required this._service});

  final TriageService _service;

  TriageState _state = const TriageState.idle();
  ({FaultReport report, TriageLanguage language})? _submission;
  int _generation = 0;
  int _notificationDepth = 0;
  bool _disposed = false;

  TriageState get state => _state;

  bool get canRetry => !_disposed && _state.hasFailure && _submission != null;

  /// Duplicate submissions complete immediately while analysis is loading.
  Future<void> analyze(FaultReport report, {required TriageLanguage language}) {
    _ensureActive();
    if (_state.isLoading) return Future<void>.value();
    return _analyze(report, language);
  }

  Future<void> retry() {
    _ensureActive();
    final submission = _submission;
    if (!_state.hasFailure || submission == null) return Future<void>.value();
    return _analyze(submission.report, submission.language);
  }

  Future<void> _analyze(FaultReport report, TriageLanguage language) async {
    final generation = ++_generation;
    _submission = (report: report, language: language);
    _publish(const TriageState.loading());

    // Loading listeners can invalidate this operation before it starts.
    if (!_isCurrent(generation)) return;

    final TriageState success;
    try {
      final result = await _service.analyze(report, language: language);
      if (!_isCurrent(generation)) return;
      success = TriageState.success(result);
    } on TriageServiceException catch (error) {
      if (_isCurrent(generation)) {
        _publish(TriageState.failure(error.failure));
      }
      return;
    } catch (_) {
      if (_isCurrent(generation)) {
        _submission = null;
        _publish(const TriageState.idle());
      }
      rethrow;
    }

    _submission = null;
    _publish(success);
  }

  /// Invalidates the active operation without stopping the underlying future.
  void cancel() {
    _ensureActive();
    if (!_state.isLoading) return;
    _invalidate();
    _publish(const TriageState.cancelled());
  }

  void reset() {
    _ensureActive();
    if (_state.status == TriageStatus.idle) return;
    _invalidate();
    _publish(const TriageState.idle());
  }

  @override
  void dispose() {
    _ensureActive();
    _disposed = true;
    _invalidate();
    _state = const TriageState.idle();
    if (_notificationDepth == 0) super.dispose();
  }

  bool _isCurrent(int generation) => !_disposed && _generation == generation;

  void _invalidate() {
    _generation++;
    _submission = null;
  }

  void _ensureActive() {
    if (_disposed) throw StateError('TriageController has been disposed.');
  }

  void _publish(TriageState state) {
    _state = state;
    _notificationDepth++;
    try {
      notifyListeners();
    } finally {
      _notificationDepth--;
      // ChangeNotifier cannot be disposed during its notification dispatch.
      if (_disposed && _notificationDepth == 0) super.dispose();
    }
  }
}

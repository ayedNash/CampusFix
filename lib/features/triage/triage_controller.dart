import 'dart:async';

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
  ({Stopwatch watch, Completer<void> cancel})? _active;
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
    final operation = (watch: Stopwatch()..start(), cancel: Completer<void>());
    _active = operation;
    _submission = (report: report, language: language);
    _publish(const TriageState.loading());

    // Loading listeners can invalidate this operation before it starts.
    if (!_isCurrent(generation)) return;

    final TriageState success;
    try {
      final service = _service;
      final result = await (service is CancellableTriageService
          ? service.analyzeWithCancellation(
              report,
              language: language,
              cancelled: operation.cancel.future,
            )
          : service.analyze(report, language: language));
      if (!_isCurrent(generation)) return;
      success = TriageState.success(result, elapsed: _stopTiming());
    } on TriageServiceException catch (error) {
      if (_isCurrent(generation)) {
        _publish(TriageState.failure(error.failure, elapsed: _stopTiming()));
      }
      return;
    } catch (_) {
      if (_isCurrent(generation)) {
        _stopTiming();
        _submission = null;
        _publish(const TriageState.idle());
      }
      rethrow;
    }

    _submission = null;
    _publish(success);
  }

  /// Invalidates the UI operation and signals client cancellation if supported.
  void cancel() {
    _ensureActive();
    if (!_state.isLoading) return;
    final elapsed = _invalidate();
    _publish(TriageState.cancelled(elapsed: elapsed));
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

  Duration? _invalidate() {
    _generation++;
    _submission = null;
    final operation = _active;
    final elapsed = _stopTiming();
    operation?.cancel.complete();
    return elapsed;
  }

  Duration? _stopTiming() {
    final watch = _active?.watch;
    _active = null;
    watch?.stop();
    return watch?.elapsed;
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

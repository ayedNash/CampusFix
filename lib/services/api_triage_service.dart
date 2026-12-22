import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

import '../core/network/api_endpoints.dart';
import '../core/network/api_triage_diagnostics.dart';
import '../core/network/api_timeouts.dart';
import '../core/network/chat_completion_request_builder.dart';
import '../core/network/chat_completion_response_parser.dart';
import '../models/enums/triage_language.dart';
import '../models/fault_report.dart';
import '../models/service_configuration.dart';
import '../models/triage_result.dart';
import 'service_config_repository.dart';
import 'triage_service.dart';
import 'triage_service_exception.dart';
import 'triage_service_failure.dart';

/// An opt-in adapter. Each request owns the fresh client returned by its factory.
final class ApiTriageService implements CancellableTriageService {
  ApiTriageService({
    required this._repository,
    ApiTimeouts timeouts = const ApiTimeouts(),
    http.Client Function()? clientFactory,
    String? allowedDebugHttpBaseUrl,
  }) : _timeouts = timeouts,
       _createClient = clientFactory ?? (() => _createIoClient(timeouts)),
       _debugHttpEndpoint = kDebugMode && allowedDebugHttpBaseUrl != null
           ? ApiEndpoints.chatCompletions(allowedDebugHttpBaseUrl)
           : null {
    if (timeouts.connection <= Duration.zero ||
        timeouts.request <= Duration.zero) {
      throw ArgumentError('API timeouts must be positive');
    }
  }

  static const maxResponseBytes = 256 * 1024;
  static const _invalidResponse = TriageServiceException(
    TriageServiceFailure.invalidResponse,
  );
  static const _notConfigured = TriageServiceException(
    TriageServiceFailure.notConfigured,
  );
  static const _timeout = TriageServiceException(TriageServiceFailure.timeout);
  static const _connection = TriageServiceException(
    TriageServiceFailure.connection,
  );

  final ServiceConfigRepository _repository;
  final ApiTimeouts _timeouts;
  final http.Client Function() _createClient;
  final Uri? _debugHttpEndpoint;

  @override
  Future<TriageResult> analyze(
    FaultReport report, {
    required TriageLanguage language,
  }) => _analyze(report, language);

  @override
  Future<TriageResult> analyzeWithCancellation(
    FaultReport report, {
    required TriageLanguage language,
    required Future<void> cancelled,
  }) => _analyze(report, language, cancelled: cancelled);

  Future<TriageResult> _analyze(
    FaultReport report,
    TriageLanguage language, {
    Future<void>? cancelled,
  }) async {
    final elapsed = Stopwatch()..start();
    final abort = Completer<void>();
    if (cancelled != null) {
      unawaited(
        cancelled.then((_) {
          if (!abort.isCompleted) abort.complete();
        }),
      );
    }
    Future<T> untilCancelled<T>(Future<T> operation) => cancelled == null
        ? operation
        : Future.any([operation, cancelled.then<T>((_) => throw _connection)]);

    final configuration = await untilCancelled(_loadConfiguration())
        .timeout(_timeouts.request, onTimeout: () => throw _timeout);
    if (abort.isCompleted) throw _connection;
    final Uri endpoint;
    try {
      endpoint = ApiEndpoints.chatCompletions(configuration.baseUrl);
    } on FormatException {
      throw _notConfigured;
    }
    if ((endpoint.scheme != 'https' && endpoint != _debugHttpEndpoint) ||
        configuration.apiToken.codeUnits.any(
          (unit) => unit < 33 || unit > 126,
        )) {
      throw _notConfigured;
    }

    final request =
        http.AbortableRequest('POST', endpoint, abortTrigger: abort.future)
          ..followRedirects = false
          ..persistentConnection = false
          ..headers.addAll({
            'Authorization': 'Bearer ${configuration.apiToken}',
            'Content-Type': 'application/json; charset=utf-8',
            'Accept': 'application/json',
          })
          ..bodyBytes = utf8.encode(
            jsonEncode(
              ChatCompletionRequestBuilder.build(
                report,
                language: language,
                modelId: configuration.modelId,
              ),
            ),
          );

    final diagnostics =
        ApiTriageDiagnostics.enabled && ApiTriageDiagnostics.accepts(report)
        ? ApiTriageDiagnostics(configuration.apiToken)
        : null;
    var validated = false;
    Never fail(TriageServiceException error) {
      diagnostics?.failure = error.failure.name;
      throw error;
    }

    http.Client? client;
    try {
      if (elapsed.elapsed >= _timeouts.request) throw _timeout;
      client = _createClient();
      final remaining = _timeouts.request - elapsed.elapsed;
      if (remaining <= Duration.zero) throw _timeout;
      final result =
          await untilCancelled(_receive(client, request, abort, diagnostics))
              .timeout(
                remaining,
                onTimeout: () {
                  if (!abort.isCompleted) abort.complete();
                  final status = diagnostics?.httpStatus;
                  throw (status == null ? null : _statusFailure(status)) ??
                      _timeout;
                },
              );
      validated = true;
      return result;
    } on TriageServiceException catch (error) {
      diagnostics?.failure = error.failure.name;
      rethrow;
    } on TimeoutException {
      fail(_timeout);
    } on SocketException catch (error) {
      // dart:io represents its configured connection timeout as a SocketException.
      fail(
        error.message.startsWith('HTTP connection timed out after ')
            ? _timeout
            : _connection,
      );
    } on http.ClientException {
      fail(_connection);
    } on IOException {
      fail(_connection);
    } on Exception {
      fail(const TriageServiceException(TriageServiceFailure.unexpected));
    } finally {
      client?.close();
      diagnostics?.finish(elapsed.elapsed, validated: validated);
    }
  }

  Future<ServiceConfiguration> _loadConfiguration() async {
    try {
      return await _repository.load() ?? (throw _notConfigured);
    } on ServiceConfigFailure {
      throw _notConfigured;
    }
  }

  static Future<TriageResult> _receive(
    http.Client client,
    http.AbortableRequest request,
    Completer<void> abort,
    ApiTriageDiagnostics? diagnostics,
  ) async {
    final response = await client.send(request);
    final status = response.statusCode;
    final statusFailure = _statusFailure(status);
    diagnostics?.httpStatus = status;
    if (abort.isCompleted ||
        (statusFailure != null && diagnostics == null) ||
        (response.contentLength ?? 0) > maxResponseBytes) {
      // Closing the owned client in finally also releases the connection.
      // A slow stream cancellation must not mask a known HTTP status.
      unawaited(
        response.stream
            .listen(null, onError: (Object _) {})
            .cancel()
            .then<void>((_) {}, onError: (Object _) {}),
      );
      if (abort.isCompleted) throw _connection;
      throw statusFailure ?? _invalidResponse;
    }

    final bytes = BytesBuilder();
    final String body;
    try {
      await for (final chunk in response.stream) {
        if (chunk.length > maxResponseBytes - bytes.length) {
          throw _invalidResponse;
        }
        bytes.add(chunk);
      }
      try {
        body = utf8.decode(bytes.takeBytes());
      } on FormatException catch (error) {
        diagnostics?.jsonError = {'stage': 'utf8', 'offset': error.offset};
        throw _invalidResponse;
      }
    } on Exception {
      if (statusFailure != null) throw statusFailure;
      rethrow;
    }
    diagnostics?.captureBody(body);
    if (statusFailure != null) throw statusFailure;
    return ChatCompletionResponseParser.parse(
      body,
      onContent: diagnostics?.captureContent,
      onEnvelopeDecodeError: diagnostics == null
          ? null
          : (offset) =>
                diagnostics.jsonError = {'stage': 'envelope', 'offset': offset},
      onClassificationError: diagnostics?.captureClassificationError,
    );
  }

  static TriageServiceException? _statusFailure(int status) => switch (status) {
    >= 200 && < 300 => null,
    401 ||
    403 => const TriageServiceException(TriageServiceFailure.authentication),
    _ => const TriageServiceException(TriageServiceFailure.serviceUnavailable),
  };

  static http.Client _createIoClient(ApiTimeouts timeouts) => IOClient(
    HttpClient()
      ..connectionTimeout = timeouts.connection
      ..findProxy = (_) => 'DIRECT',
  );
}

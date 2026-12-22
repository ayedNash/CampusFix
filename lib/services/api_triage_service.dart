import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

import '../core/network/api_endpoints.dart';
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
final class ApiTriageService implements TriageService {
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
  }) async {
    final elapsed = Stopwatch()..start();
    final configuration = await _loadConfiguration().timeout(
      _timeouts.request,
      onTimeout: () => throw _timeout,
    );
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

    final abort = Completer<void>();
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

    http.Client? client;
    try {
      if (elapsed.elapsed >= _timeouts.request) throw _timeout;
      client = _createClient();
      final remaining = _timeouts.request - elapsed.elapsed;
      if (remaining <= Duration.zero) throw _timeout;
      return await _receive(client, request, abort).timeout(
        remaining,
        onTimeout: () {
          abort.complete();
          throw _timeout;
        },
      );
    } on TriageServiceException {
      rethrow;
    } on TimeoutException {
      throw _timeout;
    } on SocketException catch (error) {
      // dart:io represents its configured connection timeout as a SocketException.
      throw error.message.startsWith('HTTP connection timed out after ')
          ? _timeout
          : _connection;
    } on http.ClientException {
      throw _connection;
    } on IOException {
      throw _connection;
    } on Exception {
      throw const TriageServiceException(TriageServiceFailure.unexpected);
    } finally {
      client?.close();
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
  ) async {
    final response = await client.send(request);
    final status = response.statusCode;
    if (abort.isCompleted ||
        status < 200 ||
        status >= 300 ||
        (response.contentLength ?? 0) > maxResponseBytes) {
      await response.stream.listen(null, onError: (Object _) {}).cancel();
      if (abort.isCompleted) throw _timeout;
      if (status == 401 || status == 403) {
        throw const TriageServiceException(TriageServiceFailure.authentication);
      }
      if (status < 200 || status >= 300) {
        throw const TriageServiceException(
          TriageServiceFailure.serviceUnavailable,
        );
      }
      throw _invalidResponse;
    }

    final bytes = BytesBuilder();
    await for (final chunk in response.stream) {
      if (chunk.length > maxResponseBytes - bytes.length) {
        throw _invalidResponse;
      }
      bytes.add(chunk);
    }
    final String body;
    try {
      body = utf8.decode(bytes.takeBytes());
    } on FormatException {
      throw _invalidResponse;
    }
    return ChatCompletionResponseParser.parse(body);
  }

  static http.Client _createIoClient(ApiTimeouts timeouts) => IOClient(
    HttpClient()
      ..connectionTimeout = timeouts.connection
      ..findProxy = (_) => 'DIRECT',
  );
}

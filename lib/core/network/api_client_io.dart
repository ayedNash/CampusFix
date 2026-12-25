import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

import '../../services/triage_service_failure.dart';
import 'api_timeouts.dart';

http.Client createApiClient(ApiTimeouts timeouts) => IOClient(
  HttpClient()
    ..connectionTimeout = timeouts.connection
    ..findProxy = (_) => 'DIRECT',
);

TriageServiceFailure? platformTransportFailure(Exception error) {
  if (error is SocketException &&
      error.message.startsWith('HTTP connection timed out after ')) {
    return TriageServiceFailure.timeout;
  }
  if (error is IOException) return TriageServiceFailure.connection;
  return null;
}

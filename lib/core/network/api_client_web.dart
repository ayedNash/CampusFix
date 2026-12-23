import 'package:http/browser_client.dart';
import 'package:http/http.dart' as http;

import '../../services/triage_service_failure.dart';
import 'api_timeouts.dart';

http.Client createApiClient(ApiTimeouts _) => BrowserClient();

TriageServiceFailure? platformTransportFailure(Exception _) => null;

import '../../models/service_configuration.dart';

abstract final class ApiEndpoints {
  static Uri chatCompletions(String baseUrl) {
    final (base, _) = ServiceConfigurationValidation.parseBaseUrl(baseUrl);
    if (base == null) throw const FormatException('Invalid service base URL');
    return base.replace(path: '${base.path}/api/chat/completions');
  }
}

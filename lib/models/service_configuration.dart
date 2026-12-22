enum ServiceUrlIssue { required, invalid, fullEndpoint }

enum ApiTokenIssue { required, invalid }

/// Immutable, validated configuration for one service destination.
final class ServiceConfiguration {
  const ServiceConfiguration._({
    required this.baseUrl,
    required this.apiToken,
    required this.modelId,
  });

  final String baseUrl;
  final String apiToken;
  final String modelId;
}

abstract final class ServiceConfigurationValidation {
  static ServiceConfiguration? prepare({
    required String baseUrl,
    required String apiToken,
    required String modelId,
  }) {
    final (url, _) = parseBaseUrl(baseUrl);
    final model = modelId.trim();
    if (url == null || tokenIssue(apiToken) != null || model.isEmpty) {
      return null;
    }
    return ServiceConfiguration._(
      baseUrl: url.toString(),
      apiToken: apiToken.trim(),
      modelId: model,
    );
  }

  static final _authority = RegExp(
    r'^[a-z][a-z0-9+.-]*://([^/?#]+)',
    caseSensitive: false,
  );
  static final _hostPort = RegExp(r'^(?:\[[^\]]+\]|[^:]+)(?::([0-9]+))?$');
  static final _spaceOrControl = RegExp(r'[\s\x00-\x1f\x7f-\x9f]');
  static final _control = RegExp(r'[\x00-\x1f\x7f-\x9f]');
  static final _invalidEscape = RegExp(r'%(?![0-9a-fA-F]{2})');
  static final _hostnameLabel = RegExp(
    r'^[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?$',
    caseSensitive: false,
  );
  static final _ipv4Shape = RegExp(r'^\d+(?:\.\d+){3}$');
  static final _trailingSlashes = RegExp(r'/+$');

  static ServiceUrlIssue? baseUrlIssue(String value) => parseBaseUrl(value).$2;

  static ApiTokenIssue? tokenIssue(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return ApiTokenIssue.required;
    if (_control.hasMatch(value) || _spaceOrControl.hasMatch(trimmed)) {
      return ApiTokenIssue.invalid;
    }
    return null;
  }

  static (Uri?, ServiceUrlIssue?) parseBaseUrl(String value) {
    final trimmed = value.trim();
    const invalid = (null, ServiceUrlIssue.invalid);
    if (trimmed.isEmpty) return (null, ServiceUrlIssue.required);

    final authority = _authority.firstMatch(trimmed)?.group(1);
    if (authority == null ||
        authority.contains('@') ||
        trimmed.contains(r'\') ||
        _spaceOrControl.hasMatch(trimmed) ||
        _invalidEscape.hasMatch(trimmed)) {
      return invalid;
    }
    final hostPort = _hostPort.firstMatch(authority);
    if (hostPort == null) return invalid;
    if (hostPort.group(1) case final portText?) {
      final port = int.tryParse(portText);
      if (port == null || port < 1 || port > 65535) return invalid;
    }

    final uri = Uri.tryParse(trimmed);
    if (uri == null ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.hasQuery ||
        uri.hasFragment ||
        !_validHost(uri.host)) {
      return invalid;
    }

    final path = uri.path.replaceFirst(_trailingSlashes, '');
    final endpointPath = path
        .toLowerCase()
        .replaceAll('%2f', '/')
        .replaceFirst(_trailingSlashes, '');
    if (endpointPath.endsWith('/api/chat/completions')) {
      return (null, ServiceUrlIssue.fullEndpoint);
    }
    return (uri.replace(path: path), null);
  }

  static bool _validHost(String host) {
    // Uri has already checked the bracketed IPv6 authority.
    if (host.contains(':')) return true;
    final hostname = host.endsWith('.')
        ? host.substring(0, host.length - 1)
        : host;
    if (_ipv4Shape.hasMatch(hostname)) {
      try {
        Uri.parseIPv4Address(hostname);
        return true;
      } on FormatException {
        return false;
      }
    }
    return hostname.length <= 253 &&
        hostname.split('.').every(_hostnameLabel.hasMatch);
  }
}

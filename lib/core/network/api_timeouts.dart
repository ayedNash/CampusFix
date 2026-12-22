final class ApiTimeouts {
  const ApiTimeouts({
    this.connection = const Duration(seconds: 10),
    this.request = const Duration(seconds: 90),
  });

  final Duration connection;
  final Duration request;
}

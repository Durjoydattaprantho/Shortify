class RedirectCheckResult {
  const RedirectCheckResult({
    required this.isWorking,
    this.statusCode,
    this.location,
    this.error,
  });

  final bool isWorking;
  final int? statusCode;
  final String? location;
  final String? error;
}

/// Web fallback: public shortener APIs without wildcard CORS cannot be called
/// directly from browser JS; native platforms use dart:io.
Future<String?> fetchPlainText(
  Uri uri, {
  Duration timeout = const Duration(seconds: 7),
}) async {
  return null;
}

Future<RedirectCheckResult> verifyRedirectTarget(
  Uri shortUri, {
  Duration timeout = const Duration(seconds: 6),
}) async {
  return const RedirectCheckResult(
    isWorking: false,
    error: 'Browser CORS restricts direct redirect inspection.',
  );
}

Future<bool> openUrlExternally(String url) async {
  return false;
}

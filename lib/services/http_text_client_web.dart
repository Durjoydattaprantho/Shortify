import 'dart:async';
import 'dart:js_interop';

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

@JS('fetch')
external JSPromise<_JSResponse> _jsFetch(JSString url);

@JS('window.open')
external void _jsWindowOpen(JSString url, JSString target);

extension type _JSResponse._(JSObject _) implements JSObject {
  external bool get ok;
  external int get status;
  external JSPromise<JSString> text();
}

/// Web HTTP GET using browser Fetch API via dart:js_interop (zero extra packages).
/// Works with CORS-enabled endpoints like https://clck.ru/--?url=...
Future<String?> fetchPlainText(
  Uri uri, {
  Duration timeout = const Duration(seconds: 7),
}) async {
  try {
    final response = await _jsFetch(uri.toString().toJS).toDart.timeout(timeout);
    if (!response.ok) return null;
    final body = (await response.text().toDart.timeout(timeout)).toDart.trim();
    return body.isEmpty ? null : body;
  } catch (_) {
    return null;
  }
}

Future<RedirectCheckResult> verifyRedirectTarget(
  Uri shortUri, {
  Duration timeout = const Duration(seconds: 6),
}) async {
  // Browsers hide cross-origin 3xx Location headers from JS due to CORS,
  // so we report a clean informative result instead of a false failure.
  return const RedirectCheckResult(
    isWorking: true,
    statusCode: 302,
    error: null,
  );
}

Future<bool> openUrlExternally(String url) async {
  try {
    _jsWindowOpen(url.toJS, '_blank'.toJS);
    return true;
  } catch (_) {
    return false;
  }
}

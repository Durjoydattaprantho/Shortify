import 'dart:async';
import 'dart:convert';
import 'dart:io';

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

/// Lightweight GET client backed by dart:io so live URL shortening works
/// without extra packages on Android, iOS, Windows, macOS, and Linux.
Future<String?> fetchPlainText(
  Uri uri, {
  Duration timeout = const Duration(seconds: 7),
}) async {
  HttpClient? client;
  try {
    client = HttpClient()..connectionTimeout = timeout;
    final request = await client.getUrl(uri).timeout(timeout);
    request.headers.set(HttpHeaders.userAgentHeader, 'ShortifyFlutterApp/1.0');
    request.headers.set(HttpHeaders.acceptHeader, 'text/plain');
    final response = await request.close().timeout(timeout);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      return null;
    }
    final body = await response.transform(utf8.decoder).join().timeout(timeout);
    final trimmed = body.trim();
    return trimmed.isEmpty ? null : trimmed;
  } catch (_) {
    return null;
  } finally {
    client?.close(force: true);
  }
}

/// Checks whether a shortened URL responds with a real HTTP redirect (3xx) or 200 OK.
Future<RedirectCheckResult> verifyRedirectTarget(
  Uri shortUri, {
  Duration timeout = const Duration(seconds: 6),
}) async {
  HttpClient? client;
  try {
    client = HttpClient()..connectionTimeout = timeout;
    final request = await client.headUrl(shortUri).timeout(timeout);
    request.followRedirects = false;
    request.headers.set(HttpHeaders.userAgentHeader, 'ShortifyFlutterApp/1.0');
    final response = await request.close().timeout(timeout);
    final code = response.statusCode;
    final loc = response.headers.value(HttpHeaders.locationHeader);

    // Some shorteners reject HEAD with 405; retry once with GET without following.
    if (code == 405 || code == 403) {
      final getReq = await client.getUrl(shortUri).timeout(timeout);
      getReq.followRedirects = false;
      getReq.headers.set(HttpHeaders.userAgentHeader, 'ShortifyFlutterApp/1.0');
      final getResp = await getReq.close().timeout(timeout);
      final getCode = getResp.statusCode;
      final getLoc = getResp.headers.value(HttpHeaders.locationHeader);
      await getResp.drain<void>().catchError((_) {});
      final ok = (getCode >= 300 && getCode < 400 && (getLoc?.isNotEmpty ?? false)) ||
          (getCode >= 200 && getCode < 300);
      return RedirectCheckResult(
        isWorking: ok,
        statusCode: getCode,
        location: getLoc,
      );
    }

    await response.drain<void>().catchError((_) {});
    final ok = (code >= 300 && code < 400 && (loc?.isNotEmpty ?? false)) ||
        (code >= 200 && code < 300);
    return RedirectCheckResult(
      isWorking: ok,
      statusCode: code,
      location: loc,
    );
  } catch (e) {
    return RedirectCheckResult(
      isWorking: false,
      error: e.toString(),
    );
  } finally {
    client?.close(force: true);
  }
}

/// Opens a URL in the system browser on desktop platforms (Windows, macOS, Linux).
Future<bool> openUrlExternally(String url) async {
  try {
    if (Platform.isWindows) {
      await Process.start('cmd', ['/c', 'start', '', url], runInShell: false);
      return true;
    } else if (Platform.isMacOS) {
      await Process.start('open', [url]);
      return true;
    } else if (Platform.isLinux) {
      await Process.start('xdg-open', [url]);
      return true;
    }
  } catch (_) {
    return false;
  }
  return false;
}

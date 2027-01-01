import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:url_launcher/url_launcher.dart';
import 'github_browser.dart';
import 'github_oauth.dart';

/// The installed Windows URL handler forwards the callback to the originating
/// process using a short-lived, state-specific loopback listener. PKCE and
/// OAuth state are still verified by BrowserAuth before exchanging the code.
class WindowsAuthCallback {
  static final _nonce = RegExp(r'^[A-Za-z0-9_-]{43}$');
  static File _portFile(String state) {
    final root = Platform.environment['LOCALAPPDATA'];
    if (root == null || !_nonce.hasMatch(state)) {
      throw const GithubAuthException('Invalid Windows sign-in state.');
    }
    return File('$root/Copilot/Auth/$state.port');
  }
  static String? _state(Uri uri) {
    final states = uri.queryParametersAll['state'];
    if (states == null || states.length != 1 || !_nonce.hasMatch(states.single)) return null;
    return states.single;
  }
  static bool _valid(Uri uri) => uri.scheme == callbackScheme &&
    uri.authority == 'signin' && uri.path == '/callback' && !uri.hasFragment && _state(uri) != null;

  final _result = Completer<Uri>();
  WindowsAuthCallback() {
    unawaited(_result.future.then<void>((_) {}, onError: (Object _, StackTrace __) {}));
  }
  bool _cancelled = false;

  Future<Uri> open(Uri authorize) async {
    final state = _state(authorize);
    if (state == null) throw const GithubAuthException('Invalid sign-in state.');
    final file = _portFile(state);
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    // Attach error handling before opening the browser, including cancellation.
    final result = _result.future.timeout(const Duration(minutes: 5));
    unawaited(result.then<void>((_) {}, onError: (Object _, StackTrace __) {}));
    try {
      await file.parent.create(recursive: true);
      await file.writeAsString('${server.port}', flush: true);
      server.listen((request) async {
        var success = false;
        try {
          if (request.method == 'POST' && request.uri.path == '/callback' &&
              request.contentLength > 0 && request.contentLength <= 8192) {
            final body = await utf8.decoder.bind(request).join().timeout(const Duration(seconds: 5));
            final uri = Uri.tryParse(body);
            if (uri != null && _valid(uri) && _state(uri) == state && !_result.isCompleted) {
              _result.complete(uri);
              success = true;
            }
          }
        } catch (_) {}
        request.response.statusCode = success ? 200 : 400;
        await request.response.close();
      });
      if (_cancelled || !await launchUrl(authorize, mode: LaunchMode.externalApplication)) {
        throw const GithubAuthException('Could not open GitHub.');
      }
      return await result;
    } finally {
      if (!_result.isCompleted) _result.completeError(const GithubAuthException('Sign-in ended.'));
      await server.close(force: false);
      try { await file.delete(); } catch (_) {}
    }
  }

  void cancel() {
    _cancelled = true;
    if (!_result.isCompleted) _result.completeError(const GithubAuthException('Sign-in cancelled.'));
  }

  /// Called in the short-lived process started by Windows for the URL scheme.
  static Future<void> forward(String argument) async {
    final uri = Uri.tryParse(argument);
    if (uri == null || !_valid(uri)) return;
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 3);
    try {
      final port = int.tryParse(await _portFile(_state(uri)!).readAsString());
      if (port == null || port < 1 || port > 65535) return;
      final request = await client.postUrl(Uri.http('127.0.0.1:$port', '/callback'));
      final bytes = utf8.encode(argument);
      request.contentLength = bytes.length;
      request.add(bytes);
      final response = await request.close().timeout(const Duration(seconds: 5));
      await response.drain<void>();
    } catch (_) {
      // Expired or already-completed callbacks must not open another app window.
    } finally { client.close(force: true); }
  }
}

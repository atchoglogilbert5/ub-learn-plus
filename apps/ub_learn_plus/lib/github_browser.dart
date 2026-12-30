import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'github_oauth.dart';

const authOrigin = String.fromEnvironment('UB_AUTH_ORIGIN');
const callbackScheme = 'com.ub.ublearnplus';

String _encode(List<int> data) => base64Url.encode(data).replaceAll('=', '');
String _nonce() {
  final random = Random.secure();
  return _encode(List.generate(32, (_) => random.nextInt(256)));
}

class BrowserAuth {
  BrowserAuth(this.client, {String origin = authOrigin})
    : base = Uri.parse(origin) {
    if (base.scheme != 'https' ||
        base.host.isEmpty ||
        base.userInfo.isNotEmpty ||
        base.hasQuery ||
        base.hasFragment ||
        !['', '/'].contains(base.path)) {
      throw const GithubAuthException('Invalid GitHub connection settings.');
    }
  }
  final http.Client client;
  final Uri base;
  final _state = _nonce(), _verifier = _nonce();
  bool _used = false;

  Uri get authorize => Uri.https('github.com', '/login/oauth/authorize', {
    'client_id': buildGithubClientId,
    'redirect_uri': base.resolve('/callback').toString(),
    'state': _state,
    'code_challenge': _encode(sha256.convert(ascii.encode(_verifier)).bytes),
    'code_challenge_method': 'S256',
  });

  Future<GithubOAuthSession> complete(Uri callback) async {
    final params = callback.queryParametersAll;
    if (_used ||
        callback.scheme != callbackScheme ||
        callback.authority != 'signin' ||
        callback.path != '/callback' ||
        callback.hasFragment ||
        params['state']?.length != 1 ||
        params['state']!.single != _state ||
        params.containsKey('error') ||
        params['code']?.length != 1 ||
        params['code']!.single.isEmpty) {
      throw const GithubAuthException(
        'GitHub sign-in was cancelled or expired.',
      );
    }
    _used = true;
    return _send({'code': params['code']!.single, 'code_verifier': _verifier});
  }

  Future<GithubOAuthSession> refresh(GithubOAuthSession session) {
    if (!session.browser ||
        session.clientId != buildGithubClientId ||
        session.refreshToken == null) {
      throw const GithubAuthException('Sign in to GitHub again.');
    }
    return _send({'refresh_token': session.refreshToken!});
  }

  Future<GithubOAuthSession> _send(Map<String, String> body) async {
    final request = http.Request('POST', base.resolve('/token'))
      ..followRedirects = false
      ..headers['Content-Type'] = 'application/json'
      ..body = jsonEncode({...body, 'client_id': buildGithubClientId});
    final response = await client
        .send(request)
        .then(http.Response.fromStream)
        .timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) {
      throw const GithubAuthException(
        'GitHub connection failed. Sign in again.',
      );
    }
    return GithubDeviceAuth(client).parseSession(
      buildGithubClientId,
      jsonDecode(response.body) as OAuthJson,
      browser: true,
    );
  }
}

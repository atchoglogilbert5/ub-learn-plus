import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

// The GitHub App client ID is public, not a credential. CI may override it.
const _configuredClientId = String.fromEnvironment('UB_GITHUB_CLIENT_ID');
const buildGithubClientId = _configuredClientId == ''
    ? 'Iv23lixAaatDqGAH8MYj' : _configuredClientId;
const githubVerificationUrl = 'https://github.com/login/device';
typedef OAuthJson = Map<String, dynamic>;

class GithubAuthException implements Exception {
  const GithubAuthException(this.message);
  final String message;
  @override
  String toString() => message;
}

class GithubDeviceGrant {
  const GithubDeviceGrant({required this.deviceCode, required this.userCode,
    required this.interval, required this.expiresAt});
  final String deviceCode, userCode;
  final Duration interval;
  final DateTime expiresAt;
}

class GithubOAuthSession {
  const GithubOAuthSession({required this.clientId, required this.accessToken,
    this.browser = false, this.refreshToken, this.expiresAt});
  final bool browser;
  final String clientId, accessToken;
  final String? refreshToken;
  final DateTime? expiresAt;

  bool get needsRefresh => expiresAt != null &&
      !DateTime.now().add(const Duration(minutes: 1)).isBefore(expiresAt!);
  OAuthJson toJson() => {
    'browser': browser, 'clientId': clientId, 'accessToken': accessToken,
    'refreshToken': refreshToken, 'expiresAt': expiresAt?.millisecondsSinceEpoch,
  };
  factory GithubOAuthSession.fromJson(OAuthJson data) => GithubOAuthSession(
    browser: data['browser'] == true, clientId: data['clientId'] as String, accessToken: data['accessToken'] as String,
    refreshToken: data['refreshToken'] as String?,
    expiresAt: data['expiresAt'] == null ? null : DateTime.fromMillisecondsSinceEpoch(data['expiresAt'] as int),
  );
}

/// OAuth device authorization for a GitHub App. No client secret, manual
/// personal token, or broad OAuth scopes are needed. Install the GitHub App
/// only on the dedicated Learn Plus progress repository.
class GithubDeviceAuth {
  GithubDeviceAuth(this.client, {Future<void> Function(Duration)? delay})
    : _delay = delay ?? Future<void>.delayed;
  final http.Client client;
  final Future<void> Function(Duration) _delay;

  Future<OAuthJson> _post(String path, Map<String, String> fields) async {
    final request = http.Request('POST', Uri.https('github.com', path))
      ..followRedirects = false
      ..headers['Accept'] = 'application/json'
      ..bodyFields = fields;
    final response = await http.Response.fromStream(
      await client.send(request).timeout(const Duration(seconds: 25)))
      .timeout(const Duration(seconds: 25));
    final Object? decoded;
    try {
      decoded = jsonDecode(utf8.decode(response.bodyBytes));
    } catch (_) {
      throw const GithubAuthException('GitHub returned an unexpected response. Try again.');
    }
    if (decoded is! OAuthJson) {
      throw const GithubAuthException('GitHub returned an unexpected response. Try again.');
    }
    if (decoded['error'] is String || (response.statusCode >= 200 && response.statusCode < 300)) return decoded;
    throw GithubAuthException('GitHub authorization request failed (${response.statusCode}).');
  }

  GithubAuthException _error(Object? code) => GithubAuthException(switch (code) {
    'device_flow_disabled' => 'Enable Device Flow in your Learn Plus GitHub App settings.',
    'incorrect_client_credentials' || 'invalid_client' || 'client_id_not_found' => 'Check the Learn Plus GitHub App client ID.',
    'access_denied' => 'GitHub authorization was declined.',
    'expired_token' || 'expired_device_code' => 'Your sign-in code expired. Sign in again.',
    'bad_refresh_token' || 'invalid_grant' => 'Your GitHub session expired. Sign in again.',
    _ => 'GitHub authorization failed. Check the app registration and try again.',
  });

  Future<GithubDeviceGrant> begin(String clientId) async {
    if (clientId.trim().isEmpty) throw const GithubAuthException('GitHub sign-in is not configured in this build.');
    final result = await _post('/login/device/code', {'client_id': clientId, 'scope': 'offline_access'});
    if (result.containsKey('error')) throw _error(result['error']);
    final expires = result['expires_in'], interval = result['interval'];
    if (result['device_code'] is! String || result['user_code'] is! String ||
        expires is! int || interval is! int || expires <= 0 || interval <= 0) {
      throw const GithubAuthException('GitHub returned an invalid sign-in code.');
    }
    return GithubDeviceGrant(deviceCode: result['device_code'] as String,
      userCode: result['user_code'] as String, interval: Duration(seconds: interval),
      expiresAt: DateTime.now().add(Duration(seconds: expires)));
  }

  GithubOAuthSession parseSession(String clientId, OAuthJson result, {bool browser = false}) {
    final token = result['access_token'], refresh = result['refresh_token'], expires = result['expires_in'];
    if (token is! String || !token.startsWith('ghu_') || token.isEmpty) {
      throw const GithubAuthException('Use a GitHub App client ID, not a legacy OAuth App or personal token.');
    }
    return GithubOAuthSession(browser: browser, clientId: clientId, accessToken: token,
      refreshToken: refresh is String ? refresh : null,
      expiresAt: expires is int && expires > 0
        ? DateTime.now().add(Duration(seconds: expires)) : null);
  }

  Future<GithubOAuthSession> poll(String clientId, GithubDeviceGrant grant,
      {required bool Function() cancelled}) async {
    var delay = grant.interval;
    while (!cancelled() && DateTime.now().isBefore(grant.expiresAt)) {
      await _delay(delay);
      if (cancelled() || !DateTime.now().isBefore(grant.expiresAt)) break;
      OAuthJson result;
      try {
        result = await _post('/login/oauth/access_token', {
          'client_id': clientId,
          'device_code': grant.deviceCode,
          'grant_type': 'urn:ietf:params:oauth:grant-type:device_code',
        });
      } on TimeoutException {
        continue;
      } on http.ClientException {
        if (cancelled()) break;
        continue;
      }
      switch (result['error']) {
        case null: return parseSession(clientId, result);
        case 'authorization_pending': continue;
        case 'slow_down': delay += const Duration(seconds: 5); continue;
        default: throw _error(result['error']);
      }
    }
    throw GithubAuthException(cancelled() ? 'Sign-in cancelled.' : 'Your sign-in code expired. Sign in again.');
  }

  /// A token originally obtained via device flow can be renewed without a secret.
  Future<GithubOAuthSession> refresh(GithubOAuthSession session) async {
    final refreshToken = session.refreshToken;
    if (refreshToken == null) throw const GithubAuthException('Your GitHub session expired. Sign in again.');
    final result = await _post('/login/oauth/access_token', {
      'client_id': session.clientId, 'grant_type': 'refresh_token', 'refresh_token': refreshToken,
    });
    if (result.containsKey('error')) throw _error(result['error']);
    return parseSession(session.clientId, result);
  }
}

import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ub_learn_plus/github_oauth.dart';

void main() {
  test('device authorization polls GitHub and refreshes without a client secret', () async {
    var polls = 0;
    final delays = <Duration>[];
    final client = MockClient((req) async {
      expect(req.url.host, 'github.com');
      expect(req.method, 'POST');
      final form = req.bodyFields;
      expect(form['client_id'], 'Iv1.example');
      expect(form.containsKey('client_secret'), isFalse);
      if (req.url.path == '/login/device/code') {
        return http.Response(jsonEncode({'device_code': 'device', 'user_code': 'ABCD-EFGH', 'expires_in': 900, 'interval': 5}), 200);
      }
      if (form['grant_type'] == 'refresh_token') {
        expect(form['refresh_token'], 'ghr_test');
        return http.Response(jsonEncode({'access_token': 'ghu_renewed', 'refresh_token': 'ghr_renewed', 'expires_in': 28800}), 200);
      }
      expect(form['device_code'], 'device');
      polls++;
      final result = switch (polls) {
        1 => {'error': 'authorization_pending'},
        2 => {'error': 'slow_down'},
        _ => {'access_token': 'ghu_test', 'refresh_token': 'ghr_test', 'expires_in': 28800},
      };
      return http.Response(jsonEncode(result), 200);
    });
    final auth = GithubDeviceAuth(client, delay: (d) async { delays.add(d); });
    final grant = await auth.begin('Iv1.example');
    expect(grant.userCode, 'ABCD-EFGH');
    final session = await auth.poll('Iv1.example', grant, cancelled: () => false);
    expect(session.accessToken, 'ghu_test');
    expect(delays.map((d) => d.inSeconds), [5, 5, 10]);
    final restored = GithubOAuthSession.fromJson(session.toJson());
    expect(restored.refreshToken, 'ghr_test');
    expect((await auth.refresh(restored)).accessToken, 'ghu_renewed');
  });

  test('unconfigured sign-in cannot request an authorization code', () async {
    final auth = GithubDeviceAuth(MockClient((_) async => throw StateError('Unexpected request')));
    await expectLater(auth.begin(''), throwsA(isA<GithubAuthException>()));
  });

  test('cancelled sign-in does not poll', () async {
    final auth = GithubDeviceAuth(MockClient((_) async => throw StateError('Unexpected request')));
    final grant = GithubDeviceGrant(deviceCode: 'test', userCode: 'ABCD-EFGH',
      interval: const Duration(seconds: 5), expiresAt: DateTime.now().add(const Duration(minutes: 5)));
    await expectLater(auth.poll('Iv1.example', grant, cancelled: () => true),
      throwsA(isA<GithubAuthException>()));
  });
}

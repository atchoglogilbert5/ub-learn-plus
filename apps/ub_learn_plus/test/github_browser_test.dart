import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ub_learn_plus/github_browser.dart';
import 'package:ub_learn_plus/github_oauth.dart';

void main() {
  test(
    'check state, exchange once with PKCE and refresh the saved session',
    () async {
      const origin = 'https://auth.example.org';
      late BrowserAuth flow;
      int calls = 0;
      flow = BrowserAuth(
        MockClient((request) async {
          calls++;
          expect(request.url.toString(), '$origin/token');
          final data = jsonDecode(request.body);
          if (calls == 1) {
            final digest = sha256.convert(
              ascii.encode(data['code_verifier'] as String),
            );
            expect(
              base64Url.encode(digest.bytes).replaceAll('=', ''),
              flow.authorize.queryParameters['code_challenge'],
            );
          } else {
            expect(data['refresh_token'], 'ghr_fixture');
          }
          return http.Response(
            '{"access_token":"ghu_fixture","refresh_token":"ghr_fixture"}',
            200,
          );
        }),
        origin: origin,
      );
      final state = flow.authorize.queryParameters['state'];
      final callback = Uri.parse(
        '$callbackScheme://signin/callback?code=abc&state=$state',
      );
      await expectLater(
        flow.complete(callback.replace(query: 'state=wrong&code=abc')),
        throwsA(isA<GithubAuthException>()),
      );
      expect(calls, 0);
      final session = await flow.complete(callback);
      await expectLater(
        flow.complete(callback),
        throwsA(isA<GithubAuthException>()),
      );
      await flow.refresh(GithubOAuthSession.fromJson(session.toJson()));
      expect(calls, 2);
    },
  );
}

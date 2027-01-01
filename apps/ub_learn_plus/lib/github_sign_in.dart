import 'github_browser.dart';
import 'windows_auth.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'package:ub_ui/ub_ui.dart';
import 'github_oauth.dart';
import 'github_ui.dart';
import 'look.dart';

/// The user authorizes on github.com, never enters credentials in Learn Plus.
class GithubSignInDialog extends StatefulWidget {
  const GithubSignInDialog({super.key});
  @override
  State<GithubSignInDialog> createState() => _GithubSignInDialogState();
}

class _GithubSignInDialogState extends State<GithubSignInDialog> {
  final _client = http.Client();
  GithubDeviceGrant? _grant;
  WindowsAuthCallback? _windows;
  String? _error;
  bool _cancelled = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_authorize());
    });
  }

  Future<void> _authorize() async {
    try {
      if (authOrigin.isNotEmpty && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.windows)) {
        final browser = BrowserAuth(_client);
        final result = defaultTargetPlatform == TargetPlatform.windows
          ? (await (_windows = WindowsAuthCallback()).open(browser.authorize)).toString()
          : await FlutterWebAuth2.authenticate(
          url: browser.authorize.toString(),
          callbackUrlScheme: callbackScheme,
        );
        if (!mounted || _cancelled) return;
        final session = await browser.complete(Uri.parse(result));
        if (mounted && !_cancelled) Navigator.of(context).pop(session);
        return;
      }
      final auth = GithubDeviceAuth(_client);
      final grant = await auth.begin(buildGithubClientId);
      if (!mounted || _cancelled) return;
      setState(() => _grant = grant);
      final session = await auth.poll(
        buildGithubClientId,
        grant,
        cancelled: () => _cancelled,
      );
      if (mounted && !_cancelled) Navigator.of(context).pop(session);
    } catch (error) {
      if (mounted && !_cancelled)
        setState(
          () => _error = error is GithubAuthException
              ? error.message
              : 'GitHub sign-in unavailable. Try again.',
        );
    }
  }

  Future<void> _openGithub() async {
    final grant = _grant;
    if (grant == null) return;
    await Clipboard.setData(ClipboardData(text: grant.userCode));
    try {
      if (await launchUrl(
        Uri.parse(githubVerificationUrl),
        mode: LaunchMode.externalApplication,
      ))
        return;
    } catch (_) {}
    if (mounted)
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        const SnackBar(
          content: Text(
            'Code copied. Open github.com/login/device in your browser.',
          ),
        ),
      );
  }

  @override
  void dispose() {
    _cancelled = true;
    _windows?.cancel();
    _client.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_error case final error?) {
      return GithubPopup(title: 'Sign-in did not work', text: error);
    }
    if (_grant case final grant?) {
      final look = Look(context);
      return GithubPopup(
        title: 'Enter this code on GitHub',
        text: 'The button copies the code and opens GitHub. Paste it there and authorize the existing Learn Plus GitHub App for Copilot.',
        action: 'Copy code and open GitHub',
        onAction: _openGithub,
        close: 'Cancel',
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: look.selected,
              border: Border.all(color: look.line),
              borderRadius: BorderRadius.circular(8),
            ),
            child: SelectableText(
              grant.userCode,
              style: TextStyle(color: look.ink, fontFamily: codeFont, fontSize: 24, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 12),
          Text('Waiting for GitHub…', textAlign: TextAlign.center,
            style: TextStyle(color: look.muted, fontSize: 13)),
          const SizedBox(height: 16),
        ],
      );
    }
    return const GithubPopup(
      title: 'Opening GitHub…',
      text: 'Sign in there, then you come back to the app.',
      close: 'Cancel',
      children: [Center(child: Padding(padding: EdgeInsets.only(bottom: 16), child: CircularProgressIndicator()))],
    );
  }
}

import 'github_browser.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'github_oauth.dart';

/// The user authorizes on github.com, never enters credentials in Learn Plus.
class GithubSignInDialog extends StatefulWidget {
  const GithubSignInDialog({super.key});
  @override
  State<GithubSignInDialog> createState() => _GithubSignInDialogState();
}

class _GithubSignInDialogState extends State<GithubSignInDialog> {
  final _client = http.Client();
  GithubDeviceGrant? _grant;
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
      if (authOrigin.isNotEmpty) {
        final browser = BrowserAuth(_client);
        final result = await FlutterWebAuth2.authenticate(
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
    _client.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Sign in with GitHub'),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_error case final error?)
          Text(error)
        else if (_grant case final grant?) ...[
          const Text(
            'Open GitHub, enter this one-time code and authorize Learn Plus.',
          ),
          const SizedBox(height: 16),
          Center(
            child: SelectableText(
              grant.userCode,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          const SizedBox(height: 12),
          const Text('Waiting for GitHub authorization…'),
        ] else
          const Center(child: CircularProgressIndicator()),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Cancel'),
      ),
      if (_grant != null && _error == null)
        FilledButton(onPressed: _openGithub, child: const Text('Open GitHub')),
    ],
  );
}

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'ai_engine.dart';
import 'ai_usage.dart';
import 'look.dart';

/// The limits of both services. The sidebar and the buttons share them.
class AiStatus {
  static final limits = ValueNotifier<AiLimits>((openai: null, claude: null));
  /// Null until it is known.
  static final openai = ValueNotifier<bool?>(null);
  static Future<void> refresh() async => limits.value = await AiUsage.read();
  static Future<void> check() async => openai.value = await AiEngine.openAiConnected();
}

String _ago(DateTime at) => switch (DateTime.now().difference(at)) {
  final age when age.inMinutes < 2 => 'now', final age when age.inHours < 1 => '${age.inMinutes} min ago', final age when age.inDays < 1 => '${age.inHours} h ago', final age => '${age.inDays} d ago' };

/// At the bottom left: how much of the 5-hour and the weekly limits is used.
class AiUsagePanel extends StatefulWidget {
  const AiUsagePanel({super.key});
  @override
  State<AiUsagePanel> createState() => _AiUsagePanelState();
}

class _AiUsagePanelState extends State<AiUsagePanel> {
  late final Timer _timer;
  bool _refreshing = false;
  Future<void> _refresh({bool manual = false}) async {
    if (_refreshing) return;
    setState(() => _refreshing = true);
    try {
      await AiStatus.refresh();
    } catch (_) {
      if (mounted && manual) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(const SnackBar(content: Text('Could not refresh AI usage. Try again.')));
      }
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
  }
  @override
  void initState() {
    super.initState();
    unawaited(_refresh());
    _timer = Timer.periodic(const Duration(minutes: 2), (_) => unawaited(_refresh()));
  }
  @override
  void dispose() { _timer.cancel(); super.dispose(); }
  @override
  Widget build(BuildContext context) => ValueListenableBuilder(valueListenable: AiStatus.limits, builder: (context, limits, _) {
    final look = Look(context), muted = TextStyle(color: look.muted, fontSize: 11);
    Widget limit(String name, Limit? one) => Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      FittedBox(fit: BoxFit.scaleDown, child: Row(mainAxisSize: MainAxisSize.min, children: [Text(name, style: muted), const SizedBox(width: 6), Text(one == null ? '–' : '${one.percent} %', style: TextStyle(color: one == null ? look.muted : one.percent >= 90 ? look.danger : look.ink, fontSize: 11))])),
      const SizedBox(height: 2),
      LinearProgressIndicator(value: (one?.percent ?? 0).clamp(0, 100) / 100, minHeight: 3, backgroundColor: look.line, color: (one?.percent ?? 0) >= 90 ? look.danger : look.accent),
    ]));
    Widget plan(String name, PlanUse? use) => Tooltip(
      message: use == null ? 'No $name limits found on this computer'
        : [if (use.hours?.resets case final at?) '5 h resets ${TimeOfDay.fromDateTime(at).format(context)}', if (use.week?.resets case final at?) 'week resets ${at.day}.${at.month}.', 'seen ${_ago(use.at)}'].join(' · '),
      child: Padding(key: ValueKey('ai-usage-$name'), padding: const EdgeInsets.only(top: 7), child: Row(children: [
        SizedBox(width: 50, child: Text(name, style: TextStyle(color: look.ink, fontSize: 12))), limit('5 h', use?.hours), const SizedBox(width: 12), limit('Week', use?.week)])));
    return Padding(key: const ValueKey('ai-usage'), padding: const EdgeInsets.fromLTRB(12, 1, 6, 9),
      child: Row(children: [
        Expanded(child: Column(mainAxisSize: MainAxisSize.min, children: [plan('OpenAI', limits.openai), plan('Claude', limits.claude)])),
        IconButton(
          key: const ValueKey('refresh-ai-usage'),
          tooltip: 'Refresh AI usage',
          constraints: const BoxConstraints.tightFor(width: 28, height: 32),
          padding: EdgeInsets.zero,
          onPressed: _refreshing ? null : () => _refresh(manual: true),
          icon: _refreshing
              ? SizedBox.square(dimension: 14, child: CircularProgressIndicator(strokeWidth: 1.5, color: look.accent))
              : Icon(Icons.refresh, size: 17, color: look.muted),
        ),
      ]));
  });
}

/// At the bottom right: connects OpenAI and shows Claude.
class AiButtons extends StatefulWidget {
  const AiButtons({super.key});
  @override
  State<AiButtons> createState() => _AiButtonsState();
}

class _AiButtonsState extends State<AiButtons> {
  bool _waiting = false;
  @override
  void initState() { super.initState(); unawaited(AiStatus.check()); }
  Future<void> _openAi() async {
    final connected = AiStatus.openai.value ?? false;
    final go = await showDialog<bool>(context: context, builder: (context) => AlertDialog(title: const Text('OpenAI'),
      content: SizedBox(width: 380, child: Text(connected ? 'Connected through Codex. The four buttons below a red concept use your ChatGPT plan. Near the limit they use the local Ollama model.'
        : 'Codex opens your browser, and you sign in to ChatGPT there. Your sign-in stays with Codex; Copilot never sees it. Codex must be installed.')),
      actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Close')),
        TextButton(onPressed: () => Navigator.pop(context, true), child: Text(connected ? 'Sign in again' : 'Sign in with ChatGPT'))]));
    if (go != true || !mounted) return;
    setState(() => _waiting = true);
    final done = await AiEngine.connectOpenAi();
    await AiStatus.check();
    if (!mounted) return;
    setState(() => _waiting = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(done ? 'OpenAI connected' : 'OpenAI was not connected. Is Codex installed?')));
  }
  Future<void> _claude() async {
    final go = await showDialog<bool>(context: context, builder: (context) => AlertDialog(title: const Text('Claude'),
      content: const SizedBox(width: 380, child: Text('Copilot shows the Claude limits that the Claude app stores on this computer. Anthropic does not allow other apps to sign in with a Claude plan, so Copilot cannot write with Claude.')),
      actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Close')), TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Open Claude'))]));
    if (go == true) await launchUrl(Uri.parse('https://claude.ai'), mode: LaunchMode.externalApplication);
  }
  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: Listenable.merge([AiStatus.openai, AiStatus.limits]), builder: (context, _) {
    final look = Look(context);
    Widget button(String name, bool on, String tip, VoidCallback? open) => Tooltip(message: tip, child: InkWell(key: ValueKey('connect-$name'), onTap: open, child: Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: Row(children: [
      Container(width: 8, height: 8, decoration: BoxDecoration(shape: BoxShape.circle, color: on ? look.done : null, border: on ? null : Border.all(color: look.muted))),
      const SizedBox(width: 6), Text(name, style: TextStyle(fontSize: 12, color: look.ink))]))));
    return Row(children: [
      button('OpenAI', AiStatus.openai.value ?? false, _waiting ? 'Waiting for the browser' : AiStatus.openai.value ?? false ? 'Connected' : 'Connect OpenAI', _waiting ? null : _openAi),
      button('Claude', AiStatus.limits.value.claude != null, AiStatus.limits.value.claude != null ? 'Limits found' : 'No limits found', _claude),
    ]);
  });
}

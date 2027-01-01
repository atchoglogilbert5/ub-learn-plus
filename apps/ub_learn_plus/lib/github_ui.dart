import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'github_progress.dart';
import 'look.dart';

const _mark = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 16 16"><path d="M8 0C3.58 0 0 3.58 0 8c0 3.54 2.29 6.53 5.47 7.59.4.07.55-.17.55-.38 0-.19-.01-.82-.01-1.49-2.01.37-2.53-.49-2.69-.94-.09-.23-.48-.94-.82-1.13-.28-.15-.68-.52-.01-.53.63-.01 1.08.58 1.23.82.72 1.21 1.87.87 2.33.66.07-.52.28-.87.51-1.07-1.78-.2-3.64-.89-3.64-3.95 0-.87.31-1.59.82-2.15-.08-.2-.36-1.02.08-2.12 0 0 .67-.21 2.2.82.64-.18 1.32-.27 2-.27s1.36.09 2 .27c1.53-1.04 2.2-.82 2.2-.82.44 1.1.16 1.92.08 2.12.51.56.82 1.27.82 2.15 0 3.07-1.87 3.75-3.65 3.95.29.25.54.73.54 1.48 0 1.07-.01 1.93-.01 2.2 0 .21.15.46.55.38A8.01 8.01 0 0 0 16 8c0-4.42-3.58-8-8-8z"/></svg>';

/// The GitHub logo in black or white. Nothing may be drawn on top of it (GitHub logo policy).
class GithubMark extends StatelessWidget {
  final double size;
  const GithubMark({super.key, this.size = 26});
  @override
  Widget build(BuildContext context) => SvgPicture.string(_mark, width: size, height: size, excludeFromSemantics: true,
    colorFilter: ColorFilter.mode(Look(context).dark ? Colors.white : Colors.black, BlendMode.srcIn));
}

(IconData, Color, String) _badge(SyncState state, Look look) => switch (state) {
  SyncState.signedOut => (Icons.add_circle_outline, look.muted, 'not signed in'),
  SyncState.syncing => (Icons.sync, look.accent, 'syncing'),
  SyncState.synced => (Icons.check_circle, look.done, 'synced'),
  SyncState.problem => (Icons.error, look.wrong, 'not synced'),
};

/// The button on the home page: the sync state beside the GitHub logo.
class GithubButton extends StatelessWidget {
  final VoidCallback onPressed;
  const GithubButton({super.key, required this.onPressed});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([GithubProgressSync.instance.state, coverFilling]),
    builder: (context, _) {
      final state = coverFilling.value ? SyncState.syncing : GithubProgressSync.instance.state.value;
      final (icon, color, label) = _badge(state, Look(context));
      return IconButton(
        onPressed: onPressed,
        tooltip: 'GitHub progress: $label',
        icon: Row(mainAxisSize: MainAxisSize.min, children: [
          SyncBadge(turning: state == SyncState.syncing, color: Look(context).accent, child: Icon(icon, key: ValueKey(icon), color: color, size: 18)),
          const SizedBox(width: 8),
          const GithubMark(),
        ]),
      );
    });
}

/// A ring that turns while progress is saved or loaded. It turns at least once, so that a quick sync can be seen too;
/// then the [child] with the result grows in its place.
class SyncBadge extends StatefulWidget {
  final bool turning;
  final Color color;
  final Widget child;
  const SyncBadge({super.key, required this.turning, required this.color, required this.child});
  @override
  State<SyncBadge> createState() => _SyncBadgeState();
}

class _SyncBadgeState extends State<SyncBadge> with SingleTickerProviderStateMixin {
  // It must also turn where the phone shortens other animations: standing still, it would look like a picture.
  late final _turn = AnimationController(vsync: this, duration: const Duration(milliseconds: 900), animationBehavior: AnimationBehavior.preserve);
  late bool _ring = widget.turning;
  @override
  void initState() {
    super.initState();
    if (_ring) _turn.repeat();
  }
  @override
  void didUpdateWidget(SyncBadge old) {
    super.didUpdateWidget(old);
    if (widget.turning == old.turning) return;
    if (widget.turning) {
      _ring = true;
      _turn.repeat();
    } else if ((_turn.lastElapsedDuration ?? Duration.zero) >= _turn.duration!) {
      _turn.stop();
      _ring = false;
    } else {
      _turn.forward().then((_) { if (mounted && !widget.turning) setState(() => _ring = false); });
    }
  }
  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) => SizedBox(width: 18, height: 18, child: AnimatedSwitcher(
    duration: const Duration(milliseconds: 260), switchInCurve: Curves.easeOutBack,
    transitionBuilder: (child, animation) => ScaleTransition(scale: animation, child: child),
    child: _ring ? RepaintBoundary(key: const ValueKey('ring'), child: CustomPaint(size: const Size(18, 18), painter: _RingPainter(_turn, widget.color))) : widget.child,
  ));
}

class _RingPainter extends CustomPainter {
  final Animation<double> turn;
  final Color color;
  _RingPainter(this.turn, this.color) : super(repaint: turn);
  @override
  void paint(Canvas canvas, Size size) {
    final ring = (Offset.zero & size).deflate(2), line = Paint()..style = PaintingStyle.stroke..strokeWidth = 2.4..strokeCap = StrokeCap.round;
    canvas.drawOval(ring, line..color = color.withValues(alpha: .25));
    // The arc grows and shrinks once in every turn.
    canvas.drawArc(ring, turn.value * 2 * math.pi - math.pi / 2, math.pi * (.45 + .75 * math.sin(turn.value * math.pi)), false, line..color = color);
  }
  @override
  bool shouldRepaint(_RingPainter old) => old.color != color;
}

/// The frame of the GitHub popups, in the centre of the screen.
class GithubPopup extends StatelessWidget {
  final String title;
  final String? text;
  final List<Widget> children;
  final String? action;
  final VoidCallback? onAction;
  final String close;
  final String? second;
  final VoidCallback? onSecond;
  const GithubPopup({super.key, required this.title, this.text, this.children = const [],
    this.action, this.onAction, this.close = 'Close', this.second, this.onSecond});
  @override
  Widget build(BuildContext context) {
    final look = Look(context);
    final link = TextButton.styleFrom(foregroundColor: look.accent, minimumSize: const Size(0, 48));
    return Dialog(
      backgroundColor: look.desktop && look.dark ? Colors.black : look.dark ? const Color(0xff15191e) : Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 12),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const Center(child: GithubMark(size: 44)),
            const SizedBox(height: 16),
            Text(title, textAlign: TextAlign.center, style: TextStyle(color: look.ink, fontSize: 20, fontWeight: FontWeight.w600)),
            if (text case final text?) ...[
              const SizedBox(height: 8),
              Text(text, textAlign: TextAlign.center, style: TextStyle(color: look.muted, fontSize: 14, height: 1.45)),
            ],
            const SizedBox(height: 18),
            ...children,
            if (action case final action?) StudyButton(action, onAction),
            const SizedBox(height: 4),
            if (second case final second?) TextButton(onPressed: onSecond, style: link, child: Text(second)),
            TextButton(onPressed: () => Navigator.pop(context), style: link, child: Text(close)),
          ]),
        ),
      ),
    );
  }
}

/// A highlighted remark inside a popup.
class GithubNote extends StatelessWidget {
  final String text;
  const GithubNote(this.text, {super.key});
  @override
  Widget build(BuildContext context) {
    final look = Look(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: look.wrongBackground, borderRadius: BorderRadius.circular(8)),
      child: Text(text, style: TextStyle(color: look.wrong, fontSize: 13, height: 1.4)),
    );
  }
}

/// Shows the current sync state. "Sync now" keeps it open; signing in closes it with `true`.
class SyncPopup extends StatelessWidget {
  const SyncPopup({super.key});
  @override
  Widget build(BuildContext context) {
    final sync = GithubProgressSync.instance;
    return ListenableBuilder(
      listenable: Listenable.merge([sync.state, sync.status]),
      builder: (context, _) => SyncPopupView(
        state: sync.state.value, message: sync.status.value,
        connected: sync.connected, configured: sync.configured,
        onSync: () => unawaited(sync.syncNow()),
        onSignIn: () => Navigator.pop(context, true),
      ));
  }
}

class SyncPopupView extends StatelessWidget {
  final SyncState state;
  final String message;
  final bool connected, configured;
  final VoidCallback onSync, onSignIn;
  const SyncPopupView({super.key, required this.state, required this.message, required this.connected,
    required this.configured, required this.onSync, required this.onSignIn});

  @override
  Widget build(BuildContext context) {
    final look = Look(context);
    if (!configured) {
      return const GithubPopup(title: 'Sign-in is not set up',
        text: 'This version of the app was built without GitHub sign-in.');
    }
    Widget point(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(children: [
        Icon(Icons.check, color: look.done, size: 18),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: TextStyle(color: look.ink, fontSize: 14))),
      ]));
    return switch (state) {
      SyncState.signedOut => GithubPopup(
        title: 'Save your progress',
        text: 'Sign in once and your progress is saved to your private GitHub repository.',
        action: 'Sign in with GitHub', onAction: onSignIn, close: 'Not now',
        children: [
          point('Syncs automatically'),
          point('Comes back after a reinstall'),
          point('Your password stays with GitHub'),
          const SizedBox(height: 8),
          const GithubNote('Without sign-in, progress is lost when the app closes.'),
        ]),
      SyncState.syncing => const GithubPopup(
        title: 'Syncing…', text: 'Saving your progress to GitHub.',
        children: [Center(child: Padding(padding: EdgeInsets.only(bottom: 16), child: CircularProgressIndicator()))]),
      SyncState.synced => GithubPopup(
        title: 'Progress is synced',
        text: 'Saved to GitHub. The app syncs again after changes and every two minutes.',
        action: 'Sync now', onAction: onSync),
      SyncState.problem => GithubPopup(
        title: connected ? 'Not synced yet' : 'Not connected',
        text: message,
        action: connected ? 'Try again' : 'Sign in with GitHub', onAction: connected ? onSync : onSignIn,
        second: connected ? 'Sign in again' : null, onSecond: onSignIn,
        children: const [GithubNote('Keep the app open. New progress may be lost if you close it before it syncs.')]),
    };
  }
}

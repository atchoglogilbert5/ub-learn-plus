import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'github_progress.dart';
import 'pull_covers.dart';

/// Pulling down at the top moves the whole page down like a sheet of paper. An
/// animated cover appears behind it while the progress store is synchronized.
class GithubRefresh extends StatefulWidget {
  const GithubRefresh({super.key, required this.background, required this.builder, this.afterRefresh, this.atStart = false});
  /// The colour of the page.
  final Color background;
  /// Builds the page. Its main list must use the given physics.
  final Widget Function(BuildContext context, ScrollPhysics physics) builder;
  final Future<void> Function()? afterRefresh;
  /// Whether the page also moves down by itself for the synchronization at the start of the app.
  final bool atStart;
  @override
  State<GithubRefresh> createState() => _GithubRefreshState();
}

enum _Phase { idle, pull, load, done }

class _GithubRefreshState extends State<GithubRefresh> with TickerProviderStateMixin {
  final _remaining = <PullCover>[];
  PullCover? _previous;
  late PullCover _cover;

  // Pick once per pull. Show all designs before repeating one.
  void _nextCover() {
    if (_remaining.isEmpty) {
      _remaining.addAll(PullCover.values);
      _remaining.shuffle();
      if (_remaining.last == _previous) _remaining.insert(0, _remaining.removeLast());
    }
    _cover = _remaining.removeLast();
    _previous = _cover;
  }

  // How far the page is pulled down, in pixels.
  late final _sheet = AnimationController.unbounded(vsync: this, value: 0)..addListener(_moved);
  late final Ticker _ticker = createTicker(_tick);
  late final _physics = _PullPhysics(_drag);
  final _time = ValueNotifier(0.0);
  _Phase _phase = _Phase.idle;
  bool _synced = false, _success = false, _pushedBack = false;
  // When the current phase began, in seconds of the ticker.
  double _since = 0;
  // What was shown when loading ended; from there the cover fills up.
  CoverMoment _ending = const CoverMoment();

  // The cover shows at least one full run of its animation.
  static const _shortest = CoverMoment.round, _full = .9;
  double get _open => MediaQuery.paddingOf(context).top + 126;

  @override
  void initState() {
    super.initState();
    if (widget.atStart) GithubProgressSync.instance.state.addListener(_started);
  }

  @override
  void dispose() {
    GithubProgressSync.instance.state.removeListener(_started);
    _ticker.dispose();
    _sheet.dispose();
    _time.dispose();
    super.dispose();
  }

  void _started() {
    final sync = GithubProgressSync.instance;
    if (!sync.starting || sync.state.value != SyncState.syncing) return;
    // A moment later the running synchronization can be joined.
    scheduleMicrotask(() {
      if (!mounted || _phase != _Phase.idle || !(ModalRoute.of(context)?.isCurrent ?? true)) return;
      _nextCover();
      unawaited(_refresh(atStart: true));
    });
  }

  void _moved() {
    if (_sheet.value > 0) {
      if (!_ticker.isActive) { _time.value = _since = 0; _ticker.start(); }
    } else if (_ticker.isActive) {
      _ticker.stop();
      _pushedBack = false;
      // A synchronization that still runs must end before the next one.
      if (_phase != _Phase.load || _synced) _phase = _Phase.idle;
    }
  }

  void _enter(_Phase phase) => setState(() { _phase = phase; _since = _time.value; });

  void _tick(Duration elapsed) {
    _time.value = elapsed.inMicroseconds / Duration.microsecondsPerSecond;
    final time = _time.value - _since;
    if (_pushedBack) return;
    if (_phase == _Phase.load && _synced && time >= _shortest) {
      _ending = CoverMoment.loading(time);
      _enter(_Phase.done);
    } else if (_phase == _Phase.done && time >= _full && !_sheet.isAnimating) { _close(); }
  }

  void _close() => _sheet.animateTo(0, duration: const Duration(milliseconds: 320), curve: Curves.easeInOutCubic);

  // Takes a movement of the finger. What the page does not need is left for the list.
  double _drag(ScrollMetrics list, double offset) {
    if (offset > 0) {
      if (_phase == _Phase.load || _phase == _Phase.done) return offset;
      final own = math.min(math.max(0.0, list.pixels - list.minScrollExtent), offset);
      if (own == offset) return offset;
      if (_phase == _Phase.idle) {
        _nextCover();
        _phase = _Phase.pull;
      }
      // The page follows the finger, and becomes heavy once it is far enough.
      _sheet.value = math.min(_sheet.value + (offset - own) * (_sheet.value < _open ? .75 : .25), _open + 70);
      return own;
    }
    if (_sheet.value <= 0) return offset;
    // Pushing the page up closes the cover first. The synchronization goes on.
    if (_phase == _Phase.load || _phase == _Phase.done) _pushedBack = true;
    final used = math.min(-offset, _sheet.value / .75);
    _sheet.value = math.max(0, _sheet.value - used * .75);
    return offset + used;
  }

  void _released(PointerEvent _) {
    if (_pushedBack) {
      _close();
    } else if (_phase == _Phase.pull && !_sheet.isAnimating) {
      if (_sheet.value >= _open * .8) { _refresh(); } else { _close(); }
    }
  }

  Future<void> _refresh({bool atStart = false}) async {
    _synced = _success = false;
    _enter(_Phase.load);
    _sheet.animateTo(_open, duration: Duration(milliseconds: atStart ? 420 : 220), curve: Curves.easeOut);
    final sync = GithubProgressSync.instance;
    try {
      _success = await sync.syncNow();
      if (!atStart) await widget.afterRefresh?.call();
    } finally {
      _synced = true;
    }
    if (!mounted) return;
    // At the start the page may not have moved yet when a synchronization fails at once.
    if (_sheet.value <= 0 && !_sheet.isAnimating) _phase = _Phase.idle;
    // At the start the GitHub button shows a problem.
    if (!_success && !atStart) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(
        sync.connected ? sync.status.value : 'Connect GitHub using the GitHub button on the home page.',
      )));
    }
  }

  CoverMoment _moment() {
    final time = _time.value - _since;
    if (MediaQuery.disableAnimationsOf(context) && _phase != _Phase.pull) return const CoverMoment();
    switch (_phase) {
      case _Phase.load: return CoverMoment.loading(time);
      case _Phase.done:
        final rest = Curves.easeOut.transform((time / .35).clamp(0.0, 1.0));
        return CoverMoment(from: _ending.from * (1 - rest), to: _ending.to + (1 - _ending.to) * rest, time: _ending.time + time,
          note: rest < 1 || !_success ? '' : '100%');
      case _Phase.idle || _Phase.pull:
        final part = (_sheet.value / _open).clamp(0.0, 1.0);
        return CoverMoment(to: part, note: '${(part * 100).floor()}%');
    }
  }

  @override
  Widget build(BuildContext context) {
    final page = widget.builder(context, _physics);
    final top = MediaQuery.paddingOf(context).top, dark = Theme.of(context).brightness == Brightness.dark;
    return Listener(
      onPointerUp: _released,
      onPointerCancel: _released,
      child: AnimatedBuilder(
        animation: Listenable.merge([_sheet, _time]),
        child: page,
        builder: (context, page) {
          final pulled = math.max(0.0, _sheet.value), corner = math.min(pulled, 28.0);
          // The icons of the status bar are light on the dark cover.
          final light = dark || pulled > top / 2;
          return AnnotatedRegion(
            value: SystemUiOverlayStyle(
              statusBarIconBrightness: light ? Brightness.light : Brightness.dark,
              statusBarBrightness: light ? Brightness.dark : Brightness.light),
            child: ClipRect(child: Stack(fit: StackFit.expand, children: [
              if (pulled > 0) Positioned(left: 0, right: 0, top: 0, height: pulled + corner, child: Semantics(
                liveRegion: true, label: _phase == _Phase.load ? 'Updating your progress' : null,
                child: Stack(fit: StackFit.expand, children: [
                  // The cover ends behind the round corners of the page.
                  RepaintBoundary(child: CustomPaint(key: const ValueKey('pull-cover'),
                    painter: CoverPainter(_cover, _moment(), top: top, hidden: corner))),
                ]),
              )),
              Transform.translate(offset: Offset(0, pulled), child: ClipRRect(
                clipBehavior: pulled > 0 ? Clip.antiAlias : Clip.none,
                borderRadius: BorderRadius.vertical(top: Radius.circular(corner)),
                child: ColoredBox(color: widget.background, child: page),
              )),
            ])),
          );
        },
      ),
    );
  }
}

/// Lets the page move before the list, once the list is at its top.
class _PullPhysics extends ScrollPhysics {
  final double Function(ScrollMetrics, double) drag;
  const _PullPhysics(this.drag, {super.parent});
  @override
  _PullPhysics applyTo(ScrollPhysics? ancestor) => _PullPhysics(drag, parent: buildParent(ancestor));
  // Also a page that fits on the screen can be pulled.
  @override
  bool shouldAcceptUserOffset(ScrollMetrics position) => true;
  @override
  double applyPhysicsToUserOffset(ScrollMetrics position, double offset) {
    final rest = drag(position, offset);
    return rest == 0 ? 0 : super.applyPhysicsToUserOffset(position, rest);
  }
}

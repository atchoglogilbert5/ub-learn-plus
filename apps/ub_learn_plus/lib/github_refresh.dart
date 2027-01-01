import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'github_progress.dart';
import 'pull_covers.dart';

/// Pulling down at the top moves the whole page down like a sheet of paper. A cover
/// appears behind it and fills up while the progress store is synchronized.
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
  // How much of the cover is filled, and how much is added in a second.
  double _filled = 0, _speed = 0;

  // Seconds in which a cover fills up at most this fast, and how long it stays afterwards.
  static const _shortest = 1.8, _stay = .5;
  // Once the synchronization is done, the rest fills up faster.
  static const _ending = 1.15;
  // High enough for a drawing, but on a low screen the page stays visible.
  double get _open => MediaQuery.paddingOf(context).top + math.min(208.0, MediaQuery.sizeOf(context).height * .4);

  @override
  void initState() {
    super.initState();
    if (widget.atStart) {
      GithubProgressSync.instance.state.addListener(_started);
      // It may be running already.
      _started();
    }
  }

  @override
  void dispose() {
    // Other pages cannot be built again while this one is taken away.
    if (_phase == _Phase.load) scheduleMicrotask(() => coverFilling.value = false);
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
      if (_phase == _Phase.pull) _filled = math.min(_sheet.value / _open, 1.0) * CoverMoment.pulled;
    } else if (_ticker.isActive) {
      _ticker.stop();
      coverFilling.value = false;
      _pushedBack = false;
      // A synchronization that still runs must end before the next one.
      if (_phase != _Phase.load || _synced) _phase = _Phase.idle;
    }
  }

  void _enter(_Phase phase) {
    setState(() { _phase = phase; _since = _time.value; });
    coverFilling.value = phase == _Phase.load;
  }

  void _tick(Duration elapsed) {
    final before = _time.value;
    _time.value = elapsed.inMicroseconds / Duration.microsecondsPerSecond;
    if (_phase == _Phase.load) {
      _fill(_time.value - before);
      if (_synced && !_pushedBack && (!_success || _filled >= 1)) _enter(_Phase.done);
    } else if (_phase == _Phase.done) {
      // After a problem the cover empties again, so it never looks finished.
      if (!_success) _filled = math.max(0.0, _filled - (_time.value - before) / _stay);
      if (!_pushedBack && _time.value - _since >= _stay && !_sheet.isAnimating) _close();
    }
  }

  // The cover is as full as the synchronization is done. While GitHub has not answered yet it
  // goes on more and more slowly, so it never stands still and is only full at the very end.
  void _fill(double seconds) {
    final ready = _synced && _success, done = ready ? 1.0 : GithubProgressSync.instance.progress;
    final wanted = ready ? 1 / _ending : _filled < done ? 1 / _shortest : math.max(0.0, math.min(done + .28, .95) - _filled) * .8;
    _speed += (wanted - _speed) * math.min(1, seconds * 12);
    _filled = math.min(ready ? 1.0 : .95, _filled + _speed * seconds);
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
    if (_phase == _Phase.load || _phase == _Phase.done) {
      _pushedBack = true;
      coverFilling.value = false;
    }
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
    _speed = 0;
    if (atStart) _filled = 0;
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
    if (_sheet.value <= 0 && !_sheet.isAnimating) {
      _phase = _Phase.idle;
      coverFilling.value = false;
    }
    // At the start the GitHub button shows a problem.
    if (!_success && !atStart) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(
        sync.connected ? sync.status.value : 'Connect GitHub using the GitHub button on the home page.',
      )));
    }
  }

  // On phones without animations only the filling moves. A full cover stands still: the work is done.
  CoverMoment _moment() => CoverMoment(_filled, time: MediaQuery.disableAnimationsOf(context) ? 0
    : _phase == _Phase.done && _success ? _since : _time.value);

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

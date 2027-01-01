import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'look.dart';

/// Lets the text move up by itself, so that reading needs no hand. A small bar at the bottom changes the speed, pauses and closes it.
/// A finger on the text holds it. Scrolling by hand works as always, and then the text goes on. The screen stays on meanwhile.
class AutoScroll extends StatefulWidget {
  final ScrollController controller;
  /// Whether the bar is there. The menu opens it, and its cross closes it.
  final ValueNotifier<bool> on;
  /// False while another main page is on the screen.
  final bool visible;
  /// Whether something on the screen needs a hand, such as an open test. Then it pauses.
  final bool Function() waits;
  /// Called from time to time, because the text never rests.
  final VoidCallback onSave;
  final Widget child;
  const AutoScroll({super.key, required this.controller, required this.on, required this.visible, required this.waits, required this.onSave, required this.child});
  static const speeds = [.5, .75, 1.0, 1.25, 1.5, 2.0, 2.5, 3.0, 4.0];
  /// At the normal speed a line passes in a little more than two seconds, and the whole screen of a phone in about a minute.
  static const pixels = 12.0;
  static const speedKey = 'reader.autoScroll';
  /// Keeps the screen of the phone on, or lets it go dark again (`native/MainActivity.kt`).
  static void Function(bool on) keepAwake = _keepAwake;
  static void _keepAwake(bool on) => unawaited(const MethodChannel('ub_read/phone').invokeMethod<void>('keepAwake', on).catchError((Object _) {}));
  @override
  State<AutoScroll> createState() => _AutoScrollState();
}

class _AutoScrollState extends State<AutoScroll> with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  ModalRoute<Object?>? _route;
  Duration _last = Duration.zero;
  double _speed = 1, _unsaved = 0;
  int _fingers = 0;
  PointerDownEvent? _down;
  bool get _runs => _ticker.isActive;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick);
    widget.on.addListener(_switch);
    unawaited(SharedPreferences.getInstance().then((prefs) {
      final speed = prefs.getDouble(AutoScroll.speedKey);
      if (mounted && AutoScroll.speeds.contains(speed)) setState(() => _speed = speed!);
    }));
  }
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _route = ModalRoute.of(context);
  }
  @override
  void didUpdateWidget(AutoScroll old) {
    super.didUpdateWidget(old);
    if (!widget.visible) _run(false);
  }
  @override
  void dispose() {
    widget.on.removeListener(_switch);
    _run(false);
    _ticker.dispose();
    super.dispose();
  }

  void _switch() => setState(() => _run(widget.on.value));
  void _run(bool on) {
    if (on == _runs) return;
    _last = Duration.zero;
    if (on) { unawaited(_ticker.start()); } else { _ticker.stop(); }
    AutoScroll.keepAwake(on);
  }
  void _pause() => setState(() => _run(false));
  void _change(int by) {
    setState(() => _speed = AutoScroll.speeds[(AutoScroll.speeds.indexOf(_speed) + by).clamp(0, AutoScroll.speeds.length - 1)]);
    unawaited(SharedPreferences.getInstance().then((prefs) => prefs.setDouble(AutoScroll.speedKey, _speed)));
  }

  void _tick(Duration now) {
    // After a break the text does not jump.
    final seconds = math.min((now - _last).inMicroseconds / 1e6, .1);
    _last = now;
    if (!widget.controller.hasClients || _fingers > 0 || _route?.isCurrent == false) return;
    final position = widget.controller.position;
    // Scrolling by hand goes first.
    if (position.isScrollingNotifier.value) return;
    if (widget.waits() || position.pixels >= position.maxScrollExtent - .5) return _pause();
    position.jumpTo(math.min(position.pixels + AutoScroll.pixels * _speed * seconds, position.maxScrollExtent));
    _unsaved += seconds;
    if (_unsaved < 10) return;
    _unsaved = 0;
    widget.onSave();
  }

  // Who held a word for long marks it, so the text waits then.
  void _up(PointerEvent event) {
    _fingers = math.max(0, _fingers - 1);
    final down = _down;
    if (_runs && event is PointerUpEvent && down?.pointer == event.pointer && event.timeStamp - down!.timeStamp >= kLongPressTimeout
      && (event.position - down.position).distance < kTouchSlop) { _pause(); }
  }

  @override
  Widget build(BuildContext context) => Stack(children: [
    Listener(onPointerDown: (event) { _fingers++; _down = event; }, onPointerUp: _up, onPointerCancel: _up, child: widget.child),
    if (widget.on.value) Positioned(left: 8, right: 8, bottom: 12, child: Center(child: _bar(Look(context)))),
  ]);

  Widget _bar(Look look) {
    Widget button(String key, IconData icon, String name, VoidCallback? tap, [Color? color]) => IconButton(key: ValueKey(key), icon: Icon(icon, size: 24), tooltip: name,
      color: color ?? look.ink, disabledColor: look.line, constraints: const BoxConstraints.tightFor(width: 46, height: 46), padding: EdgeInsets.zero, onPressed: tap);
    final text = _speed == _speed.roundToDouble() ? '${_speed.round()}' : '$_speed';
    return Material(
      key: const ValueKey('auto-bar'),
      color: look.dark ? const Color(0xff1b2127) : const Color(0xfff2f5f8), shape: StadiumBorder(side: BorderSide(color: look.line)), elevation: 4,
      child: Padding(padding: const EdgeInsets.symmetric(horizontal: 6), child: FittedBox(fit: BoxFit.scaleDown, child: Row(mainAxisSize: MainAxisSize.min, children: [
        button('auto-slower', Icons.remove_rounded, 'Slower', _speed == AutoScroll.speeds.first ? null : () => _change(-1)),
        Semantics(label: 'Speed $text', excludeSemantics: true, child: SizedBox(width: 52, child: Text('$text×', textAlign: TextAlign.center, softWrap: false,
          style: TextStyle(color: look.ink, fontSize: 16, fontWeight: FontWeight.w700, fontFeatures: const [FontFeature.tabularFigures()])))),
        button('auto-faster', Icons.add_rounded, 'Faster', _speed == AutoScroll.speeds.last ? null : () => _change(1)),
        const SizedBox(width: 6),
        button('auto-play', _runs ? Icons.pause_rounded : Icons.play_arrow_rounded, _runs ? 'Pause' : 'Go on', () => setState(() => _run(!_runs)), look.accent),
        button('auto-close', Icons.close_rounded, 'Close', () => widget.on.value = false),
      ]))),
    );
  }
}

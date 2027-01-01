import 'dart:math' as math;
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Moves the text with the keys without jumps. One press glides a step, and a held key keeps an even speed until it is let go.
/// It only adds to the position, so the wheel and the scrolling by itself work meanwhile.
class Glide {
  final ScrollController controller;
  Glide(this.controller);
  late final Ticker _ticker = Ticker(_tick);
  /// How fast the rest of the way is covered, per second.
  static const _pull = 12.0;
  static const _hold = Duration(milliseconds: 160);
  double _left = 0, _speed = 0;
  LogicalKeyboardKey? _key;
  Duration _last = Duration.zero;

  /// [speed] is the one of a held [key], in pixels per second. The repeats that Windows sends for it are left out.
  void press(LogicalKeyboardKey key, double step, double speed) {
    if (_ticker.isActive && _key == key) return;
    if (_left.sign != step.sign) _left = 0;
    _left += step;
    _speed = speed * step.sign;
    _key = key;
    // The time of the press decides when it counts as held.
    if (_ticker.isActive) _ticker.stop();
    _last = Duration.zero;
    _ticker.start();
  }

  void stop() {
    _left = 0;
    _key = null;
    if (_ticker.isActive) _ticker.stop();
  }

  void _tick(Duration now) {
    final seconds = math.min((now - _last).inMicroseconds / 1e6, .05);
    _last = now;
    // A finger or the scroll bar goes first.
    if (!controller.hasClients || controller.position.isScrollingNotifier.value) return stop();
    if (_key case final key? when !HardwareKeyboard.instance.isLogicalKeyPressed(key)) _key = null;
    if (_key != null && now > _hold) _left += _speed * seconds;
    final position = controller.position, part = _left * (1 - math.exp(-_pull * seconds));
    final target = (position.pixels + part).clamp(position.minScrollExtent, position.maxScrollExtent).toDouble();
    if (target != position.pixels) position.jumpTo(target);
    _left -= part;
    if (part != 0 && target != position.minScrollExtent && target != position.maxScrollExtent) {
      if (_key != null || _left.abs() > .3) return;
    } else if (part == 0 && _key != null || seconds == 0) {
      return;
    }
    stop();
  }

  void dispose() => _ticker.dispose();
}

import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'points.dart';
import 'progress_store.dart';

/// How long the app was used on one device on one day: seconds by hour of the day, and by course.
typedef DayUse = ({Map<int, int> hours, Map<String, int> courses});
/// By local day (`2026-12-31`) and device. Every device only adds to its own numbers, so two devices never disagree.
typedef Usage = Map<String, Map<String, DayUse>>;

Map<String, dynamic> usageToJson(Usage usage) => {
  for (final day in usage.keys.toList()..sort()) day: {
    for (final device in usage[day]!.keys.toList()..sort()) device: {
      'hours': {for (final hour in usage[day]![device]!.hours.keys.toList()..sort()) '$hour': usage[day]![device]!.hours[hour]},
      'courses': {for (final course in usage[day]![device]!.courses.keys.toList()..sort()) course: usage[day]![device]!.courses[course]},
    },
  },
};

/// Throws a [FormatException] for damaged data.
Usage usageFromJson(Object? json) {
  Never bad() => throw const FormatException('Invalid usage');
  Map<String, dynamic> map(Object? value) => value is Map<String, dynamic> ? value : bad();
  int seconds(Object? value) => value is int && value >= 0 ? value : bad();
  String day(String key) => RegExp(r'^\d{4}-\d\d-\d\d$').hasMatch(key) ? key : bad();
  int hour(String key) => switch (int.tryParse(key)) { final hour? when hour >= 0 && hour < 24 => hour, _ => bad() };
  return {
    for (final MapEntry(:key, value: devices) in map(json).entries) day(key): {
      for (final MapEntry(key: device, value: use) in map(devices).entries) device: (
        hours: {for (final MapEntry(:key, :value) in map(map(use)['hours']).entries) hour(key): seconds(value)},
        courses: {for (final MapEntry(:key, :value) in map(map(use)['courses']).entries) key: seconds(value)}),
    },
  };
}

/// The numbers of a device only grow, so the larger one is the newer one.
Usage mergeUsage(Usage a, Usage b) {
  Map<K, int> larger<K>(Map<K, int>? a, Map<K, int>? b) => {
    for (final key in {...?a?.keys, ...?b?.keys}) key: math.max(a?[key] ?? 0, b?[key] ?? 0)};
  return {
    for (final day in {...a.keys, ...b.keys}) day: {
      for (final device in {...?a[day]?.keys, ...?b[day]?.keys})
        device: (hours: larger(a[day]?[device]?.hours, b[day]?[device]?.hours), courses: larger(a[day]?[device]?.courses, b[day]?[device]?.courses)),
    },
  };
}

/// Adds the time from [from] to [to], split at every full hour.
Usage withUse(Usage usage, String device, DateTime from, DateTime to, String? course) {
  var result = usage;
  while (from.isBefore(to)) {
    final next = DateTime(from.year, from.month, from.day, from.hour + 1), end = next.isBefore(to) ? next : to;
    final seconds = end.difference(from).inSeconds, day = dayKey(from), old = result[day]?[device];
    result = {...result, day: {...?result[day], device: (
      hours: {...?old?.hours, from.hour: (old?.hours[from.hour] ?? 0) + seconds},
      courses: {...?old?.courses, if (course != null) course: (old?.courses[course] ?? 0) + seconds})}};
    from = end;
  }
  return result;
}

/// Counts the time while the app is on the screen.
class UseCounter extends StatefulWidget {
  final Widget child;
  const UseCounter({super.key, required this.child});
  /// The courses that are open, the visible one at the end.
  static final open = <String>[];
  static _UseCounterState? _running;
  /// Stores what was not stored yet.
  static void flush() => _running?._count();
  @override
  State<UseCounter> createState() => _UseCounterState();
}

class _UseCounterState extends State<UseCounter> with WidgetsBindingObserver {
  static const _step = Duration(minutes: 1);
  ProgressStore? _store;
  DateTime? _since;
  Timer? _timer;
  @override
  void initState() {
    super.initState();
    UseCounter._running = this;
    WidgetsBinding.instance.addObserver(this);
    _load();
  }
  Future<void> _load() async {
    final store = await ProgressStore.open();
    if (!mounted) return;
    _store = store;
    if (const [null, AppLifecycleState.resumed].contains(WidgetsBinding.instance.lifecycleState)) _start();
  }
  void _start() {
    if (_store == null || _since != null) return;
    _since = pointsClock();
    _timer = Timer.periodic(_step, (_) => _count());
  }
  void _count() {
    final since = _since, now = pointsClock();
    if (since == null) return;
    var spent = now.difference(since);
    // Parts of a second wait for the next time. If the clock was changed, nothing is counted.
    if (!spent.isNegative && spent.inSeconds == 0) return;
    _since = now;
    // A phone that slept without a word to the app was not used for learning.
    if (spent > _step * 3) spent = _step;
    if (!spent.isNegative) unawaited(_store!.addUse(now.subtract(spent), now, UseCounter.open.lastOrNull));
  }
  void _stop() {
    _count();
    _since = null;
    _timer?.cancel();
  }
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) => state == AppLifecycleState.resumed ? _start() : _stop();
  @override
  void dispose() {
    _timer?.cancel();
    if (UseCounter._running == this) UseCounter._running = null;
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
  @override
  Widget build(BuildContext context) => widget.child;
}

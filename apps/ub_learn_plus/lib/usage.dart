import 'pace.dart';
import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show AppExitResponse;
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'look.dart';
import 'performance_watch.dart';
import 'points.dart';
import 'progress_store.dart';
import 'reminder.dart';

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

int secondsOn(Usage usage, DateTime day) =>
  (usage[dayKey(day)]?.values ?? const <DayUse>[]).expand((use) => use.hours.values).fold(0, (sum, seconds) => sum + seconds);

/// The seconds in the hour of the clock to which [now] belongs.
int secondsInHour(Usage usage, DateTime now) => (usage[dayKey(now)]?.values ?? const <DayUse>[]).fold(0, (sum, use) => sum + (use.hours[now.hour] ?? 0));

/// Counts the time while the app is on the screen.
class UseCounter extends StatefulWidget {
  final Widget child;
  const UseCounter({super.key, required this.child});
  /// The courses that are open, the visible one at the end.
  static final open = <String>[];
  static _UseCounterState? _running;
  /// The seconds of today. They grow every second while the app is on the screen.
  static final today = ValueNotifier(0);
  /// The seconds of the current hour, from 14:00 to 15:00 for example.
  static final hour = ValueNotifier(0);
  /// Whether active foreground study time is currently counting.
  static final running = ValueNotifier(false);
  /// Whether the session was frozen due to inactivity and awaits explicit user confirmation to resume.
  static final pausedForInactivity = ValueNotifier(false);
  /// Stores what was not stored yet.
  static void flush() => _running?._count();
  /// Explicitly confirms resuming study after an inactivity pause.
  static void confirmResume() => _running?._confirmResume();
  /// Freezes the active study session and shows the persistent confirmation prompt.
  static void pauseForInactivity() => _running?._pauseForInactivity();
  @override
  State<UseCounter> createState() => _UseCounterState();
}

class _UseCounterState extends State<UseCounter> with WidgetsBindingObserver {
  static const _step = Duration(minutes: 1);
  ProgressStore? _store;
  PerformanceWatch? _watch;
  DateTime? _since;
  Timer? _timer;
  // On a computer the window often stays open while nobody is there. After this time without mouse, keys or scrolling nothing counts.
  static const _away = Duration(seconds: 90);
  bool get _desktop => defaultTargetPlatform == TargetPlatform.windows;
  bool get _foreground => const [null, AppLifecycleState.resumed].contains(WidgetsBinding.instance.lifecycleState);
  DateTime _touched = pointsClock();
  bool _waiting = false;
  bool _waitingForConfirmation = false;
  void _touch() {
    if (!_foreground || _waitingForConfirmation) return;
    _touched = pointsClock();
    if (_waiting || _desktop && _since == null) { _waiting = false; _start(); }
  }
  void _pauseForInactivity() {
    _stop();
    _waiting = false;
    _waitingForConfirmation = true;
    UseCounter.pausedForInactivity.value = true;
  }
  void _confirmResume() {
    if (!_waitingForConfirmation && !UseCounter.pausedForInactivity.value) return;
    _waitingForConfirmation = false;
    _waiting = false;
    UseCounter.pausedForInactivity.value = false;
    _touched = pointsClock();
    if (_foreground) _start();
  }
  bool _key(KeyEvent event) { _touch(); return false; }
  // The minutes that the notification bar shows.
  int? _told;
  @override
  void initState() {
    super.initState();
    UseCounter._running = this;
    WidgetsBinding.instance.addObserver(this);
    HardwareKeyboard.instance.addHandler(_key);
    _load();
  }
  Future<void> _load() async {
    final store = await ProgressStore.open();
    if (!mounted) return;
    _store = store..usage.addListener(_show);
    _watch = PerformanceWatch(store);
    _show();
    if (_foreground && !_desktop) _start();
    if (_desktop) _waiting = true;
  }
  void _start() {
    if (_store == null || _since != null || _waitingForConfirmation) return;
    _since = _touched = pointsClock();
    _waiting = false;
    UseCounter.running.value = true;
    // Nobody who is learning needs a reminder.
    Reminders.plan(const []);
    Reminders.idle(const []);
    _watch!.back();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_desktop && (!_foreground || pointsClock().difference(_touched) > _away)) { _pauseForInactivity(); return; }
      final spent = pointsClock().difference(_since!);
      if (spent < _step && !spent.isNegative) return _show();
      _count();
      _watch!.look();
    });
  }
  void _show() {
    // Opening or closing a page stores the time while the pages are built. The clocks change after that.
    if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) { if (mounted) _show(); });
      return;
    }
    final now = pointsClock(), since = _since ?? now, usage = _store!.usage.value;
    // What is not stored yet counts from the beginning of the day, or of the hour.
    int open(DateTime start) => now.difference(since.isBefore(start) ? start : since).inSeconds.clamp(0, _step.inSeconds);
    UseCounter.hour.value = secondsInHour(usage, now) + open(DateTime(now.year, now.month, now.day, now.hour));
    final seconds = UseCounter.today.value = secondsOn(usage, now) + open(DateTime(now.year, now.month, now.day));
    if (_since != null && seconds ~/ 60 != _told) Reminders.time((_told = seconds ~/ 60) * 60);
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
    if (_since == null) return;
    _count();
    Reminders.plan(remindersFor(_store!.usage.value, pointsClock()));
    Reminders.idle(inactivityFor(_store!.usage.value, pointsClock()));
    PaceController.instance.flush();
    _watch!.leave();
    _since = null;
    _timer?.cancel();
    UseCounter.running.value = false;
    _show();
  }
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (_waitingForConfirmation) return;
      _waiting = false;
      if (_desktop) { _waiting = true; } else { _start(); }
    } else if (_desktop && _since != null) {
      _pauseForInactivity();
    } else {
      _waiting = false;
      _stop();
    }
  }
  // The messages for the time after must reach Windows before the window closes.
  @override
  Future<AppExitResponse> didRequestAppExit() async {
    _stop();
    await Reminders.settled.timeout(const Duration(seconds: 3), onTimeout: () {});
    return AppExitResponse.exit;
  }
  @override
  void dispose() {
    _timer?.cancel();
    UseCounter.running.value = false;
    _store?.usage.removeListener(_show);
    if (UseCounter._running == this) UseCounter._running = null;
    WidgetsBinding.instance.removeObserver(this);
    HardwareKeyboard.instance.removeHandler(_key);
    super.dispose();
  }
  @override
  Widget build(BuildContext context) => Listener(behavior: HitTestBehavior.translucent, onPointerDown: (_) => _touch(), onPointerHover: (_) { if (!_desktop) _touch(); }, onPointerMove: (_) => _touch(), onPointerSignal: (_) => _touch(),
    child: NotificationListener<ScrollUpdateNotification>(onNotification: (event) { if (!_desktop || event.dragDetails != null) _touch(); return false; }, child: widget.child));
}

/// 8414 seconds are `2:20:14`.
String clockText(int seconds) => '${seconds ~/ 3600}:${'${seconds ~/ 60 % 60}'.padLeft(2, '0')}:${'${seconds % 60}'.padLeft(2, '0')}';

/// The minutes of the current hour: `42 / 60 min`.
String hourText(int seconds) => '${seconds ~/ 60} / 60 min';

/// The time of learning today as a running clock, and below it the minutes of the current hour.
class LearnClock extends StatelessWidget {
  final String after;
  final VoidCallback? onTap;
  const LearnClock({super.key, this.after = '', this.onTap});
  @override
  Widget build(BuildContext context) {
    final look = Look(context);
    Widget line(String text, double size, FontWeight weight, [Key? key]) => FittedBox(fit: BoxFit.scaleDown, child: Text(text, key: key, softWrap: false,
      // Figures of one width, so that nothing moves while it runs.
      style: TextStyle(color: look.done, fontSize: size, height: 1.25, letterSpacing: 0, fontWeight: weight, fontFeatures: const [FontFeature.tabularFigures()])));
    return ListenableBuilder(listenable: Listenable.merge([UseCounter.today, UseCounter.hour]), builder: (context, _) {
      final seconds = UseCounter.today.value, hour = UseCounter.hour.value;
      return Semantics(
        label: 'Learned today: ${seconds ~/ 3600} hours, ${seconds ~/ 60 % 60} minutes. This hour: ${hour ~/ 60} minutes', excludeSemantics: true, button: onTap != null, onTap: onTap,
        child: Material(color: look.doneBackground, shape: const StadiumBorder(), clipBehavior: Clip.antiAlias, child: InkWell(onTap: onTap, child: Padding(
          padding: const EdgeInsets.fromLTRB(9, 4, 13, 4),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.timer_outlined, size: 16, color: look.done),
            const SizedBox(width: 5),
            Flexible(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              line('${clockText(seconds)}$after', 14, FontWeight.w700),
              line('${hourText(hour)}${after.isEmpty ? '' : ' this hour'}', 11.5, FontWeight.w500, const ValueKey('clock-hour')),
            ])),
          ]),
        ))),
      );
    });
  }
}

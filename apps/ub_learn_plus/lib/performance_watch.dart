import 'dart:async';
import 'dart:math' as math;
import 'performance.dart';
import 'performance_model.dart';
import 'points.dart';
import 'progress_store.dart';
import 'rates.dart';
import 'reminder.dart';

/// Something to say about the performance. Every [key] is said only once. With [at] it comes later, while the app is closed.
/// [slump] is set when the message asks what helped, and [helps] are its three answers.
typedef Notice = ({String key, String title, String text, DateTime? at, Slump? slump, List<Help> helps});

/// 5.37 is `5.4`, and 12.3 is `12`.
String paceText(double pace) => pace < 9.95 ? pace.toStringAsFixed(1) : '${pace.round()}';
String clockOf(int hour) => '${hour % 24}:00';

/// What is worth a message, from the hours so far and the messages before.
class Advisor {
  final Insight insight;
  final PhoneNotes notes;
  const Advisor(this.insight, this.notes);
  DateTime get _now => insight.now;
  bool _told(String key) => notes.told.containsKey(key);
  // Two hours of silence after each message of the same kind, and at most three a day.
  bool _quiet(bool Function(String key) kind, DateTime time) {
    final times = [for (final MapEntry(:key, :value) in notes.told.entries) if (kind(key)) DateTime.fromMillisecondsSinceEpoch(value)];
    return times.any((one) => time.difference(one).inMinutes.abs() < 120) || times.where((one) => dayKey(one) == dayKey(time)).length >= 3;
  }
  static bool _asks(String key) => key.startsWith('back ');
  static bool _warns(String key) => !_asks(key);

  /// While the app is open.
  Notice? now() {
    final back = insight.unanswered;
    if (back != null && _now.difference(back.back!).inMinutes < 180) {
      if (_told('back ${back.key}') || _quiet(_asks, _now)) return null;
      return (key: 'back ${back.key}', title: back.paused ? 'Good to have you back' : 'Your performance is back', text: 'What helped?', at: null, slump: back,
        // What was recorded in this time comes first.
        helps: {...insight.helpIn(back.from, back.back!.add(const Duration(hours: 1))), Help.ate, Help.finished, Help.rested}.take(3).toList());
    }
    if (_quiet(_warns, _now)) return null;
    final last = insight.last;
    // The hour must have ended just now. Nobody needs to hear about an old one.
    if (last != null && last.state == HourState.drop && _now.minute < 10) {
      final key = 'drop ${insight.open?.key ?? hourKey(last.start)}';
      return _told(key) ? null : (key: key, title: 'Your performance drops', at: null, slump: null, helps: const [],
        text: '${paceText(last.work)} concepts in the last hour. Normal is ${paceText(last.normal!.middle)}. ${_hint(last.start)}');
    }
    // A prediction counts only if it was better than a guess so far.
    final next = hourOf(_now, 1), learning = insight.current?.learned ?? false;
    if (learning && _now.minute >= 45 && !_told('risk ${hourKey(next)}')) {
      final risk = insight.riskAt(next) ?? 0;
      if (risk >= .6 && (insight.risk?.gain ?? 0) > 0) {
        return (key: 'risk ${hourKey(next)}', title: 'The next hour may be weak', at: null, slump: null, helps: const [], text: '${(risk * 100).round()} % risk of a drop from ${clockOf(next.hour)}. ${_hint(next)}');
      }
    }
    return null;
  }
  /// The two targets of the hour that just ended. They say more than a drop alone: too little time, or too little progress in it.
  Notice? rates() {
    if (_now.minute >= 10 || _quiet(_warns, _now)) return null;
    final rates = Rates.of(insight), state = rates.state, key = 'rate ${hourKey(rates.now.start)}';
    // Nothing at all is the job of the reminders, because then nobody looks at the app.
    if (_told(key) || !const [RateState.busy, RateState.body, RateState.both].contains(state)) return null;
    final time = 'Studied ${activityText(rates.now.activity)} of the last hour, normal is ${activityText(rates.activity!)}.';
    final pace = 'Progress ${efficiencyText(rates.now.efficiency)}, normal is ${efficiencyText(rates.efficiency)}.';
    return (key: key, title: state.title, at: null, slump: null, helps: const [],
      text: [if (state != RateState.body) time, if (state != RateState.busy) pace, state.advice].join(' '));
  }
  String _hint(DateTime time, {bool paused = false}) {
    final likely = insight.causes.at(time, paused: paused).take(2).map((one) => one.$1).toList();
    String say(Cause cause) => switch (cause) { Cause.hunger => 'hungry', Cause.busy => 'busy with other things', Cause.tired => 'tired', Cause.sleep => 'short of sleep', Cause.sitting => 'sitting too long', Cause.hard => 'on a hard topic' };
    return 'Maybe ${say(likely[0])}, or ${say(likely[1])}? ${insight.causes.advice(time, paused: paused)}';
  }

  /// A break that is normal for this person, in minutes: three of four breaks were shorter.
  int get usualBreak {
    final all = [...notes.breaks]..sort();
    return all.length < 5 ? 30 : all[all.length * 3 ~/ 4].clamp(20, 60);
  }
  /// For the time after the app was closed: the end of the first hour that will be weak if nobody comes back after a normal break.
  /// An empty hour says nothing about the performance, so the message only asks.
  Notice? later() {
    final normal = insight.normal, hours = insight.hours;
    // Whoever said what comes now needs no question.
    if (normal == null || hours.isEmpty || insight.doingNow.isNotEmpty) return null;
    final learned = hours.skip(math.max(0, hours.length - 2)).fold(0, (sum, one) => sum + one.active);
    if (learned < 20 * 60) return null;
    final back = _now.add(Duration(minutes: usualBreak));
    var end = hourOf(back, 1);
    if (hourOf(back) == hourOf(_now) && hours.last.work >= normal.low) end = hourOf(end, 1);
    // Not in the evening and at night, and only when this person usually learns.
    if (end.hour < 9 || end.hour > 21 || dayKey(end) != dayKey(_now) || !insight.usual(end.hour - 1) || _quiet(_warns, end)) return null;
    return (key: 'pause ${hourKey(end)}', title: 'A longer pause?', at: end, slump: null, helps: const [],
      text: 'Nothing learned since ${_now.hour}:${'${_now.minute}'.padLeft(2, '0')}. ${_hint(end, paused: true)}');
  }
}

/// Looks at the performance while the app is open, and leaves a message for the time after.
class PerformanceWatch {
  final ProgressStore store;
  PerformanceWatch(this.store);
  DateTime? _left;
  /// The app is on the screen again.
  void back() {
    final left = _left, now = pointsClock();
    _left = null;
    Reminders.later(null);
    // Nobody presses a button in the moment of waking up.
    for (final one in Insight.didOf(store.performance.value.doing, now)) {
      if (one.running && one.what == Activity.sleeping && now.difference(one.from).inMinutes >= 30) unawaited(store.toggleActivity(Activity.sleeping));
    }
    if (left == null) return;
    final minutes = now.difference(left).inMinutes;
    if (minutes >= 3 && minutes < 180) unawaited(store.addBreak(minutes));
  }
  /// Every minute, after the time was stored.
  void look() {
    final now = pointsClock(), advisor = Advisor(Insight.of(store, now), store.notes), first = advisor.now();
    final message = first == null || first.key.startsWith('drop ') ? advisor.rates() ?? first : first;
    if (message == null) return;
    unawaited(store.addTold(message.key, now));
    Reminders.say(message);
  }
  void leave() {
    _left = pointsClock();
    Reminders.later(Advisor(Insight.of(store, _left!), store.notes).later());
  }
}

import 'dart:async';
import 'dart:math' as math;
import 'performance.dart';
import 'performance_model.dart';
import 'points.dart';
import 'progress_store.dart';
import 'reminder.dart';
import 'study_metrics.dart';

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
    final metrics = StudyMetrics.latest(insight);
    // Compare separate measurements only after the hour has ended.
    if (_now.minute < 10) {
      final activity = metrics.activity.state == StudyMetricState.drop;
      final efficiency = metrics.efficiency.state == StudyMetricState.drop;
      if (activity || efficiency) {
        final key = 'drop ${insight.open?.key ?? hourKey(metrics.hour)}';
        final title = activity && efficiency ? 'Study activity and efficiency dropped'
          : activity ? 'Study activity dropped' : 'Learning efficiency dropped';
        final text = [
          if (activity) 'Study activity is ${(metrics.activity.decrease! * 100).round()}% below your usual time. Are other commitments keeping you busy?',
          if (efficiency) 'Progress per active study hour is ${(metrics.efficiency.decrease! * 100).round()}% below usual. Check whether you need food, rest, sleep, or a clearer explanation.',
        ].join(' ');
        return _told(key) ? null : (key: key, title: title, text: text, at: null, slump: null, helps: const []);
      }
    }
    // A prediction counts only if it was better than a guess so far.
    final next = hourOf(_now, 1), learning = insight.current?.learned ?? false;
    if (learning && _now.minute >= 45 && !_told('risk ${hourKey(next)}')) {
      final risk = insight.riskAt(next) ?? 0;
      if (risk >= .6 && (insight.risk?.gain ?? 0) > 0) {
        return (key: 'risk ${hourKey(next)}', title: 'The next hour may be weak', at: null, slump: null, helps: const [], text: '${(risk * 100).round()} % risk of lower overall productivity from ${clockOf(next.hour)}. Activity and efficiency will be checked separately.');
      }
    }
    return null;
  }
  /// A break that is normal for this person, in minutes: three of four breaks were shorter.
  int get usualBreak {
    final all = [...notes.breaks]..sort();
    return all.length < 5 ? 30 : all[all.length * 3 ~/ 4].clamp(20, 60);
  }
  /// For the time after the app was closed: the end of the first hour that will be weak if nobody comes back after a normal break.
  /// An empty hour says nothing about the performance, so the message only asks.
  Notice? later() {
    final hours = insight.hours;
    // Whoever said what comes now needs no question.
    if (hours.isEmpty || insight.doingNow.isNotEmpty) return null;
    final learned = hours.skip(math.max(0, hours.length - 2)).fold(0, (sum, one) => sum + one.active);
    if (learned < 20 * 60) return null;
    // A very short first session without any known learning routine is not
    // enough evidence to interrupt someone's next activity.
    if (insight.normal == null && StudyMetrics.latest(insight).activity.baseline == null &&
        hours.where((one) => one.active >= 1200).length < 2) return null;
    final back = _now.add(Duration(minutes: usualBreak));
    var end = hourOf(back, 1);
    final normal = insight.normal;
    if (hourOf(back) == hourOf(_now) && normal != null && hours.last.work >= normal.low) end = hourOf(end, 1);
    // Not in the evening and at night, and only when this person usually learns.
    if (end.hour < 9 || end.hour > 21 || dayKey(end) != dayKey(_now) || !insight.usual(end.hour - 1) || _quiet(_warns, end)) return null;
    return (key: 'pause ${hourKey(end)}', title: 'A longer pause?', at: end, slump: null, helps: const [],
      text: 'Nothing learned since ${_now.hour}:${'${_now.minute}'.padLeft(2, '0')}. If you intended to study, are other commitments keeping you busy?');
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
    final now = pointsClock(), message = Advisor(Insight.of(store, now), store.notes).now();
    if (message == null) return;
    unawaited(store.addTold(message.key, now));
    Reminders.say(message);
  }
  void leave() {
    _left = pointsClock();
    Reminders.later(Advisor(Insight.of(store, _left!), store.notes).later());
  }
}

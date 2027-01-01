import 'dart:math' as math;
import 'performance.dart';

/// The two targets of an hour. [activity] is the time of learning divided by the time that passed (A = S / T), and [efficiency]
/// is the work divided by the time of learning, in concepts per hour (E = W / S). Too little learning says nothing about it.
typedef Rate = ({DateTime start, double activity, double? efficiency});

/// What both targets say together.
enum RateState {
  inactive('Not studying', 'Start with 5 minutes.'),
  learning('Still learning your normal', ''),
  fine('Everything is fine', ''),
  busy('Less study time than normal', 'Busy with other things? Finish them, or block time to study.'),
  body('Less progress than normal', 'Check food, water and sleep. Or is the topic hard?'),
  both('Less study time and less progress', 'Check food and sleep first, then what keeps you busy.');
  final String title, advice;
  const RateState(this.title, this.advice);
}

class Rates {
  /// Below this part of the median a target is low.
  static const low = .7;
  /// So many comparable hours are needed before anything is called low.
  static const least = 3;
  /// The seconds of learning from which an efficiency is worth something.
  static const enough = 600;
  /// The hour that is judged: the current one after half of it, before that the last one.
  final Rate now;
  /// The medians of comparable hours. Null while there are too few.
  final double? activity, efficiency;
  /// The last twelve hours, the current one at the end.
  final List<Rate> recent;
  const Rates._(this.now, this.activity, this.efficiency, this.recent);

  factory Rates.of(Insight insight) {
    final current = hourOf(insight.now), byStart = {for (final one in insight.hours) one.start: one};
    Rate rate(DateTime start) {
      final hour = byStart[start], passed = start == current ? math.max(60, insight.now.difference(start).inSeconds) : 3600, active = hour?.active ?? 0;
      return (start: start, activity: (active / passed).clamp(0.0, 1.0), efficiency: active < enough ? null : hour!.work * 3600 / active);
    }
    final judged = insight.now.minute >= 30 ? current : hourOf(current, -1);
    // Comparable: hours with learning in the four weeks before, if possible at about the same time of the day.
    final past = [for (final one in insight.hours) if (one.learned && one.start.isBefore(judged) && judged.difference(one.start).inDays < 28) one];
    final near = [for (final one in past) if ((one.start.hour - judged.hour).abs() case final far when math.min(far, 24 - far) <= 2) one];
    final all = [for (final one in near.length >= 5 ? near : past) rate(one.start)];
    final worked = [for (final one in all) ?one.efficiency];
    return Rates._(rate(judged), all.length < least ? null : Normal.median(all.map((one) => one.activity)), worked.length < least ? null : Normal.median(worked),
      [for (var ago = 11; ago >= 0; ago--) rate(hourOf(current, -ago))]);
  }

  bool get lowActivity => activity != null && now.activity < low * activity!;
  bool get lowEfficiency => efficiency != null && now.efficiency != null && now.efficiency! < low * efficiency!;
  /// Progress per hour of the clock: P = W / T = A · E.
  double get productivity => now.activity * (now.efficiency ?? 0);
  RateState get state => now.activity < 1 / 60 ? RateState.inactive
    : activity == null ? RateState.learning
    : lowActivity && lowEfficiency ? RateState.both : lowEfficiency ? RateState.body : lowActivity ? RateState.busy : RateState.fine;
}

String activityText(double value) => '${(value * 100).round()} %';
String efficiencyText(double? value) => value == null ? '–' : '${value < 9.95 ? value.toStringAsFixed(1) : value.round()} / h';

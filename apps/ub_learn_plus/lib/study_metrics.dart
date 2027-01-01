import 'performance.dart';
import 'points.dart' show dayKey;

enum StudyMetricState { insufficient, normal, warning, drop, notExpected }

/// A null value means no measurement; a null baseline means no valid comparison.
class StudyMetric {
  final double? value, baseline;
  final int samples, needed;
  final bool comparable, expected;
  const StudyMetric(this.value, this.baseline, this.samples, this.needed,
    {this.comparable = true, this.expected = true});

  double? get decrease => comparable && value != null && baseline != null && baseline! > 0
    ? 1 - value! / baseline! : null;
  StudyMetricState get state {
    if (!expected) return StudyMetricState.notExpected;
    final change = decrease;
    if (change == null) return StudyMetricState.insufficient;
    if (change > .3 + 1e-9) return StudyMetricState.drop;
    if (change > .2 + 1e-9) return StudyMetricState.warning;
    return StudyMetricState.normal;
  }
}

/// Separate use of time from work per active hour. The legacy work-per-clock-hour
/// series remains available for productivity forecasts and historical charts.
class StudyMetrics {
  static const activityDays = 5, efficiencyHours = 5, minimumActive = 30 * 60;
  final DateTime hour;
  final int activeSeconds;
  final StudyMetric activity, efficiency;
  final bool completed, plannedActivity;
  const StudyMetrics._(this.hour, this.activeSeconds, this.activity, this.efficiency,
    this.completed, this.plannedActivity);

  static double activityRate(int seconds) => (seconds / 3600).clamp(0.0, 1.0).toDouble();
  static double? learningEfficiency(LearnHour hour) => hour.active <= 0 ? null : hour.work * 3600 / hour.active;

  static bool covered(Insight insight, LearnHour hour) => insight.trackingSince > 0 &&
      hour.start.millisecondsSinceEpoch >= insight.trackingSince;

  factory StudyMetrics.at(Insight insight, DateTime hour) {
    final start = hourOf(hour), complete = start.isBefore(hourOf(insight.now));
    final reading = insight.hours.where((one) => one.start == start).firstOrNull;
    final previous = insight.hours.where((one) => one.start.isBefore(start)).toList();
    // Learn the expected time of day from observed, prior days only. A missing
    // whole day is not evidence that the user had an opportunity to study.
    final earliest = DateTime(start.year, start.month, start.day - 14);
    final days = <String>{for (final one in previous) if (one.active > 0 &&
      !one.start.isBefore(earliest) && dayKey(one.start) != dayKey(start)) dayKey(one.start)};
    final byDay = {for (final one in previous) if (one.start.hour == start.hour &&
      days.contains(dayKey(one.start))) dayKey(one.start): activityRate(one.active)};
    final history = [for (final day in days) byDay[day] ?? 0.0];
    final typical = history.length >= activityDays ? Normal.median(history) : null;
    final expected = typical == null || typical >= 10 / 60;
    final planned = insight.did.any((one) => one.from.isBefore(start.add(const Duration(hours: 1))) &&
      one.to.isAfter(start));
    final activity = StudyMetric(reading == null ? null : activityRate(reading.active),
      expected ? typical : null, history.length, activityDays,
      comparable: complete && !planned, expected: expected && !planned);

    // Work was not recorded continuously before this point. Exclude the
    // partial first hour and every short, unfinished or zero-usage sample.
    final eligible = previous.reversed.where((one) => covered(insight, one) &&
      one.active >= minimumActive).take(40).map(learningEfficiency).nonNulls.toList();
    final baseline = eligible.length >= efficiencyHours ? Normal.median(eligible) : null;
    final value = reading != null && covered(insight, reading) ? learningEfficiency(reading) : null;
    final efficiency = StudyMetric(value, baseline != null && baseline > 0 ? baseline : null,
      eligible.length, efficiencyHours,
      comparable: complete && (reading?.active ?? 0) >= minimumActive);
    return StudyMetrics._(start, reading?.active ?? 0, activity, efficiency, complete, planned);
  }

  /// Last elapsed hour, never the incomplete hour at the current clock time.
  static StudyMetrics latest(Insight insight) => StudyMetrics.at(insight, hourOf(insight.now, -1));
}

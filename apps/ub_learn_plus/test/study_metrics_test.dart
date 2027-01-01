import 'package:flutter_test/flutter_test.dart';
import 'package:ub_learn_plus/performance.dart';
import 'package:ub_learn_plus/performance_model.dart';
import 'package:ub_learn_plus/performance_watch.dart';
import 'package:ub_learn_plus/points.dart';
import 'package:ub_learn_plus/study_metrics.dart';
import 'package:ub_learn_plus/usage.dart';

final now = DateTime(2027, 1, 15, 11, 1);
final hour = DateTime(2027, 1, 15, 10);
Insight data(int minutes, double work, {int days = 7, bool planned = false, int since = 1}) {
  final hours = <DateTime, (int, double)>{
    for (var i = days; i >= 1; i--) DateTime(2027, 1, 15 - i, 10): (48, 8),
    hour: (minutes, work),
    DateTime(2027, 1, 15, 11): (1, 0),
  };
  final usage = <String, Map<String, DayUse>>{};
  final value = <String, Map<String, Map<int, int>>>{};
  for (final entry in hours.entries) {
    final day = dayKey(entry.key);
    final (m, w) = entry.value;
    final use = usage.putIfAbsent(day, () => {'a': (hours: <int, int>{}, courses: const <String, int>{})});
    use['a']!.hours[entry.key.hour] = m * 60;
    value.putIfAbsent(day, () => {'a': <int, int>{}})['a']![entry.key.hour] = (w * 100).round();
  }
  return Insight.from((since: since, work: value, answers: {}, doing: {
    if (planned) 'work': (what: Activity.working, from: hour.millisecondsSinceEpoch,
      to: now.millisecondsSinceEpoch, updated: now.millisecondsSinceEpoch),
  }), usage, const [], now);
}

void main() {
  test('low activity and zero study time do not imply low efficiency', () {
    final result = StudyMetrics.latest(data(0, 0));
    expect(result.activity.state, StudyMetricState.drop);
    expect(result.efficiency.value, isNull);
    expect(result.efficiency.state, StudyMetricState.insufficient);
    final notes = (day: '', tasks: <String>{}, told: <String, int>{}, breaks: <int>[]);
    expect(Advisor(data(0, 0), notes).now()!.title, 'Study activity dropped');
  });

  test('normal activity with lower progress detects efficiency independently', () {
    final result = StudyMetrics.latest(data(48, 2));
    expect(result.activity.state, StudyMetricState.normal);
    expect(result.efficiency.value, 2.5);
    expect(result.efficiency.baseline, 10);
    expect(result.efficiency.state, StudyMetricState.drop);
  });

  test('a short session has a provisional pace but no efficiency alert', () {
    final result = StudyMetrics.latest(data(12, 2));
    expect(result.efficiency.value, 10);
    expect(result.efficiency.state, StudyMetricState.insufficient);
    expect(result.activity.state, StudyMetricState.drop);
  });

  test('insufficient history, known obligations and unavailable work are guarded', () {
    expect(StudyMetrics.latest(data(48, 2, days: 2)).efficiency.state, StudyMetricState.insufficient);
    expect(StudyMetrics.latest(data(0, 0, planned: true)).activity.state, StudyMetricState.notExpected);
    expect(StudyMetrics.latest(data(48, 2, since: now.millisecondsSinceEpoch)).efficiency.value, isNull);
    expect(StudyMetrics.at(data(48, 2), now).efficiency.state, StudyMetricState.insufficient);
  });
}

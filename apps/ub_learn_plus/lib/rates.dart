import 'study_metrics.dart';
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
  final StudyMetrics metrics;
  final List<Rate> recent;
  const Rates._(this.metrics, this.recent);
  factory Rates.of(Insight insight) {
    final latest = StudyMetrics.latest(insight);
    final hours = {for (final h in insight.hours) h.start: h};
    Rate sample(DateTime start) {
      final h = hours[start];
      return (start: start, activity: StudyMetrics.activityRate(h?.active ?? 0),
        efficiency: h == null || !StudyMetrics.covered(insight, h) ? null : StudyMetrics.learningEfficiency(h));
    }
    return Rates._(latest, [for (var ago = 11; ago >= 0; ago--) sample(hourOf(latest.hour, -ago))]);
  }
  Rate get now => recent.last;
  double? get activity => metrics.activity.baseline;
  double? get efficiency => metrics.efficiency.baseline;
  bool get lowActivity => metrics.activity.state == StudyMetricState.drop;
  bool get lowEfficiency => metrics.efficiency.state == StudyMetricState.drop;
  /// Progress per hour of the clock: P = W / T = A · E.
  double get productivity => now.activity * (now.efficiency ?? 0);
  RateState get state => metrics.activity.state == StudyMetricState.notExpected ? RateState.learning
    : now.activity == 0 ? RateState.inactive
    : lowActivity && lowEfficiency ? RateState.both : lowEfficiency ? RateState.body : lowActivity ? RateState.busy
    : metrics.activity.decrease == null || metrics.efficiency.decrease == null ? RateState.learning : RateState.fine;
}

String activityText(double value) => '${(value * 100).round()} %';
String efficiencyText(double? value) => value == null ? '–' : '${value < 9.95 ? value.toStringAsFixed(1) : value.round()} / h';

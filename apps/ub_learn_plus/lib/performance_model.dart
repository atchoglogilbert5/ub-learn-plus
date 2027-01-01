import 'dart:math' as math;
import 'performance.dart';

/// What can make the performance drop.
enum Cause {
  hunger('Hunger', 'Eat something.'), busy('Busy', 'Finish the other things first.'), tired('Tired', 'Take a break of 10 minutes.'),
  sleep('Little sleep', 'Sleep first.'), sitting('Sat too long', 'Go outside for 5 minutes.'), hard('Hard topic', 'Take an easier topic.');
  final String title, advice;
  const Cause(this.title, this.advice);
}

/// What helped to come back. It also says what the cause was.
enum Help {
  ate('Ate something', Cause.hunger), finished('Finished other things', Cause.busy), rested('Took a break', Cause.tired), drank('Drank something', Cause.tired),
  slept('Slept', Cause.sleep), moved('Fresh air', Cause.sitting), easier('Easier topic', Cause.hard), nothing('Nothing special', null);
  final String title;
  final Cause? cause;
  const Help(this.title, this.cause);
}

/// What someone does beside the learning or instead of it. Nobody has to say it, but it explains a pause and a drop.
/// [most] is the longest time in hours, in case that the end was forgotten.
enum Activity {
  eating('Eating', 2, Help.ate), working('Working', 10, Help.finished), resting('Break', 2, Help.rested), moving('Outside', 3, Help.moved),
  sleeping('Sleeping', 12, Help.slept), other('Other things', 5, Help.finished);
  final String title;
  final int most;
  final Help help;
  const Activity(this.title, this.most, this.help);
}

/// One activity with its exact times. While it is [running], [to] is now.
typedef Did = ({String key, Activity what, DateTime from, DateTime to, bool running});

/// An hour with what was known before it: the hours of learning directly before it, and the hours since the last learning.
class RiskSample {
  final LearnHour hour;
  final int study, idle;
  const RiskSample(this.hour, this.study, this.idle);
  bool get drop => hour.state == HourState.drop;
}

/// The chance of a drop from the time of the day, the hours of learning before, and the hours without learning (logistic
/// regression). It learns again from all hours each time, and an hour counts half as much after every 60 later hours.
class Risk {
  static const least = 12, drops = 3, _half = 60, _size = 7;
  final List<double> _weights;
  final List<RiskSample> _samples;
  const Risk._(this._weights, this._samples);
  static List<double> _inputs(int hour, int study, int idle) {
    final angle = 2 * math.pi * (hour + .5) / 24;
    // Waves of a whole and of half a day, so that two good times with a weak one between them are possible.
    return [1, math.sin(angle), math.cos(angle), math.sin(2 * angle), math.cos(2 * angle), math.min(study, 5) / 3, math.min(idle, 12) / 6];
  }
  static double _share(List<double> weights, List<double> x) {
    var sum = 0.0;
    for (var i = 0; i < _size; i++) { sum += weights[i] * x[i]; }
    return 1 / (1 + math.exp(-sum));
  }
  /// Null until there are enough hours, with some drops and some good hours.
  static Risk? of(List<RiskSample> all) {
    // Older hours would count less than one percent.
    final samples = all.sublist(math.max(0, all.length - 400));
    final count = samples.where((one) => one.drop).length;
    return samples.length < least || count < drops || samples.length - count < drops ? null : Risk._(_train(samples), samples);
  }
  /// Newton's method. The penalty keeps the weights small while little is known.
  static List<double> _train(List<RiskSample> samples) {
    var weights = List.filled(_size, 0.0);
    final inputs = [for (final one in samples) _inputs(one.hour.start.hour, one.study, one.idle)];
    for (var step = 0; step < 15; step++) {
      final matrix = [for (var i = 0; i < _size; i++) [for (var j = 0; j < _size; j++) i == j ? i == 0 ? .2 : .8 : 0.0]];
      final side = [for (var i = 0; i < _size; i++) -matrix[i][i] * weights[i]];
      for (final (n, x) in inputs.indexed) {
        final share = _share(weights, x), counts = math.pow(.5, (samples.length - 1 - n) / _half);
        for (var i = 0; i < _size; i++) {
          side[i] += counts * ((samples[n].drop ? 1 : 0) - share) * x[i];
          for (var j = 0; j < _size; j++) { matrix[i][j] += counts * share * (1 - share) * x[i] * x[j]; }
        }
      }
      final change = _solve(matrix, side);
      weights = [for (var i = 0; i < _size; i++) weights[i] + change[i].clamp(-2.0, 2.0)];
      if (change.every((one) => one.abs() < 1e-6)) break;
    }
    return weights;
  }
  static List<double> _solve(List<List<double>> a, List<double> b) {
    // The matrix is positive, so no rows have to change places.
    for (var i = 0; i < _size; i++) {
      for (var row = i + 1; row < _size; row++) {
        final factor = a[row][i] / a[i][i];
        for (var j = i; j < _size; j++) { a[row][j] -= factor * a[i][j]; }
        b[row] -= factor * b[i];
      }
    }
    final x = List.filled(_size, 0.0);
    for (var i = _size - 1; i >= 0; i--) {
      var sum = b[i];
      for (var j = i + 1; j < _size; j++) { sum -= a[i][j] * x[j]; }
      x[i] = sum / a[i][i];
    }
    return x;
  }
  /// Nothing is ever sure. At a time without any hours nearby little is known, so the chance goes towards the share of all drops.
  double at(int hour, int study, int idle) => _guarded(_weights, _samples, hour, study, idle);
  static double _guarded(List<double> weights, List<RiskSample> samples, int hour, int study, int idle) {
    var near = 0.0, drops = 0;
    for (final one in samples) {
      final far = (one.hour.start.hour - hour).abs(), distance = math.min(far, 24 - far);
      near += math.exp(-distance * distance / 2.0);
      if (one.drop) drops++;
    }
    final known = near / (near + 2);
    return (known * _share(weights, _inputs(hour, study, idle)) + (1 - known) * drops / samples.length).clamp(.02, .95);
  }

  /// How much better the predictions were than a guess from the number of drops alone. Each of the last hours was predicted only
  /// from the hours before it. The distance is the mean square (Brier score). Null while too few hours could be predicted.
  double? get gain {
    double own = 0, guess = 0;
    var count = 0;
    for (var i = math.max(least, _samples.length - 40); i < _samples.length; i++) {
      final before = _samples.sublist(0, i), drops = before.where((one) => one.drop).length;
      if (drops == 0 || drops == i) continue;
      final one = _samples[i], real = one.drop ? 1 : 0;
      own += math.pow(_guarded(_train(before), before, one.hour.start.hour, one.study, one.idle) - real, 2);
      guess += math.pow(drops / i - real, 2);
      count++;
    }
    return count < 5 || guess == 0 ? null : 1 - own / guess;
  }
}

/// What the answers say about the causes and about what helps.
class Causes {
  final Map<String, Answer> answers;
  final List<Did> did;
  const Causes(this.answers, [this.did = const []]);

  /// The likely causes at this time of the day, the first one first. All shares together are 1. Without answers hunger and
  /// other things come first. An answer counts more, the closer its hour is (kernel weights).
  List<(Cause, double)> at(DateTime time, {bool paused = false}) {
    final meal = time.hour >= 11 && time.hour < 14 || time.hour >= 17 && time.hour < 20;
    final scores = {for (final cause in Cause.values) cause: switch (cause) { Cause.hunger => meal ? 3.0 : 2.0, Cause.busy => paused ? 3.5 : 2.0, _ => .5 }};
    for (final MapEntry(:key, value: answer) in answers.entries) {
      final found = {for (final help in answer.helped) ?help.cause};
      final hour = int.parse(key.substring(11)), far = (hour - time.hour).abs(), distance = math.min(far, 24 - far);
      final days = math.max(0, time.difference(DateTime.parse(key.substring(0, 10))).inDays);
      for (final cause in found) {
        scores[cause] = scores[cause]! + 2 / found.length * math.exp(-distance * distance / 8) * (answer.paused == paused ? 1 : .5) * math.pow(.5, days / 30);
      }
    }
    // What was recorded counts more than the time of the day.
    Iterable<Did> lately(Activity what, int hours) => did.where((one) => one.what == what && one.from.isBefore(time) && time.difference(one.to).inMinutes < hours * 60);
    if (lately(Activity.eating, 3).isNotEmpty) { scores[Cause.hunger] = scores[Cause.hunger]! * .3; }
    else if (lately(Activity.eating, 48).isNotEmpty && lately(Activity.eating, 5).isEmpty) { scores[Cause.hunger] = scores[Cause.hunger]! + 1.5; }
    if (lately(Activity.working, 2).isNotEmpty || lately(Activity.other, 2).isNotEmpty) { scores[Cause.busy] = scores[Cause.busy]! + 2; scores[Cause.tired] = scores[Cause.tired]! + 1; }
    final sum = scores.values.reduce((a, b) => a + b);
    return [for (final MapEntry(:key, :value) in scores.entries) (key, value / sum)]..sort((a, b) => b.$2.compareTo(a.$2));
  }

  /// How often each cause was behind a drop, the most frequent one first.
  List<(Cause, int)> get counts => [for (final cause in Cause.values)
    if (answers.values.where((one) => one.helped.any((help) => help.cause == cause)).length case final count when count > 0) (cause, count)]..sort((a, b) => b.$2.compareTo(a.$2));

  /// What each kind of help brought: the percent of the normal performance that came back in an hour, the best one first. A help
  /// with few answers is pulled to the mean of all (shrinkage).
  List<({Help help, double gain, int count})> get helps {
    double gain(Answer one) => math.max(0, one.after - one.before) / one.hours;
    final all = answers.values.where((one) => one.helped.isNotEmpty);
    if (all.isEmpty) return const [];
    final mean = all.fold(0.0, (sum, one) => sum + gain(one)) / all.length;
    return [for (final help in Help.values) if ([for (final one in all) if (one.helped.contains(help)) gain(one)] case final own when own.isNotEmpty)
      (help: help, gain: (own.fold(0.0, (sum, one) => sum + one) + 2 * mean) / (own.length + 2), count: own.length)]..sort((a, b) => b.gain.compareTo(a.gain));
  }

  /// What to do against the likely cause, and what helped best so far.
  String advice(DateTime time, {bool paused = false}) {
    final cause = at(time, paused: paused).first.$1;
    final best = helps.where((one) => one.count >= 2 && one.help.cause != null).firstOrNull;
    return [cause.advice, if (best != null && best.help.cause != cause) 'So far this helped most: ${best.help.title.toLowerCase()}.'].join(' ');
  }
}

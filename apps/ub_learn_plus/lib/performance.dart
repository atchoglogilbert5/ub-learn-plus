import 'dart:math' as math;
import 'effort.dart';
import 'performance_model.dart';
import 'points.dart';
import 'progress_store.dart';
import 'usage.dart';

/// The learning work of every hour in hundredths of an average concept: by local day, device and hour, like the [Usage].
typedef Work = Map<String, Map<String, Map<int, int>>>;

/// What helped to come back after weak hours, or after a pause. [hours] is how long that took. [before] and [after] are the
/// performance in percent of the normal one. The numbers are stored with the answer, so it stays true when the normal changes.
typedef Answer = ({bool paused, int hours, int before, int after, List<Help> helped, int updated});

/// Everything that is stored for the performance. It lies on the phone and in the private progress repository, nowhere else.
/// [since] is the time of the first stored work. The answers are kept by the hour in which the performance dropped (`2026-12-31T14`).
typedef Performance = ({int since, Work work, Map<String, Answer> answers, Map<String, Spell> doing});
const Performance noPerformance = (since: 0, work: {}, answers: {}, doing: {});
/// An activity from its start to its end, in milliseconds. Without an end it is still going on, and it was deleted if both are the same.
typedef Spell = ({Activity what, int from, int? to, int updated});
String spellKey(Activity what, int from) => '$from ${what.name}';

String hourKey(DateTime hour) => '${dayKey(hour)}T${'${hour.hour}'.padLeft(2, '0')}';
DateTime hourOf(DateTime time, [int later = 0]) => DateTime(time.year, time.month, time.day, time.hour + later);

Map<String, dynamic> performanceToJson(Performance value) => {
  'since': value.since,
  'work': {for (final day in value.work.keys.toList()..sort()) day: {
    for (final device in value.work[day]!.keys.toList()..sort()) device: {for (final hour in value.work[day]![device]!.keys.toList()..sort()) '$hour': value.work[day]![device]![hour]}}},
  'answers': {for (final key in value.answers.keys.toList()..sort()) key: switch (value.answers[key]!) {
    final one => {'paused': one.paused, 'hours': one.hours, 'before': one.before, 'after': one.after, 'helped': [for (final help in one.helped) help.name], 'updatedAt': one.updated}}},
  'doing': {for (final key in value.doing.keys.toList()..sort()) key: switch (value.doing[key]!) {
    final one => {'what': one.what.name, 'from': one.from, 'to': one.to, 'updatedAt': one.updated}}},
};

/// Throws a [FormatException] for damaged data.
Performance performanceFromJson(Object? json) {
  Never bad() => throw const FormatException('Invalid performance');
  Map<String, dynamic> map(Object? value) => value is Map<String, dynamic> ? value : bad();
  int number(Object? value) => value is int && value >= 0 ? value : bad();
  String key(String text, String pattern) => RegExp(pattern).hasMatch(text) ? text : bad();
  const day = r'^\d{4}-\d\d-\d\d';
  final all = map(json);
  return (since: number(all['since']), work: {
    for (final MapEntry(key: date, value: devices) in map(all['work']).entries) key(date, '$day\$'): {
      for (final MapEntry(key: device, value: hours) in map(devices).entries) device: {
        for (final MapEntry(key: hour, :value) in map(hours).entries) int.parse(key(hour, r'^(1?\d|2[0-3])$')): number(value)}},
  }, answers: {
    for (final MapEntry(key: from, :value) in map(all['answers']).entries) key(from, '${day}T([01]\\d|2[0-3])\$'): switch (map(value)) {
      {'paused': final bool paused, 'helped': final List helped} && final one => (paused: paused, hours: math.max(1, number(one['hours'])),
        before: number(one['before']), after: number(one['after']),
        // A newer version may know more kinds of help.
        helped: [for (final name in helped) ?Help.values.where((help) => help.name == name).firstOrNull], updated: number(one['updatedAt'])),
      _ => bad(),
    },
  }, doing: {
    for (final MapEntry(:key, :value) in map(all['doing'] ?? const <String, dynamic>{}).entries)
      if (map(value)['what'] case final String what) if (Activity.values.where((one) => one.name == what).firstOrNull case final what?)
        key: (what: what, from: number(value['from']), to: value['to'] == null ? null : number(value['to']), updated: number(value['updatedAt'])),
  });
}

/// The work of a device only grows, and the newer answer wins.
Performance mergePerformance(Performance a, Performance b) => (
  since: a.since == 0 ? b.since : b.since == 0 ? a.since : math.min(a.since, b.since),
  work: {for (final day in {...a.work.keys, ...b.work.keys}) day: {
    for (final device in {...?a.work[day]?.keys, ...?b.work[day]?.keys}) device: {
      for (final hour in {...?a.work[day]?[device]?.keys, ...?b.work[day]?[device]?.keys}) hour: math.max(a.work[day]?[device]?[hour] ?? 0, b.work[day]?[device]?[hour] ?? 0)}}},
  answers: {...a.answers, for (final MapEntry(:key, :value) in b.answers.entries) if (value.updated > (a.answers[key]?.updated ?? -1)) key: value},
  doing: {...a.doing, for (final MapEntry(:key, :value) in b.doing.entries) if (value.updated > (a.doing[key]?.updated ?? -1)) key: value},
);

Performance withWork(Performance old, String device, DateTime at, double effort) {
  final day = dayKey(at), hours = old.work[day]?[device];
  return (since: old.since == 0 ? at.millisecondsSinceEpoch : old.since, answers: old.answers, doing: old.doing, work: {...old.work, day: {...?old.work[day],
    device: {...?hours, at.hour: (hours?[at.hour] ?? 0) + (effort * 100).round()}}});
}

/// How an hour went. Only a full hour of learning is compared with the normal one. [part] is an hour with only a little
/// learning in it, [pause] is an empty hour between two others, and [none] is free time. They say nothing about the performance.
enum HourState { none, pause, part, drop, normal, peak }

/// The normal performance of one person: the median of the last hours, and how far the hours usually lie from it (the median
/// of the distances, MAD). A few unusual hours change neither.
class Normal {
  static const least = 5, most = 40;
  final double middle, spread;
  const Normal._(this.middle, this.spread);
  static double median(Iterable<double> values) {
    final all = [...values]..sort();
    return all.length.isOdd ? all[all.length ~/ 2] : (all[all.length ~/ 2 - 1] + all[all.length ~/ 2]) / 2;
  }
  /// Null before the fifth hour.
  static Normal? of(List<double> hours) {
    if (hours.length < least) return null;
    final middle = median(hours);
    if (middle <= 0) return null;
    // 1.4826 makes the MAD as large as a standard deviation.
    return Normal._(middle, 1.4826 * median(hours.map((one) => (one - middle).abs())));
  }
  /// A break of a quarter of an hour takes away 25 percent at most, so it is never a drop.
  double get low => math.min(.7 * middle, middle - spread).clamp(.25 * middle, middle);
  double get high => math.max(1.3 * middle, middle + spread);
}

/// One hour of the clock. Its performance is the work in it divided by one hour, so an hour without work simply has 0.
class LearnHour {
  final DateTime start;
  /// In average concepts.
  final double work;
  /// The seconds of learning.
  final int active;
  /// Whether it was over and had enough learning to be compared.
  final bool full;
  final HourState state;
  /// What was normal at that time.
  final Normal? normal;
  const LearnHour(this.start, this.work, this.active, this.full, this.state, this.normal);
  bool get learned => active >= 600;
  /// Compared with the normal performance: 1 is normal.
  double get ratio => normal == null ? 1 : work / normal!.middle;
}

/// Weak hours or a pause, from the first one to the hour that was normal again. [back] is null as long as there was none.
class Slump {
  final DateTime from;
  final DateTime? back;
  final bool paused;
  /// The performance before and after, in percent of the normal one.
  final int before, after;
  const Slump(this.from, this.back, this.paused, this.before, this.after);
  String get key => hourKey(from);
  int get hours => math.max(1, (back ?? from).difference(from).inMinutes ~/ 60);
}

/// Everything that the stored hours say about the performance.
class Insight {
  final DateTime now;
  final int trackingSince;
  final Map<String, Answer> answers;
  /// What was done, in the order of the time.
  final List<Did> did;
  /// All hours from the first one with learning to the current one.
  final List<LearnHour> hours;
  final Normal? normal;
  final List<Slump> slumps;
  Insight._(this.now, this.trackingSince, this.answers, this.did, this.hours, this.normal, this.slumps);

  factory Insight.of(ProgressStore store, DateTime now) {
    final data = store.performance.value;
    return Insight.from(data, store.usage.value, workBefore(store, data.since), now);
  }

  /// [before] is work from the time when it was not stored yet.
  factory Insight.from(Performance data, Usage usage, List<(DateTime, double)> before, DateTime now) {
    final did = didOf(data.doing, now), work = <DateTime, double>{}, active = <DateTime, int>{};
    for (final MapEntry(key: day, value: devices) in data.work.entries) {
      final date = DateTime.parse(day);
      for (final hours in devices.values) { for (final MapEntry(key: hour, :value) in hours.entries) { work.update(hourOf(date, hour), (sum) => sum + value / 100, ifAbsent: () => value / 100); } }
    }
    for (final (time, effort) in before) { work.update(hourOf(time), (sum) => sum + effort, ifAbsent: () => effort); }
    for (final MapEntry(key: day, value: devices) in usage.entries) {
      final date = DateTime.parse(day);
      for (final use in devices.values) { for (final MapEntry(key: hour, :value) in use.hours.entries) { active.update(hourOf(date, hour), (sum) => sum + value, ifAbsent: () => value); } }
    }
    final current = hourOf(now), times = active.keys.where((time) => !time.isAfter(current));
    if (times.isEmpty) return Insight._(now, data.since, data.answers, did, const [], null, const []);
    final starts = [for (var time = times.reduce((a, b) => a.isBefore(b) ? a : b); !time.isAfter(current); time = hourOf(time, 1)) time];
    bool learned(int i) => i >= 0 && i < starts.length && (active[starts[i]] ?? 0) >= 600;
    // A full hour has at least half an hour of learning, or learning in the hours before and after it.
    bool full(int i) => starts[i] != current && ((active[starts[i]] ?? 0) >= 1800 || learned(i) && learned(i - 1) && learned(i + 1));
    final past = <double>[], rated = [for (var i = 0; i < starts.length; i++) if (full(i)) work[starts[i]] ?? 0.0];
    // The first hours are compared with each other.
    final first = Normal.of(rated.take(Normal.least).toList());
    var normal = first;
    final hours = <LearnHour>[];
    for (final (i, start) in starts.indexed) {
      final done = work[start] ?? 0, seconds = active[start] ?? 0;
      if (full(i)) {
        past.add(done);
        normal = Normal.of(past.sublist(math.max(0, past.length - Normal.most))) ?? first;
      }
      HourState compared() => normal == null ? HourState.part : done < normal.low ? HourState.drop : done > normal.high ? HourState.peak : HourState.normal;
      hours.add(LearnHour(start, done, seconds, full(i), full(i) ? compared()
        // The current hour is not over, but it can already be a good one.
        : start == current && normal != null && done >= normal.middle ? compared()
        : seconds > 0 || done > 0 ? HourState.part
        : [for (var far = 1; far <= 4; far++) far].any((back) => learned(i - back) && [for (var on = 1; on <= 4 - back + 1; on++) on].any((on) => learned(i + on))) ? HourState.pause
        : HourState.none, normal));
    }
    return Insight._(now, data.since, data.answers, did, hours, normal, _slumps(hours, did, now));
  }

  static List<Did> didOf(Map<String, Spell> doing, DateTime now) => [
    for (final MapEntry(:key, value: one) in doing.entries) if (one.from != one.to)
      if (DateTime.fromMillisecondsSinceEpoch(one.from) case final from when !from.isAfter(now))
        if (from.add(Duration(hours: one.what.most)) case final last)
          if (one.to == null ? now : DateTime.fromMillisecondsSinceEpoch(one.to!) case final to)
            (key: key, what: one.what, from: from, to: to.isAfter(last) ? last : to, running: one.to == null && now.isBefore(last)),
  ]..sort((a, b) => a.from.compareTo(b.from));
  Iterable<Did> get doingNow => did.where((one) => one.running);
  /// What was done in this time, as the kind of help that it can have been.
  Set<Help> helpIn(DateTime from, DateTime to) => {for (final one in did) if (one.from.isBefore(to) && one.to.isAfter(from)) one.what.help};
  /// The performance in the two hours after each activity, with the number of these hours. Few of them say little.
  late final List<({Activity what, double ratio, int count})> after = [for (final what in Activity.values)
    if ([for (final hour in rated) if (did.any((one) => one.what == what && !one.running && !hour.start.isBefore(hourOf(one.to)) && hour.start.difference(one.to).inMinutes < 120)) hour] case final all when all.length >= 2)
      (what: what, ratio: _shrunk(all)!, count: all.length)]..sort((a, b) => b.ratio.compareTo(a.ratio));

  /// Whether this person learns at this hour on at least every fourth day. An hour that is always free, such as lunch, is a
  /// normal break. With less than five days every hour counts.
  bool usual(int hour) => _usual(hours, now)(hour);
  static bool Function(int hour) _usual(List<LearnHour> hours, DateTime now) {
    final today = dayKey(now), days = <String>{}, counts = List.filled(24, 0);
    for (final one in hours) {
      if (!one.learned || dayKey(one.start) == today) continue;
      days.add(dayKey(one.start));
      counts[one.start.hour]++;
    }
    return (hour) => days.length < 5 || counts[hour % 24] / days.length >= .25;
  }

  static List<Slump> _slumps(List<LearnHour> hours, List<Did> did, DateTime now) {
    final usual = _usual(hours, now);
    // A pause with a known reason is no question.
    bool known(DateTime hour) => did.any((one) => one.from.isBefore(hour.add(const Duration(minutes: 30))) && one.to.isAfter(hour.add(const Duration(minutes: 30))));
    final result = <Slump>[];
    var weak = <LearnHour>[], free = 0;
    void close(LearnHour? back) {
      final drops = weak.where((one) => one.state == HourState.drop), counted = drops.isEmpty ? weak : drops;
      int percent(double ratio) => (ratio * 100).round();
      // A pause before the first weak hour is no part of it.
      result.add(Slump(counted.first.start, back?.start, drops.isEmpty, percent(counted.fold(0.0, (sum, one) => sum + one.ratio) / counted.length), percent(back?.ratio ?? 0)));
      weak = [];
    }
    for (final hour in hours) {
      free = hour.active > 0 ? 0 : free + 1;
      switch (hour.state) {
        case HourState.drop: weak.add(hour);
        case HourState.pause: if (hour.normal != null && usual(hour.start.hour) && !known(hour.start)) weak.add(hour);
        case HourState.normal || HourState.peak: if (weak.isNotEmpty) close(hour);
        // After a long time it is a new day, and nobody knows what helped.
        case HourState.none: if (weak.isNotEmpty && free > 16) close(null);
        case HourState.part:
      }
    }
    if (weak.isNotEmpty) close(null);
    return result;
  }

  late final List<LearnHour> rated = [for (final one in hours) if (one.full) one];
  LearnHour? get current => hours.lastOrNull;
  /// The last hour that was over.
  LearnHour? get last => hours.length < 2 ? null : hours[hours.length - 2];
  List<LearnHour> on(DateTime day) => [for (final one in hours) if (dayKey(one.start) == dayKey(day)) one];
  /// Weak hours that are not over yet.
  Slump? get open => switch (slumps.lastOrNull) { final one? when one.back == null && hourOf(now).difference(one.from).inHours <= 16 => one, _ => null };
  /// The last time that the performance came back, if nobody said yet what helped. Nobody remembers that after a day.
  Slump? get unanswered => switch (slumps.where((one) => one.back != null).lastOrNull) {
    final one? when !answers.containsKey(one.key) && now.difference(one.back!).inHours < 24 => one, _ => null };

  /// The mean performance of each day with full hours, in average concepts an hour.
  late final List<(DateTime, double)> days = () {
    final byDay = <String, List<LearnHour>>{};
    for (final one in rated) { byDay.putIfAbsent(dayKey(one.start), () => []).add(one); }
    return [for (final all in byDay.values) (DateTime(all.first.start.year, all.first.start.month, all.first.start.day), all.fold(0.0, (sum, one) => sum + one.work) / all.length)];
  }();
  /// The last seven days compared with the seven before them: .12 is 12 percent more. Null without hours in both.
  late final double? change = () {
    final today = DateTime(now.year, now.month, now.day);
    double? mean(int from, int to) {
      final all = [for (final one in rated) if (DateTime(today.year, today.month, today.day - from) case final start when !one.start.isBefore(start) && one.start.isBefore(DateTime(today.year, today.month, today.day - to))) one.work];
      return all.length < 3 ? null : all.reduce((a, b) => a + b) / all.length;
    }
    return switch ((mean(6, -1), mean(13, 6))) { (final now?, final before?) when before > 0 => now / before - 1, _ => null };
  }();

  /// How good each hour of the day is, compared with the normal performance. Null where nothing was learned yet. Few hours say
  /// little, so their mean is pulled to 1 (shrinkage).
  late final List<double?> byHour = [for (var hour = 0; hour < 24; hour++) _shrunk(rated.where((one) => one.start.hour == hour))];
  static double? _shrunk(Iterable<LearnHour> all) => all.isEmpty ? null : (all.fold(0.0, (sum, one) => sum + one.ratio.clamp(0, 3)) + 1.5) / (all.length + 1.5);
  /// The hours of the day that had at least one peak, with their number.
  late final Map<int, int> peaks = () {
    final result = <int, int>{};
    for (final one in rated) { if (one.state == HourState.peak) result.update(one.start.hour, (count) => count + 1, ifAbsent: () => 1); }
    return result;
  }();
  LearnHour? get best => rated.isEmpty ? null : rated.reduce((a, b) => b.work > a.work ? b : a);

  static const leastForTimes = 10;
  /// The best times of the day to learn, the best one first: from this hour to that hour.
  late final List<(int, int)> goodTimes = () {
    final result = <(int, int)>[];
    if (rated.length < leastForTimes) return result;
    final left = {for (final (hour, value) in byHour.indexed) if (value != null && value > 1) hour: value};
    while (left.isNotEmpty && result.length < 2) {
      var from = left.entries.reduce((a, b) => b.value > a.value ? b : a).key, to = from + 1;
      left.remove(from);
      // The hours beside it belong to it if they are good too.
      while (to - from < 3 && (left.containsKey(to) || left.containsKey(from - 1))) {
        if ((left[to] ?? 0) >= (left[from - 1] ?? 0)) { left.remove(to++); } else { left.remove(--from); }
      }
      result.add((from, to));
    }
    return result;
  }();
  /// The hour of the day that is clearly the weakest one. One weak hour alone is no reason.
  late final int? weakTime = () {
    if (rated.length < leastForTimes) return null;
    final weak = [for (final (hour, value) in byHour.indexed) if (value != null && value < .85 && rated.where((one) => one.start.hour == hour).length >= 2) (hour, value)];
    return weak.isEmpty ? null : weak.reduce((a, b) => b.$2 < a.$2 ? b : a).$1;
  }();
  /// How good the first, second, third and every later hour without a break are.
  late final List<double?> byLength = [for (var length = 0; length < 4; length++) _shrunk(samples.where((one) => length == 3 ? one.study >= 3 : one.study == length).map((one) => one.hour))];

  /// The full hours with what was known before each of them began.
  late final List<RiskSample> samples = () {
    final result = <RiskSample>[];
    var study = 0, idle = 24;
    for (final one in hours) {
      if (one.full) result.add(RiskSample(one, study, idle));
      (study, idle) = one.learned ? (study + 1, 0) : (0, math.min(24, idle + 1));
    }
    return result;
  }();
  late final Risk? risk = Risk.of(samples);
  /// The chance that the performance drops in an hour that begins later today, if the learning goes on until then or begins then.
  double? riskAt(DateTime hour) {
    final ahead = hour.difference(hourOf(now)).inHours;
    var study = 0;
    for (final one in hours.reversed) { if (!one.learned) break; study++; }
    final learning = current?.learned ?? false, before = hours.reversed.takeWhile((one) => !one.learned).length;
    return risk?.at(hour.hour, learning ? study + ahead - 1 : 0, learning ? 0 : math.min(24, before + ahead - 1));
  }
  late final Causes causes = Causes(answers, did);
  /// The usual time until the performance is back, in hours. Null before the first time.
  double? get recovery {
    final all = [for (final one in slumps) if (one.back != null) one.hours.toDouble()];
    return all.isEmpty ? null : Normal.median(all);
  }
}

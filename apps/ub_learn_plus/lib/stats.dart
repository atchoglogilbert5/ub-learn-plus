import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:ub_content/ub_content.dart';
import 'look.dart';
import 'points.dart';
import 'progress.dart';
import 'progress_store.dart';
import 'unclear.dart';
import 'usage.dart';

/// 4800 seconds are `1 h 20 min`.
String spent(num seconds) {
  final minutes = (seconds / 60).round();
  return minutes < 60 ? '$minutes min' : minutes % 60 == 0 ? '${grouped(minutes ~/ 60)} h' : '${grouped(minutes ~/ 60)} h ${minutes % 60} min';
}
/// `1.5` stays, and `2.0` becomes `2`.
String average(double value) => value >= 10 || value == value.roundToDouble() ? grouped(value.round()) : value.toStringAsFixed(1);

/// Everything that the statistics say, calculated from the points and the time.
class Stats {
  /// From this many seconds a day counts as a day of learning.
  static const enough = 5 * 60;
  static const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  final Points points;
  final Usage usage;
  final DateTime now;
  Stats(this.points, this.usage, this.now);

  DateTime _ago(int days) => DateTime(now.year, now.month, now.day - days);
  late final Map<String, int> _days = {for (final MapEntry(:key, :value) in usage.entries)
    key: value.values.expand((use) => use.hours.values).fold(0, (sum, seconds) => sum + seconds)};
  int secondsOn(DateTime day) => _days[dayKey(day)] ?? 0;
  int pointsOn(DateTime day) => points.days[dayKey(day)] ?? 0;
  int get today => secondsOn(now);
  int get total => _days.values.fold(0, (sum, seconds) => sum + seconds);

  /// The seconds of today in each hour.
  late final List<int> hoursToday = [for (var hour = 0; hour < 24; hour++)
    (usage[dayKey(now)]?.values ?? const <DayUse>[]).fold(0, (sum, use) => sum + (use.hours[hour] ?? 0))];
  /// The last seven days, today at the end.
  late final List<(DateTime, int)> week = [for (var ago = 6; ago >= 0; ago--) (_ago(ago), secondsOn(_ago(ago)))];
  int get thisWeek => week.fold(0, (sum, day) => sum + day.$2);
  int get weekBefore => [for (var ago = 7; ago < 14; ago++) secondsOn(_ago(ago))].fold(0, (sum, seconds) => sum + seconds);

  /// The averages are about the last 30 days, or about the days since the first one with data.
  late final int span = () {
    final all = [...points.days.keys, ...usage.keys]..sort();
    if (all.isEmpty) return 1;
    final first = DateTime.parse(all.first);
    // In UTC every day has 24 hours.
    return (DateTime.utc(now.year, now.month, now.day).difference(DateTime.utc(first.year, first.month, first.day)).inDays + 1).clamp(1, 30);
  }();
  double _perDay(int Function(DateTime day) of) => [for (var ago = 0; ago < span; ago++) of(_ago(ago))].fold(0, (sum, value) => sum + value) / span;
  double _perWeek(int Function(DateTime day) of) => _perDay(of) * math.min(span, 7);
  double get pointsPerDay => _perDay(pointsOn);
  double get pointsPerWeek => _perWeek(pointsOn);
  double get timePerDay => _perDay(secondsOn);
  double get timePerWeek => _perWeek(secondsOn);

  bool learned(DateTime day) => secondsOn(day) >= enough || pointsOn(day) > 0;
  /// Days in a row. Today counts as soon as it is done, and until midnight it breaks nothing.
  late final int streak = () {
    var days = 0;
    for (var ago = learned(now) ? 0 : 1; learned(_ago(ago)); ago++) { days++; }
    return days;
  }();
  late final int longest = () {
    var best = 0, row = 0;
    DateTime? last;
    for (final key in ({...usage.keys, ...points.days.keys}.toList()..sort())) {
      final day = DateTime.parse(key);
      if (!learned(day)) continue;
      row = last != null && dayKey(DateTime(last.year, last.month, last.day + 1)) == key ? row + 1 : 1;
      last = day;
      best = math.max(best, row);
    }
    return best;
  }();
  int get daysLearned => {...usage.keys, ...points.days.keys}.where((key) => learned(DateTime.parse(key))).length;

  /// The hour of the day with the most time.
  int? get bestHour {
    final hours = List.filled(24, 0);
    for (final use in usage.values.expand((devices) => devices.values)) { use.hours.forEach((hour, seconds) => hours[hour] += seconds); }
    final most = hours.reduce(math.max);
    return most < 60 ? null : hours.indexOf(most);
  }
  (DateTime, int)? get bestDay {
    final most = _days.values.fold(0, math.max);
    return most < 60 ? null : (DateTime.parse(_days.keys.firstWhere((key) => _days[key] == most)), most);
  }
  /// The time by course, the longest first.
  late final List<(Course, int)> byCourse = () {
    final all = <String, int>{};
    for (final use in usage.values.expand((devices) => devices.values)) { use.courses.forEach((id, seconds) => all[id] = (all[id] ?? 0) + seconds); }
    return [for (final script in scripts.values) if ((all[script.course.id] ?? 0) >= 60) (script.course, all[script.course.id]!)]..sort((a, b) => b.$2.compareTo(a.$2));
  }();
}

/// The next aim after [value].
int nextGoal(int value, List<int> steps) => steps.firstWhere((step) => step > value, orElse: () => (value ~/ steps.last + 1) * steps.last);

/// The points, what they and the time say, and what comes next.
class StatsPage extends StatefulWidget {
  final ProgressStore store;
  const StatsPage(this.store, {super.key});
  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  @override
  void initState() {
    super.initState();
    UseCounter.flush();
  }

  static const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

  Widget _title(Look look, String text, [String? side]) => Padding(padding: const EdgeInsets.only(top: 30, bottom: 12),
    child: Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
      Expanded(child: Semantics(header: true, child: Text(text, style: TextStyle(color: look.ink, fontSize: 19, fontWeight: FontWeight.w700)))),
      if (side != null) Flexible(child: Text(side, textAlign: TextAlign.end, style: TextStyle(color: look.muted, fontSize: 13))),
    ]));
  Widget _card(Look look, Widget child, {EdgeInsets padding = const EdgeInsets.all(16)}) => Container(
    width: double.infinity, padding: padding, margin: const EdgeInsets.only(bottom: 10),
    decoration: BoxDecoration(color: look.dark ? const Color(0xff15191e) : const Color(0xfff2f5f8), borderRadius: BorderRadius.circular(14)),
    child: child);

  Widget _points(Look look, Stats stats) {
    final points = stats.points, poor = poorToday(points), share = pointsShare(points), learned = stats.learned(stats.now);
    final days = '${stats.streak} ${stats.streak == 1 ? 'day' : 'days'}';
    return _card(look, Row(children: [
      SizedBox.square(dimension: 104, child: CustomPaint(
        painter: PointsRing(share, track: look.line, color: share >= 1 ? look.done : look.accent),
        child: Center(child: SizedBox(width: 76, child: FittedBox(fit: BoxFit.scaleDown, child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(grouped(points.points), style: TextStyle(color: look.ink, fontSize: 26, height: 1.15, fontWeight: FontWeight.w700)),
          Text('/ ${grouped(points.total)} points', style: TextStyle(color: look.muted, fontSize: 13)),
        ])))))),
      const SizedBox(width: 18),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('+${grouped(pointsToday(points))} today', key: const ValueKey('points-today'),
          style: TextStyle(color: poor ? look.danger : look.done, fontSize: 21, fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(Icons.local_fire_department_rounded, size: 20, color: stats.streak > 0 ? look.wrong : look.muted),
          const SizedBox(width: 6),
          Expanded(child: Text(learned ? '$days in a row' : stats.streak > 0 ? '5 minutes keep your $days' : '5 minutes start a row of days',
            key: const ValueKey('streak'), style: TextStyle(color: look.ink, fontSize: 15, height: 1.35))),
        ]),
      ])),
    ]));
  }

  Widget _analysis(Look look, Stats stats) {
    final now = stats.thisWeek, change = now - stats.weekBefore, best = stats.bestDay;
    Widget line(IconData icon, Color color, String text) => Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, size: 21, color: color), const SizedBox(width: 12),
      Expanded(child: Text(text.replaceAllMapped(RegExp(r'(\d) (h|min)\b'), (one) => '${one[1]}\u00a0${one[2]}'), style: TextStyle(color: look.ink, fontSize: 15, height: 1.4))),
    ]));
    return _card(look, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10), Column(children: [
      if (stats.total < 60) line(Icons.timer_outlined, look.accent, 'Your time is counted from now on.')
      else ...[
        if (stats.weekBefore < 60) line(Icons.timer_outlined, look.accent, '${spent(now)} this week')
        else if (change.abs() < 60) line(Icons.trending_flat_rounded, look.accent, '${spent(now)} this week, same as before')
        else line(change > 0 ? Icons.trending_up_rounded : Icons.trending_down_rounded, change > 0 ? look.done : look.danger,
          '${spent(now)} this week, ${change > 0 ? '+' : '−'}${spent(change.abs())}'),
        if (stats.bestHour case final hour?) line(Icons.schedule_rounded, look.accent, 'Best time: $hour:00 – ${(hour + 1) % 24}:00'),
        if (best != null) line(Icons.emoji_events_outlined, look.okay, 'Best day: ${best.$1.day} ${_months[best.$1.month - 1]}, ${spent(best.$2)}'),
        if (stats.byCourse.firstOrNull case (final course, _)?) line(Icons.menu_book_rounded, look.accent, 'Most time: ${course.title}'),
      ],
    ]));
  }

  Widget _tiles(Look look, List<(String, String)> tiles) => LayoutBuilder(builder: (context, space) {
    final width = (space.maxWidth - 10) / 2;
    return Wrap(spacing: 10, runSpacing: 0, children: [for (final (value, label) in tiles) SizedBox(width: width, child: Semantics(
      label: '$label: $value', excludeSemantics: true, child: _card(look, padding: const EdgeInsets.fromLTRB(14, 13, 10, 12), Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(value, softWrap: false, style: TextStyle(color: look.ink, fontSize: 22, height: 1.2, fontWeight: FontWeight.w700))),
        const SizedBox(height: 3),
        Text(label, style: TextStyle(color: look.muted, fontSize: 13, height: 1.3)),
      ]))))]);
  });

  Widget _progress(Look look, String label, String value, double share, {Color? color}) => Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(child: Text(label, style: TextStyle(color: look.ink, fontSize: 14, height: 1.3))), const SizedBox(width: 12),
      Text(value, style: TextStyle(color: look.ink, fontSize: 14, height: 1.3, fontWeight: FontWeight.w600)),
    ]),
    const SizedBox(height: 7),
    ClipRRect(borderRadius: BorderRadius.circular(4), child: SizedBox(height: 7, child: Stack(children: [
      Positioned.fill(child: ColoredBox(color: look.line)),
      FractionallySizedBox(widthFactor: share.clamp(0, 1), heightFactor: 1, child: DecoratedBox(decoration: BoxDecoration(color: color ?? look.accent, borderRadius: BorderRadius.circular(4)))),
    ]))),
  ]));

  @override
  Widget build(BuildContext context) {
    final look = Look(context), store = widget.store;
    return Scaffold(
      backgroundColor: look.background,
      appBar: AppBar(title: const Text('Statistics'), backgroundColor: look.background, foregroundColor: look.ink, surfaceTintColor: Colors.transparent),
      body: SafeArea(top: false, child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 560), child: PointsBuilder(store.points, (context, points) => ValueListenableBuilder(
          valueListenable: store.usage, builder: (context, usage, _) {
            final stats = Stats(points, usage, pointsClock());
            final steps = [for (final script in scripts.values) CourseSteps(store, script)];
            final passed = steps.fold(0, (sum, one) => sum + one.passed + (one.finalTest ? 1 : 0)), tests = steps.fold(0, (sum, one) => sum + one.sections + 1);
            final results = [for (final script in scripts.values) for (var i = 0; i < script.sheets.length; i++) ...ExerciseResult.last(store, script, script.numberOf(i))];
            int count(Mastery mastery) => results.where((one) => one.mastery == mastery).length;
            final marks = [for (final script in scripts.values) ...marksOf(store.unclear(script.course)).values];
            final cleared = marks.where((one) => one.green.isNotEmpty).length, unclear = marks.where((one) => one.red.isNotEmpty).length;
            final hours = stats.total ~/ 3600, rowGoal = nextGoal(stats.streak, const [3, 7, 14, 30, 60, 100]), hourGoal = nextGoal(hours, const [1, 5, 10, 25, 50, 100]);
            final testGoal = math.min(tests, nextGoal(passed, const [1, 5, 10, 20, 30, 50]));
            final week = lastWeek(points);
            return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              _points(look, stats),
              _title(look, 'Analysis'),
              _analysis(look, stats),
              _title(look, 'Stats', stats.span == 1 ? 'today' : 'average of the last ${stats.span} days'),
              _tiles(look, [
                (average(stats.pointsPerDay), 'points per day'), (average(stats.pointsPerWeek), 'points per week'),
                (spent(stats.timePerDay), 'learning per day'), (spent(stats.timePerWeek), 'learning per week'),
              ]),
              _title(look, 'Data'),
              _card(look, _Bars(key: const ValueKey('use-today'), title: 'Learning today', total: spent(stats.today), full: 3600, lines: const [(1800, '30'), (3600, '60 min')],
                bars: [for (final (hour, seconds) in stats.hoursToday.indexed) (key: 'hour-$hour', label: hour % 6 == 0 ? '$hour' : '', value: seconds, says: '$hour:00 – ${hour + 1}:00: ${spent(seconds)}')])),
              _card(look, _Bars(key: const ValueKey('use-week'), title: 'Learning this week', total: spent(stats.thisWeek), now: 6,
                bars: [for (final (i, (day, seconds)) in stats.week.indexed) (key: 'use-${dayKey(day)}', label: i == 6 ? 'Today' : Stats.weekdays[day.weekday - 1], value: seconds, says: spent(seconds))], values: (seconds) => seconds < 60 ? '0' : seconds < 3600 ? '${(seconds / 60).round()} min' : '${(seconds / 3600).toStringAsFixed(1)} h')),
              _card(look, _Bars(key: const ValueKey('points-week'), title: 'Points this week', total: grouped(week.fold(0, (sum, day) => sum + day.$2)), now: 6,
                bars: [for (final (i, (day, earned)) in week.indexed) (key: 'day-${dayKey(day)}', label: i == 6 ? 'Today' : Stats.weekdays[day.weekday - 1], value: earned, says: '${grouped(earned)} points')], values: grouped)),
              _title(look, 'Next goals'),
              _card(look, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), Column(children: [
                _progress(look, 'Days in a row', '${stats.streak} / $rowGoal', stats.streak / rowGoal),
                _progress(look, 'Hours of learning', '$hours / $hourGoal', stats.total / 3600 / hourGoal),
                _progress(look, 'Tests passed', '$passed / $testGoal', testGoal == 0 ? 0 : passed / testGoal),
              ])),
              _title(look, 'Records'),
              _tiles(look, [
                ('${stats.longest} ${stats.longest == 1 ? 'day' : 'days'}', 'longest row of days'), (spent(stats.total), 'learning in total'),
                ('${stats.daysLearned}', stats.daysLearned == 1 ? 'day of learning' : 'days of learning'), ('$passed / $tests', 'tests passed'),
                ('$cleared', 'clear now'), ('$unclear', 'not clear yet'),
              ]),
              if (results.isNotEmpty) ...[
                _title(look, 'Exercises in your last tests'),
                _card(look, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), Column(children: [
                  for (final one in [Mastery.clear, Mastery.okay, Mastery.again]) _progress(look, one.label, '${count(one)}', count(one) / results.length, color: look.of(one)),
                ])),
              ],
              if (stats.byCourse.isNotEmpty) ...[
                _title(look, 'Time by course'),
                _card(look, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), Column(children: [
                  for (final (course, seconds) in stats.byCourse) _progress(look, course.title, spent(seconds), seconds / stats.byCourse.first.$2),
                ])),
              ],
            ]);
          })))),
      )),
    );
  }
}

typedef _Bar = ({String key, String label, int value, String says});

/// Columns of one kind of number. A tap on a column says its number.
class _Bars extends StatelessWidget {
  final String title, total;
  final List<_Bar> bars;
  /// The value that fills the whole height. Null for the highest one.
  final int? full, now;
  /// Thin lines at these values.
  final List<(int, String)> lines;
  /// The number above each column.
  final String Function(int value)? values;
  const _Bars({super.key, required this.title, required this.total, required this.bars, this.full, this.now, this.lines = const [], this.values});
  static const height = 120.0;
  @override
  Widget build(BuildContext context) {
    final look = Look(context), most = math.max(1, full ?? bars.map((bar) => bar.value).reduce(math.max)), narrow = bars.length > 7;
    Widget small(String text, Color color, [FontWeight? weight]) => FittedBox(fit: BoxFit.scaleDown, child: Text(text, softWrap: false,
      style: TextStyle(color: color, fontSize: 12, height: 1.3, letterSpacing: 0, fontWeight: weight)));
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
        Expanded(child: Text(title, style: TextStyle(color: look.ink, fontSize: 15, fontWeight: FontWeight.w600))),
        const SizedBox(width: 12),
        Text(total, style: TextStyle(color: look.ink, fontSize: 17, fontWeight: FontWeight.w700)),
      ]),
      const SizedBox(height: 16),
      Stack(clipBehavior: Clip.none, children: [
        for (final (value, label) in lines) Positioned(left: 0, right: 0, top: height * (1 - value / most) - 8, height: 16, child: Row(children: [
          Expanded(child: Container(height: 1, color: look.line)), const SizedBox(width: 6),
          SizedBox(width: 38, child: Align(alignment: Alignment.centerLeft, child: small(label, look.muted))),
        ])),
        Padding(padding: EdgeInsets.only(right: lines.isEmpty ? 0 : 44), child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          for (final (i, bar) in bars.indexed) Expanded(child: Tooltip(message: bar.says, triggerMode: TooltipTriggerMode.tap, excludeFromSemantics: true, child: Semantics(
            label: '${bar.label}: ${bar.says}', excludeSemantics: true, child: ColoredBox(color: Colors.transparent, child: Padding(
              padding: EdgeInsets.symmetric(horizontal: narrow ? 1 : 5), child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                if (values case final values?) Padding(padding: const EdgeInsets.only(bottom: 5), child: small(values(bar.value), bar.value == 0 ? look.muted : look.ink, FontWeight.w600)),
                SizedBox(height: height, child: Align(alignment: Alignment.bottomCenter, child: Container(key: ValueKey(bar.key), width: double.infinity,
                  // Without a value a thin line stays.
                  height: math.max(bar.value == 0 ? 2 : 4, height * math.min(1, bar.value / most)),
                  decoration: BoxDecoration(color: bar.value == 0 ? look.line : look.accent, borderRadius: BorderRadius.vertical(top: Radius.circular(narrow ? 2 : 4)))))),
                const SizedBox(height: 7),
                SizedBox(height: MediaQuery.textScalerOf(context).scale(12) * 1.3, child: OverflowBox(maxWidth: 60, child: small(bar.label, i == now ? look.ink : look.muted, i == now ? FontWeight.w600 : null))),
              ])))))),
        ])),
      ]),
    ]);
  }
}

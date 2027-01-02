import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'forecast.dart';
import 'look.dart';
import 'maths.dart';
import 'pace_panel.dart';
import 'performance.dart';
import 'performance_view.dart';
import 'performance_watch.dart';
import 'points.dart';
import 'progress_store.dart';
import 'usage.dart';

/// 4800 seconds are `1 h 20 min`.
String spent(num seconds) {
  final minutes = (seconds / 60).round();
  return minutes < 60 ? '$minutes min' : minutes % 60 == 0 ? '${grouped(minutes ~/ 60)} h' : '${grouped(minutes ~/ 60)} h ${minutes % 60} min';
}

/// The time of learning by hour and by day.
class Stats {
  final Usage usage;
  final DateTime now;
  Stats(this.usage, this.now);

  int get today => secondsOn(usage, now);
  /// The seconds of a day in each hour.
  List<int> hoursOn(DateTime day) => [for (var hour = 0; hour < 24; hour++)
    (usage[dayKey(day)]?.values ?? const <DayUse>[]).fold(0, (sum, use) => sum + (use.hours[hour] ?? 0))];
  /// The first day with a time of learning, or today.
  late final DateTime first = [for (final day in usage.keys) DateTime.parse(day), DateTime(now.year, now.month, now.day)].reduce((a, b) => b.isBefore(a) ? b : a);
  /// The last [count] days, today at the end.
  List<(DateTime, int)> last(int count) => [for (var ago = count - 1; ago >= 0; ago--)
    if (DateTime(now.year, now.month, now.day - ago) case final day) (day, secondsOn(usage, day))];
}

/// The page shows one subject at a time below the points, so that it is not one long row of diagrams.
enum StatsTab {
  today('Today'), times('Times'), drops('Drops'), analytics('Analytics'), data('Data');
  final String title;
  const StatsTab(this.title);
  /// The space between two parts of a subject. Inside of a part there is much less.
  static const space = 56.0;
}

/// The points, the day on which everything will be checked, and the time of learning on one day by its hours, in the last 7 and in the last 30 days.
class StatsPage extends StatefulWidget {
  final ProgressStore store;
  const StatsPage(this.store, {super.key});
  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  static const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  final _dayKey = GlobalKey(), _topKey = GlobalKey();
  final _scroll = ScrollController();
  StatsTab _tab = StatsTab.today;
  /// The day whose hours are shown. Null for today, also after midnight.
  DateTime? _day;
  @override
  void initState() {
    super.initState();
    UseCounter.flush();
  }
  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Another subject begins at its top, directly below the names.
  void _choose(StatsTab tab) {
    setState(() => _tab = tab);
    _scroll.jumpTo(math.min(_scroll.offset, _topKey.currentContext!.size!.height));
  }
  Widget _tabs(Look look) => Row(children: [for (final tab in StatsTab.values) if (tab == _tab case final on) Expanded(
    // A long name gets more room.
    flex: tab.title.length + 2,
    child: Semantics(button: true, selected: on, child: InkWell(key: ValueKey('tab-${tab.name}'), borderRadius: BorderRadius.circular(8), onTap: () => _choose(tab),
      child: SizedBox(height: 52, child: Center(child: FittedBox(fit: BoxFit.scaleDown, child: IntrinsicWidth(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(tab.title, softWrap: false, textAlign: TextAlign.center, style: TextStyle(color: on ? look.ink : look.muted, fontSize: 15, height: 1.3, letterSpacing: 0, fontWeight: on ? FontWeight.w700 : FontWeight.w500)),
        const SizedBox(height: 5),
        Container(height: 3, decoration: BoxDecoration(color: on ? look.accent : Colors.transparent, borderRadius: BorderRadius.circular(2))),
      ])))))))),
  ]);

  // From a column of the week or month to the hours of its day.
  void _open(DateTime day) {
    _show(day);
    Scrollable.ensureVisible(_dayKey.currentContext!, duration: const Duration(milliseconds: 250), alignment: .05, alignmentPolicy: ScrollPositionAlignmentPolicy.explicit);
  }
  void _show(DateTime day) => setState(() => _day = dayKey(day) == dayKey(pointsClock()) ? null : day);
  Future<void> _pick(DateTime day, Stats stats) async {
    final chosen = await showDatePicker(context: context, initialDate: day, firstDate: stats.first, lastDate: stats.now, initialEntryMode: DatePickerEntryMode.calendarOnly);
    if (chosen != null && mounted) _show(chosen);
  }

  /// The checks a day and an hour in large figures.
  Widget _rate(Look look, Forecast? forecast, double? hourly) {
    Widget number(String key, String value, String name, Color color) => Expanded(child: FittedBox(fit: BoxFit.scaleDown, child: Row(
      mainAxisSize: MainAxisSize.min, children: [
        Text(name, softWrap: false, style: TextStyle(color: look.muted, fontSize: 14, height: 1.3)),
        const SizedBox(width: 7),
        Text(value, key: ValueKey(key), softWrap: false, style: TextStyle(color: color, fontSize: 34, height: 1.2, fontWeight: FontWeight.w700, fontFeatures: const [FontFeature.tabularFigures()])),
      ])));
    return Row(children: [
      number('rate-day', forecast == null ? '0' : _pace(forecast.pace), 'checks / day', forecast == null ? look.danger : look.done),
      if (hourly != null) const SizedBox(width: 12),
      if (hourly != null) number('rate-hour', _pace(hourly), 'checks / hour', look.accent),
    ]);
  }

  /// When everything will be checked, from the checks and the time so far.
  Widget _graduation(Look look, Checks checks, Forecast? forecast, double? hourly) {
    final day = forecast?.date(forecast.pace), days = forecast?.days(forecast.pace);
    final result = forecast == null ? '' : forecast.left == 0 ? 'Done' : day == null ? 'In over 10 years' : _full(day);
    // Early and late, from the simulation. In the first two days from a rough guess.
    final runs = forecast == null ? null : Futures.of(forecast);
    final early = runs?.at(.1) ?? forecast?.days(forecast.fast), late = runs?.at(.9) ?? forecast?.days(forecast.slow);
    Widget fact(String value, String name) => Expanded(child: Column(children: [
      FittedBox(fit: BoxFit.scaleDown, child: Text(value, softWrap: false, style: TextStyle(color: look.ink, fontSize: 17, height: 1.3, fontWeight: FontWeight.w700))),
      FittedBox(fit: BoxFit.scaleDown, child: Text(name, softWrap: false, style: TextStyle(color: look.muted, fontSize: 12, height: 1.3))),
    ]));
    return Column(key: const ValueKey('graduation'), crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text('Curriculum Completion (Graduation)', style: TextStyle(color: look.muted, fontSize: 16, height: 1.3, fontWeight: FontWeight.w600)),
      if (result.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 2), child: Text(result, key: const ValueKey('graduation-day'),
        style: TextStyle(color: look.done, fontSize: 26, height: 1.3, fontWeight: FontWeight.w700))),
      const SizedBox(height: 12),
      if (forecast == null) Text('Check your first concept to see the day on which all ${grouped(checks.total)} are green.', style: TextStyle(color: look.muted, fontSize: 14, height: 1.4))
      else ...[
        ForecastChart(forecast, _full, early: early ?? 3650, late: late ?? Futures.longest),
        if (forecast.left > 0) ...[
          const SizedBox(height: 14),
          Row(children: [
            fact(grouped(forecast.left), 'to check'),
            if (days != null) fact(grouped(days), days == 1 ? 'day' : 'days'),
            if (hourly != null) fact('${grouped(math.max(1, (forecast.left / hourly).round()))} h', 'of learning'),
          ]),
          if (early != null) _note(look, _range(forecast, early, late)),
        ],
      ],
    ]);
  }
  /// Each book alone, with the same pace.
  Widget _books(Look look, Checks checks, Forecast forecast) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    for (final MapEntry(key: course, value: count) in checks.left.entries) Padding(key: ValueKey('book-${course.id}'), padding: const EdgeInsets.symmetric(vertical: 5), child: Row(children: [
      Expanded(flex: 4, child: Text(course.title, style: TextStyle(color: look.ink, fontSize: 14, height: 1.3))),
      Expanded(flex: 3, child: Text(count == 0 ? '' : '${grouped(count)} left', textAlign: TextAlign.end, style: TextStyle(color: look.muted, fontSize: 13, height: 1.3))),
      const SizedBox(width: 10),
      Expanded(flex: 3, child: Text(switch (forecast.days(forecast.pace, count)) { 0 => 'Done', 1 => '1 day', null => '–', final days => '${grouped(days)} days' }, textAlign: TextAlign.end,
        style: TextStyle(color: count == 0 ? look.done : look.ink, fontSize: 14, height: 1.3, fontWeight: FontWeight.w600))),
    ])),
  ]);
  Widget _note(Look look, String text) => Padding(padding: const EdgeInsets.only(top: 10), child: Text(text, textAlign: TextAlign.center, style: TextStyle(color: look.muted, fontSize: 13, height: 1.35)));
  /// From the early to the late day, both as days from today.
  String _range(Forecast forecast, int early, int? late) => late == null || late > 3650 ? 'Not before ${_full(forecast.after(early))}' : '${_full(forecast.after(early))} – ${_full(forecast.after(late))}';

  /// The methods behind the forecast: each one with its name, and its way and its result as diagrams.
  List<Widget> _maths(Look look, Forecast forecast, List<(double, double)> learned) {
    Widget part(String key, String name, List<Widget> plots, [String? note]) => Column(key: ValueKey(key), crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(name, style: TextStyle(color: look.ink, fontSize: 16, height: 1.3, fontWeight: FontWeight.w700)),
      for (final (i, plot) in plots.indexed) Padding(padding: EdgeInsets.only(top: i == 0 ? 12 : 26), child: plot),
      if (note != null) _note(look, note),
    ]);
    final line = Regression.of(learned), runs = Futures.of(forecast), pace = forecast.pace, days = forecast.days(pace), means = forecast.means;
    final hours = learned.fold(.1, (most, one) => math.max(most, one.$1)) * 1.06, most = learned.fold(1.0, (most, one) => math.max(most, one.$2));
    // The line of the mean can go higher than every column, because today is not over yet.
    final count = means.length, highest = math.max(1.0, [...forecast.counts, ...means].reduce(math.max)), steepest = math.max(most, line?.at(hours) ?? 0);
    const shown = 30, times = [(.5, '30 min'), (1.0, '1 h'), (1.5, '1.5 h'), (2.0, '2 h')];
    return [
      part('maths-simulation', 'Monte Carlo simulation', runs == null ? const [] : _futures(forecast, runs),
        runs == null ? forecast.counts.length < 3 ? 'Starts on day 3' : 'Too few checks a day' : null),
      part('maths-smoothing', 'Exponential smoothing', [
        Plot('Checks each day', right: count.toDouble(), top: highest * 1.08, wide: 1,
          columns: [for (final (i, one) in forecast.counts.indexed) (i + .5, one.toDouble())], curve: [for (final (i, one) in means.indexed) (i + .5, one)],
          high: '${highest.round()} ${highest.round() == 1 ? 'check' : 'checks'}', from: count == 1 ? '' : _date(forecast.dayOf(0)), to: 'Today'),
        // A day counts less, the longer it is ago.
        Plot('How much a day counts', right: shown.toDouble(), top: 1.08, wide: 1, columns: [for (var i = 0; i < shown; i++) (i + .5, math.pow(.5, (shown - 1 - i) / Forecast.half).toDouble())],
          high: '100 %', from: '$shown days ago', to: 'Today'),
        // What is left, divided by the checks a day.
        if (days != null && days > 0) Plot('More checks a day, fewer days', right: 3, top: 2.4, curve: [for (var x = 1 / 2.4; x <= 3.01; x += .05) (x, 1 / x)],
          points: [(x: 1, y: 1, text: '${_pace(pace)} / day = ${grouped(days)} ${days == 1 ? 'day' : 'days'}', above: true)], from: '0 / day', to: '${_pace(pace * 3)} / day'),
      ]),
      part('maths-regression', 'Linear regression', [
        if (line != null) Plot('Each dot is a day', right: hours, top: steepest * 1.12, dots: learned, curve: [(0, line.at(0)), (hours, line.at(hours))],
          high: '${steepest.round()} ${steepest.round() == 1 ? 'check' : 'checks'}', from: '0 h', to: '${hours.toStringAsFixed(1)} h'),
        if (line != null && line.slope > 0) Plot('Checks for your time', right: times.length.toDouble(), top: math.max(1, line.at(times.last.$1)), wide: .62,
          columns: [for (final (i, (time, _)) in times.indexed) (i + .5, math.max(0, line.at(time)))], labels: [for (final (time, name) in times) (_pace(math.max(0, line.at(time))), name)]),
      ], line == null ? 'Starts after 3 days of learning' : line.slope > 0 ? null : 'More hours did not give more checks yet'),
    ];
  }
  /// The ways of some random futures, when all of them end, and the chance to be done by a day.
  List<Widget> _futures(Forecast forecast, Futures runs) {
    final columns = runs.columns(), tallest = columns.counts.reduce(math.max), first = columns.from, last = first + columns.counts.length * columns.wide;
    final step = math.max(1, last ~/ 60);
    PlotPoint chance(double share) => (x: runs.at(share) - first + .0, y: share, text: '${(share * 100).round()} %: ${_date(forecast.after(runs.at(share)))}', above: false);
    return [
      Plot('${Futures.drawn} of ${grouped(Futures.runs)} random futures', right: last.toDouble(), top: forecast.left * 1.02, mark: runs.at(.5).toDouble(),
        paths: [for (final path in runs.paths) [for (var day = 0; day < path.length - 1 && day <= last; day += step) (day.toDouble(), path[day]), if (path.length - 1 <= last) (path.length - 1.0, path.last)]],
        high: 'All done', from: 'Today', to: _full(forecast.after(last))),
      Plot('The day they end', right: (last - first).toDouble(), top: tallest * 1.08, wide: columns.wide.toDouble(),
        columns: [for (final (i, one) in columns.counts.indexed) ((i + .5) * columns.wide, one.toDouble())],
        area: (runs.at(.1) - first + .0, runs.at(.9) - first + 1.0), mark: runs.at(.5) - first + .5,
        from: _full(forecast.after(first)), to: _full(forecast.after(last - 1))),
      if (last - first > 2) Plot('Your chance to be done', right: (last - first).toDouble(), top: 1.04, curve: [for (var day = first; day <= last; day += math.max(1, (last - first) ~/ 60)) (day - first + .0, runs.doneBy(day))],
        points: [chance(.5), chance(.9)], high: '100 %', from: _full(forecast.after(first)), to: _full(forecast.after(last - 1))),
    ];
  }
  static String _pace(double pace) => pace < 10 ? pace.toStringAsFixed(1) : '${pace.round()}';
  String _full(DateTime day) => '${_date(day)}${day.year == pointsClock().year ? '' : ' ${day.year}'}';

  /// A diagram of one day, with the days before and after it, back to the first one. Both of them show the same day.
  Widget _ofDay(Look look, Stats stats, String prefix, Widget Function(DateTime day, String name, Widget head) child) {
    final today = DateTime(stats.now.year, stats.now.month, stats.now.day), day = _day ?? today;
    final before = DateTime(day.year, day.month, day.day - 1), after = DateTime(day.year, day.month, day.day + 1);
    final back = !before.isBefore(stats.first), on = !after.isAfter(today);
    final name = day == today ? 'Today' : after == today ? 'Yesterday' : '${_weekdays[day.weekday - 1]}, ${_full(day)}';
    Widget arrow(String key, IconData icon, String says, VoidCallback? tap) => IconButton(key: ValueKey('$prefix$key'), icon: Icon(icon), tooltip: says, onPressed: tap,
      color: look.accent, disabledColor: look.line, visualDensity: VisualDensity.compact);
    return GestureDetector(
      // A swipe to the right shows the day before, as if the days lay side by side.
      onHorizontalDragEnd: (drag) {
        final speed = drag.primaryVelocity ?? 0;
        if (speed > 100 && back) _show(before);
        if (speed < -100 && on) _show(after);
      },
      behavior: HitTestBehavior.opaque,
      child: child(day, name, Row(children: [
        arrow('day-before', Icons.chevron_left_rounded, 'The day before', back ? () => _show(before) : null),
        Flexible(child: Semantics(button: true, child: InkWell(key: ValueKey('${prefix}day-pick'), borderRadius: BorderRadius.circular(8), onTap: () => _pick(day, stats),
          child: Padding(padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6), child: FittedBox(fit: BoxFit.scaleDown, child: Text(name, softWrap: false,
            style: TextStyle(color: look.ink, fontSize: 16, fontWeight: FontWeight.w600))))))),
        arrow('day-after', Icons.chevron_right_rounded, 'The day after', on ? () => _show(after) : null),
      ])),
    );
  }
  Widget _hours(Look look, Stats stats) => _ofDay(look, stats, '', (day, name, head) => Bars(key: const ValueKey('use-today'), title: name, head: head,
    total: name == 'Today' ? null : clockText(secondsOn(stats.usage, day)), full: 3600, lines: const [(1800, '30 min'), (3600, '1 h')],
    bars: [for (final (hour, seconds) in stats.hoursOn(day).indexed) (key: 'hour-$hour', label: hour % 6 == 0 ? '$hour:00' : '', value: seconds, says: '$hour:00 – ${hour + 1}:00: ${spent(seconds)}', open: null, color: null)]));
  /// The performance in each hour of the same day.
  Widget _work(Look look, Stats stats, Insight insight) => _ofDay(look, stats, 'work-', (day, name, head) {
    final hours = {for (final one in insight.on(day)) one.start.hour: one}, all = hours.values.fold(0.0, (sum, one) => sum + one.work);
    // The normal performance at the end of this day.
    final normal = hours.values.lastOrNull?.normal ?? insight.normal, most = math.max(hours.values.fold(0.0, (most, one) => math.max(most, one.work)), (normal?.middle ?? 1) * 1.25);
    return Column(children: [Bars(key: const ValueKey('work-day'), room: true, title: name, head: head, total: '${paceText(all)} ${all == 1 ? 'concept' : 'concepts'}', full: (most * 100).ceil(),
      lines: [if (normal != null) ((normal.middle * 100).round(), 'normal')],
      bars: [for (var hour = 0; hour < 24; hour++) if (hours[hour] case final one) (key: 'work-$hour', label: hour % 6 == 0 ? '$hour:00' : '', value: ((one?.work ?? 0) * 100).round(),
        says: '$hour:00 – ${hour + 1}:00: ${paceText(one?.work ?? 0)} ${switch (one?.state) { HourState.drop => '(drop) ', HourState.peak => '(peak) ', HourState.pause => '(pause) ', _ => '' }}in ${spent(one?.active ?? 0)}',
        open: null, color: one == null ? null : colorOf(look, one.state))]),
      DayLine(widget.store, insight, day)]);
  });

  static String _short(int seconds) => seconds < 60 ? '0' : seconds < 3600 ? '${(seconds / 60).round()} min' : '${(seconds / 3600).toStringAsFixed(1)} h';
  static String _date(DateTime day) => '${day.day} ${_months[day.month - 1]}';
  /// One or two lines at round times that fit below the highest column.
  static List<(int, String)> _lines(int most) {
    final step = const [600, 1800, 3600, 7200, 4 * 3600, 8 * 3600].firstWhere((step) => most < step * 3, orElse: () => 8 * 3600);
    return [for (var at = step; at <= most && at <= step * 2; at += step) (at, at < 3600 ? '${at ~/ 60} min' : '${at ~/ 3600} h')];
  }

  Widget _points(Look look, Points points) {
    final share = pointsShare(points), week = lastWeek(points), most = math.max(1, week.map((day) => day.$2).reduce(math.max));
    return Row(children: [
      SizedBox.square(dimension: 104, child: CustomPaint(
        painter: PointsRing(share, track: look.line, color: share >= 1 ? look.done : look.accent),
        child: Center(child: SizedBox(width: 76, child: FittedBox(fit: BoxFit.scaleDown, child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(grouped(points.points), style: TextStyle(color: look.ink, fontSize: 26, height: 1.15, fontWeight: FontWeight.w700)),
          Text('/ ${grouped(points.total)} points', style: TextStyle(color: look.muted, fontSize: 13)),
        ])))))),
      const SizedBox(width: 20),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        FittedBox(fit: BoxFit.scaleDown, child: Text('+${grouped(pointsToday(points))} today', key: const ValueKey('points-today'), softWrap: false,
          style: TextStyle(color: poorToday(points) ? look.danger : look.done, fontSize: 22, fontWeight: FontWeight.w700))),
        const SizedBox(height: 10),
        // The points of the last seven days.
        SizedBox(height: 44, child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          for (final (day, earned) in week) Expanded(child: Tooltip(message: '${_date(day)}: ${grouped(earned)} points', triggerMode: TooltipTriggerMode.tap, child: Container(
            key: ValueKey('points-${dayKey(day)}'), height: math.max(earned == 0 ? 2 : 4, 44 * earned / most), margin: const EdgeInsets.symmetric(horizontal: 3),
            decoration: BoxDecoration(color: earned == 0 ? look.line : look.done, borderRadius: const BorderRadius.vertical(top: Radius.circular(3)))))),
        ])),
      ])),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final look = Look(context), store = widget.store;
    // Everything stands directly on the background, only with space between.
    Widget part(Widget child) => Padding(padding: const EdgeInsets.only(bottom: StatsTab.space), child: child);
    Widget wide(Widget child) => Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 600), child: Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: child)));
    Widget column(List<Widget> parts) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: parts);
    Widget analytics(Usage usage, Stats stats) => ValueListenableBuilder(valueListenable: store.unclearRevision, builder: (_, _, _) {
      final checks = allChecks(store), forecast = Forecast.of(checks.checked, checks.total, stats.now);
      // The time in the courses with checks.
      final learned = learningDays(checks.checked, usage, {for (final course in checks.left.keys) course.id});
      final hourly = forecast?.hourly((learned.fold(0.0, (sum, one) => sum + one.$1) * 3600).round());
      return column([
        part(const PaceSummaryCard()),
        part(_rate(look, forecast, hourly)),
        part(_graduation(look, checks, forecast, hourly)),
        if (forecast != null && forecast.left > 0) ...[
          for (final one in _maths(look, forecast, learned)) part(one),
          part(_books(look, checks, forecast)),
        ],
      ]);
    });
    Widget data(Stats stats) {
      final week = stats.last(7), month = stats.last(30);
      int sum(List<(DateTime, int)> days) => days.fold(0, (sum, day) => sum + day.$2);
      return column([
        KeyedSubtree(key: _dayKey, child: part(_hours(look, stats))),
        part(Bars(key: const ValueKey('use-week'), title: 'Week', total: spent(sum(week)), now: 6, values: _short,
          bars: [for (final (i, (day, seconds)) in week.indexed) (key: 'week-${dayKey(day)}', label: i == 6 ? 'Today' : _weekdays[day.weekday - 1], value: seconds, says: '${_date(day)}: ${spent(seconds)}', open: () => _open(day), color: null)])),
        part(Bars(key: const ValueKey('use-month'), title: 'Month', total: spent(sum(month)), now: 29, lines: _lines(month.map((day) => day.$2).reduce(math.max)),
          bars: [for (final (i, (day, seconds)) in month.indexed) (key: 'month-${dayKey(day)}', label: i == 29 ? 'Today' : i % 7 == 1 ? _date(day) : '', value: seconds, says: '${_date(day)}: ${spent(seconds)}', open: () => _open(day), color: null)])),
      ]);
    }
    return Scaffold(
      backgroundColor: look.background,
      appBar: AppBar(title: const Text('Statistics'), backgroundColor: look.background, foregroundColor: look.ink, surfaceTintColor: Colors.transparent, actions: [
        // The time runs on every subject. The data show it in large figures themselves.
        if (_tab != StatsTab.data) ConstrainedBox(constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * .5),
          child: FittedBox(fit: BoxFit.scaleDown, child: LearnClock(after: ' today', onTap: () => _choose(StatsTab.data)))),
        const SizedBox(width: 20),
      ]),
      body: SafeArea(top: false, child: PointsBuilder(store.points, (context, points) => ValueListenableBuilder(valueListenable: store.usage, builder: (context, usage, _) {
        final stats = Stats(usage, pointsClock());
        return CustomScrollView(controller: _scroll, slivers: [
          SliverToBoxAdapter(child: KeyedSubtree(key: _topKey, child: wide(Padding(padding: const EdgeInsets.only(top: 12, bottom: 20), child: _points(look, points))))),
          // The names stay at the top, and the rest moves below them.
          PinnedHeaderSliver(child: ColoredBox(color: look.background, child: wide(_tabs(look)))),
          SliverToBoxAdapter(child: wide(Padding(padding: const EdgeInsets.only(top: 24), child: switch (_tab) {
            StatsTab.analytics => analytics(usage, stats),
            StatsTab.data => data(stats),
            final tab => ListenableBuilder(listenable: Listenable.merge([store.performance, store.unclearRevision]), builder: (_, _) {
              final insight = Insight.of(store, stats.now);
              return PerformanceView(store, insight, tab: tab, day: _work(look, stats, insight), date: _date);
            }),
          }))),
        ]);
      }))),
    );
  }
}

typedef Bar = ({String key, String label, int value, String says, VoidCallback? open, Color? color});

/// Columns of one kind of number. A tap on a column says its number, or opens its day.
class Bars extends StatelessWidget {
  final String title;
  /// Null for the running clock.
  final String? total;
  /// Stands in the place of the title.
  final Widget? head;
  final List<Bar> bars;
  /// The value that fills the whole height. Null for the highest one.
  final int? full, now;
  /// Thin lines at these values.
  final List<(int, String)> lines;
  /// The number above each column.
  final String Function(int value)? values;
  /// Leaves the place for the names of the lines free, also without lines.
  final bool room;
  const Bars({super.key, required this.title, required this.total, this.head, required this.bars, this.full, this.now, this.lines = const [], this.values, this.room = false});
  static const height = 120.0;
  @override
  Widget build(BuildContext context) {
    final look = Look(context), most = math.max(1, full ?? bars.map((bar) => bar.value).reduce(math.max)), narrow = bars.length > 7;
    Widget small(String text, Color color, [FontWeight? weight]) => FittedBox(fit: BoxFit.scaleDown, child: Text(text, softWrap: false,
      style: TextStyle(color: color, fontSize: 12, height: 1.3, letterSpacing: 0, fontWeight: weight)));
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        Expanded(flex: 3, child: head ?? Text(title, style: TextStyle(color: look.muted, fontSize: 16, fontWeight: FontWeight.w600))),
        const SizedBox(width: 12),
        Expanded(flex: 2, child: Align(alignment: Alignment.centerRight, child: total != null ? FittedBox(fit: BoxFit.scaleDown, child: Text(total!, style: TextStyle(color: look.ink, fontSize: 22, fontWeight: FontWeight.w700, fontFeatures: const [FontFeature.tabularFigures()])))
        : Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end, children: [
          for (final (value, text, key, size, weight) in [
            (UseCounter.today, clockText, 'clock-today', 26.0, FontWeight.w700), (UseCounter.hour, (int seconds) => '${hourText(seconds)} this hour', 'clock-hour', 13.0, FontWeight.w500)])
            ValueListenableBuilder(valueListenable: value, builder: (_, seconds, _) => FittedBox(fit: BoxFit.scaleDown, child: Text(text(seconds), key: ValueKey(key), softWrap: false,
              style: TextStyle(color: look.done, fontSize: size, height: 1.25, fontWeight: weight, fontFeatures: const [FontFeature.tabularFigures()])))),
        ]))),
      ]),
      const SizedBox(height: 16),
      Stack(clipBehavior: Clip.none, children: [
        for (final (value, label) in lines) Positioned(left: 0, right: 0, top: height * (1 - value / most) - 8, height: 16, child: Row(children: [
          Expanded(child: Container(height: 1, color: look.line)), const SizedBox(width: 6),
          SizedBox(width: 38, child: Align(alignment: Alignment.centerLeft, child: small(label, look.muted))),
        ])),
        Padding(padding: EdgeInsets.only(right: lines.isEmpty && !room ? 0 : 44), child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          for (final (i, bar) in bars.indexed) Expanded(child: Tooltip(message: bar.says, triggerMode: bar.open == null ? TooltipTriggerMode.tap : TooltipTriggerMode.longPress, excludeFromSemantics: true, child: Semantics(
            label: '${bar.label}: ${bar.says}', excludeSemantics: true, button: bar.open != null, onTap: bar.open, child: GestureDetector(onTap: bar.open, child: ColoredBox(color: Colors.transparent, child: Padding(
              padding: EdgeInsets.symmetric(horizontal: narrow ? 1 : 5), child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                if (values case final values?) Padding(padding: const EdgeInsets.only(bottom: 5), child: small(values(bar.value), bar.value == 0 ? look.muted : look.ink, FontWeight.w600)),
                SizedBox(height: height, child: Align(alignment: Alignment.bottomCenter, child: Container(key: ValueKey(bar.key), width: double.infinity,
                  // Without a value a thin line stays.
                  height: math.max(bar.value == 0 ? 2 : 4, height * math.min(1, bar.value / most)),
                  decoration: BoxDecoration(color: bar.value == 0 ? look.line : bar.color ?? look.accent, borderRadius: BorderRadius.vertical(top: Radius.circular(narrow ? 2 : 4)))))),
                const SizedBox(height: 7),
                SizedBox(height: MediaQuery.textScalerOf(context).scale(12) * 1.3, child: OverflowBox(maxWidth: 60, child: small(bar.label, i == now ? look.ink : look.muted, i == now ? FontWeight.w600 : null))),
              ]))))))),
        ])),
      ]),
    ]);
  }
}

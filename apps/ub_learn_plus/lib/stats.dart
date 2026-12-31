import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'forecast.dart';
import 'look.dart';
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
  final _dayKey = GlobalKey();
  /// The day whose hours are shown. Null for today, also after midnight.
  DateTime? _day;
  @override
  void initState() {
    super.initState();
    UseCounter.flush();
  }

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

  /// When everything will be checked, from the checks and the time so far, and below it how this is calculated.
  Widget _graduation(Look look, Usage usage) {
    final (:total, :checked, :left) = allChecks(widget.store);
    final forecast = Forecast.of(checked, total, pointsClock());
    final courses = {for (final course in left.keys) course.id};
    final seconds = usage.values.expand((day) => day.values).expand((use) => use.courses.entries).fold(0, (sum, one) => courses.contains(one.key) ? sum + one.value : sum);
    final day = forecast?.date(forecast.pace), days = forecast?.days(forecast.pace);
    final result = forecast == null ? '' : forecast.left == 0 ? 'Done' : day == null ? 'In over 10 years' : _full(day);
    Widget fact(String value, String name) => Expanded(child: Column(children: [
      FittedBox(fit: BoxFit.scaleDown, child: Text(value, softWrap: false, style: TextStyle(color: look.ink, fontSize: 17, height: 1.3, fontWeight: FontWeight.w700))),
      FittedBox(fit: BoxFit.scaleDown, child: Text(name, softWrap: false, style: TextStyle(color: look.muted, fontSize: 12, height: 1.3))),
    ]));
    Widget note(String text) => Padding(padding: const EdgeInsets.only(top: 10), child: Text(text, textAlign: TextAlign.center, style: TextStyle(color: look.muted, fontSize: 13, height: 1.35)));
    return Column(key: const ValueKey('graduation'), crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text('Curriculum Completion (Graduation)', style: TextStyle(color: look.muted, fontSize: 16, height: 1.3, fontWeight: FontWeight.w600)),
      if (result.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 2), child: Text(result, key: const ValueKey('graduation-day'),
        style: TextStyle(color: look.done, fontSize: 26, height: 1.3, fontWeight: FontWeight.w700))),
      const SizedBox(height: 12),
      if (forecast == null) Text('Check your first concept to see the day on which all ${grouped(total)} are green.', style: TextStyle(color: look.muted, fontSize: 14, height: 1.4))
      else ...[
        ForecastChart(forecast, _full),
        if (forecast.left > 0) ...[
          const SizedBox(height: 14),
          Row(children: [
            fact(grouped(forecast.left), 'to check'),
            if (days != null) fact(grouped(days), days == 1 ? 'day' : 'days'),
            if (forecast.hourly(seconds) case final hourly?) ...[
              fact(_pace(hourly), 'an hour'),
              fact('${grouped(math.max(1, (forecast.left / hourly).round()))} h', 'of learning'),
            ],
          ]),
          // Early and late, from the difference between the days.
          if ((forecast.date(forecast.fast), forecast.date(forecast.slow)) case (final early?, final late))
            note(late == null ? 'Not before ${_full(early)}' : '${_full(early)} – ${_full(late)}'),
          Divider(height: 33, thickness: 1, color: look.line),
          () {
            // The last two weeks, at least seven days, and the mean as a line.
            final shown = forecast.counts.length.clamp(7, 14), from = forecast.counts.length - shown, pace = _pace(forecast.pace);
            final counts = [for (var i = from; i < forecast.counts.length; i++) i < 0 ? 0 : forecast.counts[i]];
            return _Bars(key: const ValueKey('use-checks'), title: 'Checks a day', total: 'Ø $pace', now: counts.length - 1, full: math.max(counts.reduce(math.max), forecast.pace.ceil()),
              lines: [(math.max(1, forecast.pace.round()), 'Ø $pace')], bars: [for (final (i, count) in counts.indexed) (key: 'checks-${dayKey(forecast.dayOf(from + i))}',
                label: i == counts.length - 1 ? 'Today' : counts.length < 8 ? _weekdays[forecast.dayOf(from + i).weekday - 1] : i == 0 ? _date(forecast.dayOf(from + i)) : '', value: count,
                says: '${_date(forecast.dayOf(from + i))}: $count ${count == 1 ? 'check' : 'checks'}', open: null)]);
          }(),
          if (days != null) note('${grouped(forecast.left)} ÷ ${_pace(forecast.pace)} a day = ${grouped(days)} ${days == 1 ? 'day' : 'days'}'),
          Divider(height: 33, thickness: 1, color: look.line),
          // Each book alone, with the same pace.
          for (final MapEntry(key: course, value: count) in left.entries) Padding(key: ValueKey('book-${course.id}'), padding: const EdgeInsets.symmetric(vertical: 5), child: Row(children: [
            Expanded(flex: 4, child: Text(course.title, style: TextStyle(color: look.ink, fontSize: 14, height: 1.3))),
            Expanded(flex: 3, child: Text(count == 0 ? '' : '${grouped(count)} left', textAlign: TextAlign.end, style: TextStyle(color: look.muted, fontSize: 13, height: 1.3))),
            const SizedBox(width: 10),
            Expanded(flex: 3, child: Text(switch (forecast.days(forecast.pace, count)) { 0 => 'Done', 1 => '1 day', null => '–', final days => '${grouped(days)} days' }, textAlign: TextAlign.end,
              style: TextStyle(color: count == 0 ? look.done : look.ink, fontSize: 14, height: 1.3, fontWeight: FontWeight.w600))),
          ])),
        ],
      ],
    ]);
  }
  static String _pace(double pace) => pace < 10 ? pace.toStringAsFixed(1) : '${pace.round()}';
  String _full(DateTime day) => '${_date(day)}${day.year == pointsClock().year ? '' : ' ${day.year}'}';

  /// The hours of one day, with the days before and after it, back to the first one.
  Widget _hours(Look look, Stats stats) {
    final today = DateTime(stats.now.year, stats.now.month, stats.now.day), day = _day ?? today;
    final before = DateTime(day.year, day.month, day.day - 1), after = DateTime(day.year, day.month, day.day + 1);
    final back = !before.isBefore(stats.first), on = !after.isAfter(today);
    final name = day == today ? 'Today' : after == today ? 'Yesterday' : '${_weekdays[day.weekday - 1]}, ${_full(day)}';
    Widget arrow(String key, IconData icon, String says, VoidCallback? tap) => IconButton(key: ValueKey(key), icon: Icon(icon), tooltip: says, onPressed: tap,
      color: look.accent, disabledColor: look.line, visualDensity: VisualDensity.compact);
    return GestureDetector(
      // A swipe to the right shows the day before, as if the days lay side by side.
      onHorizontalDragEnd: (drag) {
        final speed = drag.primaryVelocity ?? 0;
        if (speed > 100 && back) _show(before);
        if (speed < -100 && on) _show(after);
      },
      behavior: HitTestBehavior.opaque,
      child: _Bars(key: const ValueKey('use-today'), title: name, total: day == today ? null : clockText(secondsOn(stats.usage, day)), full: 3600, lines: const [(1800, '30 min'), (3600, '1 h')],
        head: Row(children: [
          arrow('day-before', Icons.chevron_left_rounded, 'The day before', back ? () => _show(before) : null),
          Flexible(child: Semantics(button: true, child: InkWell(key: const ValueKey('day-pick'), borderRadius: BorderRadius.circular(8), onTap: () => _pick(day, stats),
            child: Padding(padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6), child: FittedBox(fit: BoxFit.scaleDown, child: Text(name, softWrap: false,
              style: TextStyle(color: look.ink, fontSize: 16, fontWeight: FontWeight.w600))))))),
          arrow('day-after', Icons.chevron_right_rounded, 'The day after', on ? () => _show(after) : null),
        ]),
        bars: [for (final (hour, seconds) in stats.hoursOn(day).indexed) (key: 'hour-$hour', label: hour % 6 == 0 ? '$hour:00' : '', value: seconds, says: '$hour:00 – ${hour + 1}:00: ${spent(seconds)}', open: null)]),
    );
  }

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
    Widget card(Widget child) => Container(padding: const EdgeInsets.fromLTRB(16, 16, 16, 14), margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(color: look.dark ? const Color(0xff15191e) : const Color(0xfff2f5f8), borderRadius: BorderRadius.circular(14)), child: child);
    return Scaffold(
      backgroundColor: look.background,
      appBar: AppBar(title: const Text('Statistics'), backgroundColor: look.background, foregroundColor: look.ink, surfaceTintColor: Colors.transparent),
      body: SafeArea(top: false, child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 560), child: PointsBuilder(store.points, (context, points) => ValueListenableBuilder(
          valueListenable: store.usage, builder: (context, usage, _) {
            final stats = Stats(usage, pointsClock()), week = stats.last(7), month = stats.last(30);
            int sum(List<(DateTime, int)> days) => days.fold(0, (sum, day) => sum + day.$2);
            return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              card(_points(look, points)),
              card(ValueListenableBuilder(valueListenable: store.unclearRevision, builder: (_, _, _) => _graduation(look, usage))),
              KeyedSubtree(key: _dayKey, child: card(_hours(look, stats))),
              card(_Bars(key: const ValueKey('use-week'), title: 'Week', total: spent(sum(week)), now: 6, values: _short,
                bars: [for (final (i, (day, seconds)) in week.indexed) (key: 'week-${dayKey(day)}', label: i == 6 ? 'Today' : _weekdays[day.weekday - 1], value: seconds, says: '${_date(day)}: ${spent(seconds)}', open: () => _open(day))])),
              card(_Bars(key: const ValueKey('use-month'), title: 'Month', total: spent(sum(month)), now: 29, lines: _lines(month.map((day) => day.$2).reduce(math.max)),
                bars: [for (final (i, (day, seconds)) in month.indexed) (key: 'month-${dayKey(day)}', label: i == 29 ? 'Today' : i % 7 == 1 ? _date(day) : '', value: seconds, says: '${_date(day)}: ${spent(seconds)}', open: () => _open(day))])),
            ]);
          })))),
      )),
    );
  }
}

typedef _Bar = ({String key, String label, int value, String says, VoidCallback? open});

/// Columns of one kind of number. A tap on a column says its number, or opens its day.
class _Bars extends StatelessWidget {
  final String title;
  /// Null for the running clock.
  final String? total;
  /// Stands in the place of the title.
  final Widget? head;
  final List<_Bar> bars;
  /// The value that fills the whole height. Null for the highest one.
  final int? full, now;
  /// Thin lines at these values.
  final List<(int, String)> lines;
  /// The number above each column.
  final String Function(int value)? values;
  const _Bars({super.key, required this.title, required this.total, this.head, required this.bars, this.full, this.now, this.lines = const [], this.values});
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
        : ValueListenableBuilder(valueListenable: UseCounter.today, builder: (_, seconds, _) => FittedBox(fit: BoxFit.scaleDown, child: Text(clockText(seconds), key: const ValueKey('clock-today'),
          style: TextStyle(color: look.done, fontSize: 26, fontWeight: FontWeight.w700, fontFeatures: const [FontFeature.tabularFigures()])))))),
      ]),
      const SizedBox(height: 16),
      Stack(clipBehavior: Clip.none, children: [
        for (final (value, label) in lines) Positioned(left: 0, right: 0, top: height * (1 - value / most) - 8, height: 16, child: Row(children: [
          Expanded(child: Container(height: 1, color: look.line)), const SizedBox(width: 6),
          SizedBox(width: 38, child: Align(alignment: Alignment.centerLeft, child: small(label, look.muted))),
        ])),
        Padding(padding: EdgeInsets.only(right: lines.isEmpty ? 0 : 44), child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          for (final (i, bar) in bars.indexed) Expanded(child: Tooltip(message: bar.says, triggerMode: bar.open == null ? TooltipTriggerMode.tap : TooltipTriggerMode.longPress, excludeFromSemantics: true, child: Semantics(
            label: '${bar.label}: ${bar.says}', excludeSemantics: true, button: bar.open != null, onTap: bar.open, child: GestureDetector(onTap: bar.open, child: ColoredBox(color: Colors.transparent, child: Padding(
              padding: EdgeInsets.symmetric(horizontal: narrow ? 1 : 5), child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                if (values case final values?) Padding(padding: const EdgeInsets.only(bottom: 5), child: small(values(bar.value), bar.value == 0 ? look.muted : look.ink, FontWeight.w600)),
                SizedBox(height: height, child: Align(alignment: Alignment.bottomCenter, child: Container(key: ValueKey(bar.key), width: double.infinity,
                  // Without a value a thin line stays.
                  height: math.max(bar.value == 0 ? 2 : 4, height * math.min(1, bar.value / most)),
                  decoration: BoxDecoration(color: bar.value == 0 ? look.line : look.accent, borderRadius: BorderRadius.vertical(top: Radius.circular(narrow ? 2 : 4)))))),
                const SizedBox(height: 7),
                SizedBox(height: MediaQuery.textScalerOf(context).scale(12) * 1.3, child: OverflowBox(maxWidth: 60, child: small(bar.label, i == now ? look.ink : look.muted, i == now ? FontWeight.w600 : null))),
              ]))))))),
        ])),
      ]),
    ]);
  }
}

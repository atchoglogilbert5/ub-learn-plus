import 'dart:math' as math;
import 'package:flutter/material.dart';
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
  /// The seconds of today in each hour.
  late final List<int> hoursToday = [for (var hour = 0; hour < 24; hour++)
    (usage[dayKey(now)]?.values ?? const <DayUse>[]).fold(0, (sum, use) => sum + (use.hours[hour] ?? 0))];
  /// The last [count] days, today at the end.
  List<(DateTime, int)> last(int count) => [for (var ago = count - 1; ago >= 0; ago--)
    if (DateTime(now.year, now.month, now.day - ago) case final day) (day, secondsOn(usage, day))];
}

/// The points, and the time of learning today, in the last 7 and in the last 30 days.
class StatsPage extends StatefulWidget {
  final ProgressStore store;
  const StatsPage(this.store, {super.key});
  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  static const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  @override
  void initState() {
    super.initState();
    UseCounter.flush();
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
              card(_Bars(key: const ValueKey('use-today'), title: 'Today', total: null, full: 3600, lines: const [(1800, '30 min'), (3600, '1 h')],
                bars: [for (final (hour, seconds) in stats.hoursToday.indexed) (key: 'hour-$hour', label: hour % 6 == 0 ? '$hour:00' : '', value: seconds, says: '$hour:00 – ${hour + 1}:00: ${spent(seconds)}')])),
              card(_Bars(key: const ValueKey('use-week'), title: 'Week', total: spent(sum(week)), now: 6, values: _short,
                bars: [for (final (i, (day, seconds)) in week.indexed) (key: 'week-${dayKey(day)}', label: i == 6 ? 'Today' : _weekdays[day.weekday - 1], value: seconds, says: '${_date(day)}: ${spent(seconds)}')])),
              card(_Bars(key: const ValueKey('use-month'), title: 'Month', total: spent(sum(month)), now: 29, lines: _lines(month.map((day) => day.$2).reduce(math.max)),
                bars: [for (final (i, (day, seconds)) in month.indexed) (key: 'month-${dayKey(day)}', label: i == 29 ? 'Today' : i % 7 == 1 ? _date(day) : '', value: seconds, says: '${_date(day)}: ${spent(seconds)}')])),
            ]);
          })))),
      )),
    );
  }
}

typedef _Bar = ({String key, String label, int value, String says});

/// Columns of one kind of number. A tap on a column says its number.
class _Bars extends StatelessWidget {
  final String title;
  /// Null for the running clock.
  final String? total;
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
      Row(children: [
        Expanded(child: Text(title, style: TextStyle(color: look.muted, fontSize: 16, fontWeight: FontWeight.w600))),
        const SizedBox(width: 12),
        if (total case final total?) Text(total, style: TextStyle(color: look.ink, fontSize: 22, fontWeight: FontWeight.w700))
        else ValueListenableBuilder(valueListenable: UseCounter.today, builder: (_, seconds, _) => Text(clockText(seconds), key: const ValueKey('clock-today'),
          style: TextStyle(color: look.done, fontSize: 26, fontWeight: FontWeight.w700, fontFeatures: const [FontFeature.tabularFigures()]))),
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

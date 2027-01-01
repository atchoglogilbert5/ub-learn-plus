import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'forecast.dart';
import 'look.dart';
import 'points.dart';
import 'usage.dart';

/// A straight line through points with the least sum of squares (linear regression).
class Regression {
  final double slope, intercept;
  const Regression._(this.slope, this.intercept);
  /// Null with fewer than three points, or if all of them have the same x.
  static Regression? of(List<(double, double)> points) {
    final n = points.length;
    if (n < 3) return null;
    final x = points.fold(0.0, (sum, one) => sum + one.$1) / n, y = points.fold(0.0, (sum, one) => sum + one.$2) / n;
    double xx = 0, xy = 0;
    for (final (a, b) in points) {
      xx += (a - x) * (a - x);
      xy += (a - x) * (b - y);
    }
    if (xx < 1e-9) return null;
    return Regression._(xy / xx, y - xy / xx * x);
  }
  double at(double x) => slope * x + intercept;
}

/// Every day on which something was learned in these [courses]: the hours and the checks.
List<(double, double)> learningDays(List<DateTime> checked, Usage usage, Set<String> courses) {
  final checks = <String, int>{};
  for (final time in checked) { checks.update(dayKey(time), (count) => count + 1, ifAbsent: () => 1); }
  return [for (final MapEntry(key: day, value: devices) in usage.entries)
    if (devices.values.expand((use) => use.courses.entries).fold(0, (sum, one) => courses.contains(one.key) ? sum + one.value : sum) case final seconds when seconds >= 60)
      (seconds / 3600, (checks[day] ?? 0).toDouble())];
}

/// Many possible futures (Monte Carlo simulation). Every run draws some days of the past, recent ones more often, and goes
/// on with random days of these until everything is checked. So the runs differ as much as the days so far did.
class Futures {
  static const runs = 1000, longest = 7300, drawn = 40;
  /// The days that each run took, sorted.
  final List<int> days;
  /// The first [drawn] runs: what is checked after each day, from today on.
  final List<List<double>> paths;
  const Futures._(this.days, this.paths);
  /// This share of the runs was done after so many days.
  int at(double share) => days[(share * (days.length - 1)).round()];
  /// The share of the runs that were done after so many days.
  double doneBy(int day) => days.where((one) => one <= day).length / days.length;

  static (String, Futures?)? _last;
  /// Null before the third day.
  static Futures? of(Forecast one) {
    final key = '${one.today} ${one.left} ${one.part.toStringAsFixed(2)} ${one.counts}';
    if (_last case (final known, final result) when known == key) return result;
    final result = _run(one);
    _last = (key, result);
    return result;
  }
  static Futures? _run(Forecast one) {
    final length = one.counts.length;
    if (length < 3 || one.left == 0 || one.days(one.pace) == null) return null;
    // Today is not over yet: it counts less, but as if it went on like this. So the mean is the pace of the forecast.
    final past = [for (final (i, count) in one.counts.indexed) i == length - 1 ? count / one.part : count.toDouble()];
    final bounds = <double>[];
    double sum = 0, squares = 0;
    for (var i = 0; i < length; i++) {
      final weight = one.weight(i) * (i == length - 1 ? one.part : 1);
      squares += weight * weight;
      bounds.add(sum += weight);
    }
    final random = math.Random(7), size = math.max(3, (sum * sum / squares).round());
    double draw() {
      final pick = random.nextDouble() * sum;
      final at = bounds.indexWhere((bound) => pick < bound);
      return past[at < 0 ? length - 1 : at];
    }
    final paths = <List<double>>[];
    final days = [for (var run = 0; run < runs; run++) () {
      final sample = [for (var i = 0; i < size; i++) draw()];
      if (sample.every((count) => count == 0)) return longest;
      var left = one.left.toDouble(), day = 0;
      final path = run < drawn ? [0.0] : null;
      while (left > 1e-9 && day < longest) { left -= sample[random.nextInt(size)]; day++; path?.add(math.min(one.left.toDouble(), one.left - left)); }
      if (path != null) paths.add(path);
      return day;
    }()];
    return Futures._(days..sort(), paths);
  }

  /// The runs in columns, without the one percent at each end: the first day, the days in a column, and how many runs ended there.
  ({int from, int wide, List<int> counts}) columns([int most = 24]) {
    final from = at(.01), to = at(.99), wide = ((to - from + 1) / most).ceil(), counts = List.filled((to - from) ~/ wide + 1, 0);
    for (final day in days) { if (day >= from && day <= to) counts[(day - from) ~/ wide]++; }
    return (from: from, wide: wide, counts: counts);
  }
}

/// A place on the line of a diagram with its text on the right, [above] the line or below it.
typedef PlotPoint = ({double x, double y, String text, bool above});

/// A small diagram with points, columns or lines. All values lie between 0 and [right], and 0 and [top].
class Plot extends StatelessWidget {
  final String name;
  final double right, top;
  final List<(double, double)> dots, columns, curve;
  /// Many thin lines.
  final List<List<(double, double)>> paths;
  /// The colour of each column, and the width of all.
  final List<Color> tints;
  final double wide;
  /// The number above and the name below each column.
  final List<(String, String)> labels;
  final List<PlotPoint> points;
  /// A dashed line at this place, and a light area between two places.
  final double? mark;
  /// A thin line across at this height.
  final double? level;
  final (double, double)? area;
  /// The names of the highest value and of both ends.
  final String high, from, to;
  const Plot(this.name, {super.key, required this.right, required this.top, this.dots = const [], this.columns = const [], this.curve = const [], this.paths = const [],
    this.wide = 0, this.tints = const [], this.level, this.labels = const [], this.points = const [], this.mark, this.area, this.high = '', this.from = '', this.to = ''});
  static const height = 110.0;
  @override
  Widget build(BuildContext context) {
    final look = Look(context);
    Widget small(String text, [Color? color]) => FittedBox(fit: BoxFit.scaleDown, child: Text(text, softWrap: false,
      style: TextStyle(color: color ?? look.muted, fontSize: 12, height: 1.3, fontWeight: color == null ? null : FontWeight.w600)));
    return Semantics(label: [name, for (final one in points) one.text, for (final (value, below) in labels) '$below: $value'].join(', '), excludeSemantics: true, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Flexible(child: FittedBox(fit: BoxFit.scaleDown, child: Text(name, softWrap: false, style: TextStyle(color: look.muted, fontSize: 14, height: 1.3)))),
        if (high.isNotEmpty) ...[const SizedBox(width: 12), Flexible(child: small(high))],
      ]),
      SizedBox(height: labels.isEmpty ? 6 : 24),
      SizedBox(height: height, child: LayoutBuilder(builder: (context, space) {
        final width = space.maxWidth;
        double left(double x) => width * x / right;
        double down(double y) => height * (1 - y / top);
        return Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: CustomPaint(painter: _PlotPainter(this, look))),
          for (final (i, (value, _)) in labels.indexed) Positioned(left: left(columns[i].$1 - .5), width: left(1), top: down(columns[i].$2) - 20, height: 18, child: Center(child: small(value, look.ink))),
          for (final one in points) Positioned(top: down(one.y) + (one.above ? -20 : 2), height: 18, left: left(one.x) + 10, right: 0,
            child: Align(alignment: Alignment.centerLeft, child: small(one.text, look.ink))),
        ]);
      })),
      const SizedBox(height: 6),
      if (labels.isNotEmpty) Row(children: [for (final (_, below) in labels) Expanded(child: Center(child: small(below)))])
      else Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Flexible(child: small(from)), const SizedBox(width: 12), Flexible(child: small(to))]),
    ]));
  }
}

class _PlotPainter extends CustomPainter {
  final Plot plot;
  final Look look;
  const _PlotPainter(this.plot, this.look);
  @override
  void paint(Canvas canvas, Size size) {
    Offset at(double x, double y) => Offset(size.width * x / plot.right, size.height * (1 - y / plot.top));
    Paint line(Color color, double width) => Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = width..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round;
    canvas.drawLine(Offset.zero, Offset(size.width, 0), line(look.line, 1));
    canvas.save();
    canvas.clipRect(Rect.fromLTRB(-5, -5, size.width + 5, size.height));
    if (plot.area case (final from, final to)) canvas.drawRect(Rect.fromPoints(at(from, 0), at(to, plot.top)), Paint()..color = look.done.withValues(alpha: .14));
    for (final (i, (x, y)) in plot.columns.indexed) {
      final box = Rect.fromPoints(at(x - plot.wide / 2, y), at(x + plot.wide / 2, 0)), gap = math.min(1.0, box.width * .15);
      canvas.drawRRect(RRect.fromRectAndCorners(Rect.fromLTRB(box.left + gap, box.top, box.right - gap, box.bottom), topLeft: const Radius.circular(2), topRight: const Radius.circular(2)),
        Paint()..color = plot.tints.elementAtOrNull(i) ?? look.accent.withValues(alpha: .6));
    }
    for (final path in plot.paths) { canvas.drawPath(Path()..addPolygon([for (final (x, y) in path) at(x, y)], false), line(look.accent.withValues(alpha: .28), 1)); }
    if (plot.curve.isNotEmpty) canvas.drawPath(Path()..addPolygon([for (final (x, y) in plot.curve) at(x, y)], false), line(look.done, 2.5));
    for (final (x, y) in plot.dots) { canvas.drawCircle(at(x, y), 4, Paint()..color = look.accent); }
    if (plot.level case final height?) {
      final y = at(0, height).dy;
      for (var x = 0.0; x < size.width; x += 8) { canvas.drawLine(Offset(x, y), Offset(math.min(size.width, x + 4), y), line(look.ink.withValues(alpha: .7), 1.2)); }
    }
    if (plot.mark case final place?) {
      final x = at(place, 0).dx;
      for (var y = size.height; y > 0; y -= 8) { canvas.drawLine(Offset(x, y), Offset(x, math.max(0, y - 4)), line(look.done, 2)); }
    }
    canvas.restore();
    for (final one in plot.points) {
      final place = at(one.x, one.y);
      for (var y = size.height; y > place.dy; y -= 8) { canvas.drawLine(Offset(place.dx, y), Offset(place.dx, math.max(place.dy, y - 4)), line(look.muted, 1)); }
      canvas.drawCircle(place, 6.5, Paint()..color = look.background);
      canvas.drawCircle(place, 4.5, Paint()..color = look.ink);
    }
    canvas.drawLine(Offset(0, size.height), Offset(size.width, size.height), line(look.line, 1));
  }
  @override
  bool shouldRepaint(_PlotPainter old) => old.plot != plot || old.look.dark != look.dark;
}

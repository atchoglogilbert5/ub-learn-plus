import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'forecast.dart';
import 'look.dart';
import 'points.dart';
import 'usage.dart';

/// A straight line through points with the least sum of squares (linear regression).
class Regression {
  final double slope, intercept;
  /// R²: how much of the differences the line explains, from 0 to 1.
  final double fit;
  const Regression._(this.slope, this.intercept, this.fit);
  /// Null with fewer than three points, or if all of them have the same x.
  static Regression? of(List<(double, double)> points) {
    final n = points.length;
    if (n < 3) return null;
    final x = points.fold(0.0, (sum, one) => sum + one.$1) / n, y = points.fold(0.0, (sum, one) => sum + one.$2) / n;
    double xx = 0, xy = 0, yy = 0;
    for (final (a, b) in points) {
      xx += (a - x) * (a - x);
      xy += (a - x) * (b - y);
      yy += (b - y) * (b - y);
    }
    if (xx < 1e-9) return null;
    return Regression._(xy / xx, y - xy / xx * x, yy < 1e-9 ? 1 : xy * xy / (xx * yy));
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
  static const runs = 1000, longest = 7300;
  /// The days that each run took, sorted.
  final List<int> days;
  const Futures._(this.days);
  /// This share of the runs was done after so many days.
  int at(double share) => days[(share * (days.length - 1)).round()];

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
    final days = [for (var run = 0; run < runs; run++) () {
      final sample = [for (var i = 0; i < size; i++) draw()];
      if (sample.every((count) => count == 0)) return longest;
      var left = one.left.toDouble(), day = 0;
      while (left > 1e-9 && day < longest) { left -= sample[random.nextInt(size)]; day++; }
      return day;
    }()];
    return Futures._(days..sort());
  }

  /// The runs in columns, without the one percent at each end: the first day, the days in a column, and how many runs ended there.
  ({int from, int wide, List<int> counts}) columns([int most = 24]) {
    final from = at(.01), to = at(.99), wide = ((to - from + 1) / most).ceil(), counts = List.filled((to - from) ~/ wide + 1, 0);
    for (final day in days) { if (day >= from && day <= to) counts[(day - from) ~/ wide]++; }
    return (from: from, wide: wide, counts: counts);
  }
}

/// A small diagram with points or columns, and a line. All values lie between 0 and [right], and 0 and [top].
class Plot extends StatelessWidget {
  final double right, top;
  final List<(double, double)> dots, columns, curve;
  /// The width of a column.
  final double wide;
  /// A dashed line at this place, and a light area between two places.
  final double? mark;
  final (double, double)? area;
  /// The names of the highest value and of both ends.
  final String high, from, to;
  const Plot({super.key, required this.right, required this.top, this.dots = const [], this.columns = const [], this.curve = const [],
    this.wide = 0, this.mark, this.area, required this.high, required this.from, required this.to});
  @override
  Widget build(BuildContext context) {
    final look = Look(context);
    Widget label(String text) => Flexible(child: FittedBox(fit: BoxFit.scaleDown, child: Text(text, softWrap: false, style: TextStyle(color: look.muted, fontSize: 12, height: 1.3))));
    return ExcludeSemantics(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [label(high)]),
      const SizedBox(height: 4),
      SizedBox(height: 110, child: CustomPaint(painter: _PlotPainter(this, look))),
      const SizedBox(height: 6),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [label(from), const SizedBox(width: 12), label(to)]),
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
    for (final (x, y) in plot.columns) {
      final box = Rect.fromPoints(at(x - plot.wide / 2, y), at(x + plot.wide / 2, 0)), gap = math.min(1.0, box.width * .15);
      canvas.drawRRect(RRect.fromRectAndCorners(Rect.fromLTRB(box.left + gap, box.top, box.right - gap, box.bottom), topLeft: const Radius.circular(2), topRight: const Radius.circular(2)),
        Paint()..color = look.accent.withValues(alpha: .6));
    }
    if (plot.curve.isNotEmpty) canvas.drawPath(Path()..addPolygon([for (final (x, y) in plot.curve) at(x, y)], false), line(look.done, 2.5));
    for (final (x, y) in plot.dots) { canvas.drawCircle(at(x, y), 4, Paint()..color = look.accent); }
    if (plot.mark case final place?) {
      final x = at(place, 0).dx;
      for (var y = size.height; y > 0; y -= 8) { canvas.drawLine(Offset(x, y), Offset(x, math.max(0, y - 4)), line(look.done, 2)); }
    }
    canvas.restore();
    canvas.drawLine(Offset(0, size.height), Offset(size.width, size.height), line(look.line, 1));
  }
  @override
  bool shouldRepaint(_PlotPainter old) => old.plot != plot || old.look.dark != look.dark;
}

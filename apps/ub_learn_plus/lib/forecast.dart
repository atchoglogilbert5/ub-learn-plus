import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:ub_content/ub_content.dart';
import 'look.dart';
import 'progress.dart';
import 'progress_store.dart';
import 'unclear.dart';

/// Every concept and worked example of all exercise courses: how many there are, when each green one was checked, and how
/// many are left in each course.
typedef Checks = ({int total, List<DateTime> checked, Map<Course, int> left});
Checks allChecks(ProgressStore store) {
  var total = 0;
  final checked = <DateTime>[], left = <Course, int>{};
  for (final script in scripts.values) {
    final concepts = conceptsOf(script), stored = store.unclear(script.course), marks = marksOf(stored);
    if (concepts.isEmpty) continue;
    total += concepts.length;
    final clear = [for (final id in concepts) if (clarityOf(marks[id]) == Clarity.clear) DateTime.fromMillisecondsSinceEpoch(stored[clearId(id)]!.updated)];
    checked.addAll(clear);
    left[script.course] = concepts.length - clear.length;
  }
  return (total: total, checked: checked..sort(), left: left);
}

/// When everything will be checked, if the learning goes on as before. The pace is the mean number of checks a day.
/// A day counts half as much for every [half] days that it lies back (exponential smoothing), and a day without a check
/// counts too.
class Forecast {
  static const half = 10;
  final int total, done;
  final DateTime today;
  /// The number of checks on each day, from the first day with one to today.
  final List<int> counts;
  /// What was checked before the first of these days, by a version that did not store the time.
  final int before;
  /// Checks a day: expected, and in a good and in a weak time.
  final double pace, fast, slow;
  /// Today is not over yet, so it counts only as far as it has come.
  final double part;
  const Forecast._(this.total, this.done, this.today, this.counts, this.before, this.pace, this.fast, this.slow, this.part);
  static double _weight(int ago) => math.pow(.5, ago / half).toDouble();
  double weight(int i) => _weight(counts.length - 1 - i);
  /// The pace as it was after each day. The last one is [pace].
  List<double> get means {
    double sum = 0, weights = 0;
    return [for (final (i, count) in counts.indexed) (sum = sum * _weight(1) + count) / (weights = weights * _weight(1) + (i == counts.length - 1 ? part : 1))];
  }

  /// Null as long as nothing is checked.
  static Forecast? of(List<DateTime> checked, int total, DateTime now) {
    if (checked.isEmpty) return null;
    final today = DateTime(now.year, now.month, now.day);
    int ago(DateTime time) => math.max(0, DateTime.utc(today.year, today.month, today.day).difference(DateTime.utc(time.year, time.month, time.day)).inDays);
    final known = [for (final time in checked) if (time.year > 2020) ago(time)], length = known.isEmpty ? 1 : known.reduce(math.max) + 1;
    final counts = List.filled(length, 0);
    for (final days in known) { counts[length - 1 - days]++; }
    double weight(int i) => _weight(length - 1 - i);
    // The night does not count.
    final come = length == 1 ? 1.0 : ((now.hour + now.minute / 60 - 8) / 14).clamp(.25, 1.0);
    double weights = 0, squares = 0, all = 0;
    for (final (i, count) in counts.indexed) {
      final part = i < length - 1 ? 1.0 : come;
      weights += weight(i) * part;
      squares += weight(i) * weight(i) * part;
      all += weight(i) * count;
    }
    final pace = all / weights;
    // How sure the mean is, from the difference between the days. One or two days alone say little.
    var spread = 0.0;
    for (final (i, count) in counts.indexed) { spread += weight(i) * (count - pace) * (count - pace); }
    final error = length < 3 ? pace / 2 : math.max(pace * .1, math.sqrt(spread / weights * squares) / weights);
    return Forecast._(total, checked.length, today, counts, checked.length - known.length, pace, pace + error, math.max(pace - error, pace / 3), come);
  }

  int get left => total - done;
  /// The days until everything is checked at this [rate]. Null if it takes longer than ten years.
  int? days(double rate, [int? checks]) => switch (checks ?? left) { 0 => 0, final count => rate <= 0 || count / rate > 3650 ? null : (count / rate).ceil() };
  DateTime after(int days) => DateTime(today.year, today.month, today.day + days);
  DateTime? date(double rate) => switch (days(rate)) { final days? => after(days), null => null };
  DateTime dayOf(int i) => DateTime(today.year, today.month, today.day - (counts.length - 1 - i));
  /// How many checks an hour of learning gives, after so many [seconds]. Null if little is known yet.
  double? hourly(int seconds) => seconds < 600 || done == 0 ? null : done / (seconds / 3600);
}

/// The checks so far as a line, and the way from there to the day on which everything is checked.
class ForecastChart extends StatelessWidget {
  final Forecast forecast;
  /// The days until everything is checked in a good and in a weak time.
  final int early, late;
  final String Function(DateTime day) date;
  const ForecastChart(this.forecast, this.date, {super.key, required this.early, required this.late});
  @override
  Widget build(BuildContext context) {
    final look = Look(context), one = forecast;
    Widget label(String text, [Color? color]) => Flexible(child: FittedBox(fit: BoxFit.scaleDown, child: Text(text, softWrap: false,
      style: TextStyle(color: color ?? look.muted, fontSize: 12, height: 1.3, fontWeight: color == null ? null : FontWeight.w600))));
    return ExcludeSemantics(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SizedBox(height: 130, child: CustomPaint(painter: _ForecastPainter(one, one.days(one.pace) ?? 3650, early, late, look))),
      const SizedBox(height: 7),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        label(one.counts.length == 1 ? 'Today' : date(one.dayOf(0))),
        const SizedBox(width: 12),
        if (one.left > 0) if (one.date(one.pace) case final day?) label(date(day), look.ink),
      ]),
    ]));
  }
}

class _ForecastPainter extends CustomPainter {
  final Forecast forecast;
  final int end, early, late;
  final Look look;
  const _ForecastPainter(this.forecast, this.end, this.early, this.late, this.look);
  @override
  void paint(Canvas canvas, Size size) {
    final one = forecast, past = one.counts.length, width = size.width - 26;
    // The way so far always gets a part of the width, so that it can be seen from the first day on.
    final now = end == 0 ? width : math.max(width * .14, width * past / (past + end));
    double x(double day) => now + (width - now) * day / math.max(1, end);
    double y(num checks) => size.height - (size.height - 14) * checks / math.max(1, one.total);
    Paint line(Color color, double width) => Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = width..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round;
    canvas.drawLine(Offset(0, size.height), Offset(size.width, size.height), line(look.line, 1));
    canvas.drawLine(Offset(0, y(one.total)), Offset(width, y(one.total)), line(look.line, 1));
    final here = Offset(now, y(one.done)), last = x(end.toDouble());
    if (one.left > 0) {
      // Between a good and a weak time.
      double reach(double rate) => y((one.done + rate * end).clamp(0, one.total));
      canvas.drawPath(Path()..moveTo(here.dx, here.dy)..lineTo(x(math.min(end, early).toDouble()), reach(one.left / early))..lineTo(last, reach(one.left / early))..lineTo(last, reach(one.left / late))..close(),
        Paint()..color = look.accent.withValues(alpha: .16));
      final way = Offset(last, reach(one.pace)) - here;
      for (var at = 0.0; at < way.distance; at += 9) {
        canvas.drawLine(here + way / way.distance * at, here + way / way.distance * math.min(at + 4.5, way.distance), line(look.accent, 2));
      }
    }
    var sum = one.before;
    final path = Path()..moveTo(0, y(sum));
    for (final (i, count) in one.counts.indexed) { path.lineTo(now * (i + 1) / past, y(sum += count)); }
    canvas.drawPath(Path.from(path)..lineTo(now, size.height)..lineTo(0, size.height)..close(), Paint()..color = look.accent.withValues(alpha: .22));
    canvas.drawPath(path, line(look.accent, 2.5));
    canvas.drawCircle(here, 6.5, Paint()..color = look.dark ? const Color(0xff15191e) : const Color(0xfff2f5f8));
    canvas.drawCircle(here, 4.5, Paint()..color = look.ink);
    // The cap at the end of the way.
    const icon = Icons.school_rounded;
    final cap = TextPainter(textDirection: TextDirection.ltr, text: TextSpan(text: String.fromCharCode(icon.codePoint),
      style: TextStyle(fontFamily: icon.fontFamily, package: icon.fontPackage, fontSize: 22, height: 1, color: look.done)))..layout();
    cap.paint(canvas, Offset(size.width - cap.width, y(one.total) - 11));
    cap.dispose();
  }
  @override
  bool shouldRepaint(_ForecastPainter old) => old.forecast.done != forecast.done || old.forecast.today != forecast.today || old.end != end || old.early != early || old.late != late || old.look.dark != look.dark;
}

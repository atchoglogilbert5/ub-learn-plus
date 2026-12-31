import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:ub_ui/ub_ui.dart';

const coverYellow = Color(0xfffdc454), coverBlue = Color(0xff38bdf8), coverGreen = Color(0xff4ade80), coverWhite = Color(0xfff0f4f8);
const _y = coverYellow, _b = coverBlue, _g = coverGreen, _w = coverWhite, _r = Color(0xfff87171), _v = Color(0xffa78bfa),
  _mute = Color(0xff8ea6c8), _axis = Color(0xff4b6286), _dim = Color(0xff2a3654), _dark = Color(0xff14203a);

// The same few texts are painted again and again, so they are laid out only once.
final _texts = <(String, double, Color, bool), TextPainter>{};
void coverText(Canvas canvas, String text, Offset at, double size, Color color, {bool bold = true, bool center = false, double? align}) {
  // Sizes are rounded, or every width of a window would fill the memory.
  final rounded = (size * 4).round() / 4;
  if (_texts.length > 600) _texts.clear();
  final painter = _texts[(text, rounded, color, bold)] ??= TextPainter(
    text: TextSpan(text: text, style: TextStyle(fontFamily: codeFont,
      // The code font has no euro sign.
      fontFamilyFallback: const ['Roboto'], fontSize: rounded, height: 1.2, color: color,
      fontWeight: bold ? FontWeight.w700 : FontWeight.w400, fontFeatures: const [FontFeature.disable('liga'), FontFeature.disable('calt')])),
    textDirection: TextDirection.ltr)..layout();
  final part = align ?? (center ? .5 : null);
  painter.paint(canvas, part == null ? at : at - Offset(painter.width * part, painter.height / 2));
}

typedef _P = (double, double);

/// Draws on a sheet that is 390 wide. Its height goes from -85 to 85.
class CoverPen {
  final Canvas canvas;
  /// How much is done, between 0 and 1, and the seconds for the small motions.
  final double part, time;
  const CoverPen(this.canvas, this.part, this.time);

  /// How far this stretch of the work is, between 0 and 1.
  double during(double from, double to, {Curve curve = Curves.easeInOut}) => curve.transform(((part - from) / (to - from)).clamp(0.0, 1.0));
  double get pulse => 1 + .12 * math.sin(time * 7);

  void rect(double x, double y, double w, double h, Color color, {double r = 0, Color? border, double width = 1.6}) {
    final box = RRect.fromLTRBR(x, y, x + w, y + h, Radius.circular(r));
    canvas.drawRRect(box, Paint()..color = color);
    if (border != null) canvas.drawRRect(box, Paint()..color = border ..style = PaintingStyle.stroke ..strokeWidth = width);
  }
  void dot(double x, double y, double r, Color color, {Color? border, double width = 2}) {
    canvas.drawCircle(Offset(x, y), r, Paint()..color = color);
    if (border != null) canvas.drawCircle(Offset(x, y), r, Paint()..color = border ..style = PaintingStyle.stroke ..strokeWidth = width);
  }
  void area(List<_P> points, Color color) => canvas.drawPath(Path()..addPolygon([for (final (x, y) in points) Offset(x, y)], true), Paint()..color = color);
  /// With a [dash] the line has holes of the same length.
  void line(List<_P> points, Color color, double width, {double dash = 0}) {
    if (points.length < 2) return;
    var path = Path()..addPolygon([for (final (x, y) in points) Offset(x, y)], false);
    if (dash > 0) {
      final whole = path;
      path = Path();
      for (final metric in whole.computeMetrics()) {
        for (var at = 0.0; at < metric.length; at += 2 * dash) { path.addPath(metric.extractPath(at, math.min(at + dash, metric.length)), Offset.zero); }
      }
    }
    canvas.drawPath(path, Paint()..color = color ..style = PaintingStyle.stroke ..strokeWidth = width ..strokeCap = StrokeCap.round ..strokeJoin = StrokeJoin.round);
  }
  void curve(double from, double to, double Function(double x) y, Color color, double width, {double dash = 0}) {
    if (to - from > .5) line(_sampled(from, to, y), color, width, dash: dash);
  }
  void arrow(double x1, double y1, double x2, double y2, Color color, {double width = 2.4}) {
    final angle = math.atan2(y2 - y1, x2 - x1);
    _P side(double turn) => (x2 - 8 * math.cos(angle + turn), y2 - 8 * math.sin(angle + turn));
    line([(x1, y1), (x2, y2)], color, width);
    line([side(.5), (x2, y2), side(-.5)], color, width);
  }
  /// [align] is the part of the text that stands left of x.
  void text(String text, double x, double y, double size, Color color, {double align = .5}) => coverText(canvas, text, Offset(x, y), size, color, align: align);
  void axes({double left = 44, double right = 372, double top = -76, double bottom = 66}) => line([(left, top), (left, bottom), (right, bottom)], _axis, 2);

  void person(double x, double y, Color color, {double size = 1, Color? head}) {
    dot(x, y - 9 * size, 6 * size, head ?? color);
    canvas.drawRRect(RRect.fromLTRBAndCorners(x - 9 * size, y - 1 * size, x + 9 * size, y + 12 * size, topLeft: Radius.circular(8 * size), topRight: Radius.circular(8 * size)), Paint()..color = color);
  }
  void factory(double x, double y, Color color) => area([(x - 12, y + 10), (x - 12, y - 4), (x - 5, y + 2), (x - 5, y - 4), (x + 2, y + 2), (x + 2, y - 11), (x + 12, y - 11), (x + 12, y + 10)], color);
  void store(double x, double y, Color color) {
    area([(x - 12, y - 1), (x, y - 11), (x + 12, y - 1), (x + 12, y + 10), (x + 5, y + 10), (x + 5, y + 2), (x - 5, y + 2), (x - 5, y + 10), (x - 12, y + 10)], color);
  }
  void shop(double x, double y, Color color) {
    area([(x - 10, y - 10), (x + 10, y - 10), (x + 13, y - 2), (x - 13, y - 2)], color);
    rect(x - 11, y, 22, 10, color);
  }
  void tick(double x, double y, {double size = 1}) {
    dot(x, y, 12 * size, _g);
    line([(x - 5 * size, y), (x - 1.5 * size, y + 4 * size), (x + 5.5 * size, y - 4 * size)], const Color(0xff06281a), 3 * size);
  }
}

List<_P> _sampled(double from, double to, double Function(double x) y) => [for (var i = 0; i <= 60; i++) (from + (to - from) * i / 60, y(from + (to - from) * i / 60))];
double _mix(double a, double b, double part) => a + (b - a) * part;

// A queue: first in, first out.
void drawQueue(CoverPen p) {
  p.rect(-400, 62, 1200, 200, const Color(0xff120a22));
  const colors = [_y, _r, _v, Color(0xfffb923c), _b, _g];
  final place = p.part * 9, served = place.floor(), moved = served + Curves.easeInOut.transform(((place - served) * 2 - 1).clamp(0.0, 1.0));
  for (var i = served; i < served + 8; i++) {
    final x = 262 - (i - moved) * 42;
    if (x < -20) break;
    // Whoever has paid walks away behind the till.
    p.person(x, 38, i < moved.floor() + 1 ? colors[i % 6] : colors[i % 6].withValues(alpha: .5), size: 2, head: const Color(0xfff2c9a5));
    p.text('${i + 1}', x, 48, 14, const Color(0xff140b26));
  }
  p.rect(288, 14, 480, 48, const Color(0xff334155), r: 4);
  p.rect(284, 8, 488, 8, const Color(0xff64748b), r: 2);
  p.rect(337, -2, 6, 10, const Color(0xff64748b));
  p.rect(314, -40, 52, 38, const Color(0xff0f172a), r: 5, border: _b);
  p.text('€${served * 8}', 340, -20.5, 15, _g);
}

// A line learns from the sales of the past. Then it says what comes next.
const _noise = [9.0, -14, 4, 12, -8, -15, 13, 3, -11, 15, -4, -13, 8, 14, -9, 2, -12, 10, -5, 6];
void drawForecast(CoverPen p) {
  p.axes();
  double trend(double x) => 50 - .0007 * (x - 44) * (x - 44) - .12 * (x - 44);
  final learned = p.during(0, .6), ahead = _mix(262, 366, p.during(.6, 1, curve: Curves.linear));
  double model(double x) => _mix(36 - (x - 44) * -.12, trend(x), learned);
  for (final (i, off) in _noise.indexed) {
    final x = 52 + i * 10.8, y = trend(x) + off;
    p.line([(x, y), (x, model(x))], _r.withValues(alpha: .55), 1.2);
    p.dot(x, y, 4, _b);
  }
  p.curve(46, 262, model, _y, 3.4);
  p.line([(262, -76), (262, 66)], _axis, 1.4, dash: 4);
  if (ahead <= 263) return;
  double wide(double x) => (x - 262) * .2;
  p.area([..._sampled(262, ahead, (x) => trend(x) - wide(x)), ..._sampled(262, ahead, (x) => trend(x) + wide(x)).reversed], _v.withValues(alpha: .28));
  p.curve(262, ahead, trend, _v, 3.2, dash: 5);
  p.dot(ahead, trend(ahead), 5 * p.pulse, _v);
}

// Dynamic programming: the best profit for every budget, from small to large.
final _budgets = () {
  final rows = [List.filled(6, 0)];
  for (final (cost, profit) in const [(1, 60), (2, 100), (3, 120)]) {
    final before = rows.last;
    rows.add([for (var money = 0; money < 6; money++) money < cost ? before[money] : math.max(before[money], before[money - cost] + profit)]);
  }
  return rows;
}();
void drawBudget(CoverPen p) {
  for (var j = 0; j < 6; j++) { p.text('€${j * 10}', 97 + j * 50, -72, 12, _mute); }
  for (final (i, row) in _budgets.indexed) {
    p.text(['–', 'A', 'B', 'C'][i], 50, -41 + i * 35, 14, _w);
    for (final (j, value) in row.indexed) {
      final place = (i * 6 + j) / 23, lit = p.part > 0 && place <= p.part, last = i == 3 && j == 5;
      p.rect(74 + j * 50, -56 + i * 35, 46, 30, !lit ? _dark : last ? _g : Color.lerp(const Color(0xff17344f), const Color(0xff2e9fd6), value / 220)!, r: 5, border: last ? (lit ? _w : _y) : null);
      if (lit || last) p.text(lit ? '$value' : '?', 97 + j * 50, -41 + i * 35, 13, !lit ? _y : last ? const Color(0xff06281a) : _w);
    }
  }
}

// Linear optimisation: the line of the profit moves until it leaves the possible plans.
void drawPlan(CoverPen p) {
  double x(double tables) => 60 + tables * 42;
  double y(double chairs) => 66 - chairs * 19;
  _P at(double a, double b) => (x(a), y(b));
  p.area([at(0, 0), at(5, 0), at(3, 4), at(0, 7)], const Color(0xff174663));
  p.line([at(0, 7), at(7, 0)], _b, 2.6);
  p.line([at(1.4, 7.2), at(5, 0)], _v, 2.6);
  p.axes(left: 60);
  final profit = p.during(0, .92) * 170, done = p.part >= .92;
  for (var euro = 50.0; euro <= profit - 8; euro += 40) { p.line([at(0, euro / 20), at(euro / 30, 0)], _y.withValues(alpha: .3), 1.6, dash: 4); }
  p.line([at(math.max(0, (profit - 150) / 30), math.min(7.5, profit / 20)), at(profit / 30, 0)], _y, 3);
  if (done) p.dot(x(3), y(4), 12 * p.pulse, _g.withValues(alpha: .3));
  p.dot(x(3), y(4), 6.5, done ? _g : _axis);
  p.text('€${profit.round()}', 366, -62, 20, done ? _g : _y, align: 1);
}

// Game theory: each shop answers the other one until nobody wants to change.
void drawPrices(CoverPen p) {
  const pay = [[(8, 8), (2, 10)], [(10, 2), (4, 4)]];
  final right = p.during(.25, .45), down = p.during(.6, .8), nash = down >= 1;
  for (final (i, name) in ['€€€', '€'].indexed) {
    p.text(name, 165 + i * 126, -73, 14, _y);
    p.text(name, 66, -26 + i * 72, 14, _b);
  }
  for (var i = 0; i < 2; i++) {
    for (var j = 0; j < 2; j++) {
      final x = 106 + j * 126.0, y = -59 + i * 72.0, won = nash && i == 1 && j == 1;
      final (a, b) = pay[i][j];
      p.rect(x, y, 118, 66, won ? const Color(0xff12382a) : const Color(0xff221a3f), r: 7, border: const Color(0xff3d3168));
      p.text('$a', x + 35, y + 33, 22, _b);
      p.text('$b', x + 83, y + 33, 22, _y);
    }
  }
  p.canvas.drawRRect(RRect.fromLTRBR(106 + right * 126, -59 + down * 72, 224 + right * 126, 7 + down * 72, const Radius.circular(7)),
    Paint()..color = nash ? _g : _w ..style = PaintingStyle.stroke ..strokeWidth = nash ? 3 * p.pulse : 2.6);
}

// Gradient descent: every step goes down the slope, and the steps get smaller.
void drawDescent(CoverPen p) {
  double x(double u) => 218 + u * 104;
  double y(double u) => 52 - 49 * u * u;
  p.axes();
  p.curve(x(-1.62), x(1.42), (at) => y((at - 218) / 104), _v, 3.4);
  final place = p.part * 7, step = math.min(place.floor(), 6);
  double after(int steps) => -1.55 * math.pow(.6, steps);
  final now = _mix(after(step), after(step + 1), Curves.easeInOut.transform(place - step));
  for (var k = 0; k < step; k++) {
    p.line([(x(after(k)), y(after(k))), (x(after(k + 1)), y(after(k))), (x(after(k + 1)), y(after(k + 1)))], _y.withValues(alpha: .6), 1.6);
    p.dot(x(after(k)), y(after(k)), 4, _y.withValues(alpha: .7));
  }
  // The slope at this point.
  final slope = -2 * 49 * now / 104;
  p.line([(x(now) - 32, y(now) - 32 * slope), (x(now) + 32, y(now) + 32 * slope)], _w.withValues(alpha: .7), 1.8, dash: 4);
  p.dot(x(now), y(now), 7.5, p.part >= 1 ? _g : _y);
  p.text('x − α · f\'(x)', 366, -66, 14, _mute, align: 1);
}

// The critical path: the longest way through the graph of the tasks sets the end.
void drawProject(CoverPen p) {
  const tasks = [(0, 3, true), (3, 7, true), (3, 5, false), (7, 12, true), (12, 15, true)];
  double x(double day) => 46 + day * 21.6;
  final day = p.part * 15;
  for (var i = 0; i <= 15; i += 3) { p.line([(x(i / 1), -66), (x(i / 1), 66)], const Color(0xff24304d), 1); p.text('$i', x(i / 1), 77, 11.5, _mute); }
  for (final (i, (from, to, critical)) in tasks.indexed) {
    final y = -64 + i * 26.0, color = critical ? _r : _b, now = day.clamp(from, to).toDouble();
    p.text('ABCDE'[i], 26, y + 10, 14, _w);
    p.rect(x(from / 1), y, (to - from) * 21.6, 20, color.withValues(alpha: .28), r: 4);
    if (now > from) p.rect(x(from / 1), y, (now - from) * 21.6, 20, color, r: 4);
  }
  p.rect(x(5), -12, 2 * 21.6, 20, Colors.transparent, r: 4, border: _b.withValues(alpha: .7), width: 1.2);
  p.line([(x(day), -74), (x(day), 66)], _y, 2);
  p.dot(x(day), -74, 4.5 * p.pulse, _y);
}

// Growth of functions: work by hand grows with every order, software hardly does.
double _byHand(double n) => 132 * n;
double _software(double n) => 40 + 11 * math.log(1 + 40 * n);
final _breakEven = () {
  var low = 0.0, high = 1.0;
  for (var i = 0; i < 40; i++) { final middle = (low + high) / 2; _byHand(middle) < _software(middle) ? low = middle : high = middle; }
  return low;
}();
void drawBreakEven(CoverPen p) {
  double x(double n) => 44 + n * 322;
  double hand(double at) => 66 - _byHand((at - 44) / 322);
  double soft(double at) => 66 - _software((at - 44) / 322);
  p.axes();
  final end = x(p.part), even = x(_breakEven);
  p.curve(44, 366, hand, _r.withValues(alpha: .3), 1.6, dash: 4);
  p.curve(44, 366, soft, _b.withValues(alpha: .3), 1.6, dash: 4);
  if (end > even) p.area([..._sampled(even, end, hand), ..._sampled(even, end, soft).reversed], _g.withValues(alpha: .28));
  p.curve(44, end, hand, _r, 3.4);
  p.curve(44, end, soft, _b, 3.4);
  if (end >= even) { p.line([(even, 66), (even, soft(even))], _y, 1.8, dash: 4); p.dot(even, soft(even), 7 * p.pulse, _y); }
  p.text('O(n)', 298, -62, 14, _r, align: 1);
  p.text('O(log n)', 366, 14, 14, _b, align: 1);
}

// A second-price auction: the best bid wins and pays the second one.
void drawAuction(CoverPen p) {
  const bids = [9, 7, 5, 3];
  final up = p.during(0, .55), across = p.during(.6, .85), won = p.part >= .9;
  for (final (i, bid) in bids.indexed) {
    final x = 34 + i * 58.0, high = bid * 14 * up;
    p.rect(x, 72 - bid * 14, 44, bid * 14, _dark, r: 4);
    p.rect(x, 72 - high, 44, high, i == 0 ? _g : i == 1 ? _y : const Color(0xff6d57ab), r: 4);
    if (up > .9) p.text('€$bid', x + 22, 86 - bid * 14, 14, const Color(0xff140b26));
  }
  if (up >= 1) p.area([(44, -57), (41, -74), (50, -66), (56, -78), (62, -66), (71, -74), (68, -57)], _y);
  if (across > 0) p.line([(34, -26), (_mix(34, 284, across), -26)], _y, 2.4, dash: 5);
  p.rect(284, -56, 84, 60, const Color(0xff2b1f50), r: 8, border: won ? _y : const Color(0xff4c3d80), width: 2.2);
  p.text(won ? '€7' : '?', 326, -26, 26, won ? _y : const Color(0xff6d57ab));
}

// Matrix factorisation: what the customers did not rate yet is computed.
void drawRatings(CoverPen p) {
  const people = [(1.2, .5), (.6, 1.5), (1.5, .9), (.9, .4), (1.0, 1.3)];
  const goods = [(1.5, .6), (.4, 1.9), (2.0, 1.2), (1.1, .7), (.5, 2.3), (1.8, .3), (1.2, 1.5), (2.2, .9)];
  var open = 0;
  for (final (i, (a, b)) in people.indexed) {
    final y = -78 + i * 32.0;
    p.person(32, y + 13, _b, size: .95);
    for (final (j, (c, d)) in goods.indexed) {
      final known = (i * 3 + j * 5) % 7 < 4, value = (a * c + b * d).round().clamp(1, 5), x = 58 + j * 39.5;
      final lit = !known && p.part > 0 && open++ / 16 <= p.part;
      p.rect(x, y, 35, 27, known ? const Color(0xff1f3a63) : lit ? Color.lerp(const Color(0xff6b5424), _y, value / 5)! : _dark, r: 5, border: known || lit ? null : _dim, width: 1.2);
      p.text(known || lit ? '$value' : '?', x + 17.5, y + 13.5, 14, known ? _w : lit ? const Color(0xff221602) : _axis);
    }
  }
}

// k-means: every customer joins the nearest centre, and the centres move to the middle.
final _customers = () {
  final random = math.Random(3);
  return [for (final (x, y, wide) in const [(104.0, 28.0, 34.0), (196.0, -40.0, 32.0), (304.0, 22.0, 36.0)])
    for (var i = 0; i < 16; i++) (x + (random.nextDouble() + random.nextDouble() - 1) * wide * 1.6, y + (random.nextDouble() + random.nextDouble() - 1) * wide)];
}();
int _nearest(_P point, List<_P> centers) {
  double far(int i) => math.pow(point.$1 - centers[i].$1, 2) + math.pow(point.$2 - centers[i].$2, 2).toDouble();
  return [0, 1, 2].reduce((a, b) => far(a) <= far(b) ? a : b);
}
final _centers = () {
  final rounds = <List<_P>>[[(173, -23), (237, -48), (204, 55)]];
  for (var round = 0; round < 8; round++) {
    final last = rounds.last;
    rounds.add([for (var i = 0; i < 3; i++) () {
      final own = [for (final one in _customers) if (_nearest(one, last) == i) one];
      if (own.isEmpty) return last[i];
      return (own.fold(0.0, (sum, one) => sum + one.$1) / own.length, own.fold(0.0, (sum, one) => sum + one.$2) / own.length);
    }()]);
  }
  return rounds;
}();
void drawGroups(CoverPen p) {
  p.axes();
  const colors = [_b, _g, _v];
  final place = p.part * 8, round = math.min(place.floor(), 7), moved = Curves.easeInOut.transform(place - round);
  final now = [for (var i = 0; i < 3; i++) (_mix(_centers[round][i].$1, _centers[round + 1][i].$1, moved), _mix(_centers[round][i].$2, _centers[round + 1][i].$2, moved))];
  for (final one in _customers) {
    final own = _nearest(one, now);
    if (p.part > 0) p.line([one, now[own]], colors[own].withValues(alpha: .28), 1);
    p.dot(one.$1, one.$2, 4.4, p.part > 0 ? colors[own] : _axis);
  }
  for (final (x, y) in now) { p.line([(x - 7, y - 7), (x + 7, y + 7)], _w, 4); p.line([(x - 7, y + 7), (x + 7, y - 7)], _w, 4); }
}

// The largest flow through a network: it is as large as its narrowest cut.
void drawSupply(CoverPen p) {
  const at = [(44.0, 0.0), (190.0, -56.0), (190.0, 56.0), (346.0, 0.0)];
  final top = 6 * p.during(0, .3), low = 8 * p.during(.3, .65), both = p.during(.65, .85), full = p.part >= .85;
  final ways = [(0, 1, top + both, 10), (0, 2, low, 8), (1, 2, both, 4), (1, 3, top, 6), (2, 3, low + both, 9)];
  for (final (from, to, flow, room) in ways) {
    p.line([at[from], at[to]], const Color(0xff20403f), room * 1.7);
    if (flow > .05) p.line([at[from], at[to]], flow >= room - .01 ? _r : _g, flow * 1.7);
    if (flow > .05 && p.time > 0) {
      final way = (p.time * .8 + from * .3 + to * .2) % 1;
      p.dot(_mix(at[from].$1, at[to].$1, way), _mix(at[from].$2, at[to].$2, way), 3, _w);
    }
  }
  for (final (from, to, flow, room) in ways) {
    final x = _mix(at[from].$1, at[to].$1, .5), y = _mix(at[from].$2, at[to].$2, .5);
    p.rect(x - 22, y - 11, 44, 22, const Color(0xff0c1a1c), r: 6, border: flow >= room - .01 ? _r : _g, width: 1.4);
    p.text('${flow.round()}/$room', x, y, 12.5, _w);
  }
  for (final (i, (x, y)) in at.indexed) {
    p.dot(x, y, 24, const Color(0xff17323a), border: _b);
    i == 0 ? p.factory(x, y, _b) : i == 3 ? p.shop(x, y, _y) : p.store(x, y, _b);
  }
  if (full) p.line([(306, -78), (306, 78)], _y, 2.2, dash: 5);
  p.text('${(top + low + both).round()}', 346, -54, 22, full ? _y : _w);
}

// The value of a stock option is computed backwards from the end of the tree.
final _option = () {
  const up = 1.25, down = .8, chance = (1 - down) / (up - down);
  final columns = [[for (var ups = 0; ups <= 3; ups++) math.max(0.0, 100 * math.pow(up, ups) * math.pow(down, 3 - ups) - 100)]];
  while (columns.first.length > 1) {
    final next = columns.first;
    columns.insert(0, [for (var i = 0; i < next.length - 1; i++) chance * next[i + 1] + (1 - chance) * next[i]]);
  }
  return columns;
}();
void drawOption(CoverPen p) {
  double x(int column) => 52 + column * 95;
  double y(int column, int ups) => -(2 * ups - column) * 22.0;
  // The last column is known at once, and the others follow from right to left.
  bool known(int column) => p.part > 0 && p.part >= (3 - column) * .31;
  for (var column = 0; column < 3; column++) {
    for (var ups = 0; ups <= column; ups++) {
      for (final step in const [0, 1]) {
        p.line([(x(column), y(column, ups)), (x(column + 1), y(column + 1, ups + step))], (step == 1 ? _g : _r).withValues(alpha: known(column) ? .9 : .28), 2.4);
      }
    }
  }
  for (final (column, values) in _option.indexed) {
    for (final (ups, value) in values.indexed) {
      final on = known(column), root = column == 0;
      p.rect(x(column) - 30, y(column, ups) - 14, 60, 28, on ? (root ? _y : const Color(0xff1d2f52)) : _dark, r: 7, border: on ? (column == 3 ? _b : _y) : _axis);
      p.text(on ? '€${value.toStringAsFixed(root ? 2 : 0)}' : '?', x(column), y(column, ups), root ? 14 : 15, on ? (root ? const Color(0xff221602) : _w) : _axis);
    }
  }
}

// A thousand random mixes of three stocks show which one pays best for its risk.
final _mixes = () {
  const gain = [.03, .07, .115], risk = [.05, .12, .22], together = [[1, .1, 0], [.1, 1, .35], [0, .35, 1]];
  final random = math.Random(4);
  return [for (var i = 0; i < 260; i++) () {
    final parts = [for (var k = 0; k < 3; k++) -math.log(1 - random.nextDouble())], sum = parts[0] + parts[1] + parts[2];
    var square = 0.0, mean = 0.0;
    for (var a = 0; a < 3; a++) {
      mean += parts[a] / sum * gain[a];
      for (var b = 0; b < 3; b++) { square += parts[a] * parts[b] / sum / sum * risk[a] * risk[b] * together[a][b]; }
    }
    return (math.sqrt(square), mean);
  }()];
}();
double _worth((double, double) mix) => (mix.$2 - .01) / mix.$1;
void drawPortfolio(CoverPen p) {
  double x(double risk) => 44 + risk * 1560;
  double y(double gain) => 74 - gain * 1290;
  p.axes();
  final count = (p.during(0, .9, curve: Curves.linear) * _mixes.length).round();
  (double, double)? best;
  for (final (i, mix) in _mixes.indexed) {
    p.dot(x(mix.$1), y(mix.$2), 2.8, i < count ? _b.withValues(alpha: .7) : _dim.withValues(alpha: .6));
    if (i < count && (best == null || _worth(mix) > _worth(best))) best = mix;
  }
  if (best != null) {
    final slope = _worth(best), end = math.min(.2, .105 / slope);
    p.line([(44, y(.01)), (x(end), y(.01 + slope * end))], _g, 2, dash: 5);
    p.dot(x(best.$1), y(best.$2), 13 * p.pulse, _g.withValues(alpha: .3));
    p.dot(x(best.$1), y(best.$2), 6.5, _g);
  }
  p.text('return', 54, -68, 12.5, _mute, align: 0);
  p.text('risk', 370, 54, 12.5, _mute, align: 1);
}

// Gale-Shapley: people ask one firm after the other, and a firm keeps the best one so far.
final _asked = () {
  const people = [[1, 0, 2, 3], [1, 3, 0, 2], [0, 1, 3, 2], [1, 2, 3, 0]], firms = [[1, 0, 2, 3], [3, 1, 0, 2], [0, 1, 2, 3], [2, 3, 0, 1]];
  final free = [0, 1, 2, 3], next = [0, 0, 0, 0], steps = <(int, int, Map<int, int>)>[];
  var hired = <int, int>{};
  while (free.isNotEmpty) {
    final one = free.removeAt(0), firm = people[one][next[one]++], other = hired[firm];
    if (other == null || firms[firm].indexOf(one) < firms[firm].indexOf(other)) {
      hired = {...hired, firm: one};
      if (other != null) free.add(other);
    } else {
      free.add(one);
    }
    steps.add((one, firm, hired));
  }
  return steps;
}();
void drawJobs(CoverPen p) {
  double y(int i) => -63 + i * 42;
  const colors = [_b, _g, _y, _r];
  final place = p.part * _asked.length, step = math.min(place.floor(), _asked.length - 1), part = place - step, done = p.part >= 1;
  final (one, firm, after) = _asked[step];
  final hired = done ? after : step == 0 ? const <int, int>{} : _asked[step - 1].$3;
  for (final MapEntry(key: to, value: from) in hired.entries) { p.line([(92, y(from)), (298, y(to))], done ? _g : colors[from], 4.5); }
  if (!done && p.part > 0) {
    final way = Curves.easeOut.transform(math.min(1, part * 1.5)), taken = after[firm] == one;
    p.line([(92, y(one)), (_mix(92, 298, way), _mix(y(one), y(firm), way))], part < .66 ? _w : taken ? colors[one] : _r, 3, dash: 5);
  }
  for (var i = 0; i < 4; i++) {
    p.dot(70, y(i), 18, const Color(0xff1a2440), border: colors[i]);
    p.person(70, y(i), colors[i], size: .85);
    p.rect(302, y(i) - 17, 38, 34, const Color(0xff2a2050), r: 6, border: hired.containsKey(i) ? _w : _axis);
    i.isEven ? p.factory(321, y(i), _w) : p.shop(321, y(i), _w);
  }
  if (done) p.tick(366, 0);
}

// A Markov chain: whatever the start, the share of the market ends at the same number.
void drawLoyalty(CoverPen p) {
  final shares = [.1];
  while (shares.length < 10) { shares.add(.8 * shares.last + .3 * (1 - shares.last)); }
  final place = p.part * 9, month = math.min(place.floor(), 8), share = _mix(shares[month], shares[month + 1], place - month);
  for (final (x, color, part) in [(66.0, _b, share), (168.0, _y, 1 - share)]) {
    p.dot(x, 4, 34, Color.lerp(const Color(0xff101a30), color, .22)!, border: color, width: 2.6);
    p.text('${(part * 100).round()}%', x, 4, 17, _w);
  }
  p.line(_sampled(84, 150, (x) => -32 - 14 * math.sin((x - 84) / 66 * math.pi)), _r, 2.4);
  p.arrow(147, -34, 151, -31, _r);
  p.line(_sampled(84, 150, (x) => 40 + 14 * math.sin((x - 84) / 66 * math.pi)), _g, 2.4);
  p.arrow(87, 42, 83, 39, _g);
  p.text('0.2', 117, -61, 14, _r);
  p.text('0.3', 117, 69, 14, _g);
  if (p.time > 0) {
    for (final (go, back) in const [(0.0, false), (.5, false), (.2, true), (.7, true)]) {
      final way = (p.time * .7 + go) % 1, x = back ? 150 - way * 66 : 84 + way * 66;
      p.dot(x, (back ? 40 : -32) + (back ? 14 : -14) * math.sin((x - 84) / 66 * math.pi), 3.4, _w);
    }
  }
  double x(double month) => 236 + month * 15;
  double y(double share) => 66 - share * 190;
  p.axes(left: 230);
  p.line([(230, y(.6)), (372, y(.6))], _g, 1.8, dash: 5);
  p.line([for (var i = 0; i <= month; i++) (x(i / 1), y(shares[i])), (x(place), y(share))], _b, 3.2);
  p.dot(x(place), y(share), 5 * p.pulse, _b);
  p.text('60%', 370, y(.6) - 13, 13, _g, align: 1);
}

// Benford's law: in real invoices the first digits follow a curve. Made-up numbers do not.
void drawFraud(CoverPen p) {
  const real = [.29, .182, .13, .093, .075, .066, .171, .052, .044];
  double x(int i) => 46 + i * 37;
  double y(double share) => 58 - share * 430;
  final checked = p.part * 9;
  for (final (i, share) in real.indexed) {
    final up = (checked - i).clamp(0.0, 1.0), fake = i == 6;
    p.rect(x(i) - 13, y(share), 27, 58 - y(share), _dim, r: 4);
    if (up > 0) p.rect(x(i) - 13, _mix(58, y(share), up), 27, 58 - _mix(58, y(share), up), fake ? _r : _b, r: 4);
    p.text('${i + 1}', x(i) + .5, 72, 14, up > 0 ? _w : _mute);
    if (fake && up >= 1) p.text('!', x(i), y(share) - 15, 22 * p.pulse, _r);
  }
  final law = [for (var i = 0; i < 9; i++) (x(i), y(math.log(1 + 1 / (i + 1)) / math.ln10))];
  p.line(law, _y, 2.8);
  for (final (x, y) in law) { p.dot(x, y, 3.6, _y); }
  p.text('log₁₀(1 + 1/d)', 368, -66, 14, _y, align: 1);
}

// An RSA signature: only one key can sign, and everybody can check.
void drawContract(CoverPen p) {
  final signed = p.during(.1, .45), checked = p.during(.55, .9);
  void paper(double x, bool done) {
    p.rect(x, -62, 92, 124, _w, r: 6);
    for (final (i, wide) in const [64.0, 52.0, 64.0, 40.0].indexed) { p.rect(x + 14, -46 + i * 13, wide, 5, const Color(0xffc3d3d6), r: 2); }
    p.text('4', x + 46, 22, 20, const Color(0xff0369a1));
    if (done) p.text('16', x + 46, 45, 17, const Color(0xffb45309));
  }
  paper(26, false);
  if (signed >= 1) paper(270, true) ; else p.rect(270, -62, 92, 124, const Color(0xff10282c), r: 6, border: const Color(0xff2b5a60));
  p.line([(130, -14), (258, -14)], const Color(0xff2b5a60), 2.4);
  if (signed > 0) p.arrow(130, -14, 130 + 128 * math.max(.1, signed), -14, _y, width: 3);
  final x = 130 + 128 * signed;
  if (signed < 1) {
    p.dot(x - 8, -36, 7, Colors.transparent, border: _y, width: 3.6);
    p.line([(x - 1, -36), (x + 17, -36), (x + 17, -29)], _y, 3.6);
    p.line([(x + 10, -36), (x + 10, -31)], _y, 3.6);
  } else {
    p.text('4⁷ mod 33 = 16', 194, -36, 13, _y);
  }
  if (checked > .2) p.text('16³ mod 33 = 4', 194, 14, 13, _g);
  if (checked >= 1) p.tick(362, -60, size: 1.25 * p.pulse);
}

// Amdahl's law: more workers help less and less, because a part of the work cannot be shared.
void drawTeam(CoverPen p) {
  double speed(double workers) => 1 / (.1 + .9 / workers);
  double x(double workers) => 44 + workers * 6.4;
  double y(double speed) => 66 - speed * 12.6;
  final workers = 1 + p.part * 49;
  p.axes();
  p.line([(44, y(10)), (372, y(10))], _r, 2, dash: 5);
  p.line([(x(1), y(1)), (x(11), y(11))], _mute.withValues(alpha: .6), 1.6, dash: 3);
  p.curve(x(1), x(50), (at) => y(speed((at - 44) / 6.4)), _g.withValues(alpha: .3), 1.6, dash: 4);
  p.curve(x(1), x(workers), (at) => y(speed((at - 44) / 6.4)), _g, 3.6);
  p.dot(x(workers), y(speed(workers)), 6.5 * p.pulse, _g);
  p.text('10×', 368, y(10) - 12, 14, _r, align: 1);
  p.text('${speed(workers).toStringAsFixed(1)}×', math.min(x(workers) + 8, 352), y(speed(workers)) + 20, 16, _g);
  for (var i = 0; i < workers.round(); i++) { p.dot(214 + i % 17 * 9.2, 36 + i ~/ 17 * 9.2, 3, _b); }
}

// The 80/20 rule: a few goods bring most of the sales, so they stay in the cache.
final _power = math.log(.8) / math.log(.2);
void drawEighty(CoverPen p) {
  double sum(double goods) => math.pow(goods, _power).toDouble();
  double x(double goods) => 44 + goods * 326;
  double y(double share) => 60 - share * 128;
  p.axes(bottom: 60);
  for (var i = 0; i < 20; i++) {
    final share = sum((i + 1) / 20) - sum(i / 20), lit = p.part > 0 && i / 20 < p.part, high = math.min(118.0, share * 190);
    p.rect(x(i / 20) + 1.5, 60 - high, 13.3, high, !lit ? _dim : i < 4 ? _g : i < 10 ? _b : const Color(0xff64749c), r: 2);
  }
  p.curve(46, x(1), (at) => y(sum((at - 44) / 326)), _y.withValues(alpha: .3), 1.6, dash: 4);
  p.curve(46, x(p.part), (at) => y(sum((at - 44) / 326)), _y, 3.4);
  if (p.part >= .2) {
    p.line([(44, y(.8)), (x(.2), y(.8)), (x(.2), 60)], _w.withValues(alpha: .8), 1.5, dash: 4);
    p.dot(x(.2), y(.8), 6 * p.pulse, _y);
    p.text('20% → 80%', x(.2) + 14, y(.8) + 22, 16, _w, align: 0);
  }
  for (final (at, name, color) in const [(.1, 'A', _g), (.35, 'B', _b), (.75, 'C', _mute)]) { p.text(name, x(at), 73, 14, color); }
}

// The bullwhip effect: a small change at the shop becomes a big wave at the factory.
void drawBullwhip(CoverPen p) {
  final end = 82 + 290 * p.part;
  for (final (i, (y, high, color)) in const [(-66.0, 3.0, _b), (-30.0, 7.0, _g), (12.0, 13.0, _y), (58.0, 22.0, _r)].indexed) {
    double wave(double x) => y - high * math.sin((x - 82) / 22 - i * .9 + p.time * .6) * (1 - math.exp(-(x - 72) / 40));
    p.line([(82, y), (372, y)], const Color(0xff24365a), 1.2);
    p.curve(82, 372, wave, color.withValues(alpha: .25), 1.4, dash: 4);
    p.curve(82, end, wave, color, 3.2);
    p.dot(end, wave(end), 4.6, color);
    switch (i) { case 0: p.person(44, y, color); case 1: p.shop(44, y, color); case 2: p.store(44, y, color); default: p.factory(44, y, color); }
  }
}

// Logistic regression: a curve learns who pays a loan back, and where the bank says yes.
final _loans = () {
  final random = math.Random(5);
  return [for (var i = 0; i < 44; i++) () { final score = random.nextDouble(); return (score, random.nextDouble() < _pays(score, 11), random.nextDouble() * 10 - 5); }()];
}();
double _pays(double score, double steep) => 1 / (1 + math.exp(-(score - .5) * steep));
void drawLoan(CoverPen p) {
  double x(double score) => 52 + score * 314;
  double y(double chance) => 54 - chance * 116;
  final learned = p.during(0, .65), limit = .5 + math.log(4) / 11, decided = p.during(.7, 1);
  p.axes();
  if (decided > 0) p.rect(x(limit), -76, (372 - x(limit)) * decided, 142, _g.withValues(alpha: .15));
  for (final (score, paid, off) in _loans) { p.dot(x(score), y(paid ? 1 : 0) + off, 4, paid ? _b : _r); }
  p.curve(x(0), x(1), (at) => y(_pays((at - 52) / 314, .4 + 10.6 * learned)), _v, 3.6);
  if (decided > 0) {
    p.line([(x(limit), -76), (x(limit), 66)], _g, 2.2, dash: 5);
    p.line([(44, y(.8)), (x(limit), y(.8))], _mute, 1.4, dash: 4);
    p.dot(x(limit), y(.8), 6.5 * p.pulse, _y);
    p.text('80%', 52, y(.8) + 13, 13, _mute, align: 0);
  }
  if (decided >= 1) p.tick(334, 10);
}

// Leontief: every sector needs the others, so more must be made than people buy.
const _needs = [[.2, .3, .1], [.1, .3, .2], [.2, .1, .2]], _bought = [50.0, 80.0, 60.0];
final _made = () {
  final rounds = [_bought];
  while (rounds.length < 16) { rounds.add([for (var i = 0; i < 3; i++) _bought[i] + [for (var j = 0; j < 3; j++) _needs[i][j] * rounds.last[j]].reduce((a, b) => a + b)]); }
  return rounds;
}();
void drawEconomy(CoverPen p) {
  final place = p.part * 14, round = place.floor(), now = [for (var i = 0; i < 3; i++) _mix(_made[round][i], _made[round + 1][i], place - round)];
  p.text('x = d + A · x', 195, -68, 16, _y);
  for (final (i, row) in _needs.indexed) {
    final y = -44 + i * 43.0;
    i == 0 ? p.store(36, y + 18, _w) : i == 1 ? p.factory(36, y + 18, _w) : p.person(36, y + 17, _w);
    for (final (j, need) in row.indexed) {
      p.rect(64 + j * 50, y, 46, 36, Color.lerp(const Color(0xff26231a), _y, need * 2.4)!, r: 5);
      p.text('$need', 87 + j * 50, y + 18, 14, need > .25 ? const Color(0xff221602) : _w);
    }
    p.rect(226, y, 50, 36, const Color(0xff1f3a63), r: 5);
    p.text('${_bought[i].round()}', 251, y + 18, 15, _w);
    p.arrow(284, y + 18, 298, y + 18, _axis);
    p.rect(306, y, 60, 36, const Color(0xff12382a), r: 5, border: _g);
    p.text('${now[i].round()}', 336, y + 18, 17, p.part >= 1 ? _g : _w);
  }
}

// An A/B test: with more visitors the curves get narrow, and chance can be ruled out.
double _chance(double z) {
  // The part of a normal distribution beyond z on both sides (Abramowitz and Stegun 7.1.26).
  final x = z / math.sqrt2, t = 1 / (1 + .3275911 * x);
  return t * (.254829592 + t * (-.284496736 + t * (1.421413741 + t * (-1.453152027 + t * 1.061405429)))) * math.exp(-x * x);
}
void drawOffers(CoverPen p) {
  const a = .04, b = .048;
  final visitors = 400 + 9600 * p.part;
  double error(double rate) => math.sqrt(rate * (1 - rate) / visitors);
  double x(double rate) => 195 + (rate - .044) * 15500;
  p.line([(20, 58), (370, 58)], _axis, 2);
  for (final (rate, color, name) in const [(a, _b, 'A'), (b, _y, 'B')]) {
    final wide = error(rate) * 15500, high = math.min(100.0, 100 * math.sqrt(visitors / 10000));
    double bell(double at) => 58 - high * math.exp(-math.pow((at - x(rate)) / wide, 2) / 2);
    final from = math.max(20.0, x(rate) - 3.4 * wide), to = math.min(370.0, x(rate) + 3.4 * wide), curve = _sampled(from, to, bell);
    p.area([(from, 58), ...curve, (to, 58)], color.withValues(alpha: .26));
    p.line(curve, color, 3);
    p.text(name, x(rate), 73, 16, color);
  }
  final chance = _chance((b - a) / math.sqrt(error(a) * error(a) + error(b) * error(b))), sure = chance < .05;
  p.rect(262, -82, 106, 28, sure ? const Color(0xff12382a) : const Color(0xff33203f), r: 7, border: sure ? _g : _r);
  p.text('p = ${chance.toStringAsFixed(3)}', 315, -68, 14, sure ? _g : _r);
}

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

// A decision tree: every plan is worth the average of what can happen. It is worked out from the end to the start.
const _plans = [(-35.0, 48, 'new'), (44.0, 38, 'old')];
const _outcomes = [(-58.0, 60, 100), (-12.0, 40, -30), (24.0, 80, 40), (64.0, 20, 30)];
void drawDecision(CoverPen p) {
  final back = p.during(0, .4), worth = p.during(.35, .7), chosen = p.during(.78, .95);
  for (final (k, (y, _, name)) in _plans.indexed) {
    final color = Color.lerp(_axis, k == 0 ? _g : _dim, chosen)!;
    p.line([(40, 4), (160, y)], color, k == 0 ? _mix(2, 4, chosen) : 2);
    p.text(name, 94, k == 0 ? -32 : 42, 13, k == 0 ? _w : Color.lerp(_w, _mute, chosen)!);
  }
  for (final (i, (y, percent, euro)) in _outcomes.indexed) {
    final from = _plans[i ~/ 2].$1;
    p.line([(160, from), (296, y)], _axis, 2);
    if (back > 0) p.line([(296, y), (_mix(296, 160, back), _mix(y, from, back))], euro > 0 ? _b : _r, 2.6);
    p.text('$percent%', 230, (y + from) / 2 - 10, 12, _mute);
    p.text(euro < 0 ? '−€${-euro}' : '€$euro', 304, y, 16, euro > 0 ? _w : _r, align: 0);
  }
  for (final (k, (y, euro, _)) in _plans.indexed) {
    p.dot(160, y, 21, _dark, border: Color.lerp(_y, k == 0 ? _g : _axis, chosen)!, width: k == 0 ? 2 + chosen : 2);
    if (worth > 0) p.text('€${(euro * worth).round()}', 160, y, 13, k == 0 ? _y : Color.lerp(_y, _mute, chosen)!);
  }
  p.rect(26, -10, 28, 28, _dark, r: 5, border: chosen >= 1 ? _g : _y, width: 2.4);
  if (chosen < 1) { p.text('?', 40, 4, 16, _y); } else { p.line([(33, 4), (38, 10), (47, -2)], _g, 3); }
}

// A search tree: every question leaves only half of the products.
const _keys = [[50], [25, 75], [12, 37, 62, 87], [6, 18, 31, 43, 56, 68, 81, 93]];
const _way = [0, 1, 2, 5];
void drawSearch(CoverPen p) {
  double x(int level, int i) => 20 + 350 * (2 * i + 1) / (2 << level);
  double y(int level) => -58 + level * 39.0;
  final asked = p.part * 4;
  // The other half falls away as soon as the question above is answered.
  double gone(int level, int i) {
    for (var up = 1; up <= level; up++) {
      final node = i >> (level - up);
      if (node != _way[up]) return node >> 1 == _way[up - 1] ? (asked - up).clamp(0.0, .5) * 2 : 1;
    }
    return 0;
  }
  for (final lines in const [true, false]) {
    for (var level = 0; level < 4; level++) {
      for (final (i, key) in _keys[level].indexed) {
        final off = gone(level, i), here = _way[level] == i && asked > level, found = here && level == 3 && p.part >= 1;
        if (lines) {
          if (level > 0) p.line([(x(level - 1, i >> 1), y(level - 1)), (x(level, i), y(level))], here ? _y : Color.lerp(_axis, _dark, off)!, here ? 3 : 1.6);
        } else {
          p.rect(x(level, i) - 17, y(level) - 12, 34, 24, found ? _g : here ? const Color(0xff4a3a12) : Color.lerp(const Color(0xff1d3357), const Color(0xff101a2f), off)!, r: 6,
            border: found ? _w : here ? _y : Color.lerp(_axis, _dark, off)!);
          p.text('$key', x(level, i), y(level), 14, found ? const Color(0xff06281a) : here ? _y : Color.lerp(_w, _dim, off)!);
        }
      }
    }
  }
  p.text('68?', 24, -58, 19, _y, align: 0);
}

// A join: the same number in both tables brings a customer and an order together.
const _names = ['Ana', 'Ben', 'Cem'], _orders = [(2, 40), (1, 25), (2, 60)], _ids = [_y, _b, _v];
void drawJoin(CoverPen p) {
  double y(int row) => -44 + row * 38.0;
  void cell(double x, double at, double w, String text, Color color, bool lit) {
    p.rect(x, at, w, 32, lit ? const Color(0xff1f3a63) : _dark, r: 4, border: lit ? color : _dim);
    p.text(text, x + w / 2, at + 16, 14, color);
  }
  final place = p.part * 3, now = math.min(place.floor(), 2), inside = place - now;
  p.text('customer', 58, -62, 12, _mute);
  p.text('order', 193, -62, 12, _mute);
  for (final (i, name) in _names.indexed) {
    final lit = p.part > 0 && _orders[now].$1 == i + 1;
    cell(14, y(i), 28, '${i + 1}', _ids[i], lit);
    cell(44, y(i), 58, name, _w, lit);
  }
  for (final (j, (id, euro)) in _orders.indexed) {
    final part = j < now ? 1.0 : j == now ? inside : 0.0, lit = part > 0;
    cell(150, y(j), 28, '$id', _ids[id - 1], lit);
    cell(180, y(j), 56, '€$euro', _w, lit);
    final reach = (part * 2.5).clamp(0.0, 1.0), from = y(id - 1) + 16, to = y(j) + 16;
    if (lit) p.line([(150, to), (_mix(150, 102, reach), _mix(to, from, reach))], _ids[id - 1], 3);
    final come = Curves.easeOut.transform(((part - .4) / .5).clamp(0.0, 1.0));
    p.rect(270, y(j), 106, 32, const Color(0xff101a2f), r: 4, border: _dim);
    if (come <= 0) continue;
    p.arrow(240, to, _mix(242, 264, come), to, _g);
    p.rect(270, y(j), 106 * come, 32, const Color(0xff12382a), r: 4, border: _g);
    if (come > .8) p.text('${_names[id - 1]} €$euro', 323, to, 14, _w);
  }
}

// Bayes: 200 payments, 4 of them are fraud. The alarm finds all of them, but it is also wrong for 10 good ones.
const _frauds = {33, 87, 121, 166}, _wrong = {8, 29, 52, 71, 95, 104, 138, 149, 175, 190};
void drawAlarm(CoverPen p) {
  final scan = 14 + p.during(0, .88, curve: Curves.linear) * 268;
  var hits = 0, alarms = 0;
  for (var i = 0; i < 200; i++) {
    final x = 24 + (i ~/ 10) * 13.0, y = -62 + (i % 10) * 14.0, fraud = _frauds.contains(i), alarm = (fraud || _wrong.contains(i)) && x <= scan;
    if (alarm) alarms++;
    if (alarm && fraud) hits++;
    p.dot(x, y, 3.6, fraud ? _r : alarm ? _b : x <= scan ? const Color(0xff2b5f86) : const Color(0xff24385c));
    if (alarm) p.dot(x, y, 6.6, Colors.transparent, border: _y, width: 1.8);
  }
  if (p.part < .88) p.line([(scan + 5, -72), (scan + 5, 74)], _y.withValues(alpha: .7), 2);
  p.text('alarm', 330, -52, 13, _y);
  p.text('$alarms', 330, -30, 22, _y);
  p.text('fraud', 330, 0, 13, _r);
  p.text('$hits', 330, 22, 22, _r);
  final sure = p.part >= .92;
  p.text(sure ? '${(hits / alarms * 100).round()}%' : '?', 330, 60, sure ? 24 * (2 + p.pulse) / 3 : 20, sure ? _g : _axis);
}

// A fold from the right: money of a later year is worth less today, 10 % for every year.
const _cash = [-100.0, 50.0, 50.0, 50.0];
final _worths = () {
  final result = [..._cash];
  for (var i = _cash.length - 2; i >= 0; i--) { result[i] += result[i + 1] / 1.1; }
  return result;
}();
void drawInvestment(CoverPen p) {
  double x(int year) => 52 + year * 95.0;
  String euro(double value) => value < 0 ? '−€${-value.round()}' : '€${value.round()}';
  final steps = p.part * 4;
  for (final (year, cash) in _cash.indexed) {
    // The last year comes first.
    final at = 3 - year, own = (steps - at).clamp(0.0, 1.0), here = own >= .5, last = year == 0 && here;
    p.text('$year', x(year), -66, 12, _mute);
    p.rect(x(year) - 35, -52, 70, 34, _dark, r: 6, border: own > 0 ? (cash < 0 ? _r : _b) : _dim);
    p.text(euro(cash), x(year), -35, 16, cash < 0 ? _r : _b);
    p.line([(x(year), -18), (x(year), 24)], _dim, 2);
    if (own > 0) p.line([(x(year), -18), (x(year), _mix(-18, 24, (own * 2).clamp(0.0, 1.0)))], _b, 2.6);
    p.rect(x(year) - 35, 24, 70, 38, last ? const Color(0xff12382a) : _dark, r: 6, border: last ? _g : here ? _y : _dim, width: last ? 2 * p.pulse : 1.6);
    if (here) p.text(euro(_worths[year]), x(year), 43, 17, last ? _g : _y);
    if (year == 0) continue;
    final on = ((steps - at - .5) * 2).clamp(0.0, 1.0);
    if (on > 0) p.arrow(x(year) - 36, 43, _mix(x(year) - 40, x(year - 1) + 38, on), 43, _v);
    p.text('÷1.1', x(year) - 47.5, 72, 11.5, on > 0 ? _v : _axis);
  }
}

// An automaton: every coin leads to the next state. At €3 the goods come out.
const _coinsIn = [[1, 2], [2, 1], [1, 1, 1]];
void drawMachine(CoverPen p) {
  const y = 2.0, r = 22.0;
  double x(int state) => 52 + state * 95.0;
  _P arc(int from, double part) => (_mix(x(from) + 8, x(from + 2) - 8, part), y - r + 1 - 128 * part * (1 - part));
  final place = p.part * 3, now = math.min(place.floor(), 2), coins = _coinsIn[now], inside = (place - now) * (coins.length + .6);
  final step = math.min(inside.floor(), coins.length), move = step < coins.length ? Curves.easeInOut.transform(inside - step) : 0.0;
  final state = coins.take(step).fold(0, (sum, coin) => sum + coin), sold = state == 3;
  for (var i = 0; i < 3; i++) {
    final lit = move > 0 && state == i && coins[step] == 1;
    p.arrow(x(i) + r + 2, y, x(i + 1) - r - 5, y, lit ? _y : _axis);
    p.text('1', x(i) + 47.5, y + 13, 13, lit ? _y : _mute);
  }
  for (var i = 0; i < 2; i++) {
    final lit = move > 0 && state == i && coins[step] == 2, color = lit ? _y : _axis;
    p.line([for (var k = 0; k <= 20; k++) arc(i, k / 20)], color, 2.4);
    final (x1, y1) = arc(i, .93);
    p.arrow(x1, y1, arc(i, 1).$1, arc(i, 1).$2, color);
    p.text('2', arc(i, .5).$1, arc(i, .5).$2 - 10, 13, lit ? _y : _mute);
  }
  for (var i = 0; i < 4; i++) {
    final here = p.part > 0 && state == i && move == 0 || i == 3 && sold;
    p.dot(x(i), y, r, here ? (i == 3 ? const Color(0xff12382a) : const Color(0xff4a3a12)) : _dark, border: i == 3 ? _g : here ? _y : _b);
    if (i == 3) p.dot(x(i), y, r - 5, Colors.transparent, border: _g, width: 1.4);
    p.text('€$i', x(i), y, 14, i == 3 ? _g : _w);
  }
  if (step < coins.length) {
    final (cx, cy) = coins[step] == 2 ? arc(state, move) : (_mix(x(state), x(state + 1), move), y);
    if (p.part > 0) p.dot(cx, cy, 8 * p.pulse, _y);
  }
  // The coins of this customer.
  for (final (i, coin) in coins.indexed) {
    final used = i < step;
    p.dot(52 + i * 36, 58, 14, used ? _dim : _y);
    p.text('$coin', 52 + i * 36, 58, 15, used ? _mute : const Color(0xff3a2a05));
  }
  for (var i = 0; i < 3; i++) { if (i < now || i == now && sold) p.tick(276 + i * 34, 58); }
}

// A syntax tree: a formula is taken apart, and then worked out from the leaves to the root.
void drawFormula(CoverPen p) {
  const nodes = [(236.0, -54.0, '×', .5), (156.0, 2.0, '100', .5), (316.0, 2.0, '+', .5), (268.0, 58.0, '1', .5), (364.0, 58.0, '0.19', .5)];
  const parents = [0, 0, 0, 2, 2];
  final grown = p.during(0, .45, curve: Curves.linear) * 5, plus = p.during(.5, .7), times = p.during(.75, .95);
  p.text('100·(1+0.19)', 14, -54, 15, _mute, align: 0);
  for (final (i, (x, y, _, _)) in nodes.indexed) {
    if (i == 0) continue;
    final (px, py, _, _) = nodes[parents[i]];
    final seen = (grown - i).clamp(0.0, 1.0), up = parents[i] == 0 ? times : plus;
    p.line([(px, py), (x, y)], _dim, 2);
    if (seen > 0) p.line([(px, py), (_mix(px, x, seen), _mix(py, y, seen))], _b, 2.4);
    if (up > 0) p.line([(x, y), (_mix(x, px, up), _mix(y, py, up))], _y, 3.4);
  }
  for (final (i, (x, y, name, align)) in nodes.indexed) {
    final seen = grown > i, value = i == 0 && times >= 1 ? '€119' : i == 2 && plus >= 1 ? '1.19' : name, known = value != name;
    final wide = i == 0 && known ? 62.0 : name.length > 2 || known ? 50.0 : 34.0;
    p.rect(math.min(x - wide / 2, 386 - wide), y - 15, wide, 30, i == 0 && known ? const Color(0xff12382a) : known ? const Color(0xff4a3a12) : _dark, r: 8,
      border: !seen ? _dim : i == 0 && known ? _g : known ? _y : _b, width: 2);
    p.text(value, math.min(x, 386 - wide / 2), y, i == 0 && known ? 18 : 15, !seen ? _axis : i == 0 && known ? _g : known ? _y : _w, align: align);
  }
  p.text('net', 100, 2, 12, _mute);
  p.text('tax', 364, 82, 11, _mute);
}

// Path planning: a wave runs through the free fields. The way back along it is the shortest one.
const _cols = 15, _rows = 6;
bool _shelf(int x, int y) => (x == 3 || x == 9) && y < 4 || (x == 6 || x == 12) && y > 1;
final _wave = () {
  const start = (0, 1), goal = (14, 4);
  final far = {start: 0}, before = <(int, int), (int, int)>{}, open = [start];
  for (var i = 0; i < open.length; i++) {
    final (x, y) = open[i];
    for (final next in [(x + 1, y), (x, y + 1), (x, y - 1), (x - 1, y)]) {
      if (next.$1 < 0 || next.$2 < 0 || next.$1 >= _cols || next.$2 >= _rows || _shelf(next.$1, next.$2) || far.containsKey(next)) continue;
      far[next] = far[open[i]]! + 1;
      before[next] = open[i];
      open.add(next);
    }
  }
  final way = [goal];
  while (way.last != start) { way.add(before[way.last]!); }
  return (far: far, way: way.reversed.toList());
}();
void drawRobot(CoverPen p) {
  _P at((int, int) field) => (27 + field.$1 * 24.0, -60 + field.$2 * 25.0);
  final goal = _wave.way.length - 1, seen = p.during(0, .55, curve: Curves.linear) * goal, drive = p.during(.6, 1) * goal;
  for (var x = 0; x < _cols; x++) {
    for (var y = 0; y < _rows; y++) {
      final (cx, cy) = at((x, y));
      final far = _wave.far[(x, y)] ?? 999;
      p.rect(cx - 11, cy - 11.5, 22, 23, _shelf(x, y) ? const Color(0xff6b4a2a) : p.part > 0 && far <= seen ? Color.lerp(const Color(0xff1f6f9c), const Color(0xff17304f), far / goal)! : _dark, r: 3);
      if (_shelf(x, y)) p.line([(cx - 8, cy), (cx + 8, cy)], const Color(0xffa87842), 2);
    }
  }
  final (gx, gy) = at(_wave.way.last);
  final done = p.part >= 1, step = math.min(drive.floor(), goal - 1);
  final (ax, ay) = at(_wave.way[step]);
  final (bx, by) = at(_wave.way[step + 1]);
  final rx = _mix(ax, bx, drive - step), ry = _mix(ay, by, drive - step);
  if (seen >= goal) p.line([for (final field in _wave.way) at(field)], _y.withValues(alpha: .45), 2.4, dash: 4);
  if (drive > 0) p.line([for (final field in _wave.way.take(step + 1)) at(field), (rx, ry)], _y, 3.4);
  if (!done) { p.rect(gx - 8, gy - 8, 16, 16, _v, r: 2); p.line([(gx, gy - 8), (gx, gy + 8)], _w, 2); }
  p.rect(rx - 10, ry - 9, 20, 18, done ? _g : _y, r: 6);
  p.dot(rx - 4, ry - 1, 2.2, _dark);
  p.dot(rx + 4, ry - 1, 2.2, _dark);
}

// A differential equation: at every place the field shows the direction. The sales follow it up to the limit of the market.
void drawGrowth(CoverPen p) {
  double x(double year) => 44 + year * 32.4;
  double y(double share) => 66 - share * 122;
  double sales(double year) => 1 / (1 + (1 / .03 - 1) * math.exp(-.9 * year));
  p.axes();
  for (var i = 0; i < 10; i++) {
    for (var j = 0; j < 8; j++) {
      final cx = x(i + .5), share = .07 + j * .13, cy = y(share);
      if (cx > 205 && share < .15) continue;
      final slope = -.9 * share * (1 - share) * 122 / 32.4, half = 8 / math.sqrt(1 + slope * slope);
      p.line([(cx - half, cy - half * slope), (cx + half, cy + half * slope)], const Color(0xff35507e), 1.8);
    }
  }
  p.line([(44, y(1)), (372, y(1))], _v, 1.8, dash: 5);
  final now = p.part * 10;
  p.curve(44, x(now), (at) => y(sales((at - 44) / 32.4)), _g, 4);
  p.dot(x(now), y(sales(now)), 6 * p.pulse, _g);
  p.text('y′ = r·y·(1−y)', 366, 50, 14, _mute, align: 1);
}

// A transaction: both accounts change, or none does. After a crash everything goes back.
void drawBooks(CoverPen p) {
  final first = p.during(.08, .2), undo = p.during(.4, .5), again = p.during(.56, .68), second = p.during(.7, .84), done = p.part >= .88;
  final bank = 150 - 50 * (first - undo + again), machine = 50 + 50 * second, sum = (bank + machine).round(), crash = p.part >= .24 && p.part < .5;
  for (final (x, name, value) in [(24.0, 'bank', bank), (246.0, 'machine', machine)]) {
    p.rect(x, -56, 120, 70, _dark, r: 8, border: done ? _g : crash ? _r : _b, width: 2);
    p.line([(x + 12, -30), (x + 108, -30)], _axis, 1.6);
    p.text(name, x + 60, -43, 13, _mute);
    p.text('€${value.round()}', x + 60, -7, 22, _w);
  }
  p.arrow(152, -14, 238, -14, done ? _g : _axis, width: 3);
  p.text('€50', 195, -32, 15, _y);
  final way = again > 0 ? (again + second) / 2 : first / 2 * (1 - undo);
  if (way > 0 && way < 1) { p.dot(_mix(152, 238, way), -14, 8, _y); p.text('€', _mix(152, 238, way), -14, 11, const Color(0xff3a2a05)); }
  if (crash) {
    p.dot(195, 12, 13, _r);
    p.line([(190, 7), (200, 17)], _w, 3);
    p.line([(200, 7), (190, 17)], _w, 3);
  }
  p.text('€${bank.round()} + €${machine.round()} = €$sum', 195, 48, 18, sum == 200 ? (done ? _g : _w) : _r);
  if (done) p.tick(336, 48, size: p.pulse);
}

// Two equations: IT and power need each other. Step by step the costs of both are found.
void drawShared(CoverPen p) {
  double x(double it) => 60 + it * 2.45;
  double y(double power) => 66 - power * 1.12;
  p.axes(left: 60);
  p.line([(x(40), y(0)), (x(115), y(125))], _b, 3);
  p.line([(x(0), y(30)), (x(125), y(117.5))], _v, 3);
  final points = <_P>[(40, 0)];
  for (var i = 0; i < 6; i++) {
    final power = 30 + .7 * points.last.$1;
    points.addAll([(points.last.$1, power), (40 + .6 * power, power)]);
  }
  final place = p.part * (points.length - 1), at = math.min(place.floor(), points.length - 2), part = place - at;
  final now = (_mix(points[at].$1, points[at + 1].$1, part), _mix(points[at].$2, points[at + 1].$2, part)), done = p.part >= 1;
  p.line([for (final (a, b) in points.take(at + 1)) (x(a), y(b)), (x(now.$1), y(now.$2))], _y, 2.8);
  p.dot(x(now.$1), y(now.$2), 6.5 * p.pulse, done ? _g : _y);
  p.text('power', 54, -66, 12, _v, align: 1);
  p.text('IT', 370, 77, 12, _b, align: 1);
  p.text('IT = 40 + 0.6·power', 374, 28, 12, _b, align: 1);
  p.text('power = 30 + 0.7·IT', 374, 47, 12, _v, align: 1);
  p.text('€${now.$1.round()}', 104, -44, 20, done ? _g : _y);
}

// A greedy algorithm: always the biggest coin that still fits.
const _change = [200, 200, 100, 50, 20, 2, 2];
void drawChange(CoverPen p) {
  final place = p.part * _change.length, given = math.min(place.floor(), _change.length);
  var rest = 574, x = 20.0;
  for (final coin in _change.take(given)) { rest -= coin; }
  p.text('€${(rest / 100).toStringAsFixed(2)}', 195, -58, 24, rest == 0 ? _g : _w);
  p.rect(20, -36, 350, 14, _dark, r: 7);
  if (rest > 0) p.rect(20, -36, math.max(14, 350 * rest / 574), 14, _b, r: 7);
  for (final (i, coin) in _change.indexed) {
    final r = switch (coin) { 200 => 27.0, 100 => 24.0, 50 => 25.0, 20 => 22.0, _ => 17.0 }, part = Curves.easeOut.transform((place - i + .6).clamp(0.0, 1.0)), copper = coin < 10;
    x += r;
    if (part > 0) {
      final y = _mix(-29, 34, part), big = coin >= 100;
      p.dot(x, y, r * _mix(.4, 1, part), copper ? const Color(0xffc9743a) : coin == 200 ? const Color(0xffd5dbe4) : _y);
      if (big) p.dot(x, y, (r - 7) * _mix(.4, 1, part), coin == 200 ? _y : const Color(0xffd5dbe4));
      if (part > .6) p.text(big ? '€${coin ~/ 100}' : '$coin', x, y, copper ? 13 : 16, const Color(0xff3a2a05));
    } else {
      p.dot(x, 34, r, Colors.transparent, border: _dim, width: 1.6);
    }
    x += r + 5;
  }
}

// The central limit theorem: one basket can be anything, but the average of many makes a bell.
final _baskets = () {
  const one = [.5, .2, .1, .2];
  var now = one;
  final result = [one];
  for (var n = 1; n < 16; n *= 2) {
    final next = List.filled(2 * now.length - 1, 0.0);
    for (final (i, a) in now.indexed) { for (final (j, b) in now.indexed) { next[i + j] += a * b; } }
    result.add(now = next);
  }
  return result;
}();
void drawBaskets(CoverPen p) {
  double x(double euro) => 66 + (euro - 10) * 9.4;
  final place = p.part * 5, at = math.min(place.floor(), 4), chances = _baskets[at], most = chances.reduce(math.max), last = at == 4;
  final up = p.part == 0 ? .25 : Curves.easeOut.transform(((place - at) * 2.2).clamp(.25, 1.0)), step = 30 / (chances.length - 1), wide = math.min(44.0, step * 9.4 * .78);
  for (final (i, chance) in chances.indexed) {
    final high = 128 * chance / most * up;
    if (high > .4) p.rect(x(10 + i * step) - wide / 2, 66 - high, wide, high, last ? const Color(0xff2f80b8) : _b.withValues(alpha: .75), r: math.min(3, wide / 3));
  }
  p.line([(44, 66), (372, 66)], _axis, 2);
  // Average 20, variance 140 for one basket.
  final bell = p.during(.86, 1);
  double curve(double at) => 66 - 128 * math.exp(-math.pow((at - 66) / 9.4 + 10 - 20, 2) / (2 * 140 / 16));
  if (bell > 0) p.curve(50, _mix(50, 366, bell), curve, _y, 3.4);
  for (final euro in const [10, 20, 30, 40]) { p.text('€$euro', x(euro / 1), 77, 11.5, _mute); }
  p.text('n = ${1 << at}', 366, -56, 20, last ? _y : _w, align: 1);
}

// Overfitting: a curve that hits every known point is worse for the new ones.
const _known = [(-.95, .32), (-.7, -.12), (-.45, .1), (-.2, -.42), (.05, -.16), (.3, -.38), (.55, .16), (.78, .2), (.97, .85)];
const _new = [(-.84, .37), (-.33, -.4), (.18, -.42), (.43, .12), (.88, .36)];
final _fits = () {
  // Least squares for every degree from 1 to 7.
  List<double> fit(int degree) {
    final n = degree + 1, rows = [for (var i = 0; i < n; i++) [for (var j = 0; j <= n; j++)
      _known.fold(0.0, (sum, one) => sum + math.pow(one.$1, i) * (j < n ? math.pow(one.$1, j) : one.$2))]];
    for (var i = 0; i < n; i++) {
      final best = [for (var k = i; k < n; k++) k].reduce((a, b) => rows[a][i].abs() >= rows[b][i].abs() ? a : b), row = rows[best];
      rows[best] = rows[i];
      rows[i] = row;
      for (var k = 0; k < n; k++) {
        if (k == i) continue;
        final times = rows[k][i] / row[i];
        for (var j = i; j <= n; j++) { rows[k][j] -= times * row[j]; }
      }
    }
    return [for (var i = 0; i < n; i++) rows[i][n] / rows[i][i]];
  }
  return [for (var degree = 1; degree <= 7; degree++) fit(degree)];
}();
double _fitted(int k, double x) => _fits[k].reversed.fold(0.0, (sum, one) => sum * x + one);
double _miss(int k, List<_P> points) => math.sqrt(points.fold(0.0, (sum, one) => sum + math.pow(_fitted(k, one.$1) - one.$2, 2)) / points.length);
final _misses = [for (final points in [_known, _new]) [for (var k = 0; k < 7; k++) _miss(k, points)]];
final _bestFit = [for (var k = 0; k < 7; k++) k].reduce((a, b) => _misses[1][a] <= _misses[1][b] ? a : b);
void drawTooGood(CoverPen p) {
  double x(double at) => 134 + at * 104;
  double y(double at) => 2 - at * 74;
  final grow = p.during(0, .74, curve: Curves.linear) * 6, home = p.during(.82, .97), place = _mix(grow, _bestFit / 1, home);
  final low = math.min(place.floor(), 5), part = place - low, right = home >= 1;
  p.line([(24, -76), (24, 70), (246, 70)], _axis, 2);
  p.canvas.save();
  p.canvas.clipRect(const Rect.fromLTRB(24, -78, 246, 70));
  p.curve(26, 244, (at) => y(_mix(_fitted(low, (at - 134) / 104), _fitted(low + 1, (at - 134) / 104), part)), right ? _g : _y, 3.2);
  p.canvas.restore();
  for (final (a, b) in _known) { p.dot(x(a), y(b), 4.4, _b); }
  for (final (a, b) in _new) { p.dot(x(a), y(b), 4.2, const Color(0xff0b1526), border: _r, width: 2.2); }
  // The error for the known and for the new points.
  double ex(double k) => 278 + k * 15.5;
  double ey(double miss) => 66 - math.min(miss, .5) * 250;
  p.line([(270, -66), (270, 70), (378, 70)], _axis, 2);
  p.text('error', 324, -72, 12, _mute);
  for (final (i, misses) in _misses.indexed) {
    final seen = [for (var k = 0; k <= 6; k++) if (k <= grow) (ex(k / 1), ey(misses[k]))];
    p.line(seen, i == 0 ? _b : _r, 2.8);
    for (final (a, b) in seen) { p.dot(a, b, 2.8, i == 0 ? _b : _r); }
  }
  if (home > 0) p.line([(ex(_bestFit / 1), -58), (ex(_bestFit / 1), 70)], _g, 2, dash: 4);
}

// Binary search: the price range is halved until as much is bought as is made.
final _halves = () {
  var low = 0.0, high = 12.0;
  final result = <(double, double)>[];
  for (var i = 0; i < 7; i++) {
    result.add((low, high));
    final price = (low + high) / 2;
    (price - 2) / .8 < (11 - price) / 1.2 ? low = price : high = price;
  }
  return result;
}();
void drawMarket(CoverPen p) {
  double x(double amount) => 44 + amount * 35;
  double y(double price) => 66 - price * 11.8;
  p.axes();
  final place = p.part * 7, at = math.min(place.floor(), 6), part = Curves.easeInOut.transform(((place - at) * 2).clamp(0.0, 1.0)), before = _halves[math.max(0, at - 1)], now = _halves[at], done = p.part >= 1;
  final low = _mix(before.$1, now.$1, part), high = _mix(before.$2, now.$2, part), price = done ? 5.6 : (low + high) / 2;
  if (!done) p.rect(44, y(high), 326, y(low) - y(high), _v.withValues(alpha: .22));
  p.line([(x(0), y(11)), (x(9), y(.2))], _b, 3.2);
  p.line([(x(0), y(2)), (x(9), y(9.2))], const Color(0xfffb923c), 3.2);
  if (p.part > 0) {
    p.line([(44, y(price)), (370, y(price))], _y, 2, dash: 5);
    final made = math.max(0.0, (price - 2) / .8), bought = (11 - price) / 1.2;
    if (!done) p.line([(x(made), y(price)), (x(bought), y(price))], _r, 6);
  }
  p.text('demand', 98, -72, 12, _b, align: 0);
  p.text('supply', 366, -58, 12, const Color(0xfffb923c), align: 1);
  if (done) p.dot(x(4.5), y(5.6), 8 * p.pulse, _g);
  if (p.part > 0) p.text('€${price.toStringAsFixed(2)}', 366, y(price) + (y(price) > 30 ? -14 : 14), 17, done ? _g : _y, align: 1);
}

// A truth table: all eight cases of the rule (card and at least €50) or code.
void drawDiscount(CoverPen p) {
  const names = ['card', 'and €50', 'or code'], y = [-56.0, -24.0, 8.0];
  for (final (i, name) in names.indexed) { p.text(name, 84, y[i], 13, [_b, _b, _v][i], align: 1); }
  p.text('−10%', 84, 52, 16, _g, align: 1);
  p.line([(20, 29), (374, 29)], _axis, 2);
  for (var column = 0; column < 8; column++) {
    final x = 112 + column * 36.0, lit = p.part > 0 && column / 8 < p.part, now = lit && (column + 1) / 8 >= p.part && p.part < 1;
    final facts = [column & 4 > 0, column & 2 > 0, column & 1 > 0], cheaper = facts[0] && facts[1] || facts[2];
    if (now) p.rect(x - 17, -73, 34, 146, const Color(0xff4a3a12), r: 6);
    for (final (i, fact) in facts.indexed) {
      p.rect(x - 14, y[i] - 13, 28, 26, !lit ? _dark : fact ? (i == 2 ? const Color(0xff4b3b86) : const Color(0xff1c5f88)) : const Color(0xff1a2540), r: 5);
      p.text(fact ? '1' : '0', x, y[i], 15, !lit ? _axis : fact ? _w : _mute);
    }
    if (!lit) { p.dot(x, 52, 12, _dark); } else if (cheaper) { p.tick(x, 52); } else { p.dot(x, 52, 12, _dim); p.line([(x - 5, 52), (x + 5, 52)], _mute, 2.6); }
  }
}

// A projection: rays from the corners of the parcel to the eye make its picture on the screen.
const _edges = [(0, 1), (1, 3), (3, 2), (2, 0), (4, 5), (5, 7), (7, 6), (6, 4), (0, 4), (1, 5), (2, 6), (3, 7)];
void drawParcel(CoverPen p) {
  // Depth goes to the right, and the side that is near goes down a little.
  _P seen(double side, double up, double deep) => (30 + deep + side * .5, 2 - up + side * .32);
  final turn = .5 + .35 * math.sin(p.time * .8), corners = [for (var i = 0; i < 8; i++) () {
    final a = i & 1 == 0 ? -40.0 : 40.0, up = i & 2 == 0 ? -34.0 : 34.0, b = i & 4 == 0 ? -40.0 : 40.0;
    return (a * math.cos(turn) - b * math.sin(turn), up, 268 + a * math.sin(turn) + b * math.cos(turn));
  }()];
  _P real(int i) => seen(corners[i].$1, corners[i].$2, corners[i].$3);
  const glass = 132.0, zoom = 1.5;
  // The picture is drawn a little bigger than it is.
  _P picture(int i) { final (side, up, deep) = corners[i]; return seen(side * glass / deep * zoom, up * glass / deep * zoom, glass); }
  final rays = p.during(0, .6, curve: Curves.linear) * 8, lines = p.during(.55, .95, curve: Curves.linear) * 12, eye = seen(0, 0, 0);
  // Its faces, the far ones first.
  for (final face in const [[4, 5, 7, 6], [2, 3, 7, 6], [0, 1, 3, 2]]) { p.area([for (final i in face) real(i)], Color.lerp(const Color(0xff8a5a2c), const Color(0xffc98a4b), face.first == 0 ? .35 : face.first == 2 ? 1 : 0)!); }
  for (final (a, b) in _edges) { p.line([real(a), real(b)], const Color(0xfff3c892), 1.8); }
  for (var i = 0; i < 8; i++) {
    final part = (rays - i).clamp(0.0, 1.0);
    if (part <= 0) continue;
    final (x1, y1) = real(i);
    final (x2, y2) = picture(i);
    final first = (part * 2).clamp(0.0, 1.0), then = (part * 2 - 1).clamp(0.0, 1.0);
    p.line([(x1, y1), (_mix(x1, x2, first), _mix(y1, y2, first))], _y.withValues(alpha: .5), 1.3);
    if (then > 0) p.line([(x2, y2), (_mix(x2, eye.$1, then), _mix(y2, eye.$2, then))], _y.withValues(alpha: .5), 1.3);
  }
  final screen = [seen(-58, 48, glass), seen(58, 48, glass), seen(58, -48, glass), seen(-58, -48, glass)];
  p.area(screen, _b.withValues(alpha: .2));
  p.line([...screen, screen.first], _b, 2.4);
  for (final (i, (a, b)) in _edges.indexed) {
    final part = (lines - i).clamp(0.0, 1.0);
    final (x1, y1) = picture(a);
    final (x2, y2) = picture(b);
    if (part > 0) p.line([(x1, y1), (_mix(x1, x2, part), _mix(y1, y2, part))], p.part >= 1 ? _g : _w, 2.4);
  }
  for (var i = 0; i < 8; i++) { if (rays >= i + .5) p.dot(picture(i).$1, picture(i).$2, 3, _y); }
  p.area([for (var i = 0; i <= 20; i++) (eye.$1 - 16 + i * 1.6, eye.$2 - 10 * math.sin(i / 20 * math.pi)), for (var i = 20; i >= 0; i--) (eye.$1 - 16 + i * 1.6, eye.$2 + 10 * math.sin(i / 20 * math.pi))], _w);
  p.dot(eye.$1 + 3, eye.$2, 6, const Color(0xff1e90cd));
  p.dot(eye.$1 + 4, eye.$2, 2.8, const Color(0xff081220));
}

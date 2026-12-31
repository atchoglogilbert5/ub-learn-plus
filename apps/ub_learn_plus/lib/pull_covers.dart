import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'cover_drawings.dart';

/// The covers behind the page. Each one shows computer science and business at the same
/// time. One of them shows when the page is pulled down, and it fills up as the loading goes on.
/// Every topic belongs to a module of Computer Science or Economics in Bielefeld.
enum PullCover {
  // Computer Architecture
  bits('Growing sales', 'binary'),
  circuit('Paid order', 'logic gates'),
  coins('Price in bits', 'binary number'),
  // Algorithms and Data Structures
  sorting('Best sellers', 'selection sort'),
  queue('Checkout', 'queue: first in, first out', 0xff1a1030, drawQueue),
  budget('Best budget', 'dynamic programming', 0xff0b1526, drawBudget),
  search('Product search', 'search tree', 0xff0b1526, drawSearch),
  change('Cash change', 'greedy algorithm', 0xff0f1424, drawChange),
  // Functional Programming, and Principles of Programming
  investment('Good investment', 'fold: present value', 0xff0f1424, drawInvestment),
  // Database and Information Systems
  join('Customer orders', 'join', 0xff0b1526, drawJoin),
  books('Balanced books', 'transaction', 0xff0f1424, drawBooks),
  // Formal Logic
  discount('Discount rule', 'truth table', 0xff0f1424, drawDiscount),
  // Foundations of Theoretical Computer Science
  machine('Vending machine', 'automaton', 0xff0b1526, drawMachine),
  formula('Price with tax', 'syntax tree', 0xff0f1424, drawFormula),
  // Mathematics I to IV
  shared('Shared costs', 'linear equations', 0xff0b1526, drawShared),
  growth('Market growth', 'differential equation', 0xff0b1526, drawGrowth),
  forecast('Sales forecast', 'regression', 0xff0b1526, drawForecast),
  loyalty('Loyal customers', 'Markov chain', 0xff0b1526, drawLoyalty),
  offers('A/B test', 'statistics', 0xff150f28, drawOffers),
  baskets('Average basket', 'central limit theorem', 0xff0b1526, drawBaskets),
  // Foundations of Machine Learning
  alarm('Fraud alarm', 'Bayes’ theorem', 0xff0b1526, drawAlarm),
  tooGood('Too good a forecast', 'overfitting', 0xff0b1526, drawTooGood),
  // Robotics, and Visual Computing
  robot('Warehouse robot', 'path planning', 0xff0b1526, drawRobot),
  parcel('Product in 3D', 'projection', 0xff0b1526, drawParcel),
  // Business Administration I
  plan('Best production', 'linear optimisation', 0xff0b1526, drawPlan),
  project('Project plan', 'critical path', 0xff0f1424, drawProject),
  decision('Risky decision', 'decision tree', 0xff0b1526, drawDecision),
  // Introductions to Business Administration and to Economics
  breakEven('Break-even', 'complexity', 0xff0b1526, drawBreakEven),
  prices('Price war', 'Nash equilibrium', 0xff150f28, drawPrices),
  market('Market price', 'binary search', 0xff0b1526, drawMarket);

  /// Its name in business, and the idea from computer science.
  final String title, idea;
  /// The colour behind the drawing. The first four covers fill the whole width on their own.
  final int? background;
  final void Function(CoverPen pen)? draw;
  const PullCover(this.title, this.idea, [this.background, this.draw]);
}

/// What a cover shows at one moment. The first [part] of it is filled, between 0 and 1.
/// [time] in seconds moves the small things.
class CoverMoment {
  final double part, time;
  const CoverMoment(this.part, {this.time = 0});

  /// This much is filled while the page is pulled down. The loading fills the rest.
  static const pulled = .15;
}

const _yellow = coverYellow, _blue = coverBlue, _green = coverGreen, _white = coverWhite;

/// Paints a cover. Its content stays in the middle of the visible part, between the
/// status bar of the height [top] and the page, which hides [hidden] pixels at the bottom.
class CoverPainter extends CustomPainter {
  final PullCover cover;
  final CoverMoment now;
  final double top, hidden;
  const CoverPainter(this.cover, this.now, {this.top = 0, this.hidden = 0});

  @override
  bool shouldRepaint(CoverPainter old) => old.cover != cover || old.now != now || old.top != top || old.hidden != hidden;

  static const _text = coverText;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    final scale = (size.width / 390).clamp(.7, 1.5), middle = (size.height - hidden + top) / 2;
    switch (cover) {
      case PullCover.bits: _bits(canvas, size, scale);
      case PullCover.sorting: _sorting(canvas, size, scale, middle);
      case PullCover.circuit: _circuit(canvas, size, scale, middle);
      case PullCover.coins: _coins(canvas, size, scale, middle);
      case PullCover(:final background?, :final draw?):
        _fill(canvas, size, Color(background));
        canvas.translate(size.width / 2, middle);
        canvas.scale(scale);
        canvas.translate(-195, 11);
        draw(CoverPen(canvas, now.part, now.time));
        canvas.translate(195, -11);
        canvas.scale(1 / scale);
        canvas.translate(-size.width / 2, -middle);
      default:
    }
    // One small line above the drawing.
    final left = size.width / 2 - 171 * scale, line = middle - 87 * scale;
    _text(canvas, cover.title, Offset(left, line), 14 * scale, _white, align: 0);
    _text(canvas, cover.idea, Offset(size.width - left, line), 11.5 * scale, const Color(0xff9fb3d1), align: 1);
    canvas.restore();
  }

  bool _lit(double x) => now.part > 0 && x <= now.part;
  void _fill(Canvas canvas, Size size, Color color) => canvas.drawRect(Offset.zero & size, Paint()..color = color);

  // A growing chart whose columns are made of 0 and 1.
  void _bits(Canvas canvas, Size size, double scale) {
    _fill(canvas, size, const Color(0xff081220));
    final row = 11 * scale, columns = math.max(8, (size.width / (15 * scale)).round()), width = size.width / columns;
    final rows = (size.height / row).ceil();
    double part(int column) => column / (columns - 1);
    // The chart stays below the status bar.
    final room = math.max(row, size.height - top - 26 * scale);
    double heightOf(int column) {
      final x = part(column);
      return math.max(row, room * (.2 + .54 * math.pow(x, 1.15) + .08 * math.sin(x * 31) + .015 * math.sin(now.time * 2 + x * 9)));
    }
    // Every digit flips now and then, each at its own time.
    int digit(int column, int line) {
      final seed = column * 73 + line * 151;
      return (seed * 7919 + (now.time * .9 + (seed % 97) / 97).floor() * 31) % 5 % 2;
    }
    final points = <Offset>[];
    for (var column = 0; column < columns; column++) {
      final x = (column + .5) * width, count = (heightOf(column) / row).round(), lit = _lit(part(column));
      for (var line = 0; line < rows; line++) {
        final own = line < count;
        _text(canvas, '${digit(column, line)}', Offset(x, size.height - (line + .5) * row), (own ? 11.5 : 9.5) * scale,
          !own ? const Color(0xff16283b) : !lit ? const Color(0xff20405c) : column.isOdd ? _blue : const Color(0xff1e90cd), bold: own, center: true);
      }
      points.add(Offset(x, size.height - (count + .6) * row));
    }
    _line(canvas, points, _yellow, 2 * scale, 4.5 * scale);
  }

  // The filled part of a line, with a dot at its end. It moves smoothly between two points.
  void _line(Canvas canvas, List<Offset> points, Color color, double width, double dot) {
    if (now.part <= 0) return;
    final place = now.part * (points.length - 1), i = math.min(place.floor(), points.length - 2);
    final end = Offset.lerp(points[i], points[i + 1], place - i)!;
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points) { if (point.dx < end.dx) path.lineTo(point.dx, point.dy); }
    path.lineTo(end.dx, end.dy);
    canvas.drawPath(path, Paint()..color = color ..style = PaintingStyle.stroke ..strokeWidth = width
      ..strokeCap = StrokeCap.round ..strokeJoin = StrokeJoin.round);
    canvas.drawCircle(end, dot * (1 + .12 * math.sin(now.time * 7)), Paint()..color = color);
  }

  // Draws something twice: dark everywhere, and bright where the light is.
  void _twice(Canvas canvas, Size size, double start, double width, void Function(bool lit) draw) {
    draw(false);
    if (now.part <= 0) return;
    canvas.save();
    // At the end the light also reaches what stands beside the last point.
    canvas.clipRect(Rect.fromLTRB(0, 0, now.part >= 1 ? size.width : start + now.part * width, size.height));
    draw(true);
    canvas.restore();
  }

  // The sales of ten products, which a selection sort puts in order.
  static const _bars = [6, 3, 5, 9, 1, 10, 4, 8, 2, 7];
  // The order at the start and after every step.
  static final _orders = () {
    final orders = [[..._bars]];
    for (var i = 0; i < _bars.length; i++) {
      final next = [...orders.last], least = next.indexOf(i + 1);
      next[least] = next[i];
      next[i] = i + 1;
      orders.add(next);
    }
    return orders;
  }();
  void _sorting(Canvas canvas, Size size, double scale, double middle) {
    _fill(canvas, size, const Color(0xff0b1020));
    final count = _bars.length, step = (size.width - 36 * scale) / count, ground = middle + 46 * scale;
    _text(canvas, 'sales.sort()', Offset(20 * scale, middle - 49 * scale), 11.5 * scale, now.part < 1 ? _blue : const Color(0xff3f6d92), bold: false);
    void bar(double place, int value, Color color, Color name) {
      final x = 18 * scale + (place + .5) * step, high = ground - (8 + value / count * 68) * scale;
      canvas.drawRRect(RRect.fromLTRBR(x - step * .37, high, x + step * .37, ground, Radius.circular(3 * scale)), Paint()..color = color);
      _text(canvas, '€${value * 10}', Offset(x, high - 7 * scale), 9.5 * scale, name, center: true);
    }
    const dark = Color(0xff2a3654), dim = Color(0xff5b6b92);
    final done = now.part * count, at = math.min(done.floor(), count - 1), part = Curves.easeInOut.transform((done - at).clamp(0.0, 1.0));
    // The two bars that change places stand in front of the others.
    for (final front in const [false, true]) {
      for (var value = 1; value <= count; value++) {
        final from = _orders[at].indexOf(value), to = _orders[at + 1].indexOf(value);
        final moving = from != to && part > 0 && part < 1, sorted = value <= at || part == 1 && value == at + 1;
        if (moving == front) bar(from + (to - from) * part, value, moving ? _yellow : sorted ? _green : dark, moving ? _yellow : sorted ? _white : dim);
      }
    }
  }

  // A sale as a circuit: an order and the goods, and cash or a card. Then the money comes.
  static const _wires = [
    [(0.0, -36.0), (.3, -36.0)], [(0.0, -14.0), (.3, -14.0)], [(0.0, 14.0), (.3, 14.0)], [(0.0, 36.0), (.3, 36.0)],
    [(.3, -25.0), (.5, -25.0), (.5, -9.0), (.66, -9.0)], [(.3, 25.0), (.5, 25.0), (.5, 9.0), (.66, 9.0)], [(.66, 0.0), (1.0, 0.0)],
  ];
  static const _gates = [(.3, -25.0, '&'), (.3, 25.0, '≥1'), (.66, 0.0, '&')];
  static const _inputs = ['order', 'stock', 'cash', 'card'];
  void _circuit(Canvas canvas, Size size, double scale, double middle) {
    _fill(canvas, size, const Color(0xff04150f));
    final start = 62 * scale, width = size.width - 92 * scale;
    Offset at((double, double) point) => Offset(start + point.$1 * width, middle + point.$2 * scale);
    _twice(canvas, size, start, width, (lit) {
      for (final wire in _wires) {
        final path = Path()..moveTo(at(wire.first).dx, at(wire.first).dy);
        for (final point in wire.skip(1)) { path.lineTo(at(point).dx, at(point).dy); }
        canvas.drawPath(path, Paint()..color = lit ? _green : const Color(0xff12402f) ..style = PaintingStyle.stroke ..strokeWidth = 2 * scale);
      }
    });
    // The signals on their way through the wires.
    if (now.time > 0) {
      for (final (i, wire) in _wires.indexed) {
        final points = [for (final point in wire) at(point)];
        final lengths = [for (var k = 1; k < points.length; k++) (points[k] - points[k - 1]).distance];
        var rest = (now.time * .7 + i * .29) % 1 * lengths.fold(0.0, (sum, length) => sum + length), k = 0;
        while (k < lengths.length - 1 && rest > lengths[k]) { rest -= lengths[k++]; }
        final place = Offset.lerp(points[k], points[k + 1], rest / lengths[k])!;
        if (_lit((place.dx - start) / width)) canvas.drawCircle(place, 3 * scale, Paint()..color = _white);
      }
    }
    for (final (x, y, name) in _gates) {
      final lit = _lit(x), box = RRect.fromRectAndRadius(Rect.fromCenter(center: at((x, y)), width: 40 * scale, height: 36 * scale), Radius.circular(5 * scale));
      canvas.drawRRect(box, Paint()..color = lit ? const Color(0xff0f3d2c) : const Color(0xff08241a));
      canvas.drawRRect(box, Paint()..color = lit ? _green : const Color(0xff1a5a42) ..style = PaintingStyle.stroke ..strokeWidth = 1.6 * scale);
      _text(canvas, name, at((x, y)), 14 * scale, lit ? _white : const Color(0xff3f8469), center: true);
    }
    for (final (i, name) in _inputs.indexed) {
      _text(canvas, name, at((0, _wires[i].first.$2)) - Offset(24 * scale, 0), 12 * scale, _lit(0) ? _blue : const Color(0xff2b5f78), center: true);
    }
    final coin = at((1, 0)), on = _lit(1);
    if (on) canvas.drawCircle(coin, (20 + 2 * math.sin(now.time * 7)) * scale, Paint()..color = _yellow.withValues(alpha: .25));
    canvas.drawCircle(coin, 14 * scale, Paint()..color = on ? _yellow : const Color(0xff2f3a20));
    _text(canvas, '€', coin, 17 * scale, on ? const Color(0xff3a2a05) : const Color(0xff76804a), center: true);
  }

  // An amount of money as a binary number: every coin is a bit.
  static const _bits181 = [1, 0, 1, 1, 0, 1, 0, 1];
  void _coins(Canvas canvas, Size size, double scale, double middle) {
    _fill(canvas, size, const Color(0xff1a1206));
    final count = _bits181.length, step = (size.width - 28 * scale) / count, radius = math.min(step * .41, 18 * scale);
    var sum = 0;
    for (final (i, bit) in _bits181.indexed) {
      final x = 14 * scale + (i + .5) * step, place = i / (count - 1), lit = _lit(place), one = bit == 1;
      if (lit) sum += bit << (count - 1 - i);
      // A coin turns around when the light reaches it.
      final turn = ((now.part - place) * 7).clamp(0.0, 1.0), wide = lit ? (2 * turn - 1).abs() : 1.0;
      final center = Offset(x, middle - 22 * scale + (lit ? 1.5 * math.sin(now.time * 4 + i * .8) * scale : 0));
      final box = Rect.fromCenter(center: center, width: 2 * radius * math.max(wide, .12), height: 2 * radius);
      canvas.drawOval(box, Paint()..color = !lit ? const Color(0xff33280f) : one ? _yellow : const Color(0xff8a6a24));
      canvas.drawOval(box.deflate(3 * scale * math.max(wide, .2)), Paint()..color = !lit ? const Color(0xff4b3a18) : one ? const Color(0xffffe7ae) : const Color(0xffb8923c)
        ..style = PaintingStyle.stroke ..strokeWidth = 1.3 * scale);
      if (wide > .5) _text(canvas, '$bit', center, 17 * scale, !lit ? const Color(0xff6b5424) : const Color(0xff3a2a05), center: true);
      _text(canvas, '${1 << (count - 1 - i)}', Offset(x, middle + 9 * scale), 10.5 * scale, lit && one ? _yellow : const Color(0xff7a6230), center: true);
    }
    _text(canvas, '= €$sum', Offset(size.width / 2, middle + 35 * scale), 18 * scale, sum > 0 ? _yellow : const Color(0xff4b3a18), center: true);
  }
}

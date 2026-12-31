import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:ub_ui/ub_ui.dart';

/// The covers behind the page: computer science and business. One of them shows
/// when the page is pulled down, and its animation is the only sign of loading.
enum PullCover { bits, terminal, network, stock, sorting, branches, market, circuit, coins, snake }

/// What a cover shows at one moment. The part from [from] to [to] is lit, both
/// between 0 and 1; [time] in seconds moves the small things.
class CoverMoment {
  final double from, to, time;
  /// The text at the end of the bar in the terminal.
  final String note;
  const CoverMoment({this.from = 0, this.to = 1, this.time = 0, this.note = ''});

  /// Seconds until the loading animation repeats itself.
  static const round = 2.6;
  /// While loading, a full cover empties from the left and then fills again.
  factory CoverMoment.loading(double time) {
    final at = (time / round * 2 + 1) % 2;
    double ease(double x) => Curves.easeInOut.transform(x.clamp(0.0, 1.0));
    return CoverMoment(from: ease(at - 1), to: ease(at), time: time);
  }
}

const _yellow = Color(0xfffdc454), _blue = Color(0xff38bdf8), _green = Color(0xff4ade80), _red = Color(0xfff87171),
  _violet = Color(0xffa78bfa), _white = Color(0xfff0f4f8);

/// Paints a cover. Its content stays in the middle of the visible part, between the
/// status bar of the height [top] and the page, which hides [hidden] pixels at the bottom.
class CoverPainter extends CustomPainter {
  final PullCover cover;
  final CoverMoment now;
  final double top, hidden;
  const CoverPainter(this.cover, this.now, {this.top = 0, this.hidden = 0});

  @override
  bool shouldRepaint(CoverPainter old) => old.cover != cover || old.now != now || old.top != top || old.hidden != hidden;

  // The same few texts are painted again and again, so they are laid out only once.
  static final _texts = <(String, double, Color, bool), TextPainter>{};
  static void _text(Canvas canvas, String text, Offset at, double size, Color color, {bool bold = true, bool center = false}) {
    // Sizes are rounded, or every width of a window would fill the memory.
    final rounded = (size * 4).round() / 4;
    if (_texts.length > 600) _texts.clear();
    final painter = _texts[(text, rounded, color, bold)] ??= TextPainter(
      text: TextSpan(text: text, style: TextStyle(fontFamily: codeFont,
        // The code font has no euro sign.
        fontFamilyFallback: const ['Roboto'], fontSize: rounded, height: 1.2, color: color,
        fontWeight: bold ? FontWeight.w700 : FontWeight.w400, fontFeatures: const [FontFeature.disable('liga'), FontFeature.disable('calt')])),
      textDirection: TextDirection.ltr)..layout();
    painter.paint(canvas, center ? at - Offset(painter.width / 2, painter.height / 2) : at);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    final scale = (size.width / 390).clamp(.7, 1.5), middle = (size.height - hidden + top) / 2;
    switch (cover) {
      case PullCover.bits: _bits(canvas, size, scale);
      case PullCover.terminal: _terminal(canvas, size, scale, middle);
      case PullCover.network: _network(canvas, size, scale, middle);
      case PullCover.stock: _stock(canvas, size, scale, middle);
      case PullCover.sorting: _sorting(canvas, size, scale, middle);
      case PullCover.branches: _branches(canvas, size, scale, middle);
      case PullCover.market: _market(canvas, size, scale, middle);
      case PullCover.circuit: _circuit(canvas, size, scale, middle);
      case PullCover.coins: _coins(canvas, size, scale, middle);
      case PullCover.snake: _snake(canvas, size, scale, middle);
    }
    canvas.restore();
  }

  bool _lit(double x) => now.to > 0 && x >= now.from && x <= now.to;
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

  // The lit part of a line, with a dot at its end. It moves smoothly between two points.
  void _line(Canvas canvas, List<Offset> points, Color color, double width, double dot) {
    if (now.to <= now.from) return;
    Offset at(double part) {
      final place = part * (points.length - 1), i = math.min(place.floor(), points.length - 2);
      return Offset.lerp(points[i], points[i + 1], place - i)!;
    }
    final start = at(now.from), end = at(now.to);
    final path = Path()..moveTo(start.dx, start.dy);
    for (final point in points) { if (point.dx > start.dx && point.dx < end.dx) path.lineTo(point.dx, point.dy); }
    path.lineTo(end.dx, end.dy);
    canvas.drawPath(path, Paint()..color = color ..style = PaintingStyle.stroke ..strokeWidth = width
      ..strokeCap = StrokeCap.round ..strokeJoin = StrokeJoin.round);
    canvas.drawCircle(end, dot * (1 + .12 * math.sin(now.time * 7)), Paint()..color = color);
  }

  // A command that is typed while the page is pulled, and then its bar.
  void _terminal(Canvas canvas, Size size, double scale, double middle) {
    _fill(canvas, size, const Color(0xff0a1018));
    final left = 24 * scale, y = middle - 35 * scale, font = 13.5 * scale;
    for (final (i, color) in const [Color(0xffff5f57), Color(0xfffebc2e), Color(0xff28c840)].indexed) {
      canvas.drawCircle(Offset(left + (3.5 + i * 13) * scale, y + 4 * scale), 3.5 * scale, Paint()..color = color);
    }
    const command = 'git pull progress';
    final letter = font * .6, text = Offset(left, y + 18 * scale);
    // The command is complete after the first third of the pull, and stays.
    final typed = now.from > 0 ? command.length : (now.to * 3 * command.length).floor().clamp(0, command.length);
    final loading = now.time > 0 && now.note.isEmpty;
    _text(canvas, r'$', text, font, _green);
    _text(canvas, command.substring(0, loading ? command.length : typed), text + Offset(letter * 2, 0), font, _white, bold: false);
    if (now.time * 1.6 % 1 < .6) {
      final end = text + Offset(letter * (2 + (loading ? command.length : typed)) + 2 * scale, 1.5 * scale);
      canvas.drawRect(end & Size(letter * .9, font * 1.05), Paint()..color = _white.withValues(alpha: .75));
    }
    const count = 24;
    final bar = Offset(left, text.dy + 24 * scale), step = 11 * scale;
    _text(canvas, '[', bar, font, const Color(0xff788ca0), bold: false);
    for (var i = 0; i < count; i++) {
      canvas.drawRect(bar + Offset(11 * scale + i * step, 3 * scale) & Size(8 * scale, 11 * scale),
        Paint()..color = _lit((i + .5) / count) ? _blue : const Color(0xff1c2a38));
    }
    _text(canvas, ']', bar + Offset(11 * scale + count * step, 0), font, const Color(0xff788ca0), bold: false);
    if (now.note.isNotEmpty) _text(canvas, now.note, bar + Offset(25 * scale + count * step, 0), font, _yellow);
  }

  // Code and money as one network, through which the data runs.
  static const _nodes = [(.09, 17, '0', 12.5), (.24, -22, 'λ', 14.0), (.26, 31, '{}', 11.5), (.42, 4, '€', 15.0),
    (.56, -25, '%', 13.5), (.59, 30, 'if', 12.0), (.76, 0, 'Σ', 14.5), (.92, 24, '1', 12.5)];
  static const _edges = [(0, 1), (0, 2), (1, 3), (2, 3), (3, 4), (3, 5), (4, 6), (5, 6), (6, 7), (1, 4), (2, 5)];
  void _network(Canvas canvas, Size size, double scale, double middle) {
    _fill(canvas, size, const Color(0xff110c24));
    final center = middle - 2 * scale;
    Offset at(int i) => Offset(_nodes[i].$1 * size.width,
      center + (_nodes[i].$2 + 2 * math.sin(now.time * 1.7 + i * 1.9)) * scale);
    // The first node is lit from the start, the last one when the cover is full.
    double place(int i) => (_nodes[i].$1 - _nodes.first.$1) / (_nodes.last.$1 - _nodes.first.$1);
    for (final (i, (a, b)) in _edges.indexed) {
      final from = at(a), to = at(b), start = place(a), length = place(b) - start;
      canvas.drawLine(from, to, Paint()..color = const Color(0xff3a305c) ..strokeWidth = 1.5 * scale);
      // Only the part that the light has reached.
      final low = ((now.from - start) / length).clamp(0.0, 1.0), high = ((now.to - start) / length).clamp(0.0, 1.0);
      if (high <= low) continue;
      canvas.drawLine(Offset.lerp(from, to, low)!, Offset.lerp(from, to, high)!,
        Paint()..color = _violet ..strokeWidth = 2 * scale ..strokeCap = StrokeCap.round);
      final data = (now.time * .8 + i * .37) % 1;
      if (now.time > 0 && data > low && data < high) canvas.drawCircle(Offset.lerp(from, to, data)!, 3 * scale, Paint()..color = _white);
    }
    for (final (i, node) in _nodes.indexed) {
      final lit = _lit(place(i)), radius = 14.5 * scale;
      canvas.drawCircle(at(i), radius, Paint()..color = lit ? _yellow : const Color(0xff261e42));
      canvas.drawCircle(at(i), radius, Paint()..color = lit ? _yellow : _violet ..style = PaintingStyle.stroke ..strokeWidth = 1.5 * scale);
      _text(canvas, node.$3, at(i), node.$4 * scale, lit ? const Color(0xff181028) : const Color(0xffbeb4dc), center: true);
    }
  }

  // Candles of a stock that rises over a few lines of code.
  static const _code = ['if (price > cost) {', '  profit = price - cost;', '  invest(profit);', '}'];
  // Opening and closing price of every candle, from 0 to 1.
  static const _prices = [.05, .1, .17, .3, .37, .44, .52, .45, .5, .6, .74, .68, .72, .66, .78, .85, .8, .97];
  void _stock(Canvas canvas, Size size, double scale, double middle) {
    _fill(canvas, size, const Color(0xff061628));
    final grid = Paint()..color = const Color(0xff102c46) ..strokeWidth = 1;
    for (var x = 0.0; x < size.width; x += 30 * scale) { canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid); }
    for (var y = size.height; y > 0; y -= 22 * scale) { canvas.drawLine(Offset(0, y), Offset(size.width, y), grid); }
    for (final (i, line) in _code.indexed) {
      _text(canvas, line, Offset(18 * scale, middle + (i * 17 - 40) * scale), 11 * scale, const Color(0xff3f6d92), bold: false);
    }
    final count = _prices.length - 1, step = (size.width - 40 * scale) / (count - 1);
    double y(double price) => middle + (42 - price * 58) * scale;
    for (var i = 0; i < count; i++) {
      final lit = _lit(i / (count - 1)), x = 20 * scale + i * step;
      // The newest candle still changes its price.
      final last = lit && now.time > 0 && !_lit((i + 1) / (count - 1)) && now.to < 1;
      final open = _prices[i], close = _prices[i + 1] + (last ? .05 * math.sin(now.time * 11) : 0);
      final color = !lit ? const Color(0xff223e58) : close >= open ? _green : _red;
      final high = math.min(y(open), y(close)), low = math.max(y(open), y(close));
      canvas.drawLine(Offset(x, high - 6 * scale), Offset(x, low + 6 * scale), Paint()..color = color ..strokeWidth = 1.5 * scale);
      canvas.drawRRect(RRect.fromLTRBR(x - 5 * scale, high - scale, x + 5 * scale, low + scale, Radius.circular(2 * scale)), Paint()..color = color);
    }
  }

  // Draws something twice: dark everywhere, and bright where the light is.
  void _twice(Canvas canvas, Size size, double start, double width, void Function(bool lit) draw) {
    draw(false);
    if (now.to <= now.from) return;
    canvas.save();
    // At both ends the light also reaches what stands beside the first and the last point.
    canvas.clipRect(Rect.fromLTRB(now.from <= 0 ? 0 : start + now.from * width, 0, now.to >= 1 ? size.width : start + now.to * width, size.height));
    draw(true);
    canvas.restore();
  }

  // Bars that a selection sort puts in order, one after the other.
  static const _bars = [7, 15, 3, 11, 18, 5, 13, 1, 16, 9, 20, 4, 12, 17, 2, 14, 6, 19, 10, 8];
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
    final count = _bars.length, step = (size.width - 40 * scale) / count, ground = middle + 44 * scale;
    void bar(double place, double value, Color color) {
      final x = 20 * scale + (place + .5) * step;
      canvas.drawRRect(RRect.fromLTRBR(x - step * .36, ground - (6 + value / count * 78) * scale, x + step * .36, ground, Radius.circular(2.5 * scale)),
        Paint()..color = color);
    }
    const dark = Color(0xff2a3654);
    if (now.from > 0) {
      // The bars fall back into their old order behind the light.
      for (var i = 0; i < count; i++) {
        final old = (now.from * count - i).clamp(0.0, 1.0);
        bar(i.toDouble(), i + 1 + (_bars[i] - i - 1) * old, Color.lerp(_green, dark, old)!);
      }
      return;
    }
    final done = now.to * count, at = math.min(done.floor(), count - 1), part = Curves.easeInOut.transform((done - at).clamp(0.0, 1.0));
    for (var value = 1; value <= count; value++) {
      final from = _orders[at].indexOf(value), to = _orders[at + 1].indexOf(value);
      final moving = from != to && part > 0 && part < 1;
      bar(from + (to - from) * part, value.toDouble(), moving ? _yellow : value <= at || part == 1 && value == at + 1 ? _green : dark);
    }
  }

  // The history of a program: two branches leave the main line and are merged again.
  static const _lanes = [
    (0.0, 1.0, 0.0, _blue, [0.0, .15, .3, .46, .64, .82, 1.0]),
    (.15, .64, -29.0, _violet, [.3, .46]),
    (.3, 1.0, 29.0, _green, [.46, .62, .78]),
  ];
  void _branches(Canvas canvas, Size size, double scale, double middle) {
    _fill(canvas, size, const Color(0xff0d1117));
    final start = 34 * scale, width = size.width - 2 * start;
    double x(double part) => start + part * width;
    _twice(canvas, size, start, width, (lit) {
      for (final (from, to, lane, color, _) in _lanes.reversed) {
        final y = middle + lane * scale, bend = .13 * width;
        final path = Path()..moveTo(x(from), middle);
        if (lane != 0) {
          path..cubicTo(x(from) + bend * .6, middle, x(from) + bend * .4, y, x(from) + bend, y) ..lineTo(x(to) - bend, y)
            ..cubicTo(x(to) - bend * .4, y, x(to) - bend * .6, middle, x(to), middle);
        } else { path.lineTo(x(to), middle); }
        canvas.drawPath(path, Paint()..color = lit ? color : const Color(0xff26303c) ..style = PaintingStyle.stroke ..strokeWidth = 3 * scale);
      }
    });
    for (final (_, _, lane, color, commits) in _lanes) {
      for (final commit in commits) {
        final lit = _lit(commit), at = Offset(x(commit), middle + lane * scale);
        // A commit pops up when the light reaches it.
        final pop = lit && now.from <= 0 ? math.max(0.0, 1 - (now.to - commit) * 9) : 0.0;
        canvas.drawCircle(at, (6.5 + 4 * pop) * scale, Paint()..color = const Color(0xff0d1117));
        canvas.drawCircle(at, (5 + 4 * pop) * scale, Paint()..color = lit ? Color.lerp(color, _white, pop)! : const Color(0xff33404e));
      }
    }
    _text(canvas, 'main', Offset(x(0) - 12 * scale, middle - 25 * scale), 11 * scale, const Color(0xff6b7f93), bold: false);
    _text(canvas, 'merge', Offset(x(1) - 22 * scale, middle - 25 * scale), 11 * scale, _lit(1) ? _yellow : const Color(0xff33404e), bold: false);
  }

  // Supply and demand. The demand moves, and with it the price where both meet.
  void _market(Canvas canvas, Size size, double scale, double middle) {
    _fill(canvas, size, const Color(0xff101426));
    final start = 46 * scale, width = size.width - 2 * start, floor = middle + 40 * scale, height = 84 * scale;
    Offset at(double quantity, double price) => Offset(start + quantity * width, floor - price * height);
    final axis = Paint()..color = const Color(0xff4a5578) ..strokeWidth = 1.5 * scale ..strokeCap = StrokeCap.round;
    canvas.drawLine(at(0, 0), at(0, 1.05), axis);
    canvas.drawLine(at(0, 0), at(1.04, 0), axis);
    final shift = now.time > 0 ? .1 * math.sin(now.time * 1.9) : 0.0;
    double supply(double quantity) => .1 + .8 * quantity;
    double demand(double quantity) => .92 - .8 * quantity + shift;
    _twice(canvas, size, start, width, (lit) {
      Paint pen(Color color) => Paint()..color = lit ? color : const Color(0xff2b3454) ..strokeWidth = 2.5 * scale ..strokeCap = StrokeCap.round;
      canvas.drawLine(at(.04, supply(.04)), at(.96, supply(.96)), pen(_green));
      canvas.drawLine(at(.06, demand(.06)), at(.94, demand(.94)), pen(_blue));
    });
    final quantity = (.82 + shift) / 1.6, meet = at(quantity, supply(quantity));
    if (_lit(quantity)) {
      final dashes = Paint()..color = _yellow.withValues(alpha: .7) ..strokeWidth = 1.2 * scale;
      for (var x = start; x < meet.dx; x += 7 * scale) { canvas.drawLine(Offset(x, meet.dy), Offset(math.min(x + 4 * scale, meet.dx), meet.dy), dashes); }
      for (var y = meet.dy; y < floor; y += 7 * scale) { canvas.drawLine(Offset(meet.dx, y), Offset(meet.dx, math.min(y + 4 * scale, floor)), dashes); }
      canvas.drawCircle(meet, 5.5 * scale * (1 + .12 * math.sin(now.time * 7)), Paint()..color = _yellow);
      _text(canvas, 'P', Offset(start - 12 * scale, meet.dy), 12 * scale, _yellow, center: true);
      _text(canvas, 'Q', Offset(meet.dx, floor + 10 * scale), 12 * scale, _yellow, center: true);
    }
    _text(canvas, 'S', at(.96, supply(.96)) + Offset(11 * scale, 0), 13 * scale, _lit(.96) ? _green : const Color(0xff4a5578), center: true);
    _text(canvas, 'D', at(.94, demand(.94)) + Offset(12 * scale, 0), 13 * scale, _lit(.94) ? _blue : const Color(0xff4a5578), center: true);
  }

  // Bits run through three logic gates and switch on a lamp.
  static const _wires = [
    [(0.0, -36.0), (.3, -36.0)], [(0.0, -14.0), (.3, -14.0)], [(0.0, 14.0), (.3, 14.0)], [(0.0, 36.0), (.3, 36.0)],
    [(.3, -25.0), (.5, -25.0), (.5, -9.0), (.66, -9.0)], [(.3, 25.0), (.5, 25.0), (.5, 9.0), (.66, 9.0)], [(.66, 0.0), (1.0, 0.0)],
  ];
  static const _gates = [(.3, -25.0, '&'), (.3, 25.0, '≥1'), (.66, 0.0, '=1')];
  void _circuit(Canvas canvas, Size size, double scale, double middle) {
    _fill(canvas, size, const Color(0xff04150f));
    final start = 38 * scale, width = size.width - 2 * start;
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
    for (var i = 0; i < 4; i++) {
      final bit = (i * 5 + (now.time * 1.3 + i * .23).floor() * 3) % 4 < 2 ? '1' : '0';
      _text(canvas, bit, at((0, _wires[i].first.$2)) - Offset(11 * scale, 0), 14 * scale, _lit(0) ? _blue : const Color(0xff2b5f78), center: true);
    }
    final lamp = at((1, 0)), on = _lit(1);
    if (on) canvas.drawCircle(lamp, (17 + 2 * math.sin(now.time * 7)) * scale, Paint()..color = _yellow.withValues(alpha: .25));
    canvas.drawCircle(lamp, 10 * scale, Paint()..color = on ? _yellow : const Color(0xff2f3a20));
  }

  // Stacks of coins that grow like savings with interest.
  static const _stacks = [1, 2, 2, 3, 3, 4, 5, 5, 6, 8, 9, 11];
  void _coins(Canvas canvas, Size size, double scale, double middle) {
    _fill(canvas, size, const Color(0xff1a1206));
    final step = (size.width - 36 * scale) / _stacks.length, ground = middle + 44 * scale, thick = 7 * scale;
    canvas.drawLine(Offset(12 * scale, ground + 2 * scale), Offset(size.width - 12 * scale, ground + 2 * scale), Paint()..color = const Color(0xff4b3a18) ..strokeWidth = 1.5 * scale);
    for (final (i, count) in _stacks.indexed) {
      final x = 18 * scale + (i + .5) * step, wide = math.min(step * .84, 27 * scale);
      final full = (now.to * _stacks.length - i).clamp(0.0, 1.0) * count, gone = (now.from * _stacks.length - i).clamp(0.0, 1.0) * count;
      void coin(double level, bool lit) {
        final box = RRect.fromRectAndRadius(Rect.fromLTWH(x - wide / 2, ground - (level + 1) * thick, wide, thick - 1.2 * scale), Radius.circular(2.6 * scale));
        canvas.drawRRect(box, Paint()..color = lit ? _yellow : const Color(0xff33280f));
        if (lit) canvas.drawLine(Offset(x - wide / 2 + 4 * scale, box.top + 1.6 * scale), Offset(x + wide / 2 - 4 * scale, box.top + 1.6 * scale), Paint()..color = const Color(0xffffe7ae) ..strokeWidth = scale);
      }
      for (var level = 0; level < count; level++) { coin(level.toDouble(), level < full.floor() && level < count - gone.floor()); }
      // The next coin still falls onto its stack.
      if (full > 0 && full < count) coin(full.floor() + (1 - full % 1) * 3, true);
    }
    if (_lit(1)) _text(canvas, '€', Offset(28 * scale, middle - 22 * scale), 26 * scale, _yellow, center: true);
  }

  // The old phone game: the snake is the bar, and it eats coins on its way.
  void _snake(Canvas canvas, Size size, double scale, double middle) {
    _fill(canvas, size, const Color(0xff07140d));
    final cell = 13 * scale, columns = math.max(9, ((size.width - 12 * scale) / cell).floor()), left = (size.width - columns * cell) / 2;
    Offset at(int column, int row) => Offset(left + (column + .5) * cell, middle + (row - 3) * cell);
    for (var column = 0; column < columns; column++) {
      for (var row = 0; row < 7; row++) { canvas.drawCircle(at(column, row), .9 * scale, Paint()..color = const Color(0xff17402a)); }
    }
    // The way goes up and down in wide steps from the left to the right.
    final way = <(int, int)>[];
    var row = 5;
    for (var column = 0; column < columns; column++) {
      way.add((column, row));
      if (column % 4 == 2 && column < columns - 2) {
        final next = row == 5 ? 1 : 5, step = (next - row).sign;
        while (row != next) { row += step; way.add((column, row)); }
      }
    }
    final head = (now.to * way.length).ceil() - 1, tail = (now.from * way.length).floor();
    for (var i = 7; i < way.length - 1; i += 9) {
      if (i > head) _text(canvas, '€', at(way[i].$1, way[i].$2), 13 * scale, _yellow, center: true);
    }
    for (var i = tail; i <= head; i++) {
      final place = at(way[i].$1, way[i].$2), last = i == head;
      final color = last ? _white : Color.lerp(const Color(0xff15803d), _green, (i - tail + 1) / (head - tail + 1))!;
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: place, width: cell - (last ? 0 : 1.6 * scale), height: cell - (last ? 0 : 1.6 * scale)),
        Radius.circular((last ? 5 : 3) * scale)), Paint()..color = color);
      if (last) canvas.drawCircle(place + Offset(2 * scale, -2 * scale), 1.7 * scale, Paint()..color = const Color(0xff07140d));
    }
  }
}

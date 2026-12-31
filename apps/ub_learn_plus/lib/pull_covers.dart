import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:ub_ui/ub_ui.dart';

/// The covers behind the page. Each one shows computer science and business at the same
/// time. One of them shows when the page is pulled down, and its animation is the only sign of loading.
enum PullCover { bits, terminal, network, stock, sorting, decisions, market, circuit, coins, database, blockchain }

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
      case PullCover.decisions: _decisions(canvas, size, scale, middle);
      case PullCover.market: _market(canvas, size, scale, middle);
      case PullCover.circuit: _circuit(canvas, size, scale, middle);
      case PullCover.coins: _coins(canvas, size, scale, middle);
      case PullCover.database: _database(canvas, size, scale, middle);
      case PullCover.blockchain: _blockchain(canvas, size, scale, middle);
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

  // A command that is typed while the page is pulled. Its bar grows like a profit.
  void _terminal(Canvas canvas, Size size, double scale, double middle) {
    _fill(canvas, size, const Color(0xff0a1018));
    final left = 24 * scale, y = middle - 35 * scale, font = 13.5 * scale;
    for (final (i, color) in const [Color(0xffff5f57), Color(0xfffebc2e), Color(0xff28c840)].indexed) {
      canvas.drawCircle(Offset(left + (3.5 + i * 13) * scale, y + 4 * scale), 3.5 * scale, Paint()..color = color);
    }
    const command = 'git pull profit';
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
    final ground = text.dy + 58 * scale, step = 11 * scale;
    canvas.drawLine(Offset(left, ground + scale), Offset(left + count * step, ground + scale), Paint()..color = const Color(0xff33465a) ..strokeWidth = scale);
    for (var i = 0; i < count; i++) {
      final lit = _lit((i + .5) / count), high = (5 + 22 * i / count + (i * 7 % 5) * 1.4 + (lit ? 1.2 * math.sin(now.time * 5 + i) : 0)) * scale;
      canvas.drawRect(Rect.fromLTRB(left + i * step, ground - high, left + i * step + 8 * scale, ground), Paint()..color = lit ? _blue : const Color(0xff1c2a38));
    }
    _text(canvas, now.note.isEmpty ? '+€' : now.note, Offset(left + count * step + 8 * scale, ground - 19 * scale), font,
      now.note.isNotEmpty || _lit(1) ? _yellow : const Color(0xff33465a));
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
    _text(canvas, 'sales.sort()', Offset(20 * scale, middle - 49 * scale), 11.5 * scale, now.from <= 0 && now.to < 1 ? _blue : const Color(0xff3f6d92), bold: false);
    void bar(double place, int value, Color color, Color name) {
      final x = 18 * scale + (place + .5) * step, high = ground - (8 + value / count * 68) * scale;
      canvas.drawRRect(RRect.fromLTRBR(x - step * .37, high, x + step * .37, ground, Radius.circular(3 * scale)), Paint()..color = color);
      _text(canvas, '€${value * 10}', Offset(x, high - 7 * scale), 9.5 * scale, name, center: true);
    }
    const dark = Color(0xff2a3654), dim = Color(0xff5b6b92);
    if (now.from > 0) {
      // The bars fall back into their old order behind the light.
      for (var i = 0; i < count; i++) {
        final old = now.from * count > i + .5;
        bar(i.toDouble(), old ? _bars[i] : i + 1, old ? dark : _green, old ? dim : _white);
      }
      return;
    }
    final done = now.to * count, at = math.min(done.floor(), count - 1), part = Curves.easeInOut.transform((done - at).clamp(0.0, 1.0));
    for (var value = 1; value <= count; value++) {
      final from = _orders[at].indexOf(value), to = _orders[at + 1].indexOf(value);
      final moving = from != to && part > 0 && part < 1, sorted = value <= at || part == 1 && value == at + 1;
      bar(from + (to - from) * part, value, moving ? _yellow : sorted ? _green : dark, moving ? _yellow : sorted ? _white : dim);
    }
  }

  // A decision tree: a program tries every way and takes the one with the highest profit.
  static const _ways = [
    [(0.0, 0.0), (.32, -24.0)], [(0.0, 0.0), (.32, 24.0)], [(.32, -24.0), (.66, -38.0)], [(.32, -24.0), (.66, -13.0)],
    [(.32, 24.0), (.66, 13.0)], [(.32, 24.0), (.66, 38.0)],
  ];
  static const _profits = [(-38.0, '€20'), (-13.0, '€90'), (13.0, '-€5'), (38.0, '€40')];
  void _decisions(Canvas canvas, Size size, double scale, double middle) {
    _fill(canvas, size, const Color(0xff140f26));
    final start = 40 * scale, width = size.width - 74 * scale;
    Offset at(double x, double y) => Offset(start + x * width, middle + y * scale);
    final found = _lit(1);
    bool best(int way) => found && (way == 0 || way == 3);
    _twice(canvas, size, start, width, (lit) {
      for (final (i, way) in _ways.indexed) {
        canvas.drawLine(at(way[0].$1, way[0].$2), at(way[1].$1, way[1].$2), Paint()..color = !lit ? const Color(0xff3a305c) : best(i) ? _yellow : _violet
          ..strokeWidth = (lit && best(i) ? 3 : 2) * scale ..strokeCap = StrokeCap.round);
      }
      for (final (y, _) in _profits) {
        canvas.drawLine(at(.66, y), at(.88, y), Paint()..color = !lit ? const Color(0xff3a305c) : found && y == -13 ? _yellow : _violet ..strokeWidth = (lit && found && y == -13 ? 3 : 2) * scale);
      }
    });
    // Every branch is a bit.
    for (final (i, way) in _ways.indexed) {
      final x = (way[0].$1 + way[1].$1) / 2, up = i.isEven;
      _text(canvas, up ? '0' : '1', at(x, (way[0].$2 + way[1].$2) / 2) + Offset(0, (up ? -9 : 9) * scale), 10.5 * scale, _lit(x) ? _blue : const Color(0xff4d4278), center: true);
    }
    void node(double x, double y, double radius, String name) {
      final lit = _lit(x);
      canvas.drawCircle(at(x, y), radius * scale, Paint()..color = lit ? _violet : const Color(0xff2a2148));
      _text(canvas, name, at(x, y), radius * 1.05 * scale, lit ? const Color(0xff140f26) : const Color(0xff8a7dc0), center: true);
    }
    node(0, 0, 14, 'if');
    for (final y in const [-24.0, 24.0]) { node(.32, y, 11, 'if'); }
    for (final (y, name) in _profits) {
      canvas.drawCircle(at(.66, y), 4.5 * scale, Paint()..color = _lit(.66) ? _violet : const Color(0xff3a305c));
      final winner = found && y == -13;
      _text(canvas, name, at(.95, y), (winner ? 15 + .8 * math.sin(now.time * 7) : 12.5) * scale, winner ? _yellow : _lit(.95) ? _white : const Color(0xff5d5288), center: true);
    }
  }

  // A loop raises the price until supply and demand meet.
  static const _loop = ['while (demand > supply) {', '  price++;', '}'];
  void _market(Canvas canvas, Size size, double scale, double middle) {
    _fill(canvas, size, const Color(0xff101426));
    final start = size.width * .56, width = size.width * .37, floor = middle + 42 * scale, height = 84 * scale;
    // The price goes up in steps while the light comes, and falls back behind it.
    const steps = 7;
    final part = now.from > 0 ? 1 - now.from : now.to, raised = part * steps, step = math.min(raised.floor(), steps);
    final smooth = step + Curves.easeOut.transform(((raised - step) * 2.5).clamp(0.0, 1.0)), done = part >= 1;
    for (final (i, line) in _loop.indexed) {
      final active = !done && part > 0 && (i == 1) == (raised % 1 < .55) && i < 2;
      _text(canvas, line, Offset(18 * scale, middle + (i * 19 - 30) * scale), 11.5 * scale, active ? _white : const Color(0xff5a6ca0), bold: false);
    }
    Offset at(double quantity, double price) => Offset(start + quantity * width, floor - price * height);
    final axis = Paint()..color = const Color(0xff4a5578) ..strokeWidth = 1.5 * scale ..strokeCap = StrokeCap.round;
    canvas.drawLine(at(0, 0), at(0, 1.06), axis);
    canvas.drawLine(at(0, 0), at(1.05, 0), axis);
    canvas.drawLine(at(.04, .13), at(.94, .87), Paint()..color = _green ..strokeWidth = 2.4 * scale ..strokeCap = StrokeCap.round);
    canvas.drawLine(at(.06, .87), at(.94, .13), Paint()..color = _blue ..strokeWidth = 2.4 * scale ..strokeCap = StrokeCap.round);
    _text(canvas, 'S', at(.94, .87) + Offset(9 * scale, 0), 12 * scale, _green, center: true);
    _text(canvas, 'D', at(.94, .13) + Offset(9 * scale, -2 * scale), 12 * scale, _blue, center: true);
    // Supply is on the left and demand on the right of the gap at this price.
    final price = .19 + (.5 - .19) * math.min(smooth, steps) / steps;
    final supply = .04 + (price - .13) / .74 * .9, demand = .94 - (price - .13) / .74 * .88;
    final dashes = Paint()..color = _yellow.withValues(alpha: .7) ..strokeWidth = 1.2 * scale;
    for (var x = start; x < at(supply, 0).dx - scale; x += 7 * scale) {
      canvas.drawLine(Offset(x, at(0, price).dy), Offset(math.min(x + 4 * scale, at(supply, 0).dx), at(0, price).dy), dashes);
    }
    if (done) { canvas.drawCircle(at(.5, .5), 5.5 * scale * (1 + .12 * math.sin(now.time * 7)), Paint()..color = _yellow); }
    else { canvas.drawLine(at(supply, price), at(demand, price), Paint()..color = _red ..strokeWidth = 3.5 * scale ..strokeCap = StrokeCap.round); }
    _text(canvas, '€', Offset(start - 11 * scale, at(0, price).dy), 13 * scale, _yellow, center: true);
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
      final turn = now.from <= 0 ? ((now.to - place) * 7).clamp(0.0, 1.0) : 1.0, wide = lit ? (2 * turn - 1).abs() : 1.0;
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

  // A query adds up the orders of a shop, row by row.
  static const _query = [('SELECT ', 'SUM(price)'), ('FROM ', 'orders;')];
  static const _orderRows = [('book', 25), ('laptop', 640), ('desk', 180), ('pen', 5)];
  void _database(Canvas canvas, Size size, double scale, double middle) {
    _fill(canvas, size, const Color(0xff07151c));
    final left = 18 * scale, font = 12.5 * scale;
    for (final (i, (key, rest)) in _query.indexed) {
      final at = Offset(left, middle + (i * 19 - 42) * scale);
      _text(canvas, key, at, font, _blue);
      _text(canvas, rest, at + Offset(font * .6 * key.length, 0), font, _white, bold: false);
    }
    final start = size.width * .54, width = size.width - start - 18 * scale, high = 19 * scale, up = middle - 47 * scale;
    final frame = RRect.fromLTRBR(start, up, start + width, up + 5 * high, Radius.circular(5 * scale));
    canvas.save();
    canvas.clipRRect(frame);
    canvas.drawRect(Rect.fromLTWH(start, up, width, high), Paint()..color = const Color(0xff12394a));
    var sum = 0;
    for (final (i, (name, price)) in _orderRows.indexed) {
      final place = (i + .5) / _orderRows.length, lit = _lit(place), y = up + (i + 1) * high;
      if (lit) sum += price;
      // The row that is being read is brighter than the ones before.
      final fresh = lit && now.from <= 0 && now.to < 1 ? math.max(0.0, 1 - (now.to - place) * 4.5) : 0.0;
      canvas.drawRect(Rect.fromLTWH(start, y, width, high), Paint()..color = Color.lerp(lit ? const Color(0xff0f3b33) : const Color(0xff0b1f29), _green, fresh * .55)!);
      final color = lit ? _white : const Color(0xff4d7384);
      _text(canvas, name, Offset(start + 9 * scale, y + 2.5 * scale), 11 * scale, color, bold: false);
      _text(canvas, '€$price', Offset(start + width - (9 + 6.6 * ('$price'.length + 1)) * scale, y + 2.5 * scale), 11 * scale, lit ? _green : color);
      canvas.drawLine(Offset(start, y), Offset(start + width, y), Paint()..color = const Color(0xff1d5367) ..strokeWidth = scale);
    }
    _text(canvas, 'item', Offset(start + 9 * scale, up + 2.5 * scale), 11 * scale, const Color(0xff8fc4d8));
    _text(canvas, 'price', Offset(start + width - 42 * scale, up + 2.5 * scale), 11 * scale, const Color(0xff8fc4d8));
    canvas.restore();
    canvas.drawRRect(frame, Paint()..color = const Color(0xff1d5367) ..style = PaintingStyle.stroke ..strokeWidth = 1.3 * scale);
    _text(canvas, '€$sum', Offset(left, middle + 12 * scale), 25 * scale, sum > 0 ? _yellow : const Color(0xff2b4552));
  }

  // Payments in a chain of blocks. Each block carries the hash of the one before.
  static const _payments = [('9f2c', 20), ('41ad', 75), ('c07e', 12), ('5b83', 48), ('e61f', 95)];
  void _blockchain(Canvas canvas, Size size, double scale, double middle) {
    _fill(canvas, size, const Color(0xff0c1322));
    final count = _payments.length, step = (size.width - 20 * scale) / count, wide = step - 17 * scale, high = 62 * scale;
    double x(int i) => 10 * scale + (i + .5) * step;
    double part(int i) => i / (count - 1);
    for (var i = 0; i + 1 < count; i++) {
      final from = x(i) + wide / 2 - 3 * scale, to = x(i + 1) - wide / 2 + 3 * scale, lit = _lit(part(i) + .5 / (count - 1));
      final pen = Paint()..color = lit ? _yellow : const Color(0xff2f3f63) ..style = PaintingStyle.stroke ..strokeWidth = 2.6 * scale;
      final link = (to - from) * .62;
      for (final left in [from, to - link]) {
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(left, middle - 4.5 * scale, link, 9 * scale), Radius.circular(4.5 * scale)), pen);
      }
    }
    for (final (i, (hash, amount)) in _payments.indexed) {
      final lit = _lit(part(i)), pop = lit && now.from <= 0 ? math.max(0.0, 1 - (now.to - part(i)) * 6) * (now.to < 1 || now.time > 0 ? 1 : 0) : 0.0;
      final box = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(x(i), middle), width: wide + 5 * pop * scale, height: high + 7 * pop * scale), Radius.circular(7 * scale));
      canvas.drawRRect(box, Paint()..color = lit ? const Color(0xff16305a) : const Color(0xff131d33));
      canvas.drawRRect(box, Paint()..color = lit ? Color.lerp(_blue, _white, pop)! : const Color(0xff2f3f63) ..style = PaintingStyle.stroke ..strokeWidth = 1.8 * scale);
      _text(canvas, '#$hash', Offset(x(i), middle - 13 * scale), 11 * scale, lit ? _blue : const Color(0xff44557c), center: true);
      _text(canvas, '€$amount', Offset(x(i), middle + 10 * scale), 16 * scale, lit ? _yellow : const Color(0xff4f5f86), center: true);
    }
  }
}

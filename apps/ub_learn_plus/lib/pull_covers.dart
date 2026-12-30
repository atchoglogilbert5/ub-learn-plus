import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ub_ui/ub_ui.dart';
import 'look.dart';

/// The covers behind the page: computer science and business. One of them shows
/// when the page is pulled down, and its animation is the only sign of loading.
enum PullCover {
  bits('Bits chart'), terminal('Terminal'), network('Network'), stock('Stock code');
  final String label;
  const PullCover(this.label);
}

const pullCoverKey = 'reader.pullCover';
final pullCover = ValueNotifier(PullCover.bits);

/// The cover is a setting of this phone and is not part of the synchronized progress.
void loadPullCover(SharedPreferences prefs) =>
  pullCover.value = PullCover.values.asNameMap()[prefs.getString(pullCoverKey)] ?? PullCover.bits;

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

/// Opens the popup in which the cover is chosen. All four move in it.
Future<void> choosePullCover(BuildContext context) async {
  final chosen = await showDialog<PullCover>(context: context, builder: (_) => const _CoverPopup());
  if (chosen == null) return;
  pullCover.value = chosen;
  unawaited((await SharedPreferences.getInstance()).setString(pullCoverKey, chosen.name));
}

class _CoverPopup extends StatefulWidget {
  const _CoverPopup();
  @override
  State<_CoverPopup> createState() => _CoverPopupState();
}

class _CoverPopupState extends State<_CoverPopup> with SingleTickerProviderStateMixin {
  // Runs through full rounds of the loading animation, so its repetition is hardly seen.
  static const _seconds = CoverMoment.round * 20;
  late final _clock = AnimationController(vsync: this, duration: Duration(milliseconds: (_seconds * 1000).round()));
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) { _clock..stop() ..value = 0; }
    else if (!_clock.isAnimating) { _clock.repeat(); }
  }
  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final look = Look(context);
    return Dialog(
      backgroundColor: look.dark ? const Color(0xff15191e) : Colors.white,
      insetPadding: const EdgeInsets.all(20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 380), child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(14, 18, 14, 14),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('Cover', style: TextStyle(color: look.ink, fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          for (final cover in PullCover.values) Padding(padding: const EdgeInsets.only(bottom: 8), child: _choice(look, cover)),
        ]),
      )),
    );
  }

  Widget _choice(Look look, PullCover cover) {
    final on = cover == pullCover.value;
    return Semantics(button: true, selected: on, label: cover.label, excludeSemantics: true,
      onTap: () => Navigator.pop(context, cover),
      child: Material(
        color: on ? look.selected : Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12),
          side: BorderSide(width: on ? 2 : 1, color: on ? look.accent : look.line)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: ValueKey('cover-${cover.name}'),
          onTap: () => Navigator.pop(context, cover),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            SizedBox(height: 84, child: RepaintBoundary(child: AnimatedBuilder(animation: _clock, builder: (_, _) => CustomPaint(
              painter: CoverPainter(cover, CoverMoment.loading(_clock.value * _seconds)))))),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), child: Row(children: [
              Expanded(child: Text(cover.label, style: TextStyle(color: look.ink, fontSize: 14,
                fontWeight: on ? FontWeight.w600 : FontWeight.w400))),
              if (on) Icon(Icons.check, size: 18, color: look.accent),
            ])),
          ]),
        ),
      ),
    );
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
    // The chart stays below the status bar and the settings button.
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
}

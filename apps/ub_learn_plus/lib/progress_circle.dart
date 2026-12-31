import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'look.dart';
import 'progress.dart';

/// How the reading progress is drawn. Water and blocks show every 10 percent.
enum ProgressLook {
  classic('Classic'), water('Water'), blocks('Blocks');
  final String label;
  const ProgressLook(this.label);
}

const progressLookKey = 'reader.progressLook';
const _defaultLook = ProgressLook.blocks;
final progressLook = ValueNotifier(_defaultLook);

/// The look is a setting of this phone and is not part of the synchronized progress.
void loadProgressLook(SharedPreferences prefs) =>
  progressLook.value = ProgressLook.values.asNameMap()[prefs.getString(progressLookKey)] ?? _defaultLook;

/// Opens the popup in which the look is chosen.
Future<void> chooseProgressLook(BuildContext context, double progress, {double? covered, List<ReachPiece> pieces = const [], double? here}) async {
  final look = await showDialog<ProgressLook>(context: context, builder: (context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final accent = _accent(dark);
    return Dialog(
      backgroundColor: dark ? const Color(0xff15191e) : Colors.white,
      insetPadding: const EdgeInsets.all(20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(10, 18, 10, 16),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('Progress look', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          Wrap(alignment: WrapAlignment.center, spacing: 4, runSpacing: 6, children: [
            for (final look in ProgressLook.values) Semantics(
              button: true, selected: look == progressLook.value, label: look.label, excludeSemantics: true,
              onTap: () => Navigator.pop(context, look),
              child: InkWell(
                key: ValueKey('look-${look.name}'),
                borderRadius: BorderRadius.circular(12),
                onTap: () => Navigator.pop(context, look),
                child: Container(
                  width: 84,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: look == progressLook.value ? accent.withValues(alpha: .12) : null,
                    border: Border.all(width: 2, color: look == progressLook.value ? accent : Colors.transparent),
                  ),
                  child: Column(children: [
                    ProgressCircle(progress, covered: covered, pieces: pieces, here: here, look: look, size: 72),
                    const SizedBox(height: 9),
                    Text(look.label, maxLines: 1, style: const TextStyle(fontSize: 14)),
                  ]),
                ),
              ),
            ),
          ]),
        ]),
      ),
    );
  });
  if (look == null) return;
  progressLook.value = look;
  unawaited((await SharedPreferences.getInstance()).setString(progressLookKey, look.name));
}

Color _accent(bool dark) => dark ? const Color(0xff38bdf8) : const Color(0xff0369a1);

class ProgressCircle extends StatelessWidget {
  /// The number in the middle.
  final double progress;
  /// How far the ring is blue. Null if it is the same as [progress].
  final double? covered;
  /// What is marked on the way there: green if it is clear, and red if it is not.
  /// Without pieces everything up to [progress] is covered.
  final List<ReachPiece> pieces;
  /// The place on the screen, which moves while reading. Null if it is the same as [progress].
  final double? here;
  /// Null for the look that was chosen.
  final ProgressLook? look;
  final double size;
  const ProgressCircle(this.progress, {super.key, this.covered, this.pieces = const [], this.here, this.look, this.size = 64});
  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? const Color(0xffeeeeee) : const Color(0xff152332);
    // Rounded down, so 100.0% appears only at the real end.
    final percent = progress >= 0.999999 ? '100.0' : ((progress * 1000 + 1e-9).floor() / 10).toStringAsFixed(1);
    return Semantics(
      label: 'Progress, $percent percent',
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: size,
        child: ValueListenableBuilder(
          valueListenable: progressLook,
          builder: (context, chosen, _) {
            final shown = look ?? chosen;
            return CustomPaint(
              painter: _LookPainter(shown, progress.clamp(0.0, 1.0), (covered ?? progress).clamp(0.0, 1.0), _accent(dark), ink, dark, pieces, Look(context).done, Look(context).danger, (here ?? progress).clamp(0.0, 1.0),
                // Beside the small pictures of the popup there is no room for it.
                target: look == null ? DefaultTextStyle.of(context).style : null),
              child: Padding(
                padding: EdgeInsets.all(size * .16),
                child: Center(child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text('$percent%', style: TextStyle(color: ink, fontSize: size * .1875,
                    fontWeight: FontWeight.w700, fontFeatures: const [FontFeature.tabularFigures()],
                    // Keeps the number readable on the water.
                    shadows: shown != ProgressLook.water ? null : [
                      for (var i = 0; i < 3; i++) Shadow(color: dark ? Colors.black : Colors.white, blurRadius: 3),
                    ])),
                )),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// How many sheet tests are passed, and whether the final test is.
class TestStatus extends StatelessWidget {
  final int done, count;
  final bool last;
  final VoidCallback onTap;
  const TestStatus({super.key, required this.done, required this.count, required this.last, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final look = Look(context);
    Widget line(String key, IconData icon, String text, bool good) {
      final color = good ? look.done : look.muted;
      return Row(key: ValueKey(key), mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 15, color: color),
        const SizedBox(width: 4),
        Text(text, softWrap: false, style: TextStyle(color: color, fontSize: 13, height: 1.3, fontWeight: FontWeight.w700, fontFeatures: const [FontFeature.tabularFigures()])),
      ]);
    }
    return Semantics(button: true, excludeSemantics: true, onTap: onTap, label: '$done of $count tests passed, final test ${last ? 'passed' : 'not passed'}',
      child: GestureDetector(onTap: onTap, behavior: HitTestBehavior.opaque, child: Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Column(
        mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          line('tests-done', Icons.assignment_turned_in_rounded, '$done/$count', done > 0),
          const SizedBox(height: 5),
          line('final-done', last ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded, 'Final', last),
        ],
      ))));
  }
}

// Drawn on a field of 160 by 160.
class _LookPainter extends CustomPainter {
  final ProgressLook look;
  final double progress, covered;
  final Color accent, ink;
  final bool dark;
  final List<ReachPiece> pieces;
  final Color good, bad;
  final double here;
  /// The style of the percentage beside the flag. Null leaves it out.
  final TextStyle? target;
  const _LookPainter(this.look, this.progress, this.covered, this.accent, this.ink, this.dark, this.pieces, this.good, this.bad, this.here, {this.target});

  static const _middle = Offset(80, 80);
  // A tiny tolerance, so that exactly 30 percent counts as passed.
  int get _passed => (progress * 10 + 1e-9).floor();
  Color get _track => accent.withValues(alpha: .26);
  Color get _open => accent.withValues(alpha: .4);
  static Offset _at(double part, [double radius = 68]) => _middle + Offset.fromDirection(2 * math.pi * part - math.pi / 2, radius);
  static Paint _line(Color color, double width, [StrokeCap cap = StrokeCap.butt]) => Paint()
    ..color = color..style = PaintingStyle.stroke..strokeWidth = width..strokeCap = cap..strokeJoin = StrokeJoin.round;

  void _arc(Canvas canvas, double from, double to, Paint paint) {
    if (to > from) canvas.drawArc(Rect.fromCircle(center: _middle, radius: 68), 2 * math.pi * from - math.pi / 2, 2 * math.pi * (to - from), false, paint);
  }
  void _ring(Canvas canvas) {
    _arc(canvas, 0, 1, _line(_track, 10));
    _arc(canvas, 0, covered, _line(accent, 10));
    _colours(canvas, 0, 1, 0, 1, 10);
    _cursor(canvas, 10);
  }
  // Where the reader is right now: a white line, the only thing that is longer than the ring is wide.
  void _cursor(Canvas canvas, double width) {
    final out = Offset.fromDirection(2 * math.pi * here - math.pi / 2), from = _middle + out * (68 - width / 2 - 5), to = _middle + out * (68 + width / 2 + 5);
    // A small gap on both sides.
    canvas.drawLine(from, to, _line(Colors.black, 11)..blendMode = BlendMode.clear);
    canvas.drawLine(from, to, _line(ink, 5.5));
  }
  // The marked steps between [from] and [to], on the arc that begins at [start]. Red lies on top, both stay
  // inside the ring, and even one step can be seen.
  void _colours(Canvas canvas, double from, double to, double start, double length, double width) {
    double place(double step) => start + length * (step.clamp(from, to) - from) / (to - from);
    for (final colour in [true, false]) {
      for (final piece in pieces) {
        if (piece.good != colour || piece.to <= from || piece.from >= to) continue;
        final least = colour ? .008 : .016;
        final end = math.max(place(piece.to), start + math.min(least, length));
        _arc(canvas, math.max(start, math.min(place(piece.from), end - least)), end, _line(colour ? good : bad, width));
      }
    }
  }
  // Ten pieces; the last covered one is filled in part.
  void _pieces(Canvas canvas, double width, double gap) {
    for (var i = 0; i < 10; i++) {
      final from = i / 10 + gap, length = .1 - 2 * gap, part = (covered * 10 - i).clamp(0.0, 1.0);
      _arc(canvas, from, from + length, _line(_track, width));
      if (part > .004) _arc(canvas, from, from + length * part, _line(accent, width));
      _colours(canvas, i / 10, (i + 1) / 10, from, length, width);
    }
  }
  void _hole(Canvas canvas, Offset center, double radius) => canvas.drawCircle(center, radius, Paint()..blendMode = BlendMode.clear);
  // The water rises past a mark on both sides at every ten percent.
  void _water(Canvas canvas) {
    canvas.save();
    canvas.clipPath(Path()..addOval(Rect.fromCircle(center: _middle, radius: 74)));
    canvas.drawPaint(Paint()..color = accent.withValues(alpha: .08));
    if (covered > 0) {
      final surface = Path()..moveTo(0, 152 - 144 * covered);
      for (var x = 0; x < 4; x++) { surface.relativeQuadraticBezierTo(20, x.isEven ? -5 : 5, 40, 0); }
      canvas.drawPath(surface..lineTo(160, 160)..lineTo(0, 160)..close(), Paint()..color = accent.withValues(alpha: .5));
    }
    // What is not clear is a red line at its height.
    for (final piece in pieces.where((one) => !one.good)) {
      final top = 152 - 144 * piece.to, height = math.max(4.0, 144 * (piece.to - piece.from));
      canvas.drawRect(Rect.fromLTWH(0, top, 160, height), Paint()..color = bad);
    }
    // And the place on the screen a white one.
    canvas.drawRect(Rect.fromCenter(center: Offset(80, 152 - 144 * here), width: 160, height: 4), Paint()..color = ink);
    for (var i = 1; i < 10; i++) {
      final y = 152 - 14.4 * i, edge = math.sqrt(72 * 72 - (y - 80) * (y - 80)), length = i == 5 ? 16.0 : 11.0;
      final paint = _line(i <= _passed ? ink : _open, 3);
      canvas.drawLine(Offset(80 - edge, y), Offset(80 - edge + length, y), paint);
      canvas.drawLine(Offset(80 + edge, y), Offset(80 + edge - length, y), paint);
    }
    canvas.restore();
    canvas.drawCircle(_middle, 75, _line(accent, 5));
  }

  // A flag stands at the next ten percent, a white line at the place on the screen.
  void _blocks(Canvas canvas) {
    _pieces(canvas, 11, .012);
    if (progress < .999999) {
      final next = (_passed + 1) / 10, flag = _at(next), away = (here - next).abs();
      // The two never cover each other: near the line the flag makes room, and only its number stays.
      if (math.min(away, 1 - away) > .045) {
        _hole(canvas, flag, 12);
        canvas.drawLine(flag + const Offset(-4, 8), flag + const Offset(-4, -8), _line(accent, 3, StrokeCap.round));
        canvas.drawPath(Path()..addPolygon([
          for (final (x, y) in const [(-4.0, -8.0), (7.0, -8.0), (4.0, -4.0), (7.0, 0.0), (-4.0, 0.0)]) flag + Offset(x, y),
        ], true), Paint()..color = accent);
      }
      if (target != null) _percentage(canvas, next);
    }
    _cursor(canvas, 11);
  }

  // How much the flag stands for, outside the ring beside it.
  void _percentage(Canvas canvas, double next) {
    final text = TextPainter(textDirection: TextDirection.ltr, text: TextSpan(text: '${(next * 100).round()}%',
      style: target!.copyWith(color: accent, fontSize: 25, height: 1, fontWeight: FontWeight.w600)))..layout();
    final way = Offset.fromDirection(2 * math.pi * next - math.pi / 2);
    // At the top and at the bottom it stands beside the flag, on the side away from the reading position.
    final center = way.dx.abs() < .1
      ? way.dy < 0 ? Offset(96 + text.width / 2, -3) : Offset(68 - text.width / 2, 166)
      : _middle + way * (82 + way.dx.abs() * text.width / 2 + way.dy.abs() * text.height / 2);
    text.paint(canvas, center - Offset(text.width / 2, text.height / 2));
    text.dispose();
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 160);
    canvas.saveLayer(const Rect.fromLTWH(-70, -20, 300, 200), Paint());
    switch (look) {
      case ProgressLook.classic: _ring(canvas);
      case ProgressLook.water: _water(canvas);
      case ProgressLook.blocks: _blocks(canvas);
    }
    canvas.restore();
    canvas.restore();
  }
  @override
  bool shouldRepaint(_LookPainter old) => old.look != look || old.progress != progress || old.covered != covered || old.here != here || old.dark != dark || old.target != target || !listEquals(old.pieces, pieces);
}

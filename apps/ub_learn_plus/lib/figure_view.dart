import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:ub_content/ub_content.dart';
import 'package:ub_ui/ub_ui.dart';

/// The colours of the drawings. Blue, orange and teal can be told apart with colour blindness too.
Color tintColor(Tint tint, bool dark) => switch (tint) {
  Tint.text => dark ? const Color(0xffeeeeee) : const Color(0xff152332),
  Tint.soft => dark ? const Color(0xff8b98a5) : const Color(0xff7b8794),
  Tint.blue => dark ? const Color(0xff338ced) : const Color(0xff257de0),
  Tint.orange => dark ? const Color(0xffe76624) : const Color(0xfff47230),
  Tint.teal => dark ? const Color(0xff00a888) : const Color(0xff00b894),
};

/// A drawing as wide as the text, with its caption. A tap opens it larger.
class FigureView extends StatelessWidget {
  final Figure figure;
  const FigureView(this.figure, {super.key});

  void _enlarge(BuildContext context) => showDialog<void>(
    context: context,
    builder: (context) => Dialog(
      insetPadding: const EdgeInsets.all(12),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end, children: [
        Flexible(child: InteractiveViewer(maxScale: 5, child: Padding(padding: const EdgeInsets.fromLTRB(14, 20, 14, 8), child: _Scaled(figure)))),
        Padding(padding: const EdgeInsets.fromLTRB(0, 0, 10, 8), child: TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))),
      ]),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Semantics(label: 'Drawing. ${figure.caption.replaceAll(RegExp(r'[$`]'), '')}', image: true, excludeSemantics: true, child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _enlarge(context),
      child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 480), child: Column(children: [
        _Scaled(figure),
        const SizedBox(height: 8),
        MathText(figure.caption, textAlign: TextAlign.center, style: TextStyle(fontSize: 13.5, height: 1.4, color: tintColor(Tint.text, dark).withValues(alpha: .75))),
      ]))),
    ));
  }
}

class _Scaled extends StatelessWidget {
  final Figure figure;
  const _Scaled(this.figure);
  @override
  Widget build(BuildContext context) => SizedBox(width: double.infinity, child: FittedBox(fit: BoxFit.fitWidth, child: FigureDrawing(figure)));
}

/// The drawing in its own size.
class FigureDrawing extends StatelessWidget {
  final Figure figure;
  const FigureDrawing(this.figure, {super.key});
  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return MediaQuery.withNoTextScaling(child: SizedBox(width: Figure.width, height: figure.height, child: CustomPaint(
      painter: _FigurePainter(figure, dark),
      child: Stack(clipBehavior: Clip.none, children: [
        for (final note in figure.marks.whereType<Note>()) Positioned(
          left: note.x + note.side.dx * note.gap, top: note.y + note.side.dy * note.gap,
          child: FractionalTranslation(translation: Offset((note.side.dx - 1) / 2, (note.side.dy - 1) / 2),
            child: MathText(note.text, softWrap: false, textAlign: switch (note.side.dx) {0 => TextAlign.center, 1 => TextAlign.left, _ => TextAlign.right},
              style: TextStyle(fontSize: note.size, height: 1.25, color: tintColor(note.tint, dark), fontWeight: note.bold ? FontWeight.w700 : FontWeight.w400))),
        ),
      ]),
    )));
  }
}

class _FigurePainter extends CustomPainter {
  final Figure figure;
  final bool dark;
  _FigurePainter(this.figure, this.dark);

  Paint _fill(Tint tint, double alpha) => Paint()..color = tintColor(tint, dark).withValues(alpha: alpha);
  Paint _line(Tint tint, [double width = 1.5]) => Paint()..color = tintColor(tint, dark)..strokeWidth = width
    ..style = PaintingStyle.stroke..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round;

  void _stroke(Canvas canvas, Stroke mark) {
    if (mark.points.length < 2) return;
    final points = [for (final (x, y) in mark.points) Offset(x, y)];
    final path = Path()..addPolygon(points, false), paint = _line(mark.tint, mark.width);
    if (mark.dashed) {
      for (final part in path.computeMetrics()) {
        for (var at = 0.0; at < part.length; at += 8) { canvas.drawPath(part.extractPath(at, math.min(at + 4.5, part.length)), paint); }
      }
    } else {
      canvas.drawPath(path, paint);
    }
    if (!mark.arrow) return;
    final end = points.last;
    // The direction of the last pixels, also at the end of a curve.
    final from = points.lastWhere((one) => (one - end).distance > 5, orElse: () => points.first);
    final turn = (end - from).direction;
    canvas.drawPath(Path()..addPolygon([end + Offset.fromDirection(turn, 1), end + Offset.fromDirection(turn + 2.7, 8), end + Offset.fromDirection(turn - 2.7, 8)], true), _fill(mark.tint, 1));
  }

  @override
  void paint(Canvas canvas, Size size) {
    RRect frame(Box one) => RRect.fromRectAndRadius(Rect.fromLTWH(one.left, one.top, one.width, one.height), Radius.circular(one.radius));
    Path oval(Oval one) => Path()..addOval(Rect.fromCenter(center: Offset(one.x, one.y), width: one.rx * 2, height: one.ry * 2));
    for (final mark in figure.marks) {
      switch (mark) {
        case Stroke(): _stroke(canvas, mark);
        case Area(:final points, :final fill): canvas.drawPath(Path()..addPolygon([for (final (x, y) in points) Offset(x, y)], true), _fill(mark.tint, fill));
        case Oval(:final fill, :final line):
          if (fill > 0) canvas.drawPath(oval(mark), _fill(mark.tint, fill));
          if (line) canvas.drawPath(oval(mark), _line(mark.tint));
        case Box(:final fill, :final line):
          if (fill > 0) canvas.drawRRect(frame(mark), _fill(mark.tint, fill));
          if (line) canvas.drawRRect(frame(mark), _line(mark.tint, 1.3));
        case Overlap(frame: final box, :final inside, :final outside, :final fill):
          final parts = [if (box != null) Path()..addRRect(frame(box)), ...inside.map(oval)];
          var path = parts.reduce((all, one) => Path.combine(PathOperation.intersect, all, one));
          for (final one in outside) { path = Path.combine(PathOperation.difference, path, oval(one)); }
          canvas.drawPath(path, _fill(mark.tint, fill));
        case Note(): break;
      }
    }
  }

  @override
  bool shouldRepaint(_FigurePainter old) => old.figure != figure || old.dark != dark;
}

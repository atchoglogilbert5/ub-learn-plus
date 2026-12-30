import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:ub_content/ub_content.dart';
import 'package:ub_ui/ub_ui.dart';

/// An E-R diagram, as wide as the text around it.
class DiagramView extends StatelessWidget {
  final Diagram diagram;
  const DiagramView(this.diagram, {super.key});
  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final scale = (MediaQuery.textScalerOf(context).scale(12) / 12).clamp(1.0, 1.5);
    final rows = diagram.nodes.map((node) => node.y);
    final height = (rows.reduce(math.max) - rows.reduce(math.min)) * _rowHeight * scale + _nodeHeight * scale + 12;
    return Semantics(label: diagram.description, image: true, child: Center(child: ConstrainedBox(
      // On a tablet the shapes would otherwise lie far apart.
      constraints: const BoxConstraints(maxWidth: 520),
      child: SizedBox(width: double.infinity, height: height, child: CustomPaint(painter: _DiagramPainter(diagram, dark, scale))),
    )));
  }
}

const _rowHeight = 60.0, _nodeHeight = 32.0;

class _DiagramPainter extends CustomPainter {
  final Diagram diagram;
  final bool dark;
  final double scale;
  _DiagramPainter(this.diagram, this.dark, this.scale);

  TextPainter _text(String text, double size, Color color, {double? fit, FontWeight weight = FontWeight.w500}) {
    TextPainter at(double size) => TextPainter(textDirection: TextDirection.ltr, maxLines: 1,
      text: TextSpan(text: text, style: TextStyle(color: color, fontSize: size, height: 1.2, fontWeight: weight)))..layout();
    final full = at(size);
    if (fit == null || full.width <= fit) return full;
    return at(size * fit / full.width);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final ink = dark ? const Color(0xffeeeeee) : const Color(0xff152332);
    final blue = definitionColor(dark);
    final minX = diagram.nodes.map((node) => node.x).reduce(math.min), maxX = diagram.nodes.map((node) => node.x).reduce(math.max);
    final minY = diagram.nodes.map((node) => node.y).reduce(math.min);
    final column = size.width / (maxX - minX + 1);
    final fontSize = 12.5 * scale;
    Offset center(DiagramNode node) => Offset((node.x - minX + .5) * column, (node.y - minY) * _rowHeight * scale + _nodeHeight * scale / 2 + 6);

    // Half the size of every shape: as wide as its text, but never wider than its column.
    final halves = <DiagramNode, Offset>{}, labels = <DiagramNode, TextPainter>{};
    for (final node in diagram.nodes) {
      final (extra, height) = switch (node.shape) {
        Shape.entity || Shape.weak => (16.0, _nodeHeight),
        // A short name leaves more room for the numbers beside it.
        Shape.relation || Shape.identifying => (node.label.length < 4 ? 26.0 : 38.0, _nodeHeight + 6),
        Shape.isa || Shape.disjoint => (24.0, _nodeHeight + 6),
        _ => (22.0, _nodeHeight - 3),
      };
      final widest = column - 6;
      final label = labels[node] = _text(node.label, fontSize, node.shape == Shape.relation || node.shape == Shape.identifying ? blue : ink,
        fit: widest - extra * .7, weight: node.shape == Shape.entity || node.shape == Shape.weak ? FontWeight.w700 : FontWeight.w500);
      final least = switch (node.shape) { Shape.isa || Shape.disjoint => 48.0, Shape.entity || Shape.weak => 44.0, _ => 40.0 };
      halves[node] = Offset(math.min(math.max(label.width + extra, least * scale), widest) / 2, height * scale / 2);
    }

    // Where the line from the centre of a shape towards another point leaves the shape.
    Offset edge(DiagramNode node, Offset target) {
      final c = center(node), half = halves[node]!;
      final d = target - c, x = d.dx.abs() / half.dx, y = d.dy.abs() / half.dy;
      final t = switch (node.shape) {
        Shape.entity || Shape.weak => 1 / math.max(x, y),
        Shape.relation || Shape.identifying => 1 / (x + y),
        // The triangle has its tip at the top: a line leaves it through a side or through the bottom.
        Shape.isa || Shape.disjoint => 1 / math.max(2 * x - d.dy / half.dy, d.dy / half.dy),
        _ => 1 / math.sqrt(x * x + y * y),
      };
      return c + d * math.min(t, 1);
    }

    final thin = Paint()..color = ink.withValues(alpha: .55)..strokeWidth = 1.2..style = PaintingStyle.stroke;
    for (final line in diagram.lines) {
      final start = edge(line.from, center(line.to)), end = edge(line.to, center(line.from));
      final way = end - start, direction = way / math.max(way.distance, .01), side = Offset(-direction.dy, direction.dx);
      if (line.doubled) {
        canvas.drawLine(start + side * 2, end + side * 2, thin);
        canvas.drawLine(start - side * 2, end - side * 2, thin);
      } else {
        canvas.drawLine(start, end, thin);
      }
      if (line.range.isEmpty) continue;
      final range = _text(line.range, 11.5 * scale, ink, weight: FontWeight.w600);
      // Beside a steep line, above a flat one.
      final Offset at;
      if (direction.dy.abs() > .5) {
        at = start + direction * (3 + range.height / 2 / direction.dy.abs()) + Offset(5, -range.height / 2);
      } else {
        final x = direction.dx > 0 ? start.dx + 3 : start.dx - 3 - range.width;
        at = Offset(x, start.dy + direction.dy * range.width / 2 - range.height - 1);
      }
      range.paint(canvas, at);
    }

    final line = Paint()..color = ink..strokeWidth = 1.3..style = PaintingStyle.stroke;
    final accent = Paint()..color = blue..strokeWidth = 1.5..style = PaintingStyle.stroke;
    for (final node in diagram.nodes) {
      final c = center(node), half = halves[node]!, label = labels[node]!;
      Path diamond(double inset) => Path()..addPolygon([
        c - Offset(half.dx - inset * 2, 0), c - Offset(0, half.dy - inset),
        c + Offset(half.dx - inset * 2, 0), c + Offset(0, half.dy - inset)], true);
      final box = Rect.fromCenter(center: c, width: half.dx * 2, height: half.dy * 2);
      var middle = c;
      switch (node.shape) {
        case Shape.entity || Shape.weak:
          canvas.drawRRect(RRect.fromRectAndRadius(box, const Radius.circular(4)), line);
          if (node.shape == Shape.weak) canvas.drawRRect(RRect.fromRectAndRadius(box.deflate(3), const Radius.circular(2)), line);
        case Shape.relation || Shape.identifying:
          canvas.drawPath(diamond(0), accent);
          if (node.shape == Shape.identifying) canvas.drawPath(diamond(3), accent);
        case Shape.isa || Shape.disjoint:
          canvas.drawPath(Path()..addPolygon([box.topCenter, box.bottomRight, box.bottomLeft], true), line);
          middle = c + Offset(0, half.dy * .45);
          if (node.shape == Shape.disjoint) {
            final d = _text('d', 11 * scale, ink, weight: FontWeight.w800);
            d.paint(canvas, c + Offset(-d.width / 2, half.dy * .12 - d.height));
          }
        case Shape.attribute || Shape.key || Shape.partial || Shape.multi:
          canvas.drawOval(box, thin);
          if (node.shape == Shape.multi) canvas.drawOval(box.deflate(3), thin);
      }
      final corner = middle - Offset(label.width / 2, label.height / 2);
      label.paint(canvas, corner);
      final under = corner.dy + label.height;
      if (node.shape == Shape.key) canvas.drawLine(Offset(corner.dx, under), Offset(corner.dx + label.width, under), line);
      if (node.shape == Shape.partial) {
        for (var x = corner.dx; x < corner.dx + label.width; x += 4) { canvas.drawLine(Offset(x, under), Offset(x + 2, under), line); }
      }
    }
  }

  @override
  bool shouldRepaint(_DiagramPainter old) => old.diagram != diagram || old.dark != dark || old.scale != scale;
}

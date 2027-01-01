import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'look.dart';
import 'rates.dart';

/// Small columns, one for each hour. An hour without a value is only a line.
class RateBars extends StatelessWidget {
  final List<double?> values;
  final Color color;
  /// The normal value as a thin line, and the value of a full column.
  final double? normal, top;
  final double height;
  const RateBars(this.values, {super.key, required this.color, this.normal, this.top, this.height = 23});
  @override
  Widget build(BuildContext context) => SizedBox(height: height, width: double.infinity,
    child: CustomPaint(painter: _Bars(values, color, Look(context).line, Look(context).muted, normal, top)));
}

class _Bars extends CustomPainter {
  final List<double?> values;
  final Color color, line, mark;
  final double? normal, top;
  const _Bars(this.values, this.color, this.line, this.mark, this.normal, this.top);
  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty || size.width <= 0) return;
    final most = math.max(1e-9, top ?? [normal ?? 0, for (final one in values) one ?? 0].reduce(math.max));
    final step = size.width / values.length, wide = math.max(1.0, step * .7);
    for (final (i, value) in values.indexed) {
      final none = value == null || value <= 0, height = none ? 1.0 : math.max(2.0, (size.height - 1) * math.min(1, value / most));
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(i * step + (step - wide) / 2, size.height - height, wide, height), const Radius.circular(1.5)),
        Paint()..color = none ? line : color);
    }
    if (normal case final normal?) {
      final y = size.height - (size.height - 1) * math.min(1, normal / most);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), Paint()..color = mark.withValues(alpha: .7)..strokeWidth = 1);
    }
  }
  @override
  bool shouldRepaint(_Bars old) => true;
}

Color rateColor(Look look, RateState state) => switch (state) {
  RateState.fine => look.done, RateState.learning => look.muted, RateState.busy => look.wrong, _ => look.danger };

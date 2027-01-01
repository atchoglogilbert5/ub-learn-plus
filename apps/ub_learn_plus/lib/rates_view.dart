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

/// The two targets in the statistics: am I studying, and how much does an hour of it bring.
class RatesView extends StatelessWidget {
  final Rates rates;
  const RatesView(this.rates, {super.key});
  @override
  Widget build(BuildContext context) {
    final look = Look(context), state = rates.state;
    String clock(DateTime time) => '${time.hour}:00';
    Widget target(String key, String name, String ask, String value, String normal, bool low, List<double?> bars, double? line, [double? top]) => Column(
      key: ValueKey(key), crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(name, style: TextStyle(color: look.ink, fontSize: 15, height: 1.3, fontWeight: FontWeight.w600)),
            Text(ask, style: TextStyle(color: look.muted, fontSize: 12, height: 1.35)),
          ])),
          const SizedBox(width: 10),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(value, style: TextStyle(color: low ? look.danger : look.accent, fontSize: 24, height: 1.2, fontWeight: FontWeight.w700, fontFeatures: const [FontFeature.tabularFigures()])),
            Text('normal $normal', style: TextStyle(color: look.muted, fontSize: 12, height: 1.35)),
          ]),
        ]),
        const SizedBox(height: 8),
        RateBars(bars, color: look.accent, normal: line, top: top, height: 46),
      ]);
    return Column(key: const ValueKey('rates'), crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text('Your two targets', style: TextStyle(color: look.ink, fontSize: 16, height: 1.3, fontWeight: FontWeight.w700)),
      const SizedBox(height: 12),
      target('rate-activity', 'Study activity', 'Am I studying at all?', activityText(rates.now.activity), rates.activity == null ? '–' : activityText(rates.activity!),
        rates.now.activity < 1 / 60 || rates.lowActivity, [for (final one in rates.recent) one.activity], rates.activity, 1),
      const SizedBox(height: 20),
      target('rate-efficiency', 'Learning efficiency', 'Concepts per hour of study', efficiencyText(rates.now.efficiency), efficiencyText(rates.efficiency),
        rates.lowEfficiency, [for (final one in rates.recent) one.efficiency], rates.efficiency),
      const SizedBox(height: 5),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        for (final text in [clock(rates.recent.first.start), 'Line: normal', 'now']) Text(text, style: TextStyle(color: look.muted, fontSize: 11))]),
      const SizedBox(height: 14),
      Text(state.title, key: const ValueKey('rate-state'), textAlign: TextAlign.center, style: TextStyle(color: rateColor(look, state), fontSize: 15, height: 1.3, fontWeight: FontWeight.w700)),
      if (state.advice.isNotEmpty) Text(state.advice, textAlign: TextAlign.center, style: TextStyle(color: look.ink, fontSize: 14, height: 1.4)),
      const SizedBox(height: 6),
      Text('From ${clock(rates.now.start)}: ${efficiencyText(rates.productivity)} overall = activity × efficiency', textAlign: TextAlign.center, style: TextStyle(color: look.muted, fontSize: 12, height: 1.35)),
    ]);
  }
}

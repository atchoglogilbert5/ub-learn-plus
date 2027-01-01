import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart' as tex;
import 'package:ub_content/ub_content.dart';
import 'package:ub_ui/ub_ui.dart';
import 'ai_engine.dart';
import 'ai_status.dart';
import 'ai_usage.dart';
import 'extras.dart';
import 'look.dart';
import 'progress_store.dart';

/// What is being written for one concept. It lives longer than its place on the screen, so scrolling away loses nothing.
class _Draft extends ChangeNotifier {
  static final _all = <String, _Draft>{};
  static _Draft of(String key) => _all.putIfAbsent(key, _Draft.new);
  AiJob? job;
  ExtraKind? kind;
  String question = '', error = '', sofar = '';
  ({String text, String by})? result;
  bool asking = false;
  final usageEstimates = <ExtraKind, RequestUsage>{};

  Future<PlanUse?> _snapshot() async { try { return (await AiUsage.read()).openai; } catch (_) { return null; } }
  Future<void> write(ExtraKind kind, String Function(ExtraKind kind, String question) prompt, [String question = '']) async {
    job?.cancel();
    final own = job = AiJob();
    sofar = '';
    own.onText = (text) { if (job == own) { sofar = text; notifyListeners(); } };
    this.kind = kind;
    this.question = question;
    error = '';
    result = null;
    asking = false;
    notifyListeners();
    try {
      final before = await _snapshot();
      if (job != own) return;
      final answer = await AiEngine.write(prompt(kind, question), own);
      if (job != own) return;
      if (answer.text.trim().isEmpty) throw const AiException('Empty answer. Try again.');
      if (kind == ExtraKind.diagram && FlowChart.parse(answer.text) == null) throw const AiException('This was no diagram. Try again.');
      result = answer;
      if (answer.by.toLowerCase().contains('codex')) {
        final after = await _snapshot();
        if (job != own) return;
        usageEstimates[kind] = requestUsage(before, after);
      } else {
        usageEstimates[kind] = const RequestUsage(hours: 0, week: 0, local: true);
      }
    } on AiException catch (problem) {
      if (job != own) return;
      error = own.cancelled ? '' : problem.message;
    } catch (_) {
      if (job != own) return;
      error = 'Something went wrong. Try again.';
    }
    job = null;
    notifyListeners();
    unawaited(AiStatus.refresh());
  }
  void clear() {
    job?.cancel();
    job = null;
    result = null;
    error = '';
    asking = false;
    notifyListeners();
  }
  void ask() { asking = !asking; error = ''; notifyListeners(); }
}

/// Start a contextual question without changing the saved study text.
Future<void> explainSelectedText(BuildContext context, {required ProgressStore store, required Course course,
  required String place, required String title, required String Function() theory, required String selected}) async {
  if (!AiEngine.available) {
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(const SnackBar(content: Text('AI is not available on this device.')));
    return;
  }
  final draft = _Draft.of('${course.id}/$place');
  final question = 'Explain what “$selected” means specifically in this passage. Clarify why it matters here, rather than giving only a generic definition.';
  if (draft.job == null && draft.result == null && !draft.asking) {
    unawaited(draft.write(ExtraKind.question, (kind, question) => promptFor(kind, course: course.title, title: title,
      theory: theory(), question: question, additions: store.extrasOf(course, place).map((entry) => entry.value)), question));
  }
  await showDialog<void>(context: context, builder: (context) => AlertDialog(
    title: const Text('Explain selection'),
    content: SizedBox(width: 540, child: SingleChildScrollView(child: ExtrasPanel(store: store, course: course,
      place: place, title: title, toCheck: true, theory: theory, showActions: false))),
    actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
  ));
}

/// Below a concept: what was added to it, and while it is to check the four buttons to add more.
class ExtrasPanel extends StatefulWidget {
  final ProgressStore store;
  final Course course;
  final String place, title;
  final bool toCheck, actionsOnly, showActions;
  final String Function() theory;
  const ExtrasPanel({super.key, required this.store, required this.course, required this.place, required this.title, required this.toCheck, required this.theory, this.actionsOnly = false, this.showActions = true});
  @override
  State<ExtrasPanel> createState() => _ExtrasPanelState();
}

class _ExtrasPanelState extends State<ExtrasPanel> {
  final _question = TextEditingController();
  late final _Draft _draft = _Draft.of('${widget.course.id}/${widget.place}');
  @override
  void dispose() { _question.dispose(); super.dispose(); }

  String _prompt(ExtraKind kind, String question) => promptFor(kind, course: widget.course.title, title: widget.title, theory: widget.theory(), question: question,
    additions: widget.store.extrasOf(widget.course, widget.place).map((entry) => entry.value));
  void _send() {
    final text = _question.text.trim();
    if (text.isEmpty) return;
    _question.clear();
    unawaited(_draft.write(ExtraKind.question, _prompt, text));
  }
  void _keep() {
    final result = _draft.result!;
    unawaited(widget.store.addExtra(widget.course, (place: widget.place, kind: _draft.kind!, question: _draft.question, text: result.text, by: result.by, updated: 0)));
    _draft.clear();
  }

  void _delete(String key, Extra one) {
    unawaited(widget.store.setExtraText(widget.course, key, ''));
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text('${one.kind.title} removed'),
      action: SnackBarAction(label: 'Undo', onPressed: () => unawaited(widget.store.setExtraText(widget.course, key, one.text)))));
  }

  static IconData _icon(ExtraKind kind) => switch (kind) { ExtraKind.example => Icons.lightbulb_outline, ExtraKind.diagram => Icons.account_tree_outlined,
    ExtraKind.theory => Icons.auto_awesome_outlined, ExtraKind.question => Icons.chat_bubble_outline };

  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: Listenable.merge([_draft, widget.store.extrasRevision]), builder: (context, _) {
    final look = Look(context), kept = widget.store.extrasOf(widget.course, widget.place), result = _draft.result, busy = _draft.job != null;
    final edit = widget.toCheck && AiEngine.available;
    Widget buttons({bool compact = false}) => Wrap(alignment: compact ? WrapAlignment.end : WrapAlignment.start,
      spacing: compact ? 4 : 8, runSpacing: 4, children: [for (final kind in ExtraKind.values)
        OutlinedButton.icon(
          key: ValueKey('add-${kind.name}'), onPressed: busy ? null : kind == ExtraKind.question ? _draft.ask : () => unawaited(_draft.write(kind, _prompt)),
          icon: Icon(_icon(kind), size: compact ? 13 : 16, color: busy ? look.muted : look.accent), label: Tooltip(
            message: _draft.usageEstimates[kind]?.description ?? kind.button,
            child: Text('${kind.button}${_draft.usageEstimates[kind] == null ? '' : ' ${_draft.usageEstimates[kind]!.label}'}')),
          style: OutlinedButton.styleFrom(foregroundColor: look.ink, side: BorderSide(color: look.line),
            tapTargetSize: compact ? MaterialTapTargetSize.shrinkWrap : MaterialTapTargetSize.padded,
            padding: EdgeInsets.symmetric(horizontal: compact ? 5 : 8), minimumSize: Size(0, compact ? 25 : 36),
            textStyle: TextStyle(fontSize: compact ? 11 : 13), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4))))]);
    if (widget.actionsOnly) return edit ? buttons(compact: true) : const SizedBox.shrink();
    final reviewing = busy || _draft.asking || result != null || _draft.error.isNotEmpty;
    if (kept.isEmpty && !reviewing && !(edit && widget.showActions)) return const SizedBox.shrink();
    Widget head(ExtraKind kind, String by, [Widget? action]) => Row(children: [
      Icon(_icon(kind), size: 16, color: look.accent), const SizedBox(width: 7),
      Text(kind.title, style: TextStyle(color: look.accent, fontSize: 14, fontWeight: FontWeight.w700)), const SizedBox(width: 8),
      Expanded(child: Text(by, overflow: TextOverflow.ellipsis, style: TextStyle(color: look.muted, fontSize: 12))), ?action]);
    Widget asked(String question) => Padding(padding: const EdgeInsets.only(top: 6), child: Text(question, style: TextStyle(color: look.ink, fontSize: 15, height: 1.4, fontWeight: FontWeight.w600)));
    return Padding(padding: const EdgeInsets.only(top: 4, bottom: 16), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (final MapEntry(:key, value: one) in kept) Padding(key: ValueKey('extra-$key'), padding: const EdgeInsets.only(bottom: 14), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        head(one.kind, one.by, IconButton(tooltip: 'Remove', onPressed: () => _delete(key, one), icon: Icon(Icons.close, size: 16, color: look.muted), visualDensity: VisualDensity.compact)),
        if (one.question.isNotEmpty) asked(one.question),
        ExtraBody(one.kind, one.text),
      ])),
      if (edit || reviewing) ...[
        if (edit && widget.showActions) buttons(),
        if (_draft.asking) Padding(padding: const EdgeInsets.only(top: 10), child: TextField(key: const ValueKey('ask-field'), controller: _question, autofocus: true, minLines: 1, maxLines: 4,
          textInputAction: TextInputAction.send, onSubmitted: (_) => _send(), style: TextStyle(color: look.ink, fontSize: 15),
          decoration: InputDecoration(hintText: 'What is not clear?', isDense: true, border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            suffixIcon: IconButton(key: const ValueKey('ask-send'), tooltip: 'Ask', onPressed: _send, icon: Icon(Icons.arrow_upward, size: 18, color: look.accent))))),
        if (busy) Padding(padding: const EdgeInsets.only(top: 10), child: Row(children: [
          SizedBox(width: 15, height: 15, child: CircularProgressIndicator(strokeWidth: 2, color: look.accent)), const SizedBox(width: 10),
          Text('Writing…', style: TextStyle(color: look.muted, fontSize: 14)), TextButton(onPressed: _draft.clear, child: const Text('Cancel'))])),
        if (busy && _draft.sofar.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 6), child: Text(_draft.sofar, style: TextStyle(color: look.muted, fontSize: 14, height: 1.5))),
        if (_draft.error.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 10), child: Text(_draft.error, key: const ValueKey('extra-error'), style: TextStyle(color: look.danger, fontSize: 14, height: 1.4))),
        if (result != null) Container(
          key: const ValueKey('extra-draft'), margin: const EdgeInsets.only(top: 12), padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(border: Border.all(color: look.line), borderRadius: BorderRadius.circular(8)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            head(_draft.kind!, '${result.by} · can be wrong, check it'),
            if (_draft.question.isNotEmpty) asked(_draft.question),
            ExtraBody(_draft.kind!, result.text),
            const SizedBox(height: 6),
            Wrap(spacing: 8, runSpacing: 8, children: [
              FilledButton(key: const ValueKey('extra-keep'), onPressed: _keep, style: FilledButton.styleFrom(backgroundColor: look.accent, foregroundColor: look.onAccent), child: const Text('Keep')),
              TextButton(onPressed: () => unawaited(_draft.write(_draft.kind!, _prompt, _draft.question)), child: const Text('Try again')),
              TextButton(key: const ValueKey('extra-discard'), onPressed: _draft.clear, child: const Text('Discard')),
            ]),
          ])),
      ],
    ]));
  });
}

/// The text or the drawing of an addition.
class ExtraBody extends StatelessWidget {
  final ExtraKind kind;
  final String text;
  const ExtraBody(this.kind, this.text, {super.key});
  @override
  Widget build(BuildContext context) {
    final look = Look(context), style = TextStyle(color: look.ink, fontSize: 16, height: 1.6);
    final chart = kind == ExtraKind.diagram ? FlowChart.parse(text) : null;
    if (chart != null) {
      final caption = FlowChart.captionOf(text);
      return Padding(padding: const EdgeInsets.only(top: 10), child: Column(children: [
        FlowChartView(chart),
        if (caption.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 8), child: Text(caption, textAlign: TextAlign.center, style: TextStyle(color: look.muted, fontSize: 14, height: 1.4))),
      ]));
    }
    return SelectionArea(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (final block in blocksOf(text, 'extra')) Padding(padding: EdgeInsets.only(top: block is PointBlock ? 5 : 9), child: switch (block) {
        PointBlock(:final number, :final text) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 26, child: Text(number.isEmpty ? '•' : number, style: style.copyWith(color: look.accent, fontWeight: FontWeight.w700))), Expanded(child: MathText(text, style: style))]),
        TextBlock(:final text) => MathText(text, style: style),
        MathBlock(tex: final formula) => Center(child: FittedBox(fit: BoxFit.scaleDown, child: tex.Math.tex(formula, mathStyle: tex.MathStyle.display,
          textStyle: TextStyle(fontSize: 18, color: look.ink), onErrorFallback: (_) => Text(formula, style: style)))),
        CodeBlock(:final code) => code.trim().isEmpty ? const SizedBox.shrink() : Text(code,
          style: style.copyWith(fontFamily: 'JetBrains Mono', fontSize: 14)),
        _ => const SizedBox.shrink(),
      }),
    ]));
  }
}

class FlowChartView extends StatelessWidget {
  final FlowChart chart;
  const FlowChartView(this.chart, {super.key});
  @override
  Widget build(BuildContext context) {
    final look = Look(context), rows = chart.rows;
    return Semantics(image: true, label: [for (final one in chart.arrows) '${chart.boxes[one.from]} ${one.label} to ${chart.boxes[one.to]}'].join('. '),
      child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 560), child: SizedBox(width: double.infinity, height: rows.length * 96.0 - 36,
        child: CustomPaint(painter: _ChartPainter(chart, rows, look.ink, look.muted, look.accent, look.background, DefaultTextStyle.of(context).style.fontFamily))))));
  }
}

class _ChartPainter extends CustomPainter {
  final FlowChart chart;
  final List<List<String>> rows;
  final Color ink, muted, accent, background;
  final String? font;
  const _ChartPainter(this.chart, this.rows, this.ink, this.muted, this.accent, this.background, this.font);
  TextPainter _text(String text, double size, Color color, double width, [FontWeight weight = FontWeight.w500]) => TextPainter(textDirection: TextDirection.ltr, textAlign: TextAlign.center, maxLines: 3, ellipsis: '…',
    text: TextSpan(text: text, style: TextStyle(color: color, fontFamily: font, fontSize: size, height: 1.2, fontWeight: weight)))..layout(maxWidth: math.max(20, width));
  @override
  void paint(Canvas canvas, Size size) {
    final places = <String, Rect>{}, texts = <String, TextPainter>{};
    for (final (i, row) in rows.indexed) {
      final column = size.width / row.length;
      for (final (j, id) in row.indexed) {
        final text = texts[id] = _text(chart.boxes[id]!, 14, ink, math.min(column - 34, 220), FontWeight.w600);
        places[id] = Rect.fromCenter(center: Offset((j + .5) * column, i * 96.0 + 30), width: math.max(70, text.width + 24), height: math.max(40, math.min(60, text.height + 14)));
      }
    }
    Offset edge(Rect box, Offset to) {
      final way = to - box.center, scale = math.min(way.dx == 0 ? double.infinity : box.width / 2 / way.dx.abs(), way.dy == 0 ? double.infinity : box.height / 2 / way.dy.abs());
      return scale.isFinite ? box.center + way * math.min(1, scale) : box.center;
    }
    final line = Paint()..color = ink.withValues(alpha: .85)..strokeWidth = 1.5;
    final labels = <(TextPainter, Offset)>[];
    for (final one in chart.arrows) {
      final from = places[one.from]!, to = places[one.to]!, start = edge(from, to.center), end = edge(to, from.center), way = end - start;
      if (way.distance < 6) continue;
      final ahead = way / way.distance, side = Offset(-ahead.dy, ahead.dx);
      canvas.drawLine(start, end, line);
      canvas.drawPath(Path()..addPolygon([end, end - ahead * 9 + side * 4, end - ahead * 9 - side * 4], true), Paint()..color = line.color);
      if (one.label.isNotEmpty) labels.add((_text(one.label, 12, muted, 130), start + way * .45));
    }
    for (final MapEntry(key: id, value: box) in places.entries) {
      final shape = RRect.fromRectAndRadius(box, const Radius.circular(8)), last = !chart.arrows.any((one) => one.from == id);
      final color = last ? const Color(0xffea580c) : accent;
      canvas.drawRRect(shape, Paint()..color = background);
      canvas.drawRRect(shape, Paint()..color = color.withValues(alpha: .12));
      canvas.drawRRect(shape, Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = 1.5);
      final text = texts[id]!;
      text.paint(canvas, box.center - Offset(text.width / 2, text.height / 2));
    }
    // The labels come last, so that no line runs through them.
    for (final (text, at) in labels) {
      final place = Rect.fromCenter(center: at, width: text.width + 6, height: text.height + 2);
      canvas.drawRect(place, Paint()..color = background);
      text.paint(canvas, place.topLeft + const Offset(3, 1));
    }
  }
  @override
  bool shouldRepaint(_ChartPainter old) => old.chart != chart || old.ink != ink;
}

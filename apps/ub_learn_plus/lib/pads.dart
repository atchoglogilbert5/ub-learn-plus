import 'dart:math' as math;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:ub_content/ub_content.dart';
import 'package:ub_ui/ub_ui.dart';
import 'look.dart';

/// What was filled in and written for one question, so that a test needs no paper.
class PadState {
  /// The filled cells of the truth table, by row and column.
  final cells = <(int, int), bool>{};
  final lines = <List<Offset>>[];
  bool writing = false;
  double height = 240;
}

/// The title of a pad, with its buttons at the end.
class _PadBar extends StatelessWidget {
  final IconData icon;
  final String title;
  final List<(IconData, String, VoidCallback?)> buttons;
  const _PadBar(this.icon, this.title, this.buttons);
  @override
  Widget build(BuildContext context) {
    final look = Look(context);
    return SizedBox(height: 44, child: Row(children: [
      Icon(icon, size: 18, color: look.accent),
      const SizedBox(width: 8),
      Expanded(child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis,
        style: TextStyle(color: look.ink, fontSize: 15, fontWeight: FontWeight.w600))),
      for (final (icon, name, press) in buttons) IconButton(onPressed: press, tooltip: name, icon: Icon(icon, size: 20),
        color: look.muted, disabledColor: look.muted.withValues(alpha: .35), constraints: const BoxConstraints(minWidth: 44, minHeight: 44)),
    ]));
  }
}

/// A truth table to fill in: a tap on a cell writes 1, another one 0. After the
/// answer was checked, it shows the right values.
class TruthTablePad extends StatefulWidget {
  final TruthTable table;
  final PadState state;
  final bool checked;
  const TruthTablePad(this.table, this.state, {super.key, this.checked = false});
  @override
  State<TruthTablePad> createState() => _TruthTablePadState();
}

class _TruthTablePadState extends State<TruthTablePad> {
  static const _row = 36.0, _line = 21.0;

  void _tap(int row, int column) => setState(() {
    final cells = widget.state.cells, at = (row, column);
    switch (cells[at]) {
      case null: cells[at] = true;
      case true: cells[at] = false;
      case false: cells.remove(at);
    }
  });

  Widget _header(Look look, double height, List<String> lines) => Container(
    height: height, alignment: Alignment.bottomCenter, padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
    child: Column(mainAxisSize: MainAxisSize.min, children: [for (final tex in lines) SizedBox(height: _line, child: Center(
      child: MathText('\$$tex\$', softWrap: false, textAlign: TextAlign.center, style: TextStyle(color: look.ink, fontSize: 13.5, fontWeight: FontWeight.w600))))]),
  );

  Widget _cell(Look look, int row, int column) {
    final own = widget.state.cells[(row, column)], right = widget.table.value(row, column), checked = widget.checked;
    final shown = checked ? right : own;
    final color = !checked ? look.accent : own == null ? look.muted : own == right ? look.done : look.wrong;
    return Semantics(
      button: !checked, label: 'Row ${row + 1}, column ${column + 1}: ${shown == null ? 'empty' : shown ? '1' : '0'}', excludeSemantics: true,
      onTap: checked ? null : () => _tap(row, column),
      child: GestureDetector(
        key: ValueKey('cell-$row-$column'),
        behavior: HitTestBehavior.opaque,
        onTap: checked ? null : () => _tap(row, column),
        child: SizedBox(height: _row, child: Center(child: Container(
          width: 36, height: 28, alignment: Alignment.center, margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: own == null ? null : checked && own != right ? look.wrongBackground : look.selected,
            border: Border.all(color: own == null && !checked ? look.outline : own == null ? look.line : color, width: checked && own != null && own != right ? 2 : 1),
            borderRadius: BorderRadius.circular(6)),
          child: Text(shown == null ? '' : shown ? '1' : '0', textScaler: TextScaler.noScaling,
            style: TextStyle(color: color, fontSize: 16, fontWeight: FontWeight.w700)),
        ))),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final look = Look(context), table = widget.table, rows = [for (var row = 0; row < table.rows; row++) row];
    // Long formulas stand on several lines, so that more columns fit on the screen.
    final heads = [for (final column in table.columns) column.lines(7)];
    final height = heads.fold(1, (most, lines) => math.max(most, lines.length)) * _line + 16;
    // The lines between the rows run through both halves of the table.
    TableBorder lines() => TableBorder(horizontalInside: BorderSide(color: look.line));
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _PadBar(Icons.table_chart_outlined, widget.checked ? 'Truth table, solved' : 'Truth table: tap to fill in', [
        if (!widget.checked) (Icons.delete_outline, 'Clear the table', widget.state.cells.isEmpty ? null : () => setState(widget.state.cells.clear)),
      ]),
      Container(
        decoration: BoxDecoration(border: Border.all(color: look.line), borderRadius: BorderRadius.circular(8)),
        clipBehavior: Clip.antiAlias,
        // Large text would not fit into the cells.
        child: MediaQuery.withClampedTextScaling(maxScaleFactor: 1.15, child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // The atoms stay in place while the other columns are moved sideways.
          DecoratedBox(
            decoration: BoxDecoration(color: look.selected, border: Border(right: BorderSide(color: look.outline))),
            child: Table(defaultColumnWidth: const FixedColumnWidth(25), border: lines(), children: [
              TableRow(children: [for (final atom in table.atoms) _header(look, height, [atom])]),
              for (final row in rows) TableRow(children: [for (var i = 0; i < table.atoms.length; i++) SizedBox(height: _row, child: Center(
                child: Text(table.atom(row, i) ? '1' : '0', textScaler: TextScaler.noScaling, style: TextStyle(color: look.ink, fontSize: 16))))]),
            ]),
          ),
          Expanded(child: SingleChildScrollView(scrollDirection: Axis.horizontal, child: Table(
            defaultColumnWidth: const IntrinsicColumnWidth(), border: lines(), children: [
              TableRow(children: [for (final lines in heads) _header(look, height, lines)]),
              for (final row in rows) TableRow(children: [for (var column = 0; column < table.columns.length; column++) _cell(look, row, column)]),
            ]))),
        ])),
      ),
    ]);
  }
}

/// Squared paper to write on with a finger.
class NotePad extends StatefulWidget {
  final PadState state;
  const NotePad(this.state, {super.key});
  @override
  State<NotePad> createState() => _NotePadState();
}

class _NotePadState extends State<NotePad> {
  final _drawn = ValueNotifier(0);
  int? _finger;
  @override
  void dispose() {
    _drawn.dispose();
    super.dispose();
  }

  void _down(PointerDownEvent event) {
    if (_finger != null) return;
    _finger = event.pointer;
    widget.state.lines.add([event.localPosition]);
    _drawn.value++;
  }
  void _move(PointerMoveEvent event) {
    if (event.pointer != _finger) return;
    widget.state.lines.last.add(event.localPosition);
    _drawn.value++;
  }
  // The buttons above change with the first line.
  void _up(PointerEvent event) {
    if (event.pointer == _finger) setState(() => _finger = null);
  }

  @override
  Widget build(BuildContext context) {
    final look = Look(context), state = widget.state;
    if (!state.writing) {
      return Align(alignment: Alignment.centerLeft, child: TextButton.icon(
        onPressed: () => setState(() => state.writing = true),
        style: TextButton.styleFrom(foregroundColor: look.accent, padding: EdgeInsets.zero, minimumSize: const Size(48, 44)),
        icon: const Icon(Icons.edit_outlined, size: 18),
        label: const Text('Notepad', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
      ));
    }
    void change(VoidCallback action) => setState(() { action(); _drawn.value++; });
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _PadBar(Icons.edit_outlined, 'Notepad', [
        (Icons.undo, 'Undo the last line', state.lines.isEmpty ? null : () => change(state.lines.removeLast)),
        (Icons.delete_outline, 'Clear the notepad', state.lines.isEmpty ? null : () => change(state.lines.clear)),
        (Icons.expand, 'More space', state.height >= 720 ? null : () => change(() => state.height += 160)),
        (Icons.close, 'Close the notepad', () => change(() => state.writing = false)),
      ]),
      // The first touch belongs to the pen, so the page does not scroll below it.
      RawGestureDetector(
        gestures: {EagerGestureRecognizer: GestureRecognizerFactoryWithHandlers<EagerGestureRecognizer>(EagerGestureRecognizer.new, (_) {})},
        child: Listener(
          onPointerDown: _down, onPointerMove: _move, onPointerUp: _up, onPointerCancel: _up,
          child: Semantics(label: 'Notepad', child: Container(
            key: const ValueKey('notepad'),
            height: state.height,
            decoration: BoxDecoration(border: Border.all(color: look.outline), borderRadius: BorderRadius.circular(8)),
            clipBehavior: Clip.antiAlias,
            child: RepaintBoundary(child: CustomPaint(size: Size.infinite, painter: _PaperPainter(state.lines, look, _drawn))),
          )),
        ),
      ),
    ]);
  }
}

class _PaperPainter extends CustomPainter {
  final List<List<Offset>> lines;
  final Look look;
  _PaperPainter(this.lines, this.look, ValueNotifier<int> drawn) : super(repaint: drawn);
  @override
  bool shouldRepaint(_PaperPainter old) => old.lines != lines || old.look.dark != look.dark;
  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()..color = look.line.withValues(alpha: .45) ..strokeWidth = 1;
    for (var x = 20.0; x < size.width; x += 20) { canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid); }
    for (var y = 20.0; y < size.height; y += 20) { canvas.drawLine(Offset(0, y), Offset(size.width, y), grid); }
    final pen = Paint()..color = look.ink ..strokeWidth = 2.4 ..style = PaintingStyle.stroke ..strokeCap = StrokeCap.round ..strokeJoin = StrokeJoin.round;
    for (final line in lines) {
      if (line.length < 2) {
        canvas.drawCircle(line.first, 1.6, Paint()..color = look.ink);
        continue;
      }
      // Curves through the middle of each step look like handwriting.
      final path = Path()..moveTo(line.first.dx, line.first.dy);
      for (var i = 1; i < line.length - 1; i++) {
        final middle = (line[i] + line[i + 1]) / 2;
        path.quadraticBezierTo(line[i].dx, line[i].dy, middle.dx, middle.dy);
      }
      path.lineTo(line.last.dx, line.last.dy);
      canvas.drawPath(path, pen);
    }
  }
}

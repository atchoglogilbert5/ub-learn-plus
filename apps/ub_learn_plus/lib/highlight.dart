import 'dart:math' as math;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'look.dart';
import 'unclear.dart';

/// Text in which a held word turns red. Its two ends can be dragged, and every change is stored at once.
/// A tap on red words can make them clear now, which is green.
/// The ranges count characters of the ordinary text; a formula has none.
class Highlighter extends StatefulWidget {
  final Marks marks;
  final ValueChanged<Marks> onMarks;
  /// The text with its marks, and with the range that is being changed, which can be green.
  final TextSpan Function(Marks marks, List<int>? held, bool green) text;
  final StrutStyle strut;
  final ValueChanged<List<int>>? onExplain;
  const Highlighter({super.key, required this.marks, required this.onMarks, required this.text, required this.strut, this.onExplain});
  @override
  State<Highlighter> createState() => _HighlighterState();
}

class _HighlighterState extends State<Highlighter> {
  // Only one text is changed at a time.
  static _HighlighterState? _open;
  static const _formula = '\uFFFC', _touch = 13.0;
  static final _words = RegExp(r"[\p{L}\p{N}_]+(?:['’\-][\p{L}\p{N}_]+)*", unicode: true);
  final _key = GlobalKey(), _link = LayerLink(), _portal = OverlayPortalController();
  // The range that is being changed, the other marks of this text, and the word that was held.
  List<int>? _held;
  Marks _others = noMarks;
  // Whether the range is clear now, and whether it was marked before.
  bool _green = false, _known = false;
  List<int> _first = const [0, 0];
  // Where the two handles touch the text, the upper edge of the page, and whether the buttons stand there.
  Offset _from = Offset.zero, _to = Offset.zero, _grab = Offset.zero, _down = Offset.zero;
  double _edge = 0;
  bool _above = false;
  Offset? _mouseStart;
  bool _mouseSelecting = false;

  RenderParagraph get _paragraph => _key.currentContext!.findRenderObject()! as RenderParagraph;
  // In the paragraph each formula counts as one character.
  String get _all => _paragraph.text.toPlainText(includeSemanticsLabels: false);
  static int _plain(String all, int at) => at - _formula.allMatches(all.substring(0, at)).length;
  static int _place(String all, int plain, {required bool end}) {
    final total = _plain(all, all.length);
    if (end) {
      var at = all.length;
      while (plain < total && at > 0 && _plain(all, at - 1) >= plain) { at--; }
      return at;
    }
    var at = 0;
    while (plain > 0 && at < all.length && (_plain(all, at) < plain || all[at] == _formula)) { at++; }
    return at;
  }
  List<TextBox> _boxes(String all, List<int> range) => _paragraph.getBoxesForSelection(
    TextSelection(baseOffset: _place(all, range[0], end: false), extentOffset: _place(all, range[1], end: true)));

  /// The word at a place of the paragraph, or the nearest one. A formula is taken together with the words beside it.
  List<int> _wordAt(Offset place) {
    final all = _all, text = all.replaceAll(_formula, '');
    final words = [for (final word in _words.allMatches(text)) [word.start, word.end]];
    if (words.isEmpty) return [0, math.max(1, text.length)];
    final near = _paragraph.getPositionForOffset(place).offset;
    for (final at in [near - 1, near]) {
      if (at < 0 || at >= all.length || all[at] != _formula) continue;
      if (!_paragraph.getBoxesForSelection(TextSelection(baseOffset: at, extentOffset: at + 1)).any((box) => box.toRect().contains(place))) continue;
      final here = _plain(all, at);
      return [words.where((word) => word[1] <= here).lastOrNull?[0] ?? 0, words.where((word) => word[0] >= here).firstOrNull?[1] ?? text.length];
    }
    final here = _plain(all, near);
    int far(List<int> word) => math.max(0, math.max(word[0] - here, here - word[1]));
    return words.reduce((best, word) => far(word) < far(best) ? word : best);
  }

  // Marks a word, or opens the mark around it.
  void _hold(List<int> word, {bool green = false, bool known = false}) {
    if (_open != this) _open?._close();
    _open = this;
    final (:red, green: clear) = widget.marks;
    final own = [...red, ...clear].where((range) => range[0] <= word[0] && word[1] <= range[1]).firstOrNull;
    _others = (red: [for (final range in red) if (range != own) range], green: [for (final range in clear) if (range != own) range]);
    _green = green;
    _known = known;
    _first = own ?? word;
    final page = Scrollable.maybeOf(context, axis: Axis.vertical)?.context.findRenderObject();
    _edge = page is RenderBox ? page.localToGlobal(Offset.zero).dy : 0;
    _change(_first);
    _portal.show();
  }
  void _change(List<int> range) {
    final boxes = _boxes(_all, range);
    if (boxes.isEmpty) return;
    setState(() {
      _held = range;
      _from = Offset(boxes.first.left, boxes.first.bottom);
      _to = Offset(boxes.last.right, boxes.last.bottom);
    });
  }
  // The buttons never lie on the red words.
  void _store() {
    setState(() => _above = _paragraph.localToGlobal(_to).dy > MediaQuery.sizeOf(context).height - 150);
    final held = _held!;
    final (:red, :green) = _others;
    widget.onMarks(_green ? (red: cutRanges(red, held), green: joinRanges([...green, held])) : (red: joinRanges([...red, held]), green: cutRanges(green, held)));
  }
  // Not clear becomes clear now, or the other way round.
  void _turn() {
    _green = !_green;
    _store();
    _close();
  }
  void _close() {
    if (_open == this) _open = null;
    if (!mounted || _held == null) return;
    setState(() => _held = null);
    _portal.hide();
  }
  void _drag(bool start, Offset finger) {
    final held = _held;
    if (held == null) return;
    final half = MediaQuery.textScalerOf(context).scale(widget.strut.fontSize!) * widget.strut.height! / 2;
    final word = _wordAt(_paragraph.globalToLocal(finger - _grab) - Offset(0, half));
    final range = start ? [word[0], held[1]] : [held[0], word[1]];
    if (range[0] < range[1] && '$range' != '$held') _change(range);
  }
  // A tap on marked words opens them again. Any other tap ends the change.
  void _tap(Offset place) {
    final all = _all;
    bool here(List<int> range) => _boxes(all, range).any((box) => box.toRect().contains(place));
    final red = widget.marks.red.where(here).firstOrNull, own = red ?? widget.marks.green.where(here).firstOrNull;
    if (own == null) { _close(); } else if (_held == null) { _hold(own, green: red == null, known: true); _store(); }
  }
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Another width or text size puts the words elsewhere.
    MediaQuery.sizeOf(context);
    if (_held != null) WidgetsBinding.instance.addPostFrameCallback((_) => _close());
  }
  @override
  void dispose() {
    if (_open == this) _open = null;
    super.dispose();
  }

  Widget _handle(bool start) => Positioned(left: 0, top: 0, child: CompositedTransformFollower(
    link: _link, showWhenUnlinked: false,
    offset: (start ? _from : _to) - Offset(start ? 22 + _touch : _touch, _touch),
    child: TapRegion(groupId: this, child: GestureDetector(
      key: ValueKey(start ? 'mark-start' : 'mark-end'),
      behavior: HitTestBehavior.opaque, dragStartBehavior: DragStartBehavior.down, excludeFromSemantics: true,
      onPanStart: (details) => _grab = details.globalPosition - _paragraph.localToGlobal(start ? _from : _to),
      onPanUpdate: (details) => _drag(start, details.globalPosition),
      onPanEnd: (_) => _store(),
      onPanCancel: () {},
      child: Padding(padding: const EdgeInsets.all(_touch), child: Builder(builder: (context) =>
        materialTextSelectionHandleControls.buildHandle(context, start ? TextSelectionHandleType.left : TextSelectionHandleType.right, 0))),
    )),
  ));

  Widget _tools(BuildContext context) {
    final look = Look(context), edges = MediaQuery.viewPaddingOf(context), color = _green ? look.done : look.danger;
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), onColor = look.dark ? Colors.black : Colors.white;
    Widget label(String text, Color? color) => Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: color, fontSize: 16, fontWeight: FontWeight.w700));
    return TextSelectionTheme(data: TextSelectionThemeData(selectionHandleColor: color), child: Stack(children: [
      // The handles end where the page ends.
      Positioned(left: 0, right: 0, top: _edge, bottom: 0, child: ClipRect(child: Stack(children: [_handle(true), _handle(false)]))),
      Positioned(left: 12, right: 12, top: _above ? _edge + 8 : null, bottom: _above ? null : 12 + edges.bottom, child: Center(heightFactor: 1, child: TapRegion(groupId: this,
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: widget.onExplain == null ? 440 : 580), child: Material(
          key: const ValueKey('mark-bar'), elevation: 8,
          color: look.dark ? const Color(0xff1c2127) : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: color.withValues(alpha: .6))),
          // Very large text would not fit beside each other.
          child: MediaQuery.withClampedTextScaling(maxScaleFactor: 1.3, child: Padding(padding: EdgeInsets.fromLTRB(_known ? 8 : 16, 8, 8, 8), child: Row(children: [
            // Words that were marked before can change to the other colour.
            Expanded(child: !_known ? label('Not clear', look.danger) : _green
              ? OutlinedButton(key: const ValueKey('mark-turn'), onPressed: _turn, style: OutlinedButton.styleFrom(foregroundColor: look.danger, side: BorderSide(color: look.danger),
                  padding: const EdgeInsets.symmetric(horizontal: 8), minimumSize: const Size(0, 48), shape: shape), child: FittedBox(fit: BoxFit.scaleDown, child: label('! Not clear', null)))
              : FilledButton(key: const ValueKey('mark-turn'), onPressed: _turn, style: FilledButton.styleFrom(backgroundColor: look.done, foregroundColor: onColor,
                  padding: const EdgeInsets.symmetric(horizontal: 8), minimumSize: const Size(0, 48), shape: shape), child: FittedBox(fit: BoxFit.scaleDown, child: ClearLabel('Clear now', color: onColor, size: 16)))),
            if (widget.onExplain != null) TextButton.icon(key: const ValueKey('explain-selection'),
              onPressed: () { final range = List<int>.of(_held!); _close(); widget.onExplain!(range); },
              icon: Icon(Icons.auto_awesome_outlined, size: 15, color: look.accent), label: const Text('Explain selection'),
              style: TextButton.styleFrom(foregroundColor: look.accent, padding: const EdgeInsets.symmetric(horizontal: 6))),
            TextButton(onPressed: () { widget.onMarks(_others); _close(); },
              style: TextButton.styleFrom(foregroundColor: look.ink, minimumSize: const Size(64, 48)), child: const Text('Delete')),
            const SizedBox(width: 4),
            _known ? TextButton(onPressed: _close, style: TextButton.styleFrom(foregroundColor: look.ink, minimumSize: const Size(64, 48)), child: const Text('Done'))
              : FilledButton(onPressed: _close, style: FilledButton.styleFrom(backgroundColor: look.danger, foregroundColor: onColor, minimumSize: const Size(84, 48), shape: shape), child: const Text('Done')),
          ]))),
        ))))),
    ]));
  }

  @override
  Widget build(BuildContext context) {
    final held = _held;
    final text = RichText(key: _key, text: widget.text(held == null ? widget.marks : _others, held, _green), strutStyle: widget.strut,
      textScaler: MediaQuery.textScalerOf(context));
    return TapRegion(
      groupId: this, enabled: held != null,
      // Scrolling is no tap: the red words stay open then.
      onTapOutside: (event) => _down = event.position,
      onTapUpOutside: (event) { if ((event.position - _down).distance < kTouchSlop) _close(); },
      child: OverlayPortal(controller: _portal, overlayChildBuilder: _tools, child: Listener(
        onPointerDown: (event) { if (widget.onExplain != null && event.kind == PointerDeviceKind.mouse && event.buttons == kPrimaryMouseButton) { _mouseStart = event.position; _mouseSelecting = false; } },
        onPointerMove: (event) {
          final start = _mouseStart;
          if (start == null || event.kind != PointerDeviceKind.mouse || event.buttons != kPrimaryMouseButton) return;
          if (!_mouseSelecting && (event.position - start).distance > kTouchSlop) { _mouseSelecting = true; _hold(_wordAt(_paragraph.globalToLocal(start))); }
          if (_mouseSelecting && _held != null) {
            final word = _wordAt(_paragraph.globalToLocal(event.position));
            _change([math.min(_first[0], word[0]), math.max(_first[1], word[1])]);
          }
        },
        onPointerUp: (_) { if (_mouseSelecting && _held != null) _store(); _mouseStart = null; _mouseSelecting = false; },
        onPointerCancel: (_) { _mouseStart = null; _mouseSelecting = false; },
        child: GestureDetector(
        onLongPressStart: (details) { Feedback.forLongPress(context); _hold(_wordAt(details.localPosition)); _store(); },
        // Without lifting the finger more words are taken.
        onLongPressMoveUpdate: (details) {
          if (_held == null) return;
          final word = _wordAt(details.localPosition);
          _change([math.min(_first[0], word[0]), math.max(_first[1], word[1])]);
        },
        onLongPressEnd: (_) { if (_held != null) _store(); },
        onTapUp: held == null && widget.marks.red.isEmpty && widget.marks.green.isEmpty ? null : (details) => _tap(details.localPosition),
        child: held == null ? text : CompositedTransformTarget(link: _link, child: text),
      ))),
    );
  }
}

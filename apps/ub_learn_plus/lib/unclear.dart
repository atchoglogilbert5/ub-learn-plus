import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart' as tex;
import 'package:ub_content/ub_content.dart';
import 'package:ub_ui/ub_ui.dart';
import 'look.dart';

/// What a reader marked as not clear in one title or block. The ranges count characters of the ordinary text, and
/// `[0, 1]` marks a whole title, formula or code. Without ranges the mark was undone; that is kept so that it is
/// also undone on the other devices.
typedef Unclear = ({List<List<int>> ranges, String text, int updated});

/// What became clear is stored in the same way under an id of its own, so that former versions can still read the file.
const _clear = 'clear/';
String clearId(String id) => '$_clear$id';
bool isClearId(String id) => id.startsWith(_clear);
/// The title or block of a mark.
String placeOfMark(String id) => isClearId(id) ? id.substring(_clear.length) : id;

/// The marks of one title or block: red is not clear yet, and green is clear now.
typedef Marks = ({List<List<int>> red, List<List<int>> green});
const Marks noMarks = (red: [], green: []);
Map<String, Marks> marksOf(Map<String, Unclear> stored) => {
  for (final id in {for (final MapEntry(:key, :value) in stored.entries) if (value.ranges.isNotEmpty) placeOfMark(key)})
    id: (red: stored[id]?.ranges ?? const [], green: stored[clearId(id)]?.ranges ?? const []),
};
enum Clarity { open, unclear, clear }
Clarity clarityOf(Marks? marks) => marks == null ? Clarity.open : marks.red.isNotEmpty ? Clarity.unclear : marks.green.isNotEmpty ? Clarity.clear : Clarity.open;
/// Everything that was not clear in this place is clear now.
Marks clearNow(Marks marks) => (red: const [], green: joinRanges([...marks.green, ...marks.red]));

/// Only the pages of a lecture are marked by their title. In an exercise course the concepts below it are marked.
String titleId(Lesson lesson) => '${lesson.number}:title';
const workedTitle = 'Worked example';
/// The worked example of a lesson is marked as a whole.
String workedId(Lesson lesson) => '${lesson.number}:worked';
bool isWorkedId(String id) => id.endsWith(':worked');
bool isTitleId(String id) => id.endsWith(':title') || isWorkedId(id);
String lessonOfMark(String id) => id.split(':').first;

/// Reads the marks of a course. Former versions stored only the ranges. Throws if the data is malformed.
Map<String, Unclear> unclearFromJson(Object? json) => {
  for (final MapEntry(:key, :value) in (json as Map<String, dynamic>).entries) key: switch (value) {
    {'ranges': final List ranges, 'text': final String text, 'updatedAt': final int updated} => (ranges: _ranges(ranges), text: text, updated: updated),
    final List ranges => (ranges: _ranges(ranges), text: '', updated: 1),
    _ => throw const FormatException('Invalid mark'),
  },
};
List<List<int>> _ranges(List<dynamic> ranges) => [
  for (final range in ranges) switch (range) {
    [final int start, final int end] when start >= 0 && end > start => [start, end],
    _ => throw const FormatException('Invalid range'),
  },
];
/// Sorted, so that every device writes the same file.
Map<String, dynamic> unclearToJson(Map<String, Unclear> marks) => {
  for (final id in marks.keys.toList()..sort()) id: {'ranges': marks[id]!.ranges, 'text': marks[id]!.text, 'updatedAt': marks[id]!.updated},
};

/// The ordinary text of a paragraph, which the ranges count. Formulas have no characters in it.
String _plain(String text) => [for (final piece in parseInline(text)) if (piece case TextPiece(:final text)) text].join();
/// The words that the ranges mark, one line for each range.
String? _quote(String plain, List<List<int>> ranges) => ranges.any((range) => range[1] > plain.length) ? null
  : [for (final range in ranges) plain.substring(range[0], range[1])].join('\n');

/// The words that are stored with a mark. They find the place again when the theory changes.
String unclearText(Lesson lesson, Block? block, List<List<int>> ranges) => switch (block) {
  null => lesson.title,
  HeadingBlock(:final title) => title,
  // A text that is only a formula has no ordinary words.
  TextBlock(:final text) => _plain(text).trim().isEmpty ? text : _quote(_plain(text), ranges) ?? '',
  MathBlock(:final tex) => tex,
  CodeBlock(:final code) => code,
  TableBlock(:final rows) => rows.first.join(' · '),
  _ => '',
};

/// Where a mark belongs now. A new version of the app may have moved its text to another block of the lesson.
({String id, List<List<int>> ranges})? _placeOf(Lesson lesson, String id, Unclear mark) {
  if (isTitleId(id)) return (id: id, ranges: mark.ranges);
  final blocks = [...lesson.blocks];
  final own = blocks.where((block) => block.id == id).firstOrNull;
  if (own != null && (mark.text.isEmpty || unclearText(lesson, own, mark.ranges) == mark.text)) return (id: id, ranges: mark.ranges);
  if (mark.text.isEmpty) return null;
  for (final block in blocks) {
    if (block is TextBlock) {
      final plain = _plain(block.text), ranges = <List<int>>[];
      for (final words in mark.text.split('\n')) {
        final at = plain.indexOf(words, ranges.lastOrNull?.last ?? 0);
        if (at >= 0) ranges.add([at, at + words.length]);
      }
      if (ranges.length == mark.ranges.length) return (id: block.id, ranges: ranges);
    } else if (unclearText(lesson, block, const []) == mark.text) {
      return (id: block.id, ranges: const [[0, 1]]);
    }
  }
  return null;
}

/// The marks that belong to another place now: the old id, and the new place.
List<({String from, String to, List<List<int>> ranges})> movedMarks(Script script, Map<String, Unclear> marks) => [
  for (final lesson in script.sheets.expand((sheet) => sheet.lessons))
    for (final MapEntry(:key, :value) in marks.entries)
      if (value.ranges.isNotEmpty && lessonOfMark(placeOfMark(key)) == lesson.number)
        if (_placeOf(lesson, placeOfMark(key), value) case (:final id, :final ranges) when id != placeOfMark(key) || '$ranges' != '${value.ranges}')
          (from: key, to: isClearId(key) ? clearId(id) : id, ranges: ranges),
];

/// The ids that the concepts had before version 2.10.1. A text that stood directly below a title with other titles got a
/// title of its own then, with an `i` more in its id, so the marks of the old one count for it. Once such a text is taken out,
/// its marks count for nothing.
final _former = <String, Map<String, HeadingBlock>>{};
Map<String, HeadingBlock> _formerOf(Script script) => _former[script.course.id] ??= {
  for (final lesson in script.sheets.expand((sheet) => sheet.lessons))
    for (final concept in lesson.concepts)
      for (var id = concept.id; id.endsWith('i'); id = id.substring(0, id.length - 1)) id.substring(0, id.length - 1): concept,
};
/// The marks with those of former versions at their new place. The old ones stay, so that nothing is lost on a device
/// with a former version, and a newer mark always wins.
Map<String, Unclear> withConcepts(Script script, Map<String, Unclear> marks) {
  if (marks.isEmpty) return marks;
  final former = _formerOf(script), result = {...marks};
  for (final MapEntry(:key, :value) in marks.entries) {
    if (former[placeOfMark(key)] case final concept?) {
      final id = isClearId(key) ? clearId(concept.id) : concept.id;
      if (value.updated > (marks[id]?.updated ?? 0)) result[id] = (ranges: value.ranges, text: concept.title, updated: value.updated);
    }
  }
  return result;
}

/// A line of the list: where something is not clear, and what.
/// Only [words] of a text stand in quotation marks; anything else is drawn with its formulas.
typedef UnclearEntry = ({String id, String number, String text, bool title, bool math, bool words});

/// Everything that is not clear, in the order of the course.
List<UnclearEntry> unclearEntries(Script script, Map<String, Unclear> marks) => [
  for (final lesson in script.sheets.expand((sheet) => sheet.lessons)) ...[
    if (lesson.page != null && (marks[titleId(lesson)]?.ranges.isNotEmpty ?? false)) (id: titleId(lesson), number: lesson.shown, text: lesson.title, title: true, math: false, words: false),
    ...() {
      final entries = <UnclearEntry>[], found = <String>{};
      var number = lesson.shown;
      for (final block in lesson.blocks) {
        if (block is HeadingBlock) number = '${lesson.number}.${block.position}';
        // The original sheet is the test now and no longer in the lesson.
        if (lesson.worksheetEnglish.contains(block) || lesson.worksheet.contains(block)) { number = lesson.shown; continue; }
        final mark = marks[block.id];
        if (mark == null || mark.ranges.isEmpty || !found.add(block.id)) continue;
        // The mark of a title with other titles counts for the first of them.
        if (block is HeadingBlock && !lesson.concepts.contains(block)) continue;
        final text = unclearText(lesson, block, mark.ranges);
        entries.add((id: block.id, number: number, title: block is HeadingBlock, math: block is MathBlock, words: block is CodeBlock || block is TextBlock && _plain(block.text).trim().isNotEmpty,
          text: block is CodeBlock ? text.trim().split('\n').first : text.replaceAll('\n', ' … ')));
      }
      if (marks[workedId(lesson)]?.ranges.isNotEmpty ?? false) entries.add((id: workedId(lesson), number: lesson.shown, text: workedTitle, title: true, math: false, words: false));
      // Its text is no longer in the lesson. The mark still leads to the lesson.
      for (final MapEntry(:key, :value) in marks.entries) {
        if (value.ranges.isNotEmpty && !isTitleId(key) && lessonOfMark(key) == lesson.number && !found.contains(key)) {
          entries.add((id: key, number: lesson.shown, text: value.text.isEmpty ? lesson.title : value.text.replaceAll('\n', ' … '), title: false, math: false, words: true));
        }
      }
      return entries;
    }(),
  ],
];

/// The background of text that is not clear, and a stronger one while its ends are dragged.
Color unclearColor(bool dark) => dark ? const Color(0xff7f1d1d) : const Color(0xffffc4c4);
Color heldColor(bool dark) => dark ? const Color(0xffb42323) : const Color(0xffff9a9a);
/// The same for text that is clear now.
Color clearColor(bool dark) => dark ? const Color(0xff11492a) : const Color(0xffbbf7d0);
Color heldClearColor(bool dark) => dark ? const Color(0xff15803d) : const Color(0xff86efac);
Color? markColor(Clarity clarity, bool dark) => switch (clarity) {
  Clarity.open => null, Clarity.unclear => unclearColor(dark), Clarity.clear => clearColor(dark),
};

/// Sorted, and as one range where they touch.
List<List<int>> joinRanges(List<List<int>> ranges) {
  final result = <List<int>>[];
  for (final [start, end] in [...ranges]..sort((a, b) => a[0].compareTo(b[0]))) {
    if (result.isNotEmpty && start <= result.last[1]) { result.last[1] = end > result.last[1] ? end : result.last[1]; } else { result.add([start, end]); }
  }
  return result;
}

/// The ranges without everything inside [cut].
List<List<int>> cutRanges(List<List<int>> ranges, List<int> cut) => [
  for (final [start, end] in ranges) ...[
    if (start < cut[0]) [start, math.min(end, cut[0])],
    if (end > cut[1]) [math.max(start, cut[1]), end],
  ],
];

/// Words with a tick before them.
class ClearLabel extends StatelessWidget {
  final String text;
  final Color color;
  final double size;
  const ClearLabel(this.text, {super.key, required this.color, this.size = 13});
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
    Icon(Icons.check_rounded, size: MediaQuery.textScalerOf(context).scale(size + 2), color: color),
    const SizedBox(width: 4),
    Flexible(child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: color, fontSize: size, height: 1.35, fontWeight: FontWeight.w700))),
  ]);
}

/// The dot beside a title. A tap changes it: not clear, clear, and nothing again. Holding it shows the three to choose from.
class ClarityDot extends StatelessWidget {
  final Clarity clarity;
  final ValueChanged<Clarity> onChanged;
  const ClarityDot(this.clarity, this.onChanged, {super.key});
  static const _names = {Clarity.open: 'Not marked', Clarity.unclear: 'Not clear', Clarity.clear: 'Clear'};

  static Widget _dot(Clarity clarity, Look look) => AnimatedContainer(
    duration: const Duration(milliseconds: 250), width: 30, height: 30, alignment: Alignment.center,
    decoration: BoxDecoration(shape: BoxShape.circle, color: switch (clarity) { Clarity.open => null, Clarity.unclear => look.danger, Clarity.clear => look.done },
      border: clarity == Clarity.open ? Border.all(color: look.outline, width: 2) : null),
    child: Icon(clarity == Clarity.clear ? Icons.check_rounded : Icons.priority_high_rounded, size: 18, color: clarity == Clarity.open ? look.muted : look.onAccent),
  );

  Future<void> _choose(BuildContext context) async {
    final look = Look(context), box = context.findRenderObject()! as RenderBox, page = Navigator.of(context).overlay!.context.findRenderObject()! as RenderBox;
    final place = box.localToGlobal(Offset.zero, ancestor: page) & box.size;
    final chosen = await showMenu<Clarity>(
      context: context,
      position: RelativeRect.fromLTRB(place.left, place.bottom, page.size.width - place.right, 0),
      color: look.desktop && look.dark ? Colors.black : look.dark ? const Color(0xff15191e) : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      items: [for (final MapEntry(key: one, value: name) in _names.entries) PopupMenuItem(
        key: ValueKey('choose-${one.name}'), value: one,
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          _dot(one, look), const SizedBox(width: 12),
          Flexible(child: Text(name, style: TextStyle(color: look.ink, fontSize: 16, fontWeight: one == clarity ? FontWeight.w700 : FontWeight.w400))),
        ]),
      )],
    );
    if (chosen != null && chosen != clarity) onChanged(chosen);
  }

  @override
  Widget build(BuildContext context) {
    void next() => onChanged(Clarity.values[(clarity.index + 1) % Clarity.values.length]);
    return Semantics(
      button: true, label: _names[clarity], excludeSemantics: true, onTap: next, onLongPress: () => _choose(context), onLongPressHint: 'choose',
      child: InkWell(onTap: next, mouseCursor: SystemMouseCursors.click, onLongPress: () => _choose(context), customBorder: const StadiumBorder(),
        child: Padding(padding: const EdgeInsets.fromLTRB(12, 5, 4, 5), child: _dot(clarity, Look(context)))),
    );
  }
}

/// Shows what is not clear yet. A tap leads to the place, and the dot changes the mark.
/// [clear] counts everything in the course that is clear now.
Future<void> showUnclear(BuildContext context, {required List<UnclearEntry> entries, required Clarity Function(String id) clarity, required int Function() clear,
  required void Function(String id, Clarity clarity) onChanged, required void Function(UnclearEntry entry) onOpen}) {
  return showModalBottomSheet<void>(
    context: context, isScrollControlled: true, useSafeArea: true, showDragHandle: true,
    backgroundColor: Look(context).desktop && Look(context).dark ? Colors.black : Theme.of(context).brightness == Brightness.dark ? const Color(0xff15191e) : Colors.white,
    builder: (sheet) => StatefulBuilder(builder: (sheet, update) {
      final look = Look(sheet), open = entries.where((entry) => clarity(entry.id) == Clarity.unclear).length;
      // The button stands above the navigation bar of the phone.
      return SafeArea(top: false, child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(sheet).height * .7),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Wrap(alignment: WrapAlignment.spaceBetween, spacing: 16, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
              Semantics(header: true, child: Text('Not clear yet: $open', key: const ValueKey('unclear-title'),
                style: TextStyle(color: look.danger, fontSize: 18, fontWeight: FontWeight.w700))),
              if (clear() case final count when count > 0) ClearLabel('Clear now: $count', color: look.done, size: 15),
            ]),
          ),
          Flexible(child: ListView.separated(
            shrinkWrap: true,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: entries.length,
            separatorBuilder: (_, _) => Divider(color: look.line, height: 1),
            itemBuilder: (_, i) {
              final entry = entries[i], style = TextStyle(color: look.ink, fontSize: 15, height: 1.4, fontWeight: entry.title ? FontWeight.w600 : null);
              return Row(children: [
                Expanded(child: InkWell(
                  key: ValueKey('unclear-${entry.id}'),
                  onTap: () { Navigator.pop(sheet); onOpen(entry); },
                  child: Padding(padding: const EdgeInsets.symmetric(vertical: 11), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(entry.number, style: TextStyle(color: look.muted, fontSize: 13)),
                    // A formula on its own line can hold signs that a formula in a sentence cannot.
                    if (entry.math) Padding(padding: const EdgeInsets.only(top: 4), child: FittedBox(fit: BoxFit.scaleDown, child: tex.Math.tex(entry.text,
                      mathStyle: tex.MathStyle.display, textStyle: TextStyle(fontSize: 17, color: look.ink),
                      onErrorFallback: (_) => Text(entry.text, style: style))))
                    else entry.words ? Text('“${entry.text}”', maxLines: 3, overflow: TextOverflow.ellipsis, style: style) : MathText(entry.text, style: style),
                  ])),
                )),
                ClarityDot(clarity(entry.id), (chosen) { onChanged(entry.id, chosen); update(() {}); }, key: ValueKey('unclear-dot-${entry.id}')),
              ]);
            },
          )),
          Padding(padding: const EdgeInsets.fromLTRB(20, 12, 20, 16), child: StudyButton('Continue reading', () => Navigator.pop(sheet))),
        ]),
      ));
    }),
  );
}

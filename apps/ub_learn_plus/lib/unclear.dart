import 'package:flutter/material.dart';
import 'package:ub_content/ub_content.dart';
import 'package:ub_ui/ub_ui.dart';
import 'look.dart';

/// What a reader marked as not clear in one title or block. The ranges count characters of the ordinary text, and
/// `[0, 1]` marks a whole title, formula or code. Without ranges the mark was undone; that is kept so that it is
/// also undone on the other devices.
typedef Unclear = ({List<List<int>> ranges, String text, int updated});

String titleId(Lesson lesson) => '${lesson.number}:title';
bool isTitleId(String id) => id.endsWith(':title');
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
  TextBlock(:final text) => _quote(_plain(text), ranges) ?? '',
  MathBlock(:final tex) => tex,
  CodeBlock(:final code) => code,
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
      if (value.ranges.isNotEmpty && lessonOfMark(key) == lesson.number)
        if (_placeOf(lesson, key, value) case (:final id, :final ranges) when id != key || '$ranges' != '${value.ranges}') (from: key, to: id, ranges: ranges),
];

/// A line of the list: where something is not clear, and what.
typedef UnclearEntry = ({String id, String number, String text, bool title, bool math});

/// Everything that is not clear, in the order of the course.
List<UnclearEntry> unclearEntries(Script script, Map<String, Unclear> marks) => [
  for (final lesson in script.sheets.expand((sheet) => sheet.lessons)) ...[
    if (marks[titleId(lesson)]?.ranges.isNotEmpty ?? false) (id: titleId(lesson), number: lesson.shown, text: lesson.title, title: true, math: false),
    ...() {
      final entries = <UnclearEntry>[], found = <String>{};
      var number = lesson.shown;
      for (final block in lesson.blocks) {
        if (block is HeadingBlock) number = '${lesson.number}.${block.position}';
        // The theory ends where the worksheet begins.
        if (lesson.worksheetEnglish.contains(block) || lesson.worksheet.contains(block)) number = lesson.shown;
        final mark = marks[block.id];
        if (mark == null || mark.ranges.isEmpty || !found.add(block.id)) continue;
        final text = unclearText(lesson, block, mark.ranges);
        entries.add((id: block.id, number: number, title: block is HeadingBlock, math: block is MathBlock,
          text: block is MathBlock ? '\$$text\$' : block is CodeBlock ? text.trim().split('\n').first : text.replaceAll('\n', ' … ')));
      }
      // Its text is no longer in the lesson. The mark still leads to the lesson.
      for (final MapEntry(:key, :value) in marks.entries) {
        if (value.ranges.isNotEmpty && !isTitleId(key) && lessonOfMark(key) == lesson.number && !found.contains(key)) {
          entries.add((id: key, number: lesson.shown, text: value.text.isEmpty ? lesson.title : value.text.replaceAll('\n', ' … '), title: false, math: false));
        }
      }
      return entries;
    }(),
  ],
];

/// The background of text that is not clear.
Color unclearColor(bool dark) => dark ? const Color(0xff6b1717) : const Color(0xffffd0d0);

/// The switch beside a title.
class UnclearSwitch extends StatelessWidget {
  final bool on;
  final VoidCallback onTap;
  const UnclearSwitch(this.on, this.onTap, {super.key});
  @override
  Widget build(BuildContext context) {
    final look = Look(context), color = on ? look.danger : look.muted;
    return Semantics(
      button: true, toggled: on, label: 'Not clear', excludeSemantics: true, onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 3, 0, 3),
          child: Container(
            constraints: const BoxConstraints(minWidth: 34, minHeight: 26),
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
            decoration: BoxDecoration(color: on ? look.dangerBackground : null, borderRadius: BorderRadius.circular(20),
              border: Border.all(color: on ? color : look.outline)),
            child: Text(on ? '? Not clear' : '?', textAlign: TextAlign.center,
              style: TextStyle(color: color, fontSize: 13, height: 1.35, fontWeight: FontWeight.w600)),
          ),
        ),
      ),
    );
  }
}

/// Shows what is not clear yet. A tap leads to the place, and the switch undoes a mark or sets it again.
Future<void> showUnclear(BuildContext context, {required List<UnclearEntry> entries, required bool Function(String id) isOn,
  required void Function(String id) onSwitch, required void Function(UnclearEntry entry) onOpen}) {
  return showModalBottomSheet<void>(
    context: context, isScrollControlled: true, useSafeArea: true, showDragHandle: true,
    backgroundColor: Theme.of(context).brightness == Brightness.dark ? const Color(0xff15191e) : Colors.white,
    builder: (sheet) => StatefulBuilder(builder: (sheet, update) {
      final look = Look(sheet), open = entries.where((entry) => isOn(entry.id)).length;
      return ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(sheet).height * .7),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Semantics(header: true, child: Text('Not clear yet: $open', key: const ValueKey('unclear-title'),
              style: TextStyle(color: look.danger, fontSize: 18, fontWeight: FontWeight.w700))),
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
                    entry.title || entry.math ? MathText(entry.text, style: style) : Text('“${entry.text}”', maxLines: 3, overflow: TextOverflow.ellipsis, style: style),
                  ])),
                )),
                UnclearSwitch(isOn(entry.id), () { onSwitch(entry.id); update(() {}); }, key: ValueKey('unclear-switch-${entry.id}')),
              ]);
            },
          )),
          Padding(padding: const EdgeInsets.fromLTRB(20, 12, 20, 16), child: StudyButton('Continue reading', () => Navigator.pop(sheet))),
        ]),
      );
    }),
  );
}

import '../script.dart';
import '../figure.dart';
import 'bwl_1.dart';
import 'bwl_2.dart';
import 'bwl_3.dart';
import 'bwl_4.dart';
import 'bwl_5.dart';
import 'bwl_6.dart';
import 'bwl_7.dart';
import 'bwl_8.dart';
import 'bwl_9.dart';
import 'bwl_figures.dart';
import 'vwl_3.dart';
import 'vwl_6.dart';
import 'vwl_8.dart';
import 'vwl_figures.dart';

// Keep the worked examples and explanations in the authoring files for later.
// Neither the reader nor quiz feedback receives those blocks in slide-only mode.
// The drawings do belong to the pages: `4.7:s2` stands behind the block with this id, all others stand at the end of their page.
List<ScriptSheet> slidesOnly(List<ScriptSheet> lectures, Map<String, Figure> figures, Map<int, Map<int, String>> outline, [Map<String, int> lastPoints = const {}]) => [
  for (final unit in lectures) ScriptSheet(unit.title, number: unit.number, _ordered(unit, figures, outline[unit.number]!, lastPoints)),
];

// The pages keep their numbers, under which progress and marks are stored. What the reader shows is their place in the outline.
List<Lesson> _ordered(ScriptSheet unit, Map<String, Figure> figures, Map<int, String> outline, Map<String, int> lastPoints) {
  int pageOf(Lesson lesson) => int.parse(lesson.number.split('.').last);
  final pages = <Lesson>[];
  var topic = 0, inside = 0, alone = false;
  for (final page in unit.lessons) {
    final title = outline[pageOf(page)];
    if (title != null) {
      topic++;
      inside = 0;
      alone = title.isEmpty;
    }
    inside++;
    if (topic == 0 || alone && inside > 1) throw FormatException('No topic for page ${page.number}');
    pages.add(Lesson(
      number: page.number, title: page.title, page: page.page, general: const [], examples: const [],
      place: '${unit.number}.$topic${alone ? '' : '.$inside'}', topic: title == null || alone ? null : ('${unit.number}.$topic', title),
      below: _below(page.slide, lastPoints[page.number]),
      slide: [
        ...page.slide,
        for (final key in figures.keys)
          if (key.startsWith('${page.number}:') && !_atBlock.hasMatch(key)) FigurePlace('${page.number}:s@${key.split(':').last}', key),
      ],
    ));
  }
  if (outline.length != topic) throw FormatException('A topic without a page in unit ${unit.number}');
  return pages;
}

Set<String> _below(List<Block> slide, int? last) {
  final result = <String>{};
  var under = false, count = 0;
  for (final (i, block) in slide.indexed) {
    if (block is! PointBlock) { under = false; continue; }
    count++;
    if (block.text.endsWith(':') && slide.elementAtOrNull(i + 1) is PointBlock) {
      under = true;
    } else if (under) {
      result.add(block.id);
      if (count == last) under = false;
    }
  }
  return result;
}

final _atBlock = RegExp(r':s\d+$');
// The charts of the slides themselves. The other drawings of a unit belong to its worked examples.
Map<String, Figure> _chartsOf(Map<String, Figure> unit) => {for (final MapEntry(:key, :value) in unit.entries) if (_atBlock.hasMatch(key)) key: value};

final bwlFigures = {
  ...bwl1Figures,
  ...bwl2Figures,
  ...bwl3Figures,
  for (final unit in [bwl4Figures, bwl5Figures, bwl6Figures, bwl7Figures, bwl8Figures, bwl9Figures]) ..._chartsOf(unit),
  ...bwlPageFigures,
};
final vwlFigures = {
  for (final unit in [vwl3Figures, vwl6Figures, vwl8Figures]) ..._chartsOf(unit),
  ...vwlPageFigures,
};

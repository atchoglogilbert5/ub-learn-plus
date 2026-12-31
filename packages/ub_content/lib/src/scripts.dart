import 'economics/outline.dart';
import 'economics/bwl_1.dart';
import 'economics/bwl_2.dart';
import 'economics/bwl_3.dart';
import 'economics/bwl_4.dart';
import 'economics/bwl_5.dart';
import 'economics/bwl_6.dart';
import 'economics/bwl_7.dart';
import 'economics/bwl_8.dart';
import 'economics/bwl_9.dart';
import 'economics/vwl_1.dart';
import 'economics/vwl_2.dart';
import 'economics/vwl_3.dart';
import 'economics/vwl_4.dart';
import 'economics/vwl_5.dart';
import 'economics/vwl_6.dart';
import 'economics/vwl_7.dart';
import 'economics/vwl_8.dart';
import 'economics/vwl_10.dart';
import 'economics/lectures.dart';
import 'courses.dart';
import 'databases/script.dart';
import 'figure.dart';
import 'formal_logic/figures.dart';
import 'formal_logic/practice_figures.dart';
import 'formal_logic/matching_examples.dart';
import 'formal_logic/sheets.dart';
import 'formal_logic/theory.dart';
import 'functional_programming/script.dart';
import 'mathematik_1/glossary.dart';
import 'mathematik_1/script.dart';
import 'models.dart';
import 'script.dart';

/// The script of every course with content, by course id.
final Map<String, Script> scripts = {
  for (final script in [
    mathematik1Script,
    functionalProgrammingScript,
    _fromTopics(formalLogic, formalLogicSheets, glossary, {...logicFigures, ...logicPracticeFigures}),
    Script(bwl, slidesOnly([bwl1, bwl2, bwl3, bwl4, bwl5, bwl6, bwl7, bwl8, bwl9], bwlFigures, bwlOutline, bwlLastPoints), const {}, label: 'Einheit', heading: 'Einheit', figures: bwlFigures),
    Script(vwl, slidesOnly([vwl1, vwl2, vwl3, vwl4, vwl5, vwl6, vwl7, vwl8, vwl10], vwlFigures, vwlOutline), const {}, label: 'Termin', heading: 'Termin', figures: vwlFigures),
    databasesScript,
  ]) script.course.id: script,
};

const _logicSheets = 'https://www.math.uni-bielefeld.de/~frettloe/teach/logik';

// Courses whose texts are stored as Topic or StudyTopic.
Script _fromTopics(Course course, List<Sheet> sheets, Map<String, String> glossary, Map<String, Figure> figures,
    [Map<String, List<String>> titles = const {}]) => Script(course, [
  for (final (i, sheet) in sheets.indexed)
    ScriptSheet(sheet.title, number: sheet.number, [
      for (final (j, topic) in sheet.topics.indexed) _lesson('${sectionNumber(sheet, i)}.${j + 1}', topic, titles),
    ]),
], glossary, label: sectionLabel(course), heading: isTheoryOnly(course) ? sectionLabel(course) : 'Übungsblatt', figures: figures);

Lesson _lesson(String number, Topic topic, Map<String, List<String>> titles) {
  Example example(String id, String problem, String solution) =>
    Example([TextBlock('$number:$id:problem', problem)], [TextBlock('$number:$id', solution)]);
  // Only Formal Logic has topics of this kind. Its sheets have four exercises each, numbered from 1 to 44.
  if (topic is StudyTopic) {
    final [sheet, place] = [for (final part in number.split('.')) int.parse(part)];
    final matching = formalLogicExamples[number]!;
    return Lesson(
      number: number, title: topic.title,
      general: parseBlocks('$number:g', logicTheory[number]!),
      examples: [
        ('Example', example('generalExample', topic.generalProblem, topic.generalAnswer)),
        ('Example', example('workedExample', topic.workedProblem, topic.workedAnswer)),
      ],
      worked: Example(parseBlocks('$number:mp', matching.problem), parseBlocks('$number:ms', matching.solution)),
      worksheetLabel: 'Exercise ${(sheet - 1) * 4 + place}',
      worksheetUrl: '$_logicSheets/logic26-${'$sheet'.padLeft(2, '0')}.pdf',
    );
  }
  final general = [for (final (p, text) in topic.body.split('\n\n').indexed) TextBlock('$number:p$p', text)];
  return Lesson(
    number: number, title: topic.title,
    general: titles[number] == null ? general
        : titled(number, [for (final (p, title) in titles[number]!.indexed) (title, [general[p]])]),
    examples: [
      for (final (i, item) in topic.examples.indexed) ('Example', example('example$i', item.problem, item.solution)),
    ],
  );
}

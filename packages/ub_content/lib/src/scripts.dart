import 'courses.dart';
import 'economics/bwl.dart';
import 'economics/glossary.dart';
import 'economics/titles.dart';
import 'economics/vwl.dart';
import 'formal_logic/approaches.dart';
import 'formal_logic/matching_examples.dart';
import 'formal_logic/sheets.dart';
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
    _fromTopics(formalLogic, formalLogicSheets, glossary),
    _fromTopics(bwl, bwlSheets, economicsGlossary, bwlTitles),
    _fromTopics(vwl, vwlSheets, economicsGlossary, vwlTitles),
  ]) script.course.id: script,
};

const _logicSheets = 'https://www.math.uni-bielefeld.de/~frettloe/teach/logik';

// Courses whose texts are stored as Topic or StudyTopic.
Script _fromTopics(Course course, List<Sheet> sheets, Map<String, String> glossary,
    [Map<String, List<String>> titles = const {}]) => Script(course, [
  for (final (i, sheet) in sheets.indexed)
    ScriptSheet(sheet.title, number: sheet.number, [
      for (final (j, topic) in sheet.topics.indexed) _lesson('${sectionNumber(sheet, i)}.${j + 1}', topic, titles),
    ]),
], glossary, label: sectionLabel(course), heading: isTheoryOnly(course) ? sectionLabel(course) : 'Übungsblatt');

Lesson _lesson(String number, Topic topic, Map<String, List<String>> titles) {
  Example example(String id, String problem, String solution) =>
    Example([TextBlock('$number:$id:problem', problem)], [TextBlock('$number:$id', solution)]);
  // Only Formal Logic has topics with a method. Its sheets have four exercises each, numbered from 1 to 44.
  if (topic is StudyTopic) {
    final [sheet, place] = [for (final part in number.split('.')) int.parse(part)];
    final matching = formalLogicExamples[number]!;
    return Lesson(
      number: number, title: topic.title,
      general: [TextBlock('$number:general', topic.body)],
      examples: [
        ('Example', example('generalExample', topic.generalProblem, topic.generalAnswer)),
        ('Example', example('workedExample', topic.workedProblem, topic.workedAnswer)),
      ],
      targeted: [TextBlock('$number:method', topic.method)],
      approach: parseBlocks('$number:a', formalLogicApproaches[number]!),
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

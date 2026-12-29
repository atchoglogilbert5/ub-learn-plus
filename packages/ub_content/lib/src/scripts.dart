import 'courses.dart';
import 'economics/bwl.dart';
import 'economics/glossary.dart';
import 'economics/vwl.dart';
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
    _fromTopics(bwl, bwlSheets, economicsGlossary),
    _fromTopics(vwl, vwlSheets, economicsGlossary),
  ]) script.course.id: script,
};

// Courses whose texts are stored as Topic or StudyTopic.
Script _fromTopics(Course course, List<Sheet> sheets, Map<String, String> glossary) => Script(course, [
  for (final (i, sheet) in sheets.indexed)
    ScriptSheet(sheet.title, number: sheet.number, [
      for (final (j, topic) in sheet.topics.indexed) _lesson('${sectionNumber(sheet, i)}.${j + 1}', topic),
    ]),
], glossary, label: sectionLabel(course), heading: isTheoryOnly(course) ? sectionLabel(course) : 'Übungsblatt');

Lesson _lesson(String number, Topic topic) {
  Example example(String id, String problem, String solution) =>
    Example([TextBlock('$number:$id:problem', problem)], [TextBlock('$number:$id', solution)]);
  if (topic is StudyTopic) {
    return Lesson(
      number: number, title: topic.title,
      general: [TextBlock('$number:general', topic.body)],
      examples: [('Example', example('generalExample', topic.generalProblem, topic.generalAnswer))],
      targeted: [TextBlock('$number:method', topic.method)],
      worked: example('workedExample', topic.workedProblem, topic.workedAnswer),
    );
  }
  return Lesson(
    number: number, title: topic.title,
    general: [for (final (p, text) in topic.body.split('\n\n').indexed) TextBlock('$number:p$p', text)],
    examples: [
      for (final (i, item) in topic.examples.indexed) ('Example', example('example$i', item.problem, item.solution)),
    ],
  );
}

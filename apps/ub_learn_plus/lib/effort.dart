import 'package:ub_content/ub_content.dart';
import 'progress.dart';
import 'progress_store.dart';
import 'unclear.dart';

int _length(Iterable<Block> blocks) => blocks.fold(0, (sum, block) => sum + switch (block) {
  TextBlock(:final text) => text.length,
  MathBlock(:final tex) => tex.length,
  CodeBlock(:final code) => code.length,
  TableBlock(:final rows) => rows.fold(0, (sum, row) => sum + row.join(' ').length),
  HeadingBlock() => 0,
  // A drawing is looked at for about as long as two lines of text are read.
  FigureBlock() || DiagramBlock() => 120,
});

/// The text of every concept and worked example of a course, or of every page of a lecture, by the id of its mark.
Map<String, int> _lengthsOf(Script script) => {
  for (final lesson in script.sheets.expand((sheet) => sheet.lessons))
    if (conceptsOf(script).isEmpty) titleId(lesson): _length(lesson.blocks)
    else ...{
      for (final title in lesson.concepts) title.id: _length(lesson.general.skipWhile((one) => one != title).skip(1).takeWhile((one) => one is! HeadingBlock)),
      if (lesson.worked case final worked?) workedId(lesson): _length([...worked.problem, ...worked.solution]),
    },
};

/// The average concept of all exercise courses. It is the unit of the learning work: a concept with twice as much to read counts as two.
final double _average = () {
  final all = [for (final script in scripts.values) if (conceptsOf(script).isNotEmpty) for (final MapEntry(:key, :value) in _lengthsOf(script).entries) if (!isWorkedId(key)) value];
  return all.fold(0, (sum, one) => sum + one) / all.length;
}();
final _efforts = <String, Map<String, double>>{};

/// How much work a concept, a worked example or a page of a lecture is.
double effortOf(Script script, String id) => (_efforts[script.course.id] ??= {
  for (final MapEntry(:key, :value) in _lengthsOf(script).entries) key: (value / _average).clamp(.5, isWorkedId(key) || isTitleId(key) ? 4.0 : 2.5),
})[id] ?? 1;

/// How much work the answer to a question is. A wrong one is work too, but only half.
double effortOfAnswer(TestItem item) => (item.correct ? 1 : .5) *
  (item.question.program != null ? (item.question.program!.minutes / 1.5).clamp(2.0, 8.0) : item.question.likeSheet ? .6 : .4);

/// What was checked before the work of every hour was stored: the time of each green mark and its effort.
List<(DateTime, double)> workBefore(ProgressStore store, int since) => [
  for (final script in scripts.values) for (final MapEntry(:key, :value) in store.unclear(script.course).entries)
    if (isClearId(key) && value.ranges.isNotEmpty && value.updated > DateTime(2026).millisecondsSinceEpoch && (since == 0 || value.updated < since))
      if (conceptsOf(script).contains(placeOfMark(key))) (DateTime.fromMillisecondsSinceEpoch(value.updated), effortOf(script, placeOfMark(key))),
];

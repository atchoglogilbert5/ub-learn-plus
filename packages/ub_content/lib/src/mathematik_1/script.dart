import '../courses.dart';
import '../models.dart';
import '../script.dart';
import 'exercises.dart';
import 'exercises_english.dart';
import 'figures.dart';
import 'practice_figures.dart';
import 'general_problems.dart';
import 'glossary.dart';
import 'matching_examples.dart';
import 'sheets.dart';
import 'theory.dart';
import 'worked_examples.dart';

/// Mathematics I for the reader, put together from the texts in this folder.
final Script mathematik1Script = Script(mathematik1, [
  for (var i = 0; i < sheets.length; i++)
    ScriptSheet(sheets[i].title, [
      for (var j = 0; j < sheets[i].topics.length; j++) _lesson('${i + 1}.${j + 1}', j + 1, sheets[i].topics[j]),
    ]),
], mathsGlossary, figures: {...mathsFigures, ...mathsPracticeFigures});

Lesson _lesson(String number, int task, Topic topic) {
  final matching = matchingExamples[number]!;
  List<Block> taskText(String id, String text) => [TextBlock('$number:$id',
    text.replaceAllMapped(RegExp(r'\s+\((\d+)\)'), (match) => '\n\n(${match[1]!})'))];
  return Lesson(
    number: number, title: topic.title,
    general: parseBlocks('$number:t', mathsTheory[number]!),
    examples: [('Example', Example(
      [TextBlock('$number:example0:problem', generalProblems[number]!)],
      [TextBlock('$number:example0', workedExamples[number]!.first)],
    ))],
    worked: Example(parseBlocks('$number:mp', matching.problem), parseBlocks('$number:ms', matching.solution)),
    worksheetLabel: 'Aufgabe $task',
    worksheet: taskText('exercise', actualExercises[number]!),
    worksheetEnglish: taskText('exerciseEnglish', englishExercises[number]!),
  );
}

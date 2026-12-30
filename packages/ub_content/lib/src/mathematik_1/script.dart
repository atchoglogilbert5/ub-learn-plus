import '../courses.dart';
import '../models.dart';
import '../script.dart';
import 'detailed_solutions.dart';
import 'exercises.dart';
import 'exercises_english.dart';
import 'extra_theory.dart';
import 'fallback_theory.dart';
import 'formulae.dart';
import 'general_problems.dart';
import 'glossary.dart';
import 'sheets.dart';
import 'tables.dart';
import 'titles.dart';
import 'worked_examples.dart';
import 'worked_truth_tables.dart';

// Which theory paragraphs and formulas aim at the worksheet task.
const _targetFirst = {'1.4','2.2','3.3','3.6','4.6','5.2','5.6','5.7','6.3','7.3','9.1','9.5','10.3'};
const _generalSecond = {'2.4','2.6','3.4','3.5','5.1','5.4','5.5','8.3','8.5','8.7','8.8','9.5'};
bool _isTarget(String number, int index) => index == 0
    ? _targetFirst.contains(number)
    : index == 1 && !_generalSecond.contains(number);
const _targetFormulae = {'1.1:3','1.2:1','1.3:1','1.4:0','1.5:2','1.6:0',
  '2.2:0','2.2:1','3.3:0','3.3:1','3.6:0','4.4:1','4.6:0',
  '5.2:0','5.2:1','5.2:2','5.3:0','5.6:0','5.6:1','5.7:0',
  '6.1:0','6.3:0','6.4:0','6.5:0','6.5:1','7.1:2','7.3:0','7.3:1',
  '8.6:0','8.7:0','8.8:0','9.1:0','9.3:0','9.4:1','9.6:0','10.2:0','10.3:0','10.4:0','10.6:0'};

/// Mathematics I for the reader, put together from the texts in this folder.
final Script mathematik1Script = Script(mathematik1, [
  for (var i = 0; i < sheets.length; i++)
    ScriptSheet(sheets[i].title, [
      for (var j = 0; j < sheets[i].topics.length; j++) _lesson('${i + 1}.${j + 1}', j + 1, sheets[i].topics[j]),
    ]),
], mathsGlossary);

Lesson _lesson(String number, int task, Topic topic) {
  final paragraphs = topic.body.split('\n\n');
  final solution = detailedSolutions[number]!;
  final extra = extraTheory[number];
  final maths = formulae[number] ?? const <String>[];
  // The first paragraph of 8.2 was reworded, so old highlights must not apply.
  final bodyId = number == '8.2' ? '8.2:aligned' : number;
  List<Block> theory(bool target) => [
    for (var p = 0; p < paragraphs.length; p++)
      if (_isTarget(number, p) == target) TextBlock('$bodyId:p$p', paragraphs[p]),
    if (extra != null) TextBlock(target ? '$number:extra1' : '$number:extra0', extra[target ? 1 : 0]),
    if (extra == null && !paragraphs.asMap().keys.any((p) => _isTarget(number, p) == target))
      target
          ? TextBlock('$number:methodFallback', targetedFallback[number] ??
              'Apply the relevant definition to arbitrary objects before substituting particular values. Check counterexamples separately.')
          : TextBlock('$number:generalFallback', generalFallback[number] ?? r'A sentence with exactly one truth value, true or false. Example: $2+2=4$.'),
    for (var f = 0; f < maths.length; f++)
      if (_targetFormulae.contains('$number:$f') == target) MathBlock('$number:f$f', maths[f]),
  ];
  List<Block> task(String id, String text) => [TextBlock('$number:$id',
    text.replaceAllMapped(RegExp(r'\s+\((\d+)\)'), (match) => '\n\n(${match[1]!})'))];
  final general = [
    ...theory(false),
    if (tables[number] != null) TableBlock('$number:table', tables[number]!),
    if (number == '7.1') const FigureBlock('7.1:plane', 'complex plane'),
  ];
  return Lesson(
    number: number, title: topic.title,
    general: theoryTitles[number] == null ? general : titled(number, [
      for (final (title, names) in theoryTitles[number]!)
        (title, [for (final name in names) general.singleWhere((block) => block.id.endsWith(':$name'))]),
    ]),
    examples: [('Example', Example(
      [TextBlock('$number:example0:problem', generalProblems[number]!)],
      [TextBlock('$number:example0', workedExamples[number]!.first)],
    ))],
    targeted: theory(true),
    worked: Example([TextBlock('$number:workedProblem', solution.problem)], [
      for (var k = 0; k < solution.steps.length; k++) ...[
        TextBlock('$number:workedStep$k', solution.steps[k].text),
        if (solution.steps[k].math.isNotEmpty) MathBlock('$number:workedMath$k', solution.steps[k].math),
        if ((number == '1.1' && k == 2) || (number == '1.6' && k == 3))
          TableBlock('$number:workedTable', workedTruthTables[number]!),
      ],
    ]),
    worksheetLabel: 'Aufgabe $task',
    worksheet: task('exercise', actualExercises[number]!),
    worksheetEnglish: task('exerciseEnglish', englishExercises[number]!),
  );
}

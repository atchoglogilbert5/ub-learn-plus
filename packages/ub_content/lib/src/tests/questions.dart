import '../economics/bwl_1.dart';
import '../economics/bwl_2.dart';
import '../economics/bwl_3.dart';
import '../economics/bwl_4.dart';
import '../economics/bwl_5.dart';
import '../economics/bwl_6.dart';
import '../economics/bwl_7.dart';
import '../economics/bwl_8.dart';
import '../economics/bwl_9.dart';
import '../economics/vwl_1.dart';
import '../economics/vwl_2.dart';
import '../economics/vwl_3.dart';
import '../economics/vwl_4.dart';
import '../economics/vwl_5.dart';
import '../economics/vwl_6.dart';
import '../economics/vwl_7.dart';
import '../economics/vwl_8.dart';
import '../economics/vwl_10.dart';
import '../diagram.dart';
import '../figure.dart';
import '../relational.dart';
import '../script.dart';
import 'code_task.dart';
import 'databases_sheets.dart';
import 'figures.dart';
import 'formal_logic_practice.dart';
import 'functional_programming_programs.dart';
import 'functional_programming_sheets.dart';
import 'mathematik_1_sheets.dart';

/// One question of an online test: four options, or an answer to type.
class Question {
  /// The lesson that explains it, for example '1.2'.
  final String lesson;
  /// The title inside the general theory that has the answer: 2 for the title 1.2.2.
  /// Null for the beginning of the lesson, and for a task like the one on a sheet.
  final String? part;
  /// The parts of the Aufgabe on the sheet that are solved in the same way, for example
  /// '(2)' or 'a) (1)'. Empty if the Aufgabe has no parts or the task belongs to all of them.
  final List<String> sheetParts;
  final String text;
  /// Program code below the question.
  final String? code;
  /// An E-R diagram below the question.
  final Diagram? diagram;
  /// A drawing below the question. It shows what the question says, never the answer.
  final Figure? figure;
  /// The correct option comes first; tests show them shuffled. Empty for typed answers.
  final List<String> options;
  /// Every accepted answer to type. The first one is shown as the solution.
  final List<String> typed;
  final String explanation;
  /// A program to write. Then there are no options, and the answer is its code.
  final CodeTask? program;
  /// Whether it is a task like the one with the same number on the exercise sheet.
  final bool likeSheet;
  const Question({required this.lesson, this.part, this.sheetParts = const [], required this.text, this.code, this.diagram, this.figure, this.options = const [],
    this.typed = const [], required this.explanation, this.program, this.likeSheet = false});

  bool get isTyped => typed.isNotEmpty;
  String get solution => program != null ? program!.solution : isTyped ? typed.first : options.first;
  /// The number of the sheet, unit or lecture.
  int get section => int.parse(lesson.split('.').first);
  /// The number of the lesson in its section, which is also the number of the Aufgabe.
  int get task => int.parse(lesson.split('.').last);
  bool accepts(String? answer) => answer != null && (program != null ? program!.check(answer).passed : isTyped
      ? typed.any((one) => _plain(one) == _plain(answer)) : answer == options.first);
}

// 3000, €3,000 and 3.000 € are the same answer, and so are 0.5 and 0,5.
String _plain(String answer) {
  final text = answer.toLowerCase().replaceAll(RegExp(r'[\s€%]|euros?|percent'), '').replaceAll('−', '-');
  if (RegExp(r'^-?[1-9]\d{0,2}([.,]\d{3})+$').hasMatch(text)) return text.replaceAll(RegExp('[.,]'), '');
  final number = num.tryParse(text.replaceAll(',', '.'));
  if (number == null) return text;
  return number == number.roundToDouble() ? '${number.round()}' : '$number';
}

/// Reads questions separated by blank lines:
///
///     # 1.2.3            the lesson that explains it, and the title inside its general theory;
///                        1.2 alone is the lesson as a whole
///     # 1.2 (3)          a task like part (3) of the Aufgabe on the sheet; several parts
///                        are separated by a semicolon, and 1.2 alone is the whole Aufgabe
///     ? question         maths between dollar signs, code between backticks;
///                        code of its own follows between ``` lines, an E-R diagram between ```er and ```
///     @ name             the name of a drawing for the question, see questionFigures
///     + correct option
///     - wrong option     three times
///     = 8 | eight        instead of the options: the answers to type
///     ! explanation      must not name an option by its place, as they are shuffled
List<Question> parseQuestions(String source, {bool likeSheet = false}) => [
  for (final block in relational(source).trim().split(RegExp(r'\n\s*\n'))) _parse(block, likeSheet),
];

Question _parse(String block, bool likeSheet) {
  String? lesson, text, explanation;
  Figure? figure;
  final correct = <String>[], wrong = <String>[], typed = <String>[], code = <String>[];
  var inCode = false, isDiagram = false;
  for (final line in block.split('\n')) {
    if (line == '```' || line == '```er' && !inCode) {
      inCode = !inCode;
      isDiagram |= line == '```er';
      continue;
    }
    if (inCode) { code.add(line); continue; }
    if (line.length < 3 || line[1] != ' ') throw FormatException('Unknown line in a question', line);
    final value = line.substring(2).trim();
    switch (line[0]) {
      case '#' when lesson == null: lesson = value;
      case '?' when text == null: text = value;
      case '@' when figure == null: figure = questionFigures[value] ?? (throw FormatException('Unknown drawing', value));
      case '+' when correct.isEmpty: correct.add(value);
      case '-': wrong.add(value);
      case '=' when typed.isEmpty: typed.addAll(value.split(' | ').map((one) => one.trim()));
      case '!' when explanation == null: explanation = value;
      default: throw FormatException('Unknown or repeated line in a question', line);
    }
  }
  final complete = !inCode && lesson != null && text != null && explanation != null &&
    (typed.isEmpty ? correct.length == 1 && wrong.length == 3 : correct.isEmpty && wrong.isEmpty);
  if (!complete) throw FormatException('Incomplete question', block);
  final place = RegExp(likeSheet ? r'^(\d+\.\d+)(?: (.+))?$' : r'^(\d+\.\d+)(?:\.(\d+))?$').firstMatch(lesson);
  if (place == null) throw FormatException('Unknown lesson in a question', lesson);
  return Question(lesson: place[1]!, part: likeSheet ? null : place[2],
    sheetParts: likeSheet ? place[2]?.split('; ') ?? const [] : const [], text: text,
    code: code.isEmpty || isDiagram ? null : code.join('\n'), diagram: isDiagram ? Diagram.parse(code.join('\n')) : null, figure: figure,
    options: [...correct, ...wrong], typed: typed, explanation: explanation, likeSheet: likeSheet);
}

/// Puts each program behind the other questions of its Aufgabe.
List<Question> _withPrograms(List<Question> all, String programs) {
  final result = [...all];
  for (final (:place, :title, :explanation, :task) in parseCodeTasks(programs)) {
    final [lesson, ...parts] = place.split(' ');
    final question = Question(lesson: lesson, sheetParts: parts.isEmpty ? const [] : parts.join(' ').split('; '), text: title, explanation: explanation, program: task, likeSheet: true);
    result.insert(result.lastIndexWhere((q) => q.lesson == lesson) + 1, question);
  }
  return result;
}

/// The test questions of every course with content, by course id. Where a course has
/// exercise sheets, they are only tasks like those: together all parts of all sheets.
final Map<String, List<Question>> questions = {
  'mathematik_1': parseQuestions(mathematik1SheetQuestions, likeSheet: true),
  'functional_programming': _withPrograms(parseQuestions(functionalProgrammingSheetQuestions, likeSheet: true), functionalProgrammingPrograms),
  'formal_logic': parseQuestions(formalLogicPracticeQuestions, likeSheet: true),
  'bwl': parseQuestions([bwl1Questions, bwl2Questions, bwl3Questions, bwl4Questions, bwl5Questions, bwl6Questions, bwl7Questions, bwl8Questions, bwl9Questions].join('\n')),
  'vwl': parseQuestions([vwl1Questions, vwl2Questions, vwl3Questions, vwl4Questions, vwl5Questions, vwl6Questions, vwl7Questions, vwl8Questions, vwl10Questions].join('\n')),
  'databases': parseQuestions(databasesSheetQuestions, likeSheet: true),
};

/// Where the script answers a question: a title of the general theory, or the
/// practice, which is like the task on the sheet.
/// Without a block it is the beginning of the lesson.
({Lesson lesson, String title, String? block}) placeOf(Script script, Question question) {
  final lesson = lessonOf(script, question.lesson);
  final number = lesson.number;
  final part = question.part;
  if (question.likeSheet) return (lesson: lesson, title: '$number Practice', block: lesson.worked!.problem.first.id);
  if (part == null) return (lesson: lesson, title: '$number ${lesson.title}', block: null);
  final heading = lesson.general.whereType<HeadingBlock>().firstWhere((one) => '${one.position}' == part);
  return (lesson: lesson, title: '$number.$part ${heading.title}', block: heading.id);
}

Lesson lessonOf(Script script, String number) =>
  script.sheets.expand((sheet) => sheet.lessons).firstWhere((one) => one.number == number);

/// The drawing that helps to understand the answer: the one at the place of [placeOf],
/// or else one of the same lesson. Null if the lesson has none.
Figure? figureOf(Script script, Question question) {
  final (:lesson, title: _, :block) = placeOf(script, question);
  final near = question.likeSheet ? [...lesson.worked!.problem, ...lesson.worked!.solution]
    : lesson.general.skip(block == null ? 0 : lesson.general.indexWhere((one) => one.id == block) + 1).takeWhile((one) => one is! HeadingBlock);
  final examples = [for (final (_, example) in lesson.examples) ...[...example.problem, ...example.solution]];
  return [...near, ...examples, ...lesson.slide, ...lesson.general].whereType<FigureBlock>().firstOrNull?.figure;
}

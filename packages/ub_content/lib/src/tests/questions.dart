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
import 'formal_logic_sheets.dart';
import 'functional_programming_programs.dart';
import 'functional_programming_sheets.dart';
import 'mathematik_1_sheets.dart';

/// One question of an online test: four options, or an answer to type.
class Question {
  /// The lesson that explains it, for example '1.2'.
  final String lesson;
  /// The title of the general theory that helps with it, for example '1.2.2'. It can stand in another lesson.
  /// Null for the beginning of the lesson.
  final String? theory;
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
  const Question({required this.lesson, this.theory, this.sheetParts = const [], required this.text, this.code, this.diagram, this.figure, this.options = const [],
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
///                        are separated by a semicolon, and 1.2 alone is the whole Aufgabe;
///                        behind > stands the title of the theory that helps: # 1.2 (3) > 1.1.4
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
  final place = RegExp(likeSheet ? r'^(\d+\.\d+)(?: ([^>]+?))?(?: > ([\d.]+))?$' : r'^(\d+\.\d+)(?:\.\d+)?$').firstMatch(lesson);
  if (place == null) throw FormatException('Unknown lesson in a question', lesson);
  return Question(lesson: place[1]!, theory: likeSheet ? place[3] : lesson == place[1] ? null : lesson,
    sheetParts: likeSheet ? place[2]?.split('; ') ?? const [] : const [], text: text,
    code: code.isEmpty || isDiagram ? null : code.join('\n'), diagram: isDiagram ? Diagram.parse(code.join('\n')) : null, figure: figure,
    options: [...correct, ...wrong], typed: typed, explanation: explanation, likeSheet: likeSheet);
}

Question _program(({String place, String title, String explanation, CodeTask task}) one) {
  final [own, theory] = one.place.split(' > ');
  final [lesson, ...parts] = own.split(' ');
  return Question(lesson: lesson, theory: theory, sheetParts: parts.isEmpty ? const [] : parts.join(' ').split('; '), text: one.title,
    explanation: one.explanation, program: one.task, likeSheet: true);
}

/// Questions and programs in one text, in the order of the sheet.
List<Question> _mixed(String source) => [
  for (final block in source.trim().split(RegExp(r'\n\n(?=# )')))
    ...block.contains('\n```solution\n') ? parseCodeTasks(block).map(_program) : parseQuestions(block, likeSheet: true),
];

/// Programs to practise in the course, by course id. They are like the ones on the sheets, which stand only in the tests.
final Map<String, List<Question>> practicePrograms = {
  'functional_programming': [...parseCodeTasks(functionalProgrammingPrograms).map(_program)],
};

/// The test questions of every course with content, by course id. Where a course has
/// exercise sheets, they are the tasks of those: all parts of all sheets, in their order.
final Map<String, List<Question>> questions = {
  'mathematik_1': parseQuestions(mathematik1SheetQuestions, likeSheet: true),
  'functional_programming': _mixed(functionalProgrammingSheetQuestions),
  'formal_logic': parseQuestions(formalLogicSheetQuestions, likeSheet: true),
  'bwl': parseQuestions([bwl1Questions, bwl2Questions, bwl3Questions, bwl4Questions, bwl5Questions, bwl6Questions, bwl7Questions, bwl8Questions, bwl9Questions].join('\n')),
  'vwl': parseQuestions([vwl1Questions, vwl2Questions, vwl3Questions, vwl4Questions, vwl5Questions, vwl6Questions, vwl7Questions, vwl8Questions, vwl10Questions].join('\n')),
  'databases': parseQuestions(databasesSheetQuestions, likeSheet: true),
};

/// Where the general theory helps with a question. Without a block it is the beginning of the lesson.
({Lesson lesson, String title, String? block}) placeOf(Script script, Question question) {
  final number = question.theory ?? question.lesson;
  final [section, task, ...position] = number.split('.');
  final lesson = lessonOf(script, '$section.$task');
  if (position.isEmpty) return (lesson: lesson, title: '$number ${lesson.title}', block: null);
  final heading = lesson.general.whereType<HeadingBlock>().firstWhere((one) => one.position == position.join('.'));
  return (lesson: lesson, title: '$number ${heading.title}', block: heading.id);
}

Lesson lessonOf(Script script, String number) =>
  script.sheets.expand((sheet) => sheet.lessons).firstWhere((one) => one.number == number);

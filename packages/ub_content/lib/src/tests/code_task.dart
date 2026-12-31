import '../../haskell.dart';

/// One call that a program must answer in the right way.
class CodeCheck {
  final String call, input, wanted;
  const CodeCheck(this.call, this.input, this.wanted);
}
/// Something that a function must use, or must not use. [sign] is a name or a sign of [HaskellProgram.usesOf].
class CodeRule {
  final String function, sign, text;
  final bool wanted;
  const CodeRule(this.function, this.sign, this.text, {required this.wanted});
}
/// How one check of a program went.
class CheckRun {
  final CodeCheck check;
  final RunResult result;
  CheckRun(this.check, this.result);
  String get got => _clean(result.output);
  bool get right => result.error == null && !result.waits && got == _clean(check.wanted);
  static String _clean(String text) => text.split('\n').map((line) => line.trimRight()).join('\n').trimRight();
}
/// The result for one program: a mistake in the code, or the checks and the rules it breaks.
class CodeResult {
  final HaskellError? error;
  final List<CheckRun> runs;
  final List<CodeRule> broken;
  const CodeResult(this.runs, this.broken, [this.error]);
  bool get passed => error == null && broken.isEmpty && runs.every((run) => run.right);
}

/// A program to write in a test.
class CodeTask {
  final List<String> details;
  /// Code that can be used but not seen as own work, the code the editor begins with, and a model solution.
  final String given, start, solution;
  final List<CodeCheck> checks;
  final List<CodeRule> rules;
  final int minutes;
  const CodeTask({required this.details, required this.given, required this.start, required this.solution,
    required this.checks, required this.rules, required this.minutes});

  static final _known = <(CodeTask, String), CodeResult>{};
  /// The result if this code has already been checked.
  CodeResult? known(String code) => _known[(this, code)];
  void remember(String code, CodeResult result) {
    if (_known.length > 200) _known.clear();
    _known[(this, code)] = result;
  }
  /// Checks the code. An endless program needs up to a second, so the app does this in the background.
  CodeResult check(String code) {
    if (known(code) case final result?) return result;
    final result = _check(code);
    remember(code, result);
    return result;
  }
  CodeResult _check(String code) {
    final HaskellProgram program;
    try { program = HaskellProgram(code, given: given); } on HaskellError catch (e) { return CodeResult(const [], const [], e); }
    final runs = <CheckRun>[];
    var steps = 1000000;
    for (final one in checks) {
      final result = program.run(one.call, input: one.input, steps: steps);
      // After an endless call the other calls get less time, so that the answer comes soon.
      if (result.error?.message.startsWith('Stopped') ?? false) steps = 100000;
      runs.add(CheckRun(one, result));
    }
    return CodeResult(runs, [for (final rule in rules) if (program.usesOf(rule.function).contains(rule.sign) != rule.wanted) rule]);
  }
  /// Whether something was written.
  bool changed(String? code) => code != null && code.trim().isNotEmpty && code.trim() != start.trim();
}

/// Reads programs, each with the place that a question has too:
///
///     # 1.4 b); c) > 1.4.4 | 4   the Aufgabe, its parts, the title of the theory that helps, and the minutes for it
///     ? title                 one sentence
///     . detail                as many as needed
///     ```given, ```start and ```solution hold code, up to ```
///     > call                  what is run
///     < line|line             what is typed while it runs
///     = output                as many lines as it prints
///     + f sign | text         f must use the sign
///     - f sign | text         f must not use it
///     ! explanation
List<({String place, String title, String explanation, CodeTask task})> parseCodeTasks(String source) => [
  for (final block in source.trim().split(RegExp(r'\n\n(?=# )'))) _parse(block),
];
({String place, String title, String explanation, CodeTask task}) _parse(String block) {
  final code = <String, String>{'given': ''}, details = <String>[], checks = <CodeCheck>[], rules = <CodeRule>[];
  var place = '', title = '', explanation = '', minutes = 0;
  String? open;
  final lines = <String>[];
  for (final line in block.split('\n')) {
    if (open != null) {
      if (line == '```') { code[open] = lines.join('\n'); lines.clear(); open = null; } else { lines.add(line); }
      continue;
    }
    if (line.startsWith('```')) { open = line.substring(3); continue; }
    if (line.isEmpty) throw FormatException('Empty line in a program', block);
    final text = line.length < 3 ? '' : line.substring(2);
    switch (line[0]) {
      case '#': final [a, b] = text.split(' | '); place = a; minutes = int.parse(b);
      case '?': title = text;
      case '.': details.add(text);
      case '>': checks.add(CodeCheck(text, '', ''));
      case '<': checks.add(CodeCheck(checks.removeLast().call, '${text.replaceAll('|', '\n')}\n', ''));
      case '=': final last = checks.removeLast(); checks.add(CodeCheck(last.call, last.input, '${last.wanted}$text\n'));
      case '+' || '-':
        final [use, say] = text.split(' | ');
        final [function, sign] = use.split(' ');
        rules.add(CodeRule(function, sign, say, wanted: line[0] == '+'));
      case '!': explanation = text;
      default: throw FormatException('Unknown line in a program', line);
    }
  }
  return (place: place, title: title, explanation: explanation, task: CodeTask(details: details, given: code['given']!, start: code['start']!,
    solution: code['solution']!, checks: checks, rules: rules, minutes: minutes));
}

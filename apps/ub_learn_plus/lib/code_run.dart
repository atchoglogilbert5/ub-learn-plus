import 'dart:io';
import 'dart:isolate';
import 'package:flutter/material.dart';
import 'package:ub_content/haskell.dart';
import 'package:ub_content/ub_content.dart';
import 'package:ub_ui/ub_ui.dart';
import 'look.dart';
import 'progress.dart';

/// Programs run beside the app, so that an endless one does not stop the screen.
/// Widget tests cannot wait for that and run them directly.
@visibleForTesting
bool runBeside = !Platform.environment.containsKey('FLUTTER_TEST');
Future<T> _beside<T>(T Function() work) => runBeside ? Isolate.run(work) : Future.value(work());

/// Runs [call] with the program, or gives the mistake in the program.
Future<RunResult> runCode(String code, String given, String call, String input) => _beside(() => _run(code, given, call, input));
RunResult _run(String code, String given, String call, String input) {
  try { return HaskellProgram(code, given: given).run(call, input: input); } on HaskellError catch (e) { return RunResult(const [], error: e); }
}
Future<List<String>> knownNames() => _beside(() => HaskellProgram.knownNames);

Future<CodeResult> checkCode(CodeTask task, String code) async {
  if (task.known(code) case final result?) return result;
  final result = await _checked(task, code);
  task.remember(code, result);
  return result;
}
Future<CodeResult> _checked(CodeTask task, String code) => _beside(() => task.check(code));

/// Whether a program of the test still has to be checked.
bool toCheck(TestItem item) => item.question.program != null && item.answered && item.question.program!.known(item.answer!) == null;
Future<void> checkPrograms(Iterable<TestItem> items) async {
  for (final item in items.where(toCheck).toList()) { await checkCode(item.question.program!, item.answer!); }
}

/// What the check of a program found: the mistake in the code, or each call with its result.
class CodeResultView extends StatelessWidget {
  final CodeResult result;
  const CodeResultView(this.result, {super.key});
  @override
  Widget build(BuildContext context) {
    final look = Look(context);
    final small = TextStyle(color: look.ink, fontSize: 15, height: 1.4);
    final code = TextStyle(color: look.ink, fontFamily: codeFont, fontFeatures: codeFeatures, fontSize: 13.5, height: 1.5);
    Widget row(bool good, Widget child) => Padding(padding: const EdgeInsets.only(bottom: 10), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(good ? Icons.check_circle : Icons.cancel, size: 20, color: good ? look.done : look.danger, semanticLabel: good ? 'Right' : 'Wrong'),
      const SizedBox(width: 10),
      Expanded(child: child),
    ]));
    Widget part(String name, String text, {Color? color}) => Padding(padding: const EdgeInsets.only(top: 2), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(width: MediaQuery.textScalerOf(context).scale(62), child: Text(name, style: small.copyWith(color: look.muted, fontSize: 13.5))),
      Expanded(child: Text(text, style: code.copyWith(color: color))),
    ]));
    if (result.error case final error?) return row(false, Text('$error', style: small));
    // A right call is only one line. A wrong one says what was expected.
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (final rule in result.broken) row(false, MathText(rule.text, style: small)),
      for (final run in result.runs) row(run.right, Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(run.check.call, style: code.copyWith(fontWeight: FontWeight.w600)),
        if (!run.right) ...[
          if (run.check.input.isNotEmpty) part('Typed', run.check.input.trimRight().replaceAll('\n', ' ⏎ ')),
          part('Wanted', run.check.wanted.trimRight()),
          if (run.got.isNotEmpty || run.result.error == null && !run.result.waits) part('Yours', run.got.isEmpty ? 'nothing' : run.got, color: look.danger),
          if (run.result.error case final error?) Text('$error', style: small.copyWith(color: look.danger)),
          if (run.result.waits) Text('The program still waits for input.', style: small.copyWith(color: look.danger)),
        ],
      ])),
    ]);
  }
}

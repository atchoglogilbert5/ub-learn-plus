import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ub_content/ub_content.dart';
import 'package:ub_learn_plus/code_run.dart';
import 'package:ub_learn_plus/code_screen.dart';
import 'package:ub_learn_plus/code_typing.dart';
import 'package:ub_learn_plus/progress.dart';
import 'package:ub_learn_plus/progress_store.dart';
import 'package:ub_learn_plus/tests.dart';

final script = scripts['functional_programming']!;
final programs = questions['functional_programming']!.where((q) => q.program != null).toList();
Question program(String lesson, [int at = 0]) => programs.where((q) => q.lesson == lesson).elementAt(at);

void phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

/// Types text sign by sign, as on a keyboard. ⌫ is Backspace.
String typed(String start, String signs) {
  final code = CodeController(start)..selection = TextSelection.collapsed(offset: start.length);
  for (final sign in signs.split('')) {
    final before = code.value, at = before.selection.start;
    final next = sign == '⌫' ? TextEditingValue(text: before.text.replaceRange(at - 1, at, ''), selection: TextSelection.collapsed(offset: at - 1))
      : TextEditingValue(text: before.text.replaceRange(at, before.selection.end, sign), selection: TextSelection.collapsed(offset: at + 1));
    code.value = const CodeTyping().formatEditUpdate(before, next);
  }
  return code.text.replaceRange(code.selection.start, code.selection.start, '^');
}

Finder get editor => find.byKey(const ValueKey('code-editor'));
Finder get call => find.byKey(const ValueKey('code-call'));
String console(WidgetTester tester) => tester.widgetList<RichText>(find.byType(RichText)).map((t) => t.text.toPlainText()).where((t) => t.contains('ghci> ') && t.contains('\n')).join();

Future<void> open(WidgetTester tester, Question question, {bool practice = false, String? code, ValueChanged<String>? onChanged, Brightness brightness = Brightness.light}) async {
  await tester.pumpWidget(MaterialApp(debugShowCheckedModeBanner: false, theme: ThemeData(brightness: brightness), home: CodeScreen(title: 'Program ${question.lesson}', question: question,
    code: code ?? question.program!.start, onChanged: onChanged ?? (_) {}, practice: practice)));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({startedKeyFor(functionalProgramming): true});
    ProgressStore.useMemory();
  });

  test('a new line is indented where the code needs it', () {
    expect(typed('', 'f x =\n'), 'f x =\n  ^');
    expect(typed('', 'f :: Int\n'), 'f :: Int\n^');
    expect(typed('', 'f x\n| x > 0 = 1\n'), 'f x\n  | x > 0 = 1\n  ^');
    expect(typed('', 'f = do\nprint 1\n'), 'f = do\n  print 1\n  ^');
    expect(typed('  y <- g\n', ''), '  y <- g\n^');
    expect(typed('f x = case x of', '\n1 ->\n'), 'f x = case x of\n  1 ->\n    ^');
    expect(typed('f x = y', '\n'), 'f x = y\n^');
    expect(typed('  if x', '\n'), '  if x\n  ^');
    expect(typed('data A', '\n= B\n'), 'data A\n  = B\n  ^');
    // Enter on an empty line, and Backspace, lead back to the left.
    expect(typed('f = do\n  print 1', '\n\n'), 'f = do\n  print 1\n\n^');
    expect(typed('f = do\n  print 1', '\n⌫'), 'f = do\n  print 1\n^');
    expect(typed('x == 1 =', '\n'), 'x == 1 =\n  ^');
    expect(typed('  x ==', '\n'), '  x ==\n  ^');
  });
  test('brackets and quotes are closed, but not twice and not in names or texts', () {
    expect(typed('', 'f (x'), 'f (x^)');
    expect(typed('', 'f (x)'), 'f (x)^');
    expect(typed('', 'f [(1'), 'f [(1^)]');
    expect(typed('', 'f [(1,2)]'), 'f [(1,2)]^');
    expect(typed('', '"a"'), '"a"^');
    expect(typed('', '"it\'s (ok"'), '"it\'s (ok"^');
    expect(typed('', "xs' = 'a'"), "xs' = 'a'^");
    expect(typed('', "'\\n'"), "'\\n'^");
    expect(typed('', '(⌫'), '^');
    expect(typed('', 'x (y⌫⌫'), 'x ^');
    expect(typed('f x', ')'), 'f x)^');
    expect(typed('', 'f “a”'), 'f "a"^');
    // Every solution can be typed sign by sign, without a sign too many.
    for (final question in programs) {
      final code = question.program!.solution.split('\n').map((line) => line.trimLeft()).join('\n');
      String plain(String text) => text.replaceAll(RegExp(r'\s'), '');
      expect(plain(typed('', code)), '${plain(code)}^');
    }
  });
  test('lines are moved with the two keys, and names are completed', () {
    final code = CodeController('a\nb\nc')..selection = const TextSelection(baseOffset: 2, extentOffset: 5);
    code.indent(left: false);
    expect(code.text, 'a\n  b\n  c');
    code..indent(left: true)..indent(left: true);
    expect(code.text, 'a\nb\nc');
    code..text = 'f = fol'..selection = const TextSelection.collapsed(offset: 7);
    expect(code.started, 'fol');
    code..complete('foldr')..type(' ')..type('(');
    expect((code.text, code.selection.start), ('f = foldr ()', 11));
  });

  testWidgets('the editor writes, indents, completes and runs a program', (tester) async {
    phone(tester);
    var saved = '';
    await open(tester, program('2.2'), onChanged: (code) => saved = code);
    tester.view.viewInsets = const FakeViewPadding(bottom: 900);
    await tester.showKeyboard(editor);
    await tester.pumpAndSettle();
    await tester.enterText(editor, 'twice :: Int -> Int\ntwice x = x * 2\nresult = tw');
    await tester.pumpAndSettle();
    expect(find.byTooltip('Undo'), findsOneWidget);
    await tester.tap(find.text('twice'));
    await tester.pump();
    expect(saved, isNot(contains('result = twice')));
    await tester.tap(find.text('('));
    await tester.pump(const Duration(milliseconds: 500));
    expect(saved, endsWith('result = twice()'));
    // The keys do not close the keyboard.
    expect(tester.widget<TextField>(editor).focusNode!.hasFocus, isTrue);
    await tester.enterText(editor, 'twice :: Int -> Int\ntwice x = x * 2');
    tester.view.viewInsets = FakeViewPadding.zero;
    await tester.tap(find.text('Run'));
    await tester.pumpAndSettle();
    expect(console(tester), contains('not defined'));
    await tester.enterText(call, 'map twice [1..3]');
    await tester.testTextInput.receiveAction(TextInputAction.go);
    await tester.pumpAndSettle();
    expect(console(tester), contains('[2,4,6]'));
    // The line of a mistake is marked.
    await tester.enterText(editor, 'twice :: Int -> Int\ntwice x = y');
    await tester.tap(find.text('Run'));
    await tester.pumpAndSettle();
    expect(console(tester), contains('Line 2'));
    expect((tester.widget<TextField>(editor).controller! as CodeController).wrongLine, 2);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('a program can ask for input in the console', (tester) async {
    phone(tester);
    final question = program('5.5');
    await open(tester, question, code: question.program!.solution);
    await tester.tap(find.text('Run'));
    await tester.pumpAndSettle();
    expect(console(tester), contains('Gib ein geheimes Wort ein:'));
    for (final line in ['ab', '3', 'b', 'a']) {
      expect(find.text('Input '), findsOneWidget);
      await tester.enterText(call, line);
      await tester.testTextInput.receiveAction(TextInputAction.go);
      await tester.pumpAndSettle();
    }
    expect(console(tester), allOf(contains('--'), contains('-b'), contains('Gewonnen nach 2 Versuchen!')));
    expect(find.text('Input '), findsNothing);
    expect(tester.widget<TextField>(call).controller!.text, 'hangman');
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('practice checks a program and shows a solution', (tester) async {
    phone(tester);
    final question = program('4.4');
    await open(tester, question, practice: true);
    await tester.tap(find.text('Check'));
    await tester.pumpAndSettle();
    expect(find.text('Not right yet'), findsOneWidget);
    await tester.enterText(editor, question.program!.solution);
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    tester.widget<TextField>(editor).focusNode!.unfocus();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Check'));
    await tester.pumpAndSettle();
    expect(find.text('All checks passed'), findsOneWidget);
    await tester.tap(find.text('Solution'));
    await tester.pumpAndSettle();
    expect(find.text('One possible solution'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a program is written, kept and checked in a test', (tester) async {
    phone(tester);
    final store = await ProgressStore.open(), question = program('1.6');
    Future<TestState> show({RunningTest? run}) async {
      final state = TestState()..open = true..run = run;
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: SingleChildScrollView(child: TestPanel(script, 1, store, state, key: UniqueKey(), started: true, onScore: () {})))));
      await tester.pump();
      return state;
    }
    Future<void> press(Finder finder) async { await tester.ensureVisible(finder); await tester.pump(const Duration(milliseconds: 400)); await tester.tap(finder); await tester.pump(); await tester.pump(const Duration(milliseconds: 600)); }
    await show(run: RunningTest(1, DateTime.now().add(const Duration(minutes: 9)), [TestItem(question, const []), TestItem(program('1.5'), const [])]));
    expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Check answer')).onPressed, isNull);
    await press(find.text('Write the program'));
    expect(find.text('8:59').evaluate().length + find.text('8:58').evaluate().length, greaterThan(0));
    await tester.enterText(editor, question.program!.solution);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.byType(BackButton));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    // The app is closed and opened again.
    final state = await show();
    expect(state.run!.items.first.answer, question.program!.solution);
    await press(find.text('Check answer'));
    expect(find.text('Correct'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsNWidgets(question.program!.checks.length));
    await press(find.text('Next question'));
    // The time runs out while the editor is open.
    await press(find.text('Write the program'));
    state.run!.end = DateTime.now();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.byType(CodeScreen), findsNothing);
    expect(find.text('Time is up. 1 of 2 correct'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('programs run beside the app, so the screen does not stop', (tester) async {
    await tester.runAsync(() async {
      runBeside = true;
      final task = program('5.3').program!;
      expect((await checkCode(task, task.solution)).passed, isTrue);
      expect((await runCode('f x = f (x + 1)', '', 'f 1', '')).error!.message, contains('too long'));
      expect((await runCode('s 0 = 0\ns n = n + s (n - 1)', '', 's 1000', '')).output, '500500\n');
      expect(await knownNames(), containsAll(['foldr', 'putStrLn', 'where']));
      runBeside = false;
    });
  });

  testWidgets('the editor fits on a small phone with large text and an open keyboard', (tester) async {
    tester.view.physicalSize = const Size(960, 1920);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    for (final brightness in Brightness.values) {
      for (final lesson in ['1.4', '4.1', '5.5']) {
        await open(tester, program(lesson), practice: true, brightness: brightness);
        expect(tester.takeException(), isNull);
        await tester.tap(find.text('Check'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        tester.view.viewInsets = const FakeViewPadding(bottom: 870);
        await tester.showKeyboard(editor);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        tester.widget<TextField>(editor).focusNode!.unfocus();
        await tester.pumpAndSettle();
        await tester.showKeyboard(call);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        tester.view.viewInsets = FakeViewPadding.zero;
        await tester.pumpWidget(const SizedBox.shrink());
      }
    }
  });
}

import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ub_content/ub_content.dart';
import 'package:ub_learn_plus/figure_view.dart';
import 'package:ub_learn_plus/look.dart';
import 'package:ub_learn_plus/main.dart';
import 'package:ub_learn_plus/pads.dart';
import 'package:ub_learn_plus/progress.dart';
import 'package:ub_learn_plus/progress_store.dart';
import 'package:ub_learn_plus/reader.dart';
import 'package:ub_learn_plus/status.dart';
import 'package:ub_learn_plus/tests.dart';
import 'package:ub_learn_plus/unclear.dart';
import 'package:ub_ui/ub_ui.dart';

final maths = scripts['mathematik_1']!;
// The numbers of the first section test and of the final test of Mathematics I.
final sheetRules = TestRules.of(maths, 1), finalRules = TestRules.of(maths, null);

/// The list of a page. The main pages lie in a list that goes sideways.
final vertical = find.byWidgetPredicate((widget) => widget is Scrollable && widget.axis == Axis.vertical).first;
void phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

Future<void> press(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> openCourse(WidgetTester tester, String id) async {
  await tester.pumpWidget(const MathsReader());
  await tester.pumpAndSettle();
  // After the first book the app begins in the last one.
  await press(tester, find.byKey(const ValueKey('nav-courses')));
  await press(tester, find.byKey(ValueKey('course-$id')));
}

TestItem shown(WidgetTester tester) => tester.widget<QuestionView>(find.byType(QuestionView)).item;

// Answers the question on the screen, rightly or wrongly.
Future<void> answer(WidgetTester tester, {required bool right}) async {
  final item = shown(tester);
  if (item.question.isTyped) {
    await tester.enterText(find.byType(TextFormField), right ? item.question.solution : '-1');
    await tester.pumpAndSettle();
  } else {
    final option = right ? item.question.solution : item.options.firstWhere((o) => o != item.question.solution);
    final at = item.options.indexOf(option);
    // The options are the last buttons. The ones of the notepad stand above them.
    final buttons = find.descendant(of: find.byType(QuestionView), matching: find.byType(InkWell));
    await press(tester, buttons.at(buttons.evaluate().length - item.options.length + at));
  }
}

Future<void> takeSheetTest(WidgetTester tester, {required int count, required int right}) async {
  for (var i = 0; i < count; i++) {
    expect(find.text('Question ${i + 1} of $count'), findsOneWidget);
    await answer(tester, right: i < right);
    // The theory helps before the answer, and is gone after it.
    expect(find.text('Theory that helps'), findsOneWidget);
    await press(tester, find.text('Check answer'));
    expect(find.text('Theory that helps'), findsNothing);
    expect(find.byIcon(Icons.pause), findsOneWidget);
    await press(tester, find.text(i < count - 1 ? 'Next question' : 'See result'));
    expect(tester.takeException(), isNull);
  }
}

// Scrolls the script to a test and opens or closes it.
Future<void> tapTest(WidgetTester tester, String name) async {
  final title = find.descendant(of: find.byType(TestPanel), matching: find.text(name));
  for (var i = 0; i < 300 && title.evaluate().isEmpty; i++) {
    final controller = tester.widget<CustomScrollView>(find.byType(CustomScrollView)).controller!;
    controller.jumpTo(controller.offset + 400);
    await tester.pumpAndSettle();
  }
  await press(tester, title);
}

Future<int> passedTests(Script script) async => CourseSteps(await ProgressStore.open(), script).passed;
Future<double?> position(Course course) async => (await ProgressStore.open()).position(course);
// Checks every title of an exercise course.
Future<void> checkAll(ProgressStore store, Script script) async {
  for (final id in conceptsOf(script)) { await store.saveUnclear(script.course, clearId(id), const [[0, 1]], ''); }
}
/// Marks the concepts of a sheet as clear, which opens its test.
Future<void> checkSheet(Script script, int section) async {
  final store = await ProgressStore.open();
  for (final id in conceptsIn(script, section)) { await store.saveUnclear(script.course, clearId(id), const [[0, 1]], ''); }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({startedKeyFor(mathematik1): true});
    ProgressStore.useMemory();
  });

  test('drawn tests have the right size and cover the course evenly', () {
    for (final script in scripts.values) {
      for (var i = 0; i < script.sheets.length; i++) {
        final items = drawTest(script, script.numberOf(i));
        expect(items.map((item) => item.question).toSet(), hasLength(items.length));
        expect({for (final item in items) item.question.lesson}, {for (final lesson in script.sheets[i].lessons) lesson.number});
        expect(items.every((item) => item.question.section == script.numberOf(i)), isTrue);
      }
      final last = drawTest(script, null);
      expect(last.map((item) => item.question).toSet(), hasLength(last.length));
      final lessons = script.sheets.expand((sheet) => sheet.lessons).map((lesson) => lesson.number);
      if (last.first.question.likeSheet) {
        // Every Aufgabe of every sheet comes up equally often.
        expect(last.length, greaterThanOrEqualTo(40));
        for (final lesson in lessons) {
          expect(last.where((item) => item.question.lesson == lesson && item.question.program == null), hasLength((40 / lessons.length).ceil()), reason: '${script.course.id} $lesson');
        }
        // One program to write from every sheet that has some.
        expect(last.map((item) => item.question).where((q) => q.program != null).map((q) => q.section),
          {for (final q in questions[script.course.id]!) if (q.program != null) q.section});
        continue;
      }
      expect(last, hasLength(30));
      final counts = <int, int>{};
      for (final item in last) { counts.update(item.question.section, (n) => n + 1, ifAbsent: () => 1); }
      expect(counts, hasLength(script.sheets.length));
      final sorted = counts.values.toList()..sort();
      expect(sorted.last - sorted.first, lessThanOrEqualTo(1));
    }
  });

  test('a sheet test asks every part of its sheet, in order, and nothing else', () {
    for (final script in [maths, scripts['functional_programming']!, scripts['formal_logic']!]) {
      for (final (i, sheet) in script.sheets.indexed) {
        final own = questions[script.course.id]!.where((q) => q.section == script.numberOf(i)).toList();
        expect(own.every((q) => q.likeSheet), isTrue);
        for (var seed = 0; seed < 5; seed++) {
          expect(drawTest(script, script.numberOf(i), math.Random(seed)).map((item) => item.question), own, reason: sheet.title);
        }
      }
    }
  });

  test('every task leads to its part of the original sheet', () {
    for (final script in scripts.values) {
      for (final question in questions[script.course.id]!.where((q) => q.likeSheet)) {
        final lesson = lessonOf(script, question.lesson), reason = '${script.course.id} ${question.lesson} ${question.sheetParts}';
        expect(lesson.worksheet.isNotEmpty || lesson.worksheetUrl != null, isTrue, reason: reason);
        for (final sheet in [lesson.worksheet, lesson.worksheetEnglish]) {
          if (sheet.isEmpty) continue;
          final parts = {for (final (_, part) in piecesOf(sheet)) part.join(' ')};
          for (final part in question.sheetParts) { expect(parts.any((one) => one == part || one.startsWith('$part ')), isTrue, reason: '$reason: $part is not in $parts'); }
        }
      }
    }
  });

  test('every formula of the questions and of the sheets can be drawn inside a line', () {
    final texts = {
      for (final MapEntry(:key, :value) in questions.entries) for (final question in value) for (final text in [question.text, ...question.options, question.explanation]) text: '$key ${question.lesson}',
      for (final script in scripts.values) for (final lesson in script.sheets.expand((sheet) => sheet.lessons)) for (final block in [...lesson.worksheet, ...lesson.worksheetEnglish])
        if (block is TextBlock) block.text: '${script.course.id} ${lesson.number}, sheet',
    };
    final problems = <String>[];
    for (final MapEntry(key: text, value: place) in texts.entries) {
      try { parseInline(text); } on FormatException catch (problem) { problems.add('$place: ${problem.message} in ${problem.source}'); }
    }
    expect(problems, isEmpty);
  });

  test('a task names its part of the sheet', () {
    expect(taskText('Aufgabe 2', []), 'Aufgabe 2');
    expect(taskText('Aufgabe 2', ['(3)']), 'Aufgabe 2 (3)');
    expect(taskText('Aufgabe 1', ['a) (1)', 'b) (2)']), 'Aufgabe 1 a) (1) and b) (2)');
    expect(taskText('Aufgabe 3', ['3.']), 'Aufgabe 3, part 3');
    expect(taskText('Aufgabe 4', ['1. (a)', '1. (b)']), 'Aufgabe 4, part 1 (a) and 1 (b)');
  });

  test('the rules hold for every draw, and the time fits the questions', () {
    for (final script in scripts.values) {
      for (final section in [null, for (var i = 0; i < script.sheets.length; i++) script.numberOf(i)]) {
        final rules = TestRules.of(script, section);
        for (var seed = 0; seed < 20; seed++) {
          final items = drawTest(script, section, math.Random(seed)).map((item) => item.question);
          if (section != null && [bwl, vwl].contains(script.course)) {
            final unit = script.sheets.firstWhere((s) => s.number == section);
            expect(items, hasLength(math.max(30, unit.lessons.length)));
            expect(items.map((q) => q.lesson).toSet(), unit.lessons.map((l) => l.number).toSet());
            expect(items.toSet(), hasLength(items.length));
            if (unit.lessons.length <= 15) {
              for (final page in unit.lessons) {
                expect(items.where((q) => q.lesson == page.number).length, greaterThanOrEqualTo(2));
              }
            }
          }
          final drawn = TestRules.forQuestions(items, section);
          expect([drawn.count, drawn.pass, drawn.time], [rules.count, rules.pass, rules.time], reason: '${script.course.id} $section');
        }
        expect(rules.pass / rules.count, greaterThanOrEqualTo(section == null ? .7 : .75));
      }
    }
    // A task like one on a sheet has 45 seconds, every other question 30. Started minutes count.
    expect(finalRules.time, Duration(minutes: (finalRules.count * 45 / 60).ceil()));
    final economics = TestRules.of(scripts['vwl']!, null);
    expect([economics.count, economics.pass, economics.time.inMinutes], [30, 21, 15]);
  });

  test('a result is stored on the scale of the first version', () async {
    final store = await ProgressStore.open();
    Future<int?> stored(Course course, int? section, int right) async {
      final items = drawTest(scripts[course.id]!, section);
      for (final item in items.take(right)) { item.answer = item.question.solution; }
      await RunningTest(section, null, items).finish(store, course);
      return bestScore(store, course, section);
    }
    expect(await stored(mathematik1, 1, sheetRules.pass - 1), 5);
    expect(testPassed(store, mathematik1, 1), isFalse);
    expect(await stored(mathematik1, 1, sheetRules.pass), 6);
    expect(testPassed(store, mathematik1, 1), isTrue);
    expect(await stored(mathematik1, 1, sheetRules.count), storedSection);
    expect(await stored(mathematik1, null, finalRules.pass - 1), 13);
    expect(testPassed(store, mathematik1, null), isFalse);
    expect(await stored(mathematik1, null, finalRules.pass), 14);
    expect(testPassed(store, mathematik1, null), isTrue);
    expect(await stored(mathematik1, null, finalRules.count), storedFinal);
  });

  test('reading an explanation costs no time, also after closing the app', () async {
    final store = await ProgressStore.open();
    final run = RunningTest(1, DateTime.now().add(const Duration(minutes: 5)), drawTest(maths, 1));
    run.check();
    await run.save(store, mathematik1);
    final again = RunningTest.load(store, mathematik1, 1)!;
    expect(again.paused, isTrue);
    again.end = DateTime.now().subtract(const Duration(hours: 1));
    expect(again.late, isFalse);
    again.goTo(1);
    expect(again.paused, isFalse);
    expect(again.left!.inSeconds, closeTo(300, 2));
    // An attempt of an older version has no time limit.
    await RunningTest(1, null, drawTest(maths, 1)).save(store, mathematik1);
    expect(RunningTest.load(store, mathematik1, 1)!.late, isFalse);
  });

  test('a course is completed only with reading, all sheet tests and the final test', () async {
    final store = await ProgressStore.open();
    expect(statusOf(mathematik1, store), CourseStatus.active);
    expect(statusOf(bwl, store), CourseStatus.ready);
    for (final (course, script) in [(mathematik1, maths), (vwl, scripts['vwl']!)]) {
      for (var i = 0; i < script.sheets.length; i++) { await storeScore(store, course, script.numberOf(i), 6); }
      expect(CourseSteps(store, script).tests, isTrue);
      await storeScore(store, course, null, 13);
      expect(CourseSteps(store, script).completed, isFalse);
      await storeScore(store, course, null, 14);
      // A worse attempt later does not take the test away again.
      await storeScore(store, course, null, 3);
      expect(bestScore(store, course, null), 14);
    }
    expect(statusOf(mathematik1, store), CourseStatus.active, reason: 'no title is clear yet');
    await checkAll(store, maths);
    expect(statusOf(mathematik1, store), CourseStatus.completed);
    expect(statusOf(vwl, store), CourseStatus.ready, reason: 'not read yet');
    await store.markRead(vwl);
    expect(statusOf(vwl, store), CourseStatus.ready, reason: 'the button was not pressed');
    await store.markStarted(vwl);
    expect(statusOf(vwl, store), CourseStatus.completed);
  });

  testWidgets('a course opens as its script, with a test in the text after each sheet', (tester) async {
    phone(tester);
    await checkSheet(maths, 1);
    await openCourse(tester, 'mathematik_1');
    expect(find.byType(ReadingScreen), findsOneWidget);
    expect(await passedTests(maths), 0);
    await tapTest(tester, 'Sheet 1 test');
    final count = sheetRules.count, pass = sheetRules.pass;
    expect(find.text('$pass to pass'), findsOneWidget);
    expect(find.text('$count questions  ·  ${sheetRules.time.inMinutes} minutes'), findsOneWidget);
    expect(find.textContaining('Last attempt'), findsNothing);
    await press(tester, find.text('Start test'));
    final first = shown(tester).question;
    expect(first.sheetParts, isNotEmpty);
    final name = find.text('Aufgabe ${first.task} (1)');
    expect(name, findsOneWidget);
    // A tap on it shows the original text in both languages. The other parts of the exercise are pale.
    await press(tester, name);
    final original = find.byKey(const ValueKey('original-text'));
    expect(find.descendant(of: original, matching: find.textContaining('Use truth tables', findRichText: true)), findsWidgets);
    expect(find.descendant(of: original, matching: find.textContaining('Wahrheitstafeln', findRichText: true)), findsWidgets);
    expect({for (final one in tester.widgetList<Opacity>(find.descendant(of: original, matching: find.byType(Opacity)))) one.opacity}, {1, .45});
    await tester.tapAt(const Offset(180, 30));
    await tester.pumpAndSettle();
    expect(original, findsNothing);
    expect(find.text(placeOf(maths, first).title, findRichText: true), findsOneWidget);
    await takeSheetTest(tester, count: count, right: pass - 1);
    expect(find.text('Not passed yet'), findsWidgets);
    // Nothing stands behind the score but the two buttons.
    expect(find.text('${pass - 1} of $count correct'), findsOneWidget);
    expect(find.descendant(of: find.byType(TestPanel), matching: find.byType(StudyButton)), findsNWidgets(2));
    expect(find.textContaining('Answer: '), findsNothing);
    expect(await passedTests(maths), 0);
    await press(tester, find.text('Try again'));
    await takeSheetTest(tester, count: count, right: pass);
    expect(find.text('Passed'), findsWidgets);
    expect(find.text('$pass of $count correct'), findsOneWidget);
    expect(await passedTests(maths), 1);
    await press(tester, find.text('Close test'));
    expect(find.text('Passed'), findsWidgets);
    // All of it happened inside the script, right before the next sheet.
    expect(find.byType(ReadingScreen), findsOneWidget);
    expect(find.text('ÜBUNGSBLATT 2'), findsOneWidget);
    await press(tester, find.byKey(const ValueKey('nav-courses')));
    expect(find.text('Hey Kossivi,'), findsOneWidget);
  });

  testWidgets('a sheet test survives scrolling and leaving, and links to the right lesson', (tester) async {
    phone(tester);
    SharedPreferences.setMockInitialValues({startedKeyFor(functionalProgramming): true});
    await checkSheet(scripts['functional_programming']!, 1);
    await openCourse(tester, 'functional_programming');
    await tapTest(tester, 'Sheet 1 test');
    await press(tester, find.text('Start test'));
    expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Check answer')).onPressed, isNull);
    await answer(tester, right: false);
    final question = shown(tester).question;
    final link = find.text('Theory that helps');
    await tester.ensureVisible(link);
    await tester.pumpAndSettle();
    final before = await position(functionalProgramming);
    await press(tester, link);
    // The title itself stands at the top. The beginning of its lesson can be far above it.
    final block = placeOf(scripts['functional_programming']!, question).block!;
    expect(tester.getTopLeft(find.byKey(ValueKey(block))).dy, inInclusiveRange(60, 200));
    expect(find.text('Start reading'), findsNothing);
    expect(find.byType(TestPanel), findsNothing);
    await press(tester, find.byType(BackButton));
    // The lesson does not count as reading.
    expect(await position(functionalProgramming), before);
    final controller = tester.widget<CustomScrollView>(find.byType(CustomScrollView)).controller!;
    final offset = controller.offset;
    controller.jumpTo(controller.position.minScrollExtent);
    await tester.pumpAndSettle();
    expect(find.byType(TestPanel), findsNothing);
    controller.jumpTo(offset);
    await tester.pumpAndSettle();
    expect(shown(tester).question, question);
    await press(tester, find.text('Check answer'));
    await press(tester, find.byKey(const ValueKey('nav-courses')));
    await press(tester, find.byKey(const ValueKey('course-functional_programming')));
    // A started course opens where reading stopped, so the contents lead back to the test.
    await press(tester, find.byKey(const ValueKey('contents')));
    await press(tester, find.byKey(const ValueKey('menu-test-0')));
    expect(shown(tester).question, question);
    expect(find.text('Next question'), findsOneWidget);
    final store = await ProgressStore.open();
    expect(store.running(functionalProgramming, 1), isNotNull);
  });

  test('every sheet of an exercise course has concepts for its test, and a lecture has none', () {
    for (final script in scripts.values) {
      final sheets = [for (var i = 0; i < script.sheets.length; i++) conceptsIn(script, script.numberOf(i))];
      expect(sheets.expand((one) => one), conceptsOf(script), reason: script.course.id);
      expect(sheets, everyElement(isTheoryOnly(script.course) ? isEmpty : isNotEmpty), reason: script.course.id);
    }
  });

  testWidgets('the test of a sheet opens when all its concepts and worked examples are green', (tester) async {
    phone(tester);
    final store = await ProgressStore.open(), concepts = conceptsIn(maths, 1), last = concepts.last;
    for (final id in concepts) { if (id != last) await store.saveUnclear(mathematik1, clearId(id), const [[0, 1]], ''); }
    await openCourse(tester, 'mathematik_1');
    await tapTest(tester, 'Sheet 1 test');
    VoidCallback? start() => tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Start test')).onPressed;
    expect(find.text('Opens when all concepts and examples are green'), findsOneWidget);
    expect(find.text('${concepts.length - 1} of ${concepts.length} are green'), findsOneWidget);
    expect(start(), isNull);
    // The last one is a worked example. Marked as not clear, it still keeps the test closed.
    expect(last, workedId(maths.sheets.first.lessons.last));
    await store.saveUnclear(mathematik1, last, const [[0, 1]], '');
    await tester.pumpAndSettle();
    expect(start(), isNull);
    final dot = find.byKey(ValueKey('dot-$last'));
    await tester.scrollUntilVisible(dot, -300, scrollable: vertical);
    await press(tester, dot);
    expect(clarityOf(marksOf(store.unclear(mathematik1))[last]), Clarity.clear);
    await tester.scrollUntilVisible(find.text('Start test'), 300, scrollable: vertical);
    expect(find.textContaining('are green'), findsNothing);
    expect(start(), isNotNull);
    await press(tester, find.text('Start test'));
    expect(find.text('Question 1 of ${sheetRules.count}'), findsOneWidget);
    // A test that is running goes on.
    await store.saveUnclear(mathematik1, clearId(last), const [], '');
    await tester.pumpAndSettle();
    expect(find.text('Question 1 of ${sheetRules.count}'), findsOneWidget);
    await press(tester, find.text('End test'));
    await press(tester, find.widgetWithText(TextButton, 'End test'));
    expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Try again')).onPressed, isNull);
    expect(find.text('${concepts.length - 1} of ${concepts.length} are green'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a course that was not started can be read, but stores nothing and has no open test', (tester) async {
    phone(tester);
    await checkSheet(scripts['functional_programming']!, 1);
    final store = await ProgressStore.open();
    await openCourse(tester, 'functional_programming');
    await tapTest(tester, 'Sheet 1 test');
    final button = find.widgetWithText(FilledButton, 'Start test');
    expect(find.text('Press “Start reading” to take this test'), findsWidgets);
    expect(tester.widget<FilledButton>(button).onPressed, isNull);
    expect(store.started(functionalProgramming), isFalse);
    expect(store.position(functionalProgramming), isNull);
    expect(store.running(functionalProgramming, 1), isNull);
    await tester.tap(find.text('Start reading'));
    await tester.pumpAndSettle();
    expect(find.text('Press “Start reading” to take this test'), findsNothing);
    await press(tester, button);
    expect(find.text('Question 1 of ${TestRules.of(scripts['functional_programming']!, 1).count}'), findsOneWidget);
    expect(store.running(functionalProgramming, 1), isNotNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('an old attempt in a course that was not started is not handed in', (tester) async {
    phone(tester);
    SharedPreferences.setMockInitialValues({readerProgressKey: 1.0});
    final store = await ProgressStore.open();
    await RunningTest(null, DateTime.now().subtract(const Duration(minutes: 1)), drawTest(maths, null)).save(store, mathematik1);
    await openCourse(tester, 'mathematik_1');
    await tapTest(tester, 'Final test');
    await tester.pump(const Duration(seconds: 3));
    expect(store.running(mathematik1, null), isNotNull);
    expect(bestScore(store, mathematik1, null), isNull);
  });

  testWidgets('the final test keeps its answers and completes the course', (tester) async {
    phone(tester);
    SharedPreferences.setMockInitialValues({startedKeyFor(mathematik1): true, readerProgressKey: 1.0, for (var i = 1; i <= 10; i++) bestKeyFor(mathematik1, i): 8});
    await checkAll(await ProgressStore.open(), maths);
    await openCourse(tester, 'mathematik_1');
    expect(await passedTests(maths), 10);
    await tapTest(tester, 'Final test');
    final count = finalRules.count, pass = finalRules.pass;
    expect(find.text('${finalRules.pass} to pass'), findsOneWidget);
    await press(tester, find.text('Start final test'));
    final first = shown(tester).question.text;
    for (var i = 0; i < 5; i++) {
      await answer(tester, right: i > 0);
      await press(tester, find.text('Next'));
    }
    // No solution is shown before the end, and the test is no reading.
    expect(find.text('Correct'), findsNothing);
    expect(await position(mathematik1), 1);
    // Leaving, even closing the app, keeps the attempt.
    await tester.pumpWidget(const SizedBox.shrink());
    await openCourse(tester, 'mathematik_1');
    expect(find.text('Running, question 6 of $count'), findsOneWidget);
    await tapTest(tester, 'Final test');
    for (var i = 0; i < 5; i++) { await press(tester, find.text('Previous')); }
    expect(shown(tester).question.text, first);
    for (var i = 0; i < count - 1; i++) { await press(tester, find.text('Next')); }
    await press(tester, find.text('Hand in'));
    expect(find.textContaining('${count - 5} questions have no answer yet'), findsOneWidget);
    await press(tester, find.text('Go back'));
    expect(find.text('Question 6 of $count'), findsOneWidget);
    for (var i = 5; i < count; i++) {
      await answer(tester, right: i < pass + 3);
      if (i < count - 1) await press(tester, find.text('Next'));
    }
    await press(tester, find.text('Hand in'));
    await press(tester, find.widgetWithText(TextButton, 'Hand in'));
    expect(find.text('${pass + 2} of $count correct'), findsOneWidget);
    final store = await ProgressStore.open();
    expect(store.running(mathematik1, null), isNull);
    await press(tester, find.byKey(const ValueKey('nav-courses')));
    expect(find.text('Completed'), findsNWidgets(2)); // The group and the card.
    expect(tester.takeException(), isNull);
  });

  testWidgets('a final test whose time is up is handed in', (tester) async {
    phone(tester);
    SharedPreferences.setMockInitialValues({startedKeyFor(mathematik1): true, readerProgressKey: 1.0, for (var i = 1; i <= 10; i++) bestKeyFor(mathematik1, i): 8});
    final store = await ProgressStore.open();
    final run = RunningTest(null, DateTime.now().subtract(const Duration(minutes: 1)), drawTest(maths, null));
    for (final item in run.items.take(4)) { item.answer = item.question.solution; }
    await run.save(store, mathematik1);
    await openCourse(tester, 'mathematik_1');
    await tester.scrollUntilVisible(find.textContaining('Time is up.'), 300, scrollable: vertical);
    expect(find.text('Time is up. 4 of ${finalRules.count} correct'), findsOneWidget);
    expect(bestScore(store, mathematik1, null), 4 * storedFinal ~/ finalRules.count);
  });

  for (final (right, title) in [(sheetRules.pass, 'Passed'), (3, 'Not passed yet')]) {
    testWidgets('a section test whose time is up closes with $right right answers', (tester) async {
      phone(tester);
      SharedPreferences.setMockInitialValues({startedKeyFor(mathematik1): true});
      final store = await ProgressStore.open();
      final run = RunningTest(1, DateTime.now().subtract(const Duration(minutes: 1)), drawTest(maths, 1));
      for (final item in run.items.take(right)) { item.answer = item.question.solution; }
      await run.save(store, mathematik1);
      await openCourse(tester, 'mathematik_1');
      await tester.scrollUntilVisible(find.textContaining('Time is up.'), 400, scrollable: vertical, maxScrolls: 200);
      expect(find.text('Time is up. $right of ${sheetRules.count} correct'), findsOneWidget);
      expect(find.text(title), findsWidgets);
      expect(store.running(mathematik1, 1), isNull);
      expect(testPassed(store, mathematik1, 1), right == sheetRules.pass);
    });
  }

  testWidgets('after the check stands only the explanation, without another drawing', (tester) async {
    phone(tester);
    final store = await ProgressStore.open(), asked = questions['mathematik_1']!.firstWhere((q) => q.figure != null);
    final run = RunningTest(asked.section, DateTime.now().add(const Duration(minutes: 20)), [TestItem(asked, asked.options, asked.solution)]);
    final state = TestState()..open = true..run = run;
    Future<void> show() => tester.pumpWidget(MaterialApp(home: Scaffold(body: SingleChildScrollView(
      child: TestPanel(maths, asked.section, store, state, key: UniqueKey(), started: true, onScore: () {})))));
    List<Figure> drawings() => [for (final view in tester.widgetList<FigureView>(find.byType(FigureView))) view.figure];
    await show();
    expect(drawings(), [asked.figure]);
    expect(find.text(placeOf(maths, asked).title, findRichText: true), findsOneWidget);
    run.check();
    await show();
    expect(drawings(), [asked.figure]);
    expect(find.text('Correct'), findsWidgets);
    expect(find.text('Theory that helps'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('links from a question open the exact part of the script', (tester) async {
    phone(tester);
    final all = questions['mathematik_1']!;
    for (final (script, question) in [
      for (final id in ['bwl', 'vwl']) (scripts[id]!, questions[id]!.firstWhere((q) => q.section == 3)),
      for (final lesson in ['1.1', '7.1', '10.6']) (maths, all.lastWhere((q) => q.lesson == lesson)),
    ]) {
      final place = placeOf(script, question);
      await tester.pumpWidget(MaterialApp(home: ReadingScreen(script, review: place.lesson.number, reviewBlock: place.block)));
      await tester.pumpAndSettle();
      if (place.block == null) {
        expect(tester.getBottomLeft(find.text(place.lesson.page!)).dy,
            lessThan(tester.view.physicalSize.height / tester.view.devicePixelRatio));
      }
      final target = place.block == null ? find.text(place.lesson.shown) : find.byKey(ValueKey(place.block!));
      final top = tester.getTopLeft(target).dy;
      expect(top, inInclusiveRange(0, 260), reason: '${place.title} at $top');
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('the final test stays closed until all sheet tests are passed', (tester) async {
    phone(tester);
    SharedPreferences.setMockInitialValues({startedKeyFor(vwl): true,
      for (var i = 1; i <= 8; i++) bestKeyFor(vwl, i): 8, bestKeyFor(vwl, 10): 5, progressKeyFor(vwl): 1.0});
    await openCourse(tester, 'vwl');
    expect(find.text('Lecture 10 test'), findsOneWidget);
    expect(find.text('Not passed yet'), findsWidgets);
    expect(await passedTests(scripts['vwl']!), 8);
    await tapTest(tester, 'Final test');
    expect(find.text('Opens after all 9 lecture tests'), findsOneWidget);
    expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed, isNull);
  });

  testWidgets('every explanation and link fits in the test panel', (tester) async {
    phone(tester);
    final store = await ProgressStore.open();
    for (final MapEntry(key: id, value: script) in scripts.entries) {
      for (final question in questions[id]!) {
        final state = TestState()..open = true
          ..run = (RunningTest(question.section, DateTime.now().add(const Duration(minutes: 20)), [TestItem(question, question.options, question.solution)])..check());
        await tester.pumpWidget(MaterialApp(home: Scaffold(body: SingleChildScrollView(child: Padding(padding: const EdgeInsets.all(16),
          child: TestPanel(script, question.section, store, state, key: UniqueKey(), started: true, onScore: () {}))))));
        expect(tester.takeException(), isNull, reason: '$id ${question.lesson} ${question.text}');
      }
    }
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('every question fits on a small phone with large text', (tester) async {
    tester.view.physicalSize = const Size(960, 1920);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    for (final brightness in Brightness.values) {
      for (final all in questions.values) {
        for (final question in all) {
          await tester.pumpWidget(MaterialApp(
            theme: ThemeData(brightness: brightness),
            home: MediaQuery(data: const MediaQueryData(size: Size(320, 640), textScaler: TextScaler.linear(1.3)),
              child: Scaffold(body: SingleChildScrollView(child: Padding(padding: const EdgeInsets.all(31),
                child: QuestionView(TestItem(question, question.options, question.solution), pad: PadState()..writing = true, checked: true, onAnswer: (_) {}))))),
          ));
          expect(tester.takeException(), isNull, reason: question.text);
        }
      }
    }
  });
}

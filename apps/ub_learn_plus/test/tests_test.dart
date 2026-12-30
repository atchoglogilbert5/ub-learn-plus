import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ub_content/ub_content.dart';
import 'package:ub_learn_plus/main.dart';
import 'package:ub_learn_plus/progress.dart';
import 'package:ub_learn_plus/progress_store.dart';
import 'package:ub_learn_plus/progress_circle.dart';
import 'package:ub_learn_plus/reader.dart';
import 'package:ub_learn_plus/status.dart';
import 'package:ub_learn_plus/tests.dart';

final maths = scripts['mathematik_1']!;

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
    await press(tester, find.descendant(of: find.byType(QuestionView), matching: find.byType(InkWell)).at(at));
  }
}

Future<void> takeSheetTest(WidgetTester tester, {required int right}) async {
  for (var i = 0; i < 8; i++) {
    expect(find.text('Question ${i + 1} of 8'), findsOneWidget);
    await answer(tester, right: i < right);
    await press(tester, find.text('Check answer'));
    expect(find.textContaining('Reread'), findsOneWidget);
    await press(tester, find.text(i < 7 ? 'Next question' : 'See result'));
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
double position(WidgetTester tester) => tester.widget<ProgressCircle>(find.byType(ProgressCircle)).progress;

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({startedKeyFor(mathematik1): true});
    ProgressStore.useMemory();
  });

  test('drawn tests have the right size and cover the course evenly', () {
    for (final script in scripts.values) {
      for (var i = 0; i < script.sheets.length; i++) {
        final items = drawTest(script, script.numberOf(i));
        expect(items.map((item) => item.question).toSet(), hasLength(8));
        expect(items.every((item) => item.question.section == script.numberOf(i)), isTrue);
      }
      final last = drawTest(script, null);
      expect(last.map((item) => item.question).toSet(), hasLength(20));
      final counts = <int, int>{};
      for (final item in last) { counts.update(item.question.section, (n) => n + 1, ifAbsent: () => 1); }
      expect(counts, hasLength(script.sheets.length));
      final sorted = counts.values.toList()..sort();
      expect(sorted.last - sorted.first, lessThanOrEqualTo(1));
    }
  });

  test('a Mathematics I sheet test asks for the tasks of its sheet and something general', () {
    for (var i = 0; i < maths.sheets.length; i++) {
      final count = maths.sheets[i].lessons.length;
      final drawn = <String>{};
      for (var seed = 0; seed < 40; seed++) {
        final items = drawTest(maths, maths.numberOf(i), math.Random(seed)).map((item) => item.question);
        final tasks = items.where((q) => q.likeSheet).map((q) => q.lesson).toList();
        // One for each Aufgabe, but at least one general question.
        expect(tasks, hasLength(math.min(count, 7)));
        expect(tasks.toSet(), hasLength(tasks.length));
        drawn.addAll(tasks);
      }
      expect(drawn, hasLength(count));
    }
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
    expect(statusOf(mathematik1, store), CourseStatus.completed);
    expect(statusOf(vwl, store), CourseStatus.ready, reason: 'not read yet');
    await store.markRead(vwl);
    expect(statusOf(vwl, store), CourseStatus.ready, reason: 'the button was not pressed');
    await store.markStarted(vwl);
    expect(statusOf(vwl, store), CourseStatus.completed);
  });

  testWidgets('a course opens as its script, with a test in the text after each sheet', (tester) async {
    phone(tester);
    await openCourse(tester, 'mathematik_1');
    expect(find.byType(ReadingScreen), findsOneWidget);
    expect(await passedTests(maths), 0);
    await tapTest(tester, 'Sheet 1 test');
    expect(find.text('6 of 8 (75%)'), findsOneWidget);
    await press(tester, find.text('Start test'));
    final first = shown(tester).question;
    expect(find.text('Like Aufgabe ${first.task}'), first.likeSheet ? findsOneWidget : findsNothing);
    await takeSheetTest(tester, right: 5);
    expect(find.text('Not passed yet'), findsOneWidget);
    expect(find.textContaining('Answer: '), findsNWidgets(3));
    expect(await passedTests(maths), 0);
    await press(tester, find.text('Try again'));
    await takeSheetTest(tester, right: 6);
    expect(find.text('Passed'), findsOneWidget);
    expect(find.text('6 of 8 correct. You need 6 to pass.'), findsOneWidget);
    expect(await passedTests(maths), 1);
    await press(tester, find.text('Close test'));
    expect(find.text('Passed, 6 of 8'), findsOneWidget);
    // All of it happened inside the script, right before the next sheet.
    expect(find.byType(ReadingScreen), findsOneWidget);
    expect(find.text('ÜBUNGSBLATT 2'), findsOneWidget);
    await press(tester, find.byType(BackButton));
    expect(find.text('Hey Kossivi,'), findsOneWidget);
  });

  testWidgets('a sheet test survives scrolling and leaving, and links to the right lesson', (tester) async {
    phone(tester);
    SharedPreferences.setMockInitialValues({startedKeyFor(functionalProgramming): true});
    await openCourse(tester, 'functional_programming');
    await tapTest(tester, 'Sheet 1 test');
    await press(tester, find.text('Start test'));
    expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Check answer')).onPressed, isNull);
    await answer(tester, right: false);
    await press(tester, find.text('Check answer'));
    final question = shown(tester).question;
    await tester.ensureVisible(find.text('Reread ${question.lesson}'));
    await tester.pumpAndSettle();
    final before = position(tester);
    await press(tester, find.text('Reread ${question.lesson}'));
    expect(find.text(question.lesson), findsOneWidget);
    expect(find.text('Start reading'), findsNothing);
    expect(find.byType(TestPanel), findsNothing);
    await press(tester, find.byType(BackButton));
    // The lesson does not count as reading.
    expect(position(tester), before);
    final controller = tester.widget<CustomScrollView>(find.byType(CustomScrollView)).controller!;
    final offset = controller.offset;
    controller.jumpTo(controller.position.minScrollExtent);
    await tester.pumpAndSettle();
    expect(find.byType(TestPanel), findsNothing);
    controller.jumpTo(offset);
    await tester.pumpAndSettle();
    expect(shown(tester).question, question);
    await press(tester, find.byType(BackButton));
    await press(tester, find.byKey(const ValueKey('course-functional_programming')));
    // A started course opens where reading stopped, so the menu leads back to the test.
    await press(tester, find.byType(ProgressCircle));
    await press(tester, find.byKey(const ValueKey('menu-test-0')));
    expect(shown(tester).question, question);
    expect(find.text('Next question'), findsOneWidget);
    final store = await ProgressStore.open();
    expect(store.running(functionalProgramming, 1), isNotNull);
  });

  testWidgets('a course that was not started can be read, but stores nothing and has no open test', (tester) async {
    phone(tester);
    final store = await ProgressStore.open();
    await openCourse(tester, 'functional_programming');
    await tapTest(tester, 'Sheet 1 test');
    final button = find.widgetWithText(FilledButton, 'Start test');
    expect(find.text('Press “Start reading” to take this test'), findsWidgets);
    expect(tester.widget<FilledButton>(button).onPressed, isNull);
    expect(position(tester), 0);
    expect(store.started(functionalProgramming), isFalse);
    expect(store.position(functionalProgramming), isNull);
    expect(store.running(functionalProgramming, 1), isNull);
    await tester.tap(find.text('Start reading'));
    await tester.pumpAndSettle();
    expect(find.text('Press “Start reading” to take this test'), findsNothing);
    await press(tester, button);
    expect(find.text('Question 1 of 8'), findsOneWidget);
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
    await openCourse(tester, 'mathematik_1');
    expect(await passedTests(maths), 10);
    await tapTest(tester, 'Final test');
    expect(find.text('14 of 20 (70%)'), findsOneWidget);
    await press(tester, find.text('Start final test'));
    final first = shown(tester).question.text;
    for (var i = 0; i < 5; i++) {
      await answer(tester, right: i > 0);
      await press(tester, find.text('Next'));
    }
    // No solution is shown before the end, and the test is no reading.
    expect(find.text('Correct'), findsNothing);
    expect(position(tester), 1);
    // Leaving, even closing the app, keeps the attempt.
    await tester.pumpWidget(const SizedBox.shrink());
    await openCourse(tester, 'mathematik_1');
    expect(find.text('Running, question 6 of 20'), findsOneWidget);
    await tapTest(tester, 'Final test');
    for (var i = 0; i < 5; i++) { await press(tester, find.text('Previous')); }
    expect(shown(tester).question.text, first);
    for (var i = 0; i < 19; i++) { await press(tester, find.text('Next')); }
    await press(tester, find.text('Hand in'));
    expect(find.textContaining('15 questions have no answer yet'), findsOneWidget);
    await press(tester, find.text('Go back'));
    expect(find.text('Question 6 of 20'), findsOneWidget);
    for (var i = 5; i < 20; i++) {
      await answer(tester, right: i < 18);
      if (i < 19) await press(tester, find.text('Next'));
    }
    await press(tester, find.text('Hand in'));
    await press(tester, find.widgetWithText(TextButton, 'Hand in'));
    expect(find.text('17 of 20 correct. You need 14 to pass.'), findsOneWidget);
    final store = await ProgressStore.open();
    expect(store.running(mathematik1, null), isNull);
    await press(tester, find.byType(BackButton));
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
    await tester.scrollUntilVisible(find.textContaining('Time is up.'), 300, scrollable: find.byType(Scrollable).first);
    expect(find.text('Time is up. 4 of 20 correct. You need 14 to pass.'), findsOneWidget);
    expect(find.textContaining('You: no answer'), findsNWidgets(16));
    expect(bestScore(store, mathematik1, null), 4);
  });

  testWidgets('the final test stays closed until all sheet tests are passed', (tester) async {
    phone(tester);
    SharedPreferences.setMockInitialValues({startedKeyFor(vwl): true,
      for (var i = 1; i <= 8; i++) bestKeyFor(vwl, i): 8, bestKeyFor(vwl, 10): 5, progressKeyFor(vwl): 1.0});
    await openCourse(tester, 'vwl');
    expect(find.text('Lecture 10 test'), findsOneWidget);
    expect(find.text('Not passed yet, best 5 of 8'), findsOneWidget);
    expect(await passedTests(scripts['vwl']!), 8);
    await tapTest(tester, 'Final test');
    expect(find.text('Opens after all 9 lecture tests'), findsOneWidget);
    expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed, isNull);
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
                child: QuestionView(TestItem(question, question.options, question.solution), checked: true, onAnswer: (_) {}))))),
          ));
          expect(tester.takeException(), isNull, reason: question.text);
        }
      }
    }
  });
}

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ub_content/ub_content.dart';
import 'package:ub_learn_plus/course_view.dart';
import 'package:ub_learn_plus/look.dart';
import 'package:ub_learn_plus/main.dart';
import 'package:ub_learn_plus/progress.dart';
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
    expect(find.text('${i + 1} / 8'), findsOneWidget);
    await answer(tester, right: i < right);
    await press(tester, find.text('Check answer'));
    expect(find.text('Next question'), i < 7 ? findsOneWidget : findsNothing);
    expect(find.textContaining('Reread'), findsOneWidget);
    await press(tester, find.text(i < 7 ? 'Next question' : 'See result'));
    expect(tester.takeException(), isNull);
  }
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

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

  test('a course is completed only with reading, all sheet tests and the final test', () async {
    final prefs = await SharedPreferences.getInstance();
    expect(statusOf(mathematik1, prefs), CourseStatus.active);
    expect(statusOf(bwl, prefs), CourseStatus.ready);
    for (final (course, script) in [(mathematik1, maths), (vwl, scripts['vwl']!)]) {
      for (var i = 0; i < script.sheets.length; i++) { await storeScore(prefs, course, script.numberOf(i), 6); }
      expect(CourseSteps(prefs, script).tests, isTrue);
      await storeScore(prefs, course, null, 13);
      expect(CourseSteps(prefs, script).completed, isFalse);
      await storeScore(prefs, course, null, 14);
      // A worse attempt later does not take the test away again.
      await storeScore(prefs, course, null, 3);
      expect(bestScore(prefs, course, null), 14);
    }
    expect(statusOf(mathematik1, prefs), CourseStatus.completed);
    expect(statusOf(vwl, prefs), CourseStatus.ready, reason: 'not read yet');
    await prefs.setBool(completedKeyFor(vwl), true);
    expect(statusOf(vwl, prefs), CourseStatus.completed);
  });

  testWidgets('the course view leads to a sheet test, which can be failed and then passed', (tester) async {
    phone(tester);
    await openCourse(tester, 'mathematik_1');
    expect(find.text('Not completed yet'), findsOneWidget);
    expect(find.text('Done, 100%'), findsOneWidget);
    expect(find.text('0 of 10 passed'), findsOneWidget);
    expect(find.text('Opens after all 10 sheet tests'), findsOneWidget);
    expect(find.text('Test not taken yet'), findsNWidgets(10));
    await press(tester, find.text('Sheet tests'));
    expect(find.text('SHEET 1 TEST'), findsOneWidget);
    expect(find.text('6 of 8 (75%)'), findsOneWidget);
    await press(tester, find.text('Start test'));
    await takeSheetTest(tester, right: 5);
    expect(find.text('Not passed yet'), findsOneWidget);
    expect(find.textContaining('Answer: '), findsNWidgets(3));
    await press(tester, find.text('Try again'));
    await takeSheetTest(tester, right: 6);
    expect(find.text('Passed'), findsOneWidget);
    expect(find.text('6 of 8 correct. You need 6 to pass.'), findsOneWidget);
    await press(tester, find.text('See course progress'));
    expect(find.text('1 of 10 passed'), findsOneWidget);
    expect(find.text('Passed, 6 of 8'), findsOneWidget);
    // The next open test comes first now, and back leads to the overview.
    await press(tester, find.text('Sheet tests'));
    expect(find.text('SHEET 2 TEST'), findsOneWidget);
    await press(tester, find.byType(BackButton));
    await press(tester, find.byType(BackButton));
    expect(find.text('Hey Kossivi,'), findsOneWidget);
  });

  testWidgets('leaving a sheet test asks first, and the answer is explained with the right lesson', (tester) async {
    phone(tester);
    await openCourse(tester, 'functional_programming');
    await press(tester, find.text('Sheet tests'));
    await press(tester, find.text('Start test'));
    expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed, isNull);
    await answer(tester, right: false);
    await press(tester, find.text('Check answer'));
    final lesson = shown(tester).question.lesson;
    await press(tester, find.text('Reread $lesson'));
    expect(find.text(lesson), findsOneWidget);
    expect(find.text('Start reading'), findsNothing);
    expect(find.byType(TestCard), findsNothing);
    await press(tester, find.byType(BackButton));
    // Looking a lesson up is not reading the course.
    expect((await SharedPreferences.getInstance()).getKeys(), isEmpty);
    await press(tester, find.byType(BackButton));
    expect(find.text('Leave the test?'), findsOneWidget);
    await press(tester, find.text('Stay'));
    expect(find.byType(SheetTestScreen), findsOneWidget);
    await press(tester, find.byType(BackButton));
    await press(tester, find.text('Leave'));
    expect(find.text('SHEET 1 TEST'), findsOneWidget);
    expect((await SharedPreferences.getInstance()).getKeys(), isEmpty);
  });

  testWidgets('the final test keeps its answers and completes the course', (tester) async {
    phone(tester);
    SharedPreferences.setMockInitialValues({for (var i = 1; i <= 10; i++) bestKeyFor(mathematik1, i): 8});
    await openCourse(tester, 'mathematik_1');
    expect(find.text('10 of 10 passed'), findsOneWidget);
    await press(tester, find.text('Final test'));
    expect(find.text('14 of 20 (70%)'), findsOneWidget);
    await press(tester, find.text('Start final test'));
    final first = shown(tester).question.text;
    for (var i = 0; i < 5; i++) {
      await answer(tester, right: i > 0);
      await press(tester, find.text('Next'));
    }
    // No solution is shown before the end.
    expect(find.text('Correct'), findsNothing);
    // Leaving, even closing the app, keeps the attempt.
    await tester.pumpWidget(const SizedBox.shrink());
    await openCourse(tester, 'mathematik_1');
    await press(tester, find.text('Final test'));
    await press(tester, find.textContaining('min left'));
    expect(find.text('6 / 20'), findsOneWidget);
    for (var i = 0; i < 5; i++) { await press(tester, find.text('Previous')); }
    expect(shown(tester).question.text, first);
    for (var i = 0; i < 19; i++) { await press(tester, find.text('Next')); }
    await press(tester, find.text('Hand in'));
    expect(find.textContaining('15 questions have no answer yet'), findsOneWidget);
    await press(tester, find.text('Go back'));
    expect(find.text('6 / 20'), findsOneWidget);
    for (var i = 5; i < 20; i++) {
      await answer(tester, right: i < 18);
      if (i < 19) await press(tester, find.text('Next'));
    }
    await press(tester, find.text('Hand in'));
    await press(tester, find.widgetWithText(TextButton, 'Hand in'));
    expect(find.text('17 of 20 correct. You need 14 to pass.'), findsOneWidget);
    await press(tester, find.text('See course progress'));
    expect(find.text('Completed'), findsOneWidget);
    expect(find.text('All 3 steps are done.'), findsOneWidget);
    expect(find.text('Passed, 17 of 20'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(RunningFinal.keyFor(mathematik1)), isNull);
    await press(tester, find.byType(BackButton));
    expect(find.text('Completed courses'), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a final test whose time is up is handed in', (tester) async {
    phone(tester);
    SharedPreferences.setMockInitialValues({for (var i = 1; i <= 10; i++) bestKeyFor(mathematik1, i): 8});
    final prefs = await SharedPreferences.getInstance();
    final run = RunningFinal.start(prefs, maths);
    for (final item in run.items.take(4)) { item.answer = item.question.solution; }
    await run.store(prefs, mathematik1);
    final stored = jsonDecode(prefs.getString(RunningFinal.keyFor(mathematik1))!) as Map<String, dynamic>;
    stored['end'] = DateTime.now().subtract(const Duration(minutes: 1)).millisecondsSinceEpoch;
    await prefs.setString(RunningFinal.keyFor(mathematik1), jsonEncode(stored));
    await openCourse(tester, 'mathematik_1');
    await press(tester, find.text('Final test'));
    await press(tester, find.text('Time is up. See result'));
    expect(find.text('Time is up. 4 of 20 correct. You need 14 to pass.'), findsOneWidget);
    expect(find.textContaining('You: no answer'), findsNWidgets(16));
    expect(bestScore(prefs, mathematik1, null), 4);
    await press(tester, find.byType(BackButton));
    expect(find.text('4 of 20, not passed'), findsOneWidget);
    expect(find.text('Take it again'), findsOneWidget);
  });

  testWidgets('the final test stays closed until all sheet tests are passed', (tester) async {
    phone(tester);
    SharedPreferences.setMockInitialValues({for (var i = 1; i <= 9; i++) bestKeyFor(mathematik1, i): 8, bestKeyFor(mathematik1, 10): 5});
    await openCourse(tester, 'mathematik_1');
    expect(find.text('Not passed yet, best 5 of 8'), findsOneWidget);
    await press(tester, find.text('Final test'));
    expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed, isNull);
    expect(find.text('Opens after all 10 sheet tests'), findsOneWidget);
  });

  testWidgets('the reading page has a test after each sheet', (tester) async {
    phone(tester);
    // Shortly before the end of the last lecture.
    SharedPreferences.setMockInitialValues({progressKeyFor(vwl): .9999, startedKeyFor(vwl): true});
    await openCourse(tester, 'vwl');
    expect(find.text('Lecture tests'), findsOneWidget);
    await press(tester, find.text('Reading'));
    final card = find.text('Lecture 10 test');
    await press(tester, card);
    expect(find.text('LECTURE 10 TEST'), findsOneWidget);
    await press(tester, find.byType(BackButton));
    await press(tester, find.text('Final test'));
    expect(find.text('Opens after all 9 lecture tests'), findsOneWidget);
    expect(tester.takeException(), isNull);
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
              child: StudyPage(children: [QuestionView(TestItem(question, question.options, question.solution), checked: true, onAnswer: (_) {})])),
          ));
          expect(tester.takeException(), isNull, reason: question.text);
        }
      }
    }
  });
}

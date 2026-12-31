import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ub_content/ub_content.dart';
import 'package:ub_learn_plus/github_progress.dart';
import 'package:ub_learn_plus/progress.dart';
import 'package:ub_learn_plus/progress_store.dart';
import 'package:ub_learn_plus/reader.dart';
import 'package:ub_learn_plus/tests.dart';

final maths = scripts['mathematik_1']!;

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({startedKeyFor(mathematik1): true});
    ProgressStore.useMemory();
  });

  Future<void> press(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  // A running test of sheet 1: 1.1 is all right, 1.2 has one mistake, 1.3 is all wrong and the rest is open.
  RunningTest halfDone() {
    final items = drawTest(maths, 1);
    String wrong(TestItem item) => item.question.isTyped ? '-1' : item.options.firstWhere((one) => one != item.question.solution);
    var mistake = false;
    for (final item in items) {
      final lesson = item.question.lesson;
      if (lesson.compareTo('1.3') > 0) continue;
      final bad = lesson == '1.3' || lesson == '1.2' && !mistake;
      if (lesson == '1.2') mistake = true;
      item.answer = bad ? wrong(item) : item.question.solution;
    }
    return RunningTest(1, DateTime.now().add(const Duration(minutes: 20)), items, at: items.indexWhere((item) => !item.answered));
  }

  test('an exercise is green from 90 % right answers, yellow from 60 %, and red below', () {
    Mastery of(int right, int answered, int count) => ExerciseResult('1.1', right, answered, count).mastery;
    expect([of(5, 5, 5), of(9, 10, 10), of(1, 1, 1)], everyElement(Mastery.clear));
    expect([of(4, 5, 5), of(3, 5, 5), of(2, 3, 3)], everyElement(Mastery.okay));
    expect([of(2, 5, 5), of(1, 2, 2), of(0, 1, 1), of(1, 1, 6)], everyElement(Mastery.again));
    expect(of(0, 0, 4), Mastery.open);
  });

  test('the result of a test is kept and synced, and the newer one wins', () async {
    final store = await ProgressStore.open();
    final run = halfDone();
    await run.finish(store, mathematik1);
    final results = ExerciseResult.last(store, maths, 1);
    expect({for (final one in results) one.lesson: one.mastery}, {'1.1': Mastery.clear, '1.2': Mastery.okay, '1.3': Mastery.again,
      '1.4': Mastery.open, '1.5': Mastery.open, '1.6': Mastery.open});
    expect(results.fold(0, (sum, one) => sum + one.count), run.items.length);
    final cloud = progressSnapshot(store), time = store.resultUpdated(mathematik1, 1);
    ProgressStore.useMemory();
    final phone = await ProgressStore.open();
    expect(ExerciseResult.last(phone, maths, 1), isEmpty);
    await mergeProgress(phone, cloud);
    expect(ExerciseResult.last(phone, maths, 1).first.mastery, Mastery.clear);
    expect((phone.result(mathematik1, 1), phone.resultUpdated(mathematik1, 1)), (store.result(mathematik1, 1), time));
    await phone.saveResult(mathematik1, 1, '{"1.1":[0,1,5],"77.1":[1,1,1]}');
    await mergeProgress(phone, cloud);
    // Exercises that the course does not have are left out.
    expect([for (final one in ExerciseResult.last(phone, maths, 1)) (one.lesson, one.mastery)], [('1.1', Mastery.again)]);
    // Files from before this feature have no results.
    for (final row in (cloud['courses'] as Map).values) { (row as Map).remove('results'); }
    await mergeProgress(phone, cloud);
    expect(phone.result(mathematik1, 1), startsWith('{"1.1":[0'));
  });

  testWidgets('the red button ends a test, the score counts and every exercise gets its colour', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final store = await ProgressStore.open(), state = TestState()..open = true..run = halfDone();
    final items = state.run!.items, right = items.where((item) => item.correct).length;
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: SingleChildScrollView(child: TestPanel(maths, 1, store, state, started: true, onScore: () {})))));
    await press(tester, find.text('End test'));
    final open = items.where((item) => !item.answered).length;
    expect(find.text('$open questions have no answer yet and will count as wrong. Your score is saved.'), findsOneWidget);
    await press(tester, find.text('Keep going'));
    expect(state.run, isNotNull);
    await press(tester, find.text('End test'));
    await press(tester, find.widgetWithText(TextButton, 'End test'));
    expect(state.run, isNull);
    expect(store.running(mathematik1, 1), isNull);
    expect(bestScore(store, mathematik1, 1), right * storedSection ~/ items.length);
    expect(find.text('$right of ${items.length} correct. You need ${TestRules.of(maths, 1).pass} to pass.'), findsOneWidget);
    for (final title in ['Must be visited again (1)', 'Okay (1)', 'Clear mastery (1)', 'Not answered (3)']) { expect(find.text(title), findsOneWidget); }
    // The one that needs the most work comes first.
    expect(tester.getTopLeft(find.text('Must be visited again (1)')).dy, lessThan(tester.getTopLeft(find.text('Okay (1)')).dy));
    await press(tester, find.text('1.3  ${lessonOf(maths, '1.3').title}'));
    expect(find.byType(ReadingScreen), findsOneWidget);
    expect(find.text('Must be visited again'), findsOneWidget);
    await press(tester, find.byType(BackButton));
    await press(tester, find.text('Close test'));
    await press(tester, find.text('Sheet 1 test'));
    expect(find.text('Your last result: $right of ${items.length} correct'), findsOneWidget);
    expect(find.text('Must be visited again (1)'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

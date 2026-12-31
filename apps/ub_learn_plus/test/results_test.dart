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

  test('the result of a test is kept and synced, and the newer one wins', () async {
    final store = await ProgressStore.open();
    final run = halfDone();
    await run.finish(store, mathematik1);
    final results = ExerciseResult.last(store, maths, 1);
    Object scores(List<ExerciseResult> all) => [for (final one in all) (one.lesson, one.right, one.answered, one.count)];
    int asked(String lesson) => run.items.where((item) => item.question.lesson == lesson).length;
    expect(scores(results), [('1.1', asked('1.1'), asked('1.1'), asked('1.1')), ('1.2', asked('1.2') - 1, asked('1.2'), asked('1.2')),
      ('1.3', 0, asked('1.3'), asked('1.3')), for (final open in ['1.4', '1.5', '1.6']) (open, 0, 0, asked(open))]);
    expect(results.fold(0, (sum, one) => sum + one.count), run.items.length);
    final cloud = progressSnapshot(store), time = store.resultUpdated(mathematik1, 1);
    ProgressStore.useMemory();
    final phone = await ProgressStore.open();
    expect(ExerciseResult.last(phone, maths, 1), isEmpty);
    await mergeProgress(phone, cloud);
    expect(scores(ExerciseResult.last(phone, maths, 1)), scores(results));
    expect((phone.result(mathematik1, 1), phone.resultUpdated(mathematik1, 1)), (store.result(mathematik1, 1), time));
    await phone.saveResult(mathematik1, 1, '{"1.1":[0,1,5],"77.1":[1,1,1]}');
    await mergeProgress(phone, cloud);
    // Exercises that the course does not have are left out.
    expect(scores(ExerciseResult.last(phone, maths, 1)), [('1.1', 0, 1, 5)]);
    // Files from before this feature have no results.
    for (final row in (cloud['courses'] as Map).values) { (row as Map).remove('results'); }
    await mergeProgress(phone, cloud);
    expect(phone.result(mathematik1, 1), startsWith('{"1.1":[0'));
  });

  testWidgets('the red button ends a test, the score counts and the last attempt is shown', (tester) async {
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
    expect(find.text('$right of ${items.length} correct'), findsOneWidget);
    expect(find.text('$right right'), findsOneWidget);
    expect(find.text('${TestRules.of(maths, 1).pass} to pass'), findsOneWidget);
    await press(tester, find.text('Close test'));
    await press(tester, find.text('Sheet 1 test'));
    expect(find.text('Last attempt: $right of ${items.length}'), findsOneWidget);
    // The script shows the last attempt of every exercise beside its number.
    for (final one in ExerciseResult.last(store, maths, 1).where((one) => one.lesson == '1.3' || one.lesson == '1.4')) {
      await tester.pumpWidget(MaterialApp(home: ReadingScreen(maths, review: one.lesson)));
      await tester.pumpAndSettle();
      expect(find.text('Last attempt: ${one.right} of ${one.count}'), one.answered == 0 ? findsNothing : findsOneWidget, reason: one.lesson);
      await tester.pumpWidget(const SizedBox.shrink());
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('a test that ends far down on the page shows its score', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final store = await ProgressStore.open();
    await halfDone().save(store, mathematik1);
    await tester.pumpWidget(MaterialApp(home: ReadingScreen(maths)));
    await tester.pumpAndSettle();
    await press(tester, find.byKey(const ValueKey('more')));
    await press(tester, find.byKey(const ValueKey('contents')));
    await press(tester, find.byKey(const ValueKey('menu-test-0')));
    await press(tester, find.text('End test'));
    await press(tester, find.widgetWithText(TextButton, 'End test'));
    expect(tester.getTopLeft(find.textContaining(' to pass')).dy, inInclusiveRange(60, 700));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}

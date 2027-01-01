import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ub_content/ub_content.dart';
import 'package:ub_learn_plus/home.dart';
import 'package:ub_learn_plus/pads.dart';
import 'package:ub_learn_plus/progress.dart';
import 'package:ub_learn_plus/progress_store.dart';
import 'package:ub_learn_plus/reader.dart';
import 'package:ub_learn_plus/tests.dart';

final maths = scripts['mathematik_1']!;

void phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({startedKeyFor(mathematik1): true});
    ProgressStore.useMemory();
  });

  testWidgets('the truth table of a question is filled in by tapping, and shows the solution after the check', (tester) async {
    phone(tester);
    final store = await ProgressStore.open();
    final question = questions['mathematik_1']!.firstWhere((one) => one.text.startsWith('In which rows is'));
    final run = RunningTest(1, DateTime.now().add(const Duration(minutes: 20)), [TestItem(question, question.options)]);
    final state = TestState()..open = true..run = run;
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: SingleChildScrollView(child: TestPanel(maths, 1, store, state, started: true, onScore: () {})))));
    String cell(int row, int column) => tester.widgetList<Text>(find.descendant(of: find.byKey(ValueKey('cell-$row-$column')), matching: find.byType(Text))).single.data!;
    Future<void> tap(int row, int column) async {
      await tester.ensureVisible(find.byKey(ValueKey('cell-$row-$column')));
      await tester.tap(find.byKey(ValueKey('cell-$row-$column')));
      await tester.pump();
    }
    expect(cell(0, 0), '');
    await tap(0, 0);
    expect(cell(0, 0), '1');
    await tap(0, 0);
    expect(cell(0, 0), '0');
    await tap(0, 0);
    expect(cell(0, 0), '');
    await tap(0, 0);
    await tap(7, 2);
    expect(state.pads.values.single.cells, {(0, 0): true, (7, 2): true});
    // The help is one tap away.
    expect(find.text('Theory that helps'), findsOneWidget);
    run.items.single.answer = question.solution;
    run.check();
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: SingleChildScrollView(child: TestPanel(maths, 1, store, state, key: UniqueKey(), started: true, onScore: () {})))));
    expect([for (var row = 0; row < 8; row++) cell(row, 2)].join(), '10100001');
    expect(find.textContaining('solved'), findsOneWidget);
    await tap(3, 2);
    expect(state.pads.values.single.cells, hasLength(2));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('the notepad takes the finger, so the page does not scroll below it', (tester) async {
    phone(tester);
    final state = PadState(), scroll = ScrollController();
    addTearDown(scroll.dispose);
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: SingleChildScrollView(controller: scroll,
      child: Column(children: [NotePad(state), const SizedBox(height: 2000)])))));
    await tester.tap(find.text('Notepad'));
    await tester.pumpAndSettle();
    final pad = find.byKey(const ValueKey('notepad'));
    await tester.dragFrom(tester.getCenter(pad), const Offset(30, -90));
    await tester.pumpAndSettle();
    expect(scroll.offset, 0);
    expect(state.lines, hasLength(1));
    expect(state.lines.single.length, greaterThan(1));
    await tester.tapAt(tester.getCenter(pad));
    await tester.pumpAndSettle();
    expect(state.lines, hasLength(2));
    await tester.tap(find.byTooltip('Undo the last line'));
    await tester.pumpAndSettle();
    expect(state.lines, hasLength(1));
    final before = tester.getSize(pad).height;
    await tester.tap(find.byTooltip('More space'));
    await tester.pumpAndSettle();
    expect(tester.getSize(pad).height, greaterThan(before));
    // Closing keeps what was written.
    await tester.tap(find.byTooltip('Close the notepad'));
    await tester.pumpAndSettle();
    expect(pad, findsNothing);
    await tester.tap(find.text('Notepad'));
    await tester.pumpAndSettle();
    expect(state.lines, hasLength(1));
    await tester.tap(find.byTooltip('Clear the notepad'));
    await tester.pumpAndSettle();
    expect(state.lines, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the home page shows a running test and the best result of one that is not passed', (tester) async {
    phone(tester);
    SharedPreferences.setMockInitialValues({startedKeyFor(mathematik1): true, lastCourseKey: mathematik1.id});
    final store = await ProgressStore.open();
    final run = RunningTest.start(store, maths, 1);
    for (final item in run.items.take(run.items.length ~/ 2)) { item.answer = item.question.solution; }
    await run.save(store, mathematik1);
    await storeScore(store, mathematik1, 2, 4);
    await storeScore(store, mathematik1, 3, storedSection);
    final steps = CourseSteps(store, maths), half = run.items.length ~/ 2 / run.items.length;
    expect(steps.running, (section: 1, answered: run.items.length ~/ 2, count: run.items.length));
    expect((steps.shares[1], steps.shares[2], steps.shares[4], steps.passed), (half, .5, 0, 1));
    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('nav-courses')));
    await tester.pumpAndSettle();
    final card = find.byKey(const ValueKey('course-mathematik_1'));
    Finder box(String key) => find.descendant(of: card, matching: find.byKey(ValueKey(key)));
    expect(box('box-1-${(half * 100).round()}'), findsOneWidget);
    expect(box('box-2-50'), findsOneWidget);
    expect(box('box-3-100'), findsOneWidget);
    expect(box('box-4-0'), findsOneWidget);
    // Once it is handed in, no test is running any more.
    await run.finish(store, mathematik1);
    expect(CourseSteps(store, maths).running, isNull);
    expect(tester.takeException(), isNull);
  });
}

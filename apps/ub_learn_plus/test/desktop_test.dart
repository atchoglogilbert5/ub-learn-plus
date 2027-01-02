import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ub_learn_plus/ai_engine.dart';
import 'package:ub_learn_plus/ai_usage.dart';
import 'package:ub_learn_plus/desktop.dart';
import 'package:ub_content/ub_content.dart';
import 'package:ub_learn_plus/pace.dart';
import 'package:ub_learn_plus/progress.dart';
import 'package:ub_learn_plus/progress_store.dart';
import 'package:ub_learn_plus/unclear.dart';
import 'package:ub_learn_plus/usage.dart';

void main() {
  testWidgets('Desktop merges Courses & Contents with timeline deadlines and pace controls', (tester) async {
    AiEngine.openAiConnected = () async => false;
    var reads = 0;
    AiUsage.read = () async {
      reads++;
      return (openai: null, claude: null);
    };
    SharedPreferences.setMockInitialValues({});
    ProgressStore.useMemory();
    PaceController.resetInstance();
    UseCounter.pausedForInactivity.value = false;
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MaterialApp(theme: ThemeData.dark(), home: const DesktopHome()));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('desktop-assignments')), findsOneWidget);
    expect(tester.getTopLeft(find.byKey(const ValueKey('ai-usage'))).dy,
        greaterThan(tester.getBottomLeft(find.byKey(const ValueKey('desktop-assignments'))).dy));
    final originalReads = reads;
    await tester.tap(find.byKey(const ValueKey('refresh-ai-usage')));
    await tester.pumpAndSettle();
    expect(reads, originalReads + 1);
    await tester.tap(find.byTooltip('Navigation'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('desktop-nav-courses')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('desktop-nav-courses')));
    await tester.pumpAndSettle();
    for (final period in ['Day', 'Week', 'Month']) {
      expect(find.byKey(ValueKey('desktop-mini-stats-$period')), findsOneWidget);
    }
    final timer = find.byKey(const ValueKey('desktop-today-timer'));
    expect(timer, findsOneWidget);
    expect(tester.getTopLeft(timer).dy, lessThan(44));
    final previous = UseCounter.today.value;
    UseCounter.today.value = 5169;
    await tester.pump();
    expect(find.text('Today 1h 26min 09s'), findsOneWidget);
    UseCounter.today.value = 5220;
    await tester.pump();
    expect(find.text('Today 1h 27min 00s'), findsOneWidget);
    UseCounter.today.value = previous;
    await tester.pump();

    await tester.ensureVisible(find.byKey(const ValueKey('desktop-course-mathematik_1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('desktop-course-mathematik_1')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('desktop-tab-mathematik_1')), findsOneWidget);
    // Single merged panel instead of separate attached Courses / Contents tabs.
    expect(find.byKey(const ValueKey('desktop-merged-panel')), findsOneWidget);
    expect(find.byKey(const ValueKey('desktop-panel-courses')), findsNothing);
    expect(find.byKey(const ValueKey('desktop-panel-contents')), findsNothing);
    expect(find.byKey(const ValueKey('pace-control-bar')), findsOneWidget);

    // Keyboard scrolling still works.
    final reading = find.descendant(
      of: find.byKey(const ValueKey('desktop-reader-mathematik_1')),
      matching: find.byType(CustomScrollView),
    );
    final controller = tester.widget<CustomScrollView>(reading).controller!;
    final initial = controller.offset;
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(controller.offset, greaterThan(initial));
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();
    expect(controller.offset, closeTo(initial, 1));
    controller.jumpTo(initial);
    await tester.pumpAndSettle();

    // First lesson shows counts and deadlines; status icon sits left of concept deadline.
    final first = find.byKey(const ValueKey('outline-toggle-lesson:1.1'));
    final second = find.byKey(const ValueKey('outline-toggle-lesson:1.2'));
    final scroll = find.descendant(of: find.byKey(const ValueKey('desktop-outline')), matching: find.byType(Scrollable));
    bool expanded(Finder toggle) => (tester.widget<IconButton>(toggle).icon as Icon).icon == Icons.expand_more;
    await tester.scrollUntilVisible(first, 100, scrollable: scroll);
    expect(expanded(first), isTrue);

    final script = scripts['mathematik_1']!;
    final firstLesson = script.sheets.first.lessons.first;
    final firstConceptId = firstLesson.concepts.first.id;
    final conceptKey = '${script.course.id}/$firstConceptId';
    final statusOpen = find.byKey(ValueKey('status-open-$conceptKey'));
    final deadline = find.byKey(ValueKey('deadline-$conceptKey'));
    await tester.scrollUntilVisible(deadline, 100, scrollable: scroll);
    expect(statusOpen, findsOneWidget);
    expect(deadline, findsOneWidget);
    expect(tester.getTopLeft(deadline).dx, lessThan(tester.getTopLeft(statusOpen).dx));

    expect(find.byKey(const ValueKey('active-forecast')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('pace-plus')));
    await tester.pumpAndSettle();
    expect(PaceController.instance.selected.rate,11.0);
    await tester.tap(find.byKey(const ValueKey('pace-minus')));
    await tester.pumpAndSettle();
    expect(PaceController.instance.selected.rate,10.0);

    // Clarity counts update cleanly as marks change.
    final counts = find.byKey(const ValueKey('outline-count-lesson:1.1'));
    final store = await ProgressStore.open();
    await store.markStarted(script.course);
    await tester.tap(find.byKey(const ValueKey('pace-plus')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('timeline-cursor')), findsOneWidget);
    final handle = find.byKey(const ValueKey('cursor-handle'));
    final reset = find.byKey(const ValueKey('reset-cursor'));
    final before = PaceController.instance.state.elapsedSeconds;
    await tester.drag(handle, const Offset(0, 40));
    await tester.pumpAndSettle();
    expect(reset,findsOneWidget);
    expect(PaceController.instance.state.elapsedSeconds,before);
    await tester.tap(reset);
    await tester.pumpAndSettle();
    expect(reset,findsNothing);
    final ids = conceptsOfLesson(script, firstLesson).toList();
    for (final id in ids.skip(1)) {
      await store.saveUnclear(script.course, clearId(id), const [[0, 1]], '');
    }
    await store.saveUnclear(script.course, ids.first, const [[0, 1]], '');
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(counts, -100, scrollable: scroll);
    expect(find.descendant(of: counts, matching: find.byIcon(Icons.radio_button_unchecked)), findsNothing);
    expect(find.descendant(of: counts, matching: find.byIcon(Icons.error_outline)), findsOneWidget);
    expect(find.descendant(of: counts, matching: find.text('1')), findsOneWidget);
    // Unclear concept icon is right of its deadline too.
    final statusUnclear = find.byKey(ValueKey('status-unclear-$conceptKey'));
    await tester.scrollUntilVisible(deadline, 100, scrollable: scroll);
    expect(statusUnclear, findsOneWidget);
    final trail = find.byKey(ValueKey('trail-$conceptKey'));
    expect(trail, findsNothing);
    final pace = PaceController.instance;
    pace.setActiveConcept(conceptKey);
    pace.tickActiveSecond();
    await tester.pump();
    expect(tester.widget<FractionallySizedBox>(trail).heightFactor, inExclusiveRange(0, 1));
    expect((tester.widget<FractionallySizedBox>(trail).child as ColoredBox).color, const Color(0xfff87171));
    expect(tester.getTopLeft(deadline).dx, lessThan(tester.getTopLeft(statusUnclear).dx));

    await store.saveUnclear(script.course, ids.first, const [], '');
    await store.saveUnclear(script.course, clearId(ids.first), const [[0, 1]], '');
    await tester.pumpAndSettle();
    expect(tester.widget<FractionallySizedBox>(trail).heightFactor, 1);
    expect((tester.widget<FractionallySizedBox>(trail).child as ColoredBox).color, const Color(0xff4ade80));
    expect(counts, findsNothing);

    final section = script.numberOf(0);
    final badge = find.byKey(ValueKey('test-status-mathematik_1-$section'));
    await tester.scrollUntilVisible(badge, 160, scrollable: scroll);
    expect(tester.widget<Text>(badge).data,'Not taken');
    await store.saveBest(script.course,section,3);
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(badge).data,'Failed');
    await store.saveBest(script.course,section,6);
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(badge).data,'Passed');
    // Independent multi-branch expand/collapse.
    await tester.scrollUntilVisible(first, -100, scrollable: scroll);
    await tester.tap(first);
    await tester.pumpAndSettle();
    expect(expanded(first), isFalse);
    await tester.scrollUntilVisible(second, 100, scrollable: scroll);
    await tester.tap(second);
    await tester.pumpAndSettle();
    expect(expanded(second), isTrue);
    await tester.scrollUntilVisible(first, -100, scrollable: scroll);
    await tester.tap(first);
    await tester.pumpAndSettle();
    expect(expanded(first), isTrue);

    // Hide panel and close tab.
    await tester.tap(find.byTooltip('Toggle contents'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('desktop-merged-panel')), findsNothing);
    await tester.tap(find.byTooltip('Close Mathematics I'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('desktop-tab-mathematik_1')), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
}

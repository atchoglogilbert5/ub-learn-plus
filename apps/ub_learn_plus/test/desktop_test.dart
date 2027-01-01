import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ub_learn_plus/ai_engine.dart';
import 'package:ub_learn_plus/ai_usage.dart';
import 'package:ub_learn_plus/desktop.dart';
import 'package:ub_content/ub_content.dart';
import 'package:ub_learn_plus/progress.dart';
import 'package:ub_learn_plus/progress_store.dart';
import 'package:ub_learn_plus/unclear.dart';

void main() {
  testWidgets('Desktop opens a course and can hide its outline', (tester) async {
    AiEngine.openAiConnected = () async => false;
    AiUsage.read = () async => (openai: null, claude: null);
    SharedPreferences.setMockInitialValues({});
    ProgressStore.useMemory();
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(theme: ThemeData.dark(), home: const DesktopHome()));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('desktop-assignments')), findsOneWidget);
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
    await tester.ensureVisible(find.byKey(const ValueKey('desktop-course-mathematik_1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('desktop-course-mathematik_1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('desktop-tab-mathematik_1')), findsOneWidget);
    expect(find.text('Contents'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('desktop-panel-courses')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('desktop-outline')), findsNothing);
    expect(find.byKey(const ValueKey('desktop-course-mathematik_1')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('desktop-panel-contents')));
    await tester.pumpAndSettle();
    final reading = find.descendant(of: find.byKey(const ValueKey('desktop-reader-mathematik_1')),
      matching: find.byType(CustomScrollView));
    final controller = tester.widget<CustomScrollView>(reading).controller!;
    final initial = controller.offset;
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(controller.offset, greaterThan(initial));
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();
    expect(controller.offset, closeTo(initial, 1));
    // A key moves the text a little in every frame, and a held one at an even speed.
    Future<List<double>> frames(int count) async => [for (var i = 0; i < count; i++) await () async {
      final before = controller.offset;
      await tester.pump(const Duration(milliseconds: 16));
      return controller.offset - before;
    }()];
    await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    final start = await frames(20);
    expect(start.every((one) => one > 0 && one < 20), isTrue, reason: '$start');
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.arrowDown);
    final held = await frames(20);
    expect(held.every((one) => one > 10 && one < 16), isTrue, reason: '$held');
    await tester.sendKeyUpEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    final stopped = controller.offset;
    await tester.pump(const Duration(seconds: 1));
    expect(controller.offset, stopped);
    controller.jumpTo(initial);
    await tester.pumpAndSettle();

    final first = find.byKey(const ValueKey('outline-toggle-lesson:1.1'));
    final second = find.byKey(const ValueKey('outline-toggle-lesson:1.2'));
    final scroll = find.descendant(of: find.byKey(const ValueKey('desktop-outline')), matching: find.byType(Scrollable));
    bool expanded(Finder toggle) => (tester.widget<IconButton>(toggle).icon as Icon).icon == Icons.expand_more;
    expect(expanded(first), isTrue);
    final counts = find.byKey(const ValueKey('outline-count-lesson:1.1'));
    final script = scripts['mathematik_1']!;
    final unchecked = conceptsOfLesson(script, script.sheets.first.lessons.first).length;
    expect(find.descendant(of: counts, matching: find.text('0')), findsNothing);
    expect(find.descendant(of: counts, matching: find.byIcon(Icons.error_outline)), findsNothing);
    expect(find.descendant(of: counts, matching: find.text('$unchecked')), findsOneWidget);
    expect(find.descendant(of: counts, matching: find.byIcon(Icons.check_circle_outline)), findsNothing);
    final store = await ProgressStore.open();
    final ids = conceptsOfLesson(script, script.sheets.first.lessons.first).toList();
    // Clear all except one unclear concept: only the error count remains.
    for (final id in ids.skip(1)) {
      await store.saveUnclear(script.course, clearId(id), const [[0, 1]], '');
    }
    await store.saveUnclear(script.course, ids.first, const [[0, 1]], '');
    await tester.pumpAndSettle();
    expect(find.descendant(of: counts, matching: find.byIcon(Icons.radio_button_unchecked)), findsNothing);
    expect(find.descendant(of: counts, matching: find.byIcon(Icons.error_outline)), findsOneWidget);
    expect(find.descendant(of: counts, matching: find.text('1')), findsOneWidget);
    // When every concept is clear, the entire counts group disappears.
    await store.saveUnclear(script.course, ids.first, const [], '');
    await store.saveUnclear(script.course, clearId(ids.first), const [[0, 1]], '');
    await tester.pumpAndSettle();
    expect(counts, findsNothing);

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
    await tester.scrollUntilVisible(second, 100, scrollable: scroll);
    expect(expanded(second), isTrue);
    await tester.tap(find.byTooltip('Toggle contents'));
    await tester.pumpAndSettle();
    expect(find.text('Contents'), findsNothing);
    await tester.tap(find.byTooltip('Close Mathematics I'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('desktop-tab-mathematik_1')), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
}

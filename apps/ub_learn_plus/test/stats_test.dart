import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ub_content/ub_content.dart';
import 'package:ub_learn_plus/github_progress.dart';
import 'package:ub_learn_plus/look.dart';
import 'package:ub_learn_plus/main.dart';
import 'package:ub_learn_plus/points.dart';
import 'package:ub_learn_plus/progress_store.dart';
import 'package:ub_learn_plus/stats.dart';
import 'package:ub_learn_plus/usage.dart';

void main() {
  setUpAll(() {
    final font = FontLoader('Roboto');
    for (final style in ['Regular', 'Medium', 'Bold']) {
      font.addFont(File('${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/Roboto-$style.ttf').readAsBytes().then(ByteData.sublistView));
    }
    return font.load();
  });
  var now = DateTime(2026, 12, 31, 12);
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    ProgressStore.useMemory();
    now = DateTime(2026, 12, 31, 12);
    pointsClock = () => now;
  });
  tearDown(() => pointsClock = DateTime.now);
  Usage use(Map<String, int> minutes, {int hour = 10, String course = 'bwl'}) => {
    for (final MapEntry(:key, :value) in minutes.entries) key: {'a': (hours: {hour: value * 60}, courses: {course: value * 60})}};
  Points points(Map<String, int> days) => (points: 0, total: 0, days: days, updated: 1);

  test('time is split at every hour and at midnight', () {
    final result = withUse(const {}, 'a', DateTime(2026, 12, 31, 22, 50), DateTime(2027, 1, 1, 0, 5), 'bwl');
    expect(result['2026-12-31']!['a']!.hours, {22: 600, 23: 3600});
    expect(result['2027-01-01']!['a']!.hours, {0: 300});
    expect(result['2026-12-31']!['a']!.courses, {'bwl': 4200});
    final more = withUse(result, 'b', DateTime(2027, 1, 1, 0, 10), DateTime(2027, 1, 1, 0, 11), null);
    expect(more['2027-01-01']!['b'], isA<DayUse>().having((use) => use.hours, 'hours', {0: 60}).having((use) => use.courses, 'courses', isEmpty));
    expect(jsonEncode(usageToJson(usageFromJson(jsonDecode(jsonEncode(usageToJson(more)))))), jsonEncode(usageToJson(more)));
  });
  test('the time of two devices is added, and nothing is counted twice', () async {
    final store = await ProgressStore.open();
    await store.addUse(DateTime(2026, 12, 31, 10), DateTime(2026, 12, 31, 10, 20), 'bwl');
    final first = jsonDecode(jsonEncode(progressSnapshot(store))) as Json;
    SharedPreferences.setMockInitialValues({});
    ProgressStore.useMemory();
    final other = await ProgressStore.open();
    await other.addUse(DateTime(2026, 12, 31, 10, 30), DateTime(2026, 12, 31, 10, 40), 'vwl');
    for (var i = 0; i < 3; i++) { await mergeProgress(other, first); }
    final stats = Stats(noPoints, other.usage.value, now);
    expect(stats.today, 30 * 60);
    expect(stats.byCourse.map((one) => (one.$1.id, one.$2)), [('bwl', 1200), ('vwl', 600)]);
    // The phone keeps it.
    ProgressStore.useMemory();
    expect(Stats(noPoints, (await ProgressStore.open()).usage.value, now).today, 30 * 60);
    // Damaged data changes nothing.
    for (final bad in ['x', {'2026-12-31': 5}, {'day': <String, dynamic>{}}, {'2026-12-31': {'a': {'hours': {'24': 5}, 'courses': <String, dynamic>{}}}},
      {'2026-12-31': {'a': {'hours': {'3': -5}, 'courses': <String, dynamic>{}}}}]) {
      await expectLater(mergeProgress(other, {...first, 'usage': bad}), throwsFormatException);
    }
  });
  test('rows of days, averages and records', () {
    final stats = Stats(points({'2026-12-28': 40, '2026-12-31': 10}), use({'2026-12-20': 6, '2026-12-21': 6, '2026-12-22': 6, '2026-12-23': 6, '2026-12-25': 4, '2026-12-29': 30, '2026-12-30': 90}), now);
    expect((stats.streak, stats.longest, stats.daysLearned), (4, 4, 8));
    expect(stats.span, 12);
    expect(stats.pointsPerDay, closeTo(50 / 12, 1e-9));
    expect(stats.pointsPerWeek, closeTo(50 / 12 * 7, 1e-9));
    expect(spent(stats.timePerDay), '12 min');
    expect((stats.thisWeek, stats.weekBefore), (124 * 60, 24 * 60));
    expect((stats.bestHour, stats.bestDay), (10, (DateTime(2026, 12, 30), 5400)));
    // A day that is not over yet breaks nothing, a missed one does.
    final row = use({'2026-12-29': 30, '2026-12-30': 90});
    expect(Stats(noPoints, row, now).streak, 2);
    expect(Stats(noPoints, row, DateTime(2027, 1, 1, 8)).streak, 0);
    // On the first days a week is as long as it is.
    expect(Stats(points({'2026-12-31': 10}), const {}, now).pointsPerWeek, 10);
    expect(Stats(noPoints, const {}, now), isA<Stats>().having((s) => (s.streak, s.longest, s.span, s.bestHour, s.bestDay, s.pointsPerDay), 'empty', (0, 0, 1, null, null, 0.0)));
    expect([0, 59, 60, 3600, 4800, 90000].map(spent), ['0 min', '1 min', '1 min', '1 h', '1 h 20 min', '25 h']);
    expect([nextGoal(0, [3, 7]), nextGoal(3, [3, 7]), nextGoal(7, [3, 7]), nextGoal(15, [3, 7])], [3, 7, 14, 21]);
  });

  Future<ProgressStore> home(WidgetTester tester, {Size size = const Size(384, 832), double text = 1, Brightness brightness = Brightness.dark}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = text;
    tester.platformDispatcher.platformBrightnessTestValue = brightness;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(const MathsReader());
    await tester.pumpAndSettle();
    return ProgressStore.open();
  }
  testWidgets('the button, the circle and the space between them open the statistics', (tester) async {
    await home(tester);
    final button = tester.getRect(find.byType(TodayButton)), circle = tester.getRect(find.byType(PointsCircle));
    for (final place in [button.center, Offset((button.right + circle.left) / 2, circle.center.dy), circle.center]) {
      await tester.tapAt(place);
      await tester.pumpAndSettle();
      expect(find.byType(StatsPage), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byType(StatsPage), findsNothing);
    }
  });
  testWidgets('the app counts the time on the screen, by course', (tester) async {
    final store = await home(tester);
    int seconds() => Stats(noPoints, store.usage.value, now).today;
    now = now.add(const Duration(minutes: 1));
    await tester.pump(const Duration(minutes: 1));
    expect(seconds(), 60);
    await tester.ensureVisible(find.byKey(const ValueKey('course-bwl')));
    await tester.tap(find.byKey(const ValueKey('course-bwl')));
    await tester.pumpAndSettle();
    now = now.add(const Duration(seconds: 50));
    // In the background nothing is counted.
    for (final state in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]) { tester.binding.handleAppLifecycleStateChanged(state); }
    expect(seconds(), 110);
    now = now.add(const Duration(minutes: 40));
    for (final state in [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) { tester.binding.handleAppLifecycleStateChanged(state); }
    now = now.add(const Duration(seconds: 20));
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(seconds(), 130);
    expect(Stats(noPoints, store.usage.value, now).byCourse.map((one) => (one.$1.id, one.$2)), [('bwl', 70)]);
    expect(UseCounter.open, isEmpty);
  });
  testWidgets('the page shows points, analysis, stats and data', (tester) async {
    final store = await home(tester);
    await tester.tap(find.byType(TodayButton));
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(find.byKey(const ValueKey('points-today'))).style!.color, Look(tester.element(find.byType(StatsPage))).danger);
    expect(find.text('5 minutes start a row of days'), findsOneWidget);
    expect(find.textContaining('counted from now on'), findsOneWidget);
    await store.savePoints(points: 60, total: 100, days: {'2026-12-31': 40, '2026-12-30': 20, '2026-12-01': 9});
    await store.mergeUse(use({'2026-12-22': 30, '2026-12-30': 90, '2026-12-31': 45}));
    await tester.pumpAndSettle();
    expect(find.text('2 days in a row'), findsOneWidget);
    expect(find.text('2\u00a0h 15\u00a0min this week, +1\u00a0h 45\u00a0min'), findsOneWidget);
    expect(find.text('Best time: 10:00 – 11:00'), findsOneWidget);
    expect(find.text('Best day: 30 Dec, 1\u00a0h 30\u00a0min'), findsOneWidget);
    double high(String key) => tester.getSize(find.byKey(ValueKey(key))).height;
    expect((high('day-2026-12-31'), high('day-2026-12-30'), high('day-2026-12-29')), (120, 60, 2));
    expect((high('use-2026-12-30'), high('use-2026-12-31')), (120, 60));
    expect((high('hour-10'), high('hour-9')), (90, 2));
    // The sections stand in the order that was asked for.
    final order = [for (final title in ['Analysis', 'Stats', 'Data', 'Next goals', 'Records']) tester.getTopLeft(find.text(title)).dy];
    expect(order, [...order]..sort());
    // A tap on a column says its number.
    await tester.ensureVisible(find.byKey(const ValueKey('hour-10')));
    await tester.tap(find.byKey(const ValueKey('hour-10')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('10:00 – 11:00: 45 min'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 2));
    now = DateTime(2027, 1, 1, 0, 0, 1);
    await tester.pump(const Duration(hours: 12, seconds: 2));
    expect(find.byKey(const ValueKey('day-2027-01-01')), findsOneWidget);
  });
  for (final (size, text) in const [(Size(320, 568), 1.0), (Size(320, 568), 2.0), (Size(384, 832), 1.3), (Size(384, 832), 2.0), (Size(832, 384), 1.0)]) {
    testWidgets('it fits on ${size.width.round()} with text size $text', (tester) async {
      final store = await home(tester, size: size, text: text, brightness: Brightness.light);
      await store.savePoints(points: 123456, total: 600000, days: {'2026-12-31': 12500});
      await store.mergeUse(use({'2026-12-22': 30, '2026-12-30': 600, '2026-12-31': 55}, course: functionalProgramming.id));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(TodayButton));
      await tester.pumpAndSettle();
      expect(find.byType(StatsPage), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}

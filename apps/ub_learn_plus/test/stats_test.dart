import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ub_content/ub_content.dart';
import 'package:ub_learn_plus/bottom_nav.dart';
import 'package:ub_learn_plus/forecast.dart';
import 'package:ub_learn_plus/github_progress.dart';
import 'package:ub_learn_plus/look.dart';
import 'package:ub_learn_plus/maths.dart';
import 'package:ub_learn_plus/main.dart';
import 'package:ub_learn_plus/points.dart';
import 'package:ub_learn_plus/progress.dart';
import 'package:ub_learn_plus/progress_store.dart';
import 'package:ub_learn_plus/reader.dart';
import 'package:ub_learn_plus/reminder.dart';
import 'package:ub_learn_plus/stats.dart';
import 'package:ub_learn_plus/unclear.dart';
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
  Map<String, int> courses(ProgressStore store) => {for (final use in store.usage.value.values.expand((devices) => devices.values)) ...use.courses};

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
    final stats = Stats(other.usage.value, now);
    expect(stats.today, 30 * 60);
    expect(courses(other), {'bwl': 1200, 'vwl': 600});
    // The phone keeps it.
    ProgressStore.useMemory();
    expect(Stats((await ProgressStore.open()).usage.value, now).today, 30 * 60);
    // Damaged data changes nothing.
    for (final bad in ['x', {'2026-12-31': 5}, {'day': <String, dynamic>{}}, {'2026-12-31': {'a': {'hours': {'24': 5}, 'courses': <String, dynamic>{}}}},
      {'2026-12-31': {'a': {'hours': {'3': -5}, 'courses': <String, dynamic>{}}}}]) {
      await expectLater(mergeProgress(other, {...first, 'usage': bad}), throwsFormatException);
    }
  });
  test('a reminder comes once a day at the usual hour, and not on a day with learning', () {
    List<(int, int, String)> plan(Usage usage) => [for (final (:at, :text) in remindersFor(usage, now)) (at.day, at.hour, text)];
    const start = 'Start with 5 minutes?';
    // Without any learning: 18:00, from today on for a week.
    expect(plan(const {}), [for (final day in [31, 1, 2, 3, 4, 5, 6]) (day, 18, start)]);
    // Most of the time was learned at 15:00. Today is still open.
    final usage = withUse(use({'2026-12-28': 40}, hour: 9), 'a', DateTime(2026, 12, 30, 15), DateTime(2026, 12, 30, 15, 55), 'bwl');
    expect(plan(usage).take(3), [(31, 15, 'Yesterday: 55 min. $start'), (1, 15, start), (2, 15, start)]);
    // Something was learned today, so the next one comes tomorrow and names it.
    final today = withUse(usage, 'a', DateTime(2026, 12, 31, 11), DateTime(2026, 12, 31, 11, 20), 'bwl');
    expect(plan(today).take(2), [(1, 15, 'Yesterday: 20 min. $start'), (2, 15, start)]);
    // Never at night, and old habits are forgotten.
    expect(usualHour(use({'2026-12-30': 60}, hour: 2), now), 8);
    expect(usualHour(use({'2026-12-30': 60}, hour: 23), now), 21);
    expect(usualHour(use({'2026-11-30': 60}, hour: 10), now), 18);
  });
  test('the forecast follows the pace of the checks', () {
    List<DateTime> checks(Map<int, int> byDaysAgo) => [for (final MapEntry(:key, :value) in byDaysAgo.entries) for (var i = 0; i < value; i++) DateTime(2026, 12, 31 - key, 10)];
    final evening = DateTime(2026, 12, 31, 22);
    expect(Forecast.of(const [], 100, evening), isNull);
    // The same number every day gives exactly this pace.
    final steady = Forecast.of(checks({for (var ago = 0; ago < 20; ago++) ago: 5}), 1100, evening)!;
    expect((steady.pace.toStringAsFixed(6), steady.left, steady.days(steady.pace), steady.date(steady.pace)), ('5.000000', 1000, 200, DateTime(2027, 7, 19)));
    expect((steady.counts.length, steady.fast.toStringAsFixed(6), steady.slow.toStringAsFixed(6)), (20, '5.500000', '4.500000'));
    // What was done lately counts more, days without a check count too, and different days are less sure.
    final faster = Forecast.of(checks({30: 1, for (var ago = 0; ago < 10; ago++) ago: 10}), 1100, evening)!;
    expect(faster.pace, inInclusiveRange(4, 9));
    final uneven = Forecast.of(checks({19: 10, for (var ago = 0; ago < 20; ago += 4) ago: 25}), 1100, evening)!;
    expect(uneven.fast - uneven.slow, greaterThan(steady.fast - steady.slow));
    // On the first day the pace is what was done until now. In the morning a new day does not pull it down much.
    expect(Forecast.of(checks({0: 12}), 100, evening)!.pace, 12);
    final morning = Forecast.of(checks({1: 10, 2: 10, 3: 10}), 100, DateTime(2026, 12, 31, 7))!;
    expect(morning.pace, inInclusiveRange(9, 10));
    // Marks without a time were there before.
    final old = Forecast.of([DateTime.fromMillisecondsSinceEpoch(1), ...checks({1: 4, 0: 4})], 100, evening)!;
    expect((old.done, old.before, '${old.counts}'), (9, 1, '[4, 4]'));
    expect(Forecast.of(checks({0: 5}), 5, evening)!.days(5), 0);
    expect(Forecast.of(checks({900: 1}), 5000, evening)!.date(.001), isNull);
    expect((steady.hourly(100), steady.hourly(36000), steady.days(5, 0), steady.days(5, 12)), (null, 10, 0, 3));
    expect([0, 59, 60, 3540, 3600, 3661, 36000].map(shortTime), ['0 min', '0 min', '1 min', '59 min', '1:00 h', '1:01 h', '10:00 h']);
  });
  test('the maths behind the forecast', () {
    final evening = DateTime(2026, 12, 31, 22);
    Forecast of(List<int> daily, int total) => Forecast.of([for (final (i, count) in daily.indexed) for (var n = 0; n < count; n++) DateTime(2026, 12, 31 - daily.length + 1 + i, 10)], total, evening)!;
    // Exponential smoothing: after every day a mean, and the last one is the pace.
    final uneven = of([6, 0, 14, 21, 3, 9], 900);
    expect(uneven.means.length, 6);
    expect(uneven.means.first, 6);
    expect(uneven.means.last, closeTo(uneven.pace, 1e-9));
    // Linear regression: 4 checks an hour and 2 more, without and with a point beside the line.
    final line = Regression.of([(1, 6), (2, 10), (3, 14)])!;
    expect([line.slope, line.intercept, line.at(5)].map((one) => one.toStringAsFixed(6)), ['4.000000', '2.000000', '22.000000']);
    expect(Regression.of([(1, 6), (2, 12), (3, 10), (4, 18)])!.slope.toStringAsFixed(6), '3.400000');
    expect(Regression.of([(1, 6), (2, 10)]), isNull);
    expect(Regression.of([(1, 6), (1, 10), (1, 8)]), isNull);
    // Monte Carlo simulation: equal days leave no doubt, and different days end around the pace.
    final steady = Futures.of(of(List.filled(20, 5), 1100))!;
    expect((steady.days.length, steady.at(0), steady.at(1)), (Futures.runs, 200, 200));
    final runs = Futures.of(uneven)!, expected = uneven.days(uneven.pace)!;
    expect(runs.at(.1), lessThan(expected));
    expect(runs.at(.9), greaterThan(expected));
    expect(runs.columns().counts.fold(0, (sum, one) => sum + one), inInclusiveRange(970, Futures.runs));
    // The drawn ways start today and end when everything is checked, each one on the day of its run.
    expect((runs.paths.length, runs.paths.every((path) => path.first == 0 && path.last == uneven.left && runs.days.contains(path.length - 1))), (Futures.drawn, true));
    expect((runs.doneBy(runs.at(0) - 1), runs.doneBy(runs.at(1)), runs.doneBy(runs.at(.5)) >= .5), (0, 1, true));
    expect(Futures.of(of([5, 5], 900)), isNull);
    // Only days with learning are points, with the time of the courses that have checks.
    final usage = <String, Map<String, DayUse>>{
      '2026-12-30': {'a': (hours: {10: 7200}, courses: {'mathematik_1': 3600, 'bwl': 3600}), 'b': (hours: {11: 1800}, courses: {'databases': 1800})},
      '2026-12-31': {'a': (hours: {10: 600}, courses: {'bwl': 600})},
    };
    expect(learningDays([DateTime(2026, 12, 30, 9), DateTime(2026, 12, 30, 12), DateTime(2026, 12, 31, 9)], usage, {'mathematik_1', 'databases'}), [(1.5, 2.0)]);
  });
  test('the time of a day, a week and a month', () {
    final stats = Stats(use({'2026-12-01': 50, '2026-12-02': 6, '2026-12-25': 4, '2026-12-30': 90, '2026-12-31': 5}), now);
    int minutes(int days) => stats.last(days).fold(0, (sum, day) => sum + day.$2) ~/ 60;
    expect((stats.today ~/ 60, minutes(7), minutes(30)), (5, 99, 105));
    expect((stats.last(30).first.$1, stats.last(7).last.$1), (DateTime(2026, 12, 2), DateTime(2026, 12, 31)));
    expect(stats.hoursOn(now), [for (var hour = 0; hour < 24; hour++) hour == 10 ? 300 : 0]);
    expect([0, 59, 60, 3600, 4800, 90000].map(spent), ['0 min', '1 min', '1 min', '1 h', '1 h 20 min', '25 h']);
  });

  Future<void> choose(WidgetTester tester, StatsTab tab) async { await tester.tap(find.byKey(ValueKey('tab-${tab.name}'))); await tester.pumpAndSettle(); }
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
      await tester.tap(find.byKey(const ValueKey('nav-courses')));
      await tester.pumpAndSettle();
      expect(find.byType(StatsPage), findsNothing);
    }
  });
  testWidgets('the bar at the bottom leads to the courses, the last book and the statistics', (tester) async {
    await home(tester);
    // The word stands only at the page that is open.
    bool selected(String key) => tester.widget<BottomNav>(find.byType(BottomNav)).page.name == key.substring(4)
      && [for (final page in NavPage.values) if (find.descendant(of: find.byType(BottomNav), matching: find.text(page.title)).evaluate().isNotEmpty) 'nav-${page.name}'].join() == key;
    Future<void> tap(String key) async { await tester.tap(find.byKey(ValueKey(key))); await tester.pumpAndSettle(); }
    expect((selected('nav-courses'), find.text('Continue').evaluate().length, find.text('Start').evaluate().length), (true, 0, 0));
    // The courses keep their place while the statistics are open.
    await tester.ensureVisible(find.text('Made with'));
    await tester.pumpAndSettle();
    final place = tester.getCenter(find.text('Made with'));
    await tap('nav-statistics');
    expect((find.byType(StatsPage).evaluate().length, selected('nav-statistics'), find.byType(BackButton).evaluate().length), (1, true, 0));
    await tap('nav-read');
    expect((find.byType(ReadingScreen).evaluate().length, find.byType(StatsPage).evaluate().length, selected('nav-read')), (1, 0, true));
    await tap('nav-statistics');
    expect(find.byType(StatsPage), findsOneWidget);
    // The back key of the phone leads to the courses first and does not close the app.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect((find.byType(StatsPage).evaluate().length, selected('nav-courses'), tester.getCenter(find.text('Made with'))), (0, true, place));
    expect(tester.takeException(), isNull);
  });
  testWidgets('a swipe leads from one main page to the next, and the app begins in the last book', (tester) async {
    SharedPreferences.setMockInitialValues({startedKeyFor(vwl): true, lastCourseKey: vwl.id});
    final store = await home(tester);
    NavPage page() => tester.widget<BottomNav>(find.byType(BottomNav)).page;
    Future<void> swipe(double by) async { await tester.fling(find.byType(PageView), Offset(by, 0), 1200); await tester.pumpAndSettle(); }
    Future<void> check(NavPage now, Type shown) async {
      expect(page(), now);
      for (final one in [HomeHeader, ReadingScreen, StatsPage]) { expect(find.byType(one), one == shown ? findsOneWidget : findsNothing, reason: '$now $one'); }
      // The time counts only for the book on the screen.
      expect(UseCounter.open, now == NavPage.read ? [vwl.id] : isEmpty);
    }
    await check(NavPage.read, ReadingScreen);
    expect(tester.widget<ReadingScreen>(find.byType(ReadingScreen)).script.course, vwl);
    // The book keeps its place, and the courses show it at once.
    final controller = tester.widget<CustomScrollView>(find.byType(CustomScrollView)).controller!;
    controller.jumpTo(4000);
    await tester.pumpAndSettle();
    final offset = controller.offset;
    await swipe(300);
    await check(NavPage.courses, HomeHeader);
    expect(store.position(vwl), greaterThan(0));
    await swipe(-300);
    await check(NavPage.read, ReadingScreen);
    expect(controller.offset, offset);
    await swipe(-300);
    await check(NavPage.statistics, StatsPage);
    // The bar passes the page in between, and the back key of the phone leads to the book.
    await tester.tap(find.byKey(const ValueKey('nav-courses')));
    await tester.pump();
    for (var i = 0; i < 40; i++) { await tester.pump(const Duration(milliseconds: 16)); expect(page(), NavPage.courses); }
    await check(NavPage.courses, HomeHeader);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await check(NavPage.read, ReadingScreen);
    // A swipe that is not finished changes nothing.
    await tester.drag(find.byType(PageView), const Offset(-120, 0));
    await tester.pumpAndSettle();
    await check(NavPage.read, ReadingScreen);
    expect(tester.takeException(), isNull);
  });
  testWidgets('the app counts the time on the screen, by course', (tester) async {
    final plans = <int>[], plan = Reminders.plan;
    Reminders.plan = (all) => plans.add(all.length);
    addTearDown(() => Reminders.plan = plan);
    // The notification bar gets the time once a minute.
    final told = <int>[], time = Reminders.time;
    Reminders.time = told.add;
    addTearDown(() => Reminders.time = time);
    final store = await home(tester);
    int seconds() => Stats(store.usage.value, now).today;
    // The clock runs every second, also before the time is stored.
    expect(find.text('0:00:00 today'), findsOneWidget);
    now = now.add(const Duration(seconds: 5));
    await tester.pump(const Duration(seconds: 5));
    expect((find.text('0:00:05 today').evaluate().length, seconds()), (1, 0));
    now = now.subtract(const Duration(seconds: 5));
    now = now.add(const Duration(minutes: 1));
    await tester.pump(const Duration(minutes: 1));
    expect(seconds(), 60);
    await tester.ensureVisible(find.byKey(const ValueKey('course-bwl')));
    await tester.tap(find.byKey(const ValueKey('course-bwl')));
    await tester.pumpAndSettle();
    expect(find.text('0:01:00'), findsOneWidget);
    now = now.add(const Duration(seconds: 50));
    // In the background nothing is counted.
    for (final state in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]) { tester.binding.handleAppLifecycleStateChanged(state); }
    expect(seconds(), 110);
    now = now.add(const Duration(minutes: 40));
    for (final state in [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) { tester.binding.handleAppLifecycleStateChanged(state); }
    now = now.add(const Duration(seconds: 20));
    await tester.tap(find.byKey(const ValueKey('nav-courses')));
    await tester.pumpAndSettle();
    expect(seconds(), 130);
    expect(courses(store), {'bwl': 70});
    expect(UseCounter.open, isEmpty);
    // Reminders wait only while the app is closed. Today has its learning, so six days are left.
    expect(plans, [0, 6, 0]);
    expect(told, containsAllInOrder([60, 120]));
  });
  testWidgets('the minutes of the current hour stand below the time of today on every page', (tester) async {
    now = DateTime(2026, 12, 31, 14, 58, 20);
    final store = await home(tester);
    await store.mergeUse({'2026-12-31': {'a': (hours: {10: 1800, 14: 41 * 60 + 30}, courses: {'bwl': 4290}), 'b': (hours: {14: 60}, courses: const {})}});
    await tester.pumpAndSettle();
    String? shown() => tester.widget<Text>(find.byKey(const ValueKey('clock-hour'))).data;
    expect((find.text('1:12:30 today').evaluate().length, shown()), (1, '42 / 60 min this hour'));
    now = now.add(const Duration(seconds: 40));
    await tester.pump(const Duration(seconds: 1));
    expect((find.text('1:13:10 today').evaluate().length, shown()), (1, '43 / 60 min this hour'));
    // The next hour begins at zero, the day goes on.
    now = DateTime(2026, 12, 31, 15, 0, 10);
    await tester.pump(const Duration(seconds: 1));
    expect((shown(), UseCounter.hour.value, UseCounter.today.value > 73 * 60), ('0 / 60 min this hour', 10, true));
    await tester.tap(find.byKey(const ValueKey('nav-statistics')));
    await tester.pumpAndSettle();
    double top(String key) => tester.getTopLeft(find.byKey(ValueKey(key))).dy;
    // The clock runs on every subject, and a tap on it leads to the hours of the day.
    for (final tab in StatsTab.values) { await choose(tester, tab); expect(shown(), '0 / 60 min this hour', reason: tab.title); }
    await choose(tester, StatsTab.today);
    await tester.tap(find.byType(LearnClock));
    await tester.pumpAndSettle();
    expect((shown(), top('clock-hour') > top('clock-today')), ('0 / 60 min this hour', true));
    await tester.tap(find.byKey(const ValueKey('nav-read')));
    await tester.pumpAndSettle();
    expect(shown(), '0 / 60 min');
    expect(tester.takeException(), isNull);
  });
  testWidgets('the page shows the points, and today, the week and the month as diagrams', (tester) async {
    final store = await home(tester);
    await tester.tap(find.byType(TodayButton));
    await tester.pumpAndSettle();
    await choose(tester, StatsTab.data);
    expect((find.text('0 min').evaluate().length, tester.widget<Text>(find.byKey(const ValueKey('clock-today'))).data), (2, '0:00:00'));
    Color color() => tester.widget<Text>(find.byKey(const ValueKey('points-today'))).style!.color!;
    final look = Look(tester.element(find.byType(StatsPage)));
    expect(color(), look.danger);
    await store.savePoints(points: 60, total: 100, days: {'2026-12-31': 40, '2026-12-30': 20, '2026-12-01': 9});
    await store.mergeUse(use({'2026-12-05': 30, '2026-12-30': 90, '2026-12-31': 45}));
    await tester.pumpAndSettle();
    expect([for (final title in ['Today', 'Week', 'Month']) find.text(title).evaluate().isNotEmpty], everyElement(isTrue));
    final order = [for (final key in ['points-today', 'use-today', 'use-week', 'use-month']) tester.getTopLeft(find.byKey(ValueKey(key))).dy];
    expect(order, [...order]..sort());
    for (final total in ['0:45:00', '2 h 15 min', '2 h 45 min']) { expect(find.text(total), findsWidgets); }
    double high(String key) => tester.getSize(find.byKey(ValueKey(key))).height;
    expect((find.text('+40 today').evaluate().length, color(), high('points-2026-12-31'), high('points-2026-12-30'), high('points-2026-12-29')), (1, look.done, 44, 22, 2));
    expect((high('hour-10'), high('hour-9')), (90, 2));
    expect((high('week-2026-12-30'), high('week-2026-12-31'), high('week-2026-12-29')), (120, 60, 2));
    expect((high('month-2026-12-05'), high('month-2026-12-02')), (40, 2));
    // The forecast begins with the first check.
    await choose(tester, StatsTab.analytics);
    final all = [for (final script in scripts.values) ...conceptsOf(script)].length;
    expect(find.textContaining('Check your first concept'), findsOneWidget);
    Text rate() => tester.widget<Text>(find.byKey(const ValueKey('rate-day')));
    expect((rate().data, rate().style!.color, find.byKey(const ValueKey('maths-smoothing')).evaluate().length), ('0', look.danger, 0));
    await store.mergeUnclear(mathematik1, {for (final (i, id) in conceptsOf(scripts['mathematik_1']!).take(20).indexed)
      clearId(id): (ranges: const [[0, 1]], text: '', updated: DateTime(2026, 12, i < 10 ? 30 : 31, 9).millisecondsSinceEpoch)});
    await tester.pumpAndSettle();
    final forecast = Forecast.of(allChecks(store).checked, all, now)!;
    expect((forecast.done, forecast.total, '${forecast.counts}'), (20, all, '[10, 10]'));
    expect(find.descendant(of: find.byKey(const ValueKey('graduation')), matching: find.text(grouped(all - 20))), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const ValueKey('graduation-day'))).data, endsWith('2027'));
    // The methods stand inside the analytics, below the day that they calculate, and the data have their own place.
    expect(find.text('The maths'), findsNothing);
    final places = [for (final key in ['points-today', 'tab-analytics', 'rate-day', 'graduation-day', 'maths-simulation', 'maths-smoothing', 'maths-regression', 'book-mathematik_1'])
      tester.getTopLeft(find.byKey(ValueKey(key))).dy];
    expect(places, [...places]..sort());
    expect(find.byKey(const ValueKey('use-today')), findsNothing);
    // No line leaves its diagram.
    for (final plot in tester.widgetList<Plot>(find.byType(Plot))) { expect([for (final (_, y) in plot.curve) if (y > plot.top + 1e-9) y], isEmpty, reason: plot.name); }
    // The rate stands at the top in large figures, and every method has its name.
    expect((rate().data, rate().style!.color), (forecast.pace < 10 ? forecast.pace.toStringAsFixed(1) : '${forecast.pace.round()}', look.done));
    expect(rate().style!.fontSize, 34);
    expect(tester.getTopLeft(find.byKey(const ValueKey('rate-day'))).dy, lessThan(tester.getTopLeft(find.byKey(const ValueKey('graduation'))).dy));
    for (final name in ['Exponential smoothing', 'Linear regression', 'Monte Carlo simulation']) { expect(find.text(name), findsOneWidget); }
    // Two of them need more days. The first one has three diagrams.
    expect((find.byType(Plot).evaluate().length, find.text('Starts after 3 days of learning').evaluate().length, find.text('Starts on day 3').evaluate().length), (3, 1, 1));
    expect(find.text('${rate().data} / day = ${forecast.days(forecast.pace)} days'), findsOneWidget);
    final maths = conceptsOf(scripts['mathematik_1']!).length - 20;
    expect(find.descendant(of: find.byKey(const ValueKey('book-mathematik_1')), matching: find.text('${grouped(maths)} left')), findsOneWidget);
    expect(find.descendant(of: find.byKey(const ValueKey('book-mathematik_1')), matching: find.text('${forecast.days(forecast.pace, maths)} days')), findsOneWidget);
    // The hours of the days before, back to the first one.
    await choose(tester, StatsTab.data);
    String clock() => tester.widget<Text>(find.descendant(of: find.byKey(const ValueKey('use-today')), matching: find.textContaining(RegExp(r'^\d+:\d\d:\d\d$')))).data!;
    Future<void> press(String key) async {
      await tester.ensureVisible(find.byKey(ValueKey(key)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ValueKey(key)));
      await tester.pumpAndSettle();
    }
    bool can(String key) => tester.widget<IconButton>(find.byKey(ValueKey(key))).onPressed != null;
    expect((can('day-before'), can('day-after')), (true, false));
    await press('day-before');
    expect((find.text('Yesterday').evaluate().length, clock(), high('hour-10'), can('day-after')), (1, '1:30:00', 120, true));
    await press('day-before');
    expect((find.text('Tue, 29 Dec').evaluate().length, clock(), high('hour-10')), (1, '0:00:00', 2));
    // A column of the month opens its day. It is the first one.
    await press('month-2026-12-05');
    expect((find.text('Sat, 5 Dec').evaluate().length, clock(), high('hour-10'), can('day-before')), (1, '0:30:00', 60, false));
    // The calendar leads to any other day.
    await press('day-pick');
    await tester.tap(find.text('30'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect((find.text('Yesterday').evaluate().length, clock()), (1, '1:30:00'));
    await tester.drag(find.byKey(const ValueKey('use-today')), const Offset(-200, 0));
    await tester.fling(find.byKey(const ValueKey('use-today')), const Offset(-200, 0), 900);
    await tester.pumpAndSettle();
    expect((can('day-after'), clock()), (false, '0:45:00'));
    // A tap on a column says its number.
    await tester.tap(find.byKey(const ValueKey('hour-10')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('10:00 – 11:00: 45 min'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 2));
    now = DateTime(2027, 1, 1, 0, 0, 1);
    await tester.pump(const Duration(hours: 12, seconds: 2));
    // A new day begins at zero.
    expect(UseCounter.today.value, lessThan(60));
    expect(find.byKey(const ValueKey('week-2027-01-01')), findsOneWidget);
  });
  for (final (width, text) in const [(320.0, 2.0), (384.0, 1.0)]) {
    testWidgets('every method shows its way and its result as diagrams on $width', (tester) async {
      final store = await home(tester, size: Size(width, 700), text: text), ids = conceptsOf(scripts['mathematik_1']!).iterator;
      const daily = [6, 9, 0, 14, 21, 8, 12];
      await store.mergeUnclear(mathematik1, {for (final (day, count) in daily.indexed) for (var n = 0; n < count; n++)
        if (ids.moveNext()) clearId(ids.current): (ranges: const [[0, 1]], text: '', updated: DateTime(2026, 12, 25 + day, 10).millisecondsSinceEpoch)});
      await store.mergeUse(use({for (final (day, count) in daily.indexed) if (count > 0) '2026-12-${25 + day}': count * 3}, course: 'mathematik_1'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(TodayButton));
      await tester.pumpAndSettle();
      await choose(tester, StatsTab.analytics);
      int plots(String key) => find.descendant(of: find.byKey(ValueKey(key)), matching: find.byType(Plot)).evaluate().length;
      expect(['maths-smoothing', 'maths-regression', 'maths-simulation'].map(plots), [3, 2, 3]);
      // Every text of a diagram stays on the screen.
      for (final one in find.descendant(of: find.byKey(const ValueKey('maths-smoothing')), matching: find.byType(Text)).evaluate()
        .followedBy(find.descendant(of: find.byKey(const ValueKey('maths-regression')), matching: find.byType(Text)).evaluate())
        .followedBy(find.descendant(of: find.byKey(const ValueKey('maths-simulation')), matching: find.byType(Text)).evaluate())) {
        final box = tester.getRect(find.byWidget(one.widget));
        expect(box.left >= 0 && box.right <= width, isTrue, reason: '${one.widget}');
      }
      expect(tester.takeException(), isNull);
    });
  }
  for (final (size, text) in const [(Size(320, 568), 1.0), (Size(320, 568), 2.0), (Size(384, 832), 1.3), (Size(384, 832), 2.0), (Size(832, 384), 1.0)]) {
    testWidgets('it fits on ${size.width.round()} with text size $text', (tester) async {
      final store = await home(tester, size: size, text: text, brightness: Brightness.light);
      await store.savePoints(points: 123456, total: 600000, days: {'2026-12-31': 12500});
      await store.mergeUse(use({'2026-12-22': 30, '2026-12-30': 600, '2026-12-31': 55}, course: functionalProgramming.id));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(TodayButton));
      await tester.pumpAndSettle();
      expect(find.byType(StatsPage), findsOneWidget);
      for (final tab in StatsTab.values) { await choose(tester, tab); expect(tester.takeException(), isNull, reason: tab.title); }
    });
  }
}

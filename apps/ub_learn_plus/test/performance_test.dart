import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ub_content/ub_content.dart';
import 'package:ub_learn_plus/effort.dart';
import 'package:ub_learn_plus/github_progress.dart';
import 'package:ub_learn_plus/main.dart';
import 'package:ub_learn_plus/performance.dart';
import 'package:ub_learn_plus/performance_model.dart';
import 'package:ub_learn_plus/performance_watch.dart';
import 'package:ub_learn_plus/points.dart';
import 'package:ub_learn_plus/progress.dart';
import 'package:ub_learn_plus/progress_store.dart';
import 'package:ub_learn_plus/reminder.dart';
import 'package:ub_learn_plus/stats.dart';
import 'package:ub_learn_plus/unclear.dart';
import 'package:ub_learn_plus/usage.dart';

/// Invented hours: the minutes of learning and the work in each hour of a day.
typedef Hours = Map<DateTime, (int, double)>;
(Performance, Usage) dataOf(Hours hours, {Map<String, Answer> answers = const {}, Map<String, Spell> doing = const {}}) {
  final work = <String, Map<int, int>>{}, use = <String, Map<int, int>>{};
  for (final MapEntry(:key, value: (minutes, done)) in hours.entries) {
    (work[dayKey(key)] ??= {})[key.hour] = (done * 100).round();
    (use[dayKey(key)] ??= {})[key.hour] = minutes * 60;
  }
  return ((since: 1, work: {for (final MapEntry(:key, :value) in work.entries) key: {'a': value}}, answers: answers, doing: doing),
    {for (final MapEntry(:key, :value) in use.entries) key: {'a': (hours: value, courses: const <String, int>{})}});
}
Insight insight(Hours hours, DateTime now, {Map<String, Answer> answers = const {}, List<(Activity, DateTime, DateTime?)> doing = const []}) => switch (dataOf(hours, answers: answers, doing: {
  for (final (what, from, to) in doing) spellKey(what, from.millisecondsSinceEpoch): (what: what, from: from.millisecondsSinceEpoch, to: to?.millisecondsSinceEpoch, updated: 1)})) { (final own, final usage) => Insight.from(own, usage, const [], now) };
Answer answer(List<Help> helped, {bool paused = false, int hours = 1, int before = 40, int after = 100}) => (paused: paused, hours: hours, before: before, after: after, helped: helped, updated: 1);

/// Three weeks with good mornings and weak hours after lunch.
Hours weeks(DateTime last, {int days = 21}) {
  final random = math.Random(3);
  return {for (var ago = days; ago >= 1; ago--) for (final (hour, pace) in const [(9, 7.0), (10, 9.0), (11, 6.5), (13, 2.0), (14, 3.0), (16, 6.0), (17, 6.5)])
    DateTime(last.year, last.month, last.day - ago, hour): (45 + random.nextInt(15), pace * (.85 + .3 * random.nextDouble()))};
}

void main() {
  setUpAll(() {
    final font = FontLoader('Roboto');
    for (final style in ['Regular', 'Medium', 'Bold']) {
      font.addFont(File('${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/Roboto-$style.ttf').readAsBytes().then(ByteData.sublistView));
    }
    return font.load();
  });
  var now = DateTime(2026, 12, 31, 15);
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    ProgressStore.useMemory();
    now = DateTime(2026, 12, 31, 15);
    pointsClock = () => now;
  });
  tearDown(() => pointsClock = DateTime.now);
  DateTime at(int hour, [int day = 31]) => DateTime(2026, 12, day, hour);
  List<HourState> states(Insight one) => [for (final hour in one.hours) hour.state];

  test('performance is the work of one hour of the clock, and an empty hour is 0', () {
    // Five normal hours, then a weak one, an empty one, and a normal one.
    final one = insight({for (var hour = 6; hour < 11; hour++) at(hour): (50, 5), at(11): (50, 1), at(13): (50, 5.5), at(14): (5, .5)}, now);
    expect([for (final hour in one.hours) hour.work], [5, 5, 5, 5, 5, 1, 0, 5.5, .5, 0]);
    expect(one.normal!.middle, 5);
    expect(states(one), [...List.filled(5, HourState.normal), HourState.drop, HourState.pause, HourState.normal, HourState.part, HourState.none]);
    // The active time is separate.
    expect([for (final hour in one.hours.take(7)) hour.active ~/ 60], [50, 50, 50, 50, 50, 50, 0]);
    expect((one.slumps.single.key, one.slumps.single.hours, one.slumps.single.paused, one.slumps.single.before, one.slumps.single.after), ('2026-12-31T11', 2, false, 20, 110));
  });
  test('free time, a short break and the edges of a session are no drop', () {
    final base = {for (var hour = 6; hour < 11; hour++) at(hour): (55, 6.0)};
    // A quarter of an hour of break, and only ten minutes at the end.
    final one = insight({...base, at(11): (45, 4.5), at(12): (12, 1)}, now);
    expect(states(one).skip(5), [HourState.normal, HourState.part, HourState.none, HourState.none, HourState.none]);
    expect(one.slumps, isEmpty);
    // A pause says nothing about the performance, and it does not change the normal one.
    final paused = insight({...base, at(13): (55, 6)}, now);
    expect((paused.slumps.single.paused, paused.slumps.single.before, paused.normal!.middle), (true, 0, 6));
    // Before the fifth hour nothing is compared.
    final early = insight({for (var hour = 6; hour < 10; hour++) at(hour): (55, hour == 8 ? .5 : 6)}, now);
    expect((early.normal, early.slumps.length), (null, 0));
    expect(states(early).toSet(), {HourState.part, HourState.none});
    // Whoever never learns at noon has a normal break then.
    final lunch = {for (var day = 24; day < 31; day++) for (final hour in const [10, 11, 13, 14]) at(hour, day): (55, 6.0)};
    expect(insight(lunch, at(20, 30)).slumps, isEmpty);
    expect(insight({...lunch, at(10): (55, 6), at(12): (55, 6)}, now).slumps.single.key, '2026-12-31T11');
    expect(insight(const {}, now).hours, isEmpty);
  });
  test('the current hour is not weak before it is over, but it can already be good', () {
    final base = {for (var hour = 9; hour < 14; hour++) at(hour): (55, 6.0), at(14): (55, 1.0)};
    now = at(15).add(const Duration(minutes: 20));
    expect(insight({...base, at(15): (20, .5)}, now).open!.key, '2026-12-31T14');
    final back = insight({...base, at(15): (20, 6.2)}, now);
    expect((back.open, back.unanswered?.hours, back.current!.state), (null, 1, HourState.normal));
    expect(insight({...base, at(15): (20, 9)}, now).current!.state, HourState.peak);
  });
  test('a long concept is more work than a short one, and a worked example or a program is more than a question', () {
    final script = scripts['mathematik_1']!, efforts = [for (final id in conceptsOf(script)) effortOf(script, id)];
    expect((efforts.reduce(math.min), efforts.reduce(math.max) > 2), (.5, true));
    expect(efforts.fold(0.0, (sum, one) => sum + one) / efforts.length, inInclusiveRange(.8, 2));
    final program = questions['functional_programming']!.firstWhere((one) => one.program != null), plain = questions['bwl']!.first;
    expect(effortOfAnswer(TestItem(program, const [], 'x')) > effortOfAnswer(TestItem(plain, plain.options, plain.solution)), isTrue);
    // A wrong answer is half the work.
    expect(effortOfAnswer(TestItem(plain, plain.options, plain.options[1])), closeTo(.2, 1e-9));
  });
  test('the prediction learns the weak hours and is checked only on later ones', () {
    final one = insight(weeks(now), now), risk = one.risk!;
    expect(risk.at(13, 0, 2), greaterThan(.6));
    expect(risk.at(10, 1, 0), lessThan(.25));
    expect(risk.gain, greaterThan(.2));
    expect((one.weakTime, one.goodTimes.first.$1 <= 10 && one.goodTimes.first.$2 > 10), (13, true));
    // Random hours cannot be predicted, and the app says so.
    final random = math.Random(1);
    final noise = insight({for (var ago = 20; ago >= 1; ago--) for (final hour in const [9, 10, 11, 13, 14, 16]) DateTime(2026, 12, 31 - ago, hour): (50, random.nextDouble() < .3 ? 1.0 : 6.0)}, now);
    expect(noise.risk!.gain, lessThan(.1));
    // Too little is known.
    expect(insight(weeks(now, days: 1), now).risk, isNull);
  });
  test('hunger and other things come first, and the answers change that', () {
    List<Cause> likely(Map<String, Answer> answers, int hour, {bool paused = false}) => [for (final (cause, _) in Causes(answers).at(at(hour), paused: paused).take(2)) cause];
    expect(likely(const {}, 15).toSet(), {Cause.hunger, Cause.busy});
    expect(likely(const {}, 15, paused: true).first, Cause.busy);
    final tired = {for (var day = 20; day < 28; day++) '2026-12-${day}T15': answer([Help.rested])};
    expect(likely(tired, 15).first, Cause.tired);
    // In the morning it says less.
    expect(likely(tired, 8).first, isNot(Cause.tired));
    expect(Causes(tired).counts, [(Cause.tired, 8)]);
    expect(Causes(const {}).at(at(15)).fold(0.0, (sum, one) => sum + one.$2), closeTo(1, 1e-9));
  });
  test('the help that brings the performance back faster comes first', () {
    final causes = Causes({
      for (var day = 10; day < 14; day++) '2026-12-${day}T14': answer([Help.moved], hours: 1, before: 30, after: 110),
      for (var day = 14; day < 18; day++) '2026-12-${day}T14': answer([Help.ate], hours: 3, before: 30, after: 90),
      // Once is luck: it is pulled to the mean.
      '2026-12-20T14': answer([Help.slept], hours: 1, before: 0, after: 130),
    });
    expect([for (final one in causes.helps) (one.help, one.count)], [(Help.slept, 1), (Help.moved, 4), (Help.ate, 4)]);
    expect(causes.helps.first.gain, lessThan(90));
    expect(causes.advice(at(14)), contains('fresh air'));
  });

  PhoneNotes notes([Map<String, int> told = const {}, List<int> breaks = const []]) => (day: '', tasks: const {}, told: told, breaks: breaks);
  final good = {for (var hour = 9; hour < 14; hour++) at(hour): (55, 6.0)};
  test('a drop gives one message with the likely causes', () {
    final weak = {...good, at(14): (50, 1.5)};
    Notice? say(DateTime time, [PhoneNotes? own]) => Advisor(insight({...weak, hourOf(time): (time.minute, 0)}, time), own ?? notes()).now();
    final first = say(at(15).add(const Duration(minutes: 1)))!;
    expect((first.key, first.title, first.slump), ('drop 2026-12-31T14', 'Learning efficiency dropped', null));
    expect(first.text, allOf(contains('Progress per active study hour'), contains('food'), contains('clearer explanation')));
    // Not twice, not late, and not more than three a day.
    expect(say(at(15).add(const Duration(minutes: 1)), notes({first.key: at(15).millisecondsSinceEpoch})), isNull);
    expect(say(at(15).add(const Duration(minutes: 12))), isNull);
    expect(say(at(15).add(const Duration(minutes: 1)), notes({for (final hour in [7, 9, 11]) 'drop $hour': at(hour).millisecondsSinceEpoch})), isNull);
    // A normal hour and an empty one give none.
    expect(Advisor(insight({...good, at(14): (50, 5.5)}, at(15)), notes()).now(), isNull);
    expect(Advisor(insight(good, at(15)), notes()).now(), isNull);
  });
  test('the question comes only after the performance is back, and once', () {
    final back = insight({...good, at(14): (50, 1.5), at(15): (50, 6)}, at(16).add(const Duration(minutes: 1)));
    final ask = Advisor(back, notes()).now()!;
    expect((ask.key, ask.text, ask.slump!.hours), ('back 2026-12-31T14', 'What helped?', 1));
    expect(Advisor(back, notes({ask.key: 1})).now(), isNull);
    expect(insight({...good, at(14): (50, 1.5), at(15): (50, 6)}, at(16), answers: {'2026-12-31T14': answer([Help.ate])}).unanswered, isNull);
  });
  test('a likely drop is said before it comes', () {
    final before = weeks(now), time = at(12).add(const Duration(minutes: 50));
    final one = Advisor(insight({...before, at(11): (55, 6), at(12): (50, 5)}, time), notes()).now();
    expect((one?.key, one?.title), ('risk 2026-12-31T13', 'The next hour may be weak'));
    // Not in the middle of the hour, and not for a good one.
    expect(Advisor(insight({...before, at(11): (55, 6), at(12): (20, 2)}, at(12).add(const Duration(minutes: 20))), notes()).now(), isNull);
    expect(Advisor(insight({...before, at(8): (55, 6), at(9): (50, 5)}, at(9).add(const Duration(minutes: 50))), notes()).now(), isNull);
  });
  test('after the app is closed a message waits until a normal break is over', () {
    Notice? plan(Hours hours, DateTime left, [PhoneNotes? own]) => Advisor(insight(hours, left), own ?? notes()).later();
    final left = at(14).add(const Duration(minutes: 20));
    final one = plan({...good, at(14): (20, 1)}, left)!;
    expect((one.at, one.title), (at(15), 'A longer pause?'));
    expect(one.text, allOf(contains('Nothing learned since 14:20.'), contains('busy')));
    // This hour was already good, so only the next one will be empty.
    expect(plan({...good, at(14): (20, 6)}, left)!.at, at(16));
    // Whoever usually takes long breaks is asked later.
    expect(plan({...good, at(14): (20, 1)}, left, notes(const {}, List.filled(6, 50)))!.at, at(16));
    // Not in the evening, not after a look of a minute, and not without a normal performance.
    final evening = {for (var hour = 16; hour < 22; hour++) at(hour): (55, 6.0)};
    expect(plan(evening, at(21).add(const Duration(minutes: 50))), isNull);
    expect(plan({...good, at(18): (1, 0)}, at(18).add(const Duration(minutes: 1))), isNull);
    expect(plan({at(14): (20, 1)}, left), isNull);
    // Not at a time when this person never learns.
    final mornings = {for (var day = 20; day < 31; day++) for (final hour in [8, 9]) at(hour, day): (55, 6.0)};
    expect(plan({...mornings, at(16): (55, 6), at(17): (20, 1)}, at(17).add(const Duration(minutes: 20))), isNull);
  });
  test('what someone does explains a pause, a drop and a return', () {
    DateTime time(int hour, int minute) => at(hour).add(Duration(minutes: minute));
    // An empty hour with a meal is a normal break, and no message waits while something is running.
    final lunch = {...good, at(15): (50, 5.5)};
    now = at(16);
    expect(insight(lunch, now).slumps.single.key, '2026-12-31T14');
    expect(insight(lunch, now, doing: [(Activity.eating, time(14, 5), time(14, 50))]).slumps, isEmpty);
    final left = time(14, 20);
    Notice? later(List<(Activity, DateTime, DateTime?)> doing) => Advisor(insight({...good, at(14): (20, 1)}, left, doing: doing), notes()).later();
    expect((later(const [])?.at, later([(Activity.working, left, null)])), (at(15), null));
    // The recorded activity is the first answer.
    final back = insight({...good, at(14): (50, 1.5), at(15): (50, 6)}, time(16, 1), doing: [(Activity.moving, time(14, 30), time(14, 45))]);
    expect(Advisor(back, notes()).now()!.helps, [Help.moved, Help.ate, Help.finished]);
    // Whoever has just eaten is not hungry, and whoever works is busy.
    Cause first(List<(Activity, DateTime, DateTime?)> doing) => insight(good, time(15, 10), doing: doing).causes.at(time(15, 10)).first.$1;
    expect(first([(Activity.eating, time(14, 0), time(14, 30))]), Cause.busy);
    expect(first([(Activity.eating, time(7, 0), time(7, 30))]), Cause.hunger);
    expect(first([(Activity.working, time(14, 0), null)]), Cause.busy);
    // A forgotten end does not run for ever.
    final forgotten = insight(good, at(20), doing: [(Activity.eating, at(12), null)]).did.single;
    expect((forgotten.running, forgotten.to), (false, at(14)));
  });
  test('the performance after each activity is compared with the normal one', () {
    final one = insight(weeks(now), now, doing: [for (var day = 20; day < 31; day++) ...[
      (Activity.eating, at(12, day), DateTime(2026, 12, day, 12, 40)), (Activity.moving, at(8, day), DateTime(2026, 12, day, 8, 50))]]);
    expect([for (final (:what, :ratio, count: _) in one.after) (what, ratio > 1)], [(Activity.moving, true), (Activity.eating, false)]);
  });
  test('a tap on a message keeps everything that the answer needs', () {
    expect(tapOf(null, null), isNull);
    expect(tapOf('performance', null), (slump: null, help: null));
    final tap = tapOf('performance 2026-12-31T14:00:00.000 2026-12-31T16:00:00.000 false 25 105', 'ate')!;
    expect((tap.slump!.key, tap.slump!.hours, tap.slump!.before, tap.slump!.after, tap.help), ('2026-12-31T14', 2, 25, 105, Help.ate));
  });

  test('work counts once a day, stays on the phone and goes only to the private file', () async {
    final store = await ProgressStore.open();
    expect(progressSnapshot(store).containsKey('performance'), isFalse);
    await store.addWork('bwl/1', 1.5);
    await store.addWork('bwl/1', 1.5);
    await store.addWork('bwl/2', 1);
    await store.saveAnswer('2026-12-31T14', answer([Help.ate]));
    int work(ProgressStore store) => store.performance.value.work.values.expand((devices) => devices.values).expand((hours) => hours.values).fold(0, (sum, one) => sum + one);
    expect(work(store), 250);
    // The next day it is work again.
    now = now.add(const Duration(days: 1));
    await store.addWork('bwl/1', 1.5);
    expect(work(store), 400);
    final file = jsonDecode(jsonEncode(progressSnapshot(store))) as Json;
    ProgressStore.useMemory();
    expect(work(await ProgressStore.open()), 400);
    // Another phone adds its own hours, and nothing counts twice.
    SharedPreferences.setMockInitialValues({});
    ProgressStore.useMemory();
    final other = await ProgressStore.open();
    await other.addWork('bwl/3', 1);
    for (var i = 0; i < 3; i++) { await mergeProgress(other, file); }
    expect((work(other), other.performance.value.answers['2026-12-31T14']!.helped.single), (500, Help.ate));
    for (final bad in ['x', {'since': -1, 'work': <String, dynamic>{}, 'answers': <String, dynamic>{}}, {'since': 1, 'work': {'2026-12-31': {'a': {'24': 1}}}, 'answers': <String, dynamic>{}},
      {'since': 1, 'work': <String, dynamic>{}, 'answers': {'2026-12-31': <String, dynamic>{}}}]) {
      await expectLater(mergeProgress(other, {...file, 'performance': bad}), throwsFormatException);
    }
  });
  test('nothing is sent when the repository is public', () async {
    final store = await ProgressStore.open(), sent = <String>[];
    await store.addWork('bwl/1', 1);
    for (final private in [false, true]) {
      sent.clear();
      final api = GithubProgressApi('t', MockClient((request) async {
        if (request.method == 'PUT') sent.add(utf8.decode(base64Decode((jsonDecode(request.body) as Json)['content'] as String)));
        return request.url.path.endsWith('.json') ? http.Response('{}', request.method == 'PUT' ? 201 : 404) : http.Response(jsonEncode({'private': private}), 200);
      }));
      if (private) { await api.sync(store); } else { await expectLater(api.sync(store), throwsStateError); }
      expect(sent.length, private ? 1 : 0);
    }
    expect(sent.single, contains('"performance"'));
    expect(progressRepository, endsWith('-progress'));
  });
  test('the answers of a test are work, each one once', () async {
    final store = await ProgressStore.open(), script = scripts['bwl']!;
    int work() => store.performance.value.work.values.expand((devices) => devices.values).expand((hours) => hours.values).fold(0, (sum, one) => sum + one);
    final run = RunningTest.start(store, script, 1);
    await pumpEventQueue();
    run.items[0].answer = run.items[0].question.solution;
    await run.save(store, script.course);
    await pumpEventQueue();
    // It could still be changed.
    expect(work(), 0);
    run.check();
    await run.save(store, script.course);
    run.goTo(1);
    await run.save(store, script.course);
    await pumpEventQueue();
    expect(work(), 40);
    run.items[1].answer = run.items[1].options.firstWhere((one) => one != run.items[1].question.solution);
    await run.finish(store, script.course);
    await pumpEventQueue();
    expect(work(), 60);
    // The same test again is new work.
    final again = RunningTest.start(store, script, 1);
    await pumpEventQueue();
    again.items[0].answer = again.items[0].question.solution;
    await again.finish(store, script.course);
    await pumpEventQueue();
    expect(work(), 100);
  });
  test('the marks from before count with their time', () async {
    final store = await ProgressStore.open(), script = scripts['formal_logic']!, ids = conceptsOf(script).take(3).toList();
    await store.mergeUnclear(script.course, {
      clearId(ids[0]): (ranges: const [[0, 1]], text: '', updated: at(10).millisecondsSinceEpoch),
      ids[1]: (ranges: const [[0, 1]], text: '', updated: at(10).millisecondsSinceEpoch),
      clearId(ids[2]): (ranges: const [[0, 1]], text: '', updated: at(12).millisecondsSinceEpoch)});
    expect(workBefore(store, 0), [(at(10), effortOf(script, ids[0])), (at(12), effortOf(script, ids[2]))]);
    expect(workBefore(store, at(11).millisecondsSinceEpoch).length, 1);
  });

  Future<ProgressStore> fill(Hours hours, {Map<String, Answer> answers = const {}}) async {
    final store = await ProgressStore.open();
    final (own, usage) = dataOf(hours, answers: answers);
    await store.mergeUse(usage);
    await store.mergePerformance(own);
    return store;
  }
  Future<void> page(WidgetTester tester, ProgressStore store, {double scale = 1, Size size = const Size(360, 780), bool dark = true}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(theme: dark ? ThemeData.dark() : null, home: MediaQuery(data: MediaQueryData(size: size, textScaler: TextScaler.linear(scale)), child: StatsPage(store))));
    await tester.pumpAndSettle();
  }
  Finder key(String name) => find.byKey(ValueKey(name));
  Future<void> choose(WidgetTester tester, StatsTab tab) async { await tester.tap(key('tab-${tab.name}')); await tester.pumpAndSettle(); }
  testWidgets('the statistics show one subject at a time below the points', (tester) async {
    for (final (scale, size, dark) in const [(1.0, Size(360, 780), true), (2.0, Size(320, 640), false), (1.0, Size(900, 700), true)]) {
      SharedPreferences.setMockInitialValues({});
      ProgressStore.useMemory();
      now = at(15).add(const Duration(minutes: 20));
      final store = await fill({...weeks(now), at(9): (55, 7), at(10): (50, 11.5), at(13): (50, 1.5), at(14): (50, 1), at(15): (20, 7)}, answers: {
        '2026-12-28T13': answer([Help.ate], hours: 2), '2026-12-29T13': answer([Help.ate, Help.moved]), '2026-12-30T13': answer([Help.finished], hours: 3)});
      await page(tester, store, scale: scale, size: size, dark: dark);
      expect(tester.takeException(), isNull);
      double top(String name) => tester.getTopLeft(key(name)).dy;
      const subjects = {
        StatsTab.times: ['performance-times', 'performance-trend', 'performance-normal'], StatsTab.drops: ['performance-risk', 'performance-causes', 'performance-helps', 'performance-recovery'],
        StatsTab.analytics: ['rate-day'], StatsTab.data: ['use-today', 'use-week', 'use-month'], StatsTab.today: ['performance-now', 'performance-doing', 'performance-question', 'work-day', 'performance-peaks']};
      for (final MapEntry(key: tab, value: parts) in subjects.entries) {
        await choose(tester, tab);
        final order = ['points-today', 'tab-${tab.name}', ...parts];
        expect([...order]..sort((a, b) => top(a).compareTo(top(b))), order);
        for (final other in subjects.keys) { if (other != tab) expect([for (final part in subjects[other]!) if (key(part).evaluate().isNotEmpty) part], isEmpty, reason: '${tab.title} ${other.title}'); }
        expect(key('performance-waiting'), findsNothing);
        expect(tester.takeException(), isNull);
      }
      expect(find.text('Back after 2 h. What helped?'), findsOneWidget);
      // Several answers are possible, and a second tap takes one back.
      for (final help in ['ate', 'moved', 'ate']) { await tester.ensureVisible(key('help-$help')); await tester.pumpAndSettle(); await tester.tap(key('help-$help')); await tester.pumpAndSettle(); }
      expect(store.performance.value.answers['2026-12-31T13']!.helped, [Help.moved]);
      await tester.tap(key('help-nothing'));
      await tester.pumpAndSettle();
      expect(store.performance.value.answers['2026-12-31T13']!.helped, [Help.nothing]);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });
  testWidgets('the names of the subjects stay at the top, and another subject begins at its top', (tester) async {
    final store = await fill(weeks(now));
    await page(tester, store);
    await choose(tester, StatsTab.times);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -900));
    await tester.pumpAndSettle();
    final bar = tester.getRect(find.byType(AppBar)).bottom;
    expect((tester.getTopLeft(key('tab-drops')).dy, key('points-today').evaluate().length), (bar, 0));
    await choose(tester, StatsTab.drops);
    expect(tester.getTopLeft(key('tab-drops')).dy, bar);
    expect(tester.getTopLeft(key('performance-risk')).dy, inInclusiveRange(bar + 52, bar + 90));
  });
  testWidgets('both diagrams of a day show the same day', (tester) async {
    final store = await fill({at(10, 30): (30, 3), at(10): (55, 4)});
    await store.mergePerformance((since: 0, work: const {}, answers: const {}, doing: {for (final (what, from, to) in [(Activity.eating, at(12, 30), DateTime(2026, 12, 30, 12, 30)), (Activity.sleeping, at(23, 30), at(7))])
      spellKey(what, from.millisecondsSinceEpoch): (what: what, from: from.millisecondsSinceEpoch, to: to.millisecondsSinceEpoch, updated: 1)}));
    await page(tester, store);
    expect(find.text('Today'), findsWidgets);
    await tester.ensureVisible(key('work-day-before'));
    await tester.pumpAndSettle();
    await tester.tap(key('work-day-before'));
    await tester.pumpAndSettle();
    expect((find.text('Yesterday').evaluate().length, find.text('3.0 concepts').evaluate().length), (1, 1));
    await choose(tester, StatsTab.data);
    expect((find.text('Yesterday').evaluate().length, key('use-today').evaluate().length), (1, 1));
    await choose(tester, StatsTab.today);
    expect(tester.getSize(key('work-10')).height, greaterThan(40));
    // The exact times stand below the hours: lunch below 12:00, and the night goes on to the next day.
    final meal = key('did-${spellKey(Activity.eating, at(12, 30).millisecondsSinceEpoch)}');
    expect(tester.getCenter(meal).dx, closeTo(tester.getCenter(key('work-12')).dx, 5));
    expect(key('line-sleeping'), findsOneWidget);
    await Scrollable.ensureVisible(tester.element(meal), alignment: .5);
    await tester.pumpAndSettle();
    await tester.tap(meal);
    await tester.pumpAndSettle();
    expect(find.text('12:00 – 12:30'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect((meal.evaluate().length, key('line-eating').evaluate().length), (0, 0));
    await tester.ensureVisible(key('work-day-after'));
    await tester.pumpAndSettle();
    await tester.tap(key('work-day-after'));
    await tester.pumpAndSettle();
    expect(key('line-sleeping'), findsOneWidget);
  });
  testWidgets('several activities can go on at the same time, with their minutes', (tester) async {
    final store = await fill({at(14): (55, 4)});
    await page(tester, store);
    Future<void> tap(Activity what) async { await tester.ensureVisible(key('doing-${what.name}')); await tester.pumpAndSettle(); await tester.tap(key('doing-${what.name}')); await tester.pumpAndSettle(); }
    await tap(Activity.eating);
    await tap(Activity.working);
    now = now.add(const Duration(minutes: 12));
    await store.addUse(now, now.add(const Duration(seconds: 1)), null);
    await tester.pumpAndSettle();
    expect((find.text('Eating · 12 min').evaluate().length, find.text('Working · 12 min').evaluate().length), (1, 1));
    await tap(Activity.eating);
    expect((find.text('Eating').evaluate().length, find.text('Working · 12 min').evaluate().length), (2, 1));
    // A tap by mistake leaves nothing.
    await tap(Activity.moving);
    await tap(Activity.moving);
    expect(key('line-moving'), findsNothing);
    final file = jsonDecode(jsonEncode(progressSnapshot(store))) as Json;
    SharedPreferences.setMockInitialValues({});
    ProgressStore.useMemory();
    final other = await ProgressStore.open();
    await mergeProgress(other, file);
    expect([for (final one in Insight.of(other, now).did) (one.what, one.running)], [(Activity.eating, false), (Activity.working, true)]);
    expect(tester.takeException(), isNull);
  });
  testWidgets('at the beginning the page says how much is missing', (tester) async {
    final store = await fill({at(13): (55, 4), at(14): (55, 5)});
    await page(tester, store);
    for (final (tab, texts) in const [(StatsTab.times, ['Best times', '2 / 10 hours']), (StatsTab.drops, ['Prediction', '2 / 12 hours', 'What helps you', '0 / 1 answer']), (StatsTab.today, ['Your normal', '2 / 5 hours'])]) {
      await choose(tester, tab);
      for (final text in texts) { expect(find.text(text), findsOneWidget, reason: text); }
      for (final name in ['performance-question', 'performance-risk', 'performance-times', 'performance-normal', 'performance-helps']) { expect(key(name), findsNothing); }
    }
    await tester.pumpWidget(const SizedBox.shrink());
    SharedPreferences.setMockInitialValues({});
    ProgressStore.useMemory();
    await page(tester, await ProgressStore.open());
    expect(tester.takeException(), isNull);
    expect(find.text('0 / 5 hours'), findsOneWidget);
  });
  testWidgets('the running app tells about a drop, asks later, and a tap stores the answer', (tester) async {
    final said = <Notice>[], planned = <Notice?>[], say = Reminders.say, later = Reminders.later;
    Reminders.say = said.add;
    Reminders.later = planned.add;
    addTearDown(() { Reminders.say = say; Reminders.later = later; Reminders.tapped.value = null; });
    now = at(14).add(const Duration(minutes: 58));
    final store = await fill({...good, at(14): (48, 1)});
    await tester.pumpWidget(const MathsReader());
    await tester.pumpAndSettle();
    Future<void> minutes(int count) async {
      for (var i = 0; i < count; i++) { now = now.add(const Duration(minutes: 1)); await tester.pump(const Duration(minutes: 1)); }
    }
    await minutes(3);
    expect([for (final one in said) one.key], ['drop 2026-12-31T14']);
    await minutes(3);
    expect(said.length, 1);
    await store.addWork('x', 6.5);
    await minutes(1);
    expect([for (final one in said) one.key], ['drop 2026-12-31T14', 'back 2026-12-31T14']);
    // One of the three buttons of the message.
    Reminders.tapped.value = (slump: said.last.slump, help: Help.ate);
    await tester.pumpAndSettle();
    expect((find.text('Saved: Ate something').evaluate().length, store.performance.value.answers['2026-12-31T14']!.helped.single), (1, Help.ate));
    expect(find.byType(StatsPage), findsNothing);
    // The message itself opens the statistics.
    Reminders.tapped.value = (slump: null, help: null);
    await tester.pumpAndSettle();
    expect(find.byType(StatsPage), findsOneWidget);
    // The plan for later exists only while the app is closed.
    for (final state in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]) { tester.binding.handleAppLifecycleStateChanged(state); }
    expect(planned.last?.at, at(17));
    now = now.add(const Duration(minutes: 12));
    for (final state in [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) { tester.binding.handleAppLifecycleStateChanged(state); }
    await tester.pumpAndSettle();
    expect((planned.last, store.notes.breaks.single), (null, 12));
  });
  test('two years of hours are quick to look through', () {
    final all = weeks(now, days: 700), watch = Stopwatch()..start();
    final one = insight(all, now);
    expect((one.rated.length, one.risk!.gain! > 0), (4900, true));
    one.byLength;
    expect(watch.elapsedMilliseconds, lessThan(2500));
    debugPrint('${watch.elapsedMilliseconds} ms');
  });
}

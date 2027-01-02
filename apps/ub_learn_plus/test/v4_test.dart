import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ub_content/ub_content.dart';
import 'package:ub_learn_plus/ai_engine.dart';
import 'package:ub_learn_plus/ai_usage.dart';
import 'package:ub_learn_plus/app_settings.dart';
import 'package:ub_learn_plus/extras.dart';
import 'package:ub_learn_plus/github_progress.dart';
import 'package:ub_learn_plus/main.dart';
import 'package:ub_learn_plus/performance.dart';
import 'package:ub_learn_plus/performance_watch.dart';
import 'package:ub_learn_plus/points.dart';
import 'package:ub_learn_plus/progress_store.dart';
import 'package:ub_learn_plus/rates.dart';
import 'package:ub_learn_plus/reminder.dart';
import 'package:ub_learn_plus/usage.dart';

(Performance, Usage) dataOf(Map<DateTime, (int, double)> hours) {
  final work = <String, Map<int, int>>{}, use = <String, Map<int, int>>{};
  for (final MapEntry(:key, value: (minutes, done)) in hours.entries) {
    (work[dayKey(key)] ??= {})[key.hour] = (done * 100).round();
    (use[dayKey(key)] ??= {})[key.hour] = minutes * 60;
  }
  return ((since: 1, work: {for (final one in work.entries) one.key: {'a': one.value}}, answers: const {}, doing: const {}),
    {for (final one in use.entries) one.key: {'a': (hours: one.value, courses: const <String, int>{})}});
}
final _now = DateTime(2026, 12, 31, 15, 5);
Map<DateTime, (int, double)> get _past => {for (var ago = 1; ago <= 6; ago++) for (final hour in [13, 14]) DateTime(2026, 12, 31 - ago, hour): (30, 6)};
Insight _insight((int, double)? last) {
  final (own, use) = dataOf({..._past, if (last != null) DateTime(2026, 12, 31, 14): last});
  return Insight.from(own, use, const [], _now);
}

void main() {
  test('both targets follow A = S / T and E = W / S', () {
    final fine = Rates.of(_insight((30, 6)));
    expect((fine.now.activity, fine.now.efficiency, fine.productivity, fine.activity, fine.efficiency), (.5, 12.0, 6.0, .5, 12.0));
    expect(fine.recent.length, 12);
    expect([for (final last in [(30, 6.0), (15, 3.0), (30, 2.0), (15, 1.0), null]) Rates.of(_insight(last)).state],
      [RateState.fine, RateState.busy, RateState.body, RateState.busy, RateState.inactive]);
    // A few minutes say nothing about the efficiency, and nothing is low without hours to compare.
    expect(Rates.of(_insight((5, 0))).metrics.efficiency.decrease, isNull);
    final (own, use) = dataOf({DateTime(2026, 12, 31, 14): (10, .1)});
    expect(Rates.of(Insight.from(own, use, const [], _now)).state, RateState.learning);
  });
  test('a weak target gives one message', () {
    PhoneNotes notes([Map<String, int> told = const {}]) => (day: '', tasks: const {}, told: told, breaks: const []);
    final body = Advisor(_insight((30, 2)), notes()).now()!;
    expect((body.title, body.text.contains('food')), ('Learning efficiency dropped', true));
    expect(Advisor(_insight((15, 3)), notes()).now()!.title, 'Study activity dropped');
    expect(Advisor(_insight((30, 6)), notes()).now(), isNull);
    expect(Advisor(_insight((30, 2)), notes({body.key: 1})).now(), isNull);
  });
  test('days without learning are told, also how many', () {
    final (_, use) = dataOf({DateTime(2026, 12, 29, 15): (40, 2)});
    final all = inactivityFor(use, _now);
    expect((all.length, all.first.at, all.first.text.contains('2 days in a row')), (7, DateTime(2026, 12, 31, 18), true));
    final (_, today) = dataOf({DateTime(2026, 12, 31, 9): (40, 2)});
    expect(inactivityFor(today, _now).first.at.day, 1);
    expect(inactivityFor(const {}, _now), isEmpty);
  });
  test('the text and the diagrams of the AI are read', () {
    final blocks = blocksOf('**Problem.** Show \\(a\\).\n\n1. First \$x\$\n- point\n\\[ x^2 \\]\n\$\$\ny\n\$\$\n```\ncode\n```', 'x');
    expect([for (final one in blocks) one.runtimeType], [TextBlock, PointBlock, PointBlock, MathBlock, MathBlock, CodeBlock]);
    expect((blocks.first as TextBlock).text, r'Problem. Show $a$.');
    final chart = FlowChart.parse('box a: Assume A\nbox b: B\nbox c: Impossible\na -> b: rule\nb -> c\nx -> a\ncaption: Why.')!;
    expect(chart.rows, [['a'], ['b'], ['c']]);
    expect(chart.arrows.length, 2);
    expect(FlowChart.parse('box a: A\nbox b: B\nbox c: C\nbox d: D\na -> b\nb -> d\nc -> d')!.rows, [['a'], ['b', 'c'], ['d']]);
    expect(FlowChart.parse('box a: A\nbox b: B\na -> b\nb -> a')!.rows.expand((row) => row).length, 2);
    expect(FlowChart.parse('no diagram'), isNull);
  });
  test('limits are read, and old ones are not known', () {
    final now = DateTime.fromMillisecondsSinceEpoch(1798833535718);
    PlanUse codex(int resets) => AiUsage.codexUse('cut"rate_limits"\n{"timestamp":"2026-12-31T23:48:17.902Z","payload":{"rate_limits":{"primary":{"used_percent":15.0,"window_minutes":300,"resets_at":$resets},"secondary":{"used_percent":91.0,"window_minutes":10080,"resets_at":1799203956}}}}', now)!;
    expect((codex(1798768878).hours, codex(1798768878).week!.percent, codex(1798840000).hours!.percent), (null, 91, 15));
    const claude = '{"version":2,"samples":[{"t":1798833535718,"u":{"fh":5,"sd":97}}]}';
    expect((AiUsage.claudeUse(claude, now)!.hours!.percent, AiUsage.claudeUse(claude, now)!.week!.percent), (5, 97));
    final later = AiUsage.claudeUse(claude, now.add(const Duration(hours: 6)))!;
    expect((later.hours, later.week!.percent), (null, 97));
    expect(AiUsage.claudeUse('{}', now), isNull);
  });
  test('additions are synced, and a deleted one stays deleted', () async {
    SharedPreferences.setMockInitialValues({});
    ProgressStore.useMemory();
    final store = await ProgressStore.open(), course = scripts.values.first.course;
    await store.addExtra(course, (place: 'p', kind: ExtraKind.theory, question: '', text: 'More', by: 'Codex', updated: 0));
    final first = progressSnapshot(store);
    final key = store.extrasOf(course, 'p').single.key;
    await store.setExtraText(course, key, '');
    await mergeProgress(store, first);
    expect(store.extrasOf(course, 'p'), isEmpty);
    SharedPreferences.setMockInitialValues({});
    ProgressStore.useMemory();
    final other = await ProgressStore.open();
    await mergeProgress(other, first);
    expect(other.extrasOf(course, 'p').single.value.text, 'More');
    ProgressStore.useMemory();
    expect((await ProgressStore.open()).extrasOf(course, 'p').single.value.by, 'Codex');
  });

  testWidgets('a red concept can be extended, and the sidebar shows targets and limits', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    final old = (AiEngine.available, AiEngine.write, AiEngine.openAiConnected, AiUsage.read, pointsClock);
    AiEngine.available = true;
    AiEngine.openAiConnected = () async => true;
    AiUsage.read = () async => (openai: (hours: (percent: 15, resets: null), week: (percent: 91, resets: null), at: DateTime.now()), claude: (hours: null, week: (percent: 97, resets: null), at: DateTime.now()));
    final prompts = <String>[];
    AiEngine.write = (prompt, _) async {
      prompts.add(prompt);
      return (text: prompt.contains('box a') ? 'box a: Rule A ⇒ B\nbox b: assume A\nbox c: known ¬B\nbox d: impossible together\na -> b\nb -> d: gives B\nc -> d: fact\ncaption: The assumption breaks the known fact.'
        : 'Problem: a dog has four legs.\n\n1. Assume \$A\$.\n2. The rule gives \$B\$.\n\n\$\$A \\Rightarrow B\$\$', by: 'Codex');
    };
    pointsClock = () => _now;
    try {
      if (Platform.isWindows && Platform.environment['SHOTS'] != null) {
        for (final (name, file) in [('Segoe UI', r'C:\Windows\Fonts\segoeui.ttf'), ('Roboto', r'C:\Windows\Fonts\segoeui.ttf'), ('FlutterTest', r'C:\Windows\Fonts\segoeui.ttf')]) {
          await (FontLoader(name)..addFont(Future.value(ByteData.sublistView(File(file).readAsBytesSync())))).load();
        }
        for (final family in (jsonDecode(await rootBundle.loadString('FontManifest.json')) as List).cast<Map<String, dynamic>>()) {
          final loader = FontLoader(family['family'] as String);
          for (final font in family['fonts'] as List) { loader.addFont(rootBundle.load((font as Map)['asset'] as String)); }
          await loader.load();
        }
        final icons = File('${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
        if (icons.existsSync()) await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(icons.readAsBytesSync())))).load();
      }
      final script = scripts['mathematik_1']!, id = script.sheets.first.lessons.first.concepts.first.id;
      SharedPreferences.setMockInitialValues({'reader.lastCourse': 'mathematik_1'});
      ProgressStore.useMemory();
      final store = await ProgressStore.open();
      final (own, use) = dataOf({..._past, DateTime(2026, 12, 31, 14): (30, 2)});
      await store.mergePerformance(own);
      await store.mergeUse(use);
      await store.saveUnclear(script.course, id, const [[0, 1]], '');
      tester.view.physicalSize = const Size(1360, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final page = GlobalKey();
      await tester.pumpWidget(RepaintBoundary(key: page, child: const MathsReader()));
      await tester.pumpAndSettle();
      Future<void> shot(String name) async {
        final folder = Platform.environment['SHOTS'];
        if (folder == null) return;
        await tester.runAsync(() async {
          final image = await (page.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage();
          File('$folder/$name.png').writeAsBytesSync((await image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
        });
      }
      for (final key in ['desktop-target-Activity', 'desktop-target-Efficiency', 'ai-usage-OpenAI', 'ai-usage-Claude', 'connect-OpenAI', 'connect-Claude']) { expect(find.byKey(ValueKey(key)), findsOneWidget, reason: key); }
      expect((find.text('91 %').evaluate().length, find.text('97 %').evaluate().length, find.text('Less progress than normal').evaluate().length), (1, 1, 1));

      final add = find.byKey(const ValueKey('add-example'));
      await tester.scrollUntilVisible(add, 200, scrollable: find.descendant(of: find.byKey(const ValueKey('desktop-reader-mathematik_1')), matching: find.byType(Scrollable)).first);
      await tester.pumpAndSettle();
      expect(add, findsOneWidget);
      await tester.tap(add);
      await tester.pumpAndSettle();
      expect(prompts.single, contains('The notes so far'));
      // Nothing is stored before it is kept.
      expect(store.extrasOf(script.course, id), isEmpty);
      await tester.ensureVisible(find.byKey(const ValueKey('extra-keep')));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(add, -150, scrollable: find.descendant(of: find.byKey(const ValueKey('desktop-reader-mathematik_1')), matching: find.byType(Scrollable)).first);
      await tester.pumpAndSettle();
      await Scrollable.ensureVisible(tester.element(add), alignment: .35);
      await tester.pumpAndSettle();
      await shot('draft');
      await tester.ensureVisible(find.byKey(const ValueKey('extra-keep')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('extra-keep')));
      await tester.pumpAndSettle();
      expect(store.extrasOf(script.course, id).single.value.kind, ExtraKind.example);
      final readerScroll = find.descendant(of: find.byKey(const ValueKey('desktop-reader-mathematik_1')), matching: find.byType(Scrollable)).first;
      await tester.scrollUntilVisible(find.byKey(const ValueKey('add-diagram')), -150, scrollable: readerScroll);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('add-diagram')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const ValueKey('extra-keep')));
      await tester.pumpAndSettle();
      await shot('diagram');
      await tester.tap(find.byKey(const ValueKey('extra-keep')));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.byKey(const ValueKey('add-question')), -150, scrollable: readerScroll);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('add-question')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('ask-field')), 'Why?');
      await tester.testTextInput.receiveAction(TextInputAction.send);
      await tester.pumpAndSettle();
      expect(prompts.last, contains('Why?'));
      expect(prompts.last, contains('a dog has four legs'));
      expect(prompts.last, contains('impossible together'));
      await tester.ensureVisible(find.byKey(const ValueKey('extra-discard')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('extra-discard')));
      await tester.pumpAndSettle();
      expect(store.extrasOf(script.course, id).length, 2);
      await tester.scrollUntilVisible(find.byKey(const ValueKey('add-theory')), -150,
        scrollable: find.descendant(of: find.byKey(const ValueKey('desktop-reader-mathematik_1')), matching: find.byType(Scrollable)).first);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('add-theory')));
      await tester.pumpAndSettle();
      expect(prompts.last, contains('in more depth'));
      await tester.ensureVisible(find.byKey(const ValueKey('extra-discard')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('extra-discard')));
      await tester.pumpAndSettle();
      // When it is clear, the additions stay and the buttons go.
      await store.saveUnclear(script.course, id, const [], '');
      await tester.pumpAndSettle();
      final kept = find.textContaining('a dog has four legs');
      await tester.scrollUntilVisible(kept, -150, scrollable: find.descendant(of: find.byKey(const ValueKey('desktop-reader-mathematik_1')), matching: find.byType(Scrollable)).first);
      await tester.pumpAndSettle();
      await shot('kept');
      expect((find.byKey(const ValueKey('add-example')).evaluate().length, kept.evaluate().length), (0, 1));
      await tester.tap(find.byTooltip('Navigation'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('desktop-nav-statistics')));
      await tester.pumpAndSettle();
      await shot('statistics');
      expect(find.byKey(const ValueKey('rates')), findsOneWidget);
      // The settings: the start with Windows, and the theme.
      final asked = <List<String>>[], registry = AppSettings.registry;
      addTearDown(() => AppSettings.registry = registry);
      AppSettings.registry = (arguments) async { asked.add(arguments); return ProcessResult(0, arguments.first == 'query' ? 1 : 0, '', ''); };
      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('settings-start')));
      await tester.pumpAndSettle();
      expect([for (final one in asked) one.first], ['query', 'add']);
      expect(tester.widget<Switch>(find.byKey(const ValueKey('settings-start'))).value, isTrue);
      await tester.tap(find.text('Light'));
      await tester.pumpAndSettle();
      await shot('settings');
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      expect(Theme.of(tester.element(find.byTooltip('Settings'))).brightness, Brightness.light);
      await tester.tap(find.byTooltip('Navigation'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('desktop-nav-read')));
      await tester.pumpAndSettle();
      await shot('light');
      await AppSettings.load();
      expect(AppSettings.theme.value, ThemeMode.light);
      AppSettings.theme.value = ThemeMode.dark;
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    } finally {
      AiEngine.available = old.$1; AiEngine.write = old.$2; AiEngine.openAiConnected = old.$3; AiUsage.read = old.$4; pointsClock = old.$5;
      debugDefaultTargetPlatformOverride = null;
    }
  });
}

import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ub_content/ub_content.dart';
import 'package:ub_learn_plus/github_progress.dart';
import 'package:ub_learn_plus/github_refresh.dart';
import 'package:ub_learn_plus/github_ui.dart';
import 'package:ub_learn_plus/main.dart';
import 'package:ub_learn_plus/progress_store.dart';
import 'package:ub_learn_plus/pull_covers.dart';
import 'package:ub_learn_plus/reader.dart';

/// The list of a page. The main pages lie in a list that goes sideways.
final vertical = find.byWidgetPredicate((widget) => widget is Scrollable && widget.axis == Axis.vertical).first;
final cover = find.byKey(const ValueKey('pull-cover'));
final settings = find.byTooltip('Change cover');

void phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  tester.view.padding = tester.view.viewPadding = const FakeViewPadding(top: 96);
  addTearDown(tester.view.reset);
}

Future<void> frames(WidgetTester tester, double seconds) async {
  for (var i = 0; i < seconds * 20; i++) { await tester.pump(const Duration(milliseconds: 50)); }
}

// Pulls the page down by some pixels and leaves the finger on it.
Future<TestGesture> pull(WidgetTester tester, double distance) async {
  final finger = await tester.startGesture(const Offset(180, 300));
  // The first movement decides between down and sideways.
  await finger.moveBy(const Offset(0, 20));
  await finger.moveBy(const Offset(0, 20));
  for (var i = 0; i < 10; i++) {
    await finger.moveBy(Offset(0, distance / 10));
    await tester.pump(const Duration(milliseconds: 16));
  }
  return finger;
}

/// A synchronization that goes on when the test says so.
class SlowSync extends Fake implements GithubProgressSync {
  final end = Completer<bool>();
  @override
  double progress = 0;
  @override
  bool starting = false;
  @override
  final state = ValueNotifier(SyncState.synced);
  @override
  final status = ValueNotifier('Synced with GitHub');
  @override
  final revision = ValueNotifier(0);
  @override
  bool get connected => true;
  @override
  bool get configured => true;
  @override
  Future<void> initialize(ProgressStore store) async {}
  @override
  Future<bool> syncNow() => end.future;
}

SlowSync useSlowSync() {
  final real = GithubProgressSync.instance, slow = SlowSync();
  GithubProgressSync.instance = slow;
  addTearDown(() => GithubProgressSync.instance = real);
  return slow;
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({startedKeyFor(mathematik1): true});
    ProgressStore.useMemory();
  });

  final pages = <String, (Widget Function(), Finder)>{
    'home': (() => const MathsReader(), find.text('Hey Kossivi,')),
    'reader': (() => MaterialApp(home: ReadingScreen(scripts['mathematik_1']!)), find.byType(CustomScrollView)),
    'lesson': (() => MaterialApp(home: ReadingScreen(scripts['mathematik_1']!, review: '5.6')), find.byType(CustomScrollView)),
  };
  for (final MapEntry(key: name, value: (build, mark)) in pages.entries) {
    testWidgets('pulling moves the whole page and shows the cover: $name', (tester) async {
      phone(tester);
      await tester.pumpWidget(build());
      await tester.pumpAndSettle();
      expect(find.byType(GithubRefresh), findsOneWidget);
      expect(cover, findsNothing);
      // A lesson opens in the middle of the script, whose beginning is above it.
      final list = tester.state<ScrollableState>(vertical).position;
      // Its length is only known once everything above was drawn.
      for (var i = 0; i < 200 && list.pixels > list.minScrollExtent; i++) {
        list.jumpTo(list.minScrollExtent);
        await tester.pumpAndSettle();
      }
      expect(list.pixels, list.minScrollExtent);
      final before = tester.getTopLeft(mark).dy;
      final finger = await pull(tester, 240);
      final pulled = tester.getTopLeft(mark).dy - before;
      expect(pulled, greaterThan(120));
      expect(cover, findsOneWidget);
      expect(settings, findsNothing, reason: 'only while it works');
      await finger.up();
      await frames(tester, 1);
      expect(settings, findsNothing);
      // The cover is the only sign of loading.
      expect(find.byType(RefreshProgressIndicator), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.textContaining('Connect GitHub'), findsOneWidget);
      await frames(tester, 4);
      expect(cover, findsNothing);
      expect(settings, findsNothing);
      expect(tester.getTopLeft(mark).dy, before);
      expect(tester.takeException(), isNull);
      await tester.pumpAndSettle();
    });
  }

  testWidgets('a short pull and a page pushed back do not hold the page', (tester) async {
    phone(tester);
    await tester.pumpWidget(const MathsReader());
    await tester.pumpAndSettle();
    var finger = await pull(tester, 60);
    expect(cover, findsOneWidget);
    await finger.up();
    await frames(tester, .6);
    expect(cover, findsNothing);
    expect(find.textContaining('Connect GitHub'), findsNothing);
    // Pushing the page up closes the cover while it still works.
    await (await pull(tester, 240)).up();
    await frames(tester, .5);
    expect(settings, findsNothing);
    finger = await pull(tester, -120);
    await finger.up();
    await frames(tester, .6);
    expect(cover, findsNothing);
    // The next pull works as before.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    final list = tester.state<ScrollableState>(vertical).position;
    list.jumpTo(0);
    await (await pull(tester, 240)).up();
    await frames(tester, .5);
    expect(settings, findsNothing);
    await frames(tester, 5);
    expect(cover, findsNothing);
    // In the middle of the page the list scrolls first.
    list.jumpTo(500);
    finger = await pull(tester, 240);
    expect(cover, findsNothing);
    expect(list.pixels, lessThan(300));
    await finger.up();
    await tester.pumpAndSettle();
  });

  testWidgets('a shuffled cycle shows every cover without a settings button', (tester) async {
    phone(tester);
    await tester.pumpWidget(const MathsReader());
    await tester.pumpAndSettle();
    PullCover? last;
    for (var round = 0; round < 2; round++) {
      final seen = <PullCover>{};
      for (var i = 0; i < PullCover.values.length; i++) {
        await (await pull(tester, 240)).up();
        await frames(tester, .5);
        expect(settings, findsNothing);
        PullCover current() => (tester.widget<CustomPaint>(cover).painter! as CoverPainter).cover;
        expect(current(), isNot(last));
        last = current();
        seen.add(last);
        await frames(tester, .3);
        expect(current(), last);
        await frames(tester, 5);
        await tester.pumpAndSettle();
      }
      expect(seen, unorderedEquals(PullCover.values));
    }
  });

  testWidgets('the synchronization at the start of the app shows a cover, a later one does not', (tester) async {
    phone(tester);
    final sync = GithubProgressSync.instance;
    addTearDown(() { sync.starting = false; sync.state.value = SyncState.signedOut; });
    await tester.pumpWidget(const MathsReader());
    await tester.pumpAndSettle();
    sync.state.value = SyncState.syncing;
    await frames(tester, .6);
    expect(cover, findsNothing);
    sync.state.value = SyncState.signedOut;
    sync.starting = true;
    sync.state.value = SyncState.syncing;
    await frames(tester, .6);
    expect(cover, findsOneWidget);
    expect(tester.getTopLeft(find.byType(CustomScrollView).evaluate().isEmpty ? find.byType(SingleChildScrollView).first : find.byType(CustomScrollView)).dy, greaterThan(100));
    await frames(tester, 5);
    expect(cover, findsNothing);
    // The GitHub button shows a problem, so nothing pops up.
    expect(find.byType(SnackBar), findsNothing);
    // The page can still be pulled, and pushed up while the start is synchronized.
    await (await pull(tester, 240)).up();
    await frames(tester, .5);
    expect(cover, findsOneWidget);
    await frames(tester, 5);
    // The ring beside the GitHub logo turns until the synchronization ends.
    sync.state.value = SyncState.signedOut;
    await tester.pumpAndSettle();
  });

  double part(WidgetTester tester) => (tester.widget<CustomPaint>(cover).painter! as CoverPainter).now.part;

  testWidgets('the cover fills with the synchronization and is only full at its end', (tester) async {
    phone(tester);
    final sync = useSlowSync();
    await tester.pumpWidget(const MathsReader());
    await tester.pumpAndSettle();
    final finger = await pull(tester, 240), parts = [part(tester)];
    expect(parts.last, inInclusiveRange(.1, CoverMoment.pulled));
    await finger.up();
    Future<void> wait(double seconds) async {
      for (var i = 0; i < seconds * 20; i++) {
        await tester.pump(const Duration(milliseconds: 50));
        parts.add(part(tester));
      }
    }
    // GitHub has not answered yet: it goes on, but not far.
    await wait(1);
    expect(parts.last, greaterThan(parts.first));
    await wait(20);
    expect(parts.last, lessThan(.3));
    sync.progress = .4;
    await wait(1);
    expect(parts.last, inInclusiveRange(.4, .68));
    sync.progress = .7;
    await wait(20);
    expect(parts.last, inInclusiveRange(.7, .951));
    sync.end.complete(true);
    await wait(.5);
    expect(parts.last, 1);
    for (var i = 1; i < parts.length; i++) { expect(parts[i], greaterThanOrEqualTo(parts[i - 1]), reason: 'never backwards'); }
    await frames(tester, 1.5);
    expect(cover, findsNothing);
    expect(find.byType(SnackBar), findsNothing);
    await tester.pumpAndSettle();
  });

  testWidgets('the GitHub button shows the check at the moment the cover is full', (tester) async {
    phone(tester);
    final sync = useSlowSync();
    await tester.pumpWidget(const MathsReader());
    await tester.pumpAndSettle();
    final check = find.byTooltip('GitHub progress: synced'), icon = find.descendant(of: find.byType(GithubButton), matching: find.byIcon(Icons.check_circle));
    expect(check, findsOneWidget);
    await (await pull(tester, 240)).up();
    await frames(tester, 1.5);
    sync.end.complete(true);
    var full = 0;
    for (var i = 0; i < 120 && full < 6; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      if (cover.evaluate().isEmpty) break;
      if (part(tester) < 1) {
        expect((check.evaluate().length, icon.evaluate().length), (0, 0), reason: 'still filling');
      } else if (++full > 1) {
        expect(check, findsOneWidget);
        expect(icon, findsOneWidget);
      }
    }
    expect(full, 6);
    // The full cover stands still.
    double time() => (tester.widget<CustomPaint>(cover).painter! as CoverPainter).now.time;
    final still = time();
    await tester.pump(const Duration(milliseconds: 100));
    expect(time(), still);
    await frames(tester, 1.2);
    expect(cover, findsNothing);
    await tester.pumpAndSettle();
  });

  testWidgets('a quick synchronization still fills the whole cover', (tester) async {
    phone(tester);
    final sync = useSlowSync();
    await tester.pumpWidget(const MathsReader());
    await tester.pumpAndSettle();
    sync.end.complete(true);
    await (await pull(tester, 240)).up();
    await frames(tester, .5);
    expect(part(tester), inInclusiveRange(.2, .6));
    await frames(tester, 0.9);
    expect(part(tester), 1);
    await frames(tester, 1.5);
    expect(cover, findsNothing);
    await tester.pumpAndSettle();
  });

  testWidgets('after a problem the cover empties and never looks finished', (tester) async {
    phone(tester);
    final sync = useSlowSync();
    await tester.pumpWidget(const MathsReader());
    await tester.pumpAndSettle();
    await (await pull(tester, 240)).up();
    sync.progress = .4;
    await frames(tester, 1);
    final reached = part(tester);
    expect(reached, greaterThan(.4));
    sync.end.complete(false);
    var most = 0.0;
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      most = math.max(most, part(tester));
    }
    expect(most, lessThan(reached + .05));
    expect(part(tester), lessThan(reached));
    await frames(tester, 1.5);
    expect(cover, findsNothing);
    await tester.pumpAndSettle();
  });

  testWidgets('every cover can be drawn at any moment and in any size', (tester) async {
    addTearDown(tester.view.reset);
    tester.view.devicePixelRatio = 1;
    for (final size in const [Size(280, 20), Size(320, 150), Size(412, 200), Size(1200, 260)]) {
      tester.view.physicalSize = size;
      for (final one in PullCover.values) {
        for (final now in [for (final part in const [0.0, .05, .15, .4, .73, .95, 1.0]) for (final time in const [0.0, .8, 3.1]) CoverMoment(part, time: time)]) {
          await tester.pumpWidget(SizedBox.expand(child: CustomPaint(painter: CoverPainter(one, now, top: 32, hidden: 28))));
          expect(tester.takeException(), isNull, reason: '${one.name} $size');
        }
      }
    }
  });
}

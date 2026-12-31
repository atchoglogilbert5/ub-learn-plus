import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ub_content/ub_content.dart';
import 'package:ub_learn_plus/github_progress.dart';
import 'package:ub_learn_plus/github_ui.dart';
import 'package:ub_learn_plus/look.dart';
import 'package:ub_learn_plus/main.dart';
import 'package:ub_learn_plus/points.dart';
import 'package:ub_learn_plus/progress_store.dart';

void main() {
  // The widths are those of the phone only with its font.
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

  Future<ProgressStore> device() {
    SharedPreferences.setMockInitialValues({});
    ProgressStore.useMemory();
    return ProgressStore.open();
  }
  Json file(ProgressStore store) => jsonDecode(jsonEncode(progressSnapshot(store))) as Json;
  String show(Points value) => jsonEncode(pointsToJson(value));

  test('everything starts at 0 of 0, and no total is no error', () async {
    final store = await ProgressStore.open();
    expect(store.points.value, noPoints);
    expect((pointsToday(noPoints), pointsShare(noPoints)), (0, 0));
    expect(lastWeek(noPoints).map((day) => day.$2), everyElement(0));
    expect(file(store)['points'], {'points': 0, 'total': 0, 'days': <String, dynamic>{}, 'updatedAt': 0});
    expect(pointsShare((points: 5, total: 0, days: const {}, updated: 1)), 0);
    expect(pointsShare((points: 7, total: 5, days: const {}, updated: 1)), 1);
    expect([0, 999, 1500, 1234567].map(grouped), ['0', '999', '1,500', '1,234,567']);
  });

  test('points are saved and loaded, from the phone and from GitHub', () async {
    final store = await ProgressStore.open();
    var changes = 0;
    store.onChanged = () => changes++;
    await store.savePoints(points: 1500, total: 6000, days: {'2026-12-31': 50});
    expect(changes, 1);
    final saved = file(store);
    expect(saved['version'], 1);
    ProgressStore.useMemory();
    expect(show((await ProgressStore.open()).points.value), show(store.points.value));
    final other = await device();
    expect(other.points.value, noPoints);
    await mergeProgress(other, saved);
    expect(show(other.points.value), show(store.points.value));
    expect(jsonEncode(file(other)), jsonEncode(saved));
  });

  test('an old file without points still loads', () async {
    final store = await ProgressStore.open();
    await store.markStarted(bwl);
    final old = file(store)..remove('points');
    final other = await device();
    await mergeProgress(other, old);
    expect((other.started(bwl), other.points.value), (true, noPoints));
  });

  test('of two devices the newer one wins, and damaged points change nothing', () async {
    final phone = await device();
    await phone.savePoints(points: 10, total: 100, days: {'2026-12-31': 10});
    final older = file(phone);
    final tablet = await device();
    await mergeProgress(tablet, older);
    await tablet.savePoints(points: 4, total: 100, days: {'2026-12-31': 4});
    final newer = file(tablet);
    await mergeProgress(phone, newer);
    expect(phone.points.value.points, 4);
    await mergeProgress(phone, older);
    expect(phone.points.value.points, 4);
    for (final (key, value) in [('points', -1), ('total', 'x'), ('days', {'today': 3}), ('updatedAt', null)]) {
      final broken = jsonDecode(jsonEncode(newer)) as Json;
      broken['points'][key] = value;
      await expectLater(mergeProgress(phone, broken), throwsFormatException);
    }
    expect(phone.points.value.points, 4);
  });

  test('today begins again at 0 after midnight', () {
    const value = (points: 50, total: 100, days: {'2026-12-31': 50}, updated: 1);
    now = DateTime(2026, 12, 31, 23, 59);
    expect(pointsToday(value), 50);
    now = DateTime(2027, 1, 1);
    expect(pointsToday(value), 0);
    expect(lastWeek(value).map((day) => (dayKey(day.$1), day.$2)).toList().sublist(4), [('2026-12-30', 0), ('2026-12-31', 50), ('2027-01-01', 0)]);
  });

  Future<void> home(WidgetTester tester, {Size size = const Size(384, 832), double text = 1, Brightness brightness = Brightness.dark}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = text;
    tester.platformDispatcher.platformBrightnessTestValue = brightness;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(const MathsReader());
    await tester.pumpAndSettle();
  }
  PointsRing ring(WidgetTester tester) => tester.widgetList<CustomPaint>(find.descendant(
    of: find.byType(PointsCircle), matching: find.byType(CustomPaint))).map((paint) => paint.painter).whereType<PointsRing>().single;

  for (final brightness in Brightness.values) {
    testWidgets('header: empty, 1,500 of 6,000 and full, ${brightness.name}', (tester) async {
      await home(tester, brightness: brightness);
      final look = Look(tester.element(find.byType(HomeHeader)));
      expect(look.dark, brightness == Brightness.dark);
      for (final text in ['/ 0', 'points', '+0 today']) { expect(find.text(text), findsOneWidget); }
      expect((ring(tester).share, ring(tester).track), (0, look.line));
      final store = await ProgressStore.open();
      await store.savePoints(points: 1500, total: 6000, days: {'2026-12-31': 50});
      await tester.pumpAndSettle();
      for (final text in ['1,500', '/ 6,000', '+50 today']) { expect(find.text(text), findsOneWidget); }
      expect((ring(tester).share, ring(tester).color), (.25, look.accent));
      expect(TodayButton.label(store.points.value, look).style!.color, look.accent);
      expect(TodayButton.label(noPoints, look).style!.color, look.muted);
      final circle = tester.getRect(find.byType(PointsCircle)), button = tester.getRect(find.byType(TodayButton));
      expect(circle.size, const Size(72, 72));
      expect(circle.right, 384 - 16);
      expect(button.height, 36);
      expect(button.right, lessThan(circle.left));
      expect(button.center.dy, closeTo(circle.center.dy, 1));
      expect(tester.getCenter(find.byType(GithubButton)).dx, closeTo(circle.center.dx, 1));
      expect(tester.getBottomLeft(find.byType(GithubButton)).dy, lessThanOrEqualTo(circle.top));
      await store.savePoints(points: 6000, total: 6000, days: {'2026-12-31': 50});
      await tester.pumpAndSettle();
      expect((ring(tester).share, ring(tester).color), (1, look.done));
    });
  }

  for (final (size, text) in const [(Size(320, 568), 1.0), (Size(320, 568), 2.0), (Size(384, 832), 1.3), (Size(384, 832), 2.0)]) {
    testWidgets('header fits on ${size.width.round()} with text size $text', (tester) async {
      await (await ProgressStore.open()).savePoints(points: 123456, total: 600000, days: {'2026-12-31': 12500});
      await home(tester, size: size, text: text);
      expect(tester.takeException(), isNull);
      final circle = tester.getRect(find.byType(PointsCircle)), button = tester.getRect(find.byType(TodayButton));
      expect(circle.size, const Size(72, 72));
      expect(circle.right, size.width - 16);
      expect(button.overlaps(circle), isFalse);
      expect(button.left, greaterThanOrEqualTo(16));
      expect(button.right, lessThanOrEqualTo(size.width - 16));
      final greeting = tester.getRect(find.text('here is an overview\nof your courses.'));
      expect(button.overlaps(greeting), isFalse);
      expect(circle.left - greeting.right, greaterThanOrEqualTo(24));
      final number = tester.getRect(find.text('123,456'));
      expect(circle.deflate(5).contains(number.topLeft) && circle.deflate(5).contains(number.bottomRight), isTrue);
      await tester.tap(find.byType(TodayButton));
      await tester.pumpAndSettle();
      expect(find.byType(PointsPage), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('the page shows seven days and changes at midnight', (tester) async {
    await home(tester);
    await tester.tap(find.byType(TodayButton));
    await tester.pumpAndSettle();
    expect(find.text('0'), findsNWidgets(7));
    expect(tester.getSize(find.byKey(const ValueKey('day-2026-12-31'))).height, 3);
    await (await ProgressStore.open()).savePoints(points: 60, total: 100, days: {'2026-12-31': 40, '2026-12-30': 20, '2026-12-01': 9});
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byKey(const ValueKey('day-2026-12-31'))).height, 160);
    expect(tester.getSize(find.byKey(const ValueKey('day-2026-12-30'))).height, 80);
    now = DateTime(2027, 1, 1, 0, 0, 1);
    await tester.pump(const Duration(hours: 12, seconds: 2));
    expect(find.byKey(const ValueKey('day-2027-01-01')), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
  });
}

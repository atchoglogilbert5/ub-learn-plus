import 'dart:ui' show PointerDeviceKind;
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ub_content/ub_content.dart';
import 'package:ub_learn_plus/pace.dart';
import 'package:ub_learn_plus/pace_panel.dart';
import 'package:ub_learn_plus/performance.dart';
import 'package:ub_learn_plus/points.dart';
import 'package:ub_learn_plus/unclear.dart';
import 'package:ub_learn_plus/usage.dart';

Insight _makeInsight(
  List<(int minutes, double work)> recentHours, {
  int baselineDays = 6,
  double baselineWork = 8.0,
}) {
  final now = DateTime(2027, 1, 15, 16, 5);
  final usage = <String, Map<String, DayUse>>{};
  final work = <String, Map<String, Map<int, int>>>{};

  void put(DateTime dt, int minutes, double effort) {
    final day = dayKey(dt);
    final use = usage.putIfAbsent(
      day,
      () => {'a': (hours: <int, int>{}, courses: const <String, int>{})},
    );
    use['a']!.hours[dt.hour] = minutes * 60;
    work.putIfAbsent(day, () => {'a': <int, int>{}})['a']![dt.hour] =
        (effort * 100).round();
  }

  for (var ago = baselineDays; ago >= 1; ago--) {
    put(DateTime(2027, 1, 15 - ago, 10), 48, baselineWork);
  }
  for (var i = 0; i < recentHours.length; i++) {
    final offset = recentHours.length - i;
    final (m, w) = recentHours[i];
    put(DateTime(2027, 1, 15, 16 - offset), m, w);
  }
  put(DateTime(2027, 1, 15, 16), 2, 0);
  return Insight.from(
    (since: 1, work: work, answers: const {}, doing: const {}),
    usage,
    const [],
    now,
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    PaceController.resetInstance();
  });

  test(
    'deadlines scale across pace levels and reward harder/worked content more time',
    () {
      final script = scripts['mathematik_1']!;
      final lesson = script.sheets.first.lessons.first;
      final conceptId = lesson.concepts.first.id;
      final worked = workedId(lesson);

      final relaxed = conceptDeadline(script, conceptId, const StudyPace(63));
      final normal = conceptDeadline(script, conceptId, StudyPace.normal);
      final intensive = conceptDeadline(
        script,
        conceptId,
        const StudyPace(167),
      );
      expect(relaxed > normal, isTrue);
      expect(normal > intensive, isTrue);

      final workedDiff = conceptDifficulty(script, worked);
      expect(workedDiff, greaterThanOrEqualTo(1.25));
    },
  );

  test(
    'suggested pace increase requires sustained fast performance and stays voluntary',
    () {
      final insight = _makeInsight([(48, 11.0), (48, 11.5), (48, 12.0)]);
      final result = evaluatePace(
        const PaceState(selected: StudyPace.normal),
        insight,
      );
      expect(result.evaluation.ready, isTrue);
      expect(result.state.selected, StudyPace.normal); // Never auto-increases.
      expect(result.state.suggestedIncrease, const StudyPace(110));
    },
  );

  test(
    'forced pace reduction downgrades, locks faster levels, and unlocks after reliable streak',
    () {
      final slowInsight = _makeInsight([(48, 4.0), (48, 4.2), (48, 4.5)]);
      final reduced = evaluatePace(
        const PaceState(selected: StudyPace.normal),
        slowInsight,
      );
      expect(reduced.state.selected, const StudyPace(80));
      expect(reduced.state.unlockedMax, const StudyPace(80));
      expect(reduced.state.isLocked(StudyPace.normal), isTrue);
      expect(reduced.state.isLocked(const StudyPace(110)), isTrue);
      expect(reduced.state.forcedNotice, isNotNull);
      expect(reduced.state.forcedNotice!.from, StudyPace.normal);
      expect(reduced.state.forcedNotice!.to, const StudyPace(80));

      // Selecting a locked pace via controller is refused.
      final controller = PaceController.fresh();
      controller.setStateForTest(reduced.state);
      expect(controller.selectPace(StudyPace.normal), isFalse);
      expect(controller.selected, const StudyPace(80));

      // 4 reliable hours above 95% of Slow target restore manual adjustment.
      final afterLockHour = reduced.state.copyWith(
        lastEvaluatedHour: '2027-01-15T11',
      );
      final reliableInsight = _makeInsight([
        (48, 7.2),
        (48, 7.2),
        (48, 7.2),
        (48, 7.2),
      ]);
      final unlocked = evaluatePace(afterLockHour, reliableInsight);
      expect(unlocked.state.unlockedMax, StudyPace.maximum);
      expect(unlocked.state.isLocked(StudyPace.normal), isFalse);
      expect(unlocked.state.isLocked(const StudyPace(110)), isFalse);
    },
  );

  test(
    'live rate uses active time without counting the partial hour toward a reduction',
    () {
      final insight = _makeInsight([(48, 4.0), (48, 4.0)]);
      final result = evaluatePace(const PaceState(), insight);
      expect(result.evaluation.actualRate, 0);
      expect(result.state.slowStreak, 2);
      expect(
        evaluatePace(result.state, insight).state.selected,
        StudyPace.normal,
      );
    },
  );

  test(
    'insufficient V3 history stays calibrating and never forces reduction',
    () {
      final sparse = _makeInsight([
        (48, 1.0),
        (48, 1.0),
        (48, 1.0),
      ], baselineDays: 1);
      final result = evaluatePace(
        const PaceState(selected: StudyPace.normal),
        sparse,
      );
      expect(result.evaluation.ready, isFalse);
      expect(result.state.selected, StudyPace.normal);
      expect(result.state.forcedNotice, isNull);
      expect(result.state.suggestedIncrease, isNull);
    },
  );

  test('formatDeadline and formatCountdown produce compact tabular text', () {
    expect(formatDeadline(const Duration(minutes: 4)), '4m');
    expect(formatDeadline(const Duration(minutes: 4, seconds: 30)), '4m30');
    expect(formatDeadline(const Duration(hours: 1, minutes: 5)), '1h 5m');
    expect(formatCountdown(272), '04:32');
    expect(formatCountdown(-18), '-00:18');
  });

  testWidgets(
    'pace steps, precise adjustment, accelerating hold, release and cap',
    (tester) async {
      final p = PaceController.fresh();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: PaceControlBar(controller: p)),
        ),
      );
      final plus = find.byKey(const ValueKey('pace-plus'));
      await tester.tap(plus);
      await tester.pump();
      expect(p.selected.rate, 11);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.tap(plus);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pump();
      expect(p.selected.rate, 11.1);
      final press = await tester.startGesture(
        tester.getCenter(plus),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump(const Duration(milliseconds: 1500));
      expect(p.selected.rate, greaterThan(20));
      await press.up();
      final released = p.selected;
      await tester.pump(const Duration(seconds: 1));
      expect(p.selected, released);
      p.setStateForTest(
        const PaceState(selected: StudyPace(256), unlockedMax: StudyPace(260)),
      );
      await tester.pump();
      await tester.tap(plus);
      await tester.pump();
      expect(p.selected.rate, 26);
      await tester.tap(plus);
      expect(p.selected.rate, 26);
    },
  );

  testWidgets('inactivity overlay requires explicit Resume studying click', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    UseCounter.pausedForInactivity.value = true;
    addTearDown(() {
      UseCounter.pausedForInactivity.value = false;
      debugDefaultTargetPlatformOverride = null;
    });
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(),
        home: const Scaffold(
          body: Stack(
            children: [
              Center(child: Text('Reader')),
              InactivityPauseOverlay(),
            ],
          ),
        ),
      ),
    );
    expect(
      find.text('Study session paused — Inactivity detected.'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('inactivity-resume')), findsOneWidget);
    // Tapping outside the dialog button must not dismiss the overlay.
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(
      find.text('Study session paused — Inactivity detected.'),
      findsOneWidget,
    );
  });
}

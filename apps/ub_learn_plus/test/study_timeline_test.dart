import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ub_content/ub_content.dart';
import 'package:ub_learn_plus/pace.dart';
import 'package:ub_learn_plus/progress.dart';
import 'package:ub_learn_plus/progress_store.dart';
import 'package:ub_learn_plus/status.dart';
import 'package:ub_learn_plus/study_timeline.dart';

void main() {
  test('today uses time and future deadlines use calendar dates', () {
    final now = DateTime(2027, 1, 1, 23);
    expect(timelineLabel(now, now), '23:00');
    expect(timelineLabel(now.add(const Duration(hours: 1)), now), '02 Jan');
    expect(timelineLabel(DateTime(2028, 1, 1), now), '01 Jan');
  });
  test('pace migration preserves caps and tenths round trip without drift', () {
    final old = PaceState.fromJson({'selected': 'slow', 'unlockedMax': 'slow'});
    expect(old.selected.rate, 8);
    expect(old.isLocked(old.selected.faster!), isTrue);
    const state = PaceState(selected: StudyPace(167));
    expect(PaceState.fromJson(state.toJson()).selected.rate, 16.7);
    expect(state.selected.slower!.faster, state.selected);
  });
  test(
    'active workload excludes previews, sums courses and shifts with pace and study time',
    () async {
      SharedPreferences.setMockInitialValues({});
      ProgressStore.useMemory();
      final store = await ProgressStore.open();
      final script = scripts['mathematik_1']!;
      final c = script.course,
          other = courses.firstWhere((e) => e.hasContent && e.id != c.id);
      final groups = {c: CourseStatus.active, other: CourseStatus.ready};
      const state = PaceState();
      final plan = StudyTimeline(store, state, groups);
      final key = '${c.id}/${conceptsOf(script).first}';
      final first = plan.slots[key]!;
      expect(first.start, 0);
      expect(plan.slots['course:${other.id}']!.start, plan.activeSeconds);
      expect(plan.slots['course:${c.id}']!.end, plan.activeSeconds);
      expect(
        StudyTimeline(store, state, {
          c: CourseStatus.active,
          other: CourseStatus.active,
        }).activeSeconds,
        greaterThan(plan.activeSeconds),
      );
      expect(
        StudyTimeline(
          store,
          const PaceState(selected: StudyPace(101)),
          groups,
        ).activeSeconds,
        lessThan(plan.activeSeconds),
      );
      final later = state.copyWith(elapsedSeconds: {key: 30});
      expect(plan.ticks(later), 30);
      expect(first.fraction(30), greaterThan(0));
      expect(
        StudyTimeline(store, later, groups).activeSeconds,
        plan.activeSeconds - 30,
      );
    },
  );
}

import 'dart:math' as math;
import 'package:ub_content/ub_content.dart';
import 'pace.dart';
import 'progress.dart';
import 'progress_store.dart';
import 'status.dart';
import 'unclear.dart';

String clockLabel(DateTime time) =>
    '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
String dayLabel(DateTime d) =>
    "${d.day.toString().padLeft(2, '0')} ${const ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'][d.month - 1]}";
String timelineLabel(DateTime date, DateTime now) =>
    date.year == now.year && date.month == now.month && date.day == now.day
    ? clockLabel(date)
    : dayLabel(date);

class StudySlot {
  final int start, end;
  const StudySlot(this.start, this.end);
  bool contains(int second) => start <= second && second < end;
  double fraction(int second) =>
      ((second - start) / math.max(1, end - start)).clamp(0, 1).toDouble();
}

/// A plan is anchored in active study seconds. The wall-clock origin advances
/// during pauses, without consuming any of the planned work.
class StudyTimeline {
  final slots = <String, StudySlot>{};
  final int initialTicks;
  int activeSeconds = 0, fullSeconds = 0, _offset = 0;
  bool hasActive = false;
  int ticks(PaceState state) => math.max(0, elapsed(state) - initialTicks);
  static int elapsed(PaceState state) =>
      state.elapsedSeconds.values.fold(0, (a, b) => a + b);

  StudyTimeline(
    ProgressStore store,
    PaceState state,
    Map<Course, CourseStatus> statuses,
  ) : initialTicks = elapsed(state) {
    for (final status in [CourseStatus.active, CourseStatus.ready]) {
      for (final entry in statuses.entries.where((e) => e.value == status)) {
        final course = entry.key;
        final script = scripts[course.id];
        if (script == null) continue;
        final active = status == CourseStatus.active;
        if (active) hasActive = true;
        final marks = marksOf(store.unclear(course));
        final lecture = conceptsOf(script).isEmpty;
        final lessons = script.sheets.expand((s) => s.lessons).length;
        final read = lecture ? savedProgress(store, course) * lessons : 0.0;
        var index = 0;
        final first = _offset;
        void add(String key, int budget, int remaining) {
          if (active) fullSeconds += budget;
          final start = _offset;
          _offset += remaining;
          slots[key] = StudySlot(start, _offset);
        }

        void test(int? section, String key) {
          final time = TestRules.of(script, section).time.inSeconds;
          add(key, time, testPassed(store, course, section) ? 0 : time);
        }

        for (final (i, sheet) in script.sheets.indexed) {
          final sheetStart = _offset;
          for (final lesson in sheet.lessons) {
            final lessonStart = _offset;
            final ids = lecture
                ? [titleId(lesson)]
                : conceptsOfLesson(script, lesson);
            for (final id in ids) {
              final key = '${course.id}/$id';
              final budget = conceptDeadline(
                script,
                id,
                state.selected,
              ).inSeconds;
              final done = lecture
                  ? read >= index + 1
                  : clarityOf(marks[id]) == Clarity.clear;
              final spent = state.elapsedSeconds[key] ?? 0;
              final credit = lecture
                  ? math.max(
                      spent,
                      (budget * (read - index).clamp(0, 1)).round(),
                    )
                  : spent;
              add(key, budget, done ? 0 : math.max(0, budget - credit));
            }
            index++;
            slots['lesson:${course.id}:${lesson.number}'] = StudySlot(
              lessonStart,
              _offset,
            );
          }
          test(script.numberOf(i), 'test:${course.id}:$i');
          slots['sheet:${course.id}:$i'] = StudySlot(sheetStart, _offset);
        }
        test(null, 'final:${course.id}');
        slots['course:${course.id}'] = StudySlot(first, _offset);
      }
      if (status == CourseStatus.active) activeSeconds = _offset;
    }
  }
}

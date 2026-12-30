import 'package:ub_content/ub_content.dart';
import 'progress.dart';
import 'progress_store.dart';

/// The four statuses of a course. They are the groups of the home page, in this order.
enum CourseStatus {
  /// "Start reading" was pressed on the reading page.
  active('Active'),
  /// Has content, but "Start reading" was never pressed.
  ready('Can do'),
  /// Listed, but without content yet.
  notReady('Coming soon'),
  /// Read, and all tests passed.
  completed('Completed');

  final String label;
  const CourseStatus(this.label);
}

CourseStatus statusOf(Course course, ProgressStore store) {
  if (!course.hasContent) return CourseStatus.notReady;
  final steps = CourseSteps(store, scripts[course.id]!);
  if (steps.completed) return CourseStatus.completed;
  // Nothing but the button makes a course active, not even a finished reading.
  return store.started(course) ? CourseStatus.active : CourseStatus.ready;
}

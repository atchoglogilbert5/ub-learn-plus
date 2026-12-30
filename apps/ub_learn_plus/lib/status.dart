import 'package:ub_content/ub_content.dart';
import 'progress.dart';
import 'progress_store.dart';

/// The four statuses of a course. They are the groups of the home page, in this order.
enum CourseStatus {
  /// "Start reading" was pressed on the reading page.
  active('Active'),
  /// Has content, but "Start reading" was never pressed.
  ready('Available'),
  /// Started, read to the end, and all tests passed.
  completed('Completed'),
  /// Listed, but without content yet.
  notReady('Upcoming');

  final String label;
  const CourseStatus(this.label);
}

CourseStatus statusOf(Course course, ProgressStore store) {
  if (!course.hasContent) return CourseStatus.notReady;
  // Only the button starts a course, not a finished reading or a passed test.
  if (!store.started(course)) return CourseStatus.ready;
  return CourseSteps(store, scripts[course.id]!).completed ? CourseStatus.completed : CourseStatus.active;
}

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ub_content/ub_content.dart';
import 'home.dart' show completedBefore;
import 'reader.dart';

/// The four statuses of a course, shown on its reading page.
enum CourseStatus {
  /// Active: "Start reading" was pressed on the reading page.
  active('Immersed'),
  /// Can start: has content, but "Start reading" was never pressed.
  ready('Beckoning'),
  completed('Accomplished'),
  /// Not yet ready: listed, but without content.
  notReady('Forthcoming');

  final String label;
  const CourseStatus(this.label);
}

/// The status in the corner opposite the back button.
class StatusLabel extends StatelessWidget {
  final CourseStatus status;
  const StatusLabel(this.status, {super.key});
  @override
  Widget build(BuildContext context) => Positioned(
    right: 16,
    child: Text(status.label, style: TextStyle(fontSize: 13,
      color: Theme.of(context).brightness == Brightness.dark ? const Color(0xffa3adb8) : const Color(0xff5b6875))),
  );
}

// Set only by the "Start reading" button. A saved position alone starts nothing.
String startedKeyFor(Course course) => 'course.started.${course.id}';

double savedProgress(SharedPreferences prefs, Course course) =>
  (prefs.getDouble(progressKeyFor(course)) ?? 0).clamp(0.0, 1.0).toDouble();

CourseStatus statusOf(Course course, SharedPreferences prefs) {
  if (!course.hasContent) return CourseStatus.notReady;
  // The position also covers readers who reached the end before completion was stored.
  if (completedBefore.contains(course.id) || prefs.getBool(completedKeyFor(course)) == true ||
      savedProgress(prefs, course) >= 0.999999) { return CourseStatus.completed; }
  return prefs.getBool(startedKeyFor(course)) == true ? CourseStatus.active : CourseStatus.ready;
}

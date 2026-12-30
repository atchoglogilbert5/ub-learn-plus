import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ub_content/ub_content.dart';
import 'reader.dart';

// Finished before the app stored completion, so a reinstall cannot lose it.
const completedBefore = {'mathematik_1'};

/// The four statuses of a course, in the order of the home page.
enum CourseStatus {
  /// The reader pressed "Start reading" on the reading page.
  active('Immersed', 'Courses you have begun and are reading now.',
    Icons.auto_stories, Color(0xff38bdf8), Color(0xff0369a1)),
  /// Has content, but "Start reading" was never pressed.
  ready('Beckoning', 'Courses that are ready for you to begin.',
    Icons.play_circle_outline, Color(0xfffbbf24), Color(0xff9a5b00)),
  completed('Accomplished', 'Courses you have read to the end.',
    Icons.check_circle, Color(0xff4ade80), Color(0xff15803d)),
  /// Listed, but without content.
  notReady('Forthcoming', 'Courses that are still being prepared.',
    Icons.hourglass_empty, Color(0xffb4a7d6), Color(0xff6b5b95));

  final String label, meaning;
  final IconData icon;
  final Color onDark, onLight;
  const CourseStatus(this.label, this.meaning, this.icon, this.onDark, this.onLight);
  Color color(bool dark) => dark ? onDark : onLight;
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

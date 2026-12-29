import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:ub_content/ub_content.dart';

// Verdicts per question id: 'got' when the learner knows it, 'review' when not yet.
const gotVerdict = 'got';
const reviewVerdict = 'review';

String _key(Course course) => 'quiz.answers.${course.id}.v1';

Future<Map<String, String>> loadAnswers(Course course) async {
  final prefs = await SharedPreferences.getInstance();
  final raw = prefs.getString(_key(course));
  if (raw == null) return {};
  final decoded = jsonDecode(raw) as Map<String, dynamic>;
  return {for (final entry in decoded.entries) entry.key: entry.value as String};
}

Future<void> saveAnswers(Course course, Map<String, String> answers) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(_key(course), jsonEncode(answers));
}

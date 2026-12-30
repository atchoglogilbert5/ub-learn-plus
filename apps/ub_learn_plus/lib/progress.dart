import 'dart:convert';
import 'dart:math' as math;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ub_content/ub_content.dart';
import 'reader.dart';

// Read before the app stored completion, so a reinstall cannot lose it.
const readBefore = {'mathematik_1'};

double savedProgress(SharedPreferences prefs, Course course) =>
  (prefs.getDouble(progressKeyFor(course)) ?? 0).clamp(0.0, 1.0).toDouble();

// The position also covers readers who reached the end before that was stored.
bool readingDone(SharedPreferences prefs, Course course) => readBefore.contains(course.id) ||
  prefs.getBool(completedKeyFor(course)) == true || savedProgress(prefs, course) >= 0.999999;

/// Rules of the tests: one for each sheet, and a final test on everything.
class TestRules {
  final int count, pass;
  final Duration? time;
  const TestRules(this.count, this.pass, [this.time]);
  static const sheet = TestRules(8, 6), last = TestRules(20, 14, Duration(minutes: 30));
  static TestRules of(int? section) => section == null ? last : sheet;
  String get passText => '$pass of $count (${pass * 100 ~/ count}%)';
}

// The best number of correct answers. The section is the number of a sheet, unit
// or lecture, and null for the final test.
String bestKeyFor(Course course, int? section) => 'test.best.${course.id}.${section ?? 'final'}';
int? bestScore(SharedPreferences prefs, Course course, int? section) => prefs.getInt(bestKeyFor(course, section));
bool testPassed(SharedPreferences prefs, Course course, int? section) =>
  (bestScore(prefs, course, section) ?? 0) >= TestRules.of(section).pass;
Future<void> storeScore(SharedPreferences prefs, Course course, int? section, int score) async {
  if (score > (bestScore(prefs, course, section) ?? -1)) await prefs.setInt(bestKeyFor(course, section), score);
}

/// The three steps of a course: reading, the tests of all sheets, the final test.
class CourseSteps {
  final bool reading, finalTest;
  final int passed, sections;
  CourseSteps(SharedPreferences prefs, Script script) :
    reading = readingDone(prefs, script.course),
    finalTest = testPassed(prefs, script.course, null),
    passed = [for (var i = 0; i < script.sheets.length; i++) script.numberOf(i)]
      .where((n) => testPassed(prefs, script.course, n)).length,
    sections = script.sheets.length;
  bool get tests => passed == sections;
  int get done => [reading, tests, finalTest].where((step) => step).length;
  bool get completed => done == 3;
}

/// What one sheet of a course is called in the English texts around the tests.
String sectionNoun(Course course) => switch (course.id) { 'bwl' => 'unit', 'vwl' => 'lecture', _ => 'sheet' };
String capitalized(String text) => text[0].toUpperCase() + text.substring(1);

/// One question of a running test, with its options in the order shown.
class TestItem {
  final Question question;
  final List<String> options;
  String? answer;
  TestItem(this.question, this.options, [this.answer]);
  TestItem.shuffled(this.question, math.Random random) : options = [...question.options]..shuffle(random);
  bool get answered => answer?.trim().isNotEmpty ?? false;
  bool get correct => question.accepts(answer);
}

/// Draws the questions of a test. A final test covers all sections as evenly as possible.
List<TestItem> drawTest(Script script, int? section, [math.Random? source]) {
  final random = source ?? math.Random();
  final all = questions[script.course.id]!;
  final count = TestRules.of(section).count;
  if (section != null) {
    final pool = all.where((q) => q.section == section).toList()..shuffle(random);
    return [for (final q in pool.take(count)) TestItem.shuffled(q, random)];
  }
  final pools = [
    for (var i = 0; i < script.sheets.length; i++)
      all.where((q) => q.section == script.numberOf(i)).toList()..shuffle(random),
  ];
  final order = [for (var i = 0; i < pools.length; i++) i]..shuffle(random);
  final drawn = List.filled(pools.length, 0);
  for (var i = 0; i < count; i++) { drawn[order[i % order.length]]++; }
  return [for (final (i, pool) in pools.indexed) for (final q in pool.take(drawn[i])) TestItem.shuffled(q, random)];
}

/// A running final test. It is stored after every answer, so it survives when
/// Android closes the app in the background; the clock keeps running.
class RunningFinal {
  final DateTime end;
  final List<TestItem> items;
  const RunningFinal(this.end, this.items);
  static String keyFor(Course course) => 'test.running.${course.id}';

  static RunningFinal start(SharedPreferences prefs, Script script) {
    final run = RunningFinal(DateTime.now().add(TestRules.last.time!), drawTest(script, null));
    run.store(prefs, script.course);
    return run;
  }
  static RunningFinal? load(SharedPreferences prefs, Course course) {
    final stored = prefs.getString(keyFor(course));
    if (stored == null) return null;
    try {
      final data = jsonDecode(stored) as Map<String, dynamic>;
      // Questions are found again by their text, so an app update can change others.
      final byText = {for (final q in questions[course.id]!) '${q.text}\n${q.code ?? ''}': q};
      return RunningFinal(DateTime.fromMillisecondsSinceEpoch(data['end'] as int), [
        for (final item in (data['items'] as List).cast<Map<String, dynamic>>())
          TestItem(byText[item['q']]!, (item['o'] as List).cast<String>(), item['a'] as String?),
      ]);
    } catch (_) { return null; }
  }
  Future<void> store(SharedPreferences prefs, Course course) => prefs.setString(keyFor(course), jsonEncode({
    'end': end.millisecondsSinceEpoch,
    'items': [
      for (final item in items)
        {'q': '${item.question.text}\n${item.question.code ?? ''}', 'o': item.options, 'a': ?item.answer},
    ],
  }));
  static Future<void> clear(SharedPreferences prefs, Course course) => prefs.remove(keyFor(course));
  Duration get left => end.difference(DateTime.now());
}

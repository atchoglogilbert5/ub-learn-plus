import 'dart:convert';
import 'dart:math' as math;
import 'package:ub_content/ub_content.dart';
import 'progress_store.dart';

// Read before the app stored completion, so a reinstall cannot lose it.
const readBefore = {'mathematik_1'};

double savedProgress(ProgressStore store, Course course) =>
  (store.position(course) ?? 0).clamp(0.0, 1.0).toDouble();

// The position also covers readers who reached the end before that was stored.
bool readingDone(ProgressStore store, Course course) => readBefore.contains(course.id) ||
  store.read(course) || savedProgress(store, course) >= 0.999999;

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
int? bestScore(ProgressStore store, Course course, int? section) => store.best(course, section);
bool testPassed(ProgressStore store, Course course, int? section) =>
  (bestScore(store, course, section) ?? 0) >= TestRules.of(section).pass;
Future<void> storeScore(ProgressStore store, Course course, int? section, int score) async {
  if (score > (bestScore(store, course, section) ?? -1)) await store.saveBest(course, section, score);
}

/// The three things that complete a course: reading, the tests of all sheets, the final test.
class CourseSteps {
  final bool reading, finalTest;
  /// Whether the test of each section is passed, by the number of the section.
  final Map<int, bool> sectionTests;
  CourseSteps(ProgressStore store, Script script) :
    reading = readingDone(store, script.course),
    finalTest = testPassed(store, script.course, null),
    sectionTests = {for (var i = 0; i < script.sheets.length; i++)
      script.numberOf(i): testPassed(store, script.course, script.numberOf(i))};
  int get passed => sectionTests.values.where((passed) => passed).length;
  int get sections => sectionTests.length;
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

/// Draws the questions of a test. A sheet test has a task like each Aufgabe of the
/// sheet, if there are such questions, and always at least one general question.
/// A final test covers all sections as evenly as possible.
List<TestItem> drawTest(Script script, int? section, [math.Random? source]) {
  final random = source ?? math.Random();
  final all = questions[script.course.id]!;
  final count = TestRules.of(section).count;
  if (section != null) {
    final pool = all.where((q) => q.section == section).toList()..shuffle(random);
    final tasks = {for (final q in pool) if (q.likeSheet) q.lesson: q}.values.toList()..shuffle(random);
    final drawn = tasks.take(count - 1).toList();
    drawn.addAll(pool.where((q) => !q.likeSheet).take(count - drawn.length));
    return [for (final q in drawn..shuffle(random)) TestItem.shuffled(q, random)];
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

/// A running test. It is stored after every step, so it survives leaving the
/// page and the app; the clock of the final test keeps running.
class RunningTest {
  final int? section;
  // Null without a time limit.
  final DateTime? end;
  final List<TestItem> items;
  int at;
  // Whether the solution of the current question is shown, in a sheet test.
  bool checked;
  RunningTest(this.section, this.end, this.items, {this.at = 0, this.checked = false});
  static String _id(Question q) => '${q.text}\n${q.code ?? ''}';

  static RunningTest start(ProgressStore store, Script script, int? section) {
    final time = TestRules.of(section).time;
    final run = RunningTest(section, time == null ? null : DateTime.now().add(time), drawTest(script, section));
    run.save(store, script.course);
    return run;
  }
  static RunningTest? load(ProgressStore store, Course course, int? section) {
    final stored = store.running(course, section);
    if (stored == null) return null;
    try {
      final data = jsonDecode(stored) as Map<String, dynamic>;
      // Questions are found again by their text, so an app update can change others.
      final byText = {for (final q in questions[course.id]!) _id(q): q};
      final end = data['end'] as int?;
      final items = [
        for (final item in (data['items'] as List).cast<Map<String, dynamic>>())
          TestItem(byText[item['q']]!, (item['o'] as List).cast<String>(), item['a'] as String?),
      ];
      return RunningTest(section, end == null ? null : DateTime.fromMillisecondsSinceEpoch(end), items,
        at: (data['at'] as int).clamp(0, items.length - 1), checked: data['checked'] as bool);
    } catch (_) { return null; }
  }
  Future<void> save(ProgressStore store, Course course) => store.saveRunning(course, section, jsonEncode({
    'end': end?.millisecondsSinceEpoch, 'at': at, 'checked': checked,
    'items': [for (final item in items) {'q': _id(item.question), 'o': item.options, 'a': ?item.answer}],
  }));
  /// Ends the test and keeps the best score.
  Future<void> finish(ProgressStore store, Course course) async {
    await storeScore(store, course, section, items.where((item) => item.correct).length);
    await store.saveRunning(course, section, null);
  }
  Duration? get left => end?.difference(DateTime.now());
  bool get late => left != null && left! <= Duration.zero;
}

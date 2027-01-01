import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:ub_content/ub_content.dart';
import 'effort.dart';
import 'progress_store.dart';
import 'unclear.dart';

/// The titles and worked examples that are checked in an exercise course, by the id of their mark. All of them together are 100 percent.
/// A lecture has none: there the place in the text counts.
final _concepts = <String, List<String>>{};
List<String> conceptsOf(Script script) => _concepts[script.course.id] ??= script.theoryParts.isEmpty ? const [] : [
  for (final sheet in script.sheets) ..._titlesIn(sheet),
];
Iterable<String> _titlesIn(ScriptSheet sheet) => sheet.lessons.expand(_titlesOf);
// A title with other titles below it is not checked, only those are.
Iterable<String> _titlesOf(Lesson lesson) => [for (final title in lesson.concepts) title.id, if (lesson.worked != null) workedId(lesson)];
Iterable<String> conceptsOfLesson(Script script, Lesson lesson) => conceptsOf(script).isEmpty ? const [] : _titlesOf(lesson);
/// The titles and worked examples of one sheet. All of them must be clear before its test can start. A lecture has none.
List<String> conceptsIn(Script script, int section) => conceptsOf(script).isEmpty ? const [] : [
  for (final (i, sheet) in script.sheets.indexed) if (script.numberOf(i) == section) ..._titlesIn(sheet),
];
/// How many of them are clear.
int clearConcepts(Script script, Map<String, Marks> marks) => conceptsOf(script).where((id) => clarityOf(marks[id]) == Clarity.clear).length;

/// How much of a course is read, from 0 to 1. A concept or worked example is read as soon as it is marked, clear or not clear.
double courseShare(ProgressStore store, Script script) => conceptsOf(script).isEmpty ? savedProgress(store, script.course)
  : reachOf(script, marksOf(store.unclear(script.course))).done;

/// The concepts and worked examples of an exercise course, for the circle of the reading page. [done] is the number in the
/// middle: the share of the marked ones, green or red. [share] goes up to the furthest one that is marked, and [pieces] are the marked
/// ones, good (clear) or not (not clear), as parts of the whole. Tests do not count here.
typedef Reach = ({double share, double done, List<ReachPiece> pieces});
typedef ReachPiece = ({double from, double to, bool good});
Reach reachOf(Script script, Map<String, Marks> marks) {
  final steps = <bool?>[for (final id in conceptsOf(script)) switch (clarityOf(marks[id])) { Clarity.clear => true, Clarity.unclear => false, Clarity.open => null }];
  final pieces = <ReachPiece>[];
  for (var i = 0, from = 0; i < steps.length; i++) {
    if (i + 1 < steps.length && steps[i + 1] == steps[i]) continue;
    if (steps[i] case final good?) pieces.add((from: from / steps.length, to: (i + 1) / steps.length, good: good));
    from = i + 1;
  }
  return (share: pieces.lastOrNull?.to ?? 0, done: steps.nonNulls.length / steps.length, pieces: pieces);
}

/// How many tests of the sheets, units or lectures are passed.
int testsPassed(ProgressStore store, Script script) =>
  [for (var i = 0; i < script.sheets.length; i++) if (testPassed(store, script.course, script.numberOf(i))) i].length;

double savedProgress(ProgressStore store, Course course) =>
  (store.position(course) ?? 0).clamp(0.0, 1.0).toDouble();

// The position also covers readers who reached the end before that was stored.
bool readingDone(ProgressStore store, Script script) =>
  conceptsOf(script).isEmpty && store.read(script.course) || courseShare(store, script) >= 0.999999;

/// How many questions a test has, how many must be right, and the time for them.
class TestRules {
  final int count, pass;
  final Duration time;
  const TestRules._(this.count, this.pass, this.time);
  /// 75 % of a section test and 70 % of the final test must be right. A task like one
  /// on the sheet has 45 seconds, every other question 30. A program has its own minutes,
  /// and [finalProgram] in the final test, so that every draw has the same time.
  static const finalProgram = Duration(minutes: 8);
  factory TestRules.forQuestions(Iterable<Question> all, int? section) {
    final seconds = all.fold(0, (sum, q) => sum + (q.program != null ? section == null ? finalProgram.inSeconds : q.program!.minutes * 60 : q.likeSheet ? 45 : 30));
    return TestRules._(all.length, passOf(all.length, section), Duration(minutes: (seconds / 60).ceil()));
  }
  static int passOf(int count, int? section) => (count * (section == null ? 70 : 75) / 100).ceil();
  // Every draw of a test has the same number of questions of each kind.
  static final _known = <(String, int?), TestRules>{};
  static TestRules of(Script script, int? section) => _known[(script.course.id, section)] ??=
    TestRules.forQuestions([for (final item in drawTest(script, section, math.Random(1))) item.question], section);
}

// The best result is stored as if every section test had 8 questions and the final
// test 20, as in the first version, so that results on all devices stay comparable.
const storedSection = 8, storedFinal = 20;
int _storedScore(int? section, int correct, int count) => correct * (section == null ? storedFinal : storedSection) ~/ count;
// The section is the number of a sheet, unit or lecture, and null for the final test.
int? bestScore(ProgressStore store, Course course, int? section) => store.best(course, section);
bool testPassed(ProgressStore store, Course course, int? section) =>
  (bestScore(store, course, section) ?? 0) >= (section == null ? 14 : 6);
Future<void> storeScore(ProgressStore store, Course course, int? section, int score) async {
  if (score > (bestScore(store, course, section) ?? -1)) await store.saveBest(course, section, score);
}

/// The three things that complete a course: reading, the tests of all sheets, the final test.
class CourseSteps {
  final bool reading, finalTest;
  /// Whether the test of each section is passed, by the number of the section.
  final Map<int, bool> sectionTests;
  /// How far each test is, from 0 to 1: the answered part while it is running, or else its best result.
  final Map<int, double> shares;
  /// The test that was worked on last and is not handed in yet. The section is null for the final test.
  final ({int? section, int answered, int count})? running;
  CourseSteps(ProgressStore store, Script script) : this._(store, script, _runningTests(store, script));
  CourseSteps._(ProgressStore store, Script script, Map<int?, ({int answered, int count})> open) :
    reading = readingDone(store, script),
    finalTest = testPassed(store, script.course, null),
    sectionTests = {for (var i = 0; i < script.sheets.length; i++)
      script.numberOf(i): testPassed(store, script.course, script.numberOf(i))},
    shares = {for (var i = 0; i < script.sheets.length; i++) script.numberOf(i): switch (open[script.numberOf(i)]) {
      (:final answered, :final count) => answered / count,
      null => (bestScore(store, script.course, script.numberOf(i)) ?? 0) / storedSection,
    }},
    running = open.isEmpty ? null : (section: open.keys.first, answered: open.values.first.answered, count: open.values.first.count);
  // The last one comes first.
  static Map<int?, ({int answered, int count})> _runningTests(ProgressStore store, Script script) {
    final course = script.course;
    final sections = [null, for (var i = 0; i < script.sheets.length; i++) script.numberOf(i)].where((one) => store.running(course, one) != null).toList()
      ..sort((a, b) => store.runningUpdated(course, b) - store.runningUpdated(course, a));
    return {for (final section in sections)
      if (RunningTest.load(store, course, section) case final run?)
        section: (answered: run.items.where((item) => item.answered).length, count: run.items.length)};
  }
  int get passed => sectionTests.values.where((passed) => passed).length;
  int get sections => sectionTests.length;
  bool get tests => passed == sections;
  int get done => [reading, tests, finalTest].where((step) => step).length;
  bool get completed => done == 3;
}

/// What one sheet of a course is called in the English texts around the tests.
String sectionNoun(Course course) => switch (course.id) { 'bwl' => 'unit', 'vwl' => 'lecture', _ => 'sheet' };
String capitalized(String text) => text[0].toUpperCase() + text.substring(1);

/// Names the task on the paper sheet: 'Aufgabe 2 (3)', or 'Aufgabe 3, part 4'
/// where the sheet writes the part as a number with a dot.
String taskText(String label, List<String> parts) {
  if (parts.isEmpty) return label;
  final names = parts.map((part) => part.replaceAll('.', '')).join(' and ');
  return parts.first.startsWith(RegExp(r'\d')) ? '$label, part $names' : '$label $names';
}

/// One question of a running test, with its options in the order shown.
class TestItem {
  final Question question;
  final List<String> options;
  String? answer;
  TestItem(this.question, this.options, [this.answer]);
  TestItem.shuffled(this.question, math.Random random) : options = [...question.options]..shuffle(random);
  bool get answered => question.program != null ? question.program!.changed(answer) : answer?.trim().isNotEmpty ?? false;
  bool get correct => answered && question.accepts(answer);
}

/// The questions of one exercise in a test that has ended.
class ExerciseResult {
  /// The number of its lesson in the course.
  final String lesson;
  final int right, answered, count;
  const ExerciseResult(this.lesson, this.right, this.answered, this.count);
  static List<ExerciseResult> of(Iterable<TestItem> items) {
    final byLesson = <String, List<TestItem>>{};
    for (final item in items) { byLesson.putIfAbsent(item.question.lesson, () => []).add(item); }
    return [for (final MapEntry(:key, :value) in byLesson.entries)
      ExerciseResult(key, value.where((item) => item.correct).length, value.where((item) => item.answered).length, value.length)];
  }
  static String encode(List<ExerciseResult> all) => jsonEncode({for (final one in all) one.lesson: [one.right, one.answered, one.count]});
  /// The result of the last test, without exercises that the course no longer has.
  static List<ExerciseResult> last(ProgressStore store, Script script, int? section) {
    try {
      final data = jsonDecode(store.result(script.course, section) ?? '{}') as Map<String, dynamic>;
      return [for (final lesson in script.sheets.expand((sheet) => sheet.lessons))
        if (data[lesson.number] case [final int right, final int answered, final int count]) ExerciseResult(lesson.number, right, answered, count)];
    } catch (_) { return const []; }
  }
}

/// Draws the questions of a test, in the order of the lessons.
///
/// The test of a sheet has all its tasks, so whoever finishes it has practised every part
/// of the sheet. The final test then has the same number of tasks from every Aufgabe of
/// all sheets, and at least 40, and one program to write from each sheet that has some. A course without sheets asks up to three questions for
/// every lesson, and 30 in the final test, as evenly as possible from all sections.
List<TestItem> drawTest(Script script, int? section, [math.Random? source]) {
  final random = source ?? math.Random();
  final byLesson = <String, List<Question>>{};
  for (final q in [...questions[script.course.id]!]..shuffle(random)) { byLesson.putIfAbsent(q.lesson, () => []).add(q); }
  final drawn = <Question>{};
  final sheets = questions[script.course.id]!.first.likeSheet;
  if (section != null) {
    final pools = byLesson.values.where((pool) => pool.first.section == section);
    if (script.course.id == 'bwl' || script.course.id == 'vwl') {
      // Take one question per page before giving any page another turn.
      final pages = pools.toList();
      drawn.addAll(pages.map((page) => page.first));
      for (var round = 1; drawn.length < 30; round++) {
        pages.removeWhere((page) => page.length <= round);
        if (pages.isEmpty) break;
        pages.shuffle(random);
        drawn.addAll(pages.take(30 - drawn.length).map((page) => page[round]));
      }
    } else {
      for (final pool in pools) { drawn.addAll(sheets ? pool : pool.take(3)); }
    }
  } else if (sheets) {
    for (final pool in byLesson.values) { drawn.addAll(pool.where((q) => q.program == null).take((40 / byLesson.length).ceil())); }
    final programs = <int, Question>{for (final q in byLesson.values.expand((pool) => pool)) if (q.program != null) q.section: q};
    drawn.addAll(programs.values);
  } else {
    final sections = [for (var i = 0; i < script.sheets.length; i++) script.numberOf(i)]..shuffle(random);
    final lessons = {for (final s in sections) s: byLesson.keys.where((lesson) => byLesson[lesson]!.first.section == s).toList()..shuffle(random)};
    for (var i = 0; i < 30; i++) {
      final own = lessons[sections[i % sections.length]]!, turn = i ~/ sections.length;
      // The lesson whose turn it is comes first, then the others of the section.
      final open = [for (var j = 0; j < own.length; j++) ...byLesson[own[(turn + j) % own.length]]!].where((q) => !drawn.contains(q));
      drawn.add(open.first);
    }
  }
  // The questions are stored in the order of the lessons and of the parts of an Aufgabe.
  return [for (final q in questions[script.course.id]!) if (drawn.contains(q)) TestItem.shuffled(q, random)];
}

/// A running test. It is stored after every step, so it survives leaving the
/// page and the app. Its clock keeps running, except while an explanation is shown.
class RunningTest {
  final int? section;
  // Null for attempts of older versions, which had no time limit in section tests.
  DateTime? end;
  // The time left while the clock stands still.
  Duration? _paused;
  final List<TestItem> items;
  int at;
  // Whether the solution of the current question is shown, in a section test.
  bool checked;
  RunningTest(this.section, this.end, this.items, {this.at = 0, this.checked = false});
  static String _id(Question q) => '${q.text}\n${q.code ?? ''}';

  static RunningTest start(ProgressStore store, Script script, int? section) {
    final items = drawTest(script, section);
    final time = TestRules.forQuestions(items.map((item) => item.question), section).time;
    final run = RunningTest(section, DateTime.now().add(time), items);
    // A new attempt is new work.
    unawaited(store.workAgain(run._task(script.course)));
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
        at: (data['at'] as int).clamp(0, items.length - 1), checked: data['checked'] as bool)
        .._paused = data['left'] is int ? Duration(milliseconds: data['left'] as int) : null;
    } catch (_) { return null; }
  }
  Future<void> save(ProgressStore store, Course course) {
    _countWork(store, course);
    return store.saveRunning(course, section, jsonEncode({
      'end': end?.millisecondsSinceEpoch, 'left': ?_paused?.inMilliseconds, 'at': at, 'checked': checked,
      'items': [for (final item in items) {'q': _id(item.question), 'o': item.options, 'a': ?item.answer}],
    }));
  }
  String _task(Course course) => 'test/${course.id}/${section ?? 'final'}/';
  // An answer is work as soon as it is final: its solution is shown, the next question is open, or the test has ended.
  // A program is checked first, so it does not count when it is only left.
  void _countWork(ProgressStore store, Course course, {bool all = false}) {
    for (final (i, item) in items.indexed) {
      if (item.answered && (all || (i == at ? checked : item.question.program == null))) unawaited(store.addWork('${_task(course)}$i', effortOfAnswer(item)));
    }
  }
  /// Ends the test. The best score is kept, and how each exercise went this time.
  Future<void> finish(ProgressStore store, Course course) async {
    _countWork(store, course, all: true);
    await storeScore(store, course, section, _storedScore(section, items.where((item) => item.correct).length, items.length));
    await store.saveResult(course, section, ExerciseResult.encode(ExerciseResult.of(items)));
    await store.saveRunning(course, section, null);
  }
  /// Shows the explanation of the current question. Reading it costs no time.
  void check() {
    _paused = left;
    checked = true;
  }
  void goTo(int index) {
    if (_paused case final rest?) end = DateTime.now().add(rest);
    _paused = null;
    at = index;
    checked = false;
  }
  bool get paused => _paused != null;
  Duration? get left => _paused ?? end?.difference(DateTime.now());
  bool get late => left != null && left! <= Duration.zero;
}

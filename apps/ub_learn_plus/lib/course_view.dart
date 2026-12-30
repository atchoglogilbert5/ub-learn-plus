import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ub_content/ub_content.dart';
import 'look.dart';
import 'main.dart' show routes;
import 'progress.dart';
import 'reader.dart';
import 'tests.dart';

/// Rebuilds a page with fresh results whenever the reader comes back to it.
mixin FreshResults<T extends StatefulWidget> on State<T> implements RouteAware {
  SharedPreferences? prefs;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ModalRoute.of(context) case final PageRoute<dynamic> route) routes.subscribe(this, route);
    if (prefs == null) didPopNext();
  }
  @override
  void dispose() {
    routes.unsubscribe(this);
    super.dispose();
  }
  @override
  void didPopNext() => SharedPreferences.getInstance().then((value) {
    if (mounted) setState(() => prefs = value);
  });
  @override
  void didPush() {}
  @override
  void didPop() {}
  @override
  void didPushNext() {}
}

/// How far a course is: reading, the tests of its sheets and the final test.
class CourseScreen extends StatefulWidget {
  final Script script;
  const CourseScreen(this.script, {super.key});
  @override
  State<CourseScreen> createState() => _CourseScreenState();
}

class _CourseScreenState extends State<CourseScreen> with FreshResults {
  void _push(Widget page) => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    final look = Look(context);
    final prefs = this.prefs;
    final script = widget.script;
    final course = script.course;
    if (prefs == null) return const StudyPage(children: []);
    final steps = CourseSteps(prefs, script);
    final noun = sectionNoun(course);
    final progress = savedProgress(prefs, course);
    // The first test that is still open.
    final next = [for (var i = 0; i < script.sheets.length; i++) script.numberOf(i)]
      .where((n) => !testPassed(prefs, course, n)).firstOrNull ?? script.numberOf(0);
    return StudyPage(children: [
      Text(steps.completed ? 'Completed' : 'Not completed yet',
        style: TextStyle(color: steps.completed ? look.done : look.accent, fontSize: 15, fontWeight: FontWeight.w600)),
      const SizedBox(height: 4),
      Text(course.title, style: const TextStyle(fontSize: 24, height: 1.3, fontWeight: FontWeight.w700)),
      const SizedBox(height: 6),
      Text(steps.completed ? 'All 3 steps are done.' : '${steps.done} of 3 steps done. The course is completed when all three are.',
        style: TextStyle(color: look.muted)),
      const SizedBox(height: 20),
      RowBox([
        StepRow(steps.reading ? StepMark.done : StepMark.open, 'Reading',
          steps.reading ? 'Done, 100%' : progress > 0 ? '${((progress * 10000).floor() / 100).toStringAsFixed(2)}% read' : 'Not started',
          () => _push(ReadingScreen(script))),
        StepRow(steps.tests ? StepMark.done : StepMark.open, '${capitalized(noun)} tests',
          '${steps.passed} of ${steps.sections} passed', () => _push(TestDetailsScreen(script, next))),
        StepRow(steps.finalTest ? StepMark.done : steps.tests ? StepMark.open : StepMark.locked, 'Final test',
          finalTestLine(prefs, script), () => _push(TestDetailsScreen(script, null))),
      ]),
      const SizedBox(height: 24),
      Text('${capitalized(noun)}s', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
      const SizedBox(height: 10),
      RowBox([
        for (final (i, sheet) in script.sheets.indexed)
          StepRow(testPassed(prefs, course, script.numberOf(i)) ? StepMark.done : StepMark.open,
            '${script.numberOf(i)}. ${sheet.title}', testLine(prefs, course, script.numberOf(i)),
            () => _push(TestDetailsScreen(script, script.numberOf(i)))),
      ]),
    ]);
  }
}

String testLine(SharedPreferences prefs, Course course, int? section) {
  final best = bestScore(prefs, course, section);
  if (best == null) return 'Test not taken yet';
  final count = TestRules.of(section).count;
  return testPassed(prefs, course, section) ? 'Passed, $best of $count' : 'Not passed yet, best $best of $count';
}

String finalTestLine(SharedPreferences prefs, Script script) => CourseSteps(prefs, script).tests || testPassed(prefs, script.course, null)
  ? testLine(prefs, script.course, null)
  : 'Opens after all ${script.sheets.length} ${sectionNoun(script.course)} tests';

/// The way to a test from the reading page.
class TestCard extends StatefulWidget {
  final Script script;
  // Null for the final test.
  final int? section;
  const TestCard(this.script, this.section, {super.key});
  @override
  State<TestCard> createState() => _TestCardState();
}

class _TestCardState extends State<TestCard> with FreshResults {
  @override
  Widget build(BuildContext context) {
    final TestCard(:script, :section) = widget;
    final prefs = this.prefs;
    final passed = prefs != null && testPassed(prefs, script.course, section);
    final locked = section == null && prefs != null && !passed && !CourseSteps(prefs, script).tests;
    // The line is always one line of text, so loading does not move the page.
    return RowBox([
      StepRow(passed ? StepMark.done : locked ? StepMark.locked : StepMark.open,
        section == null ? 'Final test' : '${capitalized(sectionNoun(script.course))} $section test',
        prefs == null ? ' ' : section == null ? finalTestLine(prefs, script) : testLine(prefs, script.course, section),
        () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => TestDetailsScreen(script, section)))),
    ]);
  }
}

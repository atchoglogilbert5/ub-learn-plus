import 'package:flutter/material.dart';
import 'package:ub_content/ub_content.dart';
import 'package:ub_ui/ub_ui.dart';
import 'look.dart';
import 'progress.dart';
import 'progress_store.dart';
import 'unclear.dart';

/// What was chosen: a sheet by its index, one of its lessons, a concept or worked example by its id, the test of a sheet,
/// or the final test without a sheet. Or the list of everything that is not clear.
typedef ContentsTarget = ({int? sheet, String? lesson, String? mark, bool test, bool unclear});

/// The contents of a course: every sheet with its lessons, their concepts and worked examples, and its test. Everything shows
/// whether it is checked, and how much is left to check. It returns what was chosen.
class ContentsPage extends StatefulWidget {
  final Script script;
  final ProgressStore store;
  final Map<String, Marks> marks;
  /// The lesson on the screen.
  final Lesson lesson;
  /// Whether the course was started, and whether its tests stand in the text.
  final bool started, tests;
  const ContentsPage(this.script, this.store, this.marks, this.lesson, {super.key, required this.started, required this.tests});
  @override
  State<ContentsPage> createState() => _ContentsPageState();
}

class _ContentsPageState extends State<ContentsPage> {
  late final int _here = widget.script.sheets.indexWhere((sheet) => sheet.lessons.contains(widget.lesson));
  late final Set<int> _open = {_here};
  // The lessons whose concepts are shown.
  late final Set<String> _lessons = {widget.lesson.number};
  final _hereKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_hereKey.currentContext case final here? when _here > 0) Scrollable.ensureVisible(here, alignment: .05);
    });
  }

  void _choose({int? sheet, String? lesson, String? mark, bool test = false, bool unclear = false}) =>
    Navigator.pop<ContentsTarget>(context, (sheet: sheet, lesson: lesson, mark: mark, test: test, unclear: unclear));
  Clarity _clarity(String id) => clarityOf(widget.marks[id]);

  @override
  Widget build(BuildContext context) {
    final look = Look(context), script = widget.script;
    final unclear = unclearEntries(script, widget.store.unclear(script.course)).length;
    return Scaffold(
      backgroundColor: look.background,
      body: SafeArea(child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 760), child: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(4, 10, 16, 10), child: Row(children: [
          BackButton(color: look.ink),
          const SizedBox(width: 4),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Semantics(header: true, child: Text('Contents', style: TextStyle(color: look.ink, fontSize: 21, height: 1.25, fontWeight: FontWeight.w800))),
            Text(script.course.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: look.muted, fontSize: 14, height: 1.35)),
          ])),
        ])),
        Expanded(child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 12, children: [
            if (unclear > 0) _card(look, look.danger, [
              _line(look, const ValueKey('menu-unclear'), Icon(Icons.priority_high_rounded, size: 22, color: look.danger), 'Not clear yet', () => _choose(unclear: true),
                trailing: '$unclear', color: look.danger),
            ]),
            for (var i = 0; i < script.sheets.length; i++) _sheet(look, i),
            if (widget.tests) _card(look, look.line, [_test(look, null)]),
          ]),
        )),
      ])))),
    );
  }

  Widget _card(Look look, Color line, List<Widget> children, {Key? key}) => Material(
    key: key,
    color: look.background,
    shape: RoundedRectangleBorder(side: BorderSide(color: line), borderRadius: BorderRadius.circular(14)),
    clipBehavior: Clip.antiAlias,
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
  );

  // How much is left to check, or that nothing is.
  Widget _left(Look look, Iterable<Clarity> all) {
    final left = all.where((one) => one != Clarity.clear).length;
    return left == 0 ? Icon(Icons.check_circle, size: 20, color: look.done, semanticLabel: 'All checked')
      : Text('$left to check', style: TextStyle(color: look.muted, fontSize: 13, height: 1.2, fontFeatures: const [FontFeature.tabularFigures()]));
  }

  // The state of a concept, worked example or test: checked, not clear, or open.
  static Widget _state(Look look, Clarity clarity) => switch (clarity) {
    Clarity.clear => Icon(Icons.check_circle, size: 20, color: look.done, semanticLabel: 'Clear'),
    Clarity.unclear => Icon(Icons.error, size: 20, color: look.danger, semanticLabel: 'Not clear'),
    Clarity.open => Icon(Icons.radio_button_unchecked, size: 20, color: look.outline, semanticLabel: 'Not marked'),
  };

  // One line with something in front of its text.
  Widget _line(Look look, Key key, Widget leading, String text, VoidCallback onTap, {String? trailing, Color? color, Color? trailingColor}) => Semantics(button: true, child: InkWell(
    key: key, onTap: onTap,
    child: Container(
      constraints: const BoxConstraints(minHeight: 52),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      child: Row(children: [
        SizedBox(width: 40, child: Center(child: leading)),
        const SizedBox(width: 12),
        Expanded(child: Text(text, style: TextStyle(color: color ?? look.ink, fontSize: 16, height: 1.3, fontWeight: FontWeight.w600))),
        if (trailing != null) Text(trailing, style: TextStyle(color: trailingColor ?? color ?? look.muted, fontSize: 14, height: 1.35, fontWeight: FontWeight.w600)),
      ]),
    ),
  ));

  Widget _sheet(Look look, int i) {
    final script = widget.script, sheet = script.sheets[i], number = script.numberOf(i), open = _open.contains(i);
    final all = [for (final id in conceptsIn(script, number)) _clarity(id)];
    return _card(look, key: i == _here ? _hereKey : null, i == _here ? look.accent : look.line, [
      Row(children: [
        Expanded(child: Semantics(button: true, child: InkWell(
          key: ValueKey('menu-$i'),
          onTap: () => _choose(sheet: i),
          child: Padding(padding: const EdgeInsets.fromLTRB(14, 12, 4, 12), child: Row(children: [
            Container(width: 40, height: 40, alignment: Alignment.center,
              decoration: BoxDecoration(color: look.selected, borderRadius: BorderRadius.circular(11)),
              child: Text('$number', style: TextStyle(color: look.accent, fontSize: 18, fontWeight: FontWeight.w800))),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(sheet.title, style: TextStyle(color: look.ink, fontSize: 17, height: 1.25, fontWeight: FontWeight.w700)),
              if (all.isNotEmpty) ...[
                const SizedBox(height: 7),
                Row(spacing: 10, children: [Expanded(child: ClarityBar(all)), _left(look, all)]),
              ],
            ])),
          ])),
        ))),
        _more(look, ValueKey('menu-more-$i'), open, 'lessons', () => open ? _open.remove(i) : _open.add(i)),
        const SizedBox(width: 4),
      ]),
      if (open) ...[
        Divider(height: 1, thickness: 1, color: look.line),
        // A lecture shows its topics, and an exercise course one line for each Aufgabe.
        for (final lesson in sheet.lessons)
          if (lesson.topic ?? (lesson.shown.split('.').length == 2 ? (lesson.shown, lesson.title) : null) case (final shown, final title)?) ...[
            _lesson(look, i, lesson, shown, title),
            if (_lessons.contains(lesson.number)) ..._concepts(look, i, lesson),
          ],
      ],
      if (widget.tests) ...[
        Divider(height: 1, thickness: 1, color: look.line),
        _test(look, i),
      ],
    ]);
  }

  Widget _more(Look look, Key key, bool open, String what, VoidCallback change) => IconButton(
    key: key, tooltip: open ? 'Hide the $what' : 'Show the $what',
    icon: Icon(open ? Icons.expand_less : Icons.expand_more, color: look.muted),
    onPressed: () => setState(change),
  );

  // The line is green if everything in the lesson is clear, and red if something is not.
  Widget _lesson(Look look, int sheet, Lesson lesson, String number, String title) {
    final all = [for (final id in conceptsOfLesson(widget.script, lesson)) _clarity(id)];
    final color = all.contains(Clarity.unclear) ? look.danger : all.isNotEmpty && all.every((one) => one == Clarity.clear) ? look.done : look.line;
    final here = lesson == widget.lesson, open = _lessons.contains(lesson.number);
    return Container(
      color: here ? look.selected : null,
      child: Row(children: [
        Expanded(child: Semantics(button: true, selected: here, child: InkWell(
          key: ValueKey('menu-lesson-${lesson.number}'),
          onTap: () => _choose(sheet: sheet, lesson: lesson.number),
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
            child: Row(children: [
              Container(width: 4, height: 22, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
              const SizedBox(width: 10),
              SizedBox(width: 38, child: Text(number, style: TextStyle(color: look.muted, fontSize: 14, fontFeatures: const [FontFeature.tabularFigures()]))),
              Expanded(child: Text(title, style: TextStyle(color: look.ink, fontSize: 15.5, height: 1.3, fontWeight: all.isEmpty ? null : FontWeight.w600))),
              if (all.isNotEmpty) ...[const SizedBox(width: 8), _left(look, all)],
            ]),
          ),
        ))),
        if (all.isNotEmpty) _more(look, ValueKey('menu-more-${lesson.number}'), open, 'concepts',
          () => open ? _lessons.remove(lesson.number) : _lessons.add(lesson.number)),
        SizedBox(width: all.isEmpty ? 10 : 4),
      ]),
    );
  }

  // The concepts of a lesson and its worked example. A title with others below it has no state of its own.
  List<Widget> _concepts(Look look, int sheet, Lesson lesson) {
    if (conceptsOf(widget.script).isEmpty) return const [];
    Widget line(String id, String text, int level, {bool marked = true}) => Semantics(button: true, child: InkWell(
      key: ValueKey('menu-mark-$id'),
      onTap: () => _choose(sheet: sheet, mark: id),
      child: Container(
        constraints: const BoxConstraints(minHeight: 42),
        padding: EdgeInsets.fromLTRB(20 + 16.0 * (level - 1), 7, 16, 7),
        child: Row(children: [
          if (marked) ...[_state(look, _clarity(id)), const SizedBox(width: 12)],
          Expanded(child: MathText(text, style: TextStyle(color: marked ? look.ink : look.muted, fontSize: 14.5, height: 1.3, fontWeight: marked ? null : FontWeight.w600))),
        ]),
      ),
    ));
    return [
      for (final title in lesson.general.whereType<HeadingBlock>())
        line(title.id, '${lesson.number}.${title.position}  ${title.title}', title.level, marked: lesson.concepts.contains(title)),
      if (lesson.worked != null) line(workedId(lesson), workedTitle, 1),
      const SizedBox(height: 6),
    ];
  }

  // The test of a sheet by its index, or the final test.
  Widget _test(Look look, int? sheet) {
    final script = widget.script, course = script.course, number = sheet == null ? null : script.numberOf(sheet);
    final taken = widget.started && bestScore(widget.store, course, number) != null, passed = taken && testPassed(widget.store, course, number);
    final locked = !widget.started || (number == null ? !CourseSteps(widget.store, script).tests
      : conceptsIn(script, number).any((id) => _clarity(id) != Clarity.clear));
    final (icon, text, color) = passed ? (Icons.check_circle, 'Passed', look.done) : taken ? (Icons.error, 'Not passed', look.danger)
      : locked ? (Icons.lock_outline, 'Locked', look.muted) : (Icons.radio_button_unchecked, 'Not taken', look.accent);
    return _line(look, ValueKey(sheet == null ? 'menu-final' : 'menu-test-$sheet'), Icon(icon, size: 22, color: color),
      number == null ? 'Final test' : '${capitalized(sectionNoun(course))} $number test', () => _choose(sheet: sheet, test: true),
      trailing: text, trailingColor: color);
  }
}

/// How much is clear in green, not clear in red, and the rest faded.
class ClarityBar extends StatelessWidget {
  final List<Clarity> all;
  const ClarityBar(this.all, {super.key});
  @override
  Widget build(BuildContext context) {
    final look = Look(context);
    return ClipRRect(borderRadius: BorderRadius.circular(3), child: SizedBox(height: 5, child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (final (clarity, color) in [(Clarity.clear, look.done), (Clarity.unclear, look.danger), (Clarity.open, look.accent.withValues(alpha: .18))])
        if (all.where((one) => one == clarity).length case final count when count > 0) Expanded(flex: count, child: ColoredBox(color: color)),
    ])));
  }
}

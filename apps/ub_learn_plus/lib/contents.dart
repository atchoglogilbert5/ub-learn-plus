import 'package:flutter/material.dart';
import 'package:ub_content/ub_content.dart';
import 'package:ub_ui/ub_ui.dart';
import 'figure_view.dart';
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
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 28),
          child: Material(type: MaterialType.transparency, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 14, children: [
            if (unclear > 0) _line(look, const ValueKey('menu-unclear'), Icon(Icons.priority_high_rounded, size: 22, color: look.danger), 'Not clear yet',
              () => _choose(unclear: true), trailing: '$unclear', color: look.danger),
            for (var i = 0; i < script.sheets.length; i++) _sheet(look, i),
            if (widget.tests) _test(look, null),
          ])),
        )),
      ])))),
    );
  }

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
    return Column(key: i == _here ? _hereKey : null, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        Expanded(child: Semantics(button: true, child: InkWell(
          key: ValueKey('menu-$i'),
          onTap: () => _choose(sheet: i),
          child: Padding(padding: const EdgeInsets.fromLTRB(14, 12, 4, 12), child: Row(children: [
            SizedBox(width: 40, child: Text('$number', textAlign: TextAlign.center,
              style: TextStyle(color: look.accent, fontSize: 24, height: 1.1, fontWeight: FontWeight.w800))),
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
      if (open)
        // A lecture shows its topics, and an exercise course one line for each Aufgabe.
        for (final lesson in sheet.lessons)
          if (lesson.topic ?? (lesson.shown.split('.').length == 2 ? (lesson.shown, lesson.title) : null) case (final shown, final title)?) ...[
            _lesson(look, i, lesson, shown, title),
            if (_lessons.contains(lesson.number)) ..._concepts(look, i, lesson),
          ],
      if (widget.tests) _test(look, i),
    ]);
  }

  Widget _more(Look look, Key key, bool open, String what, VoidCallback change) => IconButton(
    key: key, tooltip: open ? 'Hide the $what' : 'Show the $what',
    icon: Icon(open ? Icons.expand_less : Icons.expand_more, color: look.muted),
    onPressed: () => setState(change),
  );

  // The line is green if everything in the lesson is clear, and red if something is not. The lesson on the screen has a blue title.
  Widget _lesson(Look look, int sheet, Lesson lesson, String number, String title) {
    final all = [for (final id in conceptsOfLesson(widget.script, lesson)) _clarity(id)];
    final color = all.contains(Clarity.unclear) ? look.danger : all.isNotEmpty && all.every((one) => one == Clarity.clear) ? look.done : look.line;
    final here = lesson == widget.lesson, open = _lessons.contains(lesson.number);
    return Row(children: [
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
            Expanded(child: Text(title, style: TextStyle(color: here ? look.accent : look.ink, fontSize: 15.5, height: 1.3, fontWeight: all.isEmpty && !here ? null : FontWeight.w600))),
            if (all.isNotEmpty) ...[const SizedBox(width: 8), _left(look, all)],
          ]),
        ),
      ))),
      if (all.isNotEmpty) _more(look, ValueKey('menu-more-${lesson.number}'), open, 'concepts',
        () => open ? _lessons.remove(lesson.number) : _lessons.add(lesson.number)),
      SizedBox(width: all.isEmpty ? 10 : 4),
    ]);
  }

  // The concepts of a lesson and its worked example. A title with others below it has no state of its own.
  List<Widget> _concepts(Look look, int sheet, Lesson lesson) {
    if (conceptsOf(widget.script).isEmpty) return const [];
    Widget line(String id, String text, int level, {bool marked = true}) {
      final row = Semantics(button: true, child: InkWell(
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
      final key = '${widget.script.course.id}/$id';
      final help = marked ? _checkNotes[key] : null;
      if (help == null) return row;
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        row,
        _CheckHelp(key, help, key: ValueKey('help-$key')),
      ]);
    }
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

// Extra material lives in Contents so opening it never advances reading
// position, creates a concept, or changes the clarity mark.
typedef _CheckNote = ({String why, String example, String caption, List<String> steps});

class _CheckHelp extends StatefulWidget {
  final _CheckNote note;
  final String itemId;
  const _CheckHelp(this.itemId, this.note, {super.key});
  @override
  State<_CheckHelp> createState() => _CheckHelpState();
}

class _CheckHelpState extends State<_CheckHelp> {
  bool expanded = false;

  @override
  Widget build(BuildContext context) {
    final look = Look(context), note = widget.note;
    final style = TextStyle(color: look.ink, fontSize: 15, height: 1.45);
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 0, 12, 6),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        TextButton.icon(
          onPressed: () => setState(() => expanded = !expanded),
          icon: Icon(expanded ? Icons.expand_less : Icons.lightbulb_outline),
          label: Text(expanded ? 'Hide examples' : 'Explain with examples'),
          style: TextButton.styleFrom(foregroundColor: look.accent),
        ),
        if (expanded) Container(
          width: double.infinity,
          decoration: BoxDecoration(border: Border(left: BorderSide(color: look.accent, width: 3))),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(note.why, style: style),
            const SizedBox(height: 12),
            Text('Example', style: style.copyWith(fontWeight: FontWeight.bold)),
            Text(note.example, style: style),
            const SizedBox(height: 14),
            Text('Another way to see it', style: style.copyWith(fontWeight: FontWeight.bold)),
            Text(note.caption, style: style),
            const SizedBox(height: 8),
            FigureView(_stepPicture(note.steps)),
            if (_plots[widget.itemId] case final picture?) FigureView(picture),
          ]),
        ),
      ]),
    );
  }
}

Figure _stepPicture(List<String> labels) {
  const colors = [Tint.blue, Tint.orange, Tint.teal];
  return Figure(labels.join(' → '), 96, [
    for (var i = 0; i < 3; i++) ...[
      Box(1 + 119.0 * i, i == 1 ? 46 : 5, 110, 40, radius: 10, tint: colors[i], fill: .12),
      Note(labels[i], 56 + 119.0 * i, i == 1 ? 66 : 25, size: labels[i].length > 12 ? 10 : 13, bold: true),
    ],
    const Stroke([(76, 48), (90, 66), (116, 66)], arrow: true, tint: Tint.soft),
    const Stroke([(234, 66), (260, 66), (274, 48)], arrow: true, tint: Tint.soft),
  ]);
}

const _checkNotes = <String, _CheckNote>{
  'mathematik_1/1.2:gh3': (
    why: 'Look for what triggers the promise. In “P only if Q”, Q is required whenever P happens.',
    example: 'I enter only if I pay. Entering without paying breaks the rule. Paying alone does not guarantee entry.',
    caption: 'If it rains, we stop.',
    steps: ['rain', 'rule applies', 'must stop'],
  ),
  'mathematik_1/1.2:gh8': (
    why: 'Assume the opposite of the goal and trace a consequence that conflicts with a known fact.',
    example: 'Suppose there is a largest integer m. Then m + 1 is an integer larger than m, contradicting the choice of m.',
    caption: 'Suppose an even square has an odd integer root.',
    steps: ['odd root', 'odd square', 'contradiction'],
  ),
  'mathematik_1/1.3:gh4': (
    why: 'One even factor supplies the 2 needed for an even product. Two odd factors leave one unit after pairing.',
    example: '7 × 9 = 63 is odd. But 7 × 10 = 70 is even because 10 already contains a factor of 2.',
    caption: 'Consecutive integers always include an even one.',
    steps: ['11 × 12', '11 × 2 × 6', '2 × 66'],
  ),
  'mathematik_1/1.3:gh6': (
    why: 'A universal prime claim fails at one allowed input with two factors greater than one. Give both the input and the factorisation.',
    example: 'For n² + n + 5, choose n = 4. The value 25 equals 5 × 5, so the claim fails.',
    caption: 'Test n² + 3 at n = 3.',
    steps: ['9 + 3', '12', '3 × 4'],
  ),
  'mathematik_1/1.3:gh7': (
    why: 'Choose an input that forces divisibility. For n² + p, try n = p when p is an integer greater than one.',
    example: 'For n² + 7, put n = 7. Both terms contain 7, giving 7 × 8 without searching a long list.',
    caption: 'Use the same shortcut for n² + 11.',
    steps: ['n = 11', '121 + 11', '11 × 12'],
  ),
  'mathematik_1/1.3:worked': (
    why: 'Split a proof into the part that always holds and the stronger claim you can test with a single input.',
    example: 'Is n² + n + 3 always odd? Factor n(n + 1). One neighbour is even, so adding 3 makes the result odd. Is it always prime? For n = 2 it is 9.',
    caption: 'Try the prime claim again at n = 3.',
    steps: ['3 × 4 + 3', '15', '3 × 5'],
  ),
  'mathematik_1/1.4:gh6': (
    why: 'A card can stay down if neither possible back creates the forbidden pair P true and Q false.',
    example: 'For “vowel implies even”, a visible 4 already satisfies the conclusion. A consonant on the back is allowed too.',
    caption: 'A visible B cannot trigger the rule.',
    steps: ['B', 'odd or even', 'both allowed'],
  ),
  'mathematik_1/1.5:gh5': (
    why: 'Write the object chosen first on the outside. A later choice may depend on it. Keep the argument order of the predicate fixed.',
    example: 'If L(s,b) means student s likes book b, then ∀s ∃b L(s,b) lets each student pick a different book.',
    caption: 'One book liked by everyone reverses the choices.',
    steps: ['∃b', '∀s', 'L(s,b)'],
  ),
  'mathematik_1/1.5:worked': (
    why: 'Use a tiny world to test whether two quantifier orders say the same thing.',
    example: 'Ana owns only a cat and Bo owns only a dog. Everyone owns some animal, but no single animal belongs to both. So ∀x ∃y does not imply ∃y ∀x here.',
    caption: 'Now give both people the same shared fish. Both statements become true.',
    steps: ['Ana + Bo', 'one fish', 'shared witness'],
  ),
  'mathematik_1/1.6:gh2': (
    why: 'Work backwards from a false implication. Its left side must be true and its right side false. Check whether those demands can coexist.',
    example: 'To break (P ∧ Q) ⇒ P, demand P false. But the left side needs P true, so no row works.',
    caption: 'For (P ∨ Q) ⇒ P a false row exists.',
    steps: ['P = 0, Q = 1', '1 ⇒ 0', 'false'],
  ),
  'mathematik_1/1.6:worked': (
    why: 'Test a compound implication by forcing its conclusion false before considering its premises.',
    example: 'For ((P ⇒ Q) ∧ P) ⇒ Q, set Q false. The premise needs P true. This makes P ⇒ Q false, so the premise cannot hold. The formula is a tautology.',
    caption: 'Reverse the inner arrow and the same row breaks the formula.',
    steps: ['P = 1, Q = 0', 'Q ⇒ P true', '1 ⇒ 0'],
  ),
  'mathematik_1/10.4:gh5': (
    why: 'Commuting means the order of the two operations makes no difference. Diagonal matrices scale each coordinate independently.',
    example: 'Scaling x by 2 and y by 3 sends (1,1) to (2,3) in either order.',
    caption: 'A uniform doubling also commutes with swapping coordinates.',
    steps: ['(1,3)', 'swap, double', '(6,2)'],
  ),
  'mathematik_1/10.4:gh6': (
    why: 'Keep the order of the letters as you distribute each bracket. Opposite signs only cancel equal matrices.',
    example: 'In (A + B)(A − B) the cross terms are −AB + BA. They vanish when AB = BA.',
    caption: 'Subtracting before squaring gives two negative mixed terms.',
    steps: ['(A − B)²', 'expand', 'A²−AB−BA+B²'],
  ),
  'mathematik_1/10.4:gh7': (
    why: 'To disprove matrix equality it suffices to find one input with different outputs. Read products from right to left.',
    example: 'Let A double x and B swap coordinates. AB sends (1,0) to (0,1), while BA sends it to (0,2).',
    caption: 'Try AB on the other unit vector. BA instead gives (1,0).',
    steps: ['(0,1)', '(1,0)', '(2,0)'],
  ),
  'mathematik_1/10.4:worked': (
    why: 'Compare the mixed terms before computing every entry. Take A to project onto x and B to swap coordinates.',
    example: 'On (1,0), AB gives zero and BA gives (0,1). Thus AB + BA differs from 2AB, so the ordinary square formula fails.',
    caption: 'Apply A + B twice to (1,0). The shortcut would give (2,0).',
    steps: ['(1,0)', '(1,1)', '(2,1)'],
  ),
  'mathematik_1/2.1:gh10': (
    why: 'Union hides differences already inside A. To cancel A you would need a way to recover those hidden memberships.',
    example: 'Take A = {1}, B = {1}, C = ∅. Both unions equal {1}, although B and C differ.',
    caption: 'Even a shared outside element cannot repair cancellation.',
    steps: ['A = {1}', 'B={1,2}, C={2}', 'both give {1,2}'],
  ),
  'mathematik_1/2.1:gh11': (
    why: 'Suppose A has equal unions and equal intersections with B and C. Start with x in B and decide whether A contains it.',
    example: 'If x belongs to A, then x is in A ∩ B and hence A ∩ C. Otherwise it belongs to A ∪ C but cannot come from A. Both routes give x in C.',
    caption: 'Reverse the argument for the other inclusion, here outside A.',
    steps: ['x in C', 'x in A ∪ B', 'x in B'],
  ),
  'mathematik_1/2.1:gh8': (
    why: 'Translate membership into logical conditions. An equality needs both directions, so use reversible steps or prove two inclusions.',
    example: 'For A ∩ (B ∪ C), x must be in A and in at least one of B and C. That is exactly membership in (A ∩ B) ∪ (A ∩ C).',
    caption: 'Check a point belonging to A and C only.',
    steps: ['x in A, C', 'x in A ∩ C', 'both sides'],
  ),
  'mathematik_1/2.1:gh9i': (
    why: 'Choose the test that can still see x. Inside A, union always includes x. Outside A, intersection always excludes it.',
    example: 'With A = {2}, whether 2 is in B can be read from A ∩ B. To test 5 instead, inspect A ∪ B.',
    caption: 'If 5 occurs in the union, only B can supply it.',
    steps: ['5 outside A', '5 in A ∪ B', '5 in B'],
  ),
  'mathematik_1/2.1:worked': (
    why: 'Rebuild B from the part inside A and the part outside A. Their union recovers every element exactly once.',
    example: 'Let A = {1,2}, A ∩ B = {2}, A ∪ B = {1,2,4}. Remove A from the union to get {4}. Add the intersection back to get B = {2,4}.',
    caption: 'With A = {1} and union {1,3}, an empty intersection rules out 1.',
    steps: ['{1,3}', 'remove {1}', 'B = {3}'],
  ),
  'mathematik_1/4.1:gh10': (
    why: 'For bₙ₊₁ = q bₙ + c with fixed point s, the gap from s is multiplied by q. Restore s after n steps.',
    example: 'For b₀ = 5 and bₙ₊₁ = 2bₙ − 3, s = 3. The starting gap is 2, so bₙ = 3 + 2·2ⁿ.',
    caption: 'Start at 4 instead. After three doublings the gap is 8.',
    steps: ['4 − 3 = 1', '1 × 2³', '3 + 8 = 11'],
  ),
  'mathematik_1/4.1:gh11': (
    why: 'Two starts under the same affine rule have a difference multiplied by q at every step. The added constant cancels.',
    example: 'With q = ½, a starting difference of 8 falls to 4, then 2. Both paths move closer together.',
    caption: 'With q = −2 the order flips and the gap grows.',
    steps: ['gap 3', '−6', '12'],
  ),
  'mathematik_1/4.1:gh12': (
    why: 'Check a candidate twice. It must start correctly and reproduce itself under the recurrence.',
    example: 'For a₀ = 2 and aₙ₊₁ = 3aₙ + 2, try 3ⁿ⁺¹ − 1. At zero this is 2. Substitution gives 3(3ⁿ⁺¹ − 1) + 2 = 3ⁿ⁺² − 1.',
    caption: 'The guess 3ⁿ⁺¹ has the wrong starting value.',
    steps: ['n = 0', '3¹ = 3', 'expected 2'],
  ),
  'mathematik_1/4.1:gh5': (
    why: 'Leave repeated multiplications visible. Count how many steps separate the current index from the starting index.',
    example: 'Starting at a₀ = 4 and tripling gives 4, 4·3, 4·3². Guess aₙ = 4·3ⁿ.',
    caption: 'If a₁ = 4, reaching a₃ takes only two steps.',
    steps: ['4', '12', '36'],
  ),
  'mathematik_1/4.1:gh6': (
    why: 'Induction turns a pattern into a proof. Verify the start, then use the rule to move from an arbitrary k to k + 1.',
    example: 'For aₙ = 5·2ⁿ, a₀ = 5. Doubling 5·2ᵏ gives 5·2ᵏ⁺¹, the required next term.',
    caption: 'The same step works for a negative ratio.',
    steps: ['3(−2)ᵏ', 'multiply by −2', '3(−2)ᵏ⁺¹'],
  ),
  'mathematik_1/4.1:gh7i': (
    why: 'An added constant is introduced after each multiplication. Older additions are multiplied again on later steps.',
    example: 'Starting at 1 with “double then add 3” gives 5 then 13. The first 3 contributes 6 to the second result.',
    caption: 'Starting at zero isolates the added terms.',
    steps: ['0', '3', '6 + 3 = 9'],
  ),
  'mathematik_1/4.1:gh8': (
    why: 'A fixed point is unchanged by one step. Replace both consecutive terms by the same unknown and solve.',
    example: 'For x ↦ ½x + 4, solve s = ½s + 4 to get s = 8. Substituting 8 returns 8.',
    caption: 'Even a rule that grows away from its fixed point can have one.',
    steps: ['s = 2s − 5', 's = 5', '10 − 5 = 5'],
  ),
  'mathematik_1/4.1:gh9': (
    why: 'Subtract the fixed point from every term. The constant disappears because it is already included in the fixed point equation.',
    example: 'For x ↦ 3x − 4, subtract 2. The new gap is 3x − 6 = 3(x − 2).',
    caption: 'Starting at 4 gives gaps 2, 6, 18. Restore 2 to read the terms.',
    steps: ['4', '8', '20'],
  ),
  'mathematik_1/4.1:worked': (
    why: 'Find the resting value first, then track the distance to it. Check the result against the original rule.',
    example: 'For b₀ = 18 and bₙ₊₁ = bₙ/2 + 3, the fixed point is 6. The gap starts at 12 and halves. Thus bₙ = 6 + 12/2ⁿ and b₂ = 9.',
    caption: 'Starting below 6 works too. A gap of −4 halves twice.',
    steps: ['2', '4', '5'],
  ),
  'mathematik_1/4.2:gh2': (
    why: 'A pairing proves equal size when every target has exactly one partner. Give the inverse to check this.',
    example: 'Pair each positive integer n with 2n. Every positive even number m has the unique partner m/2.',
    caption: 'Odd positives work too. The inverse is (m + 1)/2.',
    steps: ['n = 4', '2n − 1 = 7', 'back to 4'],
  ),
  'mathematik_1/7.1:gh10i': (
    why: 'Halve the linear coefficient and square it. Add that amount to both sides to create a perfect square.',
    example: 'For z² + 6z + 13 = 0, move 13 and add 9. Then (z + 3)² = −4, so z = −3 ± 2i.',
    caption: 'With a negative middle term the centre moves right.',
    steps: ['z² − 4z = −5', '(z − 2)² = −1', 'z = 2 ± i'],
  ),
  'mathematik_1/7.1:gh11': (
    why: 'A root r gives the factor z − r. Keep the entire root in brackets to avoid reversing just one sign.',
    example: 'The roots 1 ± 2i give (z − 1 − 2i)(z − 1 + 2i) = (z − 1)² + 4.',
    caption: 'Conjugate imaginary roots also give real coefficients.',
    steps: ['roots ±3i', '(z − 3i)(z + 3i)', 'z² + 9'],
  ),
  'mathematik_1/7.1:gh12': (
    why: 'Choose coordinates for addition and polar form for repeated multiplication. Return to coordinates to check signs.',
    example: 'For z = 1 + i, the length is √2 and the angle is 45°. Squaring doubles the angle and squares the length, giving 2i.',
    caption: 'Check directly using i² = −1.',
    steps: ['(1 + i)²', '1 + 2i − 1', '2i'],
  ),
  'mathematik_1/7.1:gh7': (
    why: 'Locate the quadrant before using the reference angle. The tangent alone cannot distinguish opposite points.',
    example: 'For −1 + i the reference angle is 45°. The point lies above the negative real axis, so its angle is 135°.',
    caption: 'The opposite point lies in the fourth quadrant.',
    steps: ['1 − i', '360° − 45°', '315°'],
  ),
  'mathematik_1/7.1:gh8': (
    why: 'Multiplying by a nonzero complex factor scales by its length and turns by its angle. Multiplication by i is a quarter turn left.',
    example: 'For 2 + i, the point (2,1) becomes (−1,2) after multiplying by i. Its length stays √5.',
    caption: 'Multiplying by 2i doubles the rotated coordinates.',
    steps: ['(2,1)', '(−1,2)', '(−2,4)'],
  ),
  'mathematik_1/7.1:gh9': (
    why: 'Each multiplication contributes another copy of the angle and another factor of the length. Reduce full turns at the end.',
    example: 'For (2i)³ the length is 8 and the angle is 270°, giving −8i.',
    caption: 'Four quarter turns return to the positive real axis.',
    steps: ['(2i)⁴', '16 at 360°', '16'],
  ),
  'mathematik_1/7.1:worked': (
    why: 'Separate the length calculation from the rotation, then recombine them at the final angle.',
    example: 'For (1 − i)⁴, start at length √2 and angle −45°. The fourth power has length 4 and angle −180°, so the result is −4.',
    caption: 'Check by squaring twice.',
    steps: ['1 − i', '−2i', '−4'],
  ),
  'mathematik_1/7.2:gh10': (
    why: 'Use a quick failure test before proving closure. A set can contain zero yet still fail under addition.',
    example: 'The two axes together contain zero. But (1,0) and (0,1) belong while their sum (1,1) belongs to neither axis.',
    caption: 'On the single x-axis both inputs and their sum stay on it.',
    steps: ['(2,0) + (3,0)', '(5,0)', 'y stays 0'],
  ),
  'mathematik_1/7.2:gh2i': (
    why: 'Check zero, addition and scalar multiplication. One failure ends the test. A proof must cover arbitrary inputs.',
    example: 'For y = 2x every point is t(1,2). Zero uses t = 0, sums add the parameters and scaling multiplies the parameter.',
    caption: 'The parallel line y = 2x + 1 fails immediately.',
    steps: ['x = 0', 'y = 1', 'origin missing'],
  ),
  'mathematik_1/7.2:gh3': (
    why: 'Imagine stretching an arrow in both directions. A subspace containing it must include the whole line through the origin.',
    example: 'In the plane the line y = −x contains every multiple of (1,−1). A ray cuts off the negative multiples.',
    caption: 'A segment also fails when stretched beyond its end.',
    steps: ['(1,0)', 'scale by 3', '(3,0)'],
  ),
  'mathematik_1/7.2:gh4': (
    why: 'A system of linear equations with zero right sides stays true when solutions are added or scaled.',
    example: 'For x + y − z = 0, points have form (s,t,s+t). Adding two such triples preserves the sum in the last slot.',
    caption: 'Changing the right side to 1 excludes zero.',
    steps: ['(0,0,0)', '0 + 0 − 0', '0 ≠ 1'],
  ),
  'mathematik_1/7.2:gh6': (
    why: 'Separate the free parameters. The vector multiplying each parameter is a direction you can travel independently.',
    example: 'Write (s,t,2s − t) as s(1,0,2) + t(0,1,−1). Every choice lies in the span.',
    caption: 'Use s = 2 and t = 3 to recover one point.',
    steps: ['(2,0,4)', 'add (0,3,−3)', '(2,3,1)'],
  ),
  'mathematik_1/7.2:gh9': (
    why: 'Solve for a pivot coordinate and set one free variable at a time to 1. The free slots make the resulting vectors independent.',
    example: 'For x + 2y − z = 0, set y = s and z = t. Then x = −2s + t. A basis is (−2,1,0), (1,0,1).',
    caption: 'For x = 3y in the plane only y is free.',
    steps: ['y = t', '(3t,t)', 'basis (3,1)'],
  ),
  'mathematik_1/7.2:worked': (
    why: 'Describe the whole solution set before selecting a basis. Verify each direction against the equation.',
    example: 'For x − y + z = 0, put y = s and z = t. Then (x,y,z) = s(1,1,0) + t(−1,0,1). The last two coordinates force unique coefficients, so the dimension is 2.',
    caption: 'Take s = 3 and t = 2 to check the original equation.',
    steps: ['(1,3,2)', '1 − 3 + 2', '0'],
  ),
  'mathematik_1/7.3:gh10': (
    why: 'For zⁿ = w with w nonzero, take the nth root of the length. Add whole turns to the angle before dividing by n.',
    example: 'For z³ = −8, use 180°, 540° and 900°. Division gives 60°, 180° and 300°, each at radius 2.',
    caption: 'For z² = −9, divide both representative angles by two.',
    steps: ['90°, 270°', 'radius 3', '±3i'],
  ),
  'mathematik_1/7.3:gh1i': (
    why: 'A complex polynomial of degree n has n roots counted with multiplicity. Repeated factors can hide some of that count.',
    example: 'In (z − 2)²(z + 1) = 0, the root 2 occurs twice and −1 once. There are two distinct values but degree three.',
    caption: 'The origin can be repeated too.',
    steps: ['z⁴ = 0', 'one point', 'four copies'],
  ),
  'mathematik_1/7.3:gh5i': (
    why: 'Write the right side as a length and a direction. The left side raises the length to a power and multiplies the direction.',
    example: 'For z³ = 8i write z with radius r and angle θ. Then r³ = 8 and 3θ = 90° plus any whole turns.',
    caption: 'For z² = −4 the first angle comes from the negative real axis.',
    steps: ['180°', 'divide by 2', '90°'],
  ),
  'mathematik_1/7.3:gh6': (
    why: 'All roots of the same nonzero power equation lie equally far from the origin. Solve for a positive radius separately.',
    example: 'If z³ = 3 + 4i then the right side has length 5, so every root has length ∛5.',
    caption: 'A negative real target still has positive length.',
    steps: ['z⁴ = −16', 'r⁴ = 16', 'r = 2'],
  ),
  'mathematik_1/7.3:gh7': (
    why: 'One full turn before division creates a gap of 360°/n afterwards. Stop when you reach the first direction again.',
    example: 'For z³ = 1 the first direction is 0°. Add 120° twice to get 120° and 240°. The next angle repeats 0°.',
    caption: 'For z² = i the two angles differ by 180°.',
    steps: ['90° ÷ 2', '45°', '225°'],
  ),
  'mathematik_1/7.3:gh8': (
    why: 'Plot the roots on one circle. Equal angle gaps give a regular polygon for three or more roots.',
    example: 'The fourth roots of 1 lie at 1, i, −1 and −i. Join them in angle order to see a square.',
    caption: 'The cube roots of 8 form a triangle.',
    steps: ['radius 2', '120° gaps', '3 vertices'],
  ),
  'mathematik_1/7.3:gh9': (
    why: 'Project a radius onto the axes. The horizontal component is r cos θ and the vertical one is r sin θ.',
    example: 'At radius 2 and angle 120°, cos θ = −½ and sin θ = √3/2. The point is −1 + √3 i.',
    caption: 'A point directly below the origin has no real part.',
    steps: ['r = 3, 270°', '(0,−3)', '−3i'],
  ),
  'mathematik_1/7.3:worked': (
    why: 'Solve for radius and angles, then check by raising the answers to the original power.',
    example: 'For z³ = 8, the radius is 2. Angles 0°, 120° and 240° give 2, −1 + √3 i and −1 − √3 i. Cubing triples every angle to a full number of turns.',
    caption: 'Check the second root in polar form.',
    steps: ['2 at 120°', '8 at 360°', '8'],
  ),
  'mathematik_1/7.4:gh10': (
    why: 'In dimension n, stop extending as soon as you have n independent vectors. Counting alone does not detect duplicates.',
    example: 'In the plane, (1,1) and (1,−1) are independent. They already span the plane, so a third vector must be redundant.',
    caption: 'In three dimensions the first two axes still miss a direction.',
    steps: ['e₁, e₂', 'add e₃', 'basis of ℝ³'],
  ),
  'mathematik_1/7.4:gh11': (
    why: 'Process a list in order. Keep a vector only when earlier kept vectors cannot produce it. This preserves the span.',
    example: 'From (1,0), (2,0), (1,1), drop the second because it doubles the first. Keep the third for its nonzero y coordinate.',
    caption: 'A zero vector never adds a direction.',
    steps: ['0, e₁, e₂', 'drop 0', 'e₁, e₂'],
  ),
  'mathematik_1/7.4:gh2': (
    why: 'Span is everything reachable by adding scaled copies. Coefficients may be negative, zero or fractional.',
    example: 'With u = (1,1) and v = (0,1), reach (3,1) using 3u − 2v. With u alone the two coordinates would have to match.',
    caption: 'Half a vector is reachable too.',
    steps: ['u = (1,1)', 'scale by ½', '(½,½)'],
  ),
  'mathematik_1/7.4:gh6i': (
    why: 'Use the same coefficients in every coordinate. A contradiction in one coordinate rules out the entire representation.',
    example: 'For a(1,2) + b(0,1) = (3,8), the first coordinate gives a = 3. The second gives 6 + b = 8, so b = 2.',
    caption: 'Try reaching (2,5) with (1,2) alone.',
    steps: ['a = 2', '2a = 4', '4 ≠ 5'],
  ),
  'mathematik_1/7.4:gh8i': (
    why: 'Adding a vector outside the old span creates a new direction. If its coefficient in a zero sum were nonzero, you could solve for it using the old list.',
    example: 'Both (1,0,0) and (0,1,0) have last coordinate zero. Adding (1,1,1) lets you reach nonzero heights.',
    caption: 'Subtract both old vectors to isolate the new axis.',
    steps: ['(1,1,1)', '− e₁ − e₂', '(0,0,1)'],
  ),
  'mathematik_1/7.4:gh9': (
    why: 'Try unit vectors one at a time. If all of them were already reachable, their combinations would fill the whole space.',
    example: 'The line spanned by (1,1) misses (1,0). Add that vector and subtract it from (1,1) to obtain the other axis.',
    caption: 'For the xy-plane choose the missing vertical direction.',
    steps: ['z = 0', 'try (0,0,1)', 'outside'],
  ),
  'mathematik_1/7.4:worked': (
    why: 'To extend a list to a basis, discard dependencies first. Then test a direction that changes a previously fixed coordinate.',
    example: 'Start with (1,1,0), (2,2,0). Drop the double. Add (1,0,0) to span the xy-plane and (0,0,1) to leave it. Three independent vectors now span space.',
    caption: 'Recover the missing y-axis from the first two retained directions.',
    steps: ['(1,1,0)', 'subtract e₁', '(0,1,0)'],
  ),
  'mathematik_1/7.5:gh2': (
    why: 'Set the weighted sum equal to zero. Independence requires that the all-zero coefficients be the only solution.',
    example: 'For a(1,1) + b(1,−1) = 0, add a + b = 0 and a − b = 0 to obtain 2a = 0. Then b = 0 too.',
    caption: 'A nontrivial zero sum proves dependence.',
    steps: ['v, 2v', 'weights 2, −1', '2v − 2v = 0'],
  ),
  'mathematik_1/7.6:gh2i': (
    why: 'Deleting vectors preserves independence. Adding vectors preserves spanning. The reverse operations can destroy these properties.',
    example: 'Remove one axis from a plane basis. The remaining axis is independent but cannot reach the whole plane.',
    caption: 'Add a duplicate to the full basis instead.',
    steps: ['e₁, e₂', 'add e₁', 'still spans'],
  ),
  'mathematik_1/7.6:gh3': (
    why: 'Before deleting a vector, express it using those that will remain. If possible, every old combination can be rewritten.',
    example: 'Drop (1,1) from (1,0), (0,1), (1,1). Its contribution can be split between the first two, so the span stays the same.',
    caption: 'Removing an essential axis shrinks the span.',
    steps: ['e₁, e₂', 'remove e₂', 'x-axis only'],
  ),
  'mathematik_1/7.6:gh4': (
    why: 'An extra vector cannot shrink the span. It preserves independence of an independent list only when outside the old span.',
    example: 'Add (0,1) to (1,0) to get a plane basis. Adding (2,0) instead gives a dependent list on the same line.',
    caption: 'A third plane vector is always redundant after a basis.',
    steps: ['e₁, e₂', 'add e₁ + e₂', 'dependent'],
  ),
  'mathematik_1/8.2:gh6': (
    why: 'Injective means an output identifies at most one input. Prove it by equating outputs and recovering equal inputs.',
    example: 'For f(x) = 3x − 2, equality 3a − 2 = 3b − 2 forces a = b. Thus no two real inputs collide.',
    caption: 'Squaring on the real line loses the sign.',
    steps: ['−2 and 2', 'square both', 'same 4'],
  ),
  'mathematik_1/8.2:gh7': (
    why: 'Surjective means every allowed target is reached. Pick an arbitrary target y and solve for an input in the domain.',
    example: 'For f(x) = 2x + 1 on the reals, x = (y − 1)/2 always works. For y = 9 this gives x = 4.',
    caption: 'Squaring from the reals to the reals misses negative targets.',
    steps: ['target −1', 'x² = −1', 'no real input'],
  ),
  'mathematik_1/9.1:gh2i': (
    why: 'Input coefficients refer to basis B. Each matrix column describes one mapped basis vector in basis C. Combine columns with the input coefficients.',
    example: 'If the columns are (1,2) and (3,0), input coordinates (2,1) give 2(1,2) + (3,0) = (5,4) in C.',
    caption: 'Input (0,1) selects just the second column.',
    steps: ['(0,1) in B', '0 col₁ + col₂', '(3,0) in C'],
  ),
  'functional_programming/2.2:gh10': (
    why: 'Write the empty-list result first. For x:xs decide what x contributes, then use the recursive result for xs.',
    example: 'To count positive integers use countPos [] = 0 and countPos (x:xs) = (if x > 0 then 1 else 0) + countPos xs. On [2,−1,3] the contributions are 1 + 0 + 1.',
    caption: 'To keep the positives instead, start with [] and prepend only a positive head.',
    steps: ['[2,−1,3]', 'skip −1', '[2,3]'],
  ),
};

final _plots = <String, Figure>{
  'mathematik_1/7.1:worked': const Figure('Squaring 1 − i turns the arrow down. Squaring again points it left.', 185, [
    Stroke([(18, 60), (323, 60)], arrow: true, tint: Tint.soft),
    Stroke([(215, 164), (215, 10)], arrow: true, tint: Tint.soft),
    Stroke([(215, 60), (253, 98)], arrow: true, tint: Tint.blue, width: 3),
    Stroke([(215, 60), (215, 136)], arrow: true, tint: Tint.orange, width: 3),
    Stroke([(215, 60), (63, 60)], arrow: true, tint: Tint.teal, width: 3),
    Note('1 − i', 280, 100), Note('−2i', 190, 141), Note('−4', 63, 42),
    Note('Re', 320, 45), Note('Im', 235, 16),
  ]),
  'mathematik_1/7.3:gh8': const Figure('The three cube roots of 8 are equally spaced on a circle of radius 2.', 194, [
    Oval(175, 97, 80, 80, tint: Tint.soft),
    Stroke([(175, 97), (255, 97)], dashed: true),
    Stroke([(255, 97), (135, 27.72), (135, 166.28), (255, 97)], tint: Tint.blue, width: 2),
    Oval(255, 97, 4, 4, tint: Tint.teal, fill: 1),
    Oval(135, 27.72, 4, 4, tint: Tint.teal, fill: 1),
    Oval(135, 166.28, 4, 4, tint: Tint.teal, fill: 1),
    Note('0°', 276, 97), Note('120°', 106, 20), Note('240°', 106, 174),
    Note('2', 213, 84),
  ]),
};

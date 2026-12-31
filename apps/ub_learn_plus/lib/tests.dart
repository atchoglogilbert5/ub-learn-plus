import 'dart:async';
import 'package:flutter/material.dart';
import 'package:ub_content/ub_content.dart';
import 'package:ub_ui/ub_ui.dart';
import 'code_run.dart';
import 'code_screen.dart';
import 'diagram_view.dart';
import 'figure_view.dart';
import 'look.dart';
import 'pads.dart';
import 'progress.dart';
import 'progress_store.dart';
import 'reader.dart';
import 'unclear.dart';

/// What a test inside the script shows. The reader keeps it, because the list
/// throws away everything that is scrolled out of sight.
class TestState {
  bool open = false, late = false;
  RunningTest? run;
  // The answers of the attempt that was just finished.
  List<TestItem>? result;
  // What was written for each question. It lasts as long as the course is open.
  final pads = <TestItem, PadState>{};
}

/// A test inside the script: at the end of each sheet, and the final test at the
/// very end. A tap opens its details; the questions follow in the same place.
class TestPanel extends StatefulWidget {
  final Script script;
  // The number of a sheet, unit or lecture. Null for the final test.
  final int? section;
  final ProgressStore store;
  final TestState state;
  // Without "Start reading" a test can only be looked at, and nothing is stored.
  final bool started;
  final VoidCallback onScore;
  const TestPanel(this.script, this.section, this.store, this.state, {super.key, required this.started, required this.onScore});
  @override
  State<TestPanel> createState() => _TestPanelState();
}

class _TestPanelState extends State<TestPanel> {
  TestState get _state => widget.state;
  Course get _course => widget.script.course;
  bool get _isFinal => widget.section == null;
  final _explanation = GlobalKey(), _details = GlobalKey();
  Timer? _clock;
  bool _finishing = false, _checking = false;
  // The page with the editor, while it is open.
  Route<void>? _editor;

  @override
  void initState() {
    super.initState();
    if (_state.run == null && _state.result == null) {
      _state.run = RunningTest.load(widget.store, _course, widget.section);
    }
    // The solution of a program was shown when the app was closed.
    if (_state.run case final run? when run.checked && toCheck(run.items[run.at])) {
      _checking = true;
      unawaited(checkPrograms([run.items[run.at]]).then((_) { _checking = false; if (mounted) setState(() {}); }));
    }
    _watch();
  }
  @override
  void didUpdateWidget(TestPanel old) {
    super.didUpdateWidget(old);
    if (old.started != widget.started) _watch();
  }
  @override
  void dispose() {
    _clock?.cancel();
    super.dispose();
  }

  void _watch() {
    _clock?.cancel();
    if (!widget.started || _state.run?.end == null) return;
    _clock = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    WidgetsBinding.instance.addPostFrameCallback((_) => _tick());
  }
  void _tick() {
    final run = _state.run;
    if (!mounted || !widget.started || run == null) return;
    if (run.late) { _finish(late: true); } else { setState(() {}); }
  }

  // What comes next can be much shorter. If the top of the test is above the screen, it is brought back before the change,
  // or else the list would show the text behind the test.
  void _toTop() {
    if (context.findRenderObject() case final RenderBox box when box.localToGlobal(Offset.zero).dy < 0 && box.localToGlobal(Offset(0, box.size.height)).dy > 0) {
      unawaited(Scrollable.ensureVisible(context));
    }
  }
  // Brings the top of the test, or the end of one part, into view after a change.
  void _show([GlobalKey? part]) => WidgetsBinding.instance.addPostFrameCallback((_) {
    final target = part == null ? (mounted ? context : null) : part.currentContext;
    if (target == null || !target.mounted) return;
    unawaited(Scrollable.ensureVisible(target, duration: const Duration(milliseconds: 250), curve: Curves.easeOut,
      alignmentPolicy: part == null ? ScrollPositionAlignmentPolicy.explicit : ScrollPositionAlignmentPolicy.keepVisibleAtEnd));
  });

  void _start() {
    setState(() {
      _state..result = null ..late = false ..run = RunningTest.start(widget.store, widget.script, widget.section);
      _state.pads.clear();
    });
    _watch();
    _show();
  }
  void _store() => unawaited(_state.run!.save(widget.store, _course));
  void _goTo(int index) {
    FocusScope.of(context).unfocus();
    _toTop();
    setState(() => _state.run!.goTo(index));
    _store();
    _show();
  }
  Future<void> _check() async {
    final run = _state.run!;
    if (_checking || run.checked || !run.items[run.at].answered) return;
    FocusScope.of(context).unfocus();
    if (toCheck(run.items[run.at])) {
      setState(() => _checking = true);
      await checkPrograms([run.items[run.at]]);
      _checking = false;
      if (!mounted || _state.run != run) return;
    }
    setState(run.check);
    _store();
    _show(_explanation);
  }

  Future<void> _finish({bool late = false}) async {
    final run = _state.run;
    if (_finishing || run == null) return;
    _finishing = true;
    _clock?.cancel();
    if (_editor case final route? when route.isActive) route.navigator?.removeRoute(route);
    if (run.items.any(toCheck)) {
      if (mounted) setState(() => _checking = true);
      await checkPrograms(run.items);
      _checking = false;
    }
    await run.finish(widget.store, _course);
    _finishing = false;
    // Also right if the page was scrolled on or closed in the meantime.
    _state..run = null ..result = run.items ..late = late ..open = true;
    if (!mounted) return;
    FocusScope.of(context).unfocus();
    _toTop();
    setState(() {});
    widget.onScore();
    if (!late) _show();
  }

  void _write(RunningTest run, TestItem item) {
    final lesson = lessonOf(widget.script, item.question.lesson);
    unawaited(Navigator.push(context, _editor = MaterialPageRoute<void>(builder: (_) => CodeScreen(
      title: 'Program ${lesson.shown}', question: item.question, code: item.answer ?? item.question.program!.start,
      clock: () => run.left == null ? null : _time(run.left!),
      onChanged: (code) {
        if (_state.run != run || run.checked) return;
        item.answer = code;
        if (mounted) setState(() {});
        unawaited(run.save(widget.store, _course));
      }))));
  }
  static String _time(Duration left) => left.isNegative ? '0:00' : '${left.inMinutes}:${(left.inSeconds % 60).toString().padLeft(2, '0')}';

  /// Asks before the test ends. With [early] it was ended by the red button, and not on its last question.
  Future<void> _handIn({bool early = false}) async {
    final run = _state.run!;
    final open = run.items.where((item) => !item.answered).length;
    final sure = await showDialog<bool>(context: context, builder: (context) => AlertDialog(
      title: Text(early ? 'End the test?' : 'Hand in the test?'),
      content: Text([
        if (open == 0) 'You cannot change your answers afterwards.'
        else '$open ${open == 1 ? 'question has' : 'questions have'} no answer yet and will count as wrong.',
        if (early) 'Your score is saved.',
      ].join(' ')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(early ? 'Keep going' : 'Go back')),
        TextButton(onPressed: () => Navigator.pop(context, true), style: early ? TextButton.styleFrom(foregroundColor: Look(context).danger) : null,
          child: Text(early ? 'End test' : 'Hand in')),
      ],
    )) ?? false;
    // The time can run out while the question is open.
    if (!mounted || _state.run != run) return;
    if (sure) { await _finish(); } else if (open > 0 && !early) { _goTo(run.items.indexWhere((item) => !item.answered)); }
  }

  @override
  Widget build(BuildContext context) {
    final look = Look(context);
    final TestPanel(:script, :section, :store) = widget;
    final started = widget.started;
    final passed = started && testPassed(store, _course, section);
    final run = started ? _state.run : null, result = started ? _state.result : null;
    // The test of a sheet opens when all its concepts and worked examples are green. One that is running goes on.
    final concepts = _isFinal ? const <String>[] : conceptsIn(script, section!), marks = concepts.isEmpty ? const <String, Marks>{} : marksOf(store.unclear(_course));
    final open = concepts.where((id) => clarityOf(marks[id]) != Clarity.clear).length;
    final locked = !started || open > 0 && run == null || _isFinal && !passed && run == null && result == null && !CourseSteps(store, script).tests;
    final gate = started && open > 0 ? _ConceptGate(concepts.length - open, concepts.length) : null;
    final best = bestScore(store, _course, section);
    final last = started && run == null && result == null ? ExerciseResult.last(store, script, section) : const <ExerciseResult>[];
    final noun = sectionNoun(_course);
    final line = run != null ? 'Running, question ${run.at + 1} of ${run.items.length}'
      : !started ? 'Press “Start reading” to take this test'
      : locked && _isFinal ? 'Opens after all ${script.sheets.length} $noun tests'
      : locked && !passed ? 'Opens when all concepts and examples are green'
      : best == null ? 'Not taken yet'
      : passed ? 'Passed' : 'Not passed yet';
    return Material(
      color: look.background,
      shape: RoundedRectangleBorder(side: BorderSide(color: look.line), borderRadius: BorderRadius.circular(8)),
      clipBehavior: Clip.antiAlias,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Semantics(button: true, expanded: _state.open, child: InkWell(
          onTap: () {
            setState(() => _state.open = !_state.open);
            if (_state.open) _show(run == null && result == null && last.isEmpty ? _details : null);
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(children: [
              passed ? Icon(Icons.check_circle, size: 22, color: look.done, semanticLabel: 'Passed')
                : Icon(locked ? Icons.lock_outline : Icons.radio_button_unchecked, size: 22, color: look.muted),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(_isFinal ? 'Final test' : '${capitalized(noun)} $section test',
                  style: TextStyle(color: look.ink, fontSize: 17, height: 1.35, fontWeight: FontWeight.w600)),
                Text(line, style: TextStyle(color: look.muted, fontSize: 14, height: 1.35)),
              ])),
              Icon(_state.open ? Icons.expand_less : Icons.expand_more, size: 24, color: look.muted),
            ]),
          ),
        )),
        if (_state.open) ...[
          Divider(height: 1, thickness: 1, color: look.line),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
            child: DefaultTextStyle.merge(
              style: TextStyle(color: look.ink, fontSize: 16, height: 1.5),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children:
                run != null ? _question(look, run) : result != null ? _result(look, result, gate) : _rules(look, locked, best, last, gate)),
            ),
          ),
        ],
      ]),
    );
  }

  List<Widget> _rules(Look look, bool locked, int? best, List<ExerciseResult> last, Widget? gate) {
    final rules = TestRules.of(widget.script, widget.section);
    final right = last.fold(0, (sum, one) => sum + one.right), count = last.fold(0, (sum, one) => sum + one.count);
    return [
      if (gate != null) ...[gate, SizedBox(height: last.isEmpty ? 4 : 16)],
      if (last.isEmpty) ...[if (gate == null) ScoreLine(null, rules.count, rules.pass)] else ...[
        Text('Last attempt: $right of $count', style: const TextStyle(fontWeight: FontWeight.w600)),
        ScoreLine(right, count, TestRules.passOf(count, widget.section)),
      ],
      const SizedBox(height: 10),
      Text('${rules.count} questions  ·  ${rules.time.inMinutes} minutes', style: TextStyle(color: look.muted, fontSize: 15)),
      const SizedBox(height: 14),
      StudyButton(key: _details, best == null ? 'Start ${_isFinal ? 'final test' : 'test'}' : 'Take it again', locked ? null : _start),
    ];
  }

  List<Widget> _question(Look look, RunningTest run) {
    final item = run.items[run.at];
    final last = run.at == run.items.length - 1;
    final left = run.left;
    return [
      Row(children: [
        Expanded(child: Text('Question ${run.at + 1} of ${run.items.length}', style: TextStyle(color: look.muted, fontSize: 14))),
        if (run.paused) Padding(padding: const EdgeInsets.only(right: 4),
          child: Icon(Icons.pause, size: 16, color: look.muted, semanticLabel: 'Clock stopped')),
        if (left != null) Text(
          _time(left),
          semanticsLabel: '${left.inMinutes} minutes left',
          style: TextStyle(color: run.paused ? look.muted : left.inMinutes < 2 ? look.wrong : look.ink, fontSize: 16, fontWeight: FontWeight.w600,
            fontFeatures: const [FontFeature.tabularFigures()])),
      ]),
      const SizedBox(height: 8),
      LinearProgressIndicator(value: (run.at + 1) / run.items.length, minHeight: 4,
        backgroundColor: look.accent.withValues(alpha: .18), valueColor: AlwaysStoppedAnimation(look.accent)),
      const SizedBox(height: 4),
      // The name of the task on the paper sheet that is solved in the same way.
      if (!_isFinal && item.question.likeSheet) Padding(padding: const EdgeInsets.only(top: 8),
        child: Text(likeText(lessonOf(widget.script, item.question.lesson).worksheetLabel, item.question.sheetParts), style: TextStyle(color: look.muted, fontSize: 14))),
      const SizedBox(height: 10),
      QuestionView(item, key: ValueKey('${identityHashCode(run)}:${run.at}'), checked: run.checked,
        pad: _state.pads.putIfAbsent(item, PadState.new),
        // The theory helps before the answer. After it stands the explanation.
        help: run.checked ? null : _TheoryBox.of(widget.script, item.question),
        onSubmitted: _isFinal ? null : _check,
        onWrite: _checking ? null : () => _write(run, item),
        onAnswer: (answer) {
          if (_state.run != run) return;
          setState(() => item.answer = answer);
          _store();
        }),
      if (run.checked && !toCheck(item)) _Box(item.correct ? look.done : look.wrong, Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Semantics(liveRegion: true, child: MathText(
          item.correct ? 'Correct' : item.question.isTyped ? 'Not quite. The answer is ${item.question.solution}.' : 'Not quite',
          style: TextStyle(color: item.correct ? look.done : look.wrong, fontSize: 16, fontWeight: FontWeight.w700))),
        const SizedBox(height: 4),
        if (item.question.program != null) ..._program(look, item),
        MathText(item.question.explanation, style: TextStyle(color: look.ink, fontSize: 16, height: 1.5)),
      ])),
      const SizedBox(height: 14),
      if (_isFinal) Row(spacing: 12, children: [
        Expanded(child: StudyButton('Previous', run.at == 0 ? null : () => _goTo(run.at - 1), primary: false)),
        Expanded(child: StudyButton(last ? 'Hand in' : 'Next', last ? _handIn : () => _goTo(run.at + 1))),
      ])
      else KeyedSubtree(key: _explanation, child: run.checked
        ? StudyButton(last ? 'See result' : 'Next question', last ? _finish : () => _goTo(run.at + 1))
        : StudyButton(_checking ? 'Checking…' : 'Check answer', item.answered && !_checking ? _check : null)),
      if (!last || !_isFinal && !run.checked) ...[
        const SizedBox(height: 12),
        StudyButton('End test', () => _handIn(early: true), color: look.danger),
      ],
    ];
  }

  // How a program did, and one that is right.
  List<Widget> _program(Look look, TestItem item) => [
    const SizedBox(height: 6),
    if (item.answered) CodeResultView(item.question.program!.check(item.answer!)),
    Text(item.correct ? 'Another solution' : 'A right solution', style: TextStyle(color: look.done, fontSize: 15, fontWeight: FontWeight.w600)),
    const SizedBox(height: 6),
    CodeBox(item.question.solution),
    const SizedBox(height: 10),
  ];

  List<Widget> _result(Look look, List<TestItem> items, Widget? gate) {
    final rules = TestRules.forQuestions(items.map((item) => item.question), widget.section);
    final score = items.where((item) => item.correct).length;
    final passed = score >= rules.pass;
    return [
      Text(passed ? 'Passed' : 'Not passed yet', textAlign: TextAlign.center,
        style: TextStyle(color: passed ? look.done : look.wrong, fontSize: 24, height: 1.3, fontWeight: FontWeight.w700)),
      const SizedBox(height: 4),
      Text('${_state.late ? 'Time is up. ' : ''}$score of ${items.length} correct', textAlign: TextAlign.center, style: TextStyle(color: look.muted)),
      const SizedBox(height: 6),
      ScoreLine(score, items.length, rules.pass),
      const SizedBox(height: 18),
      if (gate != null) ...[gate, const SizedBox(height: 14)],
      StudyButton(passed ? 'Take it again' : 'Try again', gate == null ? _start : null, primary: !passed),
      const SizedBox(height: 12),
      StudyButton('Close test', () {
        setState(() { _state..result = null ..open = false; });
        _show();
      }, primary: passed),
    ];
  }
}

/// A question with its options, or with a field for the answer.
class QuestionView extends StatelessWidget {
  final TestItem item;
  // Shows which option is right, once the answer has been checked.
  final bool checked;
  final ValueChanged<String> onAnswer;
  final VoidCallback? onSubmitted;
  final PadState pad;
  /// Opens the editor of a program.
  final VoidCallback? onWrite;
  /// Stands below the text of the question.
  final Widget? help;
  const QuestionView(this.item, {super.key, required this.pad, this.help, this.checked = false, required this.onAnswer, this.onSubmitted, this.onWrite});

  @override
  Widget build(BuildContext context) {
    final look = Look(context);
    final question = item.question;
    final number = num.tryParse(question.solution) != null;
    final border = OutlineInputBorder(borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: checked && !item.correct ? look.wrong : look.accent, width: 2));
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Semantics(header: true, child: MathText(question.text,
        style: TextStyle(color: look.ink, fontSize: 20, height: 1.4, fontWeight: FontWeight.w600))),
      ?help,
      if (question.code case final code?) ...[const SizedBox(height: 14), CodeBox(code)],
      if (question.diagram case final diagram?) ...[const SizedBox(height: 14), DiagramView(diagram)],
      if (question.figure case final figure?) ...[const SizedBox(height: 14), FigureView(figure)],
      if (question.program case final task?) ...[
        const SizedBox(height: 4),
        TaskDetails(task),
        const SizedBox(height: 16),
        Text(item.answered ? 'Your program' : 'The beginning is already there', style: TextStyle(color: look.muted)),
        const SizedBox(height: 6),
        CodeBox(item.answered ? item.answer! : task.start),
        if (!checked) ...[const SizedBox(height: 12), StudyButton(item.answered ? 'Keep writing' : 'Write the program', onWrite, primary: !item.answered)],
      ],
      const SizedBox(height: 10),
      if (TruthTable.of(question) case final table?) ...[TruthTablePad(table, pad, checked: checked), const SizedBox(height: 4)],
      if (question.program == null) ...[NotePad(pad), const SizedBox(height: 10)],
      if (question.program != null) const SizedBox.shrink()
      else if (question.isTyped) ...[
        Text('Your answer', style: TextStyle(color: look.muted)),
        const SizedBox(height: 6),
        TextFormField(
          initialValue: item.answer,
          readOnly: checked,
          autocorrect: false, enableSuggestions: false,
          keyboardType: number ? const TextInputType.numberWithOptions(signed: true, decimal: true) : TextInputType.text,
          textInputAction: TextInputAction.done,
          style: TextStyle(color: look.ink, fontSize: 18),
          decoration: InputDecoration(filled: true, fillColor: look.selected,
            enabledBorder: border, focusedBorder: border, border: border),
          onChanged: onAnswer,
          onFieldSubmitted: (_) => onSubmitted?.call(),
        ),
      ] else
        for (final option in item.options) _option(look, option),
    ]);
  }

  Widget _option(Look look, String option) {
    final on = item.answer == option;
    final good = checked && option == item.question.solution, bad = checked && on && !good;
    final chosen = good || on && !checked;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(button: true, selected: on, child: Material(
        color: bad ? look.wrongBackground : good ? look.doneBackground : chosen ? look.selected : look.background,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: bad || chosen
          ? BorderSide(color: bad ? look.wrong : good ? look.done : look.accent, width: 2) : BorderSide(color: look.outline)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: checked ? null : () => onAnswer(option),
          child: ConstrainedBox(constraints: const BoxConstraints(minHeight: 56), child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(children: [
              Expanded(child: MathText(option, style: TextStyle(color: look.ink, fontSize: 17, height: 1.35))),
              if (good || bad) Padding(padding: const EdgeInsets.only(left: 12), child: Text(good ? 'Correct' : 'Your answer',
                style: TextStyle(color: good ? look.done : look.wrong, fontSize: 14, fontWeight: FontWeight.w600))),
            ]),
          )),
        ),
      )),
    );
  }
}

/// A box in the colour of what it says.
class _Box extends StatelessWidget {
  final Color color;
  final Widget child;
  final VoidCallback? onTap;
  const _Box(this.color, this.child, {this.onTap});
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(top: 14), child: Material(
    color: color.withValues(alpha: .1),
    shape: RoundedRectangleBorder(side: BorderSide(color: color), borderRadius: BorderRadius.circular(10)),
    clipBehavior: Clip.antiAlias,
    child: InkWell(onTap: onTap, child: Padding(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10), child: child)),
  ));
}

/// Leads to a title of the script: the theory that helps with a question, or the next concept.
class _TheoryBox extends StatelessWidget {
  final Script script;
  final String title;
  final Lesson lesson;
  final String? block;
  const _TheoryBox(this.script, {required this.lesson, required this.title, required this.block});
  factory _TheoryBox.of(Script script, Question question) {
    final (:lesson, :title, :block) = placeOf(script, question);
    return _TheoryBox(script, lesson: lesson, title: title, block: block);
  }
  @override
  Widget build(BuildContext context) {
    final look = Look(context);
    return Semantics(button: true, child: _Box(look.accent,
      onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => ReadingScreen(script, review: lesson.number, reviewBlock: block))),
      Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(spacing: 8, children: [
            Icon(Icons.menu_book_outlined, size: 18, color: look.accent),
            Flexible(child: Text('Theory that helps', style: TextStyle(color: look.accent, fontSize: 15, height: 1.35, fontWeight: FontWeight.w700))),
          ]),
          const SizedBox(height: 2),
          MathText(title, style: TextStyle(color: look.ink, fontSize: 15, height: 1.35)),
        ])),
        Icon(Icons.chevron_right, size: 22, color: look.muted),
      ])));
  }
}

/// Why the test of a sheet is closed: how many of its [count] concepts and worked examples are green.
class _ConceptGate extends StatelessWidget {
  final int green, count;
  const _ConceptGate(this.green, this.count);
  @override
  Widget build(BuildContext context) {
    final look = Look(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text('$green of $count are green', style: const TextStyle(fontWeight: FontWeight.w600)),
      const SizedBox(height: 8),
      LinearProgressIndicator(value: green / count, minHeight: 10, borderRadius: BorderRadius.circular(5),
        backgroundColor: look.accent.withValues(alpha: .18), valueColor: AlwaysStoppedAnimation(look.done)),
    ]);
  }
}

/// A score as a line, with a flag at the number that is needed to pass. Without a score the line is empty.
class ScoreLine extends StatelessWidget {
  final int? right;
  final int count, pass;
  const ScoreLine(this.right, this.count, this.pass, {super.key});
  @override
  Widget build(BuildContext context) {
    final look = Look(context), right = this.right, small = TextStyle(color: look.muted, fontSize: 14, height: 1.35);
    return Semantics(
      label: '${right == null ? '' : '$right of $count right, '}$pass of $count to pass', excludeSemantics: true,
      child: LayoutBuilder(builder: (context, box) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        CustomPaint(size: const Size.fromHeight(36), painter: _ScorePainter((right ?? 0) / count, pass / count,
          track: look.accent.withValues(alpha: .18), fill: (right ?? 0) >= pass ? look.done : look.wrong, flag: look.done)),
        Stack(clipBehavior: Clip.none, children: [
          SizedBox(width: double.infinity, child: Text(right == null ? '' : '$right right', style: small)),
          Positioned(left: box.maxWidth * pass / count, child: FractionalTranslation(translation: const Offset(-.5, 0),
            child: Text('$pass to pass', style: small.copyWith(color: look.done)))),
        ]),
      ])),
    );
  }
}

class _ScorePainter extends CustomPainter {
  final double score, goal;
  final Color track, fill, flag;
  const _ScorePainter(this.score, this.goal, {required this.track, required this.fill, required this.flag});
  @override
  void paint(Canvas canvas, Size size) {
    void line(double share, Color color) => canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(0, 21, size.width * share, 10), const Radius.circular(5)), Paint()..color = color);
    line(1, track);
    if (score > 0) line(score, fill);
    final x = size.width * goal, pen = Paint()..color = flag..style = PaintingStyle.stroke..strokeWidth = 2..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round;
    canvas.drawLine(Offset(x, 34), Offset(x, 3), pen);
    canvas.drawPath(Path()..moveTo(x, 3)..lineTo(x + 12, 3)..lineTo(x + 9, 7.5)..lineTo(x + 12, 12)..lineTo(x, 12), pen);
  }
  @override
  bool shouldRepaint(_ScorePainter old) => old.score != score || old.goal != goal || old.track != track || old.fill != fill || old.flag != flag;
}

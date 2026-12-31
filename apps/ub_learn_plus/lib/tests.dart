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
    setState(() {});
    widget.onScore();
    if (!late) _show();
  }

  void _write(RunningTest run, TestItem item) {
    final lesson = placeOf(widget.script, item.question).lesson;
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
    final locked = !started || _isFinal && !passed && run == null && result == null && !CourseSteps(store, script).tests;
    final best = bestScore(store, _course, section);
    final last = started && run == null && result == null ? ExerciseResult.last(store, script, section) : const <ExerciseResult>[];
    final noun = sectionNoun(_course);
    final line = run != null ? 'Running, question ${run.at + 1} of ${run.items.length}'
      : !started ? 'Press “Start reading” to take this test'
      : locked ? 'Opens after all ${script.sheets.length} $noun tests'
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
                run != null ? _question(look, run) : result != null ? _result(look, result) : _rules(look, locked, best, last)),
            ),
          ),
        ],
      ]),
    );
  }

  List<Widget> _rules(Look look, bool locked, int? best, List<ExerciseResult> last) {
    final rules = TestRules.of(widget.script, widget.section);
    final lessons = widget.script.sheets[_isFinal ? 0 : [for (var i = 0; i < widget.script.sheets.length; i++) widget.script.numberOf(i)].indexOf(widget.section!)].lessons.length;
    Widget row(String name, String value) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(name, style: TextStyle(color: look.muted)),
        const SizedBox(width: 16),
        Expanded(child: Text(value, textAlign: TextAlign.end, style: const TextStyle(fontWeight: FontWeight.w500))),
      ]),
    );
    return [
      if (last.isNotEmpty) ...[
        Text('Your last result: ${last.fold(0, (sum, one) => sum + one.right)} of ${last.fold(0, (sum, one) => sum + one.count)} correct',
          style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
        _ExerciseResults(widget.script, last),
        Divider(height: 25, thickness: 1, color: look.line),
      ],
      row('Minimum to pass', rules.passText),
      row('Questions', _isFinal ? '${rules.count}, from all ${widget.script.sheets.length} ${sectionNoun(_course)}s'
        : questions[_course.id]!.first.likeSheet ? '${rules.count}, all parts of the sheet' : '${rules.count}, from all $lessons topics'),
      row('Time limit', '${rules.time.inMinutes} minutes'),
      row('Attempts', 'No limit'),
      row('Explanations', _isFinal ? 'Only at the end' : 'After each question'),
      Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(
        'When the time is up, the test is handed in as it is. The clock keeps running if you leave the app. ${_isFinal
          ? 'You can change any answer until you hand the test in.' : 'It stops while you read an explanation.'}',
        style: TextStyle(color: look.muted, fontSize: 15))),
      const SizedBox(height: 4),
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
      // Leads to the part of the script that helps, after the name of the task on the paper sheet that is solved in the same way.
      _RereadLink(widget.script, item.question, like: !_isFinal && item.question.likeSheet),
      const SizedBox(height: 6),
      QuestionView(item, key: ValueKey('${identityHashCode(run)}:${run.at}'), checked: run.checked,
        pad: _state.pads.putIfAbsent(item, PadState.new),
        onSubmitted: _isFinal ? null : _check,
        onWrite: _checking ? null : () => _write(run, item),
        onAnswer: (answer) {
          if (_state.run != run) return;
          setState(() => item.answer = answer);
          _store();
        }),
      if (run.checked && !toCheck(item)) ...[
        const SizedBox(height: 14),
        Semantics(liveRegion: true, child: MathText(
          item.correct ? 'Correct' : item.question.isTyped ? 'Not quite. The answer is ${item.question.solution}.' : 'Not quite',
          style: TextStyle(color: item.correct ? look.done : look.wrong, fontSize: 16, fontWeight: FontWeight.w600))),
        const SizedBox(height: 6),
        if (item.question.program != null) ..._program(look, item),
        MathText(item.question.explanation, style: TextStyle(color: look.ink, fontSize: 16, height: 1.5)),
        _RereadLink(widget.script, item.question),
        if (_helpFor(run.items, run.at) case final figure?) ...[const SizedBox(height: 6), FigureView(figure)],
      ],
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

  // The drawing for the answer of a question. The same one is not shown again for the next questions.
  Figure? _helpFor(List<TestItem> items, int at) {
    final figure = figureOf(widget.script, items[at].question);
    return items.take(at).any((item) => figureOf(widget.script, item.question) == figure) ? null : figure;
  }

  List<Widget> _result(Look look, List<TestItem> items) {
    final rules = TestRules.forQuestions(items.map((item) => item.question), widget.section);
    final right = items.where((item) => item.correct).toList();
    final wrong = items.where((item) => !item.correct).toList();
    final score = right.length;
    final passed = score >= rules.pass;
    final small = TextStyle(color: look.ink, fontSize: 15, height: 1.45);
    return [
      Text(passed ? 'Passed' : 'Not passed yet', textAlign: TextAlign.center,
        style: TextStyle(color: passed ? look.done : look.wrong, fontSize: 24, height: 1.3, fontWeight: FontWeight.w700)),
      const SizedBox(height: 4),
      Text('${_state.late ? 'Time is up. ' : ''}$score of ${items.length} correct. You need ${rules.pass} to pass.',
        textAlign: TextAlign.center, style: TextStyle(color: look.muted)),
      const SizedBox(height: 18),
      _ExerciseResults(widget.script, ExerciseResult.of(items)),
      for (final (i, item) in wrong.indexed) ...[
        Divider(height: 25, thickness: 1, color: look.line),
        MathText(item.question.text, style: small.copyWith(fontSize: 16, fontWeight: FontWeight.w600)),
        if (item.question.code case final code?) ...[const SizedBox(height: 8), CodeBox(code)],
        if (item.question.diagram case final diagram?) ...[const SizedBox(height: 8), DiagramView(diagram)],
        if (item.question.figure case final figure?) ...[const SizedBox(height: 8), FigureView(figure)],
        const SizedBox(height: 6),
        if (item.question.program != null) ...[
          if (item.answered) ...[Text('You:', style: small.copyWith(color: look.wrong)), const SizedBox(height: 4), CodeBox(item.answer!), const SizedBox(height: 10)]
          else Text('You: no answer', style: small.copyWith(color: look.wrong)),
          ..._program(look, item),
        ] else ...[
          MathText(item.answered ? 'You: ${item.answer}' : 'You: no answer', style: small.copyWith(color: look.wrong)),
          const SizedBox(height: 2),
          MathText('Answer: ${item.question.solution}', style: small.copyWith(color: look.done)),
          const SizedBox(height: 6),
        ],
        MathText(item.question.explanation, style: small),
        _RereadLink(widget.script, item.question),
        if (_helpFor(wrong, i) case final figure?) ...[const SizedBox(height: 4), FigureView(figure)],
      ],
      if (right.isNotEmpty) ...[
        Divider(height: 25, thickness: 1, color: look.line),
        Text('Answered correctly', style: TextStyle(color: look.done, fontWeight: FontWeight.w600)),
        for (final item in right) ...[
          const SizedBox(height: 10),
          MathText(item.question.text, style: small),
          _RereadLink(widget.script, item.question),
        ],
      ],
      const SizedBox(height: 10),
      StudyButton(passed ? 'Take it again' : 'Try again', _start, primary: !passed),
      const SizedBox(height: 12),
      StudyButton('Close test', () {
        setState(() { _state..result = null ..open = false; });
        _show();
      }, primary: passed),
    ];
  }
}

/// All exercises of a test that has ended: red ones must be visited again, yellow ones went
/// okay and green ones are mastered. A tap opens the exercise.
class _ExerciseResults extends StatelessWidget {
  final Script script;
  final List<ExerciseResult> all;
  const _ExerciseResults(this.script, this.all);
  @override
  Widget build(BuildContext context) {
    final look = Look(context);
    void open(ExerciseResult one) => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => ReadingScreen(script, review: one.lesson)));
    BoxDecoration box(Color color) => BoxDecoration(color: color.withValues(alpha: .14),
      border: Border.all(color: color), borderRadius: BorderRadius.circular(8));
    // What needs work has a name and a score, the rest is only a number.
    Widget row(ExerciseResult one, Color color) => Padding(padding: const EdgeInsets.only(bottom: 8), child: Semantics(button: true, child: InkWell(
      onTap: () => open(one), borderRadius: BorderRadius.circular(8),
      child: Container(
        constraints: const BoxConstraints(minHeight: 52), decoration: box(color),
        padding: const EdgeInsets.fromLTRB(12, 9, 6, 9),
        child: Row(children: [
          Expanded(child: Text('${lessonOf(script, one.lesson).shown}  ${lessonOf(script, one.lesson).title}', style: const TextStyle(fontSize: 15, height: 1.35, fontWeight: FontWeight.w600))),
          const SizedBox(width: 10),
          Text('${one.right} of ${one.count}', style: TextStyle(color: color, fontSize: 15, fontWeight: FontWeight.w600)),
          Icon(Icons.chevron_right, size: 22, color: look.muted),
        ]),
      ),
    )));
    Widget number(ExerciseResult one, Color color) => Semantics(button: true, child: InkWell(
      onTap: () => open(one), borderRadius: BorderRadius.circular(8),
      child: Container(constraints: const BoxConstraints(minWidth: 52, minHeight: 44), decoration: box(color), padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Center(widthFactor: 1, heightFactor: 1, child: Text(lessonOf(script, one.lesson).shown, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)))),
    ));
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (final mastery in Mastery.values)
        if (all.where((one) => one.mastery == mastery).toList() case final own when own.isNotEmpty)
          if (look.of(mastery) case final color) Padding(padding: const EdgeInsets.only(bottom: 12), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
              const SizedBox(width: 8),
              Expanded(child: Semantics(header: true, child: Text('${mastery.label} (${own.length})', style: TextStyle(color: color, fontSize: 16, fontWeight: FontWeight.w700)))),
            ]),
            const SizedBox(height: 8),
            if (mastery == Mastery.again || mastery == Mastery.okay) for (final one in own) row(one, color)
            else Wrap(spacing: 8, runSpacing: 8, children: [for (final one in own) number(one, color)]),
          ])),
    ]);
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
  const QuestionView(this.item, {super.key, required this.pad, this.checked = false, required this.onAnswer, this.onSubmitted, this.onWrite});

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
        color: bad ? look.wrongBackground : chosen ? look.selected : look.background,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: bad || chosen
          ? BorderSide(color: bad ? look.wrong : look.accent, width: 2) : BorderSide(color: look.outline)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: checked ? null : () => onAnswer(option),
          child: ConstrainedBox(constraints: const BoxConstraints(minHeight: 56), child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(children: [
              Expanded(child: MathText(option, style: TextStyle(color: look.ink, fontSize: 17, height: 1.35))),
              if (good || bad) Padding(padding: const EdgeInsets.only(left: 12), child: Text(good ? 'Correct' : 'Your answer',
                style: TextStyle(color: good ? look.accent : look.wrong, fontSize: 14, fontWeight: FontWeight.w600))),
            ]),
          )),
        ),
      )),
    );
  }
}

/// Leads to the part of the script that answers a question.
class _RereadLink extends StatelessWidget {
  final Script script;
  final Question question;
  final bool like;
  const _RereadLink(this.script, this.question, {this.like = false});
  @override
  Widget build(BuildContext context) {
    final accent = Look(context).accent;
    final (:lesson, :title, :block) = placeOf(script, question);
    return Align(alignment: Alignment.centerLeft, child: TextButton(
      onPressed: () => Navigator.push(context,
        MaterialPageRoute<void>(builder: (_) => ReadingScreen(script, review: lesson.number, reviewBlock: block))),
      style: TextButton.styleFrom(foregroundColor: accent, padding: EdgeInsets.zero, minimumSize: const Size(48, 48)),
      child: Row(mainAxisSize: MainAxisSize.min, spacing: 8, children: [
        Icon(Icons.menu_book_outlined, size: 18, color: accent),
        Flexible(child: MathText(like ? '${likeText(lesson.worksheetLabel, question.sheetParts)} · $title' : title, style: TextStyle(color: accent, fontSize: 15, height: 1.35, fontWeight: FontWeight.w600))),
      ]),
    ));
  }
}

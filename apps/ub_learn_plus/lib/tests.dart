import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ub_content/ub_content.dart';
import 'package:ub_ui/ub_ui.dart';
import 'course_view.dart';
import 'look.dart';
import 'progress.dart';
import 'reader.dart';

String _testName(Script script, int? section) =>
  section == null ? 'Final test' : '${capitalized(sectionNoun(script.course))} $section test';

void _reread(BuildContext context, Script script, Question question) => Navigator.push(context,
  MaterialPageRoute<void>(builder: (_) => ReadingScreen(script, review: question.lesson)));

Future<bool> _confirm(BuildContext context, String title, String text, {required String yes, required String no}) async =>
  await showDialog<bool>(context: context, builder: (context) => AlertDialog(
    title: Text(title), content: Text(text),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context, false), child: Text(no)),
      TextButton(onPressed: () => Navigator.pop(context, true), child: Text(yes)),
    ],
  )) ?? false;

/// What a test is about and what it takes to pass, before it starts.
class TestDetailsScreen extends StatefulWidget {
  final Script script;
  // The number of a sheet, unit or lecture. Null for the final test.
  final int? section;
  const TestDetailsScreen(this.script, this.section, {super.key});
  @override
  State<TestDetailsScreen> createState() => _TestDetailsScreenState();
}

class _TestDetailsScreenState extends State<TestDetailsScreen> with FreshResults {
  void _start(SharedPreferences prefs, RunningFinal? running) {
    final TestDetailsScreen(:script, :section) = widget;
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => section == null
      ? FinalTestScreen(script, prefs, running ?? RunningFinal.start(prefs, script))
      : SheetTestScreen(script, section)));
  }

  @override
  Widget build(BuildContext context) {
    final look = Look(context);
    final TestDetailsScreen(:script, :section) = widget;
    final prefs = this.prefs;
    if (prefs == null) return const StudyPage(children: []);
    final course = script.course;
    final rules = TestRules.of(section);
    final noun = sectionNoun(course);
    final best = bestScore(prefs, course, section);
    final steps = CourseSteps(prefs, script);
    final running = section == null ? RunningFinal.load(prefs, course) : null;
    final locked = section == null && !steps.tests && !steps.finalTest && running == null;
    final sheet = section == null ? null
      : script.sheets[[for (var i = 0; i < script.sheets.length; i++) script.numberOf(i)].indexOf(section)];
    Widget row(String name, String value) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(name, style: TextStyle(color: look.muted)),
        const SizedBox(width: 16),
        Expanded(child: Text(value, textAlign: TextAlign.end, style: const TextStyle(fontWeight: FontWeight.w500))),
      ]),
    );
    Widget heading(String text) => Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 6),
      child: Text(text, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
    );
    return StudyPage(
      top: CountRing(best ?? 0, rules.count, 'correct in your best attempt'),
      buttons: [
        StudyButton(
          locked ? 'Opens after all ${steps.sections} $noun tests'
            : running == null ? best == null ? 'Start ${section == null ? 'final test' : 'test'}' : 'Take it again'
            : running.left > Duration.zero ? 'Continue, ${(running.left.inSeconds / 60).ceil()} min left' : 'Time is up. See result',
          locked ? null : () => _start(prefs, running)),
      ],
      children: [
        PageHeading(_testName(script, section), sheet?.title ?? course.title),
        const SizedBox(height: 18),
        RowBox([
          row('Minimum to pass', rules.passText),
          row('Questions', section == null ? '${rules.count}, from all ${steps.sections} ${noun}s' : '${rules.count}'),
          row('Time limit', rules.time == null ? 'None' : '${rules.time!.inMinutes} minutes'),
          row('Attempts', 'No limit'),
          row('Explanations', section == null ? 'Only at the end' : 'After each question'),
          row('Best score', best == null ? 'Not taken yet'
            : '$best of ${rules.count}, ${testPassed(prefs, course, section) ? 'passed' : 'not passed'}'),
        ]),
        if (sheet == null) ...[
          heading('Before you start'),
          Text('The clock keeps running if you leave the app. You can change any answer until you hand the test in.',
            style: TextStyle(color: look.muted)),
        ] else ...[
          heading('What it covers'),
          for (final lesson in sheet.lessons)
            Padding(padding: const EdgeInsets.only(bottom: 4),
              child: Text('${lesson.number}  ${lesson.title}', style: TextStyle(color: look.muted))),
        ],
      ],
    );
  }
}

/// A question with its options, or with a field for the answer.
class QuestionView extends StatelessWidget {
  final TestItem item;
  // Shows which option is right, once the answer has been checked.
  final bool checked;
  final ValueChanged<String> onAnswer;
  final VoidCallback? onSubmitted;
  const QuestionView(this.item, {super.key, this.checked = false, required this.onAnswer, this.onSubmitted});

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
      const SizedBox(height: 20),
      if (question.isTyped) ...[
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

class _RereadLink extends StatelessWidget {
  final Script script;
  final Question question;
  const _RereadLink(this.script, this.question);
  @override
  Widget build(BuildContext context) => Align(alignment: Alignment.centerLeft, child: TextButton(
    onPressed: () => _reread(context, script, question),
    style: TextButton.styleFrom(foregroundColor: Look(context).accent, padding: EdgeInsets.zero, minimumSize: const Size(48, 48)),
    child: Text('Reread ${question.lesson}'),
  ));
}

/// The test of one sheet: each answer is checked and explained at once.
class SheetTestScreen extends StatefulWidget {
  final Script script;
  final int section;
  const SheetTestScreen(this.script, this.section, {super.key});
  @override
  State<SheetTestScreen> createState() => _SheetTestScreenState();
}

class _SheetTestScreenState extends State<SheetTestScreen> {
  late final List<TestItem> _items = drawTest(widget.script, widget.section);
  final _scroll = ScrollController();
  int _at = 0;
  bool _checked = false;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _check() {
    if (_checked || !_items[_at].answered) return;
    FocusScope.of(context).unfocus();
    setState(() => _checked = true);
    // On a small screen the explanation would otherwise start below the edge.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      }
    });
  }

  Future<void> _next() async {
    if (_at < _items.length - 1) {
      setState(() { _at++; _checked = false; });
      _scroll.jumpTo(0);
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    await storeScore(prefs, widget.script.course, widget.section, _items.where((item) => item.correct).length);
    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute<void>(
      builder: (_) => TestResultScreen(widget.script, widget.section, _items)));
  }

  @override
  Widget build(BuildContext context) {
    final look = Look(context);
    final item = _items[_at];
    return PopScope(
      canPop: _at == 0 && !_checked,
      onPopInvokedWithResult: (popped, _) async {
        if (popped) return;
        final leave = await _confirm(context, 'Leave the test?', 'This attempt will not count.', yes: 'Leave', no: 'Stay');
        if (leave && context.mounted) Navigator.pop(context);
      },
      child: StudyPage(
        scroll: _scroll,
        top: CountRing(_at + 1, _items.length, 'questions reached'),
        buttons: [
          _checked ? StudyButton(_at < _items.length - 1 ? 'Next question' : 'See result', _next)
            : StudyButton('Check answer', item.answered ? _check : null),
        ],
        children: [
          QuestionView(item, key: ValueKey(_at), checked: _checked, onSubmitted: _check,
            onAnswer: (answer) => setState(() => item.answer = answer)),
          if (_checked) ...[
            const SizedBox(height: 14),
            Semantics(liveRegion: true, child: MathText(
              item.correct ? 'Correct' : item.question.isTyped ? 'Not quite. The answer is ${item.question.solution}.' : 'Not quite',
              style: TextStyle(color: item.correct ? look.done : look.wrong, fontSize: 16, fontWeight: FontWeight.w600))),
            const SizedBox(height: 6),
            MathText(item.question.explanation, style: TextStyle(color: look.ink, fontSize: 16, height: 1.5)),
            _RereadLink(widget.script, item.question),
          ],
        ],
      ),
    );
  }
}

/// The final test: all answers stay open until the test is handed in or time is up.
class FinalTestScreen extends StatefulWidget {
  final Script script;
  final SharedPreferences prefs;
  final RunningFinal run;
  const FinalTestScreen(this.script, this.prefs, this.run, {super.key});
  @override
  State<FinalTestScreen> createState() => _FinalTestScreenState();
}

class _FinalTestScreenState extends State<FinalTestScreen> with WidgetsBindingObserver {
  late final List<TestItem> _items = widget.run.items;
  final _scroll = ScrollController();
  late final Timer _clock;
  // Continues at the first question without an answer.
  late int _at = _items.indexWhere((item) => !item.answered).clamp(0, _items.length - 1);
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _clock = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    WidgetsBinding.instance.addPostFrameCallback((_) => _tick());
  }
  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _clock.cancel();
    _scroll.dispose();
    super.dispose();
  }
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _tick();
  }
  void _tick() {
    if (!mounted || _finished) return;
    if (widget.run.left > Duration.zero) { setState(() {}); } else { _finish(late: true); }
  }

  Future<void> _finish({bool late = false}) async {
    if (_finished) return;
    _finished = true;
    await storeScore(widget.prefs, widget.script.course, null, _items.where((item) => item.correct).length);
    await RunningFinal.clear(widget.prefs, widget.script.course);
    if (!mounted) return;
    final navigator = Navigator.of(context);
    // Closes an open question about handing in as well.
    navigator.popUntil((route) => route is PageRoute);
    unawaited(navigator.pushReplacement(MaterialPageRoute<void>(
      builder: (_) => TestResultScreen(widget.script, null, _items, late: late))));
  }

  Future<void> _handIn() async {
    final open = _items.where((item) => !item.answered).length;
    final sure = await _confirm(context, 'Hand in the test?',
      open == 0 ? 'You cannot change your answers afterwards.'
        : '$open ${open == 1 ? 'question has' : 'questions have'} no answer yet and will count as wrong.',
      yes: 'Hand in', no: 'Go back');
    if (!mounted || _finished) return;
    if (sure) { await _finish(); } else if (open > 0) { _show(_items.indexWhere((item) => !item.answered)); }
  }

  void _show(int index) {
    FocusScope.of(context).unfocus();
    setState(() => _at = index);
    _scroll.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    final look = Look(context);
    final item = _items[_at];
    final left = widget.run.left.isNegative ? Duration.zero : widget.run.left;
    final last = _at == _items.length - 1;
    return StudyPage(
      scroll: _scroll,
      top: CountRing(_at + 1, _items.length, 'questions reached'),
      corner: Text('${left.inMinutes}:${(left.inSeconds % 60).toString().padLeft(2, '0')}',
        semanticsLabel: '${left.inMinutes} minutes left',
        style: TextStyle(color: left.inMinutes < 5 ? look.wrong : look.ink, fontSize: 16, fontWeight: FontWeight.w600,
          fontFeatures: const [FontFeature.tabularFigures()])),
      buttons: [
        Row(spacing: 12, children: [
          Expanded(child: StudyButton('Previous', _at == 0 ? null : () => _show(_at - 1), primary: false)),
          Expanded(child: StudyButton(last ? 'Hand in' : 'Next', last ? _handIn : () => _show(_at + 1))),
        ]),
      ],
      children: [
        QuestionView(item, key: ValueKey(_at), onAnswer: (answer) {
          if (_finished) return;
          setState(() => item.answer = answer);
          unawaited(widget.run.store(widget.prefs, widget.script.course));
        }),
      ],
    );
  }
}

/// The score, and every mistake with its explanation.
class TestResultScreen extends StatelessWidget {
  final Script script;
  final int? section;
  final List<TestItem> items;
  final bool late;
  const TestResultScreen(this.script, this.section, this.items, {super.key, this.late = false});

  @override
  Widget build(BuildContext context) {
    final look = Look(context);
    final rules = TestRules.of(section);
    final score = items.where((item) => item.correct).length;
    final passed = score >= rules.pass;
    final mistakes = items.where((item) => !item.correct).toList();
    final small = TextStyle(color: look.ink, fontSize: 15, height: 1.45);
    void again() async {
      final prefs = await SharedPreferences.getInstance();
      if (!context.mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute<void>(builder: (_) => section == null
        ? FinalTestScreen(script, prefs, RunningFinal.start(prefs, script)) : SheetTestScreen(script, section!)));
    }
    // Leads to the course from everywhere, also from the reading page.
    void course() => Navigator.pushAndRemoveUntil(context,
      MaterialPageRoute<void>(builder: (_) => CourseScreen(script)), (route) => route.isFirst);
    return StudyPage(
      top: CountRing(score, items.length, 'correct'),
      buttons: [
        if (passed) StudyButton('See course progress', course),
        StudyButton(passed ? 'Take it again' : 'Try again', again, primary: !passed),
        if (!passed) StudyButton('See course progress', course, primary: false),
      ],
      children: [
        Text(passed ? 'Passed' : 'Not passed yet', textAlign: TextAlign.center,
          style: TextStyle(color: passed ? look.done : look.wrong, fontSize: 24, height: 1.3, fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        Text('${late ? 'Time is up. ' : ''}$score of ${items.length} correct. You need ${rules.pass} to pass.',
          textAlign: TextAlign.center, style: TextStyle(color: look.muted)),
        const SizedBox(height: 20),
        if (mistakes.isNotEmpty) RowBox([
          for (final item in mistakes) Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              MathText(item.question.text, style: small.copyWith(fontSize: 16, fontWeight: FontWeight.w600)),
              if (item.question.code case final code?) ...[const SizedBox(height: 8), CodeBox(code)],
              const SizedBox(height: 6),
              MathText(item.answered ? 'You: ${item.answer}' : 'You: no answer', style: small.copyWith(color: look.wrong)),
              const SizedBox(height: 2),
              MathText('Answer: ${item.question.solution}', style: small.copyWith(color: look.done)),
              const SizedBox(height: 6),
              MathText(item.question.explanation, style: small),
              _RereadLink(script, item.question),
            ]),
          ),
        ]),
      ],
    );
  }
}

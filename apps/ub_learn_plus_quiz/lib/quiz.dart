import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart' as tex;
import 'package:ub_content/ub_content.dart';
import 'package:ub_ui/ub_ui.dart';

import 'questions.dart';
import 'quiz_store.dart';

// Quiz page for one course. Deliberately has no progress bar: only the question
// number and the current card are shown.
class QuizScreen extends StatefulWidget {
  final Course course;
  const QuizScreen(this.course, {super.key});
  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  late final List<QuizQuestion> _questions = questionsFor(widget.course);
  Map<String, String> _answers = {};
  int _index = 0;
  bool _revealed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final loaded = await loadAnswers(widget.course);
    if (!mounted) return;
    setState(() {
      _answers = loaded;
      _index = _firstOpen();
    });
  }

  // Resume at the first question not yet marked as known.
  int _firstOpen() {
    final i = _questions.indexWhere((q) => _answers[q.id] != gotVerdict);
    return i < 0 ? 0 : i;
  }

  bool get _finished => _index >= _questions.length;

  void _go(int index) => setState(() {
    _index = index.clamp(0, _questions.length);
    _revealed = false;
  });

  Future<void> _mark(String verdict) async {
    _answers[_questions[_index].id] = verdict;
    await saveAnswers(widget.course, _answers);
    _go(_index + 1);
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? const Color(0xffeeeeee) : const Color(0xff152332);
    final muted = dark ? const Color(0xffa3adb8) : const Color(0xff5b6875);
    final accent = dark ? const Color(0xff38bdf8) : const Color(0xff0369a1);
    final done = dark ? const Color(0xff4ade80) : const Color(0xff15803d);
    final panel = dark ? const Color(0xff15191e) : Colors.white;
    final foreground = dark ? Colors.black : Colors.white;
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(8));

    if (_questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.course.title)),
        body: Center(child: Text('Quiz coming soon', style: TextStyle(color: muted, fontSize: 16))),
      );
    }

    final gotCount = _questions.where((q) => _answers[q.id] == gotVerdict).length;

    Widget body;
    Widget bottom;

    if (_finished) {
      body = Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.check_circle, color: done, size: 56),
          const SizedBox(height: 16),
          Text('$gotCount of ${_questions.length} solved',
            style: TextStyle(color: ink, fontSize: 22, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text('Questions marked "Review again" come back when you reopen the quiz.',
            textAlign: TextAlign.center, style: TextStyle(color: muted, fontSize: 14)),
        ]),
      );
      bottom = Row(children: [
        Expanded(child: OutlinedButton(
          onPressed: () => _go(_firstOpen()),
          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48), shape: shape),
          child: const Text('Review again'),
        )),
        const SizedBox(width: 12),
        Expanded(child: FilledButton(
          onPressed: () => Navigator.pop(context),
          style: FilledButton.styleFrom(
            backgroundColor: accent, foregroundColor: foreground,
            minimumSize: const Size(0, 48), shape: shape,
          ),
          child: const Text('Back to courses'),
        )),
      ]);
    } else {
      final question = _questions[_index];
      final solution = question.solution;
      final verdict = _answers[question.id];

      body = ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(8)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text('${question.id} · ${question.topic}'.toUpperCase(),
                style: TextStyle(color: accent, fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 1.0)),
              const SizedBox(height: 12),
              MathText(question.text, style: TextStyle(fontFamily: stixFont, color: ink, fontSize: 18, height: 1.65)),
              if (verdict != null) ...[
                const SizedBox(height: 12),
                Text(verdict == gotVerdict ? 'Marked: Got it' : 'Marked: Review again',
                  style: TextStyle(color: verdict == gotVerdict ? done : muted, fontSize: 13)),
              ],
            ]),
          ),
          if (_revealed && solution != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(8)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Solution', style: TextStyle(color: ink, fontFamily: stixFont, fontSize: 19, fontWeight: FontWeight.w800)),
                for (final step in solution.steps) ...[
                  const SizedBox(height: 12),
                  MathText(step.text, style: TextStyle(fontFamily: stixFont, color: ink, fontSize: 16, height: 1.65)),
                  if (step.math.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: tex.Math.tex(step.math,
                        mathStyle: tex.MathStyle.display,
                        textStyle: TextStyle(fontSize: 19, color: ink)),
                    ),
                  ],
                ],
              ]),
            ),
          ],
        ],
      );

      final navigation = Row(children: [
        TextButton(
          onPressed: _index == 0 ? null : () => _go(_index - 1),
          child: const Text('Previous'),
        ),
        const Spacer(),
        TextButton(
          onPressed: () => _go(_index + 1),
          child: const Text('Skip'),
        ),
      ]);

      bottom = Column(mainAxisSize: MainAxisSize.min, children: [
        if (!_revealed || solution == null)
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => setState(() => _revealed = true),
              style: FilledButton.styleFrom(
                backgroundColor: accent, foregroundColor: foreground,
                minimumSize: const Size(0, 48), shape: shape,
              ),
              child: const Text('Show solution'),
            ),
          )
        else
          Row(children: [
            Expanded(child: OutlinedButton(
              onPressed: () => _mark(reviewVerdict),
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48), shape: shape),
              child: const Text('Review again'),
            )),
            const SizedBox(width: 12),
            Expanded(child: FilledButton(
              onPressed: () => _mark(gotVerdict),
              style: FilledButton.styleFrom(
                backgroundColor: done, foregroundColor: foreground,
                minimumSize: const Size(0, 48), shape: shape,
              ),
              child: const Text('Got it'),
            )),
          ]),
        navigation,
      ]);
    }

    return Scaffold(
      backgroundColor: dark ? Colors.black : const Color(0xfff2f4f6),
      appBar: AppBar(
        backgroundColor: dark ? Colors.black : const Color(0xfff2f4f6),
        elevation: 0,
        title: Text(widget.course.title, style: TextStyle(color: ink, fontFamily: stixFont, fontSize: 19, fontWeight: FontWeight.w800)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(child: Text(
              _finished ? 'Done' : 'Question ${_index + 1} of ${_questions.length}',
              style: TextStyle(color: muted, fontSize: 13),
            )),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _finished ? Padding(padding: const EdgeInsets.all(24), child: body) : body,
            ),
          ),
        ),
      ),
      bottomNavigationBar: Material(
        color: panel,
        elevation: 8,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: bottom,
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:ub_content/ub_content.dart';

import 'questions.dart';
import 'quiz.dart';
import 'quiz_store.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Verdicts per course id, then per question id.
  final Map<String, Map<String, String>> _answers = {};

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final loaded = <String, Map<String, String>>{};
    for (final course in courses) {
      if (course.hasContent) loaded[course.id] = await loadAnswers(course);
    }
    if (!mounted) return;
    setState(() {
      _answers
        ..clear()
        ..addAll(loaded);
    });
  }

  Future<void> _open(Course course) async {
    await Navigator.push(context, MaterialPageRoute<void>(builder: (_) => QuizScreen(course)));
    await _refresh();
  }

  int _total(Course course) => questionsFor(course).length;

  int _got(Course course) {
    final answers = _answers[course.id] ?? {};
    return questionsFor(course).where((q) => answers[q.id] == gotVerdict).length;
  }

  bool _started(Course course) => (_answers[course.id] ?? {}).isNotEmpty;

  bool _completed(Course course) => _total(course) > 0 && _got(course) == _total(course);

  double _fraction(Course course) => _total(course) == 0 ? 0 : _got(course) / _total(course);

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? const Color(0xffeeeeee) : const Color(0xff152332);
    final muted = dark ? const Color(0xffa3adb8) : const Color(0xff5b6875);
    final accent = dark ? const Color(0xff38bdf8) : const Color(0xff0369a1);
    final done = dark ? const Color(0xff4ade80) : const Color(0xff15803d);
    final panel = dark ? const Color(0xff15191e) : Colors.white;
    final maths = mathematik1;

    Widget heading(String text) => Padding(
      padding: const EdgeInsets.only(top: 28, bottom: 12),
      child: Text(text, style: TextStyle(color: ink, fontSize: 16, fontWeight: FontWeight.w600)),
    );

    Widget grid(List<Widget> cards) => LayoutBuilder(builder: (context, box) {
      final columns = (box.maxWidth / 220).floor().clamp(2, 5);
      return Wrap(spacing: 14, runSpacing: 14, children: [
        for (final card in cards)
          SizedBox(width: (box.maxWidth - 14 * (columns - 1)) / columns, child: card),
      ]);
    });

    Widget card(Course course, VoidCallback onTap, Widget status) => Material(
      color: panel,
      elevation: dark ? 0 : 1,
      shadowColor: const Color(0x55152332),
      borderRadius: BorderRadius.circular(8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Opacity(
              opacity: course.hasContent ? 1 : .55,
              child: Image.asset(course.image, package: contentPackage, fit: BoxFit.cover, excludeFromSemantics: true),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(course.title, style: TextStyle(color: ink, fontSize: 15, height: 1.3, fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              status,
            ]),
          ),
        ]),
      ),
    );

    Widget statusFor(Course course) {
      if (!course.hasContent) return Text('Not started', style: TextStyle(color: muted, fontSize: 13));
      final completed = _completed(course);
      final fraction = completed ? 1.0 : _fraction(course);
      final percent = ((fraction * 10000).floor() / 100).toStringAsFixed(2);
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (completed)
          Row(children: [
            Icon(Icons.check_circle, color: done, size: 18),
            const SizedBox(width: 6),
            Flexible(child: Text('Completed', style: TextStyle(color: done, fontSize: 13, fontWeight: FontWeight.w600))),
          ])
        else
          Text(_started(course) ? '$percent%' : 'Not started', style: TextStyle(color: muted, fontSize: 13)),
        const SizedBox(height: 6),
        LinearProgressIndicator(
          value: fraction, minHeight: 4,
          backgroundColor: accent.withValues(alpha: .18),
          valueColor: AlwaysStoppedAnimation(completed ? done : accent),
        ),
      ]);
    }

    // Courses with questions that were started come first, then finished ones, then the rest.
    final active = courses.where((c) => c.hasContent && _started(c) && !_completed(c));
    final finished = courses.where((c) => c.hasContent && _completed(c));
    final notStarted = courses.where((c) => !c.hasContent || (!_started(c) && !_completed(c)));

    final mathsStarted = _started(maths);
    final mathsCompleted = _completed(maths);
    final buttonLabel = mathsCompleted ? 'Open' : mathsStarted ? 'Continue' : 'Start';

    return Scaffold(
      backgroundColor: dark ? Colors.black : const Color(0xfff2f4f6),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 28),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text('Hey Kossivi,', style: TextStyle(color: ink, fontSize: 28, fontWeight: FontWeight.w500)),
                const SizedBox(height: 4),
                Text('here is an overview of your quizzes.', style: TextStyle(color: muted, fontSize: 15)),
                for (final (title, group) in [
                  ('Active courses', active),
                  ('Completed courses', finished),
                  ('Not started courses', notStarted),
                ])
                  if (group.isNotEmpty) ...[
                    heading(title),
                    grid([
                      for (final course in group)
                        card(course, () => _open(course), statusFor(course)),
                    ]),
                  ],
              ]),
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
            child: Row(children: [
              Expanded(child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(maths.title, style: TextStyle(color: ink, fontSize: 15, fontWeight: FontWeight.w600)),
                  Text('${_got(maths)} of ${_total(maths)} solved',
                    style: TextStyle(color: muted, fontSize: 13)),
                ],
              )),
              const SizedBox(width: 12),
              FilledButton(
                onPressed: () => _open(maths),
                style: FilledButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: dark ? Colors.black : Colors.white,
                  minimumSize: const Size(112, 48),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: Text(buttonLabel),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

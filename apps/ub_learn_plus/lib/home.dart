import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ub_content/ub_content.dart';
import 'course_view.dart';
import 'progress.dart';
import 'reader.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with FreshResults {
  // Reading position, and the courses that were read or completed, by course id.
  Map<String, double> _progress = {};
  Set<String> _read = {}, _completed = {};
  String? _last;

  // Runs at the start and whenever the reader comes back to this page.
  @override
  Future<void> didPopNext() async {
    final prefs = this.prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    final progress = <String, double>{};
    final read = <String>{}, completed = <String>{};
    for (final course in courses.where((c) => c.hasContent)) {
      final steps = CourseSteps(prefs, scripts[course.id]!);
      progress[course.id] = savedProgress(prefs, course);
      if (steps.reading) read.add(course.id);
      if (steps.completed) completed.add(course.id);
    }
    setState(() {
      _progress = progress;
      _read = read;
      _completed = completed;
      _last = prefs.getString(lastCourseKey);
    });
  }

  void _open(Widget page) => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => page));
  // A card leads to the course view, the button at the bottom straight to the text.
  void _openCourse(Course course) {
    final script = scripts[course.id];
    _open(script == null ? BlankScriptScreen(course) : CourseScreen(script));
  }

  TextSpan _title(Course course, Color ink) => TextSpan(
    text: course.title,
    style: TextStyle(color: ink, fontSize: 15, height: 1.3, fontWeight: FontWeight.w600),
  );
  double _titleHeight(BuildContext context, Course course, double width) {
    final painter = TextPainter(
      text: TextSpan(style: DefaultTextStyle.of(context).style, children: [_title(course, Colors.black)]),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
      strutStyle: StrutStyle.disabled,
    )..layout(maxWidth: width);
    final height = painter.height.ceilToDouble();
    painter.dispose();
    return height;
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? const Color(0xffeeeeee) : const Color(0xff152332);
    final muted = dark ? const Color(0xffa3adb8) : const Color(0xff5b6875);
    final accent = dark ? const Color(0xff38bdf8) : const Color(0xff0369a1);
    final done = dark ? const Color(0xff4ade80) : const Color(0xff15803d);
    final panel = dark ? const Color(0xff15191e) : Colors.white;
    final statusHeight = math.max(18.0, MediaQuery.textScalerOf(context).scale(13) * 1.45);
    bool completed(Course course) => _completed.contains(course.id);
    // The button continues the last opened course, or else suggests an active one.
    final readable = courses.where((c) => c.hasContent);
    final current = readable.where((c) => c.id == _last).firstOrNull ??
        readable.where((c) => !_read.contains(c.id)).firstOrNull ?? readable.first;
    final position = _progress[current.id] ?? 0;
    final script = scripts[current.id]!;
    final sheet = sheetAtProgress(script, position);

    Widget heading(String text) => Padding(
      padding: const EdgeInsets.only(top: 28, bottom: 12),
      child: Text(text, style: TextStyle(color: ink, fontSize: 16, fontWeight: FontWeight.w600)),
    );
    Widget grid(List<Widget Function(double)> cards) => LayoutBuilder(builder: (context, box) {
      final columns = (box.maxWidth / 220).floor().clamp(2, 5);
      final width = (box.maxWidth - 14 * (columns - 1)) / columns;
      // All cards get the height that the longest title needs.
      final height = courses.map((course) => _titleHeight(context, course, width - 24)).reduce(math.max);
      return Wrap(spacing: 14, runSpacing: 14, children: [
        for (final card in cards) SizedBox(width: width, child: card(height)),
      ]);
    });
    Widget status(Course course) {
      final value = _read.contains(course.id) ? 1.0 : _progress[course.id] ?? 0;
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // The icon must not make completed cards taller.
        SizedBox(height: statusHeight, child: completed(course)
          ? Row(children: [
            Icon(Icons.check_circle, color: done, size: 16),
            const SizedBox(width: 6),
            Flexible(child: Text('Completed', style: TextStyle(color: done, fontSize: 13, fontWeight: FontWeight.w600))),
          ])
          : Text(value > 0 ? '${((value * 10000).floor() / 100).toStringAsFixed(2)}%' : 'Not started',
            style: TextStyle(color: muted, fontSize: 13))),
        const SizedBox(height: 6),
        LinearProgressIndicator(
          value: value, minHeight: 4,
          backgroundColor: accent.withValues(alpha: .18),
          valueColor: AlwaysStoppedAnimation(completed(course) ? done : accent),
        ),
      ]);
    }
    Widget Function(double) card(Course course) => (titleHeight) => Material(
      key: ValueKey('course-${course.id}'),
      color: panel,
      elevation: dark ? 0 : 1,
      shadowColor: const Color(0x55152332),
      borderRadius: BorderRadius.circular(8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openCourse(course),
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
              SizedBox(
                height: titleHeight,
                child: Text.rich(_title(course, ink), strutStyle: StrutStyle.disabled),
              ),
              const SizedBox(height: 12),
              status(course),
            ]),
          ),
        ]),
      ),
    );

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
                Text('here is an overview of your courses.', style: TextStyle(color: muted, fontSize: 15)),
                // Courses that can be opened come first; empty groups are hidden.
                for (final (title, group) in [
                  ('Active courses', readable.where((c) => !completed(c))),
                  ('Completed courses', readable.where(completed)),
                  ('Future courses', courses.where((c) => !c.hasContent)),
                ])
                  if (group.isNotEmpty) ...[
                    heading(title),
                    grid([for (final course in group) card(course)]),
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
                  Text(current.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                     style: TextStyle(color: ink, fontSize: 15, fontWeight: FontWeight.w600)),
                  Text('${script.label} ${script.numberOf(sheet)} · ${script.sheets[sheet].title}', maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: muted, fontSize: 13)),
                ],
              )),
              const SizedBox(width: 12),
              FilledButton(
                onPressed: () => _open(ReadingScreen(script)),
                style: FilledButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: dark ? Colors.black : Colors.white,
                  minimumSize: const Size(112, 48),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: Text(position > 0 && position < 0.999999 ? 'Continue' : _read.contains(current.id) ? 'Open' : 'Start'),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

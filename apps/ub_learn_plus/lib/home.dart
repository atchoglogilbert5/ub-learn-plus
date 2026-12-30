import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ub_content/ub_content.dart';
import 'reader.dart';
import 'status.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Reading position and status by course id.
  Map<String, double> _progress = {};
  Map<String, CourseStatus> _status = {};
  String? _last;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _progress = {for (final course in courses) course.id: savedProgress(prefs, course)};
      _status = {for (final course in courses) course.id: statusOf(course, prefs)};
      _last = prefs.getString(lastCourseKey);
    });
  }

  Future<void> _open(Course course) async {
    final script = scripts[course.id];
    await Navigator.push(context, MaterialPageRoute<void>(
      builder: (_) => script == null ? BlankScriptScreen(course) : ReadingScreen(script)));
    await _refresh();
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
    final panel = dark ? const Color(0xff15191e) : Colors.white;
    final statusHeight = math.max(18.0, MediaQuery.textScalerOf(context).scale(13) * 1.45);
    CourseStatus statusFor(Course course) => _status[course.id] ??
        (course.hasContent ? CourseStatus.ready : CourseStatus.notReady);
    // The button continues the last course that was read, or else suggests one.
    Course? first(CourseStatus status) => courses.where((c) => statusFor(c) == status).firstOrNull;
    final last = courses.where((c) => c.id == _last && c.hasContent && statusFor(c) != CourseStatus.ready).firstOrNull;
    final current = last ?? first(CourseStatus.active) ?? first(CourseStatus.ready) ?? courses.firstWhere((c) => c.hasContent);
    final position = _progress[current.id] ?? 0;
    final script = scripts[current.id]!;
    final sheet = sheetAtProgress(script, position);

    Widget heading(CourseStatus status) => Padding(
      padding: const EdgeInsets.only(top: 28, bottom: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(status.label, style: TextStyle(color: status.color(dark), fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 2),
        Text(status.meaning, style: TextStyle(color: muted, fontSize: 13)),
      ]),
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
      final status = statusFor(course);
      final color = status.color(dark);
      // Only a started course has a reading progress.
      final value = switch (status) {
        CourseStatus.completed => 1.0,
        CourseStatus.active => _progress[course.id] ?? 0,
        CourseStatus.ready || CourseStatus.notReady => 0.0,
      };
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // The icon must not make cards taller.
        SizedBox(height: statusHeight, child: Row(children: [
          Icon(status.icon, color: color, size: 16),
          const SizedBox(width: 6),
          Flexible(child: Text(
            status == CourseStatus.active ? '${((value * 10000).floor() / 100).toStringAsFixed(2)}%' : status.label,
            maxLines: 1, overflow: TextOverflow.ellipsis,
            style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w600))),
        ])),
        const SizedBox(height: 6),
        LinearProgressIndicator(
          value: value, minHeight: 4,
          backgroundColor: color.withValues(alpha: .18),
          valueColor: AlwaysStoppedAnimation(color),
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
        onTap: () => _open(course),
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
                // Groups without a course are hidden.
                for (final status in CourseStatus.values)
                  if (courses.any((c) => statusFor(c) == status)) ...[
                    heading(status),
                    grid([for (final course in courses) if (statusFor(course) == status) card(course)]),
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
                onPressed: () => _open(current),
                style: FilledButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: dark ? Colors.black : Colors.white,
                  minimumSize: const Size(112, 48),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: Text(statusFor(current) == CourseStatus.active ? 'Continue' : 'Open'),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

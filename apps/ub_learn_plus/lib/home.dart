import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ub_content/ub_content.dart';
import 'package:ub_ui/ub_ui.dart';
import 'reader.dart';

// Finished before the app stored completion, so a reinstall cannot lose it.
const completedBefore = {'mathematik_1'};

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  double _progress = 0;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _progress = (prefs.getDouble(readerProgressKey) ?? 0).clamp(0.0, 1.0).toDouble();
      _completed = completedBefore.contains(mathematik1.id) || _progress >= 0.999999 || prefs.getBool(courseCompletedKey) == true;
    });
  }

  Future<void> _openMaths() async {
    await Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const ReadingScreen()));
    await _refresh();
  }

  void _openBlank(Course course) =>
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => BlankScriptScreen(course)));

  TextSpan _title(Course course, Color ink) => TextSpan(
    text: course.title,
    style: TextStyle(fontFamily: stixFont, letterSpacing: 0, color: ink, fontSize: 16.5, height: 1.3, fontWeight: FontWeight.w600),
  );
  double _titleHeight(BuildContext context, Course course, double width) {
    final painter = TextPainter(
      text: _title(course, Colors.black),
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
    final percent = _progress >= 0.999999 ? '100.00' : ((_progress * 10000).floor() / 100).toStringAsFixed(2);
    final sheet = sheetAtProgress(_progress);

    Widget heading(String text) => Padding(
      padding: const EdgeInsets.only(top: 28, bottom: 12),
      child: Text(text, style: TextStyle(color: ink, fontSize: 18, fontWeight: FontWeight.w600)),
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
    Widget Function(double) card(Course course, VoidCallback onTap, Widget status) => (titleHeight) => Material(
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
              SizedBox(
                height: titleHeight,
                child: Text.rich(_title(course, ink), strutStyle: StrutStyle.disabled),
              ),
              const SizedBox(height: 12),
              status,
            ]),
          ),
        ]),
      ),
    );

    final notStarted = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Not started', style: TextStyle(color: muted, fontSize: 14.5)),
      const SizedBox(height: 6),
      LinearProgressIndicator(value: 0, minHeight: 4, backgroundColor: accent.withValues(alpha: .18)),
    ]);
    final progress = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (_completed)
        Row(children: [
          Icon(Icons.check_circle, color: done, size: 17),
          const SizedBox(width: 6),
          Flexible(child: Text('Completed', style: TextStyle(color: done, fontSize: 14.5, fontWeight: FontWeight.w600))),
        ])
      else
        Text('$percent%', style: TextStyle(color: muted, fontSize: 14.5)),
      const SizedBox(height: 6),
      LinearProgressIndicator(
        value: _completed ? 1 : _progress, minHeight: 4,
        backgroundColor: accent.withValues(alpha: .18),
        valueColor: AlwaysStoppedAnimation(_completed ? done : accent),
      ),
    ]);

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
                Text('Hey Kossivi,', style: TextStyle(color: ink, fontSize: 30, fontWeight: FontWeight.w500)),
                const SizedBox(height: 4),
                Text('here is an overview of your courses.', style: TextStyle(color: muted, fontSize: 16.5)),
                // Courses that can be opened come first; empty groups are hidden.
                for (final (title, group) in [
                  ('Active courses', courses.where((c) => c.hasContent && !_completed)),
                  ('Completed courses', courses.where((c) => c.hasContent && _completed)),
                  ('Future courses', courses.where((c) => !c.hasContent)),
                ])
                  if (group.isNotEmpty) ...[
                    heading(title),
                    grid([
                      for (final course in group)
                        card(course, course.hasContent ? _openMaths : () => _openBlank(course),
                          course.hasContent ? progress : notStarted),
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
                  Text(mathematik1.title, style: TextStyle(color: ink, fontSize: 16.5, fontWeight: FontWeight.w600)),
                  Text('Blatt ${sheet + 1} · ${sheets[sheet].title}', maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: muted, fontSize: 14.5)),
                ],
              )),
              const SizedBox(width: 12),
              FilledButton(
                onPressed: _openMaths,
                style: FilledButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: dark ? Colors.black : Colors.white,
                  minimumSize: const Size(112, 48),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: Text(_progress > 0 && _progress < 0.999999 ? 'Continue' : _completed ? 'Open' : 'Start'),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

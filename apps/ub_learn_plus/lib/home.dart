import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ub_content/ub_content.dart';
import 'progress.dart';
import 'progress_store.dart';
import 'reader.dart';
import 'status.dart';
import 'github_progress.dart';
import 'github_sign_in.dart';
import 'github_oauth.dart';
import 'github_refresh.dart';
import 'github_ui.dart';
import 'look.dart';

/// The credit at the bottom of the home page. Names only: the logos need permission.
class MadeWith extends StatelessWidget {
  const MadeWith({super.key});
  @override
  Widget build(BuildContext context) {
    final look = Look(context);
    Widget chip(String name) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: look.dark ? const Color(0xff15191e) : Colors.white,
        border: Border.all(color: look.line), borderRadius: BorderRadius.circular(8)),
      child: Text(name, style: TextStyle(color: look.ink, fontSize: 13)),
    );
    return Padding(
      padding: const EdgeInsets.only(top: 32),
      child: Column(children: [
        Text('Made with', style: TextStyle(color: look.muted, fontSize: 13)),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center,
          children: [chip('ChatGPT (Codex)'), chip('Claude (Code)')]),
      ]),
    );
  }
}

const _parts = ['Reading', 'Section tests', 'Final test'];
typedef _CardSizes = ({double title, List<double> parts, double card});

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  // Reading position, finished steps and status by course id.
  Map<String, double> _progress = {};
  Map<String, CourseSteps> _steps = {};
  Map<String, CourseStatus> _status = {};
  String? _last;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    GithubProgressSync.instance.revision.addListener(_refresh);
    _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    GithubProgressSync.instance.revision.removeListener(_refresh);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed || state == AppLifecycleState.paused) unawaited(GithubProgressSync.instance.syncNow());
  }

  Future<void> _github() async {
    final sync = GithubProgressSync.instance;
    final signIn = await showDialog<bool>(context: context, builder: (_) => const SyncPopup());
    if (signIn != true || !mounted) return;
    final session = await showDialog<GithubOAuthSession>(context: context,
      builder: (_) => const GithubSignInDialog());
    if (session == null || !mounted) return;
    final success = await sync.connect(session);
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(success ? 'Progress synced to GitHub' : sync.status.value)));
  }

  Future<void> _refresh() async {
    final prefs = await SharedPreferences.getInstance();
    final store = await ProgressStore.open();
    if (!mounted) return;
    await GithubProgressSync.instance.initialize(store);
    if (!mounted) return;
    setState(() {
      _progress = {for (final script in scripts.values) script.course.id: savedProgress(store, script.course)};
      _steps = {for (final script in scripts.values) script.course.id: CourseSteps(store, script)};
      _status = {for (final course in courses) course.id: statusOf(course, store)};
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
  TextSpan _part(String name, Color ink) => TextSpan(text: name, style: TextStyle(color: ink, fontSize: 13));
  double _textHeight(BuildContext context, TextSpan text, double width) {
    final painter = TextPainter(
      text: TextSpan(style: DefaultTextStyle.of(context).style, children: [text]),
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
    CourseStatus statusFor(Course course) => _status[course.id] ?? (course.hasContent ? CourseStatus.ready : CourseStatus.notReady);
    bool completed(Course course) => statusFor(course) == CourseStatus.completed;
    // Until "Start reading" was pressed, a card shows nothing as done.
    CourseSteps? steps(Course course) =>
      statusFor(course) == CourseStatus.active || completed(course) ? _steps[course.id] : null;
    bool read(Course course) => steps(course)?.reading ?? false;
    double progressOf(Course course) => steps(course) == null ? 0 : _progress[course.id] ?? 0;
    // The button continues the last opened course, or else suggests an active one.
    final readable = courses.where((c) => c.hasContent);
    final current = readable.where((c) => c.id == _last).firstOrNull ??
        readable.where((c) => !read(c)).firstOrNull ?? readable.first;
    final position = progressOf(current);
    final script = scripts[current.id]!;
    final sheet = sheetAtProgress(script, position);

    Widget heading(String text) => Padding(
      padding: const EdgeInsets.only(top: 28, bottom: 12),
      child: Text(text, style: TextStyle(color: ink, fontSize: 16, fontWeight: FontWeight.w600)),
    );
    Widget grid(List<Widget Function(_CardSizes)> cards) => LayoutBuilder(builder: (context, box) {
      final columns = (box.maxWidth / 220).floor().clamp(2, 5);
      final width = (box.maxWidth - 14 * (columns - 1)) / columns;
      // All cards get the height of a started course with the longest title.
      final title = courses.map((course) => _textHeight(context, _title(course, ink), width - 24)).reduce(math.max);
      final parts = [for (final name in _parts) math.max(18.0, _textHeight(context, _part(name, ink), width - 24 - 26))];
      final sizes = (title: title, parts: parts,
        card: width * 9 / 16 + 10 + title + 12 + statusHeight + 10 + 7 + parts.fold(0.0, (sum, part) => sum + 8 + part) + 12);
      return Wrap(spacing: 14, runSpacing: 14, children: [
        for (final card in cards) SizedBox(width: width, height: sizes.card, child: card(sizes)),
      ]);
    });
    Widget status(Course course) {
      Widget note(IconData icon, String text, Color color, FontWeight weight) => SizedBox(height: statusHeight, child: Row(children: [
        Icon(icon, color: color, size: 16),
        const SizedBox(width: 6),
        Flexible(child: Text(text, style: TextStyle(color: color, fontSize: 13, fontWeight: weight))),
      ]));
      if (completed(course)) return note(Icons.check_circle, 'Completed', done, FontWeight.w600);
      if (statusFor(course) != CourseStatus.active) return note(Icons.menu_book_outlined, 'Not started', muted, FontWeight.w400);
      final value = read(course) ? 1.0 : progressOf(course);
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(height: statusHeight, child: Text('${((value * 10000).floor() / 100).toStringAsFixed(2)}%',
          style: TextStyle(color: muted, fontSize: 13))),
        const SizedBox(height: 6),
        LinearProgressIndicator(
          value: value, minHeight: 4,
          backgroundColor: accent.withValues(alpha: .18),
          valueColor: AlwaysStoppedAnimation(value >= 1 ? done : accent),
        ),
      ]);
    }
    // Only unfinished list elements are faded, never the card or cover.
    Widget part(String name, bool isDone, double height) => Container(
      margin: const EdgeInsets.only(top: 8),
      height: height,
      child: Opacity(opacity: isDone ? 1 : .50, child: Row(children: [
        Icon(isDone ? Icons.check_circle : Icons.radio_button_unchecked, size: 18,
          color: isDone ? done : ink, semanticLabel: isDone ? 'Done' : 'Not completed'),
        const SizedBox(width: 8),
        Expanded(child: Text.rich(_part(name, ink), strutStyle: StrutStyle.disabled)),
      ])),
    );
    Widget Function(_CardSizes) card(Course course) => (sizes) => Material(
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
            child: Image.asset(course.image, package: contentPackage, fit: BoxFit.cover, excludeFromSemantics: true),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(
                height: sizes.title,
                child: Text.rich(_title(course, ink), strutStyle: StrutStyle.disabled),
              ),
              if (course.hasContent) ...[const SizedBox(height: 12), status(course)],
              // Only a started course lists its parts.
              if (statusFor(course) == CourseStatus.active) ...[
                const SizedBox(height: 7),
                for (final (i, isDone) in [read(course), steps(course)?.tests ?? false, steps(course)?.finalTest ?? false].indexed)
                  part(_parts[i], isDone, sizes.parts[i]),
              ],
            ]),
          ),
        ]),
      ),
    );

    return Scaffold(
      backgroundColor: dark ? Colors.black : const Color(0xfff2f4f6),
      body: SafeArea(
        bottom: false,
        child: GithubRefresh(afterRefresh: _refresh, child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 28),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Row(children: [
                  Expanded(child: Text('Hey Kossivi,', style: TextStyle(color: ink, fontSize: 28, fontWeight: FontWeight.w500))),
                  GithubButton(onPressed: _github),
                ]),
                const SizedBox(height: 4),
                Text('here is an overview of your courses.', style: TextStyle(color: muted, fontSize: 15)),
                // One group for each status; empty groups are hidden.
                for (final (title, group) in [
                  for (final status in CourseStatus.values)
                    (status.label, courses.where((course) => statusFor(course) == status)),
                ])
                  if (group.isNotEmpty) ...[
                    heading(title),
                    grid([for (final course in group) card(course)]),
                  ],
                const MadeWith(),
              ]),
            ),
          ),
        )),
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
                child: Text(position > 0 && position < 0.999999 ? 'Continue' : read(current) ? 'Open' : 'Start'),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

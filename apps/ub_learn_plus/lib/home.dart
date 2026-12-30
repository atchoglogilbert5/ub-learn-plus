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
    final action = await showDialog<String>(context: context, builder: (context) => AlertDialog(
      title: const Text('GitHub progress'),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        ValueListenableBuilder<String>(valueListenable: sync.status, builder: (_, status, _) => Text(status)),
        const SizedBox(height: 12),
        const Text('GitHub is the only persistent progress storage. Sync runs on startup, after changes and every two minutes. Unsynced progress can be lost when the app closes.'),
        if (!sync.configured) ...[
          const SizedBox(height: 12),
          const Text('GitHub sign-in requires one-time app registration by the repository owner. No personal access token is needed.'),
        ],
      ])),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        if (sync.connected) TextButton(onPressed: () => Navigator.pop(context, 'sync'), child: const Text('Sync now')),
        FilledButton(onPressed: sync.configured ? () => Navigator.pop(context, 'signin') : null,
          child: const Text('Sign in with GitHub')),
      ],
    ));
    if (action == null || !mounted) return;
    bool success;
    if (action == 'sync') {
      success = await sync.syncNow();
    } else {
      final session = await showDialog<GithubOAuthSession>(context: context,
        builder: (_) => const GithubSignInDialog());
      if (session == null || !mounted) return;
      success = await sync.connect(session);
    }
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
      final value = read(course) ? 1.0 : progressOf(course);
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
    // Only unfinished list elements are faded, never the card or cover.
    Widget part(String name, bool isDone) => Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Opacity(opacity: isDone ? 1 : .50, child: Row(children: [
        Icon(isDone ? Icons.check_circle : Icons.radio_button_unchecked, size: 18,
          color: isDone ? done : ink, semanticLabel: isDone ? 'Done' : 'Not completed'),
        const SizedBox(width: 8),
        Expanded(child: Text(name, style: TextStyle(color: ink, fontSize: 13))),
      ])),
    );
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
            child: Image.asset(course.image, package: contentPackage, fit: BoxFit.cover, excludeFromSemantics: true),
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
              const SizedBox(height: 7),
              part('Reading', read(course)),
              part('Tests', steps(course)?.tests ?? false),
              part('Final test', steps(course)?.finalTest ?? false),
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
                  IconButton(onPressed: _github, tooltip: 'GitHub progress', icon: Icon(Icons.cloud_sync_outlined, color: accent)),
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

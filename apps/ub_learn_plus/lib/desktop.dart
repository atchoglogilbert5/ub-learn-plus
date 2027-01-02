import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ub_content/ub_content.dart';
import 'ai_status.dart';
import 'app_settings.dart';
import 'bottom_nav.dart';
import 'github_oauth.dart';
import 'github_progress.dart';
import 'github_sign_in.dart';
import 'github_ui.dart';
import 'progress_store.dart';
import 'look.dart';
import 'pace.dart';
import 'pace_panel.dart';
import 'performance.dart';
import 'points.dart' show pointsClock;
import 'rates.dart';
import 'rates_view.dart';
import 'reminder.dart';
import 'progress.dart';
import 'reader.dart';
import 'stats.dart';
import 'status.dart';
import 'usage.dart';
import 'university_schedule.dart';

// The colours of the window. The page sets the theme before it builds anything with them.
bool _dark = true;
Color get desktopBlue => _dark ? const Color(0xff38bdf8) : const Color(0xff0369a1);
Color get desktopLine => _dark ? const Color(0xff303030) : const Color(0xffc5d5df);
Color get _muted => _dark ? const Color(0xffababab) : const Color(0xff5b6875);
Color get _ink => _dark ? Colors.white : const Color(0xff152332);
Color get _paper => _dark ? Colors.black : Colors.white;

class _Tab {
  _Tab(this.course, int initialSheet) : sheet = ValueNotifier(initialSheet);
  final Course course;
  final key = GlobalKey<ReadingScreenState>();
  final ValueNotifier<int> sheet;
  String? lesson;
  String? mark;
}

class DesktopHome extends StatefulWidget {
  const DesktopHome({super.key});
  @override
  State<DesktopHome> createState() => _DesktopHomeState();
}

class _DesktopHomeState extends State<DesktopHome> with WidgetsBindingObserver {
  final _tabs = <_Tab>[];
  _Tab? _selected;
  ProgressStore? _store;
  NavPage _page = NavPage.courses;
  bool _left = true, _right = true;
  double _leftWidth = 250, _rightWidth = 390, _zoom = 1;
  final _keyboardFocus = FocusNode();
  Timer? _paceTick;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    GithubProgressSync.instance.revision.addListener(_changed);
    Reminders.tapped.addListener(_told);
    _paceTick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_page == NavPage.read &&
          _selected?.key.currentState?.studyingConcept == true &&
          UseCounter.running.value &&
          !UseCounter.pausedForInactivity.value) {
        PaceController.instance.tickActiveSecond();
      }
    });
    unawaited(_load());
  }
  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final store = await ProgressStore.open();
    PaceController.instance.attachStore(store);
    await GithubProgressSync.instance.initialize(store);
    if (!mounted) return;
    setState(() {
      _store = store;
      _left = prefs.getBool('desktop.left') ?? true;
      _right = prefs.getBool('desktop.right') ?? true;
      _zoom = (prefs.getDouble('desktop.zoom') ?? 1).clamp(.8, 1.5).toDouble();
      final last = prefs.getString(lastCourseKey);
      final course = courses.where((c) => c.hasContent && c.id == last).firstOrNull;
      if (course != null) {
        final tab = _Tab(course, sheetAtProgress(scripts[course.id]!, store.position(course) ?? 0));
        _tabs.add(tab);
        _selected = tab;
        _page = NavPage.read;
      }
    });
  }
  void _changed() { if (mounted) setState(() {}); }
  // A message of Windows was clicked. The statistics say more, and ask what helped.
  void _told() {
    if (!mounted || Reminders.tapped.value == null) return;
    Reminders.tapped.value = null;
    _nav(NavPage.statistics);
  }
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed || state == AppLifecycleState.paused) {
      unawaited(GithubProgressSync.instance.syncNow());
    }
  }
  @override
  void dispose() {
    _paceTick?.cancel();
    PaceController.instance..flush()..detachStore();
    _keyboardFocus.dispose();
    WidgetsBinding.instance.removeObserver(this);
    GithubProgressSync.instance.revision.removeListener(_changed);
    Reminders.tapped.removeListener(_told);
    for (final tab in _tabs) { tab.sheet.dispose(); }
    super.dispose();
  }

  Future<void> _saveLayout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('desktop.left', _left);
    await prefs.setBool('desktop.right', _right);
    await prefs.setDouble('desktop.zoom', _zoom);
  }
  void _layout(VoidCallback change) { setState(change); unawaited(_saveLayout()); }
  void _syncActiveConcept() {
    final tab = _selected;
    if (_page == NavPage.read && tab != null && tab.mark != null) {
      PaceController.instance.setActiveConcept('${tab.course.id}/${tab.mark}');
    } else {
      PaceController.instance.setActiveConcept(null);
    }
  }
  void _open(Course course, {int? sheet, String? lesson, String? mark, ({bool set, int? section})? test}) {
    if (!course.hasContent || _store == null || !scripts.containsKey(course.id)) return;
    UseCounter.flush();
    final tab = _tabs.where((t) => t.course.id == course.id).firstOrNull ??
      _Tab(course, sheetAtProgress(scripts[course.id]!, _store!.position(course) ?? 0));
    setState(() {
      if (!_tabs.contains(tab)) _tabs.add(tab);
      _selected = tab;
      _page = NavPage.read;
      if (sheet != null) tab.sheet.value = sheet;
      if (lesson != null) tab.lesson = lesson;
      if (mark != null) tab.mark = mark;
    });
    _syncActiveConcept();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _selected != tab) return;
      _keyboardFocus.requestFocus();
      final state = tab.key.currentState;
      if (state == null) return;
      if (test != null && test.set) {
        state.desktopGoToTest(test.section);
      } else if (mark != null) {
        state.desktopGoToMark(mark);
      } else if (lesson != null && sheet != null) {
        state.desktopGoToLesson(sheet, lesson);
      } else if (sheet != null) {
        state.desktopGoToSheet(sheet);
      }
    });
  }
  void _close(_Tab tab) {
    UseCounter.flush();
    final index = _tabs.indexOf(tab);
    setState(() {
      _tabs.remove(tab);
      if (_selected == tab) {
        _selected = _tabs.isEmpty ? null : _tabs[index.clamp(0, _tabs.length - 1)];
        if (_selected == null) _page = NavPage.courses;
      }
    });
    _syncActiveConcept();
    WidgetsBinding.instance.addPostFrameCallback((_) => tab.sheet.dispose());
  }
  void _nav(NavPage page) {
    if (page == NavPage.read && _selected == null) {
      final course = courses.where((c) => c.hasContent).firstOrNull;
      if (course != null) _open(course);
      return;
    }
    UseCounter.flush();
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _page = page);
    _syncActiveConcept();
  }
  void _search() {
    if (_selected != null && _page == NavPage.read) {
      _selected!.key.currentState?.desktopSearch();
    } else {
      unawaited(_chooseCourse());
    }
  }
  Future<void> _chooseCourse() async {
    final course = await showDialog<Course>(context: context, builder: (context) => SimpleDialog(
      title: const Text('Open course'), backgroundColor: _paper,
      children: [for (final c in courses.where((c) => c.hasContent))
        SimpleDialogOption(onPressed: () => Navigator.pop(context, c), child: Text(c.title))],
    ));
    if (mounted && course != null) _open(course);
  }
  Future<void> _github() async {
    final sync = GithubProgressSync.instance;
    final signIn = await showDialog<bool>(context: context, builder: (_) => const SyncPopup());
    if (signIn != true || !mounted) return;
    final session = await showDialog<GithubOAuthSession>(context: context, builder: (_) => const GithubSignInDialog());
    if (session == null || !mounted) return;
    final success = await sync.connect(session);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(success ? 'Progress synced to GitHub' : sync.status.value)));
    }
  }
  void _refresh() {
    if (GithubProgressSync.instance.connected) {
      unawaited(GithubProgressSync.instance.syncNow());
    } else {
      unawaited(_github());
    }
  }

  Widget _icon(IconData icon, String tooltip, VoidCallback? action) => IconButton(
    tooltip: tooltip, onPressed: action, icon: Icon(icon, size: 19),
    constraints: const BoxConstraints.tightFor(width: 38, height: 36), padding: EdgeInsets.zero,
    style: IconButton.styleFrom(foregroundColor: _ink, hoverColor: Colors.transparent),
  );
  String _group(CourseStatus s) => s == CourseStatus.ready ? 'Can do' : s.label;
  CourseStatus _status(Course c) => _store == null ? (c.hasContent ? CourseStatus.ready : CourseStatus.notReady) : statusOf(c, _store!);

  Widget _dashboard() => ListView(padding: const EdgeInsets.fromLTRB(32, 24, 32, 28), children: [
    Text('Courses', style: TextStyle(fontSize: 28, color: desktopBlue, fontWeight: FontWeight.w600)),
    for (final status in CourseStatus.values)
      if (courses.any((c) => _status(c) == status)) ...[
        Padding(padding: const EdgeInsets.only(top: 26, bottom: 10), child: Text(_group(status), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600))),
        for (final c in courses.where((c) => _status(c) == status))
          InkWell(key: ValueKey('desktop-course-${c.id}'), onTap: c.hasContent ? () => _open(c) : null, child: Padding(padding: const EdgeInsets.symmetric(vertical: 9), child: Row(children: [
            ClipRRect(borderRadius: BorderRadius.circular(4), child: Image.asset(c.image, package: contentPackage, width: 90, height: 51, fit: BoxFit.cover)),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(c.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
              if (c.german.isNotEmpty) Text(c.german, style: TextStyle(color: _muted, fontSize: 12)),
              if (_store != null && status == CourseStatus.active)
              if (scripts[c.id] case final script?) ...[
                const SizedBox(height: 7),
                Text('${(courseShare(_store!, script) * 100).round()}% reading  ·  ${CourseSteps(_store!, script).passed}/${script.sheets.length} tests', style: TextStyle(color: desktopBlue, fontSize: 12)),
              ],
            ])),
            Icon(c.hasContent ? Icons.chevron_right : Icons.lock_outline, color: _muted, size: 19),
          ]))),
        Divider(color: desktopLine, height: 1),
      ],
  ]);

  Widget _tab(_Tab tab) {
    final selected = _page == NavPage.read && _selected == tab;
    return Container(
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: selected ? desktopBlue : Colors.transparent, width: 2))),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        InkWell(key: ValueKey('desktop-tab-${tab.course.id}'), onTap: () => _open(tab.course),
          child: Padding(padding: const EdgeInsets.fromLTRB(12, 8, 4, 8), child: Text(tab.course.title, style: TextStyle(fontSize: 13, color: selected ? desktopBlue : _ink)))),
        _icon(Icons.close, 'Close ${tab.course.title}', () => _close(tab)),
      ]),
    );
  }
  Widget _navigationMenu() => PopupMenuButton<String>(
    tooltip: 'Navigation', icon: Icon(Icons.menu, color: _ink, size: 19),
    padding: EdgeInsets.zero,
    onSelected: (choice) { switch (choice) {
      case 'courses': _nav(NavPage.courses); break;
      case 'read': _nav(NavPage.read); break;
      case 'statistics': _nav(NavPage.statistics); break;
      case 'schedule': unawaited(showUniversitySchedule(context)); break;
      case 'left': _layout(() => _left = !_left); break;
    }},
    itemBuilder: (_) => [
      for (final page in NavPage.values) PopupMenuItem(value: page.name, key: ValueKey('desktop-nav-${page.name}'), child: Text(page == NavPage.courses ? 'Courses' : page.title)),
      const PopupMenuItem(value: 'schedule', child: Text('University schedule')),
      const PopupMenuDivider(),
      PopupMenuItem(value: 'left', child: Text(_left ? 'Hide left panel' : 'Show left panel')),
    ],
  );
  Widget _toolbar(double width) => SizedBox(height: 44, child: Row(children: [
    SizedBox(width: 38, child: _navigationMenu()),
    _icon(Icons.arrow_back, 'Return to courses', _page == NavPage.courses ? null : () => _nav(NavPage.courses)),
    Expanded(child: SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: [
      for (final tab in _tabs) _tab(tab),
      _icon(Icons.add, 'Open another course', _chooseCourse),
    ]))),
    _todayTimer(width),
    _icon(Icons.search, 'Search (Ctrl+K)', _search),
    _icon(Icons.view_sidebar_outlined, 'Toggle contents', () => _layout(() => _right = !_right)),
    _icon(Icons.fullscreen, 'Toggle focus mode (Ctrl+Shift+F)', () => _layout(() { final hidden = !_left && !_right; _left = _right = hidden; })),
    if (width > 650) ...[
      _icon(Icons.remove, 'Zoom out', _zoom > .8 ? () => _layout(() => _zoom = (_zoom - .1).clamp(.8, 1.5).toDouble()) : null),
      Text('${(_zoom * 100).round()}%', style: const TextStyle(fontSize: 12)),
      _icon(Icons.add, 'Zoom in', _zoom < 1.5 ? () => _layout(() => _zoom = (_zoom + .1).clamp(.8, 1.5).toDouble()) : null),
    ],
  ]));

  Widget _todayTimer(double width) => ValueListenableBuilder<bool>(
    valueListenable: UseCounter.pausedForInactivity,
    builder: (context, paused, _) => Tooltip(
      message: paused ? 'Study session paused — Inactivity detected.' : 'Study time today',
      child: Container(
        key: const ValueKey('desktop-today-timer'),
        margin: const EdgeInsets.symmetric(horizontal: 5),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: paused
              ? (_dark ? const Color(0xff3a2a10) : const Color(0xfffef3c7))
              : (_dark ? const Color(0xff102c3c) : const Color(0xffdbeafe)),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(paused ? Icons.pause_circle_outline : Icons.timer_outlined, size: 16,
              color: paused ? Look(context).wrong : desktopBlue),
          const SizedBox(width: 6),
          ValueListenableBuilder<int>(valueListenable: UseCounter.today, builder: (_, seconds, _) =>
            Text(width >= 740
              ? '${paused ? 'Paused' : 'Today'} ${seconds ~/ 3600}h ${seconds ~/ 60 % 60}min ${(seconds % 60).toString().padLeft(2, '0')}s'
              : clockText(seconds),
              style: TextStyle(fontFeatures: const [FontFeature.tabularFigures()], fontSize: 12, color: paused ? Look(context).wrong : desktopBlue, fontWeight: FontWeight.w600))),
        ]),
      ),
    ),
  );

  Widget _statusBar() => SizedBox(height: 30, child: Row(children: [
    const Spacer(),
    const AiButtons(),
    ListenableBuilder(listenable: Listenable.merge([GithubProgressSync.instance.status, GithubProgressSync.instance.state]), builder: (_, _) {
      final sync = GithubProgressSync.instance;
      final (icon, label, color) = switch (sync.state.value) {
        SyncState.synced => (Icons.check_circle_outline, 'Synced', Look(context).done),
        SyncState.syncing => (Icons.sync, 'Syncing…', desktopBlue),
        SyncState.problem => (Icons.error_outline, 'Sync issue', _muted),
        SyncState.signedOut => (Icons.cloud_off_outlined, 'Sign in', desktopBlue),
      };
      return InkWell(onTap: _github, child: Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: Row(children: [
        const GithubMark(size: 15), const SizedBox(width: 7),
        Icon(icon, color: color, size: 15), const SizedBox(width: 6), Text(label, style: TextStyle(fontSize: 12, color: color)),
      ])));
    }),
    _icon(Icons.refresh, 'Sync now', _refresh),
    _icon(Icons.settings_outlined, 'Settings', () => unawaited(showSettings(context))),
  ]));

  @override
  Widget build(BuildContext context) {
    _dark = Theme.of(context).brightness == Brightness.dark;
    return _window(context);
  }
  Widget _window(BuildContext context) => Scaffold(
    backgroundColor: _paper,
    body: Stack(children: [
      CallbackShortcuts(bindings: {
      if (_page == NavPage.read) ...{
        const SingleActivator(LogicalKeyboardKey.arrowUp): () => _selected?.key.currentState?.desktopScroll(LogicalKeyboardKey.arrowUp, -1),
        const SingleActivator(LogicalKeyboardKey.arrowDown): () => _selected?.key.currentState?.desktopScroll(LogicalKeyboardKey.arrowDown, 1),
        const SingleActivator(LogicalKeyboardKey.pageUp): () => _selected?.key.currentState?.desktopScroll(LogicalKeyboardKey.pageUp, -1, page: true),
        const SingleActivator(LogicalKeyboardKey.pageDown): () => _selected?.key.currentState?.desktopScroll(LogicalKeyboardKey.pageDown, 1, page: true),
      },
      const SingleActivator(LogicalKeyboardKey.keyK, control: true): _search,
      const SingleActivator(LogicalKeyboardKey.keyW, control: true): () { if (_page == NavPage.read && _selected != null) _close(_selected!); },
      const SingleActivator(LogicalKeyboardKey.keyT, control: true): _chooseCourse,
      const SingleActivator(LogicalKeyboardKey.keyR, control: true): _refresh,
      const SingleActivator(LogicalKeyboardKey.keyF, control: true, shift: true): () => _layout(() { final hidden = !_left && !_right; _left = _right = hidden; }),
    }, child: Focus(focusNode: _keyboardFocus, autofocus: true, child: LayoutBuilder(builder: (context, space) {
      final wide = space.maxWidth >= 740;
      final navWidth = _leftWidth.clamp(160.0, (space.maxWidth * .38).clamp(160, 400)).toDouble();
      final rightWidth = _rightWidth.clamp(290.0, math.max(290.0, math.min(560.0, space.maxWidth * .42))).toDouble();
      final current = _page == NavPage.read ? _tabs.indexOf(_selected!) + 2 : _page == NavPage.statistics ? 1 : 0;
      return Column(children: [
        _toolbar(space.maxWidth),
        Divider(height: 1, color: desktopLine),
        Expanded(child: Row(children: [
          if (_left && wide) ...[
            SizedBox(width: navWidth, child: LayoutBuilder(builder: (context, pane) => Column(children: [
              const AiUsagePanel(),
              Divider(height: 1, color: desktopLine),
              SizedBox(height: math.min(240.0, math.max(80.0, pane.maxHeight * .36)),
                child: const AssignmentPanel()),
              Divider(height: 1, color: desktopLine),
              Expanded(child: ListView(padding: const EdgeInsets.symmetric(vertical: 12), children: [
                if (_store case final store?) _MiniStatistics(store: store, onOpen: () => _nav(NavPage.statistics)),
              ])),
            ]))),
            MouseRegion(cursor: SystemMouseCursors.resizeColumn, child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onHorizontalDragUpdate: (event) => setState(() => _leftWidth = (_leftWidth + event.delta.dx).clamp(160, 400).toDouble()),
              child: SizedBox(width: 5, child: Center(child: VerticalDivider(width: 1, color: desktopLine))),
            )),
          ],
          Expanded(child: IndexedStack(index: current, sizing: StackFit.expand, children: [
            _dashboard(),
            if (_store case final store?) StatsPage(store) else const SizedBox.shrink(),
            for (final tab in _tabs) MediaQuery(
              key: ValueKey('desktop-reader-${tab.course.id}'),
              data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(_zoom)),
              child: ReadingScreen(scripts[tab.course.id]!, key: tab.key, visible: current == _tabs.indexOf(tab) + 2,
                desktop: true, desktopSheet: tab.sheet,
                onDesktopLocation: (loc) {
                  if (tab.lesson != loc.lesson || tab.mark != loc.mark || tab.sheet.value != loc.sheet) {
                    tab.lesson = loc.lesson;
                    tab.mark = loc.mark;
                    if (_selected == tab) _syncActiveConcept();
                    if (mounted) setState(() {});
                  }
                }),
            ),
          ])),
          if (_right && wide && _store != null && _page == NavPage.read) ...[
            MouseRegion(cursor: SystemMouseCursors.resizeColumn, child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onHorizontalDragUpdate: (event) => setState(() => _rightWidth = (_rightWidth - event.delta.dx).clamp(290, 560).toDouble()),
              child: SizedBox(width: 5, child: Center(child: VerticalDivider(width: 1, color: desktopLine))),
            )),
            SizedBox(
              width: rightWidth,
              child: MergedOutlinePanel(
                store: _store!,
                activeCourseId: _selected?.course.id,
                activeSheetIndex: _selected?.sheet.value,
                activeLessonNumber: _selected?.lesson,
                activeMarkId: _selected?.mark,
                onOpenCourse: (course) => _open(course),
                onOpenSheet: (course, sheet) => _open(course, sheet: sheet),
                onOpenLesson: (course, sheet, lesson) => _open(course, sheet: sheet, lesson: lesson),
                onOpenMark: (course, sheet, mark) => _open(course, sheet: sheet, mark: mark),
                onOpenTest: (course, section) => _open(course, test: (set: true, section: section)),
                onOpenContents: _selected == null ? null : () => _selected!.key.currentState?.desktopOpenContents(),
                onHide: () => _layout(() => _right = false),
              ),
            ),
          ],
        ])),
        Divider(height: 1, color: desktopLine),
        _statusBar(),
      ]);
    }))),
      const InactivityPauseOverlay(),
    ]),
  );
}

/// Compact, live study-time history for the desktop navigation column.
class _MiniStatistics extends StatelessWidget {
  const _MiniStatistics({required this.store, required this.onOpen});
  final ProgressStore store;
  final VoidCallback onOpen;
  String _duration(int seconds) => '${seconds ~/ 3600}h ${seconds ~/ 60 % 60}m';

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([store.usage, store.performance, UseCounter.today, UseCounter.hour]),
    builder: (context, _) {
      final now = pointsClock(), usage = store.usage.value;
      final day = List<int>.generate(24, (hour) {
        final recorded = secondsInHour(usage, DateTime(now.year, now.month, now.day, hour));
        return hour == now.hour ? math.max(recorded, UseCounter.hour.value) : recorded;
      });
      final today = math.max(UseCounter.today.value, day.fold<int>(0, (a, b) => a + b));
      List<int> days(int count) => List.generate(count, (i) {
        if (i == count - 1) return today;
        return secondsOn(usage, DateTime(now.year, now.month, now.day - (count - 1 - i)));
      });
      Widget chart(String name, String range, List<int> values, int total) => Padding(
        key: ValueKey('desktop-mini-stats-$name'),
        padding: const EdgeInsets.only(bottom: 8),
        child: Tooltip(message: '$range: ${_duration(total)}', child: Semantics(
          label: '$name study time, ${_duration(total)}',
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Text(name, style: TextStyle(fontSize: 11, color: _muted)),
              const Spacer(),
              Text(_duration(total), style: TextStyle(fontSize: 11, color: desktopBlue)),
            ]),
            const SizedBox(height: 4),
            SizedBox(height: 23, child: CustomPaint(painter: _MiniStudyBars(values))),
          ]),
        )),
      );
      final week = days(7), month = days(30), look = Look(context), rates = Rates.of(Insight.of(store, now));
      Widget target(String name, String tip, String value, bool low, List<double?> bars, double? normal, [double? top]) => Padding(
        key: ValueKey('desktop-target-$name'), padding: const EdgeInsets.only(bottom: 8), child: Tooltip(message: tip, child: Column(children: [
          Row(children: [Text(name, style: TextStyle(fontSize: 11, color: _muted)), const Spacer(), Text(value, style: TextStyle(fontSize: 11, color: low ? look.danger : desktopBlue))]),
          const SizedBox(height: 4),
          RateBars(bars, color: desktopBlue, normal: normal, top: top),
        ])));
      return Padding(
        key: const ValueKey('desktop-mini-statistics'),
        padding: const EdgeInsets.fromLTRB(16, 0, 14, 0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          InkWell(onTap: onOpen, child: Padding(padding: EdgeInsets.only(bottom: 9),
            child: Row(children: [
              Text('Study time', style: TextStyle(fontSize: 12, color: _muted)),
              Spacer(),
              Icon(Icons.chevron_right, size: 15, color: _muted),
            ]))),
          chart('Day', 'Today by hour', day, today),
          chart('Week', 'Last 7 days', week, week.fold<int>(0, (a, b) => a + b)),
          chart('Month', 'Last 30 days', month, month.fold<int>(0, (a, b) => a + b)),
          Padding(padding: EdgeInsets.only(top: 6, bottom: 7), child: Text('Targets, last 12 hours', style: TextStyle(fontSize: 12, color: _muted))),
          target('Activity', 'Study time divided by the time that passed', activityText(rates.now.activity), rates.now.activity < 1 / 60 || rates.lowActivity, [for (final one in rates.recent) one.activity], rates.activity, 1),
          target('Efficiency', 'Concepts per hour of study', efficiencyText(rates.now.efficiency), rates.lowEfficiency, [for (final one in rates.recent) one.efficiency], rates.efficiency),
          Text(rates.state.title, key: const ValueKey('desktop-rate-state'), style: TextStyle(fontSize: 11, color: rateColor(look, rates.state))),
        ]),
      );
    },
  );
}

class _MiniStudyBars extends CustomPainter {
  const _MiniStudyBars(this.values);
  final List<int> values;
  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty || size.width == 0) return;
    final peak = values.fold<int>(1, (a, b) => math.max(a, b));
    final step = size.width / values.length;
    final width = math.max(1.0, step * .7);
    final empty = Paint()..color = desktopLine;
    final filled = Paint()..color = desktopBlue;
    for (var i = 0; i < values.length; i++) {
      final value = values[i], x = i * step + (step - width) / 2;
      final height = value == 0 ? 1.0 : math.max(2.0, (size.height - 1) * value / peak);
      canvas.drawRRect(RRect.fromRectAndRadius(
        Rect.fromLTWH(x, size.height - height, width, height), const Radius.circular(1.5)),
        value == 0 ? empty : filled);
    }
  }
  @override
  bool shouldRepaint(_MiniStudyBars oldDelegate) => true;
}

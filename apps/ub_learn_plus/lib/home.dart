import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ub_content/ub_content.dart';
import 'performance_view.dart';
import 'points.dart';
import 'progress.dart';
import 'progress_circle.dart';
import 'progress_store.dart';
import 'reader.dart';
import 'reminder.dart';
import 'stats.dart';
import 'status.dart';
import 'usage.dart';
import 'github_progress.dart';
import 'github_sign_in.dart';
import 'github_oauth.dart';
import 'github_refresh.dart';
import 'github_ui.dart';
import 'look.dart';
import 'bottom_nav.dart';

/// The version in pubspec.yaml. A small fix raises the last number, a new feature the middle one.
const appVersion = '5.1.1';

/// The version and the credit at the bottom of the home page. Names only: the logos need permission.
class MadeWith extends StatelessWidget {
  const MadeWith({super.key});
  @override
  Widget build(BuildContext context) {
    final look = Look(context);
    Widget chip(String name) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: look.dark ? const Color(0xff15191e) : Colors.white,
        border: Border.all(color: look.line), borderRadius: BorderRadius.circular(8)),
      child: Text(name, style: TextStyle(color: look.ink, fontSize: 11.5)),
    );
    return Padding(
      padding: const EdgeInsets.only(top: 32),
      child: Column(children: [
        // The space behind the last letter would push the text to the left.
        Padding(padding: const EdgeInsets.only(left: 3), child: Text('VERSION $appVersion', textAlign: TextAlign.center,
          semanticsLabel: 'Version $appVersion', style: TextStyle(color: look.muted, fontSize: 11, letterSpacing: 3))),
        const SizedBox(height: 8),
        CustomPaint(size: const Size(236, 12), painter: PenLine(look.muted.withValues(alpha: .85))),
        const SizedBox(height: 12),
        Text('Made with', style: TextStyle(color: look.muted, fontSize: 12)),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center,
          children: [chip('ChatGPT (Codex)'), chip('Claude (Code)')]),
      ]),
    );
  }
}

/// A long line with a flash in the middle, everywhere equally thick.
class PenLine extends CustomPainter {
  final Color color;
  const PenLine(this.color);
  // As parts of the width and the height.
  static const _points = [Offset(0, 1), Offset(.55, 0), Offset(.45, 1), Offset(1, 0)];
  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    Path()..addPolygon([for (final one in _points) Offset(one.dx * size.width, one.dy * size.height)], false),
    Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = 1.8..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round);
  @override
  bool shouldRepaint(PenLine old) => old.color != color;
}

const _parts = ['Reading', 'Section tests', 'Final test'];
// The first part of an exercise course, whose titles are checked.
const _concepts = 'Concepts';
// A part has its value below the name if both do not fit on one line.
typedef _PartSize = ({double height, bool below});
typedef _CardSizes = ({double textWidth, double title, List<_PartSize> parts, double card});
// Around the boxes of the section tests, and between the parts of a card.
const _boxGap = 3.0, _under = 5.0, _between = 8.0;

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  // What is done, finished steps and status by course id.
  Map<String, double> _progress = {};
  Map<String, CourseSteps> _steps = {};
  Map<String, CourseStatus> _status = {};
  ValueListenable<Points> _points = ValueNotifier(noPoints);
  ProgressStore? _store;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    GithubProgressSync.instance.revision.addListener(_refresh);
    Reminders.tapped.addListener(_answer);
    _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    GithubProgressSync.instance.revision.removeListener(_refresh);
    Reminders.tapped.removeListener(_answer);
    _pages?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed || state == AppLifecycleState.paused) unawaited(GithubProgressSync.instance.syncNow());
  }

  // A message about the performance was tapped. An answer is stored and the page stays as it is, the message itself opens the statistics.
  Future<void> _answer() async {
    final tap = Reminders.tapped.value;
    if (tap == null || _pages == null) return;
    Reminders.tapped.value = null;
    if (tap case (:final slump?, :final help?)) {
      await answerSlump(await ProgressStore.open(), slump, help);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Saved: ${help.title}')));
      return;
    }
    Navigator.of(context).popUntil((route) => route.isFirst);
    _go(NavPage.statistics);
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
    if (!mounted) return;
    loadProgressLook(prefs);
    if (_pages == null) {
      final last = prefs.getString(lastCourseKey);
      setState(() {
        _book = courses.where((course) => course.hasContent && course.id == last).firstOrNull;
        _page = _home = _book == null ? NavPage.courses : NavPage.read;
        _pages = PageController(initialPage: _home.index);
      });
    }
    // The app may have been opened by a message. The pages must be there first.
    WidgetsBinding.instance.addPostFrameCallback((_) { if (mounted) unawaited(_answer()); });
    final store = await ProgressStore.open();
    if (!mounted) return;
    await GithubProgressSync.instance.initialize(store);
    if (!mounted) return;
    setState(() {
      _progress = {for (final script in scripts.values) script.course.id: courseShare(store, script)};
      _steps = {for (final script in scripts.values) script.course.id: CourseSteps(store, script)};
      _status = {for (final course in courses) course.id: statusOf(course, store)};
      _points = store.points;
      _store = store;
    });
  }

  // The courses, the last book and the statistics lie side by side above the same bar. A swipe or the bar leads from one to the
  // other. The app begins in the last book, and the back key leads there. Before the first book it begins with the courses.
  PageController? _pages;
  NavPage _home = NavPage.courses, _page = NavPage.courses;
  // Where the bar is leading. The page in between is only passed.
  NavPage? _going;
  Course? _book;
  // Read shows the last opened book, or else suggests one.
  Course get _current {
    final readable = courses.where((course) => course.hasContent);
    bool read(Course course) => const [CourseStatus.active, CourseStatus.completed].contains(_status[course.id]) && (_steps[course.id]?.reading ?? false);
    return _book ?? readable.where((course) => !read(course)).firstOrNull ?? readable.first;
  }
  void _open(Course course) {
    setState(() => _book = course);
    _go(NavPage.read);
  }
  void _go(NavPage page) {
    if (page == _page) return;
    _going = page;
    _arrive(page);
    if (MediaQuery.disableAnimationsOf(context)) {
      _pages!.jumpToPage(page.index);
      _going = null;
    } else {
      unawaited(_pages!.animateToPage(page.index, duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic));
    }
  }
  void _arrive(NavPage page) {
    if (page == _page) return;
    // The time until now belongs to the page before.
    UseCounter.flush();
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      if (page == NavPage.read) _book = _current;
      _page = page;
    });
    // The book stores its place first.
    if (page == NavPage.courses) WidgetsBinding.instance.addPostFrameCallback((_) { if (mounted) unawaited(_refresh()); });
  }

  // Large text becomes smaller where the longest word would break in the middle.
  TextSpan _title(BuildContext context, Course course, Color ink, double width) {
    TextSpan span(String text, double size) => TextSpan(text: text,
      style: TextStyle(color: ink, fontSize: size, height: 1.3, fontWeight: FontWeight.w600));
    final words = course.title.split(' ');
    var size = 15.0;
    while (size > 1 && words.any((word) => _textSize(context, span(word, size), double.infinity).width > width)) { size -= .5; }
    return span(course.title, size);
  }
  // The German name stands on one line below the title, smaller if it has to be.
  TextSpan _german(Course course, Color color) => TextSpan(
    text: '(${course.german})',
    style: TextStyle(color: color, fontSize: 12, height: 1.4, letterSpacing: 0),
  );
  TextSpan _part(String name, Color ink) => TextSpan(text: name,
    style: TextStyle(color: ink, fontSize: 13, letterSpacing: 0));
  // The percentage or number at the end of a part.
  TextSpan _value(String text, Color color, [String? label]) => TextSpan(text: text, semanticsLabel: label,
    style: TextStyle(color: color, fontSize: 12, letterSpacing: 0, fontWeight: FontWeight.w600));
  double _textHeight(BuildContext context, TextSpan text, double width) => _textSize(context, text, width).height;
  Size _textSize(BuildContext context, TextSpan text, double width) {
    final painter = TextPainter(
      text: TextSpan(style: DefaultTextStyle.of(context).style, children: [text]),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
      strutStyle: StrutStyle.disabled,
    )..layout(maxWidth: width);
    final size = Size(painter.width.ceilToDouble(), painter.height.ceilToDouble());
    painter.dispose();
    return size;
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? const Color(0xffeeeeee) : const Color(0xff152332);
    final muted = dark ? const Color(0xffa3adb8) : const Color(0xff5b6875);
    final accent = dark ? const Color(0xff38bdf8) : const Color(0xff0369a1);
    final done = dark ? const Color(0xff4ade80) : const Color(0xff15803d);
    final panel = dark ? const Color(0xff15191e) : Colors.white;
    final background = dark ? Colors.black : const Color(0xfff2f4f6);
    final line = Look(context).line;
    // The numbers in the boxes grow only a little with the text size, so many boxes still fit.
    final boxScaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3);
    final box = Size(boxScaler.scale(17.5), boxScaler.scale(16));
    final statusHeight = math.max(18.0, MediaQuery.textScalerOf(context).scale(13) * 1.45);
    CourseStatus statusFor(Course course) => _status[course.id] ?? (course.hasContent ? CourseStatus.ready : CourseStatus.notReady);
    bool completed(Course course) => statusFor(course) == CourseStatus.completed;
    // Until "Start reading" was pressed, a card shows nothing as done.
    CourseSteps? steps(Course course) =>
      statusFor(course) == CourseStatus.active || completed(course) ? _steps[course.id] : null;
    double progressOf(Course course) => steps(course) == null ? 0 : _progress[course.id] ?? 0;

    Widget heading(String text) => Padding(
      padding: const EdgeInsets.only(top: 28, bottom: 12),
      child: Text(text, style: TextStyle(color: ink, fontSize: 16, fontWeight: FontWeight.w600)),
    );
    Widget grid(List<Widget Function(_CardSizes)> cards) => LayoutBuilder(builder: (context, space) {
      final columns = (space.maxWidth / 220).floor().clamp(2, 5);
      final width = (space.maxWidth - 14 * (columns - 1)) / columns;
      // All cards get the height of a started course with the longest title and the most tests.
      final title = courses.map((course) => _textHeight(context, _title(context, course, ink, width - 24), width - 24)
        + (course.german.isEmpty ? 0 : _textHeight(context, _german(course, muted), double.infinity))).reduce(math.max);
      final inner = width - 24 - 26;
      final most = scripts.values.map((script) => script.sheets.length).reduce(math.max);
      _PartSize sizeOf(String name, [String? widest]) {
        final height = _textHeight(context, _part(name, ink), inner);
        if (widest == null) return (height: math.max(18.0, height), below: false);
        final text = _textSize(context, _part(name, ink), double.infinity), value = _textSize(context, _value(widest, ink), inner);
        // The name may shrink a little before the value goes below it.
        final below = text.width * .85 + 4 + value.width > inner;
        return (height: math.max(18.0, below ? height + value.height : math.max(text.height, value.height)), below: below);
      }
      final parts = [sizeOf(_concepts, '100%'), sizeOf(_parts[1], '$most/$most'), sizeOf(_parts[2], '99/99')];
      final perRow = math.max(1, ((inner + _boxGap) / (box.width + _boxGap)).floor());
      final rows = (most / perRow).ceil();
      final sizes = (textWidth: width - 24, title: title, parts: parts,
        card: width * 9 / 16 + 10 + title + 12 + parts.fold(0.0, (sum, part) => sum + part.height) + 2 * _between
          + _under + 4 + _under + rows * (box.height + _boxGap) - _boxGap + 12);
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
      return completed(course) ? note(Icons.check_circle, 'Completed', done, FontWeight.w600)
        : note(Icons.menu_book_outlined, 'Not started', muted, FontWeight.w400);
    }
    Widget part(String name, bool isDone, _PartSize size, [TextSpan? value]) {
      final text = Text.rich(_part(name, ink), strutStyle: StrutStyle.disabled);
      final end = value == null ? null : Text.rich(value, strutStyle: StrutStyle.disabled);
      return SizedBox(height: size.height, child: Row(children: [
        Icon(isDone ? Icons.check_circle : Icons.radio_button_unchecked, size: 18,
          color: isDone ? done : ink, semanticLabel: isDone ? 'Done' : 'Not completed'),
        const SizedBox(width: 8),
        if (end == null) Expanded(child: text)
        else if (size.below) Expanded(child: Column(
          mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [text, end]))
        else ...[
          Expanded(child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: text)),
          const SizedBox(width: 4),
          end,
        ],
      ]));
    }
    // One box for each section test: its number, or a check once it is passed. On the way
    // there it fills up, with the answered questions or with the best result so far.
    Widget boxes(CourseSteps steps) {
      final color = steps.tests ? done : accent;
      return ExcludeSemantics(
        child: Wrap(spacing: _boxGap, runSpacing: _boxGap, children: [
          for (final MapEntry(key: number, value: passed) in steps.sectionTests.entries)
            if ((passed ? 1.0 : steps.shares[number]!, steps.running?.section == number) case (final share, final running)) Container(
              key: ValueKey('box-$number-${(share * 100).round()}'),
              width: box.width, height: box.height, alignment: Alignment.center,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(4), color: passed ? color : null,
                gradient: passed || share == 0 ? null : LinearGradient(begin: Alignment.bottomCenter, end: Alignment.topCenter,
                  colors: [accent.withValues(alpha: .5), accent.withValues(alpha: .5), Colors.transparent, Colors.transparent], stops: [0, share, share, 1]),
                border: Border.all(color: passed ? color : share > 0 || running ? accent : line)),
              child: passed ? Icon(Icons.check, size: boxScaler.scale(12), color: dark ? Colors.black : Colors.white)
                : Text('$number', textScaler: boxScaler, strutStyle: StrutStyle.disabled,
                  style: TextStyle(color: share > 0 || running ? ink : muted, fontSize: 10, height: 1, fontWeight: FontWeight.w600)),
            ),
        ]),
      );
    }
    // Reading and the section tests are blue on the way and green once they are done.
    List<Widget> started(Course course, CourseSteps steps, _CardSizes sizes) {
      final value = steps.reading ? 1.0 : progressOf(course);
      final last = steps.running?.section == null ? steps.running : null;
      final color = value >= 1 ? done : accent;
      Widget under(Widget child) => Padding(padding: const EdgeInsets.only(left: 26, top: _under, bottom: _between), child: child);
      return [
        part(conceptsOf(scripts[course.id]!).isEmpty ? _parts[0] : _concepts, steps.reading, sizes.parts[0], _value('${(value * 100).floor()}%', color)),
        under(LinearProgressIndicator(
          value: value, minHeight: 4, borderRadius: BorderRadius.circular(2),
          backgroundColor: accent.withValues(alpha: .18), valueColor: AlwaysStoppedAnimation(color),
        )),
        part(_parts[1], steps.tests, sizes.parts[1], _value('${steps.passed}/${steps.sections}',
          steps.tests ? done : accent, '${steps.passed} of ${steps.sections} passed')),
        under(boxes(steps)),
        // Only the final test is faded until it is passed, never the card or cover.
        Opacity(opacity: steps.finalTest || last != null ? 1 : .50, child: part(_parts[2], steps.finalTest, sizes.parts[2],
          last == null ? null : _value('${last.answered}/${last.count}', accent, '${last.answered} of ${last.count} answered'))),
      ];
    }
    Widget Function(_CardSizes) card(Course course) => (sizes) => Material(
      key: ValueKey('course-${course.id}'),
      color: panel,
      elevation: dark ? 0 : 1,
      shadowColor: const Color(0x55152332),
      borderRadius: BorderRadius.circular(8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        // An upcoming course has nothing to open yet.
        onTap: course.hasContent ? () => _open(course) : null,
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
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  // Measured inside the card, where the font is the one of the card.
                  Builder(builder: (context) => Text.rich(_title(context, course, ink, sizes.textWidth), strutStyle: StrutStyle.disabled)),
                  if (course.german.isNotEmpty) FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
                    child: Text.rich(_german(course, muted), strutStyle: StrutStyle.disabled)),
                ]),
              ),
              // Only a started course lists its parts.
              if (course.hasContent) const SizedBox(height: 12),
              if (statusFor(course) == CourseStatus.active) ...started(course, steps(course)!, sizes)
              else if (course.hasContent) status(course),
            ]),
          ),
        ]),
      ),
    );

    final overview = GithubRefresh(atStart: _home == NavPage.courses, afterRefresh: _refresh, background: background, builder: (context, physics) => SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          physics: physics,
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 28),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                HomeHeader(points: _points, onGithub: _github, onStats: () => _go(NavPage.statistics)),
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
        ),
      ));
    // The page to begin with is known a moment after the start.
    if (_pages == null) return Scaffold(backgroundColor: background);
    final book = _current;
    return PopScope(
      canPop: _page == _home,
      onPopInvokedWithResult: (popped, _) { if (!popped) _go(_home); },
      child: Scaffold(
        backgroundColor: background,
        body: NotificationListener<ScrollEndNotification>(
          onNotification: (end) {
            if (end.depth == 0 && end.metrics.axis == Axis.horizontal) {
              _going = null;
              _arrive(NavPage.values[_pages!.page!.round()]);
            }
            return false;
          },
          child: PageView(
            controller: _pages,
            onPageChanged: (index) { if (_going == null) _arrive(NavPage.values[index]); },
            // The courses and the book keep their place. The statistics are only built while they are on the screen.
            children: [
              _Kept(overview),
              _Kept(ReadingScreen(scripts[book.id]!, key: ValueKey('book-${book.id}'), visible: _page == NavPage.read, atStart: _home == NavPage.read)),
              if (_store case final store?) StatsPage(store) else const SizedBox.shrink(),
            ],
          ),
        ),
        bottomNavigationBar: BottomNav(page: _page, onTap: _go),
      ),
    );
  }
}

/// A page that stays as it is while another one is on the screen.
class _Kept extends StatefulWidget {
  final Widget child;
  const _Kept(this.child);
  @override
  State<_Kept> createState() => _KeptState();
}

class _KeptState extends State<_Kept> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;
  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}

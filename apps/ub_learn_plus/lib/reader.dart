import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_math_fork/flutter_math.dart' as tex;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:ub_content/ub_content.dart';
import 'package:ub_ui/ub_ui.dart';
import 'progress.dart';
import 'progress_circle.dart';
import 'progress_store.dart';
import 'github_progress.dart';
import 'github_refresh.dart';
import 'status.dart';
import 'tests.dart';

// One lazily built list item per lesson. Reading progress is measured by lesson
// and weighted by text length, so it never depends on estimated list heights.
class _Entry {
  final int sheet;
  final Lesson lesson;
  final bool first, last;
  const _Entry(this.sheet, this.lesson, {required this.first, required this.last});
}
class _Index {
  final Script script;
  _Index(this.script);
  static final _all = <String, _Index>{};
  static _Index of(Script script) => _all.putIfAbsent(script.course.id, () => _Index(script));

  late final List<_Entry> entries = [
    for (final (i, sheet) in script.sheets.indexed)
      for (final (j, lesson) in sheet.lessons.indexed)
        _Entry(i, lesson, first: j == 0, last: j == sheet.lessons.length - 1),
  ];
  late final List<double> starts = () {
    final sums = <double>[0];
    for (final entry in entries) {
      var length = 400;
      for (final block in entry.lesson.blocks) {
        length += switch (block) {
          TextBlock(:final text) => text.length,
          MathBlock() || FigureBlock() || HeadingBlock() => 60,
          CodeBlock(:final code) => 40 * '\n'.allMatches(code).length + 60,
          TableBlock(:final rows) => 50 * rows.length,
        };
      }
      sums.add(sums.last + length);
    }
    return [for (final sum in sums) sum / sums.last];
  }();
  int entryAt(double progress) {
    var index = entries.length - 1;
    while (index > 0 && starts[index] > progress) { index--; }
    return index;
  }

  // A plain substring check rules out most terms before running their slower regex.
  Iterable<MapEntry<String, RegExp>> _matchersIn(String text) {
    final lower = text.toLowerCase();
    return script.matchers.entries.where((entry) => lower.contains(entry.key.toLowerCase()));
  }
  final _terms = <String, List<String>>{};
  List<String> termsOf(Lesson lesson) => _terms.putIfAbsent(lesson.number, () {
    final text = [lesson.title, for (final block in lesson.theory) if (block is TextBlock) withoutMath(block.text)].join(' ');
    return [for (final entry in _matchersIn(text)) if (entry.value.hasMatch(text)) entry.key]
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
  });
  // Glossary matches depend only on the text, so compute them once per paragraph.
  final _links = <String, List<_Link>>{};
  List<_Link> linksIn(String text) => _links.putIfAbsent(text, () {
    final candidates = <_Link>[];
    for (final entry in _matchersIn(text)) {
      for (final match in entry.value.allMatches(text)) {
        candidates.add((start: match.start, end: match.end, term: entry.key));
      }
    }
    candidates.sort((a,b) => a.start == b.start ? b.end.compareTo(a.end) : a.start.compareTo(b.start));
    final links = <_Link>[];
    for (final candidate in candidates) {
      if (links.isEmpty || candidate.start >= links.last.end) links.add(candidate);
    }
    return links;
  });
}
typedef _Link = ({int start, int end, String term});

// Highlights and the last course are kept in the preferences, progress in the database.
// Mathematics I keeps the key from the time when it was the only course.
String marksKeyFor(Course course) => course.id == mathematik1.id ? 'reader.unclear.v3' : 'reader.unclear.v3.${course.id}';
const lastCourseKey = 'reader.lastCourse';
// Index of the sheet that a stored reading progress falls into.
int sheetAtProgress(Script script, double progress) {
  final index = _Index.of(script);
  return index.entries[index.entryAt(progress)].sheet;
}

// Where the menu leads: to a sheet, to the test of a sheet, or without a sheet to the final test.
typedef _Target = ({int? sheet, bool test});

class ReadingScreen extends StatefulWidget {
  final Script script;
  // The number of a lesson to look up. The reading position then stays as it was.
  final String? review;
  // The block of that lesson to begin with. Null for the beginning of the lesson.
  final String? reviewBlock;
  const ReadingScreen(this.script, {super.key, this.review, this.reviewBlock});
  @override
  State<ReadingScreen> createState() => _ReadingScreenState();
}

class _ReadingScreenState extends State<ReadingScreen> with WidgetsBindingObserver {
  static const blue = Color(0xff38bdf8);
  late final _Index _index = _Index.of(widget.script);
  late final List<_Entry> _entries = _index.entries;
  late final List<double> _starts = _index.starts;
  Course get _course => widget.script.course;
  final ScrollController _scroll = ScrollController();
  final ValueNotifier<double> _progress = ValueNotifier(0);
  static const _anchorKey = ValueKey('reading-anchor');
  final GlobalKey _viewportKey = GlobalKey();
  late final List<GlobalKey> _itemKeys = List.generate(_entries.length, (_) => GlobalKey());
  final GlobalKey _endKey = GlobalKey(), _reviewKey = GlobalKey();
  // The tests by sheet number, and the final test under null.
  final Map<int?, TestState> _tests = {};
  int _anchor = 0; // The topic placed at scroll offset zero.
  final Map<String, List<List<int>>> _marks = {};
  SharedPreferences? _prefs;
  ProgressStore? _store;
  final Map<int?, GlobalKey> _testKeys = {};
  // The test that was opened from the menu. Going there skips the text before
  // it, so it does not move the reading position.
  ({int? section})? _skippedTo;
  Timer? _saveTimer;
  bool _restoring = true, _scheduled = false;
  // Null until loaded. Until "Start reading" is pressed, looking around stores no progress.
  CourseStatus? _status;
  bool get _tracking => widget.review == null && (_status == CourseStatus.active || _status == CourseStatus.completed);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scroll.addListener(_scheduleUpdate);
    GithubProgressSync.instance.revision.addListener(_refreshStatus);
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final store = await ProgressStore.open();
    await GithubProgressSync.instance.initialize(store);
    if (!mounted) return;
    _prefs = prefs;
    loadProgressLook(prefs);
    _store = store;
    _status = statusOf(_course, store);
    if (_tracking) unawaited(prefs.setString(lastCourseKey, _course.id));
    final saved = savedProgress(store, _course);
    try {
      final stored = jsonDecode(prefs.getString(marksKeyFor(_course)) ?? '{}') as Map<String, dynamic>;
      for (final entry in stored.entries) {
        _marks[entry.key] = (entry.value as List).map((range) =>
          (range as List).map((n) => (n as num).toInt()).toList()).where((r) => r.length == 2).toList();
      }
    } catch (_) { _marks.clear(); }
    // Also covers readers who had reached the end before completion was stored.
    if (saved >= 0.999999) _markCompleted();
    final review = _entries.indexWhere((entry) => entry.lesson.number == widget.review);
    _goTo(review < 0 ? saved : _starts[review]);
    if (review >= 0 && widget.reviewBlock != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final block = _reviewKey.currentContext;
        // A little above it stands the title of its part.
        if (mounted && block != null) unawaited(Scrollable.ensureVisible(block, alignment: .08));
      });
    }
  }
  // The final test can complete the course.
  void _refreshStatus() {
    if (_store case final store? when mounted) setState(() => _status = statusOf(_course, store));
  }
  void _start() {
    final prefs = _prefs, store = _store;
    if (prefs == null || store == null || _tracking) return;
    unawaited(store.markStarted(_course));
    unawaited(prefs.setString(lastCourseKey, _course.id));
    setState(() => _status = CourseStatus.active);
    // Someone who only looked at the end has not read the course.
    if (_progress.value >= 0.999999 && !readingDone(store, _course)) { _goTo(0); } else { _saveProgress(); }
  }
  void _markCompleted() {
    if (!_tracking) return;
    final store = _store;
    if (store == null || store.read(_course)) return;
    unawaited(store.markRead(_course));
    _refreshStatus();
  }
  void _saveProgress() {
    final store = _store;
    if (store != null && !_restoring && _tracking) unawaited(store.savePosition(_course, _progress.value));
  }
  void _saveMarks() {
    final prefs = _prefs;
    if (prefs != null) unawaited(prefs.setString(marksKeyFor(_course), jsonEncode(_marks)));
  }
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      _saveProgress();
      unawaited(GithubProgressSync.instance.syncNow());
    }
  }

  RenderBox? _box(GlobalKey key) {
    final object = key.currentContext?.findRenderObject();
    return object is RenderBox && object.attached && object.hasSize ? object : null;
  }
  void _updateProgress() {
    if (!mounted || !_scroll.hasClients || _restoring) return;
    final viewport = _box(_viewportKey);
    if (viewport == null || !_scroll.position.hasContentDimensions) return;
    double? next;
    // The tests are no reading, so the end is where the script ends, not the final test.
    final end = _box(_endKey);
    final atEnd = end != null &&
      end.localToGlobal(Offset.zero, ancestor: viewport).dy + end.size.height <= viewport.size.height + 0.5;
    if (_skippedTo case final skipped?) {
      final test = switch (_testKeys[skipped.section]) { final key? => _box(key), null => null };
      final top = test?.localToGlobal(Offset.zero, ancestor: viewport).dy;
      if (atEnd || (top != null && top < viewport.size.height && top + test!.size.height > 0)) return;
      _skippedTo = null; // Back in the text, reading counts again.
    }
    if (atEnd) {
      next = 1;
    } else {
      for (var i = 0; i < _itemKeys.length; i++) {
        final box = _box(_itemKeys[i]);
        if (box == null || box.size.height <= 0) continue;
        final top = box.localToGlobal(Offset.zero, ancestor: viewport).dy;
        if (top + box.size.height <= 0) continue;
        final fraction = (-top / box.size.height).clamp(0.0, 1.0).toDouble();
        next = _starts[i] + fraction * (_starts[i + 1] - _starts[i]);
        break;
      }
    }
    if (next == 1) _markCompleted();
    if (next == null || (next - _progress.value).abs() < 0.0000001) return;
    _progress.value = next;
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 350), _saveProgress);
  }
  // Positions are read after layout, never while the offset is still changing.
  void _scheduleUpdate() {
    if (_scheduled) return;
    _scheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      _updateProgress();
    });
    WidgetsBinding.instance.scheduleFrame();
  }
  // Re-anchors the list at the target topic, so the topics in between are never built.
  void _goTo(double target) {
    final index = _index.entryAt(target);
    final fraction = ((target - _starts[index]) / (_starts[index + 1] - _starts[index])).clamp(0.0, 1.0).toDouble();
    _restoring = true;
    setState(() => _anchor = index);
    if (_scroll.hasClients) _scroll.jumpTo(0);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final box = _box(_itemKeys[index]);
      if (box != null && _scroll.hasClients && fraction > 0) {
        final offset = fraction * box.size.height;
        final max = _scroll.position.maxScrollExtent;
        _scroll.jumpTo(offset < max ? offset : max);
      }
      _restoring = false;
      _progress.value = target;
      _saveProgress();
      _scheduleUpdate();
    });
  }
  // Opens a test and brings it to the top of the screen.
  void _goToTest(int? section) {
    final index = section == null ? _entries.length - 1
      : _entries.lastIndexWhere((entry) => widget.script.numberOf(entry.sheet) == section);
    _skippedTo = index == _index.entryAt(_progress.value) ? null : (section: section);
    _tests.putIfAbsent(section, TestState.new).open = true;
    _restoring = true;
    setState(() => _anchor = section == null ? _entries.length : index);
    if (_scroll.hasClients) _scroll.jumpTo(0);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final test = _testKeys[section]?.currentContext;
      if (test != null) unawaited(Scrollable.ensureVisible(test));
      _restoring = false;
      _scheduleUpdate();
    });
  }
  void _select(_Target target) {
    final sheet = target.sheet;
    if (target.test) {
      _goToTest(sheet == null ? null : widget.script.numberOf(sheet));
    } else if (sheet != null) {
      _skippedTo = null;
      _jump(sheet);
    }
  }
  // One list: every sheet, followed by its test, and the final test at the end.
  List<PopupMenuEntry<_Target>> _menu(Color ink, Color accent) {
    final script = widget.script;
    PopupMenuItem<_Target> item(String key, String text, _Target target) => PopupMenuItem(
      key: ValueKey('menu-$key'), value: target, height: 44,
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
      child: Text(text, style: TextStyle(color: target.test ? accent : ink, fontSize: 15, height: 1.3, fontWeight: FontWeight.w500)),
    );
    return [
      for (final (i, sheet) in script.sheets.indexed) ...[
        item('$i', '${script.label} ${script.numberOf(i)} · ${sheet.title}', (sheet: i, test: false)),
        if (widget.review == null) item('test-$i', 'Test ${script.numberOf(i)}', (sheet: i, test: true)),
      ],
      if (widget.review == null) item('final', 'Final test', (sheet: null, test: true)),
    ];
  }
  void _jump(int sheet) => _goTo(_starts[_entries.indexWhere((e) => e.sheet == sheet)]);
  void _editMark(String id, int start, int end, bool add) {
    if (end <= start || start < 0) return;
    setState(() {
      final ranges = List<List<int>>.from(_marks[id] ?? []);
      if (add) {
        ranges.add([start, end]);
        ranges.sort((a,b) => a[0].compareTo(b[0]));
        final merged = <List<int>>[];
        for (final r in ranges) {
          if (merged.isNotEmpty && r[0] <= merged.last[1]) {
            if (r[1] > merged.last[1]) merged.last[1] = r[1];
          } else { merged.add(List<int>.from(r)); }
        }
        _marks[id] = merged;
      } else {
        final kept = <List<int>>[];
        for (final r in ranges) {
          if (r[1] <= start || r[0] >= end) { kept.add(r); }
          else {
            if (r[0] < start) kept.add([r[0], start]);
            if (r[1] > end) kept.add([end, r[1]]);
          }
        }
        if (kept.isEmpty) { _marks.remove(id); } else { _marks[id] = kept; }
      }
    });
    _saveMarks();
  }
  void _toggleFormula(String id) {
    setState(() {
      if (_marks.containsKey(id)) { _marks.remove(id); }
      else { _marks[id] = [[0, 1]]; }
    });
    _saveMarks();
  }
  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    GithubProgressSync.instance.revision.removeListener(_refreshStatus);
    _saveTimer?.cancel();
    _saveProgress();
    _scroll.removeListener(_scheduleUpdate);
    _scroll.dispose();
    _progress.dispose();
    super.dispose();
  }

  // Reading about a mistake leaves the tests out.
  Widget _test(int? section) {
    final store = _store;
    if (store == null || widget.review != null) return const SizedBox.shrink();
    return Padding(
      key: _testKeys.putIfAbsent(section, () => GlobalKey()),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 34),
      child: Center(heightFactor: 1, child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: TestPanel(widget.script, section, store, _tests.putIfAbsent(section, TestState.new),
          started: _tracking, onScore: _refreshStatus),
      )),
    );
  }

  Widget _item(int index, Color ink, Color accent) {
    if (index == _entries.length) return _test(null);
    final entry = _entries[index];
    final lesson = Padding(
      key: _itemKeys[index],
      padding: EdgeInsets.fromLTRB(16, index == 0 ? 24 : 0, 16,
        entry.last ? 30 : 0),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (entry.first)
              Container(
                padding: const EdgeInsets.only(bottom: 15, top: 8),
                decoration: BoxDecoration(border: Border(bottom: BorderSide(color: accent.withValues(alpha: .45)))),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${widget.script.heading.toUpperCase()} ${widget.script.numberOf(entry.sheet)}', style: TextStyle(color: ink,
                    fontWeight: FontWeight.w800, letterSpacing: 1.0, fontSize: 12)),
                  const SizedBox(height: 8),
                  Text(widget.script.sheets[entry.sheet].title, style: TextStyle(color: ink, fontSize: 25, fontWeight: FontWeight.w800, decoration: TextDecoration.underline, decorationColor: ink)),
                ]),
              ),
            _LessonView(index: _index, lesson: entry.lesson,
              target: entry.lesson.number == widget.review ? widget.reviewBlock : null, targetKey: _reviewKey,
              marks: _marks, onMark: _editMark, onFormula: _toggleFormula),
          ]),
        ),
      ),
    );
    if (!entry.last) return lesson;
    return Column(children: [
      lesson,
      // The text ends here; only tests follow.
      if (index == _entries.length - 1) Padding(
        key: _endKey,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
        child: Column(children: [
          Icon(Icons.flag_rounded, color: accent, size: 32),
          const SizedBox(height: 12),
          Text('Reading complete', textAlign: TextAlign.center, style: TextStyle(color: ink, fontWeight: FontWeight.w700)),
        ]),
      ),
      _test(widget.script.numberOf(entry.sheet)),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final background = dark ? Colors.black : Colors.white;
    final ink = dark ? const Color(0xffeeeeee) : const Color(0xff152332);
    final accent = dark ? blue : const Color(0xff0369a1);
    final screen = MediaQuery.sizeOf(context), edges = MediaQuery.paddingOf(context);
    final menuWidth = math.min(screen.width - 32, 400.0);
    final menuHeight = math.max(200.0, screen.height - edges.vertical - 92);
    return PopScope(
      // The home page shows this progress, so store it before leaving.
      onPopInvokedWithResult: (_, _) => _saveProgress(),
      child: Scaffold(
      backgroundColor: background,
      bottomNavigationBar: _status != CourseStatus.ready || widget.review != null ? null : SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          child: Center(heightFactor: 1, child: FilledButton.icon(
            onPressed: _start,
            icon: const Icon(Icons.auto_stories, size: 20),
            label: const Text('Start reading'),
            style: FilledButton.styleFrom(
              backgroundColor: accent,
              foregroundColor: dark ? Colors.black : Colors.white,
              minimumSize: const Size(220, 48),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          )),
        ),
      ),
      body: SafeArea(
        child: Column(children: [
          Stack(alignment: Alignment.center, children: [
          ValueListenableBuilder<double>(
            valueListenable: _progress,
            builder: (context, progress, _) {
              // Looking around in a course that was not started is no progress.
              final shown = widget.review == null && !_tracking ? 0.0 : progress;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Center(
                  heightFactor: 1,
                  // Holding the circle changes its look, so the menu's hint must not open then.
                  child: TooltipVisibility(visible: false, child: PopupMenuButton<_Target>(
                    tooltip: 'Jump to a section or test',
                    onSelected: _select,
                    itemBuilder: (_) => _menu(ink, accent),
                    // Opens right below the circle, in the middle of the screen.
                    position: PopupMenuPosition.under,
                    offset: Offset((64 - menuWidth) / 2, 4),
                    constraints: BoxConstraints(minWidth: menuWidth, maxWidth: menuWidth, maxHeight: menuHeight),
                    color: dark ? const Color(0xff15191e) : Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    borderRadius: BorderRadius.circular(32),
                    child: GestureDetector(
                      onLongPress: () {
                        unawaited(Feedback.forLongPress(context));
                        unawaited(chooseProgressLook(context, shown));
                      },
                      child: ProgressCircle(shown),
                    ),
                  )),
                ),
              );
            },
          ),
          if (Navigator.canPop(context))
            Positioned(left: 4, child: BackButton(color: ink)),
          ]),
          Expanded(
            child: NotificationListener<ScrollMetricsNotification>(
              onNotification: (_) { _scheduleUpdate(); return false; },
              child: GithubRefresh(afterRefresh: () async => _refreshStatus(), child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                key: _viewportKey,
                controller: _scroll,
                center: _anchorKey,
                slivers: [
                  SliverList.builder(
                    itemCount: _anchor,
                    itemBuilder: (_, i) => _item(_anchor - 1 - i, ink, accent),
                  ),
                  SliverList.builder(
                    key: _anchorKey,
                    itemCount: _entries.length + 1 - _anchor,
                    itemBuilder: (_, i) => _item(_anchor + i, ink, accent),
                  ),
                ],
              )),
            ),
          ),
        ]),
      ),
      ),
    );
  }
}

// The script of a course that has no theory yet: same page, no text.
class BlankScriptScreen extends StatelessWidget {
  final Course course;
  const BlankScriptScreen(this.course, {super.key});
  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? const Color(0xffeeeeee) : const Color(0xff152332);
    return Scaffold(
      backgroundColor: dark ? Colors.black : Colors.white,
      body: SafeArea(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Stack(alignment: Alignment.center, children: [
            const Padding(padding: EdgeInsets.symmetric(vertical: 6), child: ProgressCircle(0)),
            Positioned(left: 4, child: BackButton(color: ink)),
          ]),
          Expanded(child: GithubRefresh(child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
            children: [Text(course.title, style: TextStyle(color: ink, fontSize: 25, fontWeight: FontWeight.w800, decoration: TextDecoration.underline, decorationColor: ink))],
          ))),
        ]),
      ),
    );
  }
}

Color theoryColor(bool target, bool dark) => dark ? const Color(0xffeeeeee) : const Color(0xff152332);

typedef MarkCallback = void Function(String, int, int, bool);
class _LessonView extends StatelessWidget {
  final _Index index;
  final Lesson lesson;
  final Map<String, List<List<int>>> marks;
  final MarkCallback onMark;
  final void Function(String) onFormula;
  // The block to which a test leads, and the key to find it.
  final String? target;
  final GlobalKey targetKey;
  const _LessonView({required this.index, required this.lesson, this.target, required this.targetKey, required this.marks, required this.onMark, required this.onFormula});

  void _showDefinitions(BuildContext context, List<String> terms, {String? single}) {
    final glossary = index.script.glossary;
    final thisContext = context;
    String query = '';
    showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(builder: (context, update) {
        final entries = single != null ? <String>[single]
            : query.trim().isEmpty ? terms
            : (glossary.keys.where((term) => term.toLowerCase().contains(query.trim().toLowerCase())).toList()..sort());
        return AlertDialog(
          title: Text(single ?? 'Technical definitions'),
          content: SizedBox(
            width: 360,
            child: single != null
                ? SingleChildScrollView(child: SelectionArea(child: MathText(glossary[single]!, style: const TextStyle(fontSize: _textSize, height: 1.5))))
                : SizedBox(height: 400, child: Column(children: [
                    TextField(
                      onChanged: (value) => update(() {query = value;}),
                      decoration: const InputDecoration(prefixIcon: Icon(Icons.search),
                        hintText: 'Search all definitions', isDense: true),
                    ),
                    const SizedBox(height: 10),
                    Expanded(child: entries.isEmpty
                      ? const Center(child: Text('No matching term'))
                      : ListView.separated(
                        itemCount: entries.length,
                        separatorBuilder: (_, _) => const Divider(),
                        itemBuilder: (_, i) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(entries[i], style: TextStyle(
                              fontWeight: FontWeight.bold)),
                            const SizedBox(height: 5),
                            SelectionArea(child: MathText(glossary[entries[i]]!, style: const TextStyle(fontSize: _textSize, height: 1.5))),
                          ]),
                        ),
                      )),
                  ])),
          ),
          actions: [
            if (single != null) TextButton(onPressed: () {
              Navigator.pop(context);
              _showDefinitions(thisContext, terms);
            }, child: const Text('All definitions')),
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
          ],
        );
      }),
    );
  }

  Widget _section(String title, Color color, List<Widget> children) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: TextStyle(color: color, fontSize: 17, fontWeight: FontWeight.w800, decoration: TextDecoration.underline, decorationColor: color)),
        const SizedBox(height: 10),
        ...children,
      ]),
    );
  }

  Widget _lead(String label, Color ink) => Padding(
    padding: const EdgeInsets.only(top: 5, bottom: 6),
    child: Text(label, style: TextStyle(color: ink, fontWeight: FontWeight.w700, fontSize: 14)),
  );

  Widget _block(BuildContext context, Block block, Color ink, bool dark, {bool links = true}) {
    final id = block.id;
    final terms = index.termsOf(lesson);
    return Padding(
      key: id == target ? targetKey : null,
      padding: EdgeInsets.only(top: block is HeadingBlock && block.position > 1 ? 9 : 0,
        bottom: switch (block) {TableBlock() => 14, FigureBlock() => 0, HeadingBlock() => 7, _ => 11}),
      child: switch (block) {
        HeadingBlock(:final position, :final title) => Semantics(header: true, child: MathText('${lesson.number}.$position  $title',
          key: ValueKey(id), style: TextStyle(color: ink, fontSize: _textSize, height: 1.35, fontWeight: FontWeight.w700))),
        TextBlock(:final text) => _LinkedTheory(
          key: ValueKey(id), index: index, text: text, ink: ink, dark: dark, marks: marks[id] ?? [],
          onTerm: links ? (term) => _showDefinitions(context, terms, single: term) : null,
          onMark: (start, end, add) => onMark(id, start, end, add),
        ),
        MathBlock(:final tex) => _Formula(expression: tex, marked: marks.containsKey(id), onTap: () => onFormula(id)),
        CodeBlock(:final code, :final highlighted) => _Code(key: ValueKey(id), code: code, highlighted: highlighted,
          marked: marks.containsKey(id), onTap: () => onFormula(id)),
        TableBlock(:final rows) => _TheoryTable(data: rows),
        FigureBlock() => const _ComplexPlane(),
      },
    );
  }

  List<Widget> _example(BuildContext context, String label, Example example, Color ink, bool dark) => [
    Divider(color: ink.withValues(alpha: .18), height: 20),
    _lead(label, ink),
    _lead('Problem', ink),
    for (final block in example.problem) _block(context, block, ink, dark),
    _lead('Solution', ink),
    for (final block in example.solution) _block(context, block, ink, dark),
  ];

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? const Color(0xffeeeeee) : const Color(0xff152332);
    final target = theoryColor(true, dark);
    return Padding(
      padding: const EdgeInsets.only(top: 23, bottom: 4),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(lesson.number, style: TextStyle(color: ink, fontWeight: FontWeight.w700, letterSpacing: 1.0)),
        const SizedBox(height: 5),
        Text(lesson.title, style: TextStyle(fontSize: 21, fontWeight: FontWeight.w700, color: ink, decoration: TextDecoration.underline, decorationColor: ink)),
        const SizedBox(height: 10),
        _section('General theory', theoryColor(false, dark), [
          for (final block in lesson.general)
            _block(context, block, ink, dark),
          for (final (label, example) in lesson.examples) ..._example(context, label, example, ink, dark),
        ]),
        if (lesson.worksheet.isNotEmpty) _section('Original worksheet · ${lesson.worksheetLabel}', target, [
          _lead('English', ink),
          for (final block in lesson.worksheetEnglish) _block(context, block, ink, dark, links: false),
          _lead('German', ink),
          for (final block in lesson.worksheet) _block(context, block, ink, dark, links: false),
        ]),
        if (lesson.worksheetUrl case final url?) _section('Original worksheet · ${lesson.worksheetLabel}', target, [
          _SheetLink(url),
        ]),
        if (lesson.targeted.isNotEmpty) _section('Targeted theory', target, [
          for (final block in lesson.targeted) _block(context, block, ink, dark),
          if (lesson.worked case final worked? when lesson.approach.isEmpty) ..._example(context, 'Worked example', worked, ink, dark),
        ]),
        if (lesson.approach.isNotEmpty) _section('Approach', target, [
          for (final block in lesson.approach) _block(context, block, ink, dark),
          if (lesson.worked case final worked?) ..._example(context, 'Example like ${lesson.worksheetLabel}', worked, ink, dark),
        ]),
        Divider(color: ink.withValues(alpha: .14), height: 20),
      ]),
    );
  }
}

final _pieceCache = <String, List<InlinePiece>>{};
List<InlinePiece> _piecesFor(String text) =>
  _pieceCache.putIfAbsent(text, () => parseInline(text));

const _textSize = 16.0;

class _LinkedTheory extends StatefulWidget {
  final _Index index;
  final String text;
  final Color ink;
  final bool dark;
  final List<List<int>> marks;
  // Null turns glossary links off.
  final void Function(String)? onTerm;
  final void Function(int, int, bool) onMark;
  const _LinkedTheory({super.key, required this.index, required this.text, required this.ink, required this.dark,
    required this.marks, this.onTerm, required this.onMark});
  @override
  State<_LinkedTheory> createState() => _LinkedTheoryState();
}
class _LinkedTheoryState extends State<_LinkedTheory> {
  final _paragraph = GlobalKey();
  final Map<String, TapGestureRecognizer> _recognizers = {};
  @override
  void didUpdateWidget(covariant _LinkedTheory oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.text != oldWidget.text) {
      for (final r in _recognizers.values) { r.dispose(); }
      _recognizers.clear();
    }
  }
  @override
  void dispose() {
    for (final r in _recognizers.values) { r.dispose(); }
    super.dispose();
  }

  // The selected part, counted in characters of the ordinary text.
  (int, int) _selectedRange() {
    final paragraph = _paragraph.currentContext?.findRenderObject();
    if (paragraph is! RenderParagraph) return (0, 0);
    // SelectionListener cannot be used: its offsets depend on the line layout as
    // soon as a paragraph contains formulas.
    // ignore: invalid_use_of_visible_for_testing_member
    final selections = paragraph.selections.where((selection) => !selection.isCollapsed);
    if (selections.isEmpty) return (0, 0);
    final start = selections.map((s) => s.start).reduce(math.min);
    final end = selections.map((s) => s.end).reduce(math.max);
    // There, each formula counts as one character.
    int withoutFormulas(int offset) => offset - '\uFFFC'.allMatches(paragraph.text.toPlainText().substring(0, offset)).length;
    return (withoutFormulas(start), withoutFormulas(end));
  }
  // Marks count characters of the ordinary text; formulas drawn as widgets have none.
  TextSpan _linkedSpan() {
    const size = _textSize;
    final markColor = widget.dark ? const Color(0xff174a80) : const Color(0xffbae6fd);
    final spans = <InlineSpan>[];
    var offset = 0;
    final linkColor = definitionColor(widget.dark);
    for (final piece in _piecesFor(widget.text)) {
      switch (piece) {
        case TexPiece(:final tex):
          final marked = widget.marks.any((range) => range[0] < offset && offset < range[1]);
          spans.add(texSpan(tex, size: size, color: widget.ink, background: marked ? markColor : null));
        case TextPiece(:final text, :final font):
          final links = widget.onTerm == null || font != MathFont.none ? const <_Link>[] : widget.index.linksIn(text);
          final tones = font == MathFont.code ? codeTones(text) : const <ToneRange>[];
          final bounds = <int>{0, text.length};
          for (final range in tones) { bounds.add(range.start); bounds.add(range.end); }
          for (final link in links) { bounds.add(link.start); bounds.add(link.end); }
          for (final range in widget.marks) {
            bounds.add((range[0] - offset).clamp(0, text.length).toInt());
            bounds.add((range[1] - offset).clamp(0, text.length).toInt());
          }
          final sorted = bounds.toList()..sort();
          for (var i = 0; i < sorted.length - 1; i++) {
            final start = sorted[i], end = sorted[i + 1];
            final link = links.where((link) => link.start <= start && end <= link.end).firstOrNull;
            final marked = widget.marks.any((range) => range[0] <= offset + start && offset + end <= range[1]);
            final tone = tones.where((range) => range.start <= start && end <= range.end).firstOrNull?.tone;
            final color = link != null ? linkColor : tone?.color(widget.dark) ?? widget.ink;
            TapGestureRecognizer? recognizer;
            if (link != null) {
              recognizer = _recognizers.putIfAbsent('${offset + link.start}:${link.term}', TapGestureRecognizer.new)
                ..onTap = () => widget.onTerm!(link.term);
            }
            spans.add(TextSpan(
              text: text.substring(start, end),
              recognizer: recognizer,
              style: (mathStyle(font, size) ?? const TextStyle()).copyWith(
                color: color,
                backgroundColor: marked ? markColor : null,
              ),
            ));
          }
          offset += text.length;
      }
    }
    return TextSpan(style: TextStyle(color: widget.ink, fontSize: size, height: 1.65), children: spans);
  }
  @override
  Widget build(BuildContext context) {
    return SelectionArea(
      contextMenuBuilder: (context, state) {
        final (start, end) = _selectedRange();
        return AdaptiveTextSelectionToolbar.buttonItems(
          anchors: state.contextMenuAnchors,
          buttonItems: [
            ...state.contextMenuButtonItems,
            if (end > start) ...[
              ContextMenuButtonItem(label: 'Mark unclear', onPressed: () {
                ContextMenuController.removeAny(); widget.onMark(start, end, true);
              }),
              ContextMenuButtonItem(label: 'Clear highlight', onPressed: () {
                ContextMenuController.removeAny(); widget.onMark(start, end, false);
              }),
            ],
          ],
        );
      },
      child: Builder(builder: (context) => RichText(
          key: _paragraph,
          text: _linkedSpan(),
          // Lines that hold only maths stay as high as the others.
          strutStyle: const StrutStyle(fontSize: _textSize, height: 1.65),
          textScaler: MediaQuery.textScalerOf(context),
          selectionRegistrar: SelectionContainer.maybeOf(context),
          selectionColor: const Color(0x8838bdf8),
        )),
    );
  }
}
class _Formula extends StatelessWidget {
  final String expression;
  final bool marked;
  final VoidCallback onTap;
  const _Formula({required this.expression, required this.marked, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? const Color(0xffeeeeee) : const Color(0xff152332);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 10),
        // Only a formula marked as unclear gets a background.
        decoration: BoxDecoration(color: marked ? const Color(0x2938bdf8) : null, borderRadius: BorderRadius.circular(8)),
        child: FittedBox(fit: BoxFit.scaleDown, child: tex.Math.tex(expression,
          mathStyle: tex.MathStyle.display, textStyle: TextStyle(fontSize: 21, color: ink),
          onErrorFallback: (_) => Text(expression, style: TextStyle(color: ink)))),
      ),
    );
  }
}
// Program code. Long lines make the text a little smaller; if that is not
// enough, the code scrolls sideways instead of wrapping.
class _Code extends StatelessWidget {
  final String code;
  final bool highlighted, marked;
  final VoidCallback onTap;
  const _Code({super.key, required this.code, required this.highlighted, required this.marked, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? const Color(0xffeeeeee) : const Color(0xff152332);
    final spans = highlighted
        ? codeSpans(code, dark: dark)
        : [TextSpan(text: code)];
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 8),
        // Only code marked as unclear gets a background.
        decoration: BoxDecoration(color: marked ? const Color(0x2938bdf8) : null, borderRadius: BorderRadius.circular(8)),
        child: LayoutBuilder(builder: (context, box) {
          // Every character of the font is 0.6 times as wide as the font size.
          final longest = code.split('\n').map((line) => line.length).reduce(math.max);
          final fitting = (box.maxWidth - 1) / (MediaQuery.textScalerOf(context).scale(.6 * 13) / 13 * math.max(longest, 1));
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Text.rich(TextSpan(children: spans), softWrap: false,
              style: TextStyle(fontFamily: codeFont, fontFeatures: codeFeatures, letterSpacing: 0,
                color: ink, fontSize: fitting.clamp(11.0, 13.0), height: 1.6)),
          );
        }),
      ),
    );
  }
}
// Opens the official exercise sheet in the browser.
class _SheetLink extends StatelessWidget {
  final String url;
  const _SheetLink(this.url);
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: 11), child: OutlinedButton.icon(
    icon: const Icon(Icons.picture_as_pdf_outlined, size: 20),
    label: const Text('Open the sheet'),
    style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48),
      foregroundColor: Theme.of(context).brightness == Brightness.dark ? const Color(0xff38bdf8) : const Color(0xff0369a1)),
    onPressed: () async {
      final messenger = ScaffoldMessenger.maybeOf(context);
      var opened = false;
      try { opened = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication); } catch (_) {}
      if (!opened) messenger?.showSnackBar(SnackBar(content: Text('Could not open $url')));
    },
  ));
}

class _TheoryTable extends StatelessWidget {
  final List<List<String>> data;
  const _TheoryTable({required this.data});
  // A cell that is one formula shrinks to its column instead of wrapping.
  Widget _cell(String text, TextStyle style) {
    final formula = text.startsWith(r'$') && text.indexOf(r'$', 1) == text.length - 1;
    final child = MathText(text, style: style, textAlign: TextAlign.center, softWrap: !formula);
    return formula ? FittedBox(fit: BoxFit.scaleDown, child: child) : child;
  }
  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? Colors.white : const Color(0xff152332);
    final blue = dark ? const Color(0xff38bdf8) : const Color(0xff0369a1);
    return Table(
        border: TableBorder.all(color: blue.withValues(alpha: .3), borderRadius: BorderRadius.circular(8)),
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        children: [
          for(var r=0;r<data.length;r++)
            TableRow(children:[
              for(final cell in data[r])
                Padding(padding: const EdgeInsets.symmetric(horizontal: 3,vertical: 10),
                  child: _cell(cell, TextStyle(fontSize: 13, color: ink,
                    fontWeight: r==0 ? FontWeight.w700 : FontWeight.normal))),
            ]),
        ],
    );
  }
}

class _ComplexPlane extends StatelessWidget {
  const _ComplexPlane();
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 170, child: CustomPaint(painter: _PlanePainter(Theme.of(context).brightness == Brightness.dark)));
}
class _PlanePainter extends CustomPainter {
  final bool dark;
  _PlanePainter(this.dark);
  @override
  void paint(Canvas canvas, Size size) {
    final ink = dark ? Colors.white : const Color(0xff152332);
    final blue = const Color(0xff38bdf8);
    final axis = Paint()..color=ink.withValues(alpha:.5)..strokeWidth=1.2;
    final vector = Paint()..color=blue..strokeWidth=2.2;
    final o=Offset(size.width*.24,size.height*.78);
    final z=Offset(size.width*.75,size.height*.22);
    canvas.drawLine(Offset(10,o.dy),Offset(size.width-10,o.dy),axis);
    canvas.drawLine(Offset(o.dx,size.height-10),Offset(o.dx,10),axis);
    canvas.drawLine(o,z,vector);
    canvas.drawCircle(z,4,vector);
    canvas.drawLine(z,Offset(z.dx,o.dy),axis);
    canvas.drawLine(z,Offset(o.dx,z.dy),axis);
    void label(String text, Offset at, Color color) {
      final p=TextPainter(text: TextSpan(text:text,style:TextStyle(color:color,fontSize:13)),textDirection:TextDirection.ltr)..layout();
      p.paint(canvas,at);
    }
    label('Re',Offset(size.width-24,o.dy+4),ink);
    label('Im',Offset(o.dx+5,3),ink);
    label('z=a+bi',z+const Offset(-20,-23),blue);
    label('a',Offset(z.dx,o.dy+4),ink);
    label('b',Offset(o.dx-16,z.dy-8),ink);
    label('|z|',Offset((o.dx+z.dx)/2-18,(o.dy+z.dy)/2-18),blue);
  }
  @override
  bool shouldRepaint(covariant _PlanePainter oldDelegate) => oldDelegate.dark != dark;
}

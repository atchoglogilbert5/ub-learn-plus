import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_math_fork/flutter_math.dart' as tex;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:ub_content/ub_content.dart';
import 'package:ub_ui/ub_ui.dart';
import 'code_screen.dart';
import 'diagram_view.dart';
import 'figure_view.dart';
import 'look.dart';
import 'progress.dart';
import 'progress_circle.dart';
import 'progress_store.dart';
import 'github_progress.dart';
import 'github_refresh.dart';
import 'highlight.dart';
import 'status.dart';
import 'tests.dart';
import 'unclear.dart';
import 'usage.dart';

// Reading progress is weighted by text length, so it never depends on estimated list heights.
// Diagrams do not count: while one scrolls by, the progress stands still.
class _Entry {
  final int sheet;
  final Lesson lesson;
  final bool first, last;
  const _Entry(this.sheet, this.lesson, {required this.first, required this.last});
}
// One lazily built list item: a title, a block of a lesson, the end of the script or a test.
// The items are small, so that scrolling stays smooth: a lesson is never built all at once.
enum _Kind { text, end, test }
typedef _Build = Widget Function(BuildContext context, _LessonView view, Color ink, bool dark);
class _Part {
  final _Kind kind;
  final int entry;
  final Block? block;
  // What the page of a lecture says is one part with several blocks.
  final List<Block> slide;
  final _Build? build;
  // The sheet number of a test, null for the final test.
  final int? section;
  const _Part(this.entry, _Build this.build, [this.block, this.slide = const []]) : kind = _Kind.text, section = null;
  const _Part.end(this.entry) : kind = _Kind.end, block = null, slide = const [], build = null, section = null;
  const _Part.test(this.entry, this.section) : kind = _Kind.test, block = null, slide = const [], build = null;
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
  late final List<_Part> parts = [
    for (final (i, entry) in entries.indexed) ...[
      ..._LessonView.partsOf(i, entry),
      // The text ends here; only tests follow.
      if (i == entries.length - 1) _Part.end(i),
      if (entry.last) _Part.test(i, script.numberOf(entry.sheet)),
    ],
    _Part.test(entries.length - 1, null),
  ];
  late final int end = parts.indexWhere((part) => part.kind == _Kind.end);
  int _length(Block? block) => switch (block) {
    null => 0,
    TextBlock(:final text) => text.length,
    MathBlock() || HeadingBlock() => 60,
    CodeBlock(:final code) => 40 * '\n'.allMatches(code).length + 60,
    TableBlock(:final rows) => 50 * rows.length,
    DiagramBlock() || FigureBlock() => 0,
  };
  static bool _reads(_Part part) => part.kind == _Kind.text && part.block is! FigureBlock && part.block is! DiagramBlock;
  int _lengthOf(_Part part) => part.slide.fold(_length(part.block), (sum, block) => sum + _length(block));
  // Titles and labels of a lesson count this much together.
  static const _titles = 400;
  late final List<double> starts = () {
    final sums = <double>[0];
    for (final entry in entries) {
      sums.add(sums.last + entry.lesson.blocks.fold(_titles, (sum, block) => sum + _length(block)));
    }
    return [for (final sum in sums) sum / sums.last];
  }();
  // Where each part starts, and the end. Tests are no reading, so they have no length.
  late final List<double> partStarts = () {
    final counts = List.filled(entries.length, 0), sums = List.filled(entries.length, 0.0);
    for (final part in parts.where(_reads)) {
      counts[part.entry]++;
      sums[part.entry] += _lengthOf(part);
    }
    final result = <double>[], done = List.filled(entries.length, 0.0);
    for (final part in parts) {
      final i = part.entry, from = starts[i], to = starts[i + 1];
      if (part.kind != _Kind.text) { result.add(to); continue; }
      result.add(from + (to - from) * done[i]);
      if (_reads(part)) done[i] += (_lengthOf(part) + _titles / counts[i]) / (sums[i] + _titles);
    }
    return result..add(1);
  }();
  int partAt(double progress) {
    var index = end;
    while (index > 0 && partStarts[index] > progress) { index--; }
    return index;
  }
  int entryAt(double progress) {
    var index = entries.length - 1;
    while (index > 0 && starts[index] > progress) { index--; }
    return index;
  }

  late final _blocks = {for (final entry in entries) for (final block in entry.lesson.blocks) block.id: (entry.lesson, block)};
  /// The words of a mark.
  String wordsOf(String mark, List<List<int>> ranges) {
    final id = placeOfMark(mark);
    if (_blocks[id] case (final lesson, final block)?) return unclearText(lesson, block, ranges);
    final lesson = entries.where((entry) => titleId(entry.lesson) == id).firstOrNull?.lesson;
    return lesson == null ? '' : unclearText(lesson, null, ranges);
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

// The last course is kept in the preferences.
const lastCourseKey = 'reader.lastCourse';
// Index of the sheet that a stored reading progress falls into.
int sheetAtProgress(Script script, double progress) {
  final index = _Index.of(script);
  return index.entries[index.entryAt(progress)].sheet;
}

// Where the menu leads: to a sheet, to the test of a sheet, without a sheet to the final test, or to what is not clear.
typedef _Target = ({int? sheet, bool test, bool unclear});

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
  final GlobalKey _viewportKey = GlobalKey();
  late final List<_Part> _parts = _index.parts;
  late final List<GlobalKey> _itemKeys = List.generate(_parts.length, (_) => GlobalKey());
  // The tests by sheet number, and the final test under null.
  final Map<int?, TestState> _tests = {};
  int _anchor = 0; // The part placed at scroll offset zero.
  int _near = 0; // The part that was last at the top of the screen.
  // The ranges of what is not clear, by block.
  Map<String, Marks> _marks = const {};
  SharedPreferences? _prefs;
  ProgressStore? _store;
  // The test that was opened from the menu. Going there skips the text before
  // it, so it does not move the reading position.
  ({int? section})? _skippedTo;
  Timer? _saveTimer;
  bool _restoring = true, _scheduled = false;
  // Null until loaded. Until "Start reading" is pressed, looking around stores no progress.
  CourseStatus? _status;
  // How each exercise went in the last test of its sheet.
  Map<String, Mastery> _mastery = const {};
  void _loadMastery(ProgressStore store) => _mastery = {
    if (store.started(_course)) for (var i = 0; i < widget.script.sheets.length; i++)
      for (final one in ExerciseResult.last(store, widget.script, widget.script.numberOf(i))) one.lesson: one.mastery,
  };
  bool get _tracking => widget.review == null && (_status == CourseStatus.active || _status == CourseStatus.completed);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    UseCounter.flush();
    UseCounter.open.add(_course.id);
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
    _loadMastery(store);
    for (final (:from, :to, :ranges) in movedMarks(widget.script, store.unclear(_course))) {
      unawaited(store.saveUnclear(_course, from, const [], ''));
      unawaited(store.saveUnclear(_course, to, ranges, _index.wordsOf(to, ranges)));
    }
    _loadMarks();
    store.unclearRevision.addListener(_loadMarks);
    if (_tracking) unawaited(prefs.setString(lastCourseKey, _course.id));
    final saved = savedProgress(store, _course);
    // Also covers readers who had reached the end before completion was stored.
    if (saved >= 0.999999) _markCompleted();
    final review = _entries.indexWhere((entry) => entry.lesson.number == widget.review);
    final block = widget.reviewBlock == null ? -1 : _parts.indexWhere((part) => part.block?.id == widget.reviewBlock);
    _goTo(review < 0 ? saved : _index.partStarts[block >= 0 ? block
      : _parts.indexWhere((part) => part.entry == review) + (_LessonView._hasTopics(_entries[review]) ? 1 : 0)]);
    if (review >= 0 && block >= 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final target = _itemKeys[block].currentContext;
        // A little above it stands the title of its part.
        if (mounted && target != null) unawaited(Scrollable.ensureVisible(target, alignment: .08));
      });
    }
  }
  // The final test can complete the course.
  void _refreshStatus() {
    if (_store case final store? when mounted) {
      setState(() {
        _status = statusOf(_course, store);
        _loadMastery(store);
      });
    }
  }
  void _start() {
    final prefs = _prefs, store = _store;
    if (prefs == null || store == null || _tracking) return;
    unawaited(store.markStarted(_course));
    unawaited(prefs.setString(lastCourseKey, _course.id));
    setState(() => _status = CourseStatus.active);
    // Someone who only looked at the end has not read the course.
    if (_progress.value >= 0.999999 && !readingDone(store, widget.script)) { _goTo(0); } else { _saveProgress(); }
  }
  // Where titles are checked, the end of the text completes nothing.
  void _markCompleted() {
    if (!_tracking || conceptsOf(widget.script).isNotEmpty) return;
    final store = _store;
    if (store == null || store.read(_course)) return;
    unawaited(store.markRead(_course));
    _refreshStatus();
  }
  void _saveProgress() {
    final store = _store;
    if (store != null && !_restoring && _tracking) unawaited(store.savePosition(_course, _progress.value));
  }
  void _loadMarks() {
    final store = _store;
    if (!mounted || store == null) return;
    setState(() => _marks = marksOf(store.unclear(_course)));
  }
  void _setMarks(String id, Marks marks) {
    final store = _store;
    if (store == null) return;
    for (final (mark, ranges) in [(id, marks.red), (clearId(id), marks.green)]) { unawaited(store.saveUnclear(_course, mark, ranges, _index.wordsOf(mark, ranges))); }
  }
  // What is not clear yet, from the menu.
  void _showUnclear() {
    final store = _store;
    if (store == null) return;
    final before = {..._marks};
    unawaited(showUnclear(context,
      entries: unclearEntries(widget.script, store.unclear(_course)),
      clarity: (id) => clarityOf(_marks[id]),
      clear: () => _marks.values.where((marks) => marks.green.isNotEmpty).length,
      onChanged: (id, clarity) => _setMarks(id, switch (clarity) { Clarity.open => noMarks, Clarity.unclear => before[id]!, Clarity.clear => clearNow(before[id]!) }),
      // The page below keeps its place, so that Back leads there again.
      onOpen: (entry) => Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => ReadingScreen(widget.script, review: lessonOfMark(entry.id), reviewBlock: entry.id))),
    ));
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
  double _topOf(int part, RenderBox viewport) => switch (_box(_itemKeys[part])) {
    // Items that are kept although they are far away have no place.
    final box? when box.size.height > 0 => box.localToGlobal(Offset.zero, ancestor: viewport).dy,
    _ => double.nan,
  };
  // The first part that reaches into the screen. Only parts near the screen are built, and always the one at the
  // anchor, which can be far away. So this looks back for a part that starts above the screen, and then forward.
  int? _firstVisible(RenderBox viewport) {
    var index = _near;
    while (index > 0 && !(_topOf(index, viewport) <= 0)) { index--; }
    for (; index < _parts.length; index++) {
      if (_topOf(index, viewport) + (_box(_itemKeys[index])?.size.height ?? 0) > 0) return _near = index;
    }
    return null;
  }
  // Where the diagrams inside a part begin and end.
  List<(double, double)> _drawings(int index) {
    final box = _box(_itemKeys[index]), result = <(double, double)>[];
    if (box == null) return result;
    void visit(Element element) {
      if (element.widget is! FigureView && element.widget is! DiagramView) { element.visitChildren(visit); return; }
      if (element.findRenderObject() case final RenderBox own when own.hasSize) {
        final top = own.localToGlobal(Offset.zero, ancestor: box).dy;
        result.add((top, top + own.size.height));
      }
    }
    _itemKeys[index].currentContext!.visitChildElements(visit);
    return result;
  }
  // How much of the text of a part lies above [y].
  double _textAbove(int index, double y) {
    final height = _box(_itemKeys[index])!.size.height, drawings = _drawings(index);
    double above(double to) => drawings.fold(to, (rest, one) => rest - (to.clamp(one.$1, one.$2) - one.$1));
    final all = above(height);
    return all <= 0 ? 0 : (above(y.clamp(0, height)) / all).clamp(0.0, 1.0);
  }
  void _updateProgress() {
    if (!mounted || !_scroll.hasClients || _restoring) return;
    final viewport = _box(_viewportKey);
    if (viewport == null || !_scroll.position.hasContentDimensions) return;
    final first = _firstVisible(viewport);
    if (first == null) return;
    // The tests are no reading, so the end is where the script ends, not the final test.
    final end = _topOf(_index.end, viewport);
    final atEnd = first > _index.end ||
      !end.isNaN && end + _box(_itemKeys[_index.end])!.size.height <= viewport.size.height + 0.5;
    if (_skippedTo case final skipped?) {
      final test = _testAt(skipped.section), top = _topOf(test, viewport);
      if (atEnd || top < viewport.size.height && top + _box(_itemKeys[test])!.size.height > 0) return;
      _skippedTo = null; // Back in the text, reading counts again.
    }
    final fraction = _textAbove(first, -_topOf(first, viewport));
    final starts = _index.partStarts, next = atEnd ? 1.0 : starts[first] + fraction * (starts[first + 1] - starts[first]);
    if (next == 1) _markCompleted();
    if ((next - _progress.value).abs() < 0.0000001) return;
    _progress.value = next;
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 350), _saveProgress);
  }
  int _testAt(int? section) => _parts.lastIndexWhere((part) => part.kind == _Kind.test && part.section == section);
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
  // Re-anchors the list at the target part, so the parts in between are never built.
  void _goTo(double target) {
    final index = _index.partAt(target), starts = _index.partStarts;
    final length = starts[index + 1] - starts[index];
    final fraction = length <= 0 ? 0.0 : ((target - starts[index]) / length).clamp(0.0, 1.0);
    _restoring = true;
    setState(() => _anchor = _near = index);
    if (_scroll.hasClients) _scroll.jumpTo(0);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final box = _box(_itemKeys[index]);
      if (box != null && _scroll.hasClients && fraction > 0) {
        // The place in the part with this much text above it.
        var offset = fraction * _drawings(index).fold(box.size.height, (rest, one) => rest - (one.$2 - one.$1));
        for (final (top, bottom) in _drawings(index)) { if (offset > top) offset += bottom - top; }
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
    final index = _testAt(section);
    _skippedTo = _parts[index].entry == _index.entryAt(_progress.value) ? null : (section: section);
    _tests.putIfAbsent(section, TestState.new).open = true;
    _restoring = true;
    setState(() => _anchor = _near = index);
    if (_scroll.hasClients) _scroll.jumpTo(0);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _restoring = false;
      _scheduleUpdate();
    });
  }
  void _select(_Target target) {
    final sheet = target.sheet;
    if (target.unclear) {
      _showUnclear();
    } else if (target.test) {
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
      child: Text(text, style: TextStyle(color: target.unclear ? Look(context).danger : target.test ? accent : ink, fontSize: 15, height: 1.3, fontWeight: FontWeight.w500)),
    );
    return [
      if (_marks.values.where((marks) => marks.red.isNotEmpty).length case final count when count > 0) item('unclear', 'Not clear yet: $count', (sheet: null, test: false, unclear: true)),
      for (final (i, sheet) in script.sheets.indexed) ...[
        item('$i', '${script.label} ${script.numberOf(i)} · ${sheet.title}', (sheet: i, test: false, unclear: false)),
        if (widget.review == null) item('test-$i', 'Test ${script.numberOf(i)}', (sheet: i, test: true, unclear: false)),
      ],
      if (widget.review == null) item('final', 'Final test', (sheet: null, test: true, unclear: false)),
    ];
  }
  void _jump(int sheet) => _goTo(_starts[_entries.indexWhere((e) => e.sheet == sheet)]);
  // Formulas, tables and code are marked as a whole: not clear, then clear now, then nothing again.
  void _toggleMark(String id) => _setMarks(id, switch (clarityOf(_marks[id])) {
    Clarity.open => (red: const [[0, 1]], green: const []), Clarity.unclear => clearNow(_marks[id]!), Clarity.clear => noMarks,
  });
  @override
  void dispose() {
    UseCounter.flush();
    UseCounter.open.removeAt(UseCounter.open.lastIndexOf(_course.id));
    WidgetsBinding.instance.removeObserver(this);
    GithubProgressSync.instance.revision.removeListener(_refreshStatus);
    _store?.unclearRevision.removeListener(_loadMarks);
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
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 34),
      child: Center(heightFactor: 1, child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: TestPanel(widget.script, section, store, _tests.putIfAbsent(section, TestState.new),
          started: _tracking, onScore: _refreshStatus),
      )),
    );
  }

  Widget _item(int index, Color ink, Color accent) {
    final part = _parts[index];
    return KeyedSubtree(key: _itemKeys[index], child: switch (part.kind) {
      _Kind.test => _test(part.section),
      _Kind.end => Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
        child: Column(children: [
          Icon(Icons.flag_rounded, color: accent, size: 32),
          const SizedBox(height: 12),
          Text(switch ((clearConcepts(widget.script, _marks), conceptsOf(widget.script).length)) {
            (_, 0) => 'Reading complete', (final clear, final all) when clear == all => 'Everything is clear', (final clear, final all) => '$clear of $all clear',
          }, textAlign: TextAlign.center, style: TextStyle(color: ink, fontWeight: FontWeight.w700)),
        ]),
      ),
      _Kind.text => Padding(
        padding: EdgeInsets.fromLTRB(16, index == 0 ? 24 : 0, 16, 0),
        child: Center(heightFactor: 1, child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: SizedBox(width: double.infinity, child: Align(alignment: Alignment.topLeft, heightFactor: 1,
            child: _LessonView(index: _index, entry: _entries[part.entry], part: part,
              mastery: _mastery[_entries[part.entry].lesson.number], marks: _marks, onMark: _setMarks, onToggle: _toggleMark))),
        )),
      ),
    });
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
    // In an exercise course the clear titles count, and in a lecture the place in the text.
    final all = conceptsOf(widget.script).length, checked = all == 0 ? null : clearConcepts(widget.script, _marks) / all;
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
      body: GithubRefresh(afterRefresh: () async => _refreshStatus(), background: background, builder: (context, physics) => SafeArea(
        child: Column(children: [
          Stack(alignment: Alignment.center, children: [
          ValueListenableBuilder<double>(
            valueListenable: _progress,
            builder: (context, progress, _) {
              // Looking around in a lecture that was not started is no progress.
              final shown = checked ?? (widget.review == null && !_tracking ? 0.0 : progress);
              return Padding(
                padding: const EdgeInsets.only(top: 10, bottom: 6),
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
          // The clock fits between the arrow and the circle.
          Positioned(left: 54, width: math.max(0, screen.width / 2 - 54 - 32 - 8), child: const Align(alignment: Alignment.centerLeft, child: FittedBox(fit: BoxFit.scaleDown, child: LearnClock()))),
          if (widget.script.glossary.isNotEmpty)
            Positioned(right: 4, child: IconButton(
              key: const ValueKey('search-theory'), icon: const Icon(Icons.search), color: ink, tooltip: 'Search the theory',
              onPressed: () {
                final entry = _entries[_index.entryAt(_progress.value)];
                _LessonView(index: _index, entry: entry, part: _parts.first, mastery: null, marks: _marks, onMark: _setMarks, onToggle: _toggleMark)
                  ._showDefinitions(context, _index.termsOf(entry.lesson));
              },
            )),
          ]),
          Expanded(
            child: NotificationListener<ScrollMetricsNotification>(
              onNotification: (_) { _scheduleUpdate(); return false; },
              child: CustomScrollView(
                physics: physics,
                key: _viewportKey,
                controller: _scroll,
                // New keys for every anchor: a list that is used again would correct the offset with its old heights.
                center: ValueKey(('from', _anchor)),
                slivers: [
                  SliverList.builder(
                    key: ValueKey(('before', _anchor)),
                    itemCount: _anchor,
                    itemBuilder: (_, i) => _item(_anchor - 1 - i, ink, accent),
                  ),
                  SliverList.builder(
                    key: ValueKey(('from', _anchor)),
                    itemCount: _parts.length - _anchor,
                    itemBuilder: (_, i) => _item(_anchor + i, ink, accent),
                  ),
                ],
              ),
            ),
          ),
        ]),
      )),
      ),
    );
  }
}

typedef MarkCallback = void Function(String id, Marks marks);
/// One part of a lesson.
class _LessonView extends StatelessWidget {
  final _Index index;
  final _Entry entry;
  final _Part part;
  final Mastery? mastery;
  final Map<String, Marks> marks;
  final MarkCallback onMark;
  final void Function(String) onToggle;
  const _LessonView({required this.index, required this.entry, required this.part, required this.mastery, required this.marks, required this.onMark, required this.onToggle});
  Lesson get lesson => entry.lesson;

  /// The parts of a lesson in the order of the page.
  // A lecture begins with its title and its topics. They are a part of their own, so that a link to its first page leads past them.
  static bool _hasTopics(_Entry entry) => entry.first && entry.lesson.place != null;
  // The programs of the tests, by the number of the lesson in Functional Programming.
  static final _programs = _Programs();
  static List<_Part> partsOf(int entry, _Entry of) {
    final lesson = of.lesson, parts = <_Part>[];
    void add(_Build build, [Block? block]) => parts.add(_Part(entry, build, block));
    void lead(String label, {bool example = false}) => add((_, view, ink, dark) => view._lead(label, ink, dark, example: example));
    void title(String text) => add((_, view, ink, _) => Padding(padding: const EdgeInsets.only(top: 24), child: view._title(text, ink)));
    void blocks(List<Block> all, {bool links = true}) {
      for (final (i, block) in all.indexed) {
        add((context, view, ink, dark) => view._block(context, block, ink, dark, links: links, next: all.elementAtOrNull(i + 1)), block);
      }
    }
    void task(Example task, {bool example = false}) {
      lead('Problem', example: example);
      blocks(task.problem);
      lead('Solution', example: example);
      blocks(task.solution);
    }
    if (_hasTopics(of)) {
      add((context, view, ink, dark) {
        final accent = dark ? _ReadingScreenState.blue : const Color(0xff0369a1);
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [view._unit(ink, accent), view._contents(context, ink, accent)]);
      });
    }
    add((context, view, ink, dark) => view._header(context, ink, dark));
    if (lesson.page != null) parts.add(_Part(entry, (context, view, ink, dark) => view._slide(context, ink, dark), null, lesson.slide));
    // Each example stands behind the part of the theory that it belongs to.
    for (final (i, (:block, :example)) in lesson.explained.indexed) {
      if (block != null) {
        add((context, view, ink, dark) => view._block(context, block, ink, dark, next: lesson.explained.elementAtOrNull(i + 1)?.block), block);
      } else if (example case (final label, final task_)?) {
        lead(label);
        task(task_, example: true);
      }
    }
    if (lesson.worksheet.isNotEmpty || lesson.worksheetUrl != null) title('Original worksheet · ${lesson.worksheetLabel}');
    if (lesson.worksheet.isNotEmpty) {
      lead('English');
      blocks(lesson.worksheetEnglish, links: false);
      lead('German');
      blocks(lesson.worksheet, links: false);
    }
    if (lesson.worksheetUrl case final url?) add((_, _, _, _) => _SheetLink(url));
    if (lesson.worked case final worked?) {
      title('Practice');
      task(worked);
    }
    for (final question in _programs[lesson]) add((_, _, _, _) => _ProgramPractice(question));
    add((_, view, ink, _) => Padding(padding: EdgeInsets.only(top: 16, bottom: view.entry.last ? 34 : 4),
      child: Divider(color: ink.withValues(alpha: .14), height: 20)));
    return parts;
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return part.build!(context, this, dark ? const Color(0xffeeeeee) : const Color(0xff152332), dark);
  }

  /// Leads to the part of the theory about this term, or shows its definition if there is none.
  void _explain(BuildContext context, List<String> terms, String term) {
    final part = index.script.partFor(term);
    if (part == null) return _showDefinitions(context, terms, single: term);
    // The page below keeps its place, so that Back leads there again.
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => ReadingScreen(index.script, review: part.lesson.number, reviewBlock: part.heading.id)));
  }

  // Without a [single] term: a search through all definitions and the whole theory of the course.
  void _showDefinitions(BuildContext context, List<String> terms, {String? single}) {
    final script = index.script, glossary = script.glossary;
    final thisContext = context;
    final dark = Theme.of(context).brightness == Brightness.dark, ink = dark ? const Color(0xffeeeeee) : const Color(0xff152332);
    String query = '';
    Widget definition(String term) => SelectionArea(child: MathText(glossary[term]!, style: const TextStyle(fontSize: _textSize, height: 1.5)));
    showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(builder: (context, update) {
        final found = query.trim().isEmpty ? (terms: terms, parts: const <TheoryPart>[]) : script.search(query);
        return AlertDialog(
          title: Text(single ?? 'Technical definitions'),
          content: SizedBox(
            width: 360,
            child: single != null
                ? SingleChildScrollView(child: definition(single))
                : SizedBox(height: 400, child: Column(children: [
                    TextField(
                      onChanged: (value) => update(() {query = value;}),
                      decoration: const InputDecoration(prefixIcon: Icon(Icons.search),
                        hintText: 'Word, method or property', isDense: true),
                    ),
                    const SizedBox(height: 10),
                    Expanded(child: found.terms.isEmpty && found.parts.isEmpty
                      ? Center(child: Text(query.trim().isEmpty ? 'Search in English or German' : 'No matching term'))
                      : ListView.separated(
                        // A new search starts at its best result.
                        key: ValueKey(query),
                        itemCount: found.terms.length + found.parts.length,
                        separatorBuilder: (_, _) => const Divider(),
                        itemBuilder: (context, i) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: i < found.terms.length ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(found.terms[i], style: const TextStyle(fontWeight: FontWeight.bold)),
                            const SizedBox(height: 5),
                            definition(found.terms[i]),
                          ]) : _found(thisContext, found.parts[i - found.terms.length], ink, dark),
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

  /// A part of the theory as a result of the search.
  Widget _found(BuildContext context, TheoryPart found, Color ink, bool dark) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    _Heading(found.lesson.number, found.heading, ink, dark),
    const SizedBox(height: 5),
    for (final (i, block) in found.blocks.indexed) _block(context, block, ink, dark, links: false, next: found.blocks.elementAtOrNull(i + 1)),
  ]);

  // The sizes of the titles, from the largest to the smallest: sheet 27, lesson 23, the three parts of a lesson 20,
  // titles of the theory 18, 17 and 16, and the leads 17 or, inside an example, 14. The text has 16.
  Widget _title(String text, Color ink) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Semantics(header: true, child: Text(text, style: TextStyle(color: ink, fontSize: 20, height: 1.3, fontWeight: FontWeight.w800))),
  );

  // The title of a sheet or lecture.
  Widget _unit(Color ink, Color accent) {
    final script = index.script;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(bottom: 15, top: 8),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: accent.withValues(alpha: .45)))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${script.heading.toUpperCase()} ${script.numberOf(entry.sheet)}', style: TextStyle(color: ink,
          fontWeight: FontWeight.w800, letterSpacing: 1.0, fontSize: 12)),
        const SizedBox(height: 8),
        Text(script.sheets[entry.sheet].title, style: TextStyle(color: ink, fontSize: 27, fontWeight: FontWeight.w800)),
      ]),
    );
  }

  Widget _header(BuildContext context, Color ink, bool dark) {
    final accent = dark ? _ReadingScreenState.blue : const Color(0xff0369a1);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (entry.first && lesson.place == null) _unit(ink, accent),
      // The topic that begins with this page of a lecture.
      if (lesson.topic case (final number, final title)?) Padding(
        padding: const EdgeInsets.only(top: 26),
        child: Semantics(header: true, child: Text('$number  $title', style: TextStyle(color: ink, fontSize: 24, height: 1.25, fontWeight: FontWeight.w800))),
      ),
      SizedBox(height: lesson.topic == null ? 23 : 16),
      Row(spacing: 7, children: [
        Text(lesson.shown, style: TextStyle(color: ink, fontWeight: FontWeight.w700, letterSpacing: 1.0)),
        if (mastery case final one? when one != Mastery.open) ...[
          Container(width: 10, height: 10, margin: const EdgeInsets.only(left: 6), decoration: BoxDecoration(color: Look(context).of(one), shape: BoxShape.circle)),
          Expanded(child: Text(one.label, style: TextStyle(color: Look(context).of(one), fontSize: 13, fontWeight: FontWeight.w600))),
        ],
      ]),
      const SizedBox(height: 5),
      _marked(context, titleId(lesson), ink, (color) => Text(lesson.title,
        style: TextStyle(fontSize: _depth > 2 ? 20 : 23, height: 1.25, fontWeight: FontWeight.w800, color: color))),
      SizedBox(height: lesson.page == null ? 18 : 10),
      if (lesson.page == null) _title('General theory', ink),
    ]);
  }

  // How many numbers the place has: 2 for a sheet's lesson or a topic, 3 for a page inside a topic.
  int get _depth => lesson.shown.split('.').length;

  /// The topics of a lecture, each one a way to its first page.
  Widget _contents(BuildContext context, Color ink, Color accent) => Padding(
    padding: const EdgeInsets.only(top: 10),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      for (final one in index.script.sheets[entry.sheet].lessons)
        if (one.topic ?? (one.shown.split('.').length == 2 ? (one.shown, one.title) : null) case (final number, final title)?) InkWell(
          key: ValueKey('topic-$number'),
          onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ReadingScreen(index.script, review: one.number))),
          child: Padding(padding: const EdgeInsets.symmetric(vertical: 9), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(width: 46, child: Text(number, style: TextStyle(color: accent, fontSize: 15, height: 1.35, fontWeight: FontWeight.w700))),
            Expanded(child: Text(title, style: TextStyle(color: ink, fontSize: 15, height: 1.35))),
          ])),
        ),
    ]),
  );

  // A title with a line and a dot in its colour. The dot marks it as not clear or as clear.
  Widget _marked(BuildContext context, String id, Color ink, Widget Function(Color color) title) {
    final look = Look(context), clarity = clarityOf(marks[id]);
    final color = switch (clarity) { Clarity.open => null, Clarity.unclear => look.danger, Clarity.clear => look.done };
    return Row(children: [
      Expanded(child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.only(left: 11),
        decoration: BoxDecoration(border: Border(left: BorderSide(color: color ?? look.line, width: 4))),
        child: title(color ?? ink),
      )),
      ClarityDot(clarity, (chosen) => onMark(id, switch (chosen) {
        Clarity.open => noMarks, Clarity.unclear => (red: const [[0, 1]], green: const []), Clarity.clear => (red: const [], green: const [[0, 1]]),
      }), key: ValueKey('dot-$id')),
    ]);
  }

  // What the page of the lecture says, below the name of the page.
  Widget _slide(BuildContext context, Color ink, bool dark) {
    final accent = dark ? _ReadingScreenState.blue : const Color(0xff0369a1);
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(lesson.page!, style: TextStyle(color: accent, fontSize: 13, height: 1.35, fontWeight: FontWeight.w700)),
        const SizedBox(height: 7),
        ..._points(context, ink, dark),
      ]),
    );
  }

  /// The text of the page in its order: a line with a colon is a title, and what follows stands below it.
  List<Widget> _points(BuildContext context, Color ink, bool dark) {
    final result = <Widget>[], slide = lesson.slide;
    bool leads(int i) => slide[i] is TextBlock && slide[i] is! PointBlock && ((slide[i] as TextBlock).text.endsWith(':') || slide.elementAtOrNull(i + 1) is PointBlock);
    final numbered = [for (var i = 0; i < slide.length; i++) if (leads(i)) i].length > 1;
    var part = 0;
    for (final (i, block) in slide.indexed) {
      final next = slide.elementAtOrNull(i + 1);
      if (leads(i)) {
        part++;
        result.add(Padding(padding: EdgeInsets.only(top: i == 0 ? 0 : 7), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (numbered) Padding(padding: const EdgeInsets.only(right: 9), child: Text('${lesson.shown}.$part',
            style: TextStyle(color: dark ? _ReadingScreenState.blue : const Color(0xff0369a1), fontSize: _textSize, height: 1.65, fontWeight: FontWeight.w700))),
          Expanded(child: _block(context, block, ink, dark, next: next, slide: true)),
        ])));
      } else {
        // Drawings, tables and formulas keep the whole width.
        result.add(Padding(padding: EdgeInsets.only(left: block is! PointBlock ? 0 : (part > 0 ? 16 : 0) + (lesson.below.contains(block.id) ? 22 : 0)), child: _block(context, block, ink, dark, next: next, slide: true)));
      }
    }
    return result;
  }

  Widget _lead(String label, Color ink, bool dark, {bool example = false}) => Padding(
    padding: const EdgeInsets.only(top: 5, bottom: 6),
    child: Text(label, style: TextStyle(color: example ? dark ? const Color(0xffa3adb8) : const Color(0xff5b6875) : ink,
      fontWeight: FontWeight.w700, fontSize: example ? 14 : 17)),
  );

  Widget _point(Block block, bool dark, Widget text) => block is! PointBlock ? text : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
    if (block.number.isEmpty) Container(width: 6, height: 6, margin: const EdgeInsets.fromLTRB(2, 10.5, 10, 0),
      decoration: BoxDecoration(color: dark ? _ReadingScreenState.blue : const Color(0xff0369a1), shape: BoxShape.circle))
    else SizedBox(width: 24, child: Text(block.number, style: TextStyle(color: dark ? _ReadingScreenState.blue : const Color(0xff0369a1),
      fontSize: _textSize, height: 1.65, fontWeight: FontWeight.w700))),
    Expanded(child: text),
  ]);

  Widget _block(BuildContext context, Block block, Color ink, bool dark, {bool links = true, bool slide = false, Block? next}) {
    // The line before a list is its title.
    final title = block is! PointBlock && next is PointBlock;
    final id = block.id;
    final terms = index.termsOf(lesson);
    return Padding(
      padding: EdgeInsets.only(top: block is HeadingBlock && block.position != '1' ? (block.level == 1 ? 16 : 8) : 0,
        bottom: switch (block) {_ when title => 5, PointBlock() when next is PointBlock => 5, TableBlock() || DiagramBlock() => 14, FigureBlock() => 18, HeadingBlock() => 7, _ => 11}),
      child: switch (block) {
        HeadingBlock() => _marked(context, id, ink, (color) => _Heading(lesson.number, block, color, dark, key: ValueKey(id))),
        TextBlock(:final text) => _point(block, dark, _LinkedTheory(
          key: ValueKey(id), index: index, text: text, ink: ink, dark: dark, bold: slide && block is! PointBlock && (title || text.endsWith(':')) || slide && next != null && !lesson.below.contains(block.id) && lesson.below.contains(next.id), marks: marks[id] ?? noMarks,
          own: index.script.partOf(block),
          onTerm: links ? (term) => _explain(context, terms, term) : null,
          onMark: (marks) => onMark(id, marks),
        )),
        MathBlock(:final tex, :final important) => _Formula(expression: tex, important: important, clarity: clarityOf(marks[id]), onTap: () => onToggle(id)),
        CodeBlock(:final code, :final highlighted) => _Code(key: ValueKey(id), code: code, highlighted: highlighted,
          clarity: clarityOf(marks[id]), onTap: () => onToggle(id)),
        TableBlock(:final rows) => _TheoryTable(data: rows, clarity: clarityOf(marks[id]), onHold: () => onToggle(id)),
        FigureBlock(:final figure) => FigureView(figure),
        DiagramBlock(:final diagram) => DiagramView(diagram),
      },
    );
  }
}

/// A numbered title of the theory. The German name stands behind it in lighter print, or below it if there is no room.
class _Heading extends StatelessWidget {
  final String number;
  final HeadingBlock block;
  final Color ink;
  final bool dark;
  const _Heading(this.number, this.block, this.ink, this.dark, {super.key});
  static final _german = RegExp(r'^(.+?) (\([^()$`]+\))$');
  @override
  Widget build(BuildContext context) {
    final match = _german.firstMatch(block.title), size = switch (block.level) { 1 => 18.0, 2 => 17.0, _ => 16.0 };
    return Semantics(header: true, child: MergeSemantics(child: Wrap(spacing: 6, crossAxisAlignment: WrapCrossAlignment.end, children: [
      MathText('$number.${block.position}  ${match?[1] ?? block.title}', style: TextStyle(color: ink, fontSize: size, height: 1.35, fontWeight: FontWeight.w700)),
      if (match != null) Text(match[2]!, style: TextStyle(color: dark ? const Color(0xffa3adb8) : const Color(0xff5b6875), fontSize: size - 2, height: 1.5)),
    ])));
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
  final bool dark, bold;
  final Marks marks;
  // Null turns glossary links off.
  final void Function(String)? onTerm;
  // The part of the theory in which the text stands. A term that is explained right here is no link.
  final TheoryPart? own;
  final ValueChanged<Marks> onMark;
  const _LinkedTheory({super.key, required this.index, required this.text, required this.ink, required this.dark, this.bold = false,
    required this.marks, this.onTerm, this.own, required this.onMark});
  @override
  State<_LinkedTheory> createState() => _LinkedTheoryState();
}
class _LinkedTheoryState extends State<_LinkedTheory> {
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

  // Marks count characters of the ordinary text; formulas drawn as widgets have none.
  // The range that is being changed has a stronger red or green.
  TextSpan _linkedSpan(Marks marks, List<int>? held, bool green) {
    const size = _textSize;
    final spans = <InlineSpan>[], ranges = [...marks.red, ...marks.green, ?held];
    var offset = 0;
    final total = _piecesFor(widget.text).fold(0, (sum, piece) => piece is TextPiece ? sum + piece.text.length : sum);
    Color? background(bool Function(List<int> range) covers) => held != null && covers(held) ? (green ? heldClearColor(widget.dark) : heldColor(widget.dark))
      : marks.red.any(covers) ? unclearColor(widget.dark) : marks.green.any(covers) ? clearColor(widget.dark) : null;
    final linkColor = definitionColor(widget.dark);
    for (final piece in _piecesFor(widget.text)) {
      switch (piece) {
        case TexPiece(:final tex):
          // At the beginning or the end of the text it belongs to a mark that reaches there.
          spans.add(texSpan(tex, size: size, color: widget.ink, background: background((range) =>
            (range[0] < offset || range[0] == 0 && offset == 0) && (offset < range[1] || offset == total && range[1] >= total))));
        case TextPiece(:final text, :final font):
          final links = widget.onTerm == null || font != MathFont.none ? const <_Link>[] : [
            for (final link in widget.index.linksIn(text)) if (widget.own == null || widget.index.script.partFor(link.term) != widget.own) link];
          final tones = font == MathFont.code ? codeTones(text) : const <ToneRange>[];
          final bounds = <int>{0, text.length};
          for (final range in tones) { bounds.add(range.start); bounds.add(range.end); }
          for (final link in links) { bounds.add(link.start); bounds.add(link.end); }
          for (final range in ranges) {
            bounds.add((range[0] - offset).clamp(0, text.length).toInt());
            bounds.add((range[1] - offset).clamp(0, text.length).toInt());
          }
          final sorted = bounds.toList()..sort();
          for (var i = 0; i < sorted.length - 1; i++) {
            final start = sorted[i], end = sorted[i + 1];
            final link = links.where((link) => link.start <= start && end <= link.end).firstOrNull;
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
                backgroundColor: background((range) => range[0] <= offset + start && offset + end <= range[1]),
              ),
            ));
          }
          offset += text.length;
      }
    }
    return TextSpan(style: TextStyle(color: widget.ink, fontSize: size, height: 1.65, fontWeight: widget.bold ? FontWeight.w600 : null), children: spans);
  }
  @override
  Widget build(BuildContext context) => Highlighter(marks: widget.marks, onMarks: widget.onMark, text: _linkedSpan,
    // Lines that hold only maths stay as high as the others.
    strut: const StrutStyle(fontSize: _textSize, height: 1.65));
}
class _Formula extends StatelessWidget {
  final String expression;
  final Clarity clarity;
  final VoidCallback onTap;
  final bool important;
  const _Formula({required this.important, required this.expression, required this.clarity, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? const Color(0xffeeeeee) : const Color(0xff152332);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: important ? 14 : 10, horizontal: important ? 10 : 0),
        decoration: BoxDecoration(
          color: markColor(clarity, dark),
          border: important ? Border.all(color: ink) : null,
          borderRadius: important ? BorderRadius.zero : BorderRadius.circular(8),
        ),
        child: isLongAlgebra(expression) ? MathText('\$$expression\$',
          textAlign: TextAlign.center, style: TextStyle(fontSize: 18, height: 1.7, color: ink))
        : FittedBox(fit: BoxFit.scaleDown, child: tex.Math.tex(expression,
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
  final bool highlighted;
  final Clarity clarity;
  final VoidCallback onTap;
  const _Code({super.key, required this.code, required this.highlighted, required this.clarity, required this.onTap});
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
        // Only marked code gets a background.
        decoration: BoxDecoration(color: markColor(clarity, dark), borderRadius: BorderRadius.circular(8)),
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
// The programs that belong to a lesson.
class _Programs {
  late final _all = {for (final script in scripts.values) for (final lesson in script.sheets.expand((sheet) => sheet.lessons))
    lesson: [for (final question in questions[script.course.id]!) if (question.program != null && question.lesson == lesson.number) question]};
  List<Question> operator [](Lesson lesson) => _all[lesson] ?? const [];
}
// A program to write without a test. The code stays while the app is open.
class _ProgramPractice extends StatelessWidget {
  final Question question;
  const _ProgramPractice(this.question);
  static final _written = <CodeTask, String>{};
  @override
  Widget build(BuildContext context) {
    final look = Look(context), task = question.program!;
    return Padding(padding: const EdgeInsets.only(top: 14, bottom: 6), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      MathText(question.text, style: TextStyle(color: look.ink, fontSize: _textSize, height: 1.5, fontWeight: FontWeight.w600)),
      const SizedBox(height: 10),
      OutlinedButton.icon(
        key: ValueKey('program-${question.lesson}'), icon: const Icon(Icons.code_rounded, size: 20), label: const Text('Write the program'),
        style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48), foregroundColor: look.accent),
        onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => CodeScreen(
          title: '${question.lesson} Practice', question: question, code: _written[task] ?? task.start, practice: true, onChanged: (code) => _written[task] = code))),
      ),
    ]));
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
  final Clarity clarity;
  final VoidCallback onHold;
  const _TheoryTable({required this.data, required this.clarity, required this.onHold});
  // A cell that is one formula shrinks to its column instead of wrapping.
  Widget _cell(String text, TextStyle style) {
    final formula = text.startsWith(r'$') && text.indexOf(r'$', 1) == text.length - 1;
    final child = MathText(text, style: style, textAlign: TextAlign.center, softWrap: !formula);
    return formula ? FittedBox(fit: BoxFit.scaleDown, child: child) : child;
  }
  // Columns are equally wide, unless a word is too long for that. Then the longest word decides.
  Map<int, TableColumnWidth>? get _widths {
    final words = [for (var c = 0; c < data.first.length; c++) [
      for (final row in data) if (!row[c].contains(r'$')) for (final word in row[c].split(RegExp(r'[\s–-]'))) word.length].fold(5, math.max)];
    if (words.every((length) => length * 7 < 330 / words.length)) return null;
    return {for (final (c, length) in words.indexed) c: FlexColumnWidth(length.toDouble())};
  }
  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? Colors.white : const Color(0xff152332);
    final blue = dark ? const Color(0xff38bdf8) : const Color(0xff0369a1);
    // Holding it marks the whole table.
    return GestureDetector(
      onLongPress: () { Feedback.forLongPress(context); onHold(); },
      child: ColoredBox(color: markColor(clarity, dark) ?? Colors.transparent, child: Table(
        columnWidths: _widths,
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
      )),
    );
  }
}

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show FontFeature;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_math_fork/flutter_math.dart' as tex;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ub_content/ub_content.dart';
import 'package:ub_ui/ub_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'code_screen.dart';
import 'contents.dart';
import 'diagram_view.dart';
import 'effort.dart';
import 'figure_view.dart';
import 'look.dart';
import 'app_settings.dart';
import 'auto_scroll.dart';
import 'glide.dart';
import 'more_button.dart';
import 'points.dart' show pointsClock;
import 'progress.dart';
import 'progress_circle.dart';
import 'progress_store.dart';
import 'search.dart';
import 'github_progress.dart';
import 'github_refresh.dart';
import 'highlight.dart';
import 'status.dart';
import 'tests.dart';
import 'extras_view.dart';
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
  // The title of a worked example, which is no block of the text.
  final bool worked;
  const _Part(this.entry, _Build this.build, [this.block, this.slide = const []]) : kind = _Kind.text, section = null, worked = false;
  const _Part.worked(this.entry, _Build this.build) : kind = _Kind.text, section = null, block = null, slide = const [], worked = true;
  const _Part.end(this.entry) : kind = _Kind.end, block = null, slide = const [], build = null, section = null, worked = false;
  const _Part.test(this.entry, this.section) : kind = _Kind.test, block = null, slide = const [], build = null, worked = false;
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
    _ when _added(block) => 0,
    MathBlock() || HeadingBlock() => 60,
    CodeBlock(:final code) => 40 * '\n'.allMatches(code).length + 60,
    TableBlock(:final rows) => 50 * rows.length,
    DiagramBlock() || FigureBlock() => 0,
  };
  // The titles that stand directly below another one came later. They have no length, so that every stored place stays the same.
  static bool _added(Block? block) => block is HeadingBlock && block.id.endsWith('i');
  static bool _readable(Block? block) => !_added(block) && block is! FigureBlock && block is! DiagramBlock;
  static bool _reads(_Part part) => part.kind == _Kind.text && _readable(part.block);
  int _lengthOf(_Part part) => part.slide.fold(_length(part.block), (sum, block) => sum + _length(block));
  // Titles and labels of a lesson count this much together.
  static const _titles = 400;
  late final List<double> starts = () {
    final sums = <double>[0];
    for (final entry in entries) {
      sums.add(sums.last + entry.lesson.blocks.fold(_titles + (removedLengths[script.course.id]?[entry.lesson.number] ?? 0), (sum, block) => sum + _length(block)));
    }
    return [for (final sum in sums) sum / sums.last];
  }();
  // The original sheet once stood before the worked example, and now it is the test. Its texts still count here, so that every
  // stored place stays the same.
  static List<Block?> _sheetOf(Lesson lesson) => [
    if (lesson.worksheet.isNotEmpty) ...[null, null, null, ...lesson.worksheetEnglish.where(_readable), ...lesson.worksheet.where(_readable)],
    if (lesson.worksheetUrl != null) ...[null, null],
  ];
  // Where each part starts, and the end. Tests are no reading, so they have no length.
  late final List<double> partStarts = () {
    final counts = List.filled(entries.length, 0), sums = List.filled(entries.length, 0.0);
    for (final part in parts.where(_reads)) {
      counts[part.entry]++;
      sums[part.entry] += _lengthOf(part);
    }
    final sheets = [for (final entry in entries) _sheetOf(entry.lesson)];
    for (final (i, sheet) in sheets.indexed) {
      counts[i] += sheet.length;
      sums[i] += sheet.fold(0, (sum, block) => sum + _length(block));
    }
    final result = <double>[], done = List.filled(entries.length, 0.0);
    for (final part in parts) {
      final i = part.entry, from = starts[i], to = starts[i + 1];
      if (part.kind != _Kind.text) { result.add(to); continue; }
      if (part.worked) for (final block in sheets[i]) { done[i] += (_length(block) + _titles / counts[i]) / (sums[i] + _titles); }
      result.add(from + (to - from) * done[i]);
      if (_reads(part)) done[i] += (_lengthOf(part) + _titles / counts[i]) / (sums[i] + _titles);
    }
    return result..add(1);
  }();
  // The steps of the ring and where they stand in the text: the concepts and the worked examples, as in reachOf.
  late final List<double> _steps = [
    for (final (i, part) in parts.indexed)
      if (_counts(part)) partStarts[i],
  ];
  bool _counts(_Part part) => part.worked || entries[part.entry].lesson.concepts.contains(part.block);
  /// Every concept and worked example with the part behind its text: the next title, or the end of the lesson.
  late final List<({String id, int end})> checks = [
    for (final (i, part) in parts.indexed)
      if (_counts(part)) (id: part.worked ? workedId(entries[part.entry].lesson) : part.block!.id, end: parts.indexWhere((next) =>
        next.kind != _Kind.text || next.entry != part.entry || next.worked || !part.worked && next.block is HeadingBlock, i + 1)),
  ];
  /// The part below which the additions to a concept stand: the last one with a text of it, or of the whole page of a lecture.
  late final Map<int, List<({String id, int from})>> extras = () {
    final result = <int, List<({String id, int from})>>{};
    void add(String id, int from, int end) {
      var last = end - 1;
      while (last > from && parts[last].block == null && parts[last].slide.isEmpty) { last--; }
      (result[last] ??= []).add((id: id, from: from));
    }
    for (final (:id, :end) in checks) {
      add(id, parts.indexWhere((part) => part.worked ? workedId(entries[part.entry].lesson) == id : part.block?.id == id), end);
    }
    {
      for (final (i, entry) in entries.indexed) {
        if (result.values.expand((values) => values).any((extra) => parts[extra.from].entry == i)) continue;
        final from = parts.indexWhere((part) => part.entry == i);
        add(titleId(entry.lesson), from, parts.indexWhere((part) => part.entry != i || part.kind != _Kind.text, from));
      }
    }
    return result;
  }();
  /// The title and the text from one part to another, as the AI gets them.
  String titleOf(String id, int from) => switch (parts[from].block) { HeadingBlock(:final title) => title,
    _ => isWorkedId(id) ? '${entries[parts[from].entry].lesson.title}, worked example' : entries[parts[from].entry].lesson.title };
  String theoryOf(int from, int last) => [for (final part in parts.sublist(from, last + 1)) for (final block in [?part.block, ...part.slide]) switch (block) {
    HeadingBlock(:final title) => title, PointBlock(:final text, :final number) => '${number.isEmpty ? '-' : number} $text', TextBlock(:final text) => text,
    MathBlock(:final tex) => '\$\$$tex\$\$', CodeBlock(:final code) => code, TableBlock(:final rows) => rows.map((row) => row.join(' | ')).join('\n'), _ => ''}].where((one) => one.isNotEmpty).join('\n');

  /// The place on the ring of an exercise course for this place in the text.
  double placeAt(double progress) {
    var step = _steps.length - 1;
    while (step >= 0 && _steps[step] > progress) { step--; }
    if (step < 0) return 0;
    final from = _steps[step], to = step + 1 < _steps.length ? _steps[step + 1] : 1.0;
    return (step + (to > from ? (progress - from) / (to - from) : 0)) / _steps.length;
  }
  /// The place of a test on the ring: behind the concepts of its sheet.
  double placeOfTest(int? section) {
    var step = 0;
    for (final part in parts) {
      if (part.kind == _Kind.test && part.section == section) break;
      if (_counts(part)) step++;
    }
    return step / _steps.length;
  }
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
    final lesson = entries.where((entry) => titleId(entry.lesson) == id || workedId(entry.lesson) == id).firstOrNull?.lesson;
    return lesson == null ? '' : isWorkedId(id) ? workedTitle : unclearText(lesson, null, ranges);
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


class ReadingScreen extends StatefulWidget {
  final Script script;
  // The number of a lesson to look up. The reading position then stays as it was.
  final String? review;
  // The block of that lesson to begin with. Null for the beginning of the lesson.
  final String? reviewBlock;
  // False while another main page is on the screen. Then the time does not count for this course.
  final bool visible;
  // Whether the app begins with this page. Until the progress is there it shows the book from outside.
  final bool atStart;
  final bool desktop, desktopOutline;
  final double desktopOutlineWidth;
  final ValueNotifier<int>? desktopSheet;
  final ValueChanged<double>? onResizeOutline;
  final VoidCallback? onHideOutline;
  final Widget? desktopCourses;
  const ReadingScreen(this.script, {super.key, this.review, this.reviewBlock, this.visible = true, this.atStart = false,
    this.desktop = false, this.desktopOutline = false, this.desktopOutlineWidth = 300,
    this.desktopSheet, this.onResizeOutline, this.onHideOutline, this.desktopCourses});
  @override
  State<ReadingScreen> createState() => ReadingScreenState();
}

class ReadingScreenState extends State<ReadingScreen> with WidgetsBindingObserver {
  static const blue = Color(0xff38bdf8);
  bool _showDesktopCourses = false;
  late final _Index _index = _Index.of(widget.script);
  late final List<_Entry> _entries = _index.entries;
  late final List<double> _starts = _index.starts;
  Course get _course => widget.script.course;
  final ScrollController _scroll = ScrollController();
  late final Glide _glide = Glide(_scroll);
  final ValueNotifier<double> _progress = ValueNotifier(0);
  // Whether the text scrolls by itself.
  final ValueNotifier<bool> _auto = ValueNotifier(false);
  final GlobalKey _viewportKey = GlobalKey();
  late final List<_Part> _parts = _index.parts;
  late final List<GlobalKey> _itemKeys = List.generate(_parts.length, (_) => GlobalKey());
  // The tests by sheet number, and the final test under null.
  final Map<int?, TestState> _tests = {};
  int _anchor = 0; // The part placed at scroll offset zero.
  int _near = 0; // The part that was last at the top of the screen.
  // The same part and the offset of the list, to see what a scroll went past. Null after a jump.
  ({int part, double offset})? _seen;
  // The ranges of what is not clear, by block.
  Map<String, Marks> _marks = const {};
  SharedPreferences? _prefs;
  ProgressStore? _store;
  // The test that was opened from the menu. Going there skips the text before
  // it, so it does not move the reading position.
  ({int? section})? _skippedTo;
  Timer? _saveTimer;
  bool _restoring = true, _scheduled = false;
  int? _pendingDesktopSheet;
  // The desktop outline is a tree, not an accordion. Each branch remembers
  // its own choice, independently of the current reading position.
  final _desktopExpansion = <String, bool>{};
  final _desktopVisitedLessons = <String>{};
  void desktopGoToSheet(int sheet) {
    if (sheet < 0 || sheet >= widget.script.sheets.length) return;
    if (_store == null || _restoring) { _pendingDesktopSheet = sheet; return; }
    _skippedTo = null;
    final entry = _entries.indexWhere((one) => one.sheet == sheet);
    if (entry >= 0) _goToPart(_parts.indexWhere((part) => part.entry == entry));
  }
  void desktopSearch() => openSearch(context, widget.script, _entries[_parts[_near].entry].lesson);
  void desktopScroll(LogicalKeyboardKey key, int direction, {bool page = false}) {
    if (!widget.desktop || !widget.visible || !_scroll.hasClients || _restoring) return;
    final position = _scroll.position;
    if (!position.hasContentDimensions) return;
    _glide.press(key, direction * (page ? position.viewportDimension * .85 : 72.0), page ? 2400 : 800);
  }
  void _reportDesktopSheet() {
    if (widget.desktop && widget.visible && widget.desktopSheet != null) {
      widget.desktopSheet!.value = _entries[_parts[_near].entry].sheet;
    }
  }
  void _pendingJump() {
    if (_pendingDesktopSheet case final sheet?) {
      _pendingDesktopSheet = null;
      desktopGoToSheet(sheet);
    }
  }
  // Null until loaded. Until "Start reading" is pressed, looking around stores no progress.
  CourseStatus? _status;
  // How each exercise went in the last test of its sheet.
  Map<String, ExerciseResult> _attempts = const {};
  void _loadAttempts(ProgressStore store) => _attempts = {
    if (store.started(_course)) for (var i = 0; i < widget.script.sheets.length; i++)
      for (final one in ExerciseResult.last(store, widget.script, widget.script.numberOf(i))) one.lesson: one,
  };
  bool get _tracking => widget.review == null && (_status == CourseStatus.active || _status == CourseStatus.completed);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    UseCounter.flush();
    if (widget.visible) UseCounter.open.add(_course.id);
    _scroll.addListener(_scheduleUpdate);
    GithubProgressSync.instance.revision.addListener(_refreshStatus);
    _load();
  }
  @override
  void didUpdateWidget(ReadingScreen old) {
    super.didUpdateWidget(old);
    if (old.visible == widget.visible) return;
    if (widget.visible) {
      UseCounter.open.add(_course.id);
      if (widget.desktop) { _seen = null; _scheduleUpdate(); }
    } else {
      UseCounter.open.removeAt(UseCounter.open.lastIndexOf(_course.id));
      _saveTimer?.cancel();
      _saveProgress();
    }
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final store = await ProgressStore.open();
    await GithubProgressSync.instance.initialize(store);
    if (!mounted) return;
    _prefs = prefs;
    AppSettings.autoRed.value = prefs.getBool(AppSettings.autoRedKey) ?? false;
    loadProgressLook(prefs);
    _store = store;
    _status = statusOf(_course, store);
    _loadAttempts(store);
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
      final tracked = _tracking;
      setState(() {
        _status = statusOf(_course, store);
        _loadAttempts(store);
      });
      // The app began without a connection, and the stored place came later.
      if (!tracked && _tracking) _goTo(savedProgress(store, _course));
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
    // A concept that becomes green is work that is done.
    if (clarityOf(marks) == Clarity.clear && clarityOf(_marks[id]) != Clarity.clear && conceptsOf(widget.script).contains(id)) {
      unawaited(store.addWork('${_course.id}/$id', effortOf(widget.script, id)));
    }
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
        builder: (_) => ReadingScreen(widget.script, review: lessonOfMark(entry.id),
          reviewBlock: isWorkedId(entry.id) ? lessonOf(widget.script, lessonOfMark(entry.id)).worked?.problem.first.id : entry.id))),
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
      if (element.widget is! FigureView && element.widget is! DiagramView && element.widget is! ExtrasPanel) { element.visitChildren(visit); return; }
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
    if (!mounted || !_scroll.hasClients || _restoring || (widget.desktop && !widget.visible)) return;
    final viewport = _box(_viewportKey);
    if (viewport == null || !_scroll.position.hasContentDimensions) return;
    final first = _firstVisible(viewport);
    if (first == null) return;
    _reportDesktopSheet();
    _markPassed(first);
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
  // What was scrolled past without a mark is not clear, if the reader wants that. If a test above closes, the text moves without a scroll, and that does not count.
  void _markPassed(int first) {
    _countPage(_index.parts[first].entry);
    final seen = _seen, offset = _scroll.offset;
    _seen = (part: first, offset: offset);
    if (!AppSettings.autoRed.value || seen == null || !_tracking || first <= seen.part || offset <= seen.offset) return;
    for (final (:id, :end) in _index.checks) {
      if (end > seen.part && end <= first && clarityOf(_marks[id]) == Clarity.open) _setMarks(id, (red: const [[0, 1]], green: const []));
    }
  }
  // A lecture has no marks, so a page counts as work when the reader goes on after a few seconds.
  ({int entry, DateTime since})? _page;
  void _countPage(int entry) {
    final old = _page, now = pointsClock();
    if (old?.entry == entry) return;
    _page = (entry: entry, since: now);
    if (old == null || entry < old.entry || !_tracking || conceptsOf(widget.script).isNotEmpty || now.difference(old.since).inSeconds < 4) return;
    final page = titleId(_index.entries[old.entry].lesson);
    unawaited(_store!.addWork('${_course.id}/$page', effortOf(widget.script, page)));
  }
  // Whether an open test is on the screen.
  bool _testOpen() {
    final viewport = _box(_viewportKey);
    return viewport != null && _tests.entries.any((test) {
      if (!test.value.open) return false;
      final index = _testAt(test.key), top = _topOf(index, viewport);
      return top < viewport.size.height * .6 && top + _box(_itemKeys[index])!.size.height > 0;
    });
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
    _glide.stop();
    _restoring = true;
    _seen = null;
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
      _reportDesktopSheet();
      _saveProgress();
      _pendingJump();
      _scheduleUpdate();
    });
  }
  // Opens a test and brings it to the top of the screen.
  void _goToTest(int? section) {
    final index = _testAt(section);
    _skippedTo = _parts[index].entry == _index.entryAt(_progress.value) ? null : (section: section);
    _tests.putIfAbsent(section, TestState.new).open = true;
    _goToPart(index);
  }
  // Brings a title or worked example to the top of the screen.
  void _goToMark(String id) {
    final index = _parts.indexWhere((part) => part.block?.id == id || part.worked && workedId(_entries[part.entry].lesson) == id);
    if (index < 0) return;
    _skippedTo = null;
    _goToPart(index);
  }
  void _goToPart(int index) {
    _glide.stop();
    _restoring = true;
    _seen = null;
    setState(() => _anchor = _near = index);
    if (_scroll.hasClients) _scroll.jumpTo(0);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _restoring = false;
      _reportDesktopSheet();
      _pendingJump();
      _scheduleUpdate();
    });
  }
  Future<void> _openContents() async {
    final store = _store;
    if (store == null) return;
    final target = await Navigator.of(context).push(MaterialPageRoute<ContentsTarget>(builder: (_) => ContentsPage(widget.script, store, _marks,
      _entries[_parts[_near].entry].lesson, started: _tracking, tests: widget.review == null)));
    if (!mounted || target == null) return;
    final (:sheet, :lesson, :mark, :test, :unclear) = target;
    if (unclear) {
      _showUnclear();
    } else if (test) {
      _goToTest(sheet == null ? null : widget.script.numberOf(sheet));
    } else if (mark != null) {
      _goToMark(mark);
    } else if (sheet != null) {
      _skippedTo = null;
      _goTo(_starts[_entries.indexWhere((entry) => entry.sheet == sheet && (lesson == null || entry.lesson.number == lesson))]);
    }
  }
  // Formulas, tables and code are marked as a whole: not clear, then clear now, then nothing again.
  void _toggleMark(String id) => _setMarks(id, switch (clarityOf(_marks[id])) {
    Clarity.open => (red: const [[0, 1]], green: const []), Clarity.unclear => clearNow(_marks[id]!), Clarity.clear => noMarks,
  });
  @override
  void dispose() {
    UseCounter.flush();
    if (widget.visible) UseCounter.open.removeAt(UseCounter.open.lastIndexOf(_course.id));
    WidgetsBinding.instance.removeObserver(this);
    GithubProgressSync.instance.revision.removeListener(_refreshStatus);
    _store?.unclearRevision.removeListener(_loadMarks);
    _saveTimer?.cancel();
    _saveProgress();
    _scroll.removeListener(_scheduleUpdate);
    _glide.dispose();
    _scroll.dispose();
    _progress.dispose();
    _auto.dispose();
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

  // What was added to a concept stands at the end of it, also after it became clear.
  Widget _withExtras(int index, Widget child) {
    final store = _store, extras = _index.extras[index];
    if (store == null || extras == null) return child;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [child, for (final (:id, :from) in extras) ExtrasPanel(
      key: ValueKey('extras-$id'), store: store, course: _course, place: id, title: _index.titleOf(id, from),
      toCheck: clarityOf(_marks[id]) == Clarity.unclear, showActions: !widget.desktop, theory: () => _index.theoryOf(from, index))]);
  }

  Widget? _headingActions(String id) {
    final store = _store;
    if (!widget.desktop || store == null || clarityOf(_marks[id]) != Clarity.unclear) return null;
    for (final entry in _index.extras.entries) {
      for (final extra in entry.value) {
        if (extra.id != id) continue;
        return ExtrasPanel(key: ValueKey('heading-extra-$id'), store: store, course: _course,
          place: id, title: _index.titleOf(id, extra.from), toCheck: true, actionsOnly: true,
          theory: () => _index.theoryOf(extra.from, entry.key));
      }
    }
    return null;
  }

  void _explainSelection(int index, String passage, String selected) {
    final store = _store;
    if (store == null || selected.trim().isEmpty) return;
    final options = [for (final entry in _index.extras.entries) for (final extra in entry.value)
      if (_parts[extra.from].entry == _parts[index].entry) (id: extra.id, from: extra.from, last: entry.key)];
    if (options.isEmpty) return;
    options.sort((a, b) {
      int distance(({String id, int from, int last}) value) => index < value.from ? value.from - index : index > value.last ? index - value.last : 0;
      final order = distance(a).compareTo(distance(b));
      return order != 0 ? order : (a.last - a.from).compareTo(b.last - b.from);
    });
    final own = options.first;
    unawaited(explainSelectedText(context, store: store, course: _course, place: own.id,
      title: _index.titleOf(own.id, own.from), theory: () => 'Current passage:\n$passage\n\n${_index.theoryOf(own.from, own.last)}',
      selected: selected));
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
            child: _withExtras(index, _LessonView(index: _index, entry: _entries[part.entry], part: part,
              attempt: _attempts[_entries[part.entry].lesson.number], marks: _marks, onMark: _setMarks, onToggle: _toggleMark, actionsFor: _headingActions, explainSelection: widget.desktop && _store != null ? (passage, selected) => _explainSelection(index, passage, selected) : null)))),
        )),
      ),
    });
  }

  Widget _desktopHeader(Color accent, Color ink) => ValueListenableBuilder<double>(
    valueListenable: _progress, builder: (context, progress, _) {
      final script = widget.script, sheet = _entries[_parts[_near].entry].sheet;
      final share = conceptsOf(script).isEmpty ? progress : reachOf(script, _marks).done;
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 20), height: 43,
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Look(context).line))),
        child: Row(children: [
          if (ModalRoute.canPopOf(context) ?? false) BackButton(color: ink),
          Expanded(child: Text('${_course.title}  /  ${script.heading} ${script.numberOf(sheet)}',
            maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: accent, fontSize: 13))),
          Text('${(share * 100).round()}%', style: TextStyle(color: accent, fontSize: 12)),
          IconButton(tooltip: 'Contents and review', onPressed: _openContents, icon: const Icon(Icons.list, size: 19)),
          ValueListenableBuilder(valueListenable: AppSettings.autoRed, builder: (context, on, _) => IconButton(key: const ValueKey('auto-red'),
            tooltip: on ? 'Auto red is on: what you scroll past turns red' : 'Auto red is off', onPressed: () => AppSettings.setAutoRed(!on),
            icon: Icon(on ? Icons.error : Icons.error_outline, size: 19, color: on ? Look(context).danger : ink))),
          IconButton(tooltip: 'Auto scroll', onPressed: () => setState(() => _auto.value = !_auto.value),
            icon: Icon(_auto.value ? Icons.pause : Icons.keyboard_double_arrow_down, size: 19, color: _auto.value ? accent : ink)),
        ]),
      );
    });

  Widget _desktopPanelTabs(BuildContext context, Color accent, Color ink) {
    final line = Look(context).line;
    Widget tab(String text, bool course) {
      final selected = course == _showDesktopCourses;
      return InkWell(
        key: ValueKey('desktop-panel-${text.toLowerCase()}'),
        onTap: () => setState(() => _showDesktopCourses = course),
        child: Container(height: 26, alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(border: selected
            ? Border(top: BorderSide(color: line), left: BorderSide(color: line), right: BorderSide(color: line))
            : Border(bottom: BorderSide(color: line))),
          child: Text(text, style: TextStyle(fontSize: 12, color: selected ? accent : Look(context).muted))),
      );
    }
    return Padding(padding: const EdgeInsets.only(top: 5, left: 7), child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
      tab('Contents', false),
      if (widget.desktopCourses != null) tab('Courses', true),
      Expanded(child: Container(height: 1, color: line)),
      InkWell(onTap: widget.onHideOutline, child: Container(height: 26, width: 28,
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: line))),
        child: Icon(Icons.chevron_right, size: 15, color: ink))),
    ]));
  }
  Widget _desktopContents(Color accent, Color ink) => ValueListenableBuilder<double>(
    valueListenable: _progress, builder: (context, _, _) {
      final script = widget.script, entry = _entries[_parts[_near].entry], sheet = script.sheets[entry.sheet];
      final all = conceptsIn(script, script.numberOf(entry.sheet));
      final clear = all.where((id) => clarityOf(_marks[id]) == Clarity.clear).length;
      _desktopVisitedLessons.add(entry.lesson.number);
      Widget? counts(Iterable<String> ids, String key) {
        final states = ids.map((id) => clarityOf(_marks[id])).toList();
        final wrong = states.where((state) => state == Clarity.unclear).length;
        final unchecked = states.where((state) => state == Clarity.open).length;
        if (wrong == 0 && unchecked == 0) return null;
        Widget pair(IconData icon, int count, Color color, String label) => SizedBox(
          width: 32,
          child: Tooltip(message: '$count $label', child: FittedBox(
            fit: BoxFit.scaleDown, alignment: Alignment.centerRight,
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(icon, size: 12, color: color),
              const SizedBox(width: 3),
              Text('$count', style: TextStyle(color: color, fontSize: 11,
                fontFeatures: const [FontFeature.tabularFigures()])),
            ]),
          )),
        );
        return Row(key: ValueKey('outline-count-$key'), mainAxisSize: MainAxisSize.min, children: [
          if (wrong > 0) pair(Icons.error_outline, wrong, Look(context).danger, 'unclear'),
          if (wrong > 0 && unchecked > 0) const SizedBox(width: 5),
          if (unchecked > 0) pair(Icons.radio_button_unchecked, unchecked, ink, 'unchecked'),
        ]);
      }
      Widget row(String title, VoidCallback action, {bool active = false, int indent = 0,
          Iterable<String>? members, String? countKey, String? branch, bool expanded = false}) {
        final indicators = all.isNotEmpty && members != null && countKey != null
          ? counts(members, countKey) : null;
        return InkWell(onTap: action, mouseCursor: SystemMouseCursors.click, hoverColor: Colors.transparent, child: Container(
          decoration: BoxDecoration(border: Border(left: BorderSide(color: active ? accent : Colors.transparent, width: 2))),
          padding: EdgeInsets.fromLTRB(5 + indent * 9.0, 3, 9, 3),
          constraints: const BoxConstraints(minHeight: 32),
          child: Row(children: [
            if (branch != null) SizedBox(width: 26, height: 28, child: IconButton(
              key: ValueKey('outline-toggle-$branch'),
              tooltip: expanded ? 'Collapse $title' : 'Expand $title',
              padding: EdgeInsets.zero, constraints: const BoxConstraints(),
              onPressed: () => setState(() => _desktopExpansion[branch] = !expanded),
              icon: Icon(expanded ? Icons.expand_more : Icons.chevron_right, size: 17, color: ink),
            )) else const SizedBox(width: 26),
            Expanded(child: MathText(title, style: TextStyle(color: active ? accent : ink, fontSize: 13, height: 1.35))),
            if (indicators != null) ...[
              const SizedBox(width: 5),
              indicators,
            ],
          ]),
        ));
      }
      List<Widget> lessonRows(Lesson lesson) {
        final headings = lesson.general.whereType<HeadingBlock>().toList();
        final branch = 'lesson:${lesson.number}';
        final open = _desktopExpansion[branch] ?? _desktopVisitedLessons.contains(lesson.number);
        final children = <Widget>[
          row('${lesson.shown}  ${lesson.title}', () {
            final target = _entries.indexWhere((one) => one.lesson == lesson);
            if (target >= 0) { _skippedTo = null; _goToPart(_parts.indexWhere((part) => part.entry == target)); }
          }, active: entry.lesson == lesson,
            members: conceptsOfLesson(script, lesson), countKey: branch,
            branch: headings.isNotEmpty || lesson.worked != null ? branch : null, expanded: open),
        ];
        if (!open) return children;
        final ancestors = <({int level, bool open})>[];
        for (var i = 0; i < headings.length; i++) {
          final block = headings[i];
          while (ancestors.isNotEmpty && ancestors.last.level >= block.level) {
            ancestors.removeLast();
          }
          final nested = i + 1 < headings.length && headings[i + 1].level > block.level;
          final id = 'heading:${block.id}';
          final expanded = _desktopExpansion[id] ?? true;
          if (ancestors.every((parent) => parent.open)) {
            children.add(row('${lesson.shown}.${block.position}  ${block.title}', () => _goToMark(block.id),
              indent: block.level,
              members: lesson.concepts.where((concept) => concept.position == block.position ||
                concept.position.startsWith('${block.position}.')).map((concept) => concept.id),
              countKey: id,
              active: _parts[_near].block?.id == block.id,
              branch: nested ? id : null, expanded: expanded));
          }
          if (nested) ancestors.add((level: block.level, open: expanded));
        }
        if (lesson.worked != null) children.add(row('Worked example', () => _goToMark(workedId(lesson)),
          indent: 1, members: [workedId(lesson)], countKey: 'worked:${lesson.number}'));
        return children;
      }
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _desktopPanelTabs(context, accent, ink),
        if (_showDesktopCourses && widget.desktopCourses != null)
          Expanded(child: widget.desktopCourses!)
        else ...[
        Expanded(child: ListView(key: const ValueKey('desktop-outline'), padding: const EdgeInsets.symmetric(vertical: 9), children: [
          Padding(padding: const EdgeInsets.fromLTRB(14, 0, 10, 10), child: Text(sheet.title, style: TextStyle(color: ink, fontWeight: FontWeight.w600, fontSize: 14))),
          for (final lesson in sheet.lessons) ...lessonRows(lesson),
          if (widget.review == null) ...[
            Divider(height: 18, color: Look(context).line),
            row('Section test', () => _goToTest(script.numberOf(entry.sheet))),
            row('Final test', () => _goToTest(null)),
            row('All contents and review', _openContents),
          ],
        ])),
        if (all.isNotEmpty) Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('Section progress  $clear / ${all.length}', style: TextStyle(color: ink, fontSize: 12)),
          const SizedBox(height: 7),
          LinearProgressIndicator(value: clear / all.length, minHeight: 4, backgroundColor: Look(context).line, color: accent),
        ])),
        ],
      ]);
    });

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final background = dark ? Colors.black : Colors.white;
    final ink = dark ? const Color(0xffeeeeee) : const Color(0xff152332);
    final accent = dark ? blue : const Color(0xff0369a1);
    final screen = MediaQuery.sizeOf(context);
    // In an exercise course the number grows with every green concept, and the ring goes to the furthest marked one.
    // In a lecture both are the place in the text.
    final reach = conceptsOf(widget.script).isEmpty ? null : reachOf(widget.script, _marks);
    // The main page of the book has no arrow, because the bar at the bottom leads to the other pages.
    final back = ModalRoute.canPopOf(context) ?? false, left = back ? 54.0 : 14.0;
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
      body: GithubRefresh(atStart: widget.atStart, afterRefresh: () async => _refreshStatus(), background: background, builder: (context, physics) => SafeArea(
        child: Row(children: [Expanded(child: Column(children: [
          if (widget.desktop) _desktopHeader(accent, ink) else SizedBox(width: double.infinity, height: 80, child: Stack(alignment: Alignment.center, children: [
          ValueListenableBuilder<double>(
            valueListenable: _progress,
            builder: (context, progress, _) {
              // Looking around in a lecture that was not started is no progress.
              final shown = reach?.done ?? (widget.review == null && !_tracking ? 0.0 : progress);
              // The place on the screen, in real time.
              final here = reach == null ? progress : switch (_skippedTo) { final test? => _index.placeOfTest(test.section), null => _index.placeAt(progress) };
              // A tap on the circle opens the contents, and holding it changes its look.
              return Semantics(button: true, hint: 'Contents', child: GestureDetector(
                key: const ValueKey('contents'),
                behavior: HitTestBehavior.opaque,
                onTap: _openContents,
                onLongPress: () {
                  unawaited(Feedback.forLongPress(context));
                  unawaited(chooseProgressLook(context, shown, covered: reach?.share, pieces: reach?.pieces ?? const [], here: here));
                },
                child: ProgressCircle(shown, covered: reach?.share, pieces: reach?.pieces ?? const [], here: here),
              ));
            },
          ),
          if (back) Positioned(left: 4, child: BackButton(color: ink)),
          // The clock fits between the arrow and the circle, and the tests between the circle and the button.
          Positioned(left: left, width: math.max(0, screen.width / 2 - left - 32 - 8), child: const Align(alignment: Alignment.centerLeft, child: FittedBox(fit: BoxFit.scaleDown, child: LearnClock()))),
          if (_store case final store?) Positioned(right: 54, width: math.max(0, screen.width / 2 - 54 - 32 - 20), child: Align(alignment: Alignment.centerRight, child: FittedBox(fit: BoxFit.scaleDown, child: TestStatus(
            done: testsPassed(store, widget.script), count: widget.script.sheets.length, last: testPassed(store, widget.script.course, null), onTap: _openContents)))),
          Positioned(right: 4, child: MoreButton(actions: [
            (key: 'search-theory', icon: Icons.search, name: 'Search', on: false, open: () => openSearch(context, widget.script, _entries[_index.entryAt(_progress.value)].lesson)),
            (key: 'auto-scroll', icon: Icons.keyboard_double_arrow_down_rounded, name: 'Auto scroll', on: _auto.value, open: () => setState(() => _auto.value = !_auto.value)),
            (key: 'auto-red', icon: Icons.error_outline, name: 'Auto red', on: AppSettings.autoRed.value, open: () => setState(() => AppSettings.setAutoRed(!AppSettings.autoRed.value))),
          ])),
          ])),
          Expanded(
            child: _store == null && widget.atStart ? _BookCover(_course, ink) : AutoScroll(controller: _scroll, on: _auto, visible: widget.visible, waits: _testOpen, onSave: _saveProgress, child: NotificationListener<ScrollMetricsNotification>(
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
            )),
          ),
        ])),
        if (widget.desktop && widget.desktopOutline) ...[
          MouseRegion(cursor: SystemMouseCursors.resizeColumn, child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragUpdate: (event) => widget.onResizeOutline?.call(event.delta.dx),
            child: SizedBox(width: 5, child: Center(child: VerticalDivider(width: 1, color: Look(context).line))),
          )),
          LayoutBuilder(builder: (context, constraints) => SizedBox(
            width: math.min(widget.desktopOutlineWidth, screen.width * .32),
            child: _desktopContents(accent, ink))),
        ],
        ]),
      )),
      ),
    );
  }
}

/// The picture and the name of a book, until its stored place is known.
class _BookCover extends StatelessWidget {
  final Course course;
  final Color ink;
  const _BookCover(this.course, this.ink);
  @override
  Widget build(BuildContext context) => Center(child: Padding(padding: const EdgeInsets.all(32), child: Column(mainAxisSize: MainAxisSize.min, children: [
    Flexible(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 220, maxHeight: 220), child: ClipRRect(borderRadius: BorderRadius.circular(14),
      child: Image.asset(course.image, package: contentPackage, fit: BoxFit.cover, excludeFromSemantics: true)))),
    const SizedBox(height: 18),
    Text(course.title, textAlign: TextAlign.center, style: TextStyle(color: ink, fontSize: 20, height: 1.3, fontWeight: FontWeight.w700)),
  ])));
}

typedef MarkCallback = void Function(String id, Marks marks);
/// One part of a lesson.
class _LessonView extends StatelessWidget {
  final _Index index;
  final _Entry entry;
  final _Part part;
  final ExerciseResult? attempt;
  final Map<String, Marks> marks;
  final MarkCallback onMark;
  final void Function(String) onToggle;
  final Widget? Function(String)? actionsFor;
  final void Function(String passage, String selected)? explainSelection;
  const _LessonView({required this.index, required this.entry, required this.part, required this.attempt, required this.marks, required this.onMark, required this.onToggle, this.actionsFor, this.explainSelection});
  Lesson get lesson => entry.lesson;

  /// The parts of a lesson in the order of the page.
  // A lecture begins with its title and its topics. They are a part of their own, so that a link to its first page leads past them.
  static bool _hasTopics(_Entry entry) => entry.first && entry.lesson.place != null;
  static final _programs = _Programs();
  static List<_Part> partsOf(int entry, _Entry of) {
    final lesson = of.lesson, parts = <_Part>[];
    void add(_Build build, [Block? block]) => parts.add(_Part(entry, build, block));
    void lead(String label, {bool example = false}) => add((_, view, ink, dark) => view._lead(label, ink, dark, example: example));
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
        final accent = dark ? ReadingScreenState.blue : const Color(0xff0369a1);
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
    if (lesson.worked case final worked?) {
      parts.add(_Part.worked(entry, (context, view, ink, _) => Padding(padding: const EdgeInsets.only(top: 24, bottom: 10), child: view._marked(context, workedId(lesson), ink,
        (color) => Semantics(header: true, child: Text(workedTitle, style: TextStyle(color: color, fontSize: 20, height: 1.3, fontWeight: FontWeight.w800)))))));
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
    if (part == null) return _define(context, term);
    // The page below keeps its place, so that Back leads there again.
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => ReadingScreen(index.script, review: part.lesson.number, reviewBlock: part.heading.id)));
  }

  // The definition of a word that has no place of its own in the theory.
  void _define(BuildContext context, String term) => showDialog<void>(context: context, builder: (dialog) => AlertDialog(
    title: Text(term),
    content: SizedBox(width: 360, child: SingleChildScrollView(
      child: SelectionArea(child: MathText(index.script.glossary[term]!, style: const TextStyle(fontSize: _textSize, height: 1.5))))),
    actions: [
      TextButton(onPressed: () { Navigator.pop(dialog); openSearch(context, index.script, lesson); }, child: const Text('Search')),
      TextButton(onPressed: () => Navigator.pop(dialog), child: const Text('Close')),
    ],
  ));

  // The sizes of the titles, from the largest to the smallest: sheet 27, lesson 23, titles of the theory 18, 17 and 16,
  // and the leads 17 or, inside an example, 14. The text has 16.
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
        Text(script.sheets[entry.sheet].title, style: TextStyle(color: defaultTargetPlatform == TargetPlatform.windows ? accent : ink, fontSize: 27, fontWeight: FontWeight.w800)),
      ]),
    );
  }

  Widget _header(BuildContext context, Color ink, bool dark) {
    final accent = dark ? ReadingScreenState.blue : const Color(0xff0369a1);
    Widget title(Color color) => Text(lesson.title,
      style: TextStyle(fontSize: _depth > 2 ? 20 : 23, height: 1.25, fontWeight: FontWeight.w800, color: color));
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
        if (attempt case final one? when one.answered > 0) Expanded(child: Text('Last attempt: ${one.right} of ${one.count}', textAlign: TextAlign.end,
          style: TextStyle(color: Look(context).muted, fontSize: 13, fontWeight: FontWeight.w600))),
      ]),
      const SizedBox(height: 5),
      // In an exercise course only the concepts below it and the worked example are marked.
      if (lesson.page == null) title(defaultTargetPlatform == TargetPlatform.windows ? accent : ink) else _marked(context, titleId(lesson), ink, title),
      const SizedBox(height: 10),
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
      if (actionsFor?.call(id) case final actions?) Flexible(flex: 2, child: Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: actions)),
      ClarityDot(clarity, (chosen) => onMark(id, switch (chosen) {
        Clarity.open => noMarks, Clarity.unclear => (red: const [[0, 1]], green: const []), Clarity.clear => (red: const [], green: const [[0, 1]]),
      }), key: ValueKey('dot-$id')),
    ]);
  }

  // What the page of the lecture says, below the name of the page.
  Widget _slide(BuildContext context, Color ink, bool dark) {
    final accent = dark ? ReadingScreenState.blue : const Color(0xff0369a1);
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
            style: TextStyle(color: dark ? ReadingScreenState.blue : const Color(0xff0369a1), fontSize: _textSize, height: 1.65, fontWeight: FontWeight.w700))),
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
      decoration: BoxDecoration(color: dark ? ReadingScreenState.blue : const Color(0xff0369a1), shape: BoxShape.circle))
    else SizedBox(width: 24, child: Text(block.number, style: TextStyle(color: dark ? ReadingScreenState.blue : const Color(0xff0369a1),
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
        // Of titles inside each other only the inner ones are marked, because the text stands below them.
        HeadingBlock() when !lesson.concepts.contains(block) => _Heading(lesson.number, block, ink, dark, key: ValueKey(id)),
        HeadingBlock() => _marked(context, id, ink, (color) => _Heading(lesson.number, block, color, dark, key: ValueKey(id))),
        TextBlock(:final text) => _point(block, dark, _LinkedTheory(
          key: ValueKey(id), index: index, text: text, ink: ink, dark: dark, bold: slide && block is! PointBlock && (title || text.endsWith(':')) || slide && next != null && !lesson.below.contains(block.id) && lesson.below.contains(next.id), marks: marks[id] ?? noMarks,
          own: index.script.partOf(block),
          onTerm: links ? (term) => _explain(context, terms, term) : null,
          onMark: (marks) => onMark(id, marks),
          onExplain: explainSelection == null ? null : (selected) => explainSelection!(text, selected),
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
  final ValueChanged<String>? onExplain;
  const _LinkedTheory({super.key, required this.index, required this.text, required this.ink, required this.dark, this.bold = false,
    required this.marks, this.onTerm, this.own, required this.onMark, this.onExplain});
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
              mouseCursor: recognizer != null ? SystemMouseCursors.click : MouseCursor.defer,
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
  String _selected(List<int> range) {
    final out = StringBuffer();
    var offset = 0;
    for (final piece in _piecesFor(widget.text)) {
      switch (piece) {
        case TextPiece(:final text):
          final start = (range[0] - offset).clamp(0, text.length).toInt(), end = (range[1] - offset).clamp(0, text.length).toInt();
          if (end > start) out.write(text.substring(start, end));
          offset += text.length;
        case TexPiece(:final tex):
          if (range[0] <= offset && offset <= range[1]) out.write('\$$tex\$');
      }
    }
    return out.toString().trim();
  }
  @override
  Widget build(BuildContext context) => Highlighter(marks: widget.marks, onMarks: widget.onMark, text: _linkedSpan,
    onExplain: widget.onExplain == null ? null : (range) { final selected = _selected(range); if (selected.isNotEmpty) widget.onExplain!(selected); },
    // Lines that hold only maths stay as high as the others.
    strut: const StrutStyle(fontSize: _textSize, height: 1.65));
}
class _Formula extends StatelessWidget {
  final String expression;
  final Clarity clarity;
  final VoidCallback? onTap;
  final bool important;
  const _Formula({required this.important, required this.expression, this.clarity = Clarity.open, this.onTap});
  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? const Color(0xffeeeeee) : const Color(0xff152332);
    return InkWell(
      onTap: onTap,
      mouseCursor: onTap != null ? SystemMouseCursors.click : SystemMouseCursors.basic,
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
  final VoidCallback? onTap;
  const _Code({super.key, required this.code, required this.highlighted, this.clarity = Clarity.open, this.onTap});
  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? const Color(0xffeeeeee) : const Color(0xff152332);
    final spans = highlighted
        ? codeSpans(code, dark: dark)
        : [TextSpan(text: code)];
    return InkWell(
      onTap: onTap,
      mouseCursor: onTap != null ? SystemMouseCursors.click : SystemMouseCursors.basic,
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
// The programs to practise in a lesson. The ones of the original sheets stand only in the tests.
class _Programs {
  late final _all = {for (final script in scripts.values) for (final lesson in script.sheets.expand((sheet) => sheet.lessons))
    lesson: [for (final question in practicePrograms[script.course.id] ?? const <Question>[]) if (question.lesson == lesson.number) question]};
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
          title: '${question.lesson} Program', question: question, code: _written[task] ?? task.start, practice: true, onChanged: (code) => _written[task] = code))),
      ),
    ]));
  }
}
class _TheoryTable extends StatelessWidget {
  final List<List<String>> data;
  final Clarity clarity;
  final VoidCallback? onHold;
  const _TheoryTable({required this.data, this.clarity = Clarity.open, this.onHold});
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
      onLongPress: onHold == null ? null : () { Feedback.forLongPress(context); onHold!(); },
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

/// The parts of an exercise on its sheet to which each piece belongs: a text is cut into its paragraphs, and `a)` with `(1)`
/// below it is the part `a) (1)`. What stands above the parts belongs to all of them.
List<(Block block, List<String> part)> piecesOf(List<Block> sheet) {
  final result = <(Block, List<String>)>[];
  String kind(String label) => label.replaceAll(RegExp(r'\d'), '1').replaceAll(RegExp('[a-z]'), 'a');
  var part = <String>[];
  for (final block in sheet) {
    final texts = block is TextBlock ? block.text.trim().split(RegExp(r'\n\s*\n')) : [null];
    for (final text in texts) {
      if (RegExp(r'^(\((?:\d+|[a-z])\)|(?:\d+|[a-z])[.)])(?=\s|$)').firstMatch(text ?? '')?[1] case final label?) {
        final level = part.indexWhere((one) => kind(one) == kind(label));
        part = [...level < 0 ? part : part.take(level), label];
      }
      result.add((text == null ? block : TextBlock(block.id, text), part));
    }
  }
  // Where a section is only `c)` of its exercise, this letter stands in the name of the exercise already.
  final parts = [for (final (_, part) in result) if (part.isNotEmpty) part];
  if (parts.any((part) => part.length > 1) && parts.every((part) => part.first == parts.first.first)) {
    return [for (final (block, part) in result) (block, part.skip(1).toList())];
  }
  return result;
}

/// The name of the exercise of a question. A tap shows its original text, or the official sheet where the app does not have the text.
class OriginalLink extends StatelessWidget {
  final Lesson lesson;
  final List<String> parts;
  const OriginalLink(this.lesson, this.parts, {super.key});
  Future<void> _open(BuildContext context) async {
    if (lesson.worksheet.isNotEmpty) return _show(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    var opened = false;
    try { opened = await launchUrl(Uri.parse(lesson.worksheetUrl!), mode: LaunchMode.externalApplication); } catch (_) {}
    if (!opened) messenger?.showSnackBar(SnackBar(content: Text('Could not open ${lesson.worksheetUrl}')));
  }
  Future<void> _show(BuildContext context) => showModalBottomSheet<void>(
    context: context, isScrollControlled: true, useSafeArea: true, showDragHandle: true,
    backgroundColor: Look(context).desktop && Look(context).dark ? Colors.black : Theme.of(context).brightness == Brightness.dark ? const Color(0xff15191e) : Colors.white,
    builder: (context) {
      final look = Look(context);
      Widget title(String text, double size, Color color) => Semantics(header: true, child: Text(text, style: TextStyle(color: color, fontSize: size, height: 1.4, fontWeight: FontWeight.w700)));
      return ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .8),
        child: SingleChildScrollView(key: const ValueKey('original-text'), padding: const EdgeInsets.fromLTRB(20, 0, 20, 28), child: SafeArea(top: false, child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            title(taskText(lesson.worksheetLabel, parts), 18, look.accent),
            const SizedBox(height: 10),
            if (lesson.worksheetEnglish.isNotEmpty) ...[
              ..._text(lesson.worksheetEnglish, look),
              const SizedBox(height: 10),
              title('German', 15, look.muted),
              const SizedBox(height: 6),
            ],
            ..._text(lesson.worksheet, look),
          ],
        ))),
      );
    },
  );
  // The part of the question stands out, and the parts beside it are pale.
  List<Widget> _text(List<Block> sheet, Look look) {
    final own = [for (final part in parts) part.split(' ')];
    bool starts(List<String> long, List<String> short) => short.length <= long.length && listEquals(long.sublist(0, short.length), short);
    return [for (final (block, part) in piecesOf(sheet)) Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: Opacity(
        opacity: own.isEmpty || own.any((one) => starts(one, part) || starts(part, one)) ? 1 : .45,
        child: switch (block) {
          TextBlock(:final text) => MathText(text, style: TextStyle(color: look.ink, fontSize: 16, height: 1.5)),
          MathBlock(:final tex, :final important) => _Formula(expression: tex, important: important),
          CodeBlock(:final code, :final highlighted) => _Code(code: code, highlighted: highlighted),
          TableBlock(:final rows) => _TheoryTable(data: rows),
          FigureBlock(:final figure) => FigureView(figure),
          DiagramBlock(:final diagram) => DiagramView(diagram),
          HeadingBlock(:final title) => Text(title, style: TextStyle(color: look.ink, fontSize: 16, fontWeight: FontWeight.w700)),
        },
      ),
    )];
  }
  @override
  Widget build(BuildContext context) {
    final look = Look(context);
    return Align(alignment: Alignment.centerLeft, child: Semantics(button: true, child: InkWell(
      key: const ValueKey('original'),
      borderRadius: BorderRadius.circular(8),
      onTap: () => _open(context),
      child: Padding(padding: const EdgeInsets.symmetric(vertical: 11), child: Row(mainAxisSize: MainAxisSize.min, spacing: 7, children: [
        Icon(lesson.worksheet.isEmpty ? Icons.picture_as_pdf_outlined : Icons.description_outlined, size: 19, color: look.accent),
        Flexible(child: Text(taskText(lesson.worksheetLabel, parts), style: TextStyle(color: look.accent, fontSize: 15, height: 1.3, fontWeight: FontWeight.w600))),
      ])),
    )));
  }
}

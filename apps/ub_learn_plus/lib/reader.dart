import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_math_fork/flutter_math.dart' as tex;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ub_content/ub_content.dart';
import 'package:ub_ui/ub_ui.dart';

// One lazily built list item per topic. Reading progress is measured by topic
// and weighted by text length, so it never depends on estimated list heights.
class _Entry {
  final int sheet, topic;
  const _Entry(this.sheet, this.topic);
  String get number => '${sheet + 1}.${topic + 1}';
}
class _ReadingLayout {
  final List<Sheet> sheets;
  late final List<_Entry> entries = [
    for (var i = 0; i < sheets.length; i++)
      for (var j = 0; j < sheets[i].topics.length; j++) _Entry(i, j),
  ];
  late final List<double> starts = () {
    final sums = <double>[0];
    for (final e in entries) {
      final topic = sheets[e.sheet].topics[e.topic];
      int length;
      if (topic is StudyTopic) {
        length = topic.readingWeight;
      } else if (topic.examples.isNotEmpty) {
        length = topic.body.length + 400;
        for (final example in topic.examples) {
          length += example.problem.length + example.solution.length;
        }
      } else {
        final solution = detailedSolutions[e.number]!;
        length = topic.body.length + actualExercises[e.number]!.length + solution.problem.length + 400;
        for (final text in [...workedExamples[e.number]!.take(2), ...generalProblems[e.number]!, ...?extraTheory[e.number]]) {
          length += text.length;
        }
        for (final step in solution.steps) { length += step.text.length + 60; }
      }
      sums.add(sums.last + length);
    }
    return [for (final sum in sums) sum / sums.last];
  }();
  _ReadingLayout(this.sheets);
}
final _layouts = <String, _ReadingLayout>{};
_ReadingLayout _layoutFor(Course course) =>
  _layouts.putIfAbsent(course.id, () => _ReadingLayout(sheetsForCourse(course)));

const readerProgressKey = 'reader.progress.v2';
const courseCompletedKey = 'course.completed.mathematik_1';
String progressKeyFor(Course course) => course.id == mathematik1.id
    ? readerProgressKey : 'reader.progress.v2.${course.id}';
String completedKeyFor(Course course) => 'course.completed.${course.id}';
String marksKeyFor(Course course) => course.id == mathematik1.id
    ? 'reader.unclear.v3' : 'reader.unclear.v3.${course.id}';
// Index of the sheet that a stored reading progress falls into.
int sheetAtProgress(double progress, [Course course = mathematik1]) {
  final layout = _layoutFor(course);
  if (layout.entries.isEmpty) return 0;
  var index = layout.entries.length - 1;
  while (index > 0 && layout.starts[index] > progress) { index--; }
  return layout.entries[index].sheet;
}

class ReadingScreen extends StatefulWidget {
  final Course course;
  const ReadingScreen({super.key, this.course = mathematik1});
  @override
  State<ReadingScreen> createState() => _ReadingScreenState();
}

class _ReadingScreenState extends State<ReadingScreen> with WidgetsBindingObserver {
  static const blue = Color(0xff38bdf8);
  late final _layout = _layoutFor(widget.course);
  List<_Entry> get _entries => _layout.entries;
  List<double> get _starts => _layout.starts;
  List<Sheet> get _sheets => _layout.sheets;
  String get progressKey => progressKeyFor(widget.course);
  String get marksKey => marksKeyFor(widget.course);
  final ScrollController _scroll = ScrollController();
  final ValueNotifier<double> _progress = ValueNotifier(0);
  static const _anchorKey = ValueKey('reading-anchor');
  final GlobalKey _viewportKey = GlobalKey();
  late final List<GlobalKey> _itemKeys = List.generate(_entries.length, (_) => GlobalKey());
  int _anchor = 0; // The topic placed at scroll offset zero.
  final Map<String, List<List<int>>> _marks = {};
  SharedPreferences? _prefs;
  Timer? _saveTimer;
  bool _restoring = true, _scheduled = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scroll.addListener(_scheduleUpdate);
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    _prefs = prefs;
    final saved = (prefs.getDouble(progressKey) ?? 0).clamp(0.0, 1.0).toDouble();
    try {
      final stored = jsonDecode(prefs.getString(marksKey) ?? '{}') as Map<String, dynamic>;
      for (final entry in stored.entries) {
        _marks[entry.key] = (entry.value as List).map((range) =>
          (range as List).map((n) => (n as num).toInt()).toList()).where((r) => r.length == 2).toList();
      }
    } catch (_) { _marks.clear(); }
    // Also covers readers who had reached the end before completion was stored.
    if (saved >= 0.999999) _markCompleted();
    _goTo(saved);
  }
  void _markCompleted() {
    final prefs = _prefs;
    if (prefs != null && prefs.getBool(completedKeyFor(widget.course)) != true) unawaited(prefs.setBool(completedKeyFor(widget.course), true));
  }
  void _saveProgress() {
    final prefs = _prefs;
    if (prefs != null && !_restoring) unawaited(prefs.setDouble(progressKey, _progress.value));
  }
  void _saveMarks() {
    final prefs = _prefs;
    if (prefs != null) unawaited(prefs.setString(marksKey, jsonEncode(_marks)));
  }
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _saveProgress();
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
    if (_scroll.position.extentAfter < 0.5 && _box(_itemKeys.last) != null) {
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
    var index = _entries.length - 1;
    while (index > 0 && _starts[index] > target) { index--; }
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
    _saveTimer?.cancel();
    _saveProgress();
    _scroll.removeListener(_scheduleUpdate);
    _scroll.dispose();
    _progress.dispose();
    super.dispose();
  }

  Widget _item(int index, Color ink, Color accent) {
    if (index == _entries.length) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
        child: Column(children: [
          Icon(Icons.flag_rounded, color: accent, size: 32),
          const SizedBox(height: 12),
          Text('Reading complete', textAlign: TextAlign.center, style: TextStyle(color: ink, fontWeight: FontWeight.w700)),
        ]),
      );
    }
    final entry = _entries[index];
    final sheet = _sheets[entry.sheet];
    final displayedNumber = sectionNumber(sheet, entry.sheet);
    return Padding(
      key: _itemKeys[index],
      padding: EdgeInsets.fromLTRB(16, index == 0 ? 24 : 0, 16,
        entry.topic == sheet.topics.length - 1 ? 30 : 0),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (entry.topic == 0)
              Container(
                padding: const EdgeInsets.only(bottom: 15, top: 8),
                decoration: BoxDecoration(border: Border(bottom: BorderSide(color: accent.withValues(alpha: .45)))),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${isTheoryOnly(widget.course) ? sectionLabel(widget.course).toUpperCase() : 'ÜBUNGSBLATT'} $displayedNumber', style: TextStyle(color: ink,
                    fontWeight: FontWeight.w800, letterSpacing: 1.0, fontSize: 13)),
                  const SizedBox(height: 8),
                  Text(sheet.title, style: TextStyle(color: ink, fontSize: 27, fontWeight: FontWeight.w800)),
                ]),
              ),
            _TopicView(topic: sheet.topics[entry.topic], number: '$displayedNumber.${entry.topic + 1}',
              marks: _marks, onMark: _editMark, onFormula: _toggleFormula),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final background = dark ? Colors.black : Colors.white;
    final ink = dark ? const Color(0xffeeeeee) : const Color(0xff152332);
    final accent = dark ? blue : const Color(0xff0369a1);
    return PopScope(
      // The home page shows this progress, so store it before leaving.
      onPopInvokedWithResult: (_, _) => _saveProgress(),
      child: Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Column(children: [
          Stack(alignment: Alignment.center, children: [
          ValueListenableBuilder<double>(
            valueListenable: _progress,
            builder: (context, progress, _) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Center(
                  heightFactor: 1,
                  child: PopupMenuButton<int>(
                    tooltip: isTheoryOnly(widget.course) ? 'Jump to a unit' : 'Jump to a sheet',
                    onSelected: _jump,
                    itemBuilder: (_) => List.generate(_sheets.length, (i) =>
                      PopupMenuItem(value: i, child: Text('${sectionLabel(widget.course)} ${sectionNumber(_sheets[i], i)} · ${_sheets[i].title}'))),
                    child: ProgressCircle(progress),
                  ),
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
              child: CustomScrollView(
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
              ),
            ),
          ),
        ]),
      ),
      ),
    );
  }
}

class ProgressCircle extends StatelessWidget {
  final double progress;
  const ProgressCircle(this.progress, {super.key});
  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? const Color(0xffeeeeee) : const Color(0xff152332);
    final accent = dark ? const Color(0xff38bdf8) : const Color(0xff0369a1);
    // Rounded down, so 100.00% appears only at the real end.
    final percent = progress >= 0.999999 ? '100.00' : ((progress * 10000).floor() / 100).toStringAsFixed(2);
    return Semantics(
      label: 'Reading position, $percent percent',
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: 64,
        child: Stack(fit: StackFit.expand, children: [
          CircularProgressIndicator(
            value: progress,
            strokeWidth: 4,
            strokeAlign: BorderSide.strokeAlignInside,
            backgroundColor: accent.withValues(alpha: .18),
            valueColor: AlwaysStoppedAnimation(accent),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text('$percent%', style: TextStyle(color: ink, fontSize: 13,
                fontWeight: FontWeight.w700, fontFeatures: const [FontFeature.tabularFigures()])),
            ),
          ),
        ]),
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
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
            child: Text(course.title, style: TextStyle(color: ink, fontSize: 27, fontWeight: FontWeight.w800)),
          ),
        ]),
      ),
    );
  }
}

// Semantic classification of the existing theory paragraphs.
const _targetFirst = {'1.4','2.2','3.3','3.6','4.6','5.2','5.6','5.7','6.3','7.3','9.1','9.5','10.3'};
const _generalSecond = {'2.4','2.6','3.4','3.5','5.1','5.4','5.5','8.3','8.5','8.7','8.8','9.5'};
bool _targetParagraph(String number, int index) => index == 0
    ? _targetFirst.contains(number)
    : index == 1 && !_generalSecond.contains(number);
const _targetFormulae = {'1.1:3','1.2:1','1.3:1','1.4:0','1.5:2','1.6:0',
  '2.2:0','2.2:1','3.3:0','3.3:1','3.6:0','4.4:1','4.6:0',
  '5.2:0','5.2:1','5.2:2','5.3:0','5.6:0','5.6:1','5.7:0',
  '6.1:0','6.3:0','6.4:0','6.5:0','6.5:1','7.1:2','7.3:0','7.3:1',
  '8.6:0','8.7:0','8.8:0','9.1:0','9.3:0','9.4:1','9.6:0','10.2:0','10.3:0','10.4:0','10.6:0'};
Color theoryColor(bool target, bool dark) => target
    ? (dark ? const Color(0xffff8989) : const Color(0xffb91c1c))
    : (dark ? const Color(0xff86efac) : const Color(0xff166534));

typedef MarkCallback = void Function(String, int, int, bool);
class _TopicView extends StatelessWidget {
  final Topic topic;
  final String number;
  final Map<String, List<List<int>>> marks;
  final MarkCallback onMark;
  final void Function(String) onFormula;
  const _TopicView({required this.topic, required this.number, required this.marks, required this.onMark, required this.onFormula});
  bool get theoryOnly => topic.examples.isNotEmpty;
  Map<String, String> get definitions => theoryOnly ? economicsGlossary : glossary;

  Widget _block(String id, String label, String value, Color color, bool dark) {
    final ink = dark ? const Color(0xffeeeeee) : const Color(0xff152332);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: TextStyle(color: color, fontSize: 19, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        _LinkedTheory(key: ValueKey(id), text: value, ink: ink, dark: dark, marks: marks[id] ?? [],
          onMark: (start, end, add) => onMark(id, start, end, add)),
      ]),
    );
  }

  void _showDefinitions(BuildContext context, List<String> terms, {String? single}) {
    final thisContext = context;
    String query = '';
    showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(builder: (context, update) {
        final entries = single != null ? <String>[single]
            : query.trim().isEmpty ? terms
            : (definitions.keys.where((term) => term.toLowerCase().contains(query.trim().toLowerCase())).toList()..sort());
        return AlertDialog(
          title: Text(single ?? 'Technical definitions'),
          content: SizedBox(
            width: 360,
            child: single != null
                ? SingleChildScrollView(child: SelectionArea(child: MathText(definitions[single]!, style: const TextStyle(fontSize: _textSize, height: 1.45))))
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
                            SelectionArea(child: MathText(definitions[entries[i]]!, style: const TextStyle(fontSize: _textSize, height: 1.45))),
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
        Text(title, style: TextStyle(color: color, fontSize: 19, fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        ...children,
      ]),
    );
  }

  Widget _lead(String label, Color ink) => Padding(
    padding: const EdgeInsets.only(top: 5, bottom: 6),
    child: Text(label, style: TextStyle(color: ink, fontWeight: FontWeight.w700, fontSize: 16)),
  );

  Widget _theory(BuildContext context, String id, String value, Color ink, bool dark, List<String> terms) => Padding(
    padding: const EdgeInsets.only(bottom: 11),
    child: _LinkedTheory(
      key: ValueKey(id), text: value, ink: ink, dark: dark, marks: marks[id] ?? [],
      onTerm: (term) => _showDefinitions(context, terms, single: term),
      economics: theoryOnly,
      onMark: (start, end, add) => onMark(id, start, end, add),
    ),
  );

  Widget _math(String id, String expression) => Padding(
    padding: const EdgeInsets.only(bottom: 11),
    child: _Formula(expression: expression,
      marked: marks.containsKey(id), onTap: () => onFormula(id)),
  );

  Widget _generalExample(BuildContext context, String label, String id, String problem, String answer, Color ink, bool dark, List<String> terms) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SizedBox(height: 5),
      Divider(color: ink.withValues(alpha: .18), height: 20),
      _lead(label, ink),
      _lead('Problem', ink),
      _theory(context, '$id:problem', problem, ink, dark, terms),
      _lead('Solution', ink),
      _theory(context, id, answer, ink, dark, terms),
    ]);
  }

  Widget _studySection(String title, Color color, Color ink, List<Widget> children) =>
    Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Container(
        decoration: BoxDecoration(border: Border.all(color: color.withValues(alpha: .75), width: .8),
          borderRadius: BorderRadius.circular(9)),
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(title, style: TextStyle(color: ink, fontSize: 19, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          ...children,
        ]),
      ),
    );

  Widget _study(BuildContext context, StudyTopic study, Color ink, bool dark) {
    final text = withoutMath([study.title, study.body, study.generalProblem, study.generalAnswer,
      study.method, study.workedProblem, study.workedAnswer].join(' '));
    final terms = _termsCache.putIfAbsent('study:${study.title}:${study.body}', () =>
      _matchersIn(text).where((entry) => entry.value.hasMatch(text)).map((entry) => entry.key).toList()
        ..sort((a,b) => a.toLowerCase().compareTo(b.toLowerCase())));
    return Padding(
      padding: const EdgeInsets.only(top: 23, bottom: 4),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(number, style: TextStyle(color: ink, fontWeight: FontWeight.w700, letterSpacing: 1.0)),
        const SizedBox(height: 5),
        Text(study.title, style: TextStyle(fontSize: 23, fontWeight: FontWeight.w700, color: ink)),
        const SizedBox(height: 10),
        _studySection('General theory', theoryColor(false, dark), ink, [
          _theory(context, '$number:general', study.body, ink, dark, terms),
          _generalExample(context, 'Example', '$number:generalExample', study.generalProblem,
            study.generalAnswer, ink, dark, terms),
        ]),
        _studySection('Targeted theory', theoryColor(true, dark), ink, [
          _theory(context, '$number:method', study.method, ink, dark, terms),
          _generalExample(context, 'Worked example', '$number:workedExample', study.workedProblem,
            study.workedAnswer, ink, dark, terms),
        ]),
        Divider(color: ink.withValues(alpha: .14), height: 20),
      ]),
    );
  }

  Widget _generalStudy(BuildContext context, Color ink, bool dark) {
    final text = withoutMath([topic.title, topic.body, for (final e in topic.examples) ...[e.problem, e.solution]].join(' '));
    final terms = _termsCache.putIfAbsent('economics:${topic.title}:${topic.body}', () =>
      _matchersIn(text, economics: true).where((entry) => entry.value.hasMatch(text)).map((entry) => entry.key).toList()..sort());
    final paragraphs = topic.body.split('\n\n');
    return Padding(
      padding: const EdgeInsets.only(top: 23, bottom: 4),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(number, style: TextStyle(color: ink, fontWeight: FontWeight.w700, letterSpacing: 1.0)),
        const SizedBox(height: 5),
        Text(topic.title, style: TextStyle(fontSize: 23, fontWeight: FontWeight.w700, color: ink)),
        const SizedBox(height: 10),
        _studySection('General theory', theoryColor(false, dark), ink, [
          for (var p = 0; p < paragraphs.length; p++)
            _theory(context, '$number:p$p', paragraphs[p], ink, dark, terms),
          for (var i = 0; i < topic.examples.length; i++)
            _generalExample(context, 'Example', '$number:example$i', topic.examples[i].problem, topic.examples[i].solution, ink, dark, terms),
        ]),
        Divider(color: ink.withValues(alpha: .14), height: 20),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? const Color(0xffeeeeee) : const Color(0xff152332);
    if (theoryOnly) return _generalStudy(context, ink, dark);
    final study = topic;
    if (study is StudyTopic) return _study(context, study, ink, dark);
    final general = theoryColor(false, dark);
    final target = theoryColor(true, dark);
    final paragraphs = topic.body.split('\n\n');
    final examples = workedExamples[number]!;
    final prompts = generalProblems[number]!;
    final solution = detailedSolutions[number]!;
    final extra = extraTheory[number];
    final exercise = actualExercises[number]!;
    final originalKey = number == '8.2' ? '8.2:aligned' : number;
    final terms = _termsCache.putIfAbsent(number, () {
      final text = withoutMath([topic.title, topic.body, ...examples.take(2), ...?extra,
        solution.problem, ...solution.steps.map((step) => step.text)].join(' '));
      return _matchersIn(text).where((entry) => entry.value.hasMatch(text))
          .map((entry) => entry.key).toList()
        ..sort((a,b) => a.toLowerCase().compareTo(b.toLowerCase()));
    });
    return Padding(
      padding: const EdgeInsets.only(top: 23, bottom: 4),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(number, style: TextStyle(color: ink, fontWeight: FontWeight.w700, letterSpacing: 1.0)),
        const SizedBox(height: 5),
        Text(topic.title, style: TextStyle(fontSize: 23, fontWeight: FontWeight.w700, color: ink)),
        const SizedBox(height: 10),
        _section('General theory', general, [
          for (var p=0; p<paragraphs.length; p++)
            if (!_targetParagraph(number,p))
              _theory(context, '$originalKey:p$p', paragraphs[p], ink, dark, terms),
          if (extra != null) _theory(context, '$number:extra0', extra[0], ink, dark, terms),
          if (extra == null && !paragraphs.asMap().keys.any((p) => !_targetParagraph(number,p)))
            _theory(context, '$number:generalFallback', generalFallback[number] ??
              glossary[terms.isNotEmpty ? terms.first : 'statement']!, ink, dark, terms),
          for (var i=0; i<(formulae[number]?.length ?? 0); i++)
            if (!_targetFormulae.contains('$number:$i')) _math('$number:f$i', formulae[number]![i]),
          if (tables[number] != null) _TheoryTable(data: tables[number]!),
          if (number == '7.1') const _ComplexPlane(),
          _generalExample(context, 'Example', '$number:example0', prompts[0], examples[0], ink, dark, terms),
          _generalExample(context, 'Exception / counterexample', '$number:example1', prompts[1], examples[1], ink, dark, terms),
        ]),
        _section('Targeted theory', target, [
          for (var p=0; p<paragraphs.length; p++)
            if (_targetParagraph(number,p))
              _theory(context, '$originalKey:p$p', paragraphs[p], ink, dark, terms),
          if (extra != null) _theory(context, '$number:extra1', extra[1], ink, dark, terms),
          if (extra == null && !paragraphs.asMap().keys.any((p) => _targetParagraph(number,p)))
            _theory(context, '$number:methodFallback', targetedFallback[number] ??
              'Apply the relevant definition to arbitrary objects before substituting particular values. Check counterexamples separately.', ink, dark, terms),
          for (var i=0; i<(formulae[number]?.length ?? 0); i++)
            if (_targetFormulae.contains('$number:$i')) _math('$number:f$i', formulae[number]![i]),
          Divider(color: ink.withValues(alpha: .18), height: 20),
          _lead('Worked example', ink),
          _lead('Problem', ink),
          _theory(context, '$number:workedProblem', solution.problem, ink, dark, terms),
          _lead('Solution', ink),
          for (var k=0; k<solution.steps.length; k++) ...[
            _theory(context, '$number:workedStep$k', solution.steps[k].text, ink, dark, terms),
            if (solution.steps[k].math.isNotEmpty)
              _math('$number:workedMath$k', solution.steps[k].math),
            if ((number == '1.1' && k == 2) || (number == '1.6' && k == 3))
              _TheoryTable(data: workedTruthTables[number]!),
          ],
        ]),
        _block('$number:exercise', 'Original worksheet · Aufgabe ' + number.split('.').last,
          exercise.replaceAllMapped(RegExp(r'\s+\((\d+)\)'), (m) => '\n\n(' + m[1]! + ')'), target, dark),
        Divider(color: ink.withValues(alpha: .14), height: 20),
      ]),
    );
  }
}

final _termsCache = <String, List<String>>{};
// A plain substring check rules out most terms before running their slower regex.
final _economicsMatchers = {for (final term in economicsGlossary.keys) term: RegExp('\\b${RegExp.escape(term)}\\b', caseSensitive: false)};
Iterable<MapEntry<String, RegExp>> _matchersIn(String text, {bool economics = false}) {
  final lower = text.toLowerCase();
  return (economics ? _economicsMatchers : glossaryMatchers).entries.where((entry) => lower.contains(entry.key.toLowerCase()));
}
final _pieceCache = <String, List<InlinePiece>>{};
List<InlinePiece> _piecesFor(String text) => _pieceCache.putIfAbsent(text, () => parseInline(text));
// Glossary matches depend only on the text, so compute them once per paragraph.
final _linkCache = <String, List<({int start, int end, String term})>>{};
List<({int start, int end, String term})> _linksFor(String text, bool economics) => _linkCache.putIfAbsent('${economics ? "e" : "m"}:$text', () {
  final candidates = <({int start, int end, String term})>[];
  for (final entry in _matchersIn(text, economics: economics)) {
    for (final match in entry.value.allMatches(text)) {
      candidates.add((start: match.start, end: match.end, term: entry.key));
    }
  }
  candidates.sort((a,b) => a.start == b.start ? b.end.compareTo(a.end) : a.start.compareTo(b.start));
  final links = <({int start, int end, String term})>[];
  for (final candidate in candidates) {
    if (links.isEmpty || candidate.start >= links.last.end) links.add(candidate);
  }
  return links;
});

const _textSize = 17.5;

class _LinkedTheory extends StatefulWidget {
  final String text;
  final Color ink;
  final bool dark;
  final List<List<int>> marks;
  // Null turns glossary links off.
  final void Function(String)? onTerm;
  final bool economics;
  final void Function(int, int, bool) onMark;
  const _LinkedTheory({super.key, required this.text, required this.ink, required this.dark,
    required this.marks, this.onTerm, this.economics = false, required this.onMark});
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
    for (final piece in _piecesFor(widget.text)) {
      switch (piece) {
        case TexPiece(:final tex):
          final marked = widget.marks.any((range) => range[0] < offset && offset < range[1]);
          spans.add(texSpan(tex, size: size, textFont: stixFont, color: widget.ink, background: marked ? markColor : null));
        case TextPiece(:final text, :final font):
          final links = widget.onTerm == null || font != MathFont.none ? const <({int start, int end, String term})>[] : _linksFor(text, widget.economics);
          final bounds = <int>{0, text.length};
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
            TapGestureRecognizer? recognizer;
            if (link != null) {
              recognizer = _recognizers.putIfAbsent('${offset + link.start}:${link.term}', TapGestureRecognizer.new)
                ..onTap = () => widget.onTerm!(link.term);
            }
            spans.add(TextSpan(
              text: text.substring(start, end),
              recognizer: recognizer,
              style: (mathStyle(font, size, textFont: stixFont) ?? const TextStyle()).copyWith(
                decoration: link == null ? null : TextDecoration.underline,
                decorationColor: widget.ink,
                decorationThickness: 1.1,
                backgroundColor: marked ? markColor : null,
              ),
            ));
          }
          offset += text.length;
      }
    }
    return TextSpan(style: TextStyle(fontFamily: stixFont, color: widget.ink, fontSize: size, height: 1.55), children: spans);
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
          strutStyle: const StrutStyle(fontFamily: stixFont, fontSize: _textSize, height: 1.55),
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
    return Padding(padding: const EdgeInsets.only(bottom: 14),
      child: Table(
        border: TableBorder.all(color: blue.withValues(alpha: .3), borderRadius: BorderRadius.circular(8)),
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        children: [
          for(var r=0;r<data.length;r++)
            TableRow(children:[
              for(final cell in data[r])
                Padding(padding: const EdgeInsets.symmetric(horizontal: 3,vertical: 10),
                  child: _cell(cell, TextStyle(fontSize: 14, color: ink,
                    fontWeight: r==0 ? FontWeight.w700 : FontWeight.normal))),
            ]),
        ],
      ),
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


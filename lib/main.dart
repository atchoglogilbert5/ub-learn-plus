import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_math_fork/flutter_math.dart' as tex;
import 'package:shared_preferences/shared_preferences.dart';
import 'home.dart';

void main() => runApp(const MathsReader());

class MathsReader extends StatelessWidget {
  const MathsReader({super.key});
  ThemeData _theme(Brightness brightness) => ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xff38bdf8), brightness: brightness),
    scaffoldBackgroundColor: brightness == Brightness.dark ? Colors.black : Colors.white,
  );
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'UB Learn Plus',
    theme: _theme(Brightness.light),
    darkTheme: _theme(Brightness.dark),
    themeMode: ThemeMode.system,
    home: const HomeScreen(),
  );
}

class Topic {
  final String title, body;
  const Topic(this.title, this.body);
}
class Sheet {
  final String title;
  final List<Topic> topics;
  const Sheet(this.title, this.topics);
}

// One lazily built list item per topic. Reading progress is measured by topic
// and weighted by text length, so it never depends on estimated list heights.
class _Entry {
  final int sheet, topic;
  const _Entry(this.sheet, this.topic);
  String get number => '${sheet + 1}.${topic + 1}';
}
final List<_Entry> _entries = [
  for (var i = 0; i < sheets.length; i++)
    for (var j = 0; j < sheets[i].topics.length; j++) _Entry(i, j),
];
final List<double> _starts = () {
  final sums = <double>[0];
  for (final e in _entries) {
    final solution = detailedSolutions[e.number]!;
    var length = sheets[e.sheet].topics[e.topic].body.length + actualExercises[e.number]!.length + solution.problem.length + 400;
    for (final text in [...workedExamples[e.number]!.take(2), ...generalProblems[e.number]!, ...?extraTheory[e.number]]) {
      length += text.length;
    }
    for (final step in solution.steps) { length += step.text.length + 60; }
    sums.add(sums.last + length);
  }
  return [for (final sum in sums) sum / sums.last];
}();

const readerProgressKey = 'reader.progress.v2';
// Index of the sheet that a stored reading progress falls into.
int sheetAtProgress(double progress) {
  var index = _entries.length - 1;
  while (index > 0 && _starts[index] > progress) { index--; }
  return _entries[index].sheet;
}

class ReadingScreen extends StatefulWidget {
  const ReadingScreen({super.key});
  @override
  State<ReadingScreen> createState() => _ReadingScreenState();
}

class _ReadingScreenState extends State<ReadingScreen> with WidgetsBindingObserver {
  static const blue = Color(0xff38bdf8);
  static const progressKey = readerProgressKey;
  static const marksKey = 'reader.unclear.v2';
  final ScrollController _scroll = ScrollController();
  final ValueNotifier<double> _progress = ValueNotifier(0);
  static const _anchorKey = ValueKey('reading-anchor');
  final GlobalKey _viewportKey = GlobalKey();
  final List<GlobalKey> _itemKeys = List.generate(_entries.length, (_) => GlobalKey());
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
    _goTo(saved);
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
    final sheet = sheets[entry.sheet];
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
                  Text('ÜBUNGSBLATT ${entry.sheet + 1}', style: TextStyle(color: ink,
                    fontWeight: FontWeight.w800, letterSpacing: 1.0, fontSize: 12)),
                  const SizedBox(height: 8),
                  Text(sheet.title, style: TextStyle(color: ink, fontSize: 25, fontWeight: FontWeight.w800)),
                ]),
              ),
            _TopicView(topic: sheet.topics[entry.topic], number: entry.number,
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
              // Rounded down, so 100.00% appears only at the real end.
              final percent = progress >= 0.999999 ? '100.00' : ((progress * 10000).floor() / 100).toStringAsFixed(2);
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Center(
                  heightFactor: 1,
                  child: PopupMenuButton<int>(
                    tooltip: 'Jump to a sheet',
                    onSelected: _jump,
                    itemBuilder: (_) => List.generate(sheets.length, (i) =>
                      PopupMenuItem(value: i, child: Text('Blatt ${i + 1} · ${sheets[i].title}'))),
                    child: Semantics(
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
                              child: Text('$percent%', style: TextStyle(color: ink, fontSize: 12,
                                fontWeight: FontWeight.w700, fontFeatures: const [FontFeature.tabularFigures()])),
                            ),
                          ),
                        ]),
                      ),
                    ),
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

  TextSpan _spans(String paragraph, List<List<int>> ranges, Color ink, bool dark) {
    final spans = <TextSpan>[];
    var offset = 0;
    for (final r in ranges) {
      final start = r[0].clamp(offset, paragraph.length).toInt();
      final end = r[1].clamp(start, paragraph.length).toInt();
      if (start > offset) spans.add(TextSpan(text: paragraph.substring(offset, start)));
      if (end > start) spans.add(TextSpan(text: paragraph.substring(start, end),
        style: TextStyle(backgroundColor: dark ? const Color(0xff174a80) : const Color(0xffbae6fd), color: ink)));
      offset = end;
    }
    if (offset < paragraph.length) spans.add(TextSpan(text: paragraph.substring(offset)));
    return TextSpan(children: spans, style: TextStyle(color: ink, fontSize: 16, height: 1.65));
  }

  Widget _selectable(String id, String value, Color color, bool dark) {
    return SelectableText.rich(
      _spans(value, marks[id] ?? [], color, dark),
      contextMenuBuilder: (context, state) {
        final selection = state.textEditingValue.selection;
        return AdaptiveTextSelectionToolbar.buttonItems(
          anchors: state.contextMenuAnchors,
          buttonItems: [
            ...state.contextMenuButtonItems,
            if (selection.isValid && !selection.isCollapsed) ...[
              ContextMenuButtonItem(label: 'Mark unclear', onPressed: () {
                ContextMenuController.removeAny();
                onMark(id, selection.start, selection.end, true);
              }),
              ContextMenuButtonItem(label: 'Clear highlight', onPressed: () {
                ContextMenuController.removeAny();
                onMark(id, selection.start, selection.end, false);
              }),
            ],
          ],
        );
      },
    );
  }

  Widget _block(String id, String label, String value, Color color, bool dark) {
    final ink = dark ? const Color(0xffeeeeee) : const Color(0xff152332);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          border: Border.all(width: .8, color: color),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: TextStyle(color: ink, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: .5)),
          const SizedBox(height: 7),
          _selectable(id, value, ink, dark),
        ]),
      ),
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
            : (glossary.keys.where((term) => term.toLowerCase().contains(query.trim().toLowerCase())).toList()..sort());
        return AlertDialog(
          title: Text(single ?? 'Technical definitions'),
          content: SizedBox(
            width: 360,
            child: single != null
                ? SingleChildScrollView(child: SelectableText(glossary[single]!))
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
                            SelectableText(glossary[entries[i]]!),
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

  Widget _card(String title, Color border, Color ink, List<Widget> children) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(border: Border.all(color: border, width: .8),
          borderRadius: BorderRadius.circular(12)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: TextStyle(color: ink, fontSize: 15, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          ...children,
        ]),
      ),
    );
  }

  Widget _lead(String label, Color ink) => Padding(
    padding: const EdgeInsets.only(top: 5, bottom: 6),
    child: Text(label, style: TextStyle(color: ink, fontWeight: FontWeight.w700, fontSize: 14)),
  );

  Widget _theory(BuildContext context, String id, String value, Color ink, bool dark, List<String> terms) => Padding(
    padding: const EdgeInsets.only(bottom: 11),
    child: _LinkedTheory(
      key: ValueKey(id), text: value, ink: ink, dark: dark, marks: marks[id] ?? [],
      onTerm: (term) => _showDefinitions(context, terms, single: term),
      onMark: (start, end, add) => onMark(id, start, end, add),
    ),
  );

  Widget _math(String id, String expression, Color border) => Padding(
    padding: const EdgeInsets.only(bottom: 11),
    child: _Formula(expression: expression, target: false, overrideColor: border,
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

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? const Color(0xffeeeeee) : const Color(0xff152332);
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
      final text = [topic.title, topic.body, ...examples.take(2), ...?extra,
        solution.problem, ...solution.steps.map((step) => step.text)].join(' ');
      return _matchersIn(text).where((entry) => entry.value.hasMatch(text))
          .map((entry) => entry.key).toList()
        ..sort((a,b) => a.toLowerCase().compareTo(b.toLowerCase()));
    });
    return Padding(
      padding: const EdgeInsets.only(top: 23, bottom: 4),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(number, style: TextStyle(color: ink, fontWeight: FontWeight.w700, letterSpacing: 1.0)),
        const SizedBox(height: 5),
        Text(topic.title, style: TextStyle(fontSize: 21, fontWeight: FontWeight.w700, color: ink)),
        const SizedBox(height: 10),
        _card('General theory', general, ink, [
          for (var p=0; p<paragraphs.length; p++)
            if (!_targetParagraph(number,p))
              _theory(context, '$originalKey:p$p', paragraphs[p], ink, dark, terms),
          if (extra != null) _theory(context, '$number:extra0', extra[0], ink, dark, terms),
          if (extra == null && !paragraphs.asMap().keys.any((p) => !_targetParagraph(number,p)))
            _theory(context, '$number:generalFallback', generalFallback[number] ??
              glossary[terms.isNotEmpty ? terms.first : 'statement']!, ink, dark, terms),
          for (var i=0; i<(formulae[number]?.length ?? 0); i++)
            if (!_targetFormulae.contains('$number:$i')) _math('$number:f$i', formulae[number]![i], general),
          if (tables[number] != null) _TheoryTable(data: tables[number]!),
          if (number == '7.1') const _ComplexPlane(),
          _generalExample(context, 'Example', '$number:example0', prompts[0], examples[0], ink, dark, terms),
          _generalExample(context, 'Exception / counterexample', '$number:example1', prompts[1], examples[1], ink, dark, terms),
        ]),
        _card('Targeted theory', target, ink, [
          for (var p=0; p<paragraphs.length; p++)
            if (_targetParagraph(number,p))
              _theory(context, '$originalKey:p$p', paragraphs[p], ink, dark, terms),
          if (extra != null) _theory(context, '$number:extra1', extra[1], ink, dark, terms),
          if (extra == null && !paragraphs.asMap().keys.any((p) => _targetParagraph(number,p)))
            _theory(context, '$number:methodFallback', targetedFallback[number] ??
              'Apply the relevant definition to arbitrary objects before substituting particular values. Check counterexamples separately.', ink, dark, terms),
          for (var i=0; i<(formulae[number]?.length ?? 0); i++)
            if (_targetFormulae.contains('$number:$i')) _math('$number:f$i', formulae[number]![i], target),
          Divider(color: ink.withValues(alpha: .18), height: 20),
          _lead('Worked example', ink),
          _lead('Problem', ink),
          _theory(context, '$number:workedProblem', solution.problem, ink, dark, terms),
          _lead('Solution', ink),
          for (var k=0; k<solution.steps.length; k++) ...[
            _theory(context, '$number:workedStep$k', solution.steps[k].text, ink, dark, terms),
            if (solution.steps[k].math.isNotEmpty)
              _math('$number:workedMath$k', solution.steps[k].math, target),
            if ((number == '1.1' && k == 2) || (number == '1.6' && k == 3))
              _TheoryTable(data: workedTruthTables[number]!),
          ],
        ]),
        _block('$number:exercise', 'ORIGINAL WORKSHEET · AUFGABE ' + number.split('.').last,
          exercise.replaceAllMapped(RegExp(r'\s+\((\d+)\)'), (m) => '\n\n(' + m[1]! + ')'), target, dark),
        Divider(color: ink.withValues(alpha: .14), height: 20),
      ]),
    );
  }
}

final _termsCache = <String, List<String>>{};
// A plain substring check rules out most terms before running their slower regex.
Iterable<MapEntry<String, RegExp>> _matchersIn(String text) {
  final lower = text.toLowerCase();
  return glossaryMatchers.entries.where((entry) => lower.contains(entry.key.toLowerCase()));
}
// Glossary matches depend only on the text, so compute them once per paragraph.
final _linkCache = <String, List<({int start, int end, String term})>>{};
List<({int start, int end, String term})> _linksFor(String text) => _linkCache.putIfAbsent(text, () {
  final candidates = <({int start, int end, String term})>[];
  for (final entry in _matchersIn(text)) {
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

class _LinkedTheory extends StatefulWidget {
  final String text;
  final Color ink;
  final bool dark;
  final List<List<int>> marks;
  final void Function(String) onTerm;
  final void Function(int, int, bool) onMark;
  const _LinkedTheory({super.key, required this.text, required this.ink, required this.dark,
    required this.marks, required this.onTerm, required this.onMark});
  @override
  State<_LinkedTheory> createState() => _LinkedTheoryState();
}
class _LinkedTheoryState extends State<_LinkedTheory> {
  final _selection = SelectionListenerNotifier();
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
    _selection.dispose();
    super.dispose();
  }

  TextSpan _linkedSpan() {
    final text = widget.text;
    final links = _linksFor(text);
    final bounds = <int>{0,text.length};
    for (final link in links) { bounds.add(link.start); bounds.add(link.end); }
    for (final range in widget.marks) {
      bounds.add(range[0].clamp(0,text.length).toInt());
      bounds.add(range[1].clamp(0,text.length).toInt());
    }
    final sorted = bounds.toList()..sort();
    final spans = <TextSpan>[];
    for (var i=0;i<sorted.length-1;i++) {
      final start=sorted[i], end=sorted[i+1];
      if (start==end) continue;
      String? term;
      String? key;
      for (final link in links) {
        if (link.start<=start && end<=link.end) {
          term=link.term; key=link.start.toString()+':'+link.end.toString()+':'+link.term; break;
        }
      }
      final marked = widget.marks.any((range) => range[0]<=start && end<=range[1]);
      TapGestureRecognizer? recognizer;
      if (term != null && key != null) {
        final selectedTerm = term;
        recognizer = _recognizers.putIfAbsent(key, () => TapGestureRecognizer());
        recognizer.onTap = () => widget.onTerm(selectedTerm);
      }
      spans.add(TextSpan(
        text: text.substring(start,end),
        recognizer: recognizer,
        style: TextStyle(
          decoration: term == null ? null : TextDecoration.underline,
          decorationColor: widget.ink,
          decorationThickness: 1.1,
          backgroundColor: marked ? (widget.dark ? const Color(0xff174a80) : const Color(0xffbae6fd)) : null,
        ),
      ));
    }
    return TextSpan(style: TextStyle(color: widget.ink, fontSize: 16, height: 1.65), children: spans);
  }
  @override
  Widget build(BuildContext context) {
    return SelectionArea(
      contextMenuBuilder: (context, state) {
        final range = _selection.registered ? _selection.selection.range : null;
        final start = range == null ? 0 : (range.startOffset < range.endOffset ? range.startOffset : range.endOffset);
        final end = range == null ? 0 : (range.startOffset < range.endOffset ? range.endOffset : range.startOffset);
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
      child: SelectionListener(
        selectionNotifier: _selection,
        child: Builder(builder: (context) => RichText(
          text: _linkedSpan(),
          textScaler: MediaQuery.textScalerOf(context),
          selectionRegistrar: SelectionContainer.maybeOf(context),
          selectionColor: const Color(0x8838bdf8),
        )),
      ),
    );
  }
}
class _Formula extends StatelessWidget {
  final String expression;
  final bool marked, target;
  final Color? overrideColor;
  final VoidCallback onTap;
  const _Formula({required this.expression, required this.marked, required this.target, required this.onTap, this.overrideColor});
  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? const Color(0xffeeeeee) : const Color(0xff152332);
    final color = marked ? const Color(0xff38bdf8) : (overrideColor ?? theoryColor(target, dark));
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
        decoration: BoxDecoration(color: marked ? color.withValues(alpha: .16) : null, border: Border.all(width: .8, color: color), borderRadius: BorderRadius.circular(12)),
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
                  child: Text(cell, textAlign: TextAlign.center, style: TextStyle(fontSize: 13,
                    color: ink,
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

const Map<String,List<String>> formulae = {
  '1.1': [r'\neg\neg A\equiv A',r'\neg(A\land B)\equiv\neg A\lor\neg B',r'\neg(A\lor B)\equiv\neg A\land\neg B',r'2^n\text{ truth assignments}'],
  '1.2': [r'A\Rightarrow B\;\equiv\;\neg B\Rightarrow\neg A',r'(A\Rightarrow B)\land\neg B\Rightarrow\neg A'],
  '1.3': [r'n=2k\quad\text{or}\quad n=2k+1',r'n(n+1)\equiv 0\pmod{2}'],
  '1.4': [r'\neg(A\Rightarrow B)\equiv A\land\neg B'],
  '1.5': [r'\neg\forall x\,P(x)\equiv\exists x\,\neg P(x)',r'\neg\exists x\,P(x)\equiv\forall x\,\neg P(x)',r'\neg\forall x\exists y\,P(x,y)\equiv\exists x\forall y\,\neg P(x,y)'],
  '1.6': [r'(A\Rightarrow B)\land(B\Rightarrow C)\Rightarrow(A\Rightarrow C)'],
  '2.1': [r'(A\cup B)^c=A^c\cap B^c',r'(A\cap B)^c=A^c\cup B^c',r'A\cap(B\cup C)=(A\cap B)\cup(A\cap C)'],
  '2.2': [r'\neg(x\geq 0)\equiv x<0',r'\neg(P\Rightarrow Q)\equiv P\land\neg Q'],
  '2.3': [r'\exists x\;(x\in A\land x\in B)\iff A\cap B\ne\varnothing',r'\forall x\;(x\in A\Rightarrow x\in B)\iff A\subseteq B'],
  '2.4': [r'\mathcal P(A)=\{X\mid X\subseteq A\}',r'|\mathcal P(A)|=2^{|A|}'],
  '2.5': [r'f(x)=f(y)\Rightarrow x=y',r'\forall y\in B\;\exists x\in A:\ f(x)=y'],
  '2.6': [r'(g\circ f)(x)=g(f(x))',r'(g\circ f)^{-1}=f^{-1}\circ g^{-1}'],
  '3.1': [r'xRy\land yRz\Rightarrow xRz',r'xRy\land yRx\Rightarrow x=y'],
  '3.2': [r'[a]=\{x\in A\mid xRa\}',r'a\equiv b\pmod m\iff m\mid(a-b)'],
  '3.3': [r'P(n_0),\quad P(k)\Rightarrow P(k+1)',r'\Longrightarrow\forall n\ge n_0:\ P(n)'],
  '3.4': [r'a\mid b\iff\exists k\in\mathbb Z:\ b=ak'],
  '3.5': [r'(a,b)\le(c,d)\iff a\le c\land b\le d'],
  '3.6': [r'a^{k+1}=a\cdot a^k'],
  '4.1': [r'a_{n+1}=f(a_n),\quad a_0=c'],
  '4.2': [r'A\text{ countably infinite}\iff A\cong\mathbb N'],
  '4.3': [r'F_0=0,\quad F_1=1',r'F_{n+2}=F_{n+1}+F_n'],
  '4.4': [r'|A|<|\mathcal P(A)|',r'D=\{a\in A\mid a\notin f(a)\}'],
  '4.5': [r'\operatorname{supp}(f)=\{x\mid f(x)\ne0\}'],
  '4.6': [r'P(n_0),\quad \forall k\ge n_0:\ P(k)\Rightarrow P(k+1)'],
  '5.1': [r'(a*b)*c=a*(b*c)',r'e*a=a*e=a',r'a*a^{-1}=a^{-1}*a=e'],
  '5.2': [r'P(n,k)=\frac{n!}{(n-k)!}',r'\binom nk=\frac{n!}{k!(n-k)!}',r'N_{\text{with repetition}}=n^k'],
  '5.3': [r'H\ne\varnothing,\quad xy^{-1}\in H\;\; (x,y\in H)'],
  '5.4': [r'a(b+c)=ab+ac',r'a\in(\mathbb Z/n\mathbb Z)^\times\iff\gcd(a,n)=1'],
  '5.5': [r'x^2\ge 0\quad(x\in K)',r'i^2=-1'],
  '5.6': [r'10^k',r'\binom{10}{r}\,r!\,S(k,r)'],
  '5.7': [r'\binom nr\binom{n-r}{s}'],
  '6.1': [r'S(n,k)=\frac{\#\{\text{onto maps to }[k]\}}{k!}'],
  '6.2': [r'p\mid ab\Rightarrow p\mid a\lor p\mid b'],
  '6.3': [r'S(n,k)=S(n-1,k-1)+kS(n-1,k)'],
  '6.4': [r'|A\cup B|=|A|+|B|-|A\cap B|'],
  '6.5': [r'D_n=n!\sum_{k=0}^{n}\frac{(-1)^k}{k!}',r'D_n=(n-1)(D_{n-1}+D_{n-2})'],
  '6.6': [r'(d_k\cdots d_0)_b=\sum_{i=0}^k d_i b^i'],
  '7.1': [r'z=a+bi,\quad i^2=-1',r'\overline z=a-bi,\quad |z|=\sqrt{a^2+b^2}',r'z^{-1}=\frac{\overline z}{|z|^2}\quad(z\ne0)'],
  '7.2': [r'0\in U,\quad \alpha u+\beta v\in U'],
  '7.3': [r'z_k=r^{1/n}e^{i(\theta+2\pi k)/n}',r'k=0,\ldots,n-1'],
  '7.4': [r'\operatorname{span}(v_1,\ldots,v_k)=\{\sum_{i=1}^{k}\alpha_i v_i\}'],
  '7.5': [r'\sum_{i=1}^k\alpha_iv_i=0\Rightarrow\alpha_1=\cdots=\alpha_k=0'],
  '7.6': [r'v=\sum_{i=1}^n c_i b_i,\quad\dim V=n'],
  '8.1': [r'p(x)=a+bx+cx^2',r'[p]_E=\begin{pmatrix}a\\b\\c\end{pmatrix}'],
  '8.2': [r'\ker f=\{u:f(u)=0\}',r'\operatorname{im}f=\{f(u):u\in U\}',r'\dim\ker f+\dim\operatorname{im}f=\dim U'],
  '8.3': [r'U+W=\{u+w:u\in U,\ w\in W\}',r'U\oplus W\iff U\cap W=\{0\}',r'\dim(U+W)=\dim U+\dim W-\dim(U\cap W)'],
  '8.4': [r'f(\alpha u+\beta v)=\alpha f(u)+\beta f(v)'],
  '8.5': [r'V\cong W\iff\dim V=\dim W'],
  '8.6': [r'M_{C\leftarrow B}(f)=\begin{pmatrix}[f(b_1)]_C&\cdots&[f(b_n)]_C\end{pmatrix}',r'[f(v)]_C=M_{C\leftarrow B}(f)[v]_B'],
  '8.7': [r'\begin{pmatrix}1&2\\3&4\end{pmatrix}\begin{pmatrix}2\\1\end{pmatrix}=\begin{pmatrix}4\\10\end{pmatrix}'],
  '8.8': [r'(AB)_{ij}=\sum_k A_{ik}B_{kj}',r'AB\ne BA\ \text{in general}'],
  '9.1': [r'M_{C\leftarrow B}=P_C^{-1}AP_B'],
  '9.2': [r'M(g\circ f)=M(g)M(f)'],
  '9.3': [r'M_{B\leftarrow B}=P_B^{-1}AP_B'],
  '9.4': [r'[u]_B=P_B^{-1}u',r'\begin{pmatrix}a&b\\c&d\end{pmatrix}^{-1}=\frac{1}{ad-bc}\begin{pmatrix}d&-b\\-c&a\end{pmatrix}'],
  '9.5': [r'g\circ f=\operatorname{id}_U\Rightarrow f\text{ injective},\ g\text{ surjective}'],
  '9.6': [r"M_{C'\leftarrow B'}=S_{C'\leftarrow C}M_{C\leftarrow B}S_{B\leftarrow B'}"],
  '10.1': [r'\ker f=\{u\in U:f(u)=0\}',r'\operatorname{im} f=\{f(u):u\in U\}',r'\dim\ker f+\dim\operatorname{im} f=\dim U'],
  '10.2': [r'M_{B\leftarrow B}=P_B^{-1}AP_B'],
  '10.3': [r'\operatorname{rank}A+\operatorname{nullity}A=n'],
  '10.4': [r'(A+B)^2=A^2+AB+BA+B^2'],
  '10.5': [r'F\in\mathbb R^{m\times n},\ G\in\mathbb R^{p\times m}',r'GF\in\mathbb R^{p\times n}'],
  '10.6': [r'A x=0,\quad \dim\ker A=n-\operatorname{rank}A'],
};
const Map<String,List<List<String>>> tables = {
  '1.1': [['A','B','¬A','A∧B','A∨B','A⇒B','A⇔B'],['0','0','1','0','0','1','1'],['0','1','1','0','1','1','0'],['1','0','0','0','1','0','0'],['1','1','0','1','1','1','1']],
  '1.2': [['A','B','A⇒B','B⇒A','¬B⇒¬A'],['0','0','1','1','1'],['0','1','1','0','1'],['1','0','0','1','0'],['1','1','1','1','1']],
  '1.4': [['A','B','A⇒B','Violation'],['0','0','1','0'],['0','1','1','0'],['1','0','0','1'],['1','1','1','0']],
  '1.5': [['Original','Negation'],['∀ x: P(x)','∃ x: ¬P(x)'],['∃ x: P(x)','∀ x: ¬P(x)']],
  '2.1': [['x∈A','x∈B','A∪B','A∩B','A∖B'],['0','0','0','0','0'],['0','1','1','0','0'],['1','0','1','0','1'],['1','1','1','1','0']],
  '3.1': [['Property','Criterion'],['Reflexive','xRx'],['Symmetric','xRy ⇒ yRx'],['Antisymmetric','xRy and yRx ⇒ x=y'],['Transitive','xRy and yRz ⇒ xRz']],
  '4.3': [['n','0','1','2','3','4','5','6'],['Fₙ','0','1','1','2','3','5','8']],
  '5.2': [['Selection','Count'],['Ordered, repetition','nᵏ'],['Ordered, distinct','n!/(n−k)!'],['Unordered, distinct','C(n,k)']],
  '6.1': [['n / k','1','2','3','4'],['1','1','0','0','0'],['2','1','1','0','0'],['3','1','3','1','0'],['4','1','7','6','1']],
  '6.6': [['Binary position','2³','2²','2¹','2⁰'],['Digit','1','0','1','1'],['Value','8','0','2','1']],
  '10.3': [['Quantity','How to find'],['Rank','Pivot columns'],['Nullity','Free variables'],['Domain dim.','Column count']],
};

// English theory aligned to the saved topic overview (sheets 1–8)
// Original worksheet exercises are included after corresponding theory; no quizzes.
const List<Sheet> sheets = [
  Sheet('Logic and proofs', [
    Topic('Logical equivalence', '''A statement has exactly one truth value, true (1) or false (0). An open predicate such as x > 2 becomes a statement after x is specified or quantified. Negation ¬ reverses truth; ∧ is true only when both inputs are true; ∨ is inclusive OR and is true when at least one is true.

A ⇒ B fails only when A is true and B is false. A ⇔ B is true when both have the same truth value. To compare compound expressions, make one row for every assignment (2ⁿ rows for n variables), calculate intermediate columns from the innermost parentheses outward, then compare the final columns. Equivalence requires agreement in every row.

Double negation gives ¬¬A ≡ A. De Morgan's laws give ¬(A ∧ B) ≡ ¬A ∨ ¬B and ¬(A ∨ B) ≡ ¬A ∧ ¬B.'''),
    Topic('Implication and contraposition', '''A ⇒ B and its converse B ⇒ A are generally different. A wet road, for instance, need not imply rain. The contrapositive ¬B ⇒ ¬A, however, is equivalent to A ⇒ B. Modus ponens derives B from A and A ⇒ B; modus tollens derives ¬A from ¬B and A ⇒ B.

A truth table can distinguish a statement from its converse, while a counterexample needs only one assignment on which they differ. In a proof by contradiction, assume the negation of the desired conclusion and derive an impossibility.'''),
    Topic('Mathematical proofs', '''A universal statement requires a proof for an arbitrary element of its domain; one counterexample disproves it. An even integer is 2k and an odd integer is 2k+1 for an integer k. For consecutive integers n and n+1, exactly one is even, so their product is even.

A prime is an integer greater than 1 with no positive divisors except 1 and itself. To disprove a universal claim of primality, find a value that gives a composite number and exhibit a nontrivial factor. Numerical examples alone never establish an unrestricted universal claim.'''),
    Topic('Testing implications', '''An implication is violated precisely by A ∧ ¬B. When testing a rule of the form “if a card has property A on one face, it has property B on the other,” inspect cards showing A or ¬B. A card showing B or ¬A does not itself threaten the rule.

This is why the relevant cases are the premise being true and the conclusion being false, rather than all cards matching either positive property. It is the same idea underlying the truth table for implication.'''),
    Topic('Quantifiers and their negation', '''∀ means “for every” and ∃ means “there exists.” Domains matter: ∀x ∈ M means every member of M. With a relation p(a,b), ∀b∃a p(a,b) allows a different a for each b, whereas ∃a∀b p(a,b) requires a single a that works for all b.

To negate a quantified statement, replace ∀ with ∃ and ∃ with ∀ in order, and negate the innermost proposition. For example, ¬∀x∃y P(x,y) ≡ ∃x∀y ¬P(x,y). Distinguish “no object works for all” from “some object fails for at least one.”'''),
    Topic('Tautologies', '''A tautology is true for every truth assignment; a contradiction is always false, and a contingency has both true and false rows. Proofs may use truth tables or deduction.

In a nested implication, assume its premise and show its conclusion. From A ⇒ (B ⇒ C) and A ⇒ B, assuming A yields both B ⇒ C and B, hence C. Proof by cases handles A ∨ B by proving the conclusion separately from A and from B.'''),
  ]),
  Sheet('Sets, quantifiers and functions', [
    Topic('Set operations', '''A ⊆ M means every member of A lies in M. A ∪ B contains elements from either set; A ∩ B contains elements in both; Aᶜ = M ∖ A. To prove set equality, show x belongs to the left-hand side exactly when it belongs to the right-hand side, or prove both inclusions.

De Morgan: (A ∪ B)ᶜ = Aᶜ ∩ Bᶜ and (A ∩ B)ᶜ = Aᶜ ∪ Bᶜ. Intersection and union distribute over each other. When two unions and two intersections with a common A agree, split into cases x ∈ A and x ∉ A.'''),
    Topic('Quantifier negation', '''Negation swaps universal and existential quantifiers. Reverse inequalities correctly: ¬(x ≥ 0) means x < 0; ¬(x = 2) can be written x < 2 or x > 2 over an ordered set. Keep the order of quantifiers while switching their types.

To negate P ⇒ Q, retain P and negate Q, joining them with AND. This matters when an implication occurs inside nested quantified statements.'''),
    Topic('Set logic', '''The logical formula ∃x(x ∈ A ∧ x ∈ B) means A ∩ B is nonempty. The statement ∀x(x ∈ A ⇒ x ∉ B) means the sets are disjoint. A witness in A but outside B is equivalent to A ∖ B ≠ ∅.

A universal implication about elements of A ∩ B belonging to C means A ∩ B ⊆ C. Translate predicates by identifying exactly the set of elements satisfying them.'''),
    Topic('Power sets', '''The power set P(A) is the set of all subsets of A. Both ∅ and A are members of P(A), and a finite n-element set has precisely 2ⁿ subsets because each element can be included or excluded.

Membership and inclusion have different types: x ∈ A says x is an element; {x} ⊆ A says its singleton is a subset. P(A) ⊆ P(B) exactly when A ⊆ B. P(A ∩ B) = P(A) ∩ P(B), but the corresponding union identity need not hold.'''),
    Topic('Function properties', '''A function f:A→B assigns each input exactly one output. The domain is A, codomain B, and image f(A) is the subset actually reached. Injective means equal outputs imply equal inputs. Surjective means every codomain element has a preimage. Bijective means both.

An injectivity proof starts with f(x)=f(y) and derives x=y. To prove surjectivity, choose an arbitrary y in the codomain and show a suitable x in the domain exists. A function has an inverse on its full codomain precisely when bijective.'''),
    Topic('Function composition', '''For f:A→B and g:B→C, (g∘f)(x)=g(f(x)). Read compositions from right to left. Composition is associative but generally not commutative. Identity maps satisfy f∘id_A=f and id_B∘f=f.

Composing injective functions preserves injectivity; composing surjective functions preserves surjectivity. If both are bijective, (g∘f)⁻¹=f⁻¹∘g⁻¹. Always check that domains and codomains match.'''),
  ]),
  Sheet('Relations and induction', [
    Topic('Properties of relations', '''A binary relation on A is a subset of A×A. Reflexive means xRx; symmetric means xRy ⇒ yRx; antisymmetric means xRy and yRx ⇒ x=y; transitive means xRy and yRz ⇒ xRz.

Properties must be verified for arbitrary elements. A counterexample to any required universal condition disproves that property. Antisymmetry does not mean the relation must be asymmetric: equal elements may be related both ways.'''),
    Topic('Equivalence relations', '''An equivalence relation is reflexive, symmetric and transitive. The equivalence class [a] consists of every x satisfying xRa. Classes are nonempty, equal or disjoint, and their union is the entire set: they form a partition.

For congruence modulo m, aRb means m divides a−b. Reflexivity follows from m|0, symmetry from closure under negation, and transitivity from closure under adding multiples of m.'''),
    Topic('Mathematical induction', '''To prove P(n) for all integers n≥n₀: establish P(n₀); assume P(k) for arbitrary k≥n₀; use the hypothesis to derive P(k+1). The induction hypothesis is a temporary assumption, not the desired conclusion.

For sums, rewrite the sum up to k+1 as the sum up to k plus the new term. For divisibility, rewrite the next expression as a multiple of the previous expression plus a term whose divisibility is known.'''),
    Topic('Divisibility and order', '''For positive integers a,b, a divides b means b=ak for some integer k. Divisibility is reflexive and transitive. On positive integers it is antisymmetric because a|b and b|a imply a=b.

A partial order satisfies reflexivity, antisymmetry and transitivity. It is total only if every pair is comparable. Divisibility is generally not total: two distinct primes do not divide one another.'''),
    Topic('Product order', '''On a product A×B, a coordinatewise partial order is defined by (a,b)≤(c,d) exactly when a≤c and b≤d. Its order properties follow coordinate by coordinate from the component orders.

It need not be total: one pair can have a smaller first coordinate and a larger second coordinate. Lexicographic order instead checks the first unequal coordinate, so with total component orders it is total.'''),
    Topic('Induction for inequalities', '''Induction applies to inequalities as well as equalities. Multiplying an inequality by a positive number preserves its direction; adding equal terms also preserves it. To prove an exponential bound, express a^(k+1)=a·a^k and use the hypothesis when a>0.

After applying the hypothesis, establish explicitly that the resulting bound reaches the desired next expression. A stronger bound sometimes makes the induction step easier, but its base case must also hold.'''),
  ]),
  Sheet('Sequences and countability', [
    Topic('Recursively defined sequences', '''A sequence is a function from an integer index set to a set of values. A recursive definition provides initial values and a rule expressing later values in terms of earlier ones. An explicit formula gives the nth value directly.

To establish an explicit formula, verify the required starting values and substitute it in the recursion. To derive properties, use ordinary induction for a one-step recursion and strong induction or multiple initial cases when more than one earlier term is required.'''),
    Topic('Countability', '''A set is countably infinite if it admits a bijection with the natural numbers. At most countable includes finite sets as well. A listing is sufficient for countability when every element eventually appears; duplicates can be discarded.

The integers can be listed by alternating nonnegative and negative values. Pairs of natural numbers can be enumerated diagonally by increasing sum. Countable unions of countable sets and finite products of countable sets are countable.'''),
    Topic('Fibonacci sequence', '''With F₀=0 and F₁=1, Fibonacci numbers satisfy Fₙ₊₂=Fₙ₊₁+Fₙ. Identities involving the sequence often require using the same recurrence on both sides or proving two initial cases.

For sums, express Fₖ as Fₖ₊₂−Fₖ₊₁ and observe telescoping cancellation. When indexing differently, check initial values carefully: changing the starting convention changes formula offsets.'''),
    Topic('Cantor’s theorem', '''For every set A, its power set P(A) has strictly larger cardinality than A. The singleton map a↦{a} is injective. To exclude a surjection f:A→P(A), consider D={a∈A | a∉f(a)}.

If D=f(d), then d∈D precisely when d∉D, a contradiction. This diagonal construction works even for infinite sets and shows why no enumeration can list all subsets of the natural numbers.'''),
    Topic('Finitely supported functions', '''A function on a countable domain has finite support when it is nonzero at only finitely many inputs. Its data can be described by a finite list of input-value pairs.

If the possible nonzero values are countable, each fixed-length list belongs to a finite product of countable sets. Taking the union over all possible finite lengths remains countable. This reasoning does not apply to arbitrary functions with infinitely many nonzero values.'''),
    Topic('Common induction errors', '''The step P(k)⇒P(k+1) must work for every k from the proven base onward. A proof can fail because an overlap is empty in the first step, because the hypothesis is used beyond its valid range, or because it assumes the statement it needs to prove.

Check the first transition explicitly, distinguish the base case from the hypothesis, and verify that each algebraic transformation preserves the assumptions of the theorem.'''),
  ]),
  Sheet('Algebraic structures and counting', [
    Topic('Groups', '''A group (G,*) is a set with a closed associative operation, an identity e, and an inverse for every element. If the operation is also commutative, the group is abelian. Closure means a*b remains in G.

The neutral element and inverses are unique. In additive notation, identity is 0 and inverse is −a; in multiplicative notation, identity is 1 and inverse is a⁻¹. Always identify which operation is being used before checking the axioms.'''),
    Topic('Combinatorics', '''The addition principle applies to disjoint alternatives; the multiplication principle applies to successive choices. Ordering and repetition determine the correct formula: permutations of n distinct objects number n!, ordered samples of k distinct objects number n!/(n−k)!, and unordered samples number C(n,k)=n!/[k!(n−k)!].

If repetition is allowed and each of k positions has n choices, there are nᵏ sequences. Dividing by k! is valid only when each unordered choice is counted exactly k! times.'''),
    Topic('Subgroups', '''A subgroup H of G is a subset that forms a group with the same operation. The subgroup criterion says H is a subgroup if it is nonempty and xy⁻¹∈H for every x,y∈H; in additive notation, x−y∈H.

The criterion implies identity, inverses and closure, while associativity is inherited. A subset may be closed under the operation but lack inverse elements, so closure alone is not sufficient.'''),
    Topic('Rings', '''A ring has addition and multiplication. Under addition it forms an abelian group; multiplication is associative; and multiplication distributes over addition. A ring may have multiplicative identity and may be commutative, depending on the stated convention.

A zero divisor is a nonzero element a with ab=0 for some nonzero b. A unit is an element with a multiplicative inverse. In modular arithmetic, an element modulo n is a unit exactly when its greatest common divisor with n is 1.'''),
    Topic('Ordered fields', '''A field has commutative addition and multiplication, with multiplicative inverses for all nonzero elements, and the distributive law. An ordered field has a compatible total order: inequalities are preserved by adding the same term and by multiplication by positive terms.

Every square is nonnegative in an ordered field. Hence a field containing an element i with i²=−1 cannot admit such an order. This distinguishes ℝ from ℂ even though both are fields.'''),
    Topic('PIN counting', '''A PIN is a sequence, not an ordinary integer, so an initial zero is allowed unless the problem says otherwise. With ten digits and k positions, unrestricted PINs number 10ᵏ. Without repetition, multiply 10·9·… through k factors.

For exactly r different digits, first choose the distinct digits and then count onto assignments of the k positions to those r digits, so every chosen digit appears. Distinguish “exactly” from “at most” and use disjoint cases or inclusion–exclusion.'''),
    Topic('Team selection', '''A team normally has no internal ordering, so choose k people from n with C(n,k). If roles are distinct, assignments are ordered. Selecting disjoint teams requires reducing the available pool after the first selection.

For two labeled teams of sizes r and s, the count is C(n,r)C(n−r,s). If the teams are indistinguishable and have equal size, divide by 2! to remove the exchange symmetry. Restrictions can be handled by sorting into disjoint cases.'''),
  ]),
  Sheet('Advanced combinatorics and number theory', [
    Topic('Stirling numbers of the second kind', '''S(n,k) counts partitions of n distinct objects into k nonempty unlabeled blocks. Unlike ordinary choices, all objects must be assigned, and the blocks themselves have no names.

Boundary values include S(0,0)=1, S(n,1)=1 for n≥1, S(n,n)=1, and S(n,k)=0 when k>n. The number of onto functions to a labeled k-element set is k!S(n,k), because the blocks can be labeled in k! ways.'''),
    Topic('Prime divisibility', '''Euclid’s lemma says that if a prime p divides ab, then p divides a or p divides b. Its primality assumption matters: a composite divisor can divide a product without dividing either factor.

The fundamental theorem of arithmetic gives unique prime factorization of positive integers greater than 1. To compare divisibility, compare the nonnegative prime exponents; gcd takes their minima and lcm their maxima.'''),
    Topic('Stirling recursion', '''To partition n distinct objects into k nonempty blocks, inspect a distinguished object. If its block is a singleton, partition the remaining n−1 elements into k−1 blocks. Otherwise partition the others into k blocks and insert the distinguished object into any one of them.

The disjoint cases yield S(n,k)=S(n−1,k−1)+kS(n−1,k). Boundary values let the recurrence generate the full table.'''),
    Topic('Inclusion–exclusion', '''Simple addition overcounts overlapping events. For two finite sets, |A∪B|=|A|+|B|−|A∩B|. For three sets, subtract all pairwise intersections and add back the triple intersection.

The general rule alternates signs by intersection size. To count configurations satisfying none of several forbidden properties, subtract the union of forbidden events from the total; repeated overlaps are corrected automatically.'''),
    Topic('Derangements', '''A derangement is a permutation π of n elements with π(i)≠i for all i. A fixed point is an element left in its original position. For a chosen set of k fixed points, the remaining n−k elements can be permuted in (n−k)! ways.

Inclusion–exclusion gives Dₙ=n! Σₖ₌₀ⁿ (−1)ᵏ/k!. Equivalently, Dₙ=(n−1)(Dₙ₋₁+Dₙ₋₂), with D₀=1 and D₁=0. Distinguish no fixed points from at least one fixed point.'''),
    Topic('Positional numeral systems', '''In base b≥2, digits are integers from 0 to b−1. The digit string dₖ…d₀ represents Σ dᵢbⁱ. Leading zeros change the representation's length but not its value.

To convert a nonnegative integer to base b, repeatedly divide by b, record each remainder, and read the remainders in reverse order. To convert back, multiply each digit by its positional weight. Divisibility properties can often be inferred from powers of the base modulo a divisor.'''),
  ]),
  Sheet('Complex numbers and vector spaces', [
    Topic('Complex numbers', '''A complex number is z=a+bi with a,b∈ℝ and i²=−1. Addition is componentwise; multiplication expands with i² replaced by −1. The conjugate is z̄=a−bi, and |z|²=z z̄=a²+b².

For z≠0, z⁻¹=z̄/|z|². In polar form z=r(cos θ+i sin θ), multiplication multiplies moduli and adds arguments. Arguments are defined modulo 2π.'''),
    Topic('Vector subspaces', '''A vector space is a set with vector addition and scalar multiplication satisfying the vector-space axioms. A subset U of a vector space V is a subspace exactly when it contains zero and is closed under addition and scalar multiplication.

Equivalently, a nonempty U is a subspace if αu+βv∈U for every u,v∈U and every scalar α,β. A homogeneous linear equation defines a subspace; a nonhomogeneous equation generally does not because zero fails.'''),
    Topic('Complex equations', '''Quadratic equations over ℂ can be solved with the usual quadratic formula, allowing square roots of negative real numbers. A real-coefficient polynomial has conjugate pairs of nonreal roots.

For zⁿ=w≠0, write w=r e^(iθ). The roots have modulus r^(1/n) and arguments (θ+2πk)/n for k=0,…,n−1. These n distinct roots are evenly spaced on a circle. To express them in Cartesian form, use the cosine and sine of each argument.'''),
    Topic('Linear span', '''The span of vectors v₁,…,vₖ is the set of all linear combinations α₁v₁+…+αₖvₖ. It is the smallest subspace containing those vectors. Membership of a vector w is equivalent to the existence of coefficients with Σαᵢvᵢ=w.

Place the generators as columns in a matrix and solve Ax=w. A consistent system proves w lies in the span; an inconsistent system proves it does not.'''),
    Topic('Linear independence', '''Vectors v₁,…,vₖ are linearly independent when Σαᵢvᵢ=0 forces every coefficient to vanish. A nontrivial solution means dependence. Equivalently, in a dependent finite list at least one vector is a combination of the others.

Gaussian elimination on the matrix of columns detects independence: every column must be a pivot column. A set of more than n vectors in an n-dimensional space is necessarily dependent.'''),
    Topic('Basis and dimension', '''A basis is a linearly independent spanning set. Each vector has a unique coordinate representation in an ordered basis. Dimension is the number of vectors in any basis of a finite-dimensional space.

To find a basis from spanning vectors, discard dependent vectors; pivot columns in the original matrix provide a basis of its column span. To find a basis of a homogeneous solution space, parametrize the free variables and read off independent direction vectors.'''),
  ]),
  Sheet('Bases, dimensions and linear maps', [
    Topic('Basis changes in polynomial spaces', '''The space P₂ of polynomials of degree at most two has standard basis (1,x,x²). The coordinate vector of a+bx+cx² is (a,b,c) in that basis. Other bases give different coordinate vectors for the same polynomial.

To determine coordinates in an ordered basis B=(p₁,p₂,p₃), solve c₁p₁+c₂p₂+c₃p₃=p by comparing coefficients. A basis-change matrix has the new basis vectors expressed in the receiving coordinate system as its columns.'''),
    Topic('Kernel, image and rank–nullity', '''A linear map preserves addition and scalar multiplication. Its kernel is the set of input vectors mapped to zero; its image is the set of all attained output vectors. Both are subspaces. The rank is the dimension of the image; nullity is the dimension of the kernel.

To determine the kernel, solve the homogeneous system Ax=0. One independent direction vector per free variable gives a basis. For the image, use the original pivot columns. The map is injective exactly when ker f={0} and surjective when the image equals the codomain. Rank plus nullity equals the dimension of the domain.'''),
    Topic('Subspace operations', '''The intersection U∩W is always a subspace. The sum U+W={u+w | u∈U,w∈W} is the smallest subspace containing both U and W. The union U∪W is a subspace exactly when one is contained in the other.

A sum is direct, written U⊕W, when U∩W={0}. In that case the expression v=u+w in the sum is unique and the dimensions add without subtraction.'''),
    Topic('Linearity criterion', '''A map f:V→W over a field K is linear if f(αu+βv)=αf(u)+βf(v) for all vectors and scalars. Equivalently it preserves addition and scalar multiplication. Every linear map sends zero to zero.

Component formulas consisting only of homogeneous linear combinations are linear. A constant offset, product of variables, or nonlinear power can destroy linearity. One failed test suffices to disprove linearity; finitely many successful examples do not prove it.'''),
    Topic('Isomorphisms', '''An isomorphism is a bijective linear map. It preserves vector addition, scalar multiplication, linear independence, spanning and dimension. A linear inverse of an isomorphism is again linear.

Finite-dimensional vector spaces over the same field are isomorphic exactly when their dimensions agree. Given ordered bases of equal length, sending each basis vector of the domain to the corresponding codomain basis vector defines an isomorphism.'''),
    Topic('Representation matrices', '''For f:V→W and ordered bases B=(b₁,…,bₙ), C=(c₁,…,cₘ), the representation matrix has columns [f(bⱼ)]_C. Writing M for that representation matrix, its defining property is [f(v)]_C=M[v]_B.

In standard bases, substitute each standard unit vector into f and use the resulting output as a column. For a nonstandard codomain basis, solve for the coordinates of each output; placing raw standard coordinates in the matrix would be incorrect.'''),
    Topic('Matrix–vector multiplication', '''An m×n matrix maps an n-component coordinate vector to an m-component vector. The ith output entry is the dot product of the ith row with the input vector.

Equivalently, Av is a linear combination of A's columns weighted by the entries of v. This viewpoint explains why the column span equals the image of the associated linear map.'''),
    Topic('Matrix arithmetic', '''Matrices of equal shape add componentwise and may be multiplied by scalars. A product AB exists when columns of A equal rows of B, and (AB)ᵢⱼ=ΣₖAᵢₖBₖⱼ.

Matrix multiplication is associative and distributive but not generally commutative. The identity matrix is neutral for a compatible product; a square matrix is invertible when it has a two-sided inverse.'''),
  ]),
  Sheet('Representation matrices and basis changes', [
    Topic('Matrices in different domain and codomain bases', '''For a linear f:U→V, ordered bases B of U and C of V determine M_C←B(f). Compute f(bⱼ) in ordinary coordinates, express that result in C, and use those coordinate vectors as the matrix columns.

If P_B and P_C have the basis vectors as columns in standard coordinates and A represents f in standard bases, then M_C←B=P_C⁻¹ A P_B. The right factor converts domain coordinates to standard; the left factor converts output coordinates into C. For a vector u given in standard coordinates, first compute [u]_B=P_B⁻¹u, then multiply by M.'''),
    Topic('Matrix products and composition', '''For f_A(x)=Ax and f_B(x)=Bx, the composition f_A∘f_B maps x to A(Bx)=(AB)x. The rightmost map acts first. AB and BA need not be equal.

If domain and codomain coordinates differ, the intermediate basis must match: M_D←C(g) M_C←B(f) represents g∘f from B to D. Otherwise insert the necessary basis conversion.'''),
    Topic('An operator in one chosen basis', '''A linear endomorphism f:V→V acts on the same vector space at input and output. In a basis B its representation is P_B⁻¹ A P_B. One may compute it directly by taking f(b₁),f(b₂),… and expressing each in B.

The resulting matrix need not look like the standard matrix, but both encode the same linear map. When a basis vector is mapped to a scalar multiple of itself, the corresponding column has just that coefficient in its own row.'''),
    Topic('Coordinate conversion and inverse matrices', '''P_B converts B-coordinates to standard coordinates, because u=P_B[u]_B. The inverse P_B⁻¹ converts standard coordinates back to B: [u]_B=P_B⁻¹u. The columns of P_B are the basis vectors.

For a 2×2 matrix [[a,b],[c,d]], the inverse is (1/(ad−bc))[[d,−b],[−c,a]] provided ad−bc≠0. Equivalently solve P_Bc=u by Gaussian elimination.'''),
    Topic('One-sided inverse maps', '''If g∘f=id_U, then f is injective: f(x)=f(y) implies g(f(x))=g(f(y)), hence x=y. The map g is surjective: every u∈U equals g(f(u)) and thus has a preimage in V.

A left inverse forces injectivity, and a right inverse forces surjectivity. In equal finite dimensions, injectivity and surjectivity are equivalent for linear maps.'''),
    Topic('Basis independence of invertibility', '''Invertibility is a property of the linear map, not the particular bases used to describe it. If two representation matrices describe the same map, they are related by invertible coordinate-change matrices on the left and right.

Specifically, M_C′←B′ = S_C′←C M_C←B S_B←B′. A matrix product with invertible outer factors is invertible exactly when the middle matrix is invertible. This statement concerns square representation matrices for maps between equal-dimensional spaces.'''),
  ]),
  Sheet('Kernels, images and matrix applications', [
    Topic('Kernel, image and rank–nullity', '''For f:U→V linear, ker f={u∈U|f(u)=0}, and im f={f(u)|u∈U}. Both are subspaces, of U and V respectively. For a matrix A, the kernel is the solution space Ax=0. The image is the column span.

Row reduce A to parametrize its homogeneous solutions; one vector per free variable gives a kernel basis. To obtain an image basis, use the pivot columns from the ORIGINAL matrix (not from the reduced matrix). Rank–nullity states dim ker f + dim im f = dim U. The dimension on the right is the domain dimension, which may differ from the codomain dimension.'''),
    Topic('Change of basis for an endomorphism', '''Let A be the standard matrix of f:V→V, and let P have the B-basis vectors as columns. Then the matrix of f in B is P⁻¹AP. This is a similarity transformation.

Read it from right to left: convert B-coordinates into standard coordinates, apply A, then convert the result back to B. The formula can be checked directly by computing f on each basis vector, then expressing each image in B.'''),
    Topic('Rank and nullity in practice', '''Rank equals the number of pivots after Gaussian elimination and equals the dimension of the image. Nullity is the number of free variables and equals the dimension of the kernel.

If rows or columns are dependent, the rank is below the maximal possible value. A linear f is injective precisely when ker f={0}; it is surjective precisely when rank equals the codomain dimension. For an n-column matrix, rank + nullity = n.'''),
    Topic('Squares of matrix sums', '''Distributivity gives (A+B)²=A²+AB+BA+B². The scalar identity A²+2AB+B² does not generally carry over to matrices because AB may differ from BA.

For square matrices, the two expressions agree exactly when AB=BA. Always preserve the order of multiplication while expanding, and check dimensions before adding terms.'''),
    Topic('Composing maps of different dimensions', '''For f:ℝⁿ→ℝᵐ and g:ℝᵐ→ℝᵖ, their standard matrices F and G have shapes m×n and p×m. The composition g∘f has matrix GF of shape p×n.

To find these matrices, evaluate each map on standard unit vectors or read off the coefficients of its homogeneous coordinate formulas. Multiplication order follows function composition from right to left.'''),
    Topic('Homogeneous linear systems', '''A homogeneous system Ax=0 is always consistent because x=0 is a solution. Row reduction preserves its solution set. Choose a parameter for each free variable, express dependent variables in terms of them, and write x as a linear combination of parameter direction vectors.

These direction vectors give a basis of the solution space: each parameter is independently selectable and appears explicitly in its own free coordinate. Its dimension equals the number of free variables, n−rank A. Redundant equations do not change the solution space.'''),
  ]),
];

// Original worked examples; exercises below are normalized from the ten supplied worksheets.
const Map<String,List<String>> workedExamples = {
  "1.1": ["Let A mean 4 is even and B mean 4 is prime. A is true, B is false; A and B is false, A or B is true.", "Inclusive OR permits both statements to be true. Exclusive OR would reject that case. Two formulas agreeing in just three of four rows are not equivalent.", "Compare NOT(A AND B) with NOT A OR NOT B. Enumerate TT, TF, FT, FF; both final columns are F,T,T,T. This proves equivalence for all assignments.", " \\neg(A\\land B)\\equiv\\neg A\\lor\\neg B"],
  "1.2": ["If an integer is divisible by 4, it is even. The contrapositive says that an odd integer cannot be divisible by 4.", "The converse fails: 6 is even but not divisible by 4. The inverse also fails for the same integer.", "Prove if n² is odd then n is odd. Assume n is even, write n=2k, square it, and obtain an even square. This proves the contrapositive.", "n=2k\\Rightarrow n^2=4k^2=2(2k^2)"],
  "1.3": ["The integer 8 is even because it equals 2 times 4. The integer 9 is odd because it equals 2 times 4 plus 1.", "Checking n=1,2,3 does not prove a universal claim. For example n²+n+41 is not always prime: n=41 gives a multiple of 41.", "Prove n(n+1) is even for every integer. If n is even, its product is even; if n is odd, n+1 is even. In both cases an even factor exists.", "n(n+1)\\equiv0\\pmod 2"],
  "1.4": ["A rule says every A-card has a 2 on its reverse. Seeing A with a 2 satisfies it; seeing A with a 7 violates it.", "A card showing 2 need not have A on its reverse. The implication is one-directional. A non-A card may legally have 7.", "For cards E, K, 3, 8 and the rule that a vowel implies an even number, inspect E for an odd reverse and 3 for a vowel reverse. K and 8 cannot falsify it.", "\\neg(A\\Rightarrow B)=A\\land\\neg B"],
  "1.5": ["Every integer has a larger integer: choose y=x+1 for each x.", "There is no single integer greater than every integer. Switching universal and existential quantifiers changes the proposition.", "Negate “Every integer has a larger prime.” Swap both quantifiers and negate the predicate: there exists an integer for which every prime is not larger.", "\\neg\\forall x\\exists y\\,P(x,y)\\equiv\\exists x\\forall y\\,\\neg P(x,y)"],
  "1.6": ["A or not A is always true, even when A is false. A and not A is always false.", "A implies B is not a tautology: A=true, B=false makes it false. A statement that happens to be true is not necessarily a tautology.", "Show transitivity of implication. Assume both A implies B and B implies C. Under the additional assumption A, derive B, then C; discharge A.", "((A\\Rightarrow B)\\land(B\\Rightarrow C))\\Rightarrow(A\\Rightarrow C)"],
  "2.1": ["For A={1,2}, B={2,3}, union is {1,2,3} and intersection is {2}. In universe {1,2,3,4}, the complement of A is {3,4}.", "Complement depends on the universe. A and B may each be nonempty while their intersection is empty.", "Prove the distributive law by membership: x lies in A and in B or C exactly when x lies in both A and B, or in both A and C.", "A\\cap(B\\cup C)=(A\\cap B)\\cup(A\\cap C)"],
  "2.2": ["The negation of x≥3 is x<3. At x=3 the first statement is true and its negation is false.", "Using x≤3 as the negation would make both statements true at x=3. A negated implication is not an implication with both parts negated.", "Negate “For every real x, if x>0 then x²>4.” The result is “There exists a positive real x with x²≤4”; x=1 is a witness.", "\\exists x\\in\\mathbb R:\\ x>0\\land x^2\\le4"],
  "2.3": ["Let A={1,2}, B={2,3}. The element 2 witnesses that their intersection is nonempty.", "A universal implication about members of an empty set is true vacuously; it does not assert that a member exists.", "Translate “Every member of A that is in B lies in C” into inclusion. With C={2,4}, check A intersect B={2}, and 2 belongs to C.", "A\\cap B\\subseteq C"],
  "2.4": ["For A={a,b}, the power set contains the empty set, {a}, {b}, and {a,b}: four subsets.", "The power set of the empty set is not empty: it contains the empty set. Also P(A union B) need not equal P(A) union P(B); {a,b} is missing from the latter for disjoint singletons.", "For a set with five elements, choose inclusion or exclusion independently for each element. Multiply five factors of two; there are 32 subsets.", "\\lvert\\mathcal P(A)\\rvert=2^5=32"],
  "2.5": ["The map f from real numbers to real numbers with f(x)=2x+3 is bijective: distinct inputs yield distinct outputs and every real output is obtainable.", "The squaring map on real numbers is neither injective nor surjective onto all reals; 2 and −2 agree and −1 has no preimage. Restricted to nonnegative reals it becomes bijective.", "For f(x)=2x+3, suppose f(u)=f(v). Subtract 3 and divide by 2 to get u=v. Given y, choose x=(y−3)/2 and substitute to get y.", "f^{-1}(y)=\\frac{y-3}{2}"],
  "2.6": ["Let f(x)=x+1 and g(x)=2x. Applying f then g to 3 yields 8.", "Reversing the order yields 7. A composition may be undefined if the intermediate domain does not match.", "Compute both formulas: g(f(x))=2(x+1), while f(g(x))=2x+1. If h is g after f, undo g first, then f.", "(g\\circ f)^{-1}(x)=\\frac{x}{2}-1"],
  "3.1": ["On integers, ≤ is reflexive, antisymmetric and transitive. Equality is also symmetric.", "For ≤, 2≤3 holds but 3≤2 does not. Antisymmetry does not assert that unequal elements can never be related in one direction.", "Test the relation xRy iff x−y is even. Difference with itself is zero; reversing the difference preserves evenness; adding two even differences preserves evenness. Thus it is an equivalence relation.", "(x-y)+(y-z)=x-z"],
  "3.2": ["Modulo 3, 1,4,7 and −2 belong to the same equivalence class; the other two classes are residues 0 and 2.", "Equivalence classes cannot partially overlap. A symmetric but nontransitive relation, such as distance at most one on integers, cannot produce a partition.", "Find the class of 8 modulo 5. Reduce 8 to remainder 3, then list all integers differing by a multiple of 5.", "[8]_5=\\{3+5k:k\\in\\mathbb Z\\}"],
  "3.3": ["Induction resembles dominoes: establish the first case and show that every established case implies the next.", "An induction step alone proves nothing without a true base. If the step works only for k≥2, proving P(1) alone is insufficient.", "Prove the sum of the first n even positive integers equals n(n+1). Base n=1 gives 2. Add 2(k+1) to the induction hypothesis, factor k+1, and obtain (k+1)(k+2).", "k(k+1)+2(k+1)=(k+1)(k+2)"],
  "3.4": ["3 divides 12 because 12=3×4. Both 2 and 3 divide 6.", "2 and 3 are incomparable by divisibility. On all integers, 2 divides −2 and −2 divides 2, so antisymmetry fails without the positive-integer restriction.", "Verify transitivity: write b=ar and c=bs for integers r,s. Substitute b into c to exhibit a multiple of a.", "c=bs=(ar)s=a(rs)"],
  "3.5": ["Under coordinatewise order, (1,2)≤(3,5) since both coordinate comparisons hold.", "(1,5) and (3,2) are incomparable even though each coordinate is totally ordered. Lexicographic order would compare them by the first coordinate.", "Test transitivity using (1,2)≤(3,4)≤(5,6). Each component comparison chains separately, giving (1,2)≤(5,6).", "(a\\le c\\le e,\\ b\\le d\\le f)\\Rightarrow(a,b)\\le(e,f)"],
  "3.6": ["The inequality 2ⁿ≥n holds for positive integers; powers grow faster than the linear bound.", "Multiplying an inequality by −1 reverses it. A base case at n=0 alone may not establish a step that assumes n≥1.", "Prove 2ⁿ≥n for n≥1. Base: 2≥1. If 2ᵏ≥k, double both sides and use 2k≥k+1 since k≥1.", "2^{k+1}\\ge2k\\ge k+1"],
  "4.1": ["The recursion a₀=3, aₙ₊₁=aₙ+2 generates 3,5,7,9; its explicit form is 3+2n.", "The rule aₙ₊₂=aₙ₊₁+aₙ needs two initial values. One value does not determine it.", "Prove aₙ=3+2n by substitution. It agrees at 0. Assuming the formula at k, add 2 and simplify to the predicted value at k+1.", "a_{k+1}=3+2k+2=3+2(k+1)"],
  "4.2": ["The integers can be listed 0,1,−1,2,−2, and so on. Every integer eventually appears.", "An infinite subset of a countable set remains countable, but not every infinite set is countable: the real numbers are not.", "Enumerate nonnegative integer pairs by diagonal sums: (0,0), (0,1),(1,0), (0,2),(1,1),(2,0), and so on. Each pair (a,b) appears on diagonal a+b.", "(a,b)\\mapsto \\frac{(a+b)(a+b+1)}2+a"],
  "4.3": ["With F₀=0 and F₁=1, the sequence begins 0,1,1,2,3,5,8.", "Some texts start at F₁=1, F₂=1. A formula may be wrong by one index if you change conventions.", "Sum F₀+...+F₄=0+1+1+2+3=7. Rewrite each Fₖ as Fₖ₊₂−Fₖ₊₁; intermediate terms cancel, leaving Fₙ₊₂−1.", "\\sum_{k=0}^n F_k=F_{n+2}-1"],
  "4.4": ["For a two-element set, its power set has four elements; a bijection is impossible.", "For infinite sets, cardinalities cannot be compared just by counting a finite sample. An infinite set can have the same size as a proper subset, as N and the even numbers do.", "Assume f maps A onto its power set. Form D from objects not belonging to their assigned subset. Surjectivity gives d with f(d)=D. Testing whether d belongs to D gives a contradiction.", "d\\in D\\iff d\\notin f(d)\\iff d\\notin D"],
  "4.5": ["On natural numbers, a function taking value 5 only at indices 2 and 9 has finite support {2,9}.", "An indicator equal to 1 at every even index has infinite support, despite using just one nonzero value.", "Encode a finitely supported integer-valued function as a sorted finite list of pairs. For each fixed length these tuples form a countable set; union over all lengths remains countable.", "\\operatorname{supp}(f)=\\{2,9\\}"],
  "4.6": ["A valid induction step for the sum formula adds the next term and uses the hypothesis only at k.", "The famous invalid all-horses-same-color argument uses overlapping groups, but the overlap is empty in the transition from one horse to two.", "Audit an induction proof by writing the smallest allowed k explicitly, checking every hypothesis, then checking that the resulting statement is exactly P(k+1). For a two-step recurrence verify two starting cases.", "P(0),\\ P(1),\\ (P(k)\\land P(k+1))\\Rightarrow P(k+2)"],
  "5.1": ["Integers under addition form an abelian group: identity 0, inverse of 7 is −7, and associativity and closure hold.", "Natural numbers under addition lack inverses; nonzero real numbers under multiplication form a group, but including zero breaks inverses.", "Check the integers under subtraction. Closure holds, but (5−3)−1=1 whereas 5−(3−1)=3; associativity fails, so this is not a group.", "(5-3)-1\\ne5-(3-1)"],
  "5.2": ["From five people, selecting a two-person committee gives ten choices; selecting president and vice-president gives twenty.", "Dividing by two fails for ordered selections with replacement if identical choices are allowed; repeated objects do not have two distinct orderings.", "Count a three-digit code using distinct digits from 0 to 9, with leading zeros allowed. Choose the first digit in 10 ways, then 9, then 8; multiply.", "10\\cdot9\\cdot8=720"],
  "5.3": ["The even integers are a subgroup of integers under addition: nonempty and the difference of two even integers is even.", "Nonnegative integers are closed under addition yet are not a subgroup, since 1 has no inverse in that subset.", "Test multiples of 6 inside the additive integers. Zero is included. For arbitrary 6r and 6s, their difference is a multiple of 6; the subgroup test proves the claim.", "6r-6s=6(r-s)"],
  "5.4": ["In integers modulo 6, addition and multiplication are defined by reducing residues. The residue 5 is a unit because 5×5≡1.", "The nonzero residues 2 and 3 multiply to 0 modulo 6, so this ring is not a field. Nonzero does not automatically imply invertible.", "To test whether 4 is a unit modulo 9, compute gcd(4,9)=1. Find integers s,t with 4s+9t=1; s=7, t=−3 works, so 7 is the inverse.", "4\\cdot7-9\\cdot3=1"],
  "5.5": ["The real field is ordered with its usual order. For example, 2<3 implies 2+5<3+5.", "Complex numbers cannot have an order compatible with field operations: i²=−1 would have to be nonnegative.", "Suppose i is positive or negative. In either case its square must be nonnegative. But the field identity implies −1<0, contradiction.", "0\\le i^2=-1<0"],
  "5.6": ["A four-digit PIN has 10,000 possibilities including 0000.", "A four-digit number normally excludes a leading zero; then there are 9000 possibilities. Exactly two distinct digits means both must actually appear.", "Count four-position PINs with exactly two distinct digits. Choose two of ten digits, then count binary strings of length four excluding the two constant strings.", " \\binom{10}{2}(2^4-2)=630"],
  "5.7": ["Choosing three of eight people for an unlabeled team gives 56 possible teams.", "If one member must be leader, the same three-person team has three different leader assignments. Two equal unlabeled teams must not be counted in both orders.", "From eight people choose a labeled team of three, then a different labeled team of two. After the first choice five remain, so multiply the two binomial coefficients.", "\\binom83\\binom52=560"],
  "6.1": ["Partition {a,b,c} into two nonempty unlabeled blocks: {a} and {b,c}; {b} and {a,c}; {c} and {a,b}. Hence S(3,2)=3.", "The order of blocks does not matter. S(3,4)=0 because three objects cannot fill four nonempty blocks. S(0,0)=1 counts the empty partition.", "For onto maps from three objects to two labeled values, take the three partitions and label the two blocks in 2! ways. Six maps result.", "2!S(3,2)=2\\cdot3=6"],
  "6.2": ["If 7 divides 21×5, it divides the first factor. Prime factors cannot be hidden across unrelated factors.", "Composite 6 divides 2×3, but divides neither 2 nor 3. Primality is indispensable in Euclid’s lemma.", "Show that if 5 divides x² then 5 divides x: apply Euclid’s lemma to x·x. Conversely, if x=5k, x² is a multiple of 25.", "5\\mid x^2\\Rightarrow 5\\mid x"],
  "6.3": ["For four objects split into two blocks, a distinguished object can be alone or join one of the two existing blocks.", "When k=1, the singleton case contributes zero for n>1. Do not count choosing an existing block by n−1; there are k blocks, not k members.", "Compute S(4,2) from S(3,1)=1 and S(3,2)=3. Singleton case gives 1; joining an existing block gives 2×3. Total 7.", "S(4,2)=1+2\\cdot3=7"],
  "6.4": ["In a class of 30, 18 study Java, 12 study Python and 5 study both. Exactly 25 study at least one.", "Simply adding 18+12 gives 30 because five students are counted twice. Subtracting the overlap corrects the duplication.", "Count integers 1 through 30 divisible by 2 or 3. There are 15 multiples of 2, 10 multiples of 3, and 5 multiples of 6. The union contains 20.", "15+10-5=20"],
  "6.5": ["A permutation exchanging a and b has no fixed points. With three objects, the two 3-cycles are derangements.", "There is no derangement of one object. The empty permutation is conventionally a derangement, so D₀=1.", "For four objects, the inclusion–exclusion sum counts all 24 permutations, subtracts those fixing a specified point, then corrects overlapping fixed-point events.", "D_4=24-24+12-4+1=9"],
  "6.6": ["Binary 1011 represents 8+0+2+1=11. Decimal 1011 represents a different value.", "Digit 2 is illegal in base 2. Leading zeros change string length but not numerical value.", "Convert decimal 13 to binary: divide by 2 to obtain quotients 6,3,1,0 and remainders 1,0,1,1. Read the remainders in reverse.", "13_{10}=1101_2"],
  "7.1": ["The complex number 3+4i has real part 3, imaginary part 4, conjugate 3−4i and modulus 5.", "The modulus is nonnegative, not a complex number in general. Zero has no multiplicative inverse and no uniquely defined argument.", "Divide 1 by 3+4i. Multiply numerator and denominator by the conjugate, then simplify the denominator to 25.", " \\frac1{3+4i}=\\frac{3-4i}{25}"],
  "7.2": ["In the plane, vectors (t,2t) form a subspace: adding or scaling them stays on the line through the origin.", "The line (t,2t+1) is not a subspace: it excludes the origin. A union of two distinct lines through the origin is generally not a subspace.", "Check U defined by x+y=0. The zero vector qualifies. For two vectors satisfying the equation, any linear combination also satisfies it by distributing the scalars.", " \\alpha(x_1+y_1)+\\beta(x_2+y_2)=0"],
  "7.3": ["The equation z²=−1 has two distinct solutions i and −i.", "For z²=0 there is only one distinct root, zero. The nonzero-root polar formula cannot assign a meaningful argument to zero.", "Solve z³=8 by writing 8 with modulus 8 and argument 0. Each root has modulus 2; use angles 0, 2π/3 and 4π/3.", "z_k=2e^{2\\pi i k/3},\\quad k=0,1,2"],
  "7.4": ["The vectors (1,0) and (0,1) span the entire plane; one vector (1,2) spans only a line.", "A span contains zero even when its generating list contains no zero vector. It contains every linear combination, not merely the listed vectors.", "Determine whether (5,7) is in the span of (1,1),(2,3). Set a+2b=5 and a+3b=7; subtract to obtain b=2, then a=1.", "(5,7)=1(1,1)+2(2,3)"],
  "7.5": ["Vectors (1,0) and (0,1) are independent; a zero combination forces both coefficients to vanish.", "A list containing zero is dependent. So are proportional vectors such as (1,2) and (2,4), even though neither is zero.", "For columns (1,2),(3,4), solve a+3b=0 and 2a+4b=0. Eliminate a: −2b=0, then a=0, proving independence.", "a=b=0\\Rightarrow\\text{independent}"],
  "7.6": ["The standard basis of the plane has two vectors; every point (a,b) has exactly one coordinate pair.", "A spanning set may be dependent; an independent set may fail to span the space. The zero space has the empty basis and dimension zero.", "Extract a basis from (1,0),(2,0),(0,1). The second vector is twice the first, so discard it. The remaining two independent vectors span the plane.", "B=\\{(1,0),(0,1)\\},\\quad\\dim V=2"],
  "8.1": ["For polynomial p=2−x+3x², its standard coordinate vector is (2,−1,3).", "The same polynomial has different coordinates in a different basis. A list of three polynomials is not necessarily a basis if one is dependent on the others.", "Use B=(1,1+x,x²). Write p as a(1)+b(1+x)+c(x²), then compare coefficients: a+b=2, b=−1, c=3, so a=3.", "[p]_B=\\begin{pmatrix}3\\\\-1\\\\3\\end{pmatrix}"],
  "8.2": ["For f(x,y)=(x,0), the kernel is the y-axis, and the image is the x-axis. Both are one-dimensional.", "An image need not equal the codomain. A nontrivial kernel prevents injectivity even when the map is onto its codomain.", "For h(x,y,z)=(x, y), solve h(x,y,z)=0: x=y=0 and z is arbitrary. A kernel basis is (0,0,1). The image contains both standard coordinate vectors, so its dimension is two. The domain dimension is three.", "\\dim\\ker h+\\dim\\operatorname{im} h=1+2=3"],
  "8.3": ["The x-axis and y-axis intersect only at zero, and every plane vector uniquely splits into its horizontal and vertical parts.", "The union of the axes is not a subspace: (1,0)+(0,1) does not lie in the union. Two identical nonzero subspaces are not a direct sum.", "Check whether the x-axis and the line y=x form a direct sum. Equality (a,0)=(b,b) yields b=0 then a=0. Every vector (x,y) splits as (x−y,0)+(y,y).", "\\mathbb R^2=U\\oplus W"],
  "8.4": ["The map f(x,y)=(2x+y,−y) is linear because each output is a homogeneous linear combination.", "The map f(x)=x+1 fails linearity since f(0)=1. The map f(x)=x² fixes zero but still fails additivity.", "Test f(x,y)=(x+y,2x). Compute f of αu+βv coordinatewise and distribute; each coordinate equals the corresponding coordinate of αf(u)+βf(v).", "f(\\alpha u+\\beta v)=\\alpha f(u)+\\beta f(v)"],
  "8.5": ["The two-dimensional space of polynomials a+bx is isomorphic to the coordinate plane via coefficient extraction.", "The plane and three-dimensional real space are not linearly isomorphic, despite both having infinitely many elements. Equal cardinality does not imply equal dimension.", "Construct the map from polynomials of degree at most one to R² by f(a+bx)=(a,b). It preserves operations and has explicit inverse sending (a,b) to a+bx.", "f^{-1}(a,b)=a+bx"],
  "8.6": ["For f(x,y)=(x+2y,3x−y), applying f to e₁ gives (1,3) and to e₂ gives (2,−1).", "The images are columns, not rows. Using a different codomain basis requires expressing each image in that basis first.", "Build the standard matrix from the two images. Multiply it by (2,1) to obtain (4,5), which agrees with direct evaluation of f.", "\\begin{pmatrix}1&2\\\\3&-1\\end{pmatrix}\\begin{pmatrix}2\\\\1\\end{pmatrix}=\\begin{pmatrix}4\\\\5\\end{pmatrix}"],
  "8.7": ["A 2×3 matrix maps three coordinates to two coordinates; the first result is the dot product with its first row.", "A 2×3 matrix cannot multiply a 2-entry column vector on its right. The inner dimensions must agree.", "Multiply rows (1,2,3),(0,1,−1) by column (2,1,4). The first output is 2+2+12=16, the second is 1−4=−3.", "\\begin{pmatrix}1&2&3\\\\0&1&-1\\end{pmatrix}\\begin{pmatrix}2\\\\1\\\\4\\end{pmatrix}=\\begin{pmatrix}16\\\\-3\\end{pmatrix}"],
  "8.8": ["Matrices of matching shape can be added entrywise. Multiplication combines rows and columns.", "Even square matrices may fail to commute. A matrix product can also be defined in one order but not in the other for rectangular matrices.", "Take A with only its top-right entry equal to 1, and B with only bottom-left equal to 1. AB places 1 at top-left; BA places 1 at bottom-right.", "\\begin{pmatrix}1&0\\\\0&0\\end{pmatrix}\\ne\\begin{pmatrix}0&0\\\\0&1\\end{pmatrix}"],
  "9.1": ["For the identity map, choosing different bases can produce a nonidentity representation matrix: coordinates change even though vectors do not.", "Domain and codomain basis matrices may have different sizes for rectangular maps. Do not use the same basis on both sides unless specified.", "Let f be the identity on the plane, B=(e₁,e₁+e₂) and C standard. The images of B in C are (1,0) and (1,1); arrange these as columns.", "M_{C\\leftarrow B}=\\begin{pmatrix}1&1\\\\0&1\\end{pmatrix}"],
  "9.2": ["Let f double a real number and g add a second coordinate by mapping t to (t,3t). Their composition sends t to (2t,6t).", "Matrix product order follows composition: g after f corresponds to GF, not FG. Different sizes may make FG undefined.", "Use F=(2) and G with column (1,3). Multiply G by F to obtain the column (2,6); check that direct application gives the same output.", "GF=\\begin{pmatrix}2\\\\6\\end{pmatrix}"],
  "9.3": ["For an operator that doubles both coordinates, every basis yields the same matrix 2I.", "A matrix need not retain its entries under a basis change. But changing the basis cannot change the underlying linear operator.", "Take A=diag(2,3) and B=(e₁,e₁+e₂). P has columns (1,0),(1,1). Multiply AP, then premultiply its inverse P⁻¹ to obtain the new representation.", "P^{-1}AP=\\begin{pmatrix}2&-1\\\\0&3\\end{pmatrix}"],
  "9.4": ["For B=((1,0),(1,1)), the coordinates (2,3) produce the ordinary vector (5,3).", "If the proposed basis vectors are dependent, P is singular and not all vectors have unique coordinates.", "Given ordinary vector (5,3), write x+y=5 and y=3. Solve y=3, x=2. This is equivalent to multiplying by the inverse basis matrix.", "\\begin{pmatrix}1&-1\\\\0&1\\end{pmatrix}\\begin{pmatrix}5\\\\3\\end{pmatrix}=\\begin{pmatrix}2\\\\3\\end{pmatrix}"],
  "9.5": ["Embedding f(t)=(t,0) has a left inverse g(x,y)=x, since g(f(t))=t.", "But f is not onto the plane and g is not injective. In unequal dimensions a one-sided inverse need not be two-sided.", "To prove f injective from g∘f=id, start from f(u)=f(v). Apply g to both sides and use the identity relation to conclude u=v.", "g(f(u))=g(f(v))\\Rightarrow u=v"],
  "9.6": ["The identity map remains invertible when represented in any ordered bases, although its coordinate matrix may not be I.", "Changing coordinates cannot turn a singular map into an invertible one. A matrix with determinant zero stays singular under invertible changes.", "If M'=QMP with P,Q invertible, invertibility of M implies M' has inverse P⁻¹M⁻¹Q⁻¹. Conversely solve M=Q⁻¹M'P⁻¹ to show the reverse direction.", "(QMP)^{-1}=P^{-1}M^{-1}Q^{-1}"],
  "10.1": ["The map f(x,y)=(x,0) has kernel the y-axis and image the x-axis; each has dimension one.", "Kernel and image live in different spaces in general. A zero map has the entire domain as kernel and only zero as image.", "For A with rows (1,2),(2,4), solve x+2y=0; kernel basis is (−2,1). Original first column (1,2) is an image basis. Domain dimension is 2.", "1+1=2=\\dim\\ker A+\\dim\\operatorname{im}A"],
  "10.2": ["The scalar operator A=3I keeps the same representation after any basis change.", "Conjugation P⁻¹AP is not entrywise multiplication, and reversing P and P⁻¹ generally gives the wrong basis coordinates.", "With A swapping the two coordinates and B=(e₂,e₁), P swaps coordinates too and P⁻¹=P. Compute P⁻¹AP=P because P³=P.", "P^{-1}AP=\\begin{pmatrix}0&1\\\\1&0\\end{pmatrix}"],
  "10.3": ["A 3×4 matrix with two pivots has rank 2 and nullity 2. Its image is a two-dimensional subspace of R³.", "Counting all nonzero entries or nonzero original rows is not the rank test. Dependent rows may collapse under elimination.", "For matrix rows (1,2,3),(2,4,6), subtract twice the first row from the second. There is one pivot and two free variables. Hence rank 1, nullity 2.", "\\operatorname{rank}A=1,\\quad\\operatorname{nullity}A=3-1=2"],
  "10.4": ["For diagonal matrices A and B, AB=BA, so the scalar square identity also holds for these matrices.", "Take A as the top-right unit matrix and B as the bottom-left unit matrix. A²=B²=0, but AB and BA differ, so 2AB is not the cross-term.", "Expand (A+B)(A+B) by distribution without rearranging factors. For the two unit matrices, AB+BA=I, so the square is I rather than 2AB.", "(A+B)^2=A^2+AB+BA+B^2"],
  "10.5": ["A map from R² to R³ has a 3×2 matrix; a map from R³ to R has a 1×3 matrix.", "The same number of matrix entries does not guarantee compatible shapes. A 3×2 and a 1×3 matrix cannot be multiplied in that order.", "Let f(x,y)=(x,y,x+y) and g(a,b,c)=a+c. Their composite gives x+(x+y)=2x+y. Multiplying the row (1,0,1) by F produces (2,1).", "GF=\\begin{pmatrix}2&1\\end{pmatrix}"],
  "10.6": ["The homogeneous equation x+y+z=0 has infinitely many solutions because two variables may be chosen freely.", "A homogeneous system always has at least zero, but it need not have nonzero solutions. An invertible square matrix has only the zero solution.", "Let y=s and z=t; then x=−s−t. Split the solution into two parameter directions. These directions form a basis, since their y and z coordinates are independent.", "(x,y,z)=s(-1,1,0)+t(-1,0,1)"],
};
const Map<String,String> actualExercises = {
  "1.1": "Seien A, B und C Aussagen. Zeigen Sie mithilfe von Wahrheitstafeln die Gleichwertigkeit: (1) ¬(¬A) und A; (2) ¬(A ∧ B) und (¬A) ∨ (¬B); (3) (A ⇒ (B ∧ C)) ∧ (C ⇒ (A ∧ B)) und (A ⇔ C) ∧ (A ⇒ B).",
  "1.2": "Es seien R: Es regnet, und W: Die Straße ist nass. (1) Formulieren Sie „Wenn es regnet, ist die Straße nass“. (2) Formulieren Sie „Wenn die Straße nass ist, regnet es“. (3) Sind beide gleichwertig? Begründen Sie mit einer Wahrheitstafel. (4) Aus R ⇒ W und ¬W: Was folgt über den Regen? Begründen Sie; welche Beweisart verwenden Sie?",
  "1.3": "Beweisen oder widerlegen Sie: (1) Für jedes n ∈ ℕ ist n²+3n+5 ungerade. (2) Für jedes n ∈ ℕ ist 2n+3 eine Primzahl.",
  "1.4": "Vier Karten zeigen A, G, 7, 4. Jede Karte trägt einen Buchstaben auf einer und eine Zahl auf der anderen Seite. Regel: Wenn auf einer Karte ein Vokal steht, steht auf der anderen Seite eine gerade Zahl. Welche Karten müssen umgedreht werden, um die Regel zu überprüfen? Begründen Sie.",
  "1.5": "p(a,b) bedeutet „Deckel a passt auf Topf b“. Formulieren und negieren Sie: (1) Auf jeden Topf passt ein Deckel. (2) Kein Deckel passt auf alle Töpfe. (3) Es gibt einen Deckel, der nicht auf alle Töpfe passt. (4) Es gibt einen Deckel, der auf alle Töpfe passt.",
  "1.6": "Welche Aussagen sind Tautologien? Beweisen Sie oder geben Sie Gegenbeispiele an: (1) (A ⇒ (B ⇒ C)) ⇒ ((A ⇒ B) ⇒ (A ⇒ C)); (2) (¬A ⇒ ¬B) ⇒ (B ⇒ A); (3) (C ⇒ A) ⇒ ((C ⇒ B) ⇒ (C ⇒ (A ∨ B))); (4) (A ⇒ C) ⇒ ((B ⇒ C) ⇒ ((A ∨ B) ⇒ C)).",
  "2.1": "Für A, B, C ⊆ M zeigen Sie: (1) (A ∪ B)ᶜ = Aᶜ ∩ Bᶜ; (2) (A ∩ B)ᶜ = Aᶜ ∪ Bᶜ; (3) (A ∩ B) ∪ C = (A ∪ C) ∩ (B ∪ C); (4) Aus A ∪ B = A ∪ C und A ∩ B = A ∩ C folgt B = C.",
  "2.2": "Negieren Sie ohne ¬, ≠ oder ∉: (1) ∀x ∈ ℝ: x² ≥ 0. (2) ∃x ∈ ℤ: x² = 2. (3) ∃x ∈ ℝ: ∀y ∈ ℝ: x > 0 ⇒ y ≤ 1. (4) ∀x ∈ ℝ: ∃y ∈ ℤ: x+y = 0.",
  "2.3": "Formulieren Sie ausschließlich mit Mengenoperationen und Mengenrelationen, ohne Quantoren oder logische Verknüpfungen, und begründen Sie: (1) ∃x: x∈A ∧ x∈B. (2) ∀x: x∈A ⇒ x∉B. (3) ∃x: x∈A ∧ x∉B. (4) ∀x: (x∈A ∧ x∈B) ⇒ x∈C.",
  "2.4": "P(A)={X : X⊆A}. Beweisen Sie wahre Aussagen, geben Sie Gegenbeispiele für falsche: (1) P(A∩B)=P(A)∩P(B); (2) P(A)∪P(B)=P(A∪B); (3) P(A)⊆P(B) ⇒ A⊆B; (4) P(A∖B)=P(A)∖P(B).",
  "2.5": "(1) Definieren Sie Injektivität, Surjektivität und Bijektivität mit Quantoren. (2) Untersuchen Sie f:ℝ→ℝ, f(x)=2x+1; g:ℝ→ℝ, g(x)=x²; h:ℤ→ℤ, h(n)=2n; k:ℝ→ℝ, k(x)=x³. (3) Geben Sie für jede nicht injektive Funktion zwei verschiedene Eingaben mit gleichem Bild an. (4) Geben Sie für jede nicht surjektive Funktion einen nicht erreichten Zielwert an.",
  "2.6": "Für f:A→B und g:B→C: (1) Beweisen Sie, dass g∘f injektiv ist, wenn f und g injektiv sind. (2) Analog für Surjektivität. (3) Aus g∘f injektiv folgt f injektiv: beweisen oder widerlegen. (4) Aus g∘f surjektiv folgt f surjektiv: beweisen oder widerlegen.",
  "3.1": "M={1,2,3,4}. R₁={(1,1),(2,2),(3,3),(4,4),(1,2),(2,1)}; R₂={(1,2),(2,3),(1,3)}; R₃={(1,2),(2,1),(3,4)}; R₄=∅. Untersuchen Sie jede Relation auf Reflexivität, Symmetrie und Transitivität. Begründen Sie.",
  "3.2": "Auf ℤ gilt aRb genau dann, wenn 3 die Differenz a−b teilt. (1) Beweisen Sie, dass R eine Äquivalenzrelation ist. (2) Beschreiben Sie [0]. (3) Wie viele verschiedene Äquivalenzklassen gibt es? Geben Sie diese an.",
  "3.3": "Beweisen Sie mit vollständiger Induktion für alle n∈ℕ: (1) 1+2+…+n=n(n+1)/2. (2) 1+3+5+…+(2n−1)=n².",
  "3.4": "Auf ℕ={1,2,3,…} sei aRb genau dann, wenn a die Zahl b teilt. (1) Zeigen Sie Reflexivität und Transitivität. (2) Ist R symmetrisch? (3) Ist R antisymmetrisch? (4) Ist R eine Äquivalenz- oder Ordnungsrelation? Begründen Sie.",
  "3.5": "(1) Zeigen Sie, dass xRy genau dann, wenn x≤y auf ℝ eine Ordnungsrelation definiert. (2) Zeigen Sie dasselbe für die Relation (x₁,y₁)S(x₂,y₂) genau dann, wenn x₁≤x₂ und y₁≤y₂. (3) Sind je zwei Elemente von ℝ² bezüglich S vergleichbar? Geben Sie ein geeignetes Beispiel.",
  "3.6": "Beweisen Sie durch vollständige Induktion für n∈ℕ: 2ⁿ ≥ n+1. Versuchen Sie anschließend die stärkere Aussage 2ⁿ ≥ 2n. Formulieren Sie für beide den Induktionsanfang, die Induktionsvoraussetzung und den Induktionsschritt.",
  "4.1": "a₀=1, aₙ₊₁=3aₙ. (1) Vermuten und beweisen Sie eine explizite Formel durch Induktion. (2) Betrachten Sie b₀=1, bₙ₊₁=3bₙ+2. Wie verändert sich die explizite Formel? (3) Wie hängt die Formel vom Anfangswert b₀ ab? Betrachten Sie einen anderen Anfangswert.",
  "4.2": "Zeigen Sie mithilfe einer Bijektion oder des Cantor-Bernstein-Schröder-Satzes, dass 2ℕ={2,4,6,…}, ℤ und ℚ abzählbar sind. Für abzählbar unendliche Mengen X,Y entscheiden Sie, ob X×{1,2,3}, X∪Y und P(X) abzählbar unendlich sind. Begründen Sie.",
  "4.3": "F₀=0, F₁=1, Fₙ₊₂=Fₙ₊₁+Fₙ. (1) Berechnen Sie die ersten sechs Folgenglieder. (2) Mit φ=(1+√5)/2 und ψ=(1−√5)/2 zeigen Sie durch Induktion Fₙ=(φⁿ−ψⁿ)/√5 für n∈ℕ₀. (3) Warum sind φ und ψ hilfreich? Welche Gleichung erfüllen sie?",
  "4.4": "Für Mengen A,B: (1) Zeigen Sie, dass die Mächtigkeitsungleichung von A und B auf ihre Potenzmengen übertragen wird: card(A)≤card(B) ⇒ card(P(A))≤card(P(B)). (2) Zeigen Sie mit Cantors Diagonalverfahren card(A)<card(P(A)). (3) Folgern Sie, dass es keine größte Mächtigkeit gibt.",
  "4.5": "Sei M die Menge aller f:ℕ→{0,1}, bei denen f(n)=0 für fast alle n (nur endlich viele Ausnahmen). (1) Beschreiben Sie M mithilfe endlicher Teilmengen von ℕ. (2) Zeigen Sie, dass M abzählbar unendlich ist. (3) Ist die Menge aller Abbildungen ℕ→{0,1} ebenfalls abzählbar?",
  "4.6": "Bonus: „Alle Pferde haben dieselbe Farbe.“ Induktionsanfang n=1. Für n+1 Pferde lässt man zunächst ein Pferd weg, sodass die übrigen n nach Hypothese Farbe F₁ haben; dann lässt man ein anderes weg, sodass die verbleibenden n Farbe F₂ haben. Die gemeinsame Menge aus n−1 Pferden soll F₁=F₂ implizieren. Wo genau liegt der Fehler?",
  "5.1": "Untersuchen Sie, ob Gruppen vorliegen: (1) (ℕ,+); (2) (ℚ∖{0},·); (3) (ℤ∖{0},·); (4) (ℝ,max); (5) (ℕ,max); (6) (P(A),∩), A endlich. Begründen Sie anhand der Gruppenaxiome und geben Sie jedes vorhandene neutrale Element an.",
  "5.2": "28 Studierende: (1) Zeigen Sie, dass mindestens zwei im selben Monat Geburtstag haben. (2) Wie viele Studierende garantieren mindestens drei im selben Monat? (3) Mindestens zwei am selben Wochentag? Eisdiele mit 12 Sorten, drei Kugeln ohne Reihenfolge: (4) Anzahl aller Möglichkeiten? (5) Drei verschiedene Sorten? (6) Höchstens zwei Kugeln derselben Sorte? Begründen Sie.",
  "5.3": "Prüfen Sie auf Untergruppen: (1) 2ℤ⊆ℤ additiv; (2) ℕ⊆ℤ additiv; (3) ℚ∖{0}⊆ℝ∖{0} multiplikativ; (4) {z∈ℂ: ",
  "5.4": "Welche Strukturen sind Ringe bzw. Körper: (1) (ℤ,+,·); (2) (ℚ,+,·); (3) (2ℤ,+,·); (4) (ℕ₀,max,+); (5) (P(A),∪,∩), A endlich. Begründen Sie. Für jeden Ring: additives neutrales Element, multiplikatives neutrales Element (falls vorhanden) und additive Inverse bestimmen.",
  "5.5": "Sei K ein geordneter Körper. Zeigen Sie: (1) 1>0; (2) a²≥0 für alle a∈K; (3) aus a>0 und b>0 folgt ab>0.",
  "5.6": "Eine sechsstellige PIN besteht aus 0,1,…,9. (1) Wie viele PINs gibt es? (2) Wie viele enthalten ausschließlich verschiedene Ziffern? (3) Wie viele enthalten genau zwei verschiedene Ziffern?",
  "5.7": "15 Personen: (1) Wie viele Möglichkeiten, ein Viererteam auszuwählen? (2) Ein Vierer- und ein Dreierteam, übrige ohne Team? (3) Drei nicht nummerierte Fünferteams aus allen 15 Personen?",
  "6.1": "S(n,k) zählt Partitionen in genau k nichtleere, paarweise disjunkte Teilmengen. Gegeben ist S(n,k)=1/k! · Σ (j=0 bis k) (−1)ᵏ⁻ʲ C(k,j) jⁿ. Für fünf verschiedene Bälle und drei identische Kisten: (1) Wie viele Verteilungen ohne leere Kisten? (2) Wie viele, wenn Kisten leer bleiben dürfen? Berechnen und begründen Sie mithilfe der Stirling-Zahlen zweiter Art.",
  "6.2": "p,a,b,c,k,l∈ℤ, p prim, p teilt a und c, aber nicht b. Entscheiden Sie wahr, falsch oder bedingt wahr (Bedingungen angeben): (1) p teilt b+c; (2) kbc; (3) a+bc; (4) ka+lc; (5) ka+lb; (6) kb+lb.",
  "6.3": "Beweisen Sie die Rekursionsformel für Stirling-Zahlen zweiter Art: S(n,k)=S(n−1,k−1)+kS(n−1,k).",
  "6.4": "100 Studierende, alle belegen mindestens eines der drei Fächer: 80 Mathematik, 10 Chemie, 30 Physik; 5 Mathematik und Chemie, 10 Mathematik und Physik, 2 alle drei. Wie viele belegen Chemie und Physik? Verwenden Sie Inklusion–Exklusion.",
  "6.5": "m Studierende sitzen auf n verschiedenen Plätzen, n≥m. Nach der Pause setzen sich alle erneut, niemand auf demselben Platz wie zuvor. Wie viele verschiedene Sitzordnungen sind möglich? Geben Sie eine Formel mithilfe von Inklusion–Exklusion an.",
  "6.6": "Stellen Sie 42 im (1) Binärsystem (Basis 2), (2) Ternärsystem (Basis 3), (3) Fünfersystem (Basis 5) dar. Geben Sie den Rechenweg an.",
  "7.1": "z=1+i. (1) Berechnen Sie konjugiertes z, Betrag, z⁻¹ und z⁴; soweit möglich in Form a+ib. (2) Polarkoordinaten und geometrische Wirkung der Multiplikation mit z auf eine von Null verschiedene komplexe Zahl. (3) Lösen Sie w²−2w+2=0 in ℂ und zerlegen Sie das Polynom in Linearfaktoren.",
  "7.2": "U={(x,y,z)∈ℝ³ : x−2y+z=0}; V={(x,y,z)∈ℝ³ : x+y=0, z=0}; W={(x,y,z)∈ℝ³ : x+y+z=1}. (1) Welche sind Unterräume? Begründen Sie. (2) Bestimmen Sie für die Unterräume Basis und Dimension.",
  "7.3": "(1) Lösen Sie z²+4=0 in ℂ. (2) Lösen Sie z²−2z+5=0 und zerlegen Sie in Linearfaktoren. (3) Bestimmen Sie alle Lösungen von z³=8i in Polarkoordinaten. (4) Geben Sie diese in Form a+ib an.",
  "7.4": "v₁=(1,1,0), v₂=(0,1,1), v₃=(1,2,1). (1) Linear unabhängig? (2) Basis und Dimension ihres Spanns. (3) Liegt (2,3,1) im Spann? Falls ja, als Linearkombination darstellen. (4) Ergänzen Sie Ihre Basis zu einer Basis von ℝ³.",
  "7.5": "Untersuchen Sie auf lineare Unabhängigkeit anhand der Definition: (1) (1,0),(2,1); (2) (1,2,3),(2,4,6); (3) (1,0,1),(0,1,1),(1,1,2); (4) (1,0,0),(0,1,0),(0,0,1).",
  "7.6": "Entscheiden Sie wahr oder falsch (Beweis oder Gegenbeispiel): (1) v₁,v₂,v₃ unabhängig ⇒ v₁,v₂ unabhängig. (2) v₁,v₂ unabhängig ⇒ v₁,v₂,v₁+v₂ unabhängig. (3) v₁,v₂,v₃ spannen V auf ⇒ sie bilden eine Basis. (4) Jeder Vektorraum besitzt eine Basis. (5) Jede Basis eines endlich-dimensionalen Raums hat gleich viele Elemente. (6) Sind v₁,v₂ abhängig, ist einer ein Vielfaches des anderen.",
  "8.1": "P₂: Polynome höchstens zweiten Grades einschließlich Nullpolynom. p₁=1+x, p₂=x+x², p₃=1+x². (1) Zeigen Sie, dass sie eine Basis bilden. (2) Koordinaten von p=2+3x+4x² bezüglich dieser Basis. (3) Bestimmen Sie eine weitere Basis ohne p₁,p₂,p₃ zu verwenden; bestimmen Sie Koordinaten aller vier Polynome darin.",
  "8.2": "f:ℝ³→ℝ², f(x,y,z)=(x+y,y+z). (1) Linearität zeigen. (2) Injektiv oder surjektiv? Begründen. (3) Basis und Dimension von Kern und Bild ermitteln und dim(ker f)+dim(im f)=dim ℝ³ überprüfen.",
  "8.3": "u₁=(1,0,1,0), u₂=(0,1,1,0); W₁={(x,y,0,0): x,y∈ℝ}, W₂={(0,y,z,0): y,z∈ℝ}. (1) Ergänzen Sie {u₁,u₂} zu einer Basis von ℝ⁴. (2) Basis und Dimension von W₁∩W₂ und W₁+W₂. (3) Dimensionsformel überprüfen. (4) Ist die Summe direkt? Begründen.",
  "8.4": "f,g:ℝ²→ℝ² mit f(x,y)=(2x,2y), g(x,y)=(x+1,y). (1) f(1,2), g(1,2) berechnen. (2) Zeigen, dass f linear ist. (3) Ist g linear? Begründen Sie mithilfe des Nullvektors.",
  "8.5": "u₁=(1,1), u₂=(1,−1) bilden eine Basis. h ist linear mit h(u₁)=(1,0), h(u₂)=(0,1). (1) (x,y) als Linearkombination darstellen. (2) Formel für h(x,y). (3) Isomorphismus zeigen und h⁻¹ bestimmen. (4) Bild der Standardbasis unter h bestimmen; warum ebenfalls Basis?",
  "8.6": "f:ℝ²→ℝ³, f(x,y)=(x+y,x,y); g:ℝ³→ℝ², g(a,b,c)=(a+b,b+c). (1) Standardmatrizen F,G bestimmen. (2) GF berechnen, Matrixdimensionen angeben. (3) g∘f direkt bestimmen und mit GF vergleichen. (4) FG berechnen; welche Verkettung wird dargestellt?",
  "8.7": "A hat Zeilen (1,2,−1) und (0,3,1); v=(2,−1,3) als Spaltenvektor. (1) Av berechnen. (2) Ae₁ und Ae₂ bestimmen; was fällt auf?",
  "8.8": "A hat Zeilen (1,2),(0,1); B hat Zeilen (2,0),(1,1). (1) A+B und 2A berechnen. (2) AB und BA berechnen. (3) Vergleichen; was zeigt das über Kommutativität der Matrizenmultiplikation?",
  "9.1": "f:ℝ²→ℝ³, f(x,y)=(x+2y,2x−y,x+y); B=((1,1),(1,−1)); C=((1,0,1),(0,1,1),(1,1,0)). (1) Bilder der Basisvektoren aus B berechnen. (2) Darstellungsmatrix bezüglich B und C bestimmen. (3) Mithilfe dieser Matrix Koordinaten von f(u) in C berechnen, u=(3,1).",
  "9.2": "A hat Zeilen (1,2),(0,1); B hat Zeilen (2,0),(1,1). (1) AB und BA berechnen. (2) f_A(x)=Ax, f_B(x)=Bx. Welche Standarddarstellungsmatrix hat f_A∘f_B?",
  "9.3": "f:ℝ²→ℝ², f(x,y)=(x+2y,2x+y), B=((1,1),(1,−1)). (1) Bilder beider Basisvektoren bestimmen. (2) Daraus Darstellungsmatrix M bezüglich B als Ausgangs- und Zielbasis bestimmen.",
  "9.4": "E Standardbasis und B=((1,1),(1,−1)). (1) Basiswechselmatrix von B-Koordinaten zu E bestimmen. (2) Inverse Basiswechselmatrix bestimmen. (3) Koordinaten des Vektors (5,1) bezüglich B bestimmen.",
  "9.5": "U,V Vektorräume, f:U→V und g:V→U linear, g∘f=id_U. Zeigen Sie, dass f injektiv und g surjektiv ist.",
  "9.6": "f:U→V linear, U und V endlich-dimensional. B,B′ Basen von U, C,C′ Basen von V. A und A′ seien die jeweiligen Darstellungsmatrizen. Zeigen Sie, dass A genau dann invertierbar ist, wenn A′ invertierbar ist.",
  "10.1": "f:ℝ³→ℝ², f(x,y,z)=(x−y+z,2x+y−z). (1) Darstellungsmatrix bezüglich Standardbasen. (2) Basis von ker(f) bestimmen. (3) Basis von im(f) bestimmen und Dimensionsformel dim(ker f)+dim(im f)=dim ℝ³ überprüfen.",
  "10.2": "f:ℝ²→ℝ² mit Standardmatrix A, Zeilen (2,1),(1,2); B=((1,1),(1,−1)). (1) Darstellungsmatrix bezüglich B als Ausgangs- und Zielbasis bestimmen. (2) Ergebnis mit der Basiswechselformel überprüfen.",
  "10.3": "f:ℝ²→ℝ², f(x,y)=(2x−y,4x−2y). (1) Kern und Bild bestimmen. (2) Dimensionsformel überprüfen.",
  "10.4": "A hat Zeilen (1,1),(0,2); B hat Zeilen (2,0),(1,1). (1) (A+B)² und A²+2AB+B² berechnen. (2) Sind beide Ergebnisse gleich? Warum (nicht)? Begründen Sie.",
  "10.5": "f:ℝ²→ℝ³, f(x,y)=(x+y,2x−y,x); g:ℝ³→ℝ², g(x,y,z)=(x+z,y−z). (1) Standarddarstellungsmatrizen von f,g bestimmen. (2) Darstellungsmatrix von g∘f mittels Matrizenmultiplikation bestimmen.",
  "10.6": "Homogenes Gleichungssystem: x+2y−z=0; 2x+y+z=0; 3x+3y=0. (1) Lösungsmenge bestimmen. (2) Basis und Dimension des Lösungsraums bestimmen.",
};
const Map<String,List<String>> extraTheory = {
  "4.2": ["The Cantor–Bernstein–Schröder theorem states that injections in both directions imply a bijection. A rational number is a quotient of two integers with nonzero denominator.", "List nonnegative rational numbers by increasing numerator plus positive denominator, then include their negatives and discard repeated representations. Every rational number appears at a finite stage."],
  "4.3": ["The characteristic equation of the Fibonacci recurrence is t²=t+1. Its two distinct real roots are φ and ψ. An expression built from powers of either root satisfies the same recurrence.", "To prove an explicit two-term recurrence formula, check both initial values. For the step, use the characteristic equation to replace each power tᵏ⁺² by tᵏ⁺¹+tᵏ."],
  "4.4": ["Cardinal inequality means an injection exists from one set to the other. Strict inequality means there is an injection in one direction but no bijection.", "Given an injection f:A→B, send each subset X of A to its image f(X) in B. Injectivity of f means distinct subsets have distinct images."],
  "5.2": ["The pigeonhole principle: if N objects occupy k boxes, some box contains at least ceil(N/k) objects. A multiset allows repeated choices without regard to order.", "To guarantee at least r in one of k categories, use k(r−1)+1 objects. For unordered selections of m objects from n types with repetition, stars and bars counts C(n+m−1,m). To enforce a restriction, subtract the excluded selections."],
  "6.1": ["For unlabeled boxes allowed to remain empty, the occupied blocks are a partition into at most the number of boxes. Empty boxes are indistinguishable.", "Use the given explicit Stirling formula or recurrence to calculate S(n,k). Sum S(n,j) over the possible positive numbers j of occupied boxes when empties are allowed."],
  "6.2": ["If p divides a and c, their residues modulo p are zero; if p does not divide b, its residue is nonzero.", "Reduce each expression modulo p. A product of factors is divisible by a prime p exactly when at least one factor is divisible by p; a sum must be analyzed by its residues."],
  "6.5": ["A seating arrangement is an injection from m distinct people to n distinct seats. A fixed person has returned to their original seat.", "For any selected j people forced to their original seats, assign the remaining m−j people injectively to the remaining n−j seats. There are (n−j)!/(n−m)! such arrangements. Inclusion–exclusion alternates the signs for choices of j fixed people."],
  "7.1": ["A linear factor is a polynomial of the form z−r where r is a root. Over the complex numbers, a quadratic with roots r₁,r₂ factors as its leading coefficient times (z−r₁)(z−r₂).", "For a quadratic, use the discriminant and complex square roots. For powers of a complex number, use polar form: raise its modulus to the power and multiply its argument by that power."],
  "7.4": ["An independent list can be extended to a basis of a finite-dimensional vector space.", "To extend a basis of a subspace, append standard basis vectors one at a time, retaining a vector only when it increases the span until the ambient dimension is reached."],
  "8.3": ["The dimension formula for two subspaces counts their common directions only once: dim(U+W)=dim(U)+dim(W)−dim(U∩W).", "Find the intersection by imposing both defining conditions. Find the sum by combining bases and keeping independent columns."],
  "8.6": ["Matrix composition follows the order of application: g∘f is represented by GF; if FG also exists, it represents f∘g with a different domain in general.", "Write the images of every standard input vector as columns. Check inner matrix dimensions before multiplying, and verify against direct composition."],
  "9.1": ["An ordered basis fixes the order of coordinate coefficients. A representation matrix acts on the coordinate vector of the input in the specified input basis, not necessarily its standard coordinates.", "First express the ordinary input in the domain basis by solving P_B c=u. Multiply the representation matrix by c to obtain output coordinates in the codomain basis."],
  "9.6": ["A representation matrix for a map between unequal finite dimensions is rectangular and cannot be invertible in the two-sided sense. Changing either basis does not change dimensions.", "Basis-change matrices are always square and invertible. Multiplying by such matrices on the left and right preserves rank and two-sided invertibility."],
  "10.1": ["The original pivot columns, not the columns of the row-reduced matrix, give a basis of the image in the original codomain.", "For a kernel solve the homogeneous system. For an image pick the original columns at the pivot indices. Verify rank plus nullity equals the number of input coordinates."],
};
const Map<String,String> glossary = {
  "statement": "A sentence with exactly one truth value, true or false. Example: 2+2=4.",
  "proposition": "A statement that is either true or false. Example: 3 is even is false.",
  "predicate": "An expression with variables that becomes a statement once its variables are assigned. Example: P(x): x>2.",
  "truth value": "True (1) or false (0).",
  "truth assignment": "A choice of truth value for every propositional variable.",
  "truth table": "A table showing a formula's value for every possible assignment.",
  "negation": "Logical NOT: reverses true and false.",
  "conjunction": "Logical AND: true only if both statements are true.",
  "disjunction": "Inclusive OR: true whenever at least one statement is true.",
  "exclusive OR": "True when exactly one of two inputs is true, not both.",
  "implication": "A implies B: false only when A is true and B is false.",
  "premise": "An assumption or starting condition in an argument. In A implies B, A is the premise.",
  "conclusion": "The claim inferred from premises.",
  "equivalence": "Two statements are logically equivalent if they agree for every truth assignment.",
  "converse": "The implication B implies A obtained by reversing A implies B.",
  "contrapositive": "The implication not B implies not A. It is equivalent to A implies B.",
  "modus ponens": "From A and A implies B, infer B.",
  "modus tollens": "From not B and A implies B, infer not A.",
  "counterexample": "A single example making a universal claim false. Example: 9 disproves “all odd integers are prime”.",
  "tautology": "A formula true for every truth assignment, such as A or not A.",
  "contradiction": "A formula false for every truth assignment, such as A and not A; also an impossible conclusion.",
  "contingency": "A formula true for some assignments and false for others.",
  "quantifier": "A symbol binding variables: universal means every; existential means at least one.",
  "universal": "Applies to every element of the chosen domain.",
  "existential": "Asserts that at least one element of the domain satisfies a property.",
  "witness": "A specific element showing an existential assertion is true.",
  "vacuous": "An assertion about every element of an empty set is automatically true.",
  "set": "A collection of distinct objects called elements.",
  "element": "An object belonging to a set, such as 2 in {1,2}.",
  "subset": "A set all of whose elements lie in another set.",
  "proper subset": "A subset not equal to the full set.",
  "union": "All elements belonging to at least one set.",
  "intersection": "All elements common to the sets.",
  "complement": "Elements of a specified universe not in the set.",
  "universe": "The ambient set of all objects under consideration.",
  "disjoint": "Sets with empty intersection.",
  "empty set": "The set with no elements, denoted ∅.",
  "singleton": "A set with exactly one element, such as {3}.",
  "power set": "The set containing all subsets of a given set; a set of n elements has 2ⁿ subsets.",
  "cardinality": "The size of a set. A finite set's cardinality is its number of elements. Two sets have equal cardinality when a bijection exists between them.",
  "membership": "Being an element of a set, written with the element-of symbol ∈.",
  "inclusion": "A subset relationship; all elements of the smaller set lie in the larger set.",
  "function": "A rule assigning each domain element exactly one codomain element.",
  "map": "A function from a specified domain to a specified codomain.",
  "domain": "The set of allowed inputs to a function.",
  "codomain": "The specified set containing all possible outputs; it may include values not reached.",
  "image": "The set of outputs actually attained by a function. For a linear map, it is the range subspace.",
  "preimage": "An input that maps to a specified output, or the set of all such inputs.",
  "injective": "Different inputs give different outputs. Equivalently, equal outputs imply equal inputs.",
  "surjective": "Every element of the codomain has at least one preimage; also called onto.",
  "bijective": "Both injective and surjective; therefore each codomain element has exactly one preimage.",
  "bijection": "A bijective function; gives a one-to-one pairing of two sets.",
  "composition": "Applying one function to the output of another, from right to left.",
  "identity map": "The map sending every input to itself.",
  "inverse": "An object or operation that undoes another. An inverse function sends an output back to its unique input.",
  "relation": "A collection of ordered pairs; xRy means (x,y) belongs to that collection.",
  "binary relation": "A relation between pairs of objects, formally a subset of a Cartesian product.",
  "Cartesian product": "The set of all ordered pairs with first entry from one set and second from the other.",
  "reflexive": "Every object is related to itself.",
  "symmetric": "If x relates to y, then y relates to x.",
  "antisymmetric": "If x relates to y and y relates to x, then x=y.",
  "transitive": "If x relates to y and y relates to z, then x relates to z.",
  "asymmetric": "If x relates to y, then y does not relate to x.",
  "equivalence class": "All objects equivalent to a given object under an equivalence relation.",
  "equivalence relation": "A relation that is reflexive, symmetric and transitive.",
  "partition": "A collection of nonempty pairwise disjoint blocks whose union is the entire set.",
  "congruence": "Equality modulo m: two integers differ by a multiple of m.",
  "modulo": "Arithmetic of remainders after division by a positive integer.",
  "divisibility": "a divides b if b=a times an integer.",
  "multiple": "A number of the form a times an integer.",
  "divisor": "A number that divides another number without remainder.",
  "prime": "An integer greater than one whose only positive divisors are 1 and itself.",
  "composite": "A positive integer greater than one that is not prime.",
  "factor": "A number or expression multiplied by another to obtain a product.",
  "integer": "A whole number, including negative numbers, zero and positive numbers.",
  "natural number": "A nonnegative or positive whole number, depending on convention; confirm the starting value in the course.",
  "partial order": "A reflexive, antisymmetric and transitive relation.",
  "total order": "A partial order in which every pair is comparable.",
  "comparable": "Two elements x,y such that x≤y or y≤x.",
  "coordinatewise": "Comparing or operating separately on each coordinate.",
  "lexicographic": "Dictionary-style order, comparing the first unequal coordinate.",
  "induction": "A proof technique with a base case and a step from an arbitrary case to the next.",
  "base case": "The initial statement verified directly in an induction proof.",
  "induction hypothesis": "The temporary assumption that P(k) holds, used to prove P(k+1).",
  "induction step": "The proof that the induction hypothesis implies the succeeding claim.",
  "strong induction": "Assume all earlier cases, rather than only the immediately previous case.",
  "sequence": "A function indexed by integers, usually starting at zero or one.",
  "recursion": "Defining later values using earlier values and specified initial conditions.",
  "recurrence": "An equation expressing a sequence value in terms of earlier values.",
  "explicit formula": "A rule determining the nth term directly without computing all earlier terms.",
  "countable": "Finite or having a bijection with the natural numbers.",
  "countably infinite": "Infinite and listable in a sequence indexed by the natural numbers.",
  "enumeration": "A list designed so that each element appears at some finite index.",
  "diagonal": "In enumeration, objects are grouped by a fixed sum of indices; in Cantor's argument, an object differing from each listed object is constructed.",
  "telescoping": "A sum in which consecutive terms cancel, leaving only boundary terms.",
  "support": "The set of inputs where a function is nonzero.",
  "finite support": "Only finitely many inputs have nonzero outputs.",
  "finitely supported": "A function whose support is a finite set.",
  "indicator": "A function taking value 1 on a chosen set and 0 outside it.",
  "group": "A set with a closed associative binary operation, identity and inverses.",
  "abelian": "A group whose operation is commutative.",
  "associative": "Grouping does not change the result: (a*b)*c=a*(b*c).",
  "commutative": "Exchanging the operands does not change the result: a*b=b*a.",
  "closure": "Operating on elements of a set produces another element of the same set.",
  "closed": "A set is closed under an operation if every permitted operation stays within the set.",
  "neutral element": "An identity element that does not change another element when combined with it.",
  "identity element": "An element e with e*a=a*e=a for every a.",
  "subgroup": "A subset that is itself a group under the same operation as the parent group.",
  "ring": "An algebraic structure with an abelian additive group and associative distributive multiplication.",
  "field": "A commutative ring with identity, where every nonzero element has a multiplicative inverse.",
  "scalar": "A number from the chosen field used to scale vectors.",
  "distributive": "Multiplication distributes over addition, as a(b+c)=ab+ac.",
  "zero divisor": "A nonzero ring element whose product with another nonzero element equals zero.",
  "unit": "An element possessing a multiplicative inverse in the given ring.",
  "ordered field": "A field equipped with a total order compatible with addition and multiplication by positives.",
  "greatest common divisor": "The greatest positive integer dividing both given integers.",
  "gcd": "Greatest common divisor. Example: gcd(8,12)=4.",
  "factorial": "n! is the product of positive integers from 1 to n, with 0!=1.",
  "permutation": "An arrangement of distinct objects or a bijection of a set to itself.",
  "combination": "In counting, an unordered choice of elements.",
  "binomial coefficient": "The number of k-element subsets of an n-element set, n!/(k!(n−k)!).",
  "multiplication principle": "Multiply the numbers of choices at successive stages when each stage has the specified number of choices.",
  "addition principle": "Add counts of mutually exclusive alternatives.",
  "repetition": "Allowing the same object to be selected more than once.",
  "onto": "Surjective; every codomain element is reached.",
  "Stirling number": "The second-kind number S(n,k) counts partitions of n distinct objects into k nonempty unlabeled blocks.",
  "inclusion–exclusion": "Counting a union by adding single sets, subtracting pairwise overlaps, then alternating signs for higher overlaps.",
  "derangement": "A permutation that leaves no element in its original position.",
  "fixed point": "An element x with f(x)=x.",
  "base": "In numeral systems, the number of possible digit values per place; in linear algebra, see basis.",
  "digit": "A symbol representing a value from zero to one less than the base.",
  "remainder": "What remains after integer division; dividing 13 by 2 gives remainder 1.",
  "quotient": "The result of division, or the integer quotient in Euclidean division.",
  "complex number": "A number a+bi with real a,b and i²=−1.",
  "real part": "The real coefficient a in a+bi.",
  "imaginary part": "The real coefficient b of i in a+bi.",
  "conjugate": "For complex number a+bi, the conjugate is a−bi.",
  "modulus": "The distance of a complex number from zero, sqrt(a²+b²).",
  "argument": "The angle of a nonzero complex number from the positive real axis, defined modulo 2π.",
  "polar form": "Representing a complex number by modulus r and angle θ.",
  "root": "A solution of an equation such as z²=−1.",
  "vector": "An element of a vector space, which can be added to other vectors and scaled.",
  "vector space": "A set of vectors with addition and scalar multiplication satisfying the vector-space axioms.",
  "scalar multiplication": "Multiplication of a vector by a scalar from the field.",
  "subspace": "A subset of a vector space which is itself a vector space under inherited operations.",
  "linear combination": "A sum of vectors multiplied by scalars.",
  "span": "The set of every linear combination of specified vectors.",
  "generator": "A vector or element used to generate a space or algebraic structure.",
  "linearly independent": "Only the all-zero coefficient choice makes a linear combination of the vectors equal zero.",
  "linear independence": "The condition that only the trivial combination of vectors gives zero.",
  "dependent": "A list is linearly dependent if a nontrivial linear combination equals zero.",
  "linear dependence": "Existence of a nontrivial combination of vectors equal to zero.",
  "trivial": "In a homogeneous system, the all-zero solution.",
  "nontrivial": "Not the all-zero solution or the simplest excluded case.",
  "basis": "A linearly independent spanning set of a vector space.",
  "dimension": "The number of vectors in any basis of a finite-dimensional vector space.",
  "coordinate": "A coefficient expressing a vector in an ordered basis.",
  "coordinate vector": "The ordered column of coefficients representing a vector in a specified basis.",
  "polynomial": "A finite sum of powers of variables multiplied by coefficients.",
  "degree": "The highest exponent with nonzero coefficient in a polynomial.",
  "coefficient": "A scalar multiplying a term, variable or vector.",
  "direct sum": "A sum of subspaces where every vector has a unique decomposition into summands.",
  "linearity": "Preserving addition and scalar multiplication.",
  "linear map": "A map preserving addition and scalar multiplication.",
  "isomorphism": "A bijective structure-preserving map. For vector spaces, a bijective linear map.",
  "endomorphism": "A linear map from a vector space to itself.",
  "matrix": "A rectangular array of entries; it can encode a linear map in chosen bases.",
  "representation matrix": "A matrix whose columns are the codomain coordinates of the images of domain basis vectors.",
  "basis change": "Conversion between coordinate representations of the same vector or map.",
  "standard basis": "The coordinate unit vectors, each with a single 1 and all other entries zero.",
  "unit vector": "A vector of length one; standard coordinate unit vectors have one entry equal to 1.",
  "dot product": "Multiply matching components and sum the products.",
  "row reduction": "Elementary row operations that convert a matrix to echelon form without changing the solution set.",
  "Gaussian elimination": "Solving a linear system by row operations and locating leading entries.",
  "pivot": "A leading nonzero entry in an echelon-form row; identifies a constrained variable or independent column.",
  "free variable": "A variable without a pivot, which may be chosen freely in a linear system.",
  "homogeneous": "A linear system with zero right-hand side, Ax=0.",
  "consistent": "A system with at least one solution.",
  "inconsistent": "A system without a solution.",
  "kernel": "The subspace of domain vectors mapped to zero.",
  "rank": "The dimension of the image of a linear map, equal to the number of pivots.",
  "nullity": "The dimension of the kernel, equal to the number of free variables.",
  "rank–nullity": "For a finite-dimensional domain, rank plus nullity equals domain dimension.",
  "invertible": "An object having a two-sided inverse; an invertible square matrix has full rank.",
  "singular": "A square matrix that is not invertible.",
  "determinant": "A scalar associated with a square matrix; it is nonzero exactly when the matrix is invertible.",
  "left inverse": "A map g satisfying g∘f=id on f's domain; it forces f to be injective.",
  "right inverse": "A map g satisfying f∘g=id on f's codomain; it forces f to be surjective.",
  "operator": "A map acting on a space, often a linear endomorphism.",
  "parametrize": "Describe all solutions using independent free parameters.",
  "parameter": "A freely chosen value used to describe a family of objects or solutions.",
  "direction vector": "A vector describing how a solution changes as a parameter increases.",
  "pigeonhole principle": "If N objects are placed into k categories, one category contains at least ceil(N/k) objects.",
  "multiset": "A collection in which objects may repeat and order does not matter.",
  "stars and bars": "A counting technique for distributing indistinguishable objects into labeled categories; the number of nonnegative solutions to x₁+...+xₙ=m is C(n+m−1,m).",
  "Cantor–Bernstein–Schröder theorem": "If injections exist in both directions between two sets, there is a bijection between them.",
  "characteristic equation": "An algebraic equation obtained from a recurrence by trying powers tⁿ as solutions.",
  "ceiling": "The least integer greater than or equal to a real number.",
  "rational number": "A quotient of two integers with nonzero denominator.",
  "discriminant": "For ax²+bx+c, the discriminant is b²−4ac and determines the quadratic roots.",
  "linear factor": "A degree-one polynomial, such as x−3.",
  "ambient dimension": "Dimension of the whole space containing a subspace.",
  "ordered basis": "A basis with a fixed order of its vectors, determining the order of coordinates.",
  "axiom": "A basic required rule or condition accepted as a starting point for a mathematical structure.",
  "cardinalities": "Sizes of sets. Equal cardinalities mean there is a bijection between the sets.",
  "matrices": "Plural of matrix: rectangular arrays of entries.",
  "bases": "Plural of basis: independent spanning sets, or numeral-system radices depending on context.",
  "indices": "Plural of index: labels indicating positions, such as n in a sequence.",
  "injectivity": "The property that distinct inputs cannot share an output.",
  "surjectivity": "The property that every codomain element has a preimage.",
  "bijectivity": "Both injectivity and surjectivity.",
  "reflexivity": "Every object is related to itself.",
  "symmetry": "Reversing a related pair keeps it related.",
  "antisymmetry": "If xRy and yRx, then x=y.",
  "transitivity": "From xRy and yRz one may infer xRz.",
  "linearly dependent": "A set of vectors for which a linear combination with coefficients not all zero gives zero.",
  "isomorphic": "Related by a bijective structure-preserving map.",
  "null vector": "The zero vector, which is the additive identity of a vector space.",
  "nonnegative": "Greater than or equal to zero.",
  "parity": "Whether an integer is even or odd.",
  "even": "An integer that equals twice an integer.",
  "odd": "An integer of the form 2k+1 for an integer k.",
  "De Morgan's laws": "The negation of AND is OR of the negations, and the negation of OR is AND of the negations.",
  "homogeneous linear system": "Linear equations with all right-hand sides zero; the zero vector is always a solution.",
  "echelon form": "A matrix with leading entries moving to the right as rows progress, and zero rows at the bottom.",
  "pivot column": "A column whose position contains a leading entry in row echelon form.",
  "division algorithm": "For integer a and positive b, unique integers q,r satisfy a=bq+r with 0≤r<b.",
  "Euclid’s lemma": "If a prime divides a product of two integers, it divides at least one of the factors.",
  "multiplicative inverse": "An element b such that ab=ba=1, for example 1/a for nonzero real a.",
  "additive inverse": "An element b such that a+b=b+a=0, for example −a.",
  "monomial": "A single term such as 3x².",
  "two-sided inverse": "An inverse that undoes a map or matrix in both orders.",
  "residue": "The remainder class of an integer modulo a positive integer.",
  "counterexamples": "Examples that disprove a universal claim.",
  "geometric sequence": "A sequence in which each term is obtained by multiplying the previous term by a fixed ratio.",
  "characteristic root": "A root of a recurrence's characteristic equation.",
  "adjacent": "Next to or consecutive in a specified order.",
  "binary representation": "A number written using digits 0 and 1 with powers of 2 as place values.",
};

final glossaryMatchers = <String,RegExp>{
  for (final term in glossary.keys)
    term: RegExp(r'\b' + RegExp.escape(term) + r'(?:s|es)?\b', caseSensitive: false),
};
const Map<String,String> generalFallback = {
  '1.4':'An implication is a conditional statement with a premise and conclusion. It fails only if the premise is true and the conclusion is false.',
  '2.2':'Negation reverses the truth of a statement. Quantifiers indicate whether a property applies to every object or at least one object.',
  '3.3':'Mathematical induction establishes claims indexed by natural numbers. The base case starts the chain; the induction step propagates it.',
  '3.6':'An inequality expresses an order between two numbers. Adding the same value preserves order; multiplication by a positive value preserves order.',
  '4.6':'A proof is valid only when each inference follows from its hypotheses. An induction proof requires every transition from its starting index onward.',
  '5.6':'A PIN is an ordered sequence of digits. Repetition means the same digit is permitted in several positions.',
  '5.7':'A team is an unordered subset. Labeled teams have distinct identities; unlabeled teams are distinguishable only by their members.',
  '6.3':'A partition is a collection of nonempty pairwise disjoint blocks covering a set. Stirling numbers of the second kind count these partitions.',
  '7.3':'A root of a polynomial is a value making it zero. Every nonzero complex number has a positive modulus and an argument defined modulo 2π.',
  '9.5':'A left inverse is a map that undoes a function when applied after it. A right inverse undoes a function when applied before it.',
  '10.3':'Rank is the dimension of a linear map’s image; nullity is the dimension of its kernel.',
};
const Map<String,String> targetedFallback = {
  '2.4':'Translate every claim about power sets into statements about subsets. To disprove an identity, test small disjoint singleton sets and the empty set.',
  '2.6':'Use the definitions with arbitrary inputs and outputs. In a composition, work from the outer equation to the inner function for injectivity; construct preimages in reverse order for surjectivity.',
  '3.4':'Prove order properties using integer factors. To disprove symmetry or totality, choose two small positive integers with the required failure.',
  '3.5':'Check order properties in each coordinate separately. For noncomparability, choose two vectors ordered in opposite directions in their two components.',
  '5.1':'Test closure, associativity, identity and inverses one at a time. One failed axiom is sufficient to reject a group.',
  '5.4':'First check the additive abelian group, then multiplication, then both distributive laws. A field also needs an identity and multiplicative inverses for all nonzero elements.',
  '5.5':'Use order compatibility and the field axioms; split into positive, zero and negative cases when proving nonnegativity of squares.',
  '8.5':'Find a candidate inverse, verify both compositions are identities, and use linearity of the original map. Alternatively show both spaces have equal finite dimension and show injectivity.',
  '8.7':'Multiply each row of the matrix with the input column. Applying the matrix to a standard unit vector extracts the corresponding column.',
  '8.8':'For matrix addition, compare dimensions and add matching entries. For multiplication, form row-column dot products and preserve operand order.',
  '9.5':'Apply the left inverse to an assumed output equality. To prove surjectivity of the left inverse, choose the original function value as a preimage.',
};

class SolutionStep {
  final String text, math;
  const SolutionStep(this.text, [this.math = '']);
}
class DetailedSolution {
  final String problem;
  final List<SolutionStep> steps;
  const DetailedSolution(this.problem, this.steps);
}
const Map<String,DetailedSolution> detailedSolutions = {
  "1.1": DetailedSolution("Prove using a truth table that ¬(A ∨ B) and (¬A ∧ ¬B) are equivalent. Also test whether A ∨ B and A ∧ B are equivalent.", [
    SolutionStep("Step 1 — Count the variables. There are two independent propositions, so four rows are required. The four input pairs are (1,1), (1,0), (0,1), (0,0).", "2^2=4"),
    SolutionStep("Step 2 — Build intermediate columns. First calculate A OR B, then negate that column. Separately negate A and B, then AND the two negations. For row A=1,B=0, OR=1, NOT OR=0, NOT A=0, NOT B=1, and 0 AND 1=0.", ""),
    SolutionStep("Step 3 — Check every row in the table below. The two final columns are both 0,0,0,1 in the stated input order. For row 0,0 they are both 1 because both original propositions are false. The equality is established for every possible assignment.", ""),
    SolutionStep("Step 4 — Test the other claim with a counterexample. In row A=1,B=0, OR has value 1 but AND has value 0. One disagreeing assignment is sufficient to disprove an equivalence.", "1\\lor0=1,\\quad 1\\land0=0"),
    SolutionStep("Conclusion: the De Morgan formulas are equivalent; OR and AND are not.", "\\neg(A\\lor B)\\equiv\\neg A\\land\\neg B"),
  ]),
  "1.2": DetailedSolution("Prove: if the square of an integer is odd, then the integer is odd. Also test whether the converse of “divisible by 6 implies divisible by 3” is valid.", [
    SolutionStep("Step 1 — Identify the premise and conclusion. Premise P: n² is odd. Conclusion Q: n is odd. Instead of assuming P directly, prove the logically equivalent contrapositive: if n is not odd then n² is not odd.", "P\\Rightarrow Q\\equiv\\neg Q\\Rightarrow\\neg P"),
    SolutionStep("Step 2 — An integer that is not odd is even, so for some integer k it has the form n=2k. Square both sides. Since 2k² is an integer, the result has the form twice an integer and is therefore even.", "n=2k\\Rightarrow n^2=4k^2=2(2k^2)"),
    SolutionStep("Step 3 — This proves the contrapositive, and hence the original implication. We did not assume the conclusion of the original proof. An odd square cannot have an even base.", ""),
    SolutionStep("Step 4 — For the separate converse, write the original rule as P: divisible by 6, Q: divisible by 3. If n=9, Q is true but P is false. Thus Q⇒P is false for this input. The original implication remains true.", "9=3\\cdot3,\\quad 6\\nmid9"),
    SolutionStep("Conclusion: the odd-square claim is proved by contraposition; reversing an implication is not generally valid.", ""),
  ]),
  "1.3": DetailedSolution("Prove that n(n+1) is even for every integer n. Then disprove the claim that n²−n+5 is prime for every natural number n.", [
    SolutionStep("Step 1 — For an arbitrary integer n, exactly one parity case holds: n=2k or n=2k+1, where k is an integer. It is not enough to test a few examples.", "n=2k\\ \\text{or}\\ n=2k+1"),
    SolutionStep("Step 2 — In the even case substitute n=2k. Rearrange the expression so it is 2 multiplied by an integer. This establishes evenness for every even n.", "n(n+1)=2k(2k+1)=2[k(2k+1)]"),
    SolutionStep("Step 3 — In the odd case, n+1=2k+2=2(k+1), also even. Substitute again; the bracketed expression is an integer.", "n(n+1)=(2k+1)2(k+1)=2[(2k+1)(k+1)]"),
    SolutionStep("Step 4 — Both cases exhaust all integers, so the first claim is proved. For the primality claim try n=5. The value 25 is greater than 1 but has divisor 5 distinct from 1 and 25. One such counterexample disproves the universal assertion.", "5^2-5+5=25=5\\cdot5"),
    SolutionStep("Conclusion: the first statement is true for all integers; the second is false.", ""),
  ]),
  "1.4": DetailedSolution("Cards show E, K, 3 and 8. The rule is: if a vowel is on one side, then an even number is on the other side. Determine exactly which cards must be turned.", [
    SolutionStep("Step 1 — Let A mean vowel and B mean even number. Identify the only violating combination rather than looking for cards that merely satisfy the rule.", "\\neg(A\\Rightarrow B)\\equiv A\\land\\neg B"),
    SolutionStep("Step 2 — The E card has A=true. If its hidden number is odd, B=false and the rule fails. Turn E. The K card has A=false, so the implication is true regardless of its hidden number; turning K cannot reveal a violation.", ""),
    SolutionStep("Step 3 — The 3 card has B=false. If its hidden letter is a vowel, A=true and the rule fails. Turn 3. The 8 card has B=true, so it satisfies the implication irrespective of its hidden letter. Do not turn 8.", ""),
    SolutionStep("Step 4 — Suppose E has 6 on its back and 3 has T on its back. Neither violates the rule, and the two unchecked cards cannot violate it either. If instead 3 had A on its back, this single card would disprove the rule.", ""),
    SolutionStep("Conclusion: turn exactly E and 3. Turning the even-number card is a common converse-error.", ""),
  ]),
  "1.5": DetailedSolution("Translate and negate: “For every student there is a book that the student has read.” Compare it with “There is a book that every student has read.”", [
    SolutionStep("Step 1 — Define S as the set of students and B as the set of books. Define R(s,b) to mean student s read book b. The first claim selects a potentially different book for each student.", "\\forall s\\in S\\ \\exists b\\in B:\\ R(s,b)"),
    SolutionStep("Step 2 — To negate, first replace the outer universal quantifier by an existential quantifier. Keep the student variable in the same position; then replace the inner existential by a universal and negate R.", "\\neg\\forall s\\exists b\\,R(s,b)\\equiv\\exists s\\forall b\\,\\neg R(s,b)"),
    SolutionStep("Step 3 — Translate back: there is at least one student who has read none of the books. Notice that “every student has not read some book” is not the negation; that is a different claim.", ""),
    SolutionStep("Step 4 — For the second original statement, the book is chosen before the student. Suppose Ada has read only Book 1 and Ben only Book 2. Everyone has read a book, but no one book was read by both. This is a counterexample to interchanging the quantifiers.", "\\exists b\\in B\\ \\forall s\\in S:\\ R(s,b)"),
    SolutionStep("Conclusion: quantifier order matters; negation flips each type while preserving the original order.", ""),
  ]),
  "1.6": DetailedSolution("Determine whether ((A ⇒ B) ∧ (B ⇒ C)) ⇒ (A ⇒ C) is a tautology. Compare it with (A ⇒ B) ⇒ (B ⇒ A).", [
    SolutionStep("Step 1 — A tautology is true for every truth assignment. For three variables there are eight possible assignments. Alternatively, prove the implication for arbitrary propositions by deduction.", "2^3=8"),
    SolutionStep("Step 2 — Assume the outer premise is true. That gives two individual implications, A⇒B and B⇒C. To prove A⇒C, make a temporary additional assumption A=true.", ""),
    SolutionStep("Step 3 — From A and A⇒B obtain B using modus ponens. From B and B⇒C obtain C using modus ponens again. Discharge the temporary assumption A; this establishes A⇒C whenever the outer premise is true.", "A,\\ A\\Rightarrow B\\vdash B,\\quad B,\\ B\\Rightarrow C\\vdash C"),
    SolutionStep("Step 4 — When the outer premise is false, the outer implication is automatically true. The truth table below verifies both cases across all eight assignments.", ""),
    SolutionStep("Step 5 — For the converse example choose A=false and B=true. A⇒B is true, whereas B⇒A is false. Therefore its outer implication is false, so it is not a tautology.", "(0\\Rightarrow1)\\Rightarrow(1\\Rightarrow0)=0"),
    SolutionStep("Conclusion: transitivity of implication is a tautology; the converse claim is not.", ""),
  ]),
  "2.1": DetailedSolution("Prove the set identity A∩(B∪C)=(A∩B)∪(A∩C). Verify it on A={1,2,3}, B={2,4}, C={1,5}.", [
    SolutionStep("Step 1 — Use the definition of equality of sets: both sets contain exactly the same elements. Let x be an arbitrary element of the ambient universe. Membership in the left-hand side is equivalent to x belonging to A and at least one of B and C.", "x\\in A\\cap(B\\cup C)\\iff x\\in A\\land(x\\in B\\lor x\\in C)"),
    SolutionStep("Step 2 — Distribute logical AND over OR. This transforms the condition into two alternatives. Each alternative translates directly to an intersection.", "(x\\in A\\land x\\in B)\\lor(x\\in A\\land x\\in C)"),
    SolutionStep("Step 3 — Translate OR to union and observe that every step was an equivalence. Therefore both directions of inclusion hold and the sets are equal.", "x\\in(A\\cap B)\\cup(A\\cap C)"),
    SolutionStep("Step 4 — Check the numbers. B∪C={1,2,4,5}; intersecting A gives {1,2}. On the other side A∩B={2}, A∩C={1}; their union is also {1,2}.", "\\{1,2,3\\}\\cap\\{1,2,4,5\\}=\\{1,2\\}"),
    SolutionStep("Conclusion: the arbitrary-element argument proves the identity universally; the numerical example illustrates it but is not by itself the proof.", ""),
  ]),
  "2.2": DetailedSolution("Negate the statement: for all real x there exists an integer y such that if x>2 then y≥x. Do not use NOT, not-equal or not-membership symbols in the answer.", [
    SolutionStep("Step 1 — Write the quantified statement and identify the inner premise and conclusion. The domain of x is ℝ, the domain of y is ℤ.", "\\forall x\\in\\mathbb R\\ \\exists y\\in\\mathbb Z:\\ (x>2\\Rightarrow y\\ge x)"),
    SolutionStep("Step 2 — Negation moves through both quantifiers. Replace universal x by existential x, and existential y by universal y. The order and domains remain unchanged.", "\\exists x\\in\\mathbb R\\ \\forall y\\in\\mathbb Z:\\ \\neg(x>2\\Rightarrow y\\ge x)"),
    SolutionStep("Step 3 — An implication is false exactly when its premise is true and conclusion false. Replace the negated implication with A AND NOT B.", "\\exists x\\in\\mathbb R\\ \\forall y\\in\\mathbb Z:\\ (x>2\\land\\neg(y\\ge x))"),
    SolutionStep("Step 4 — On the real line the negation of y≥x is y<x, not y≤x. Equality belongs to the original inequality. The final statement contains none of the prohibited negation symbols.", "\\boxed{\\exists x\\in\\mathbb R\\ \\forall y\\in\\mathbb Z:\\ (x>2\\land y<x)}"),
    SolutionStep("Conclusion: this is the correct logical negation. Its truth is a separate issue; for any real x, a larger integer exists, so the negation is false.", ""),
  ]),
  "2.3": DetailedSolution("Translate “there exists an element of A that belongs to neither B nor C” into a statement using only sets. Then translate “every element in A and B belongs to C.”", [
    SolutionStep("Step 1 — Write the first statement symbolically. The witness x must be in A but outside both B and C.", "\\exists x:\\ x\\in A\\land x\\notin B\\land x\\notin C"),
    SolutionStep("Step 2 — Being outside both is equivalent to not belonging to their union. The set of possible witnesses is A minus (B∪C). Existence means this set is not empty.", "A\\setminus(B\\cup C)\\ne\\varnothing"),
    SolutionStep("Step 3 — Example: let A={1,2,3}, B={2,4}, C={3,5}. Their union B∪C is {2,3,4,5}. Removing it from A leaves {1}. Hence the existential claim is true, with witness 1.", "\\{1,2,3\\}\\setminus\\{2,3,4,5\\}=\\{1\\}"),
    SolutionStep("Step 4 — The second statement has a universal quantifier and an implication. Its premise selects precisely the elements of A∩B. Saying all those elements are in C is a subset condition, not an equality.", "\\forall x:(x\\in A\\land x\\in B)\\Rightarrow x\\in C\\iff A\\cap B\\subseteq C"),
    SolutionStep("Conclusion: use nonempty set difference for the first claim, and inclusion of the intersection for the second.", ""),
  ]),
  "2.4": DetailedSolution("Decide whether P(A)∪P(B)=P(A∪B) is always true, and demonstrate why P(A∩B)=P(A)∩P(B) is always true.", [
    SolutionStep("Step 1 — The power set contains subsets, not the original elements. Choose A={a}, B={b}, with a≠b. List their power sets explicitly.", "\\mathcal P(A)=\\{\\varnothing,\\{a\\}\\},\\quad\\mathcal P(B)=\\{\\varnothing,\\{b\\}\\}"),
    SolutionStep("Step 2 — The union of these power sets contains three elements. The power set of A∪B contains four, including the two-element subset {a,b}, which is in neither original power set.", "\\mathcal P(A\\cup B)=\\{\\varnothing,\\{a\\},\\{b\\},\\{a,b\\}\\}"),
    SolutionStep("Step 3 — The element {a,b} witnesses that the union identity fails. For the intersection identity, let X be an arbitrary subset of A∩B. Then every element of X belongs to both A and B.", "X\\subseteq A\\cap B\\Rightarrow X\\subseteq A\\land X\\subseteq B"),
    SolutionStep("Step 4 — Conversely, if X is a subset of A and a subset of B, each of its elements lies in A∩B. This proves the reverse implication as well. Rewrite subset conditions as membership in the respective power sets.", "X\\in\\mathcal P(A\\cap B)\\iff X\\in\\mathcal P(A)\\cap\\mathcal P(B)"),
    SolutionStep("Conclusion: the union identity is false in general; the intersection identity follows from two inclusions.", ""),
  ]),
  "2.5": DetailedSolution("Decide whether f:ℝ→ℝ, f(x)=3x−4 is injective, surjective and bijective. Compare with g:ℤ→ℤ, g(n)=3n−4.", [
    SolutionStep("Step 1 — To test injectivity of f, assume two arbitrary real inputs u,v have equal outputs. Substitute the formula, add 4 to both sides, then divide by the nonzero number 3.", "3u-4=3v-4\\Rightarrow3u=3v\\Rightarrow u=v"),
    SolutionStep("Step 2 — To test surjectivity, take an arbitrary real target y. Solve f(x)=y for x. The candidate input is real for every real y.", "3x-4=y\\Rightarrow x=\\frac{y+4}{3}"),
    SolutionStep("Step 3 — Verify the candidate rather than just asserting it. Substitution gives y exactly, so every target is reached. Combined with Step 1, f is bijective and the expression is its inverse.", "f\\left(\\frac{y+4}{3}\\right)=3\\frac{y+4}{3}-4=y"),
    SolutionStep("Step 4 — For g on integers the same algebra proves injectivity, but the candidate preimage must be an integer. For target y=0, the only possible preimage is 4/3, which is not an integer.", "g(n)=0\\Rightarrow n=\\frac43\\notin\\mathbb Z"),
    SolutionStep("Conclusion: f is bijective; g is injective but not surjective. The domain and codomain are essential.", ""),
  ]),
  "2.6": DetailedSolution("Compute g∘f and f∘g for f(x)=x−2 and g(x)=3x on ℝ. Prove that the composition of two injective maps is injective.", [
    SolutionStep("Step 1 — Follow the order of composition from right to left. For g∘f, subtract 2 first, then triple. For f∘g, triple first, then subtract 2.", "(g\\circ f)(x)=3(x-2)=3x-6"),
    SolutionStep("Step 2 — Compute the reverse order explicitly. At input 4 the first composition gives 6 and the reverse composition gives 10. Thus they are different functions.", "(f\\circ g)(x)=3x-2"),
    SolutionStep("Step 3 — For arbitrary injective maps, assume (g∘f)(u)=(g∘f)(v). Rewrite using the definition of composition. Since g is injective, equal g-outputs force equal g-inputs, so f(u)=f(v).", "g(f(u))=g(f(v))\\Rightarrow f(u)=f(v)"),
    SolutionStep("Step 4 — Since f is injective, the remaining equality forces u=v. This establishes the definition of injectivity for g∘f. Note the assumption that the functions compose, meaning their intermediate sets match.", "f(u)=f(v)\\Rightarrow u=v"),
    SolutionStep("Conclusion: composition preserves injectivity but generally does not commute.", ""),
  ]),
  "3.1": DetailedSolution("Let M={1,2,3} and R={(1,1),(2,2),(3,3),(1,2),(2,1)}. Test reflexivity, symmetry, antisymmetry and transitivity.", [
    SolutionStep("Step 1 — Reflexivity requires every diagonal pair. Inspect (1,1),(2,2),(3,3); all three appear. Therefore R is reflexive.", "\\forall x\\in M:\\ (x,x)\\in R"),
    SolutionStep("Step 2 — Symmetry requires the reverse of every pair. The diagonal pairs reverse to themselves; (1,2) and (2,1) both occur. Therefore R is symmetric.", ""),
    SolutionStep("Step 3 — Antisymmetry forbids two opposite relations between distinct elements. The pair (1,2) and its reverse both occur, although 1≠2. This is a counterexample.", "1R2\\land2R1,\\quad 1\\ne2"),
    SolutionStep("Step 4 — Check transitivity by viewing two blocks {1,2} and {3}. Every ordered pair inside each block occurs; no pair connects blocks. If xRy and yRz, all three are in one block, and xRz is in R. In particular 1R2 and 2R1 require 1R1, which exists.", ""),
    SolutionStep("Conclusion: reflexive, symmetric and transitive, but not antisymmetric; R is an equivalence relation.", ""),
  ]),
  "3.2": DetailedSolution("On ℤ define aRb exactly when 4 divides a−b. Prove R an equivalence relation and determine all its classes.", [
    SolutionStep("Step 1 — Reflexive: for any integer a, a−a=0=4·0. Thus aRa. Symmetric: if a−b=4k, then b−a=−4k=4(−k), so bRa.", "a-b=4k\\Rightarrow b-a=4(-k)"),
    SolutionStep("Step 2 — Transitive: assume aRb and bRc. There exist integers k,l with a−b=4k and b−c=4l. Add these equations to cancel b.", "a-c=(a-b)+(b-c)=4(k+l)"),
    SolutionStep("Step 3 — Since k+l is an integer, aRc. All three required properties hold. To find the classes, use the division algorithm: every integer has exactly one remainder r∈{0,1,2,3} upon division by 4.", "a=4q+r,\\quad 0\\le r<4"),
    SolutionStep("Step 4 — The classes are all multiples of 4, numbers one more, numbers two more, and numbers three more. For example, −3 has remainder 1 because −3=4(−1)+1. Distinct remainders cannot differ by a multiple of 4.", "[r]=\\{4k+r:k\\in\\mathbb Z\\},\\quad r=0,1,2,3"),
    SolutionStep("Conclusion: there are exactly four equivalence classes, one for each remainder.", ""),
  ]),
  "3.3": DetailedSolution("Prove by induction that the sum of the first n positive even integers is n(n+1).", [
    SolutionStep("Step 1 — State the proposition P(n): sum from j=1 to n of 2j equals n(n+1), for n≥1.", "\\sum_{j=1}^n2j=n(n+1)"),
    SolutionStep("Step 2 — Base n=1: the left side is 2, the right side is 1·2=2. Thus P(1) holds.", ""),
    SolutionStep("Step 3 — Let k≥1 be arbitrary and assume the sum through k is k(k+1). Add the next term 2(k+1); do not assume P(k+1).", "\\sum_{j=1}^{k+1}2j=k(k+1)+2(k+1)"),
    SolutionStep("Step 4 — Factor (k+1). The result is exactly the required formula with n=k+1. Therefore the induction step is valid for all k≥1.", "k(k+1)+2(k+1)=(k+1)(k+2)"),
    SolutionStep("Conclusion: the base and induction step establish the identity for every positive integer.", ""),
  ]),
  "3.4": DetailedSolution("On positive integers, define aRb iff a divides b. Determine whether it is reflexive, transitive, symmetric, antisymmetric and total.", [
    SolutionStep("Step 1 — Every a divides itself because a=a·1, hence reflexivity. If a divides b and b divides c, write b=ar and c=bs with positive integers r,s. Substitute.", "c=bs=(ar)s=a(rs)"),
    SolutionStep("Step 2 — Symmetry fails: 2 divides 6 since 6=2·3; 6 does not divide 2 because 2/6 is not an integer.", "2\\mid6,\\quad6\\nmid2"),
    SolutionStep("Step 3 — For antisymmetry, if a divides b and b divides a, then b=ar and a=bs. Substitute a=ars; divide by positive a to get rs=1. Positive integers r,s must both be 1.", "a=ars\\Rightarrow rs=1\\Rightarrow a=b"),
    SolutionStep("Step 4 — Totality requires every pair be comparable. Neither 2 divides 3 nor 3 divides 2, so the relation is not total.", ""),
    SolutionStep("Conclusion: reflexive, transitive and antisymmetric, but neither symmetric nor total; it is a partial order, not an equivalence relation.", ""),
  ]),
  "3.5": DetailedSolution("Prove coordinatewise ≤ on ℝ² is a partial order. Are (1,5) and (3,2) comparable?", [
    SolutionStep("Step 1 — Define (a,b)≤(c,d) exactly if a≤c and b≤d. Both a≤a and b≤b always hold, yielding reflexivity.", "(a,b)\\le(a,b)"),
    SolutionStep("Step 2 — For antisymmetry assume both (a,b)≤(c,d) and (c,d)≤(a,b). In each coordinate we have two opposite inequalities, so a=c and b=d.", "a\\le c\\le a,\\quad b\\le d\\le b\\Rightarrow(a,b)=(c,d)"),
    SolutionStep("Step 3 — For transitivity suppose (a,b)≤(c,d)≤(e,f). Real-number transitivity gives a≤e and b≤f; hence the first pair is ≤ the last.", "a\\le c\\le e,\\quad b\\le d\\le f"),
    SolutionStep("Step 4 — Test the given pairs. In the first direction 1≤3 is true but 5≤2 is false. In the reverse direction 3≤1 is false. Neither direction holds.", ""),
    SolutionStep("Conclusion: coordinatewise ≤ is a partial order but not a total order; the two pairs are incomparable.", ""),
  ]),
  "3.6": DetailedSolution("Use complete induction to prove 3ⁿ≥2n+1 for all n≥1.", [
    SolutionStep("Step 1 — At n=1, 3¹=3 and 2·1+1=3. Thus the base is satisfied.", ""),
    SolutionStep("Step 2 — Assume 3ᵏ≥2k+1 for an arbitrary k≥1. Multiply by 3 (positive), preserving the inequality.", "3^{k+1}=3\\cdot3^k\\ge3(2k+1)=6k+3"),
    SolutionStep("Step 3 — The required next bound is 2(k+1)+1=2k+3. Compare 6k+3 with this: their difference is 4k≥0.", "6k+3-(2k+3)=4k\\ge0"),
    SolutionStep("Step 4 — Chain the inequalities to get precisely P(k+1).", "3^{k+1}\\ge6k+3\\ge2(k+1)+1"),
    SolutionStep("Conclusion: by induction, 3ⁿ≥2n+1 for all positive integers. Multiplication by a negative number would reverse the inequality.", ""),
  ]),
  "4.1": DetailedSolution("Find and prove an explicit formula for a₀=2, aₙ₊₁=2aₙ+3.", [
    SolutionStep("Step 1 — Calculate initial terms: a₀=2, a₁=7, a₂=17, a₃=37. Adding 3 to each gives 5,10,20,40, a geometric sequence.", ""),
    SolutionStep("Step 2 — Define bₙ=aₙ+3. Substitute the recurrence and simplify.", "b_{n+1}=2a_n+3+3=2(a_n+3)=2b_n"),
    SolutionStep("Step 3 — Since b₀=5, conjecture bₙ=5·2ⁿ and hence aₙ=5·2ⁿ−3. Check n=0: 5−3=2 agrees.", "a_n=5\\cdot2^n-3"),
    SolutionStep("Step 4 — Assume the formula at k. Substitute into the original recurrence, distribute, combine constants and compare with the formula at k+1.", "a_{k+1}=2(5\\cdot2^k-3)+3=5\\cdot2^{k+1}-3"),
    SolutionStep("Conclusion: the expression is proved by induction for all n≥0. For a different initial value c, the same method gives (c+3)2ⁿ−3.", ""),
  ]),
  "4.2": DetailedSolution("Prove that ℤ and ℚ are countably infinite. Explain why the power set of ℕ is not countable.", [
    SolutionStep("Step 1 — Enumerate the integers as 0,1,−1,2,−2,3,−3,… . Every integer z appears: positive m at position 2m−1, negative −m at position 2m (counting from zero). This is a bijection.", "f(0)=0,\\quad f(2m-1)=m,\\quad f(2m)=-m"),
    SolutionStep("Step 2 — Every rational is p/q, with p∈ℤ and q∈ℕ positive. List pairs of numerator and denominator by increasing |p|+q: for each fixed sum only finitely many pairs exist. Each pair eventually appears.", ""),
    SolutionStep("Step 3 — Example first pairs give 0/1, 1/1, −1/1, 0/2, then further values. Discard repetitions such as 0/2=0/1 and 2/2=1/1. This enumerates ℚ; it is infinite because it contains ℕ.", "\\mathbb Q=\\{p/q:p\\in\\mathbb Z,\\ q\\in\\mathbb N,\\ q>0\\}"),
    SolutionStep("Step 4 — Suppose all subsets of ℕ were listed as S₀,S₁,… . Construct D containing n exactly when n is not in Sₙ. For each n, D differs from Sₙ on membership of n, so D is absent from the alleged exhaustive list.", "D=\\{n\\in\\mathbb N:n\\notin S_n\\}"),
    SolutionStep("Conclusion: ℤ and ℚ are countably infinite, whereas P(ℕ) is uncountable.", ""),
  ]),
  "4.3": DetailedSolution("Derive and prove a closed form for the recurrence a₀=0, a₁=1, aₙ₊₂=3aₙ₊₁−2aₙ.", [
    SolutionStep("Step 1 — Try a solution of form rⁿ. Substitution and division by rⁿ for nonzero r give the characteristic equation. Factor it to obtain two roots.", "r^2-3r+2=(r-1)(r-2)=0"),
    SolutionStep("Step 2 — The powers 1ⁿ and 2ⁿ each satisfy the recurrence. Try aₙ=A·1ⁿ+B·2ⁿ. Use the two initial values to solve A+B=0 and A+2B=1; subtract equations to get B=1 and A=−1.", "a_n=2^n-1"),
    SolutionStep("Step 3 — Verify both base cases: a₀=0 and a₁=1. For a two-step recurrence assume the formula at k and k+1. Substitute both into the recurrence.", "a_{k+2}=3(2^{k+1}-1)-2(2^k-1)"),
    SolutionStep("Step 4 — Simplify: 3·2^{k+1}−2·2^k=(6−2)2^k=2^{k+2}; the constants combine to −1.", "a_{k+2}=2^{k+2}-1"),
    SolutionStep("Conclusion: aₙ=2ⁿ−1 for every n≥0. The same characteristic-root method explains why two roots appear in Binet's Fibonacci formula.", ""),
  ]),
  "4.4": DetailedSolution("Show that the cardinality of a set of three elements is strictly smaller than the cardinality of its power set. Then prove the same type of inequality for an arbitrary set A.", [
    SolutionStep("Step 1 — For A={a,b,c}, list subsets: empty, three singletons, three pairs, and the full set. Hence there are 8 subsets versus 3 elements.", "|\\mathcal P(A)|=1+3+3+1=2^3=8"),
    SolutionStep("Step 2 — For general A, construct an injection f:A→P(A) sending a to {a}. If {a}={b}, then a=b. Thus cardinality of A is at most cardinality of P(A).", "a\\mapsto\\{a\\}"),
    SolutionStep("Step 3 — Assume for contradiction that there is a surjection g:A→P(A). Define D as the subset consisting of all a not belonging to g(a). Since g is onto, some d satisfies g(d)=D.", "D=\\{a\\in A:a\\notin g(a)\\}"),
    SolutionStep("Step 4 — Ask whether d∈D. By construction this is equivalent to d∉g(d); since g(d)=D it is equivalent to d∉D. Both alternatives contradict themselves.", "d\\in D\\iff d\\notin D"),
    SolutionStep("Conclusion: no surjection exists, so A is strictly smaller than P(A); a largest set cardinality cannot exist.", ""),
  ]),
  "4.5": DetailedSolution("Show that eventually-zero binary sequences are countably infinite. Give a concrete encoding and explain why arbitrary binary sequences are different.", [
    SolutionStep("Step 1 — Encode a function f:ℕ→{0,1} by the set of indices at which it equals 1. Eventually-zero means this support is finite. For example f(2)=f(5)=1 and f=0 elsewhere corresponds to {2,5}.", "S_f=\\{n:f(n)=1\\}"),
    SolutionStep("Step 2 — Every finite support gives exactly one such function. Encode its members by binary place values: for a support {2,5}, the code is 2²+2⁵=36. Distinct finite supports have distinct binary representations.", "C(S)=\\sum_{n\\in S}2^n,\\qquad C(\\{2,5\\})=36"),
    SolutionStep("Step 3 — This maps the collection injectively into the natural numbers. It is infinite, since the functions supported at each distinct single index are all different. Therefore it is countably infinite.", ""),
    SolutionStep("Step 4 — Arbitrary binary sequences may have infinite support, e.g. ones at every even index. There is a bijection between all binary sequences and all subsets of ℕ by the same support map; Cantor's diagonal argument shows the latter is uncountable.", ""),
    SolutionStep("Conclusion: finite-support sequences are countably infinite, but unrestricted binary sequences are uncountable.", ""),
  ]),
  "4.6": DetailedSolution("Analyze the false induction argument: every collection of n distinct positive integers consists of equal integers; remove different elements and use the overlap to identify their common values.", [
    SolutionStep("Step 1 — P(1) is true: a singleton has only one value. Suppose P(k) says every k-element collection consists of equal values. To prove P(k+1), the argument removes first one object and then another.", ""),
    SolutionStep("Step 2 — The two remaining k-element collections overlap in exactly k−1 objects. If k≥2, a common object would force the alleged equal values to match. For k=1 the overlap has no members.", "k-1=0\\quad\\text{when }k=1"),
    SolutionStep("Step 3 — Take the actual set M={1,2}. Removing 1 gives {2}, removing 2 gives {1}. Both singletons have equal internal values, but there is no shared object to equate 1 and 2.", "\\{1\\}\\cap\\{2\\}=\\varnothing"),
    SolutionStep("Step 4 — The claimed transition P(1)⇒P(2) fails; P(2) is false. Proving transitions only from k≥2 cannot repair this because the necessary base P(2) does not hold.", ""),
    SolutionStep("Conclusion: a valid induction step must work at the first transition and every later transition; an empty overlap cannot establish equality.", ""),
  ]),
  "5.1": DetailedSolution("Decide whether (ℤ,+), (ℕ₀,+), and (ℝ∖{0}, multiplication) are groups. Show each required axiom or a failure.", [
    SolutionStep("Step 1 — For ℤ under addition: sums of integers are integers (closure); ordinary addition is associative; 0 is an identity; every a has inverse −a∈ℤ.", "a+0=0+a=a,\\quad a+(-a)=0"),
    SolutionStep("Step 2 — Addition on ℤ is also commutative, so this is an abelian group. For ℕ₀, closure, associativity and identity 0 still hold. But the inverse of 1 would have to be −1, which is not in ℕ₀.", "1+(-1)=0,\\quad -1\\notin\\mathbb N_0"),
    SolutionStep("Step 3 — For nonzero reals under multiplication, product of nonzero reals is nonzero; multiplication is associative; 1 is identity. For every a≠0, the reciprocal 1/a exists and is nonzero.", "a\\cdot a^{-1}=a\\cdot\\frac1a=1"),
    SolutionStep("Step 4 — Multiplication is commutative, so nonzero reals form an abelian group. If zero had been included, it would not possess a multiplicative inverse because 0·x=0 for every real x.", ""),
    SolutionStep("Conclusion: ℤ under addition and ℝ∖{0} under multiplication are abelian groups; ℕ₀ under addition is not.", ""),
  ]),
  "5.2": DetailedSolution("A club has 5 available meeting days and 16 members. Must four members choose the same day? Also count the unordered selection of four scoops from six ice-cream flavors, with repetition allowed.", [
    SolutionStep("Step 1 — Apply the pigeonhole principle. If each of five days were chosen by at most three members, at most 5·3=15 members could be assigned. There are 16, so that assumption is impossible.", "5(4-1)+1=16"),
    SolutionStep("Step 2 — At least four members choose one day. The bound is sharp: 15 members can choose three per day without any four sharing a day.", ""),
    SolutionStep("Step 3 — For scoops, ignore order. Let xᵢ be the number of scoops of flavor i, so each xᵢ is a nonnegative integer and the six counts sum to four. A selection corresponds exactly to one such solution.", "x_1+x_2+\\cdots+x_6=4"),
    SolutionStep("Step 4 — Use stars and bars: four stars and five dividing bars give nine positions. Choose the four stars (or five bars). Compute the binomial coefficient.", "\\binom{6+4-1}{4}=\\binom94=\\frac{9\\cdot8\\cdot7\\cdot6}{4\\cdot3\\cdot2\\cdot1}=126"),
    SolutionStep("Step 5 — If repetition were prohibited, choose four distinct flavors from six instead: 15 possibilities. This illustrates why ordered/repeated cases must be distinguished.", "\\binom64=15"),
    SolutionStep("Conclusion: four members must share a day; 126 unordered scoop selections allow repetition.", ""),
  ]),
  "5.3": DetailedSolution("Use the subgroup test to determine whether 5ℤ is an additive subgroup of ℤ, and whether the positive integers form a subgroup of ℤ.", [
    SolutionStep("Step 1 — The subgroup criterion for addition says a nonempty H⊆G is a subgroup if u−v∈H for every u,v∈H. Since 0=5·0, 5ℤ is nonempty.", "H=5\\mathbb Z=\\{5k:k\\in\\mathbb Z\\}"),
    SolutionStep("Step 2 — Take arbitrary u=5r and v=5s in H. Subtract and factor 5. The difference r−s is an integer; therefore the result belongs to H.", "u-v=5r-5s=5(r-s)\\in H"),
    SolutionStep("Step 3 — Thus the criterion proves H is a subgroup. For positive integers, take u=v=1. Their difference is zero, which is not positive, so the subgroup criterion fails. Equivalently, the identity is missing.", "1-1=0\\notin\\mathbb N_{>0}"),
    SolutionStep("Step 4 — Even if zero is allowed, use u=1,v=2; u−v=−1 is not nonnegative. Closure under addition alone is not enough.", ""),
    SolutionStep("Conclusion: 5ℤ is a subgroup; positive and nonnegative integers are not additive subgroups of ℤ.", ""),
  ]),
  "5.4": DetailedSolution("Compare ℤ/5ℤ and ℤ/6ℤ under addition and multiplication. Determine whether each is a field and find concrete inverses or zero divisors.", [
    SolutionStep("Step 1 — In both residue systems, reduce sums and products modulo n. The additive identity is [0], the inverse of [a] is [−a]; multiplication has identity [1]. Associativity and distributivity descend from integer operations. Both are commutative rings.", ""),
    SolutionStep("Step 2 — In mod 5 every nonzero class has a multiplicative inverse. Check all four: 1·1≡1; 2·3=6≡1; 3·2≡1; 4·4=16≡1.", "1^{-1}=1,\\ 2^{-1}=3,\\ 3^{-1}=2,\\ 4^{-1}=4\\pmod5"),
    SolutionStep("Step 3 — Therefore ℤ/5ℤ is a field. In mod 6, 2 and 3 are nonzero but 2·3≡0. They are zero divisors.", "2\\cdot3=6\\equiv0\\pmod6"),
    SolutionStep("Step 4 — If 2 had an inverse u mod 6, multiplying 2·3≡0 by u would give 3≡0, contradiction. Thus mod 6 is not a field. Note that 5 is still a unit there because 5·5≡1.", ""),
    SolutionStep("Conclusion: both are rings with identity; mod 5 is a field, while mod 6 is not.", ""),
  ]),
  "5.5": DetailedSolution("In an ordered field K, prove that 1>0 and every square is nonnegative. Explain why ℂ cannot be ordered as a field.", [
    SolutionStep("Step 1 — In a field 1≠0, so a total order gives either 1>0 or 1<0. Suppose 1<0. Adding −1 to both sides yields 0<−1.", ""),
    SolutionStep("Step 2 — The product of positive elements in an ordered field is positive. Since −1>0, its product with itself must be positive. But that product equals 1, contradicting the supposition 1<0.", "(-1)(-1)=1>0"),
    SolutionStep("Step 3 — Thus 1>0. For any a, split into cases. If a=0, a²=0. If a>0, a²>0. If a<0 then −a>0, so (−a)²=a²>0 by the positive-product property.", "a^2\\ge0\\qquad(a\\in K)"),
    SolutionStep("Step 4 — If ℂ admitted such an order, applying the square result to i would give i²≥0. Yet i²=−1 and −1<0, impossible.", "0\\le i^2=-1<0"),
    SolutionStep("Conclusion: all ordered fields have positive 1 and nonnegative squares; the complex field cannot have a compatible order.", ""),
  ]),
  "5.6": DetailedSolution("Count five-digit PINs, then count five-digit PINs with all digits different and with exactly two distinct digits. Leading zeros are allowed.", [
    SolutionStep("Step 1 — Each of the five positions independently permits 10 digits. The multiplication principle gives 10⁵=100,000 strings, including 00000.", "10^5=100000"),
    SolutionStep("Step 2 — For all different digits, choices decrease from 10 to 6. Multiply the five factors, without dividing because positions are ordered.", "10\\cdot9\\cdot8\\cdot7\\cdot6=30240"),
    SolutionStep("Step 3 — For exactly two distinct digits, first choose the unordered pair from ten digits. There are C(10,2)=45 choices. For a fixed pair {a,b}, each of five positions can be either a or b, so there are 2⁵ strings.", "\\binom{10}{2}=45,\\quad2^5=32"),
    SolutionStep("Step 4 — The two constant strings aaaaa and bbbbb use only one digit and must be excluded. There are 32−2=30 permissible strings for each chosen pair. Each valid PIN determines its digit pair uniquely, so no overcounting occurs.", "45(32-2)=1350"),
    SolutionStep("Conclusion: 100,000 unrestricted PINs; 30,240 with distinct digits; 1,350 with exactly two different digits.", ""),
  ]),
  "5.7": DetailedSolution("From ten people, count a three-person team, two labeled disjoint teams of sizes three and two, and two unlabeled five-person teams.", [
    SolutionStep("Step 1 — A three-person team is an unordered subset. Count ordered selections 10·9·8, then divide by 3! since each set has six internal orderings.", "\\binom{10}{3}=120"),
    SolutionStep("Step 2 — For labeled teams A and B of sizes 3 and 2, choose A first (120 choices). Seven people remain. Choose B in C(7,2)=21 ways. Distinct A,B assignments are counted once.", "\\binom{10}{3}\\binom72=120\\cdot21=2520"),
    SolutionStep("Step 3 — For two five-person teams covering everyone, choose a first team. The other is forced to be its complement: C(10,5)=252. But the teams are unnamed, so choosing the complement first produces the same split.", ""),
    SolutionStep("Step 4 — Since the two nonempty teams are always distinct, every unordered split was counted exactly twice. Divide by 2!.", "\\frac{\\binom{10}{5}}{2!}=\\frac{252}{2}=126"),
    SolutionStep("Conclusion: 120 single teams, 2,520 labeled two-team selections, 126 unlabeled splits.", ""),
  ]),
  "6.1": DetailedSolution("Distribute four distinct balls into three identical boxes, first requiring all boxes nonempty and then allowing empty boxes.", [
    SolutionStep("Step 1 — Identical boxes are unlabeled; occupied boxes correspond to blocks in a set partition. Exactly three occupied boxes means block sizes 2,1,1. Choose the pair belonging together; the two singletons are then forced.", "S(4,3)=\\binom42=6"),
    SolutionStep("Step 2 — Check using the Stirling recurrence. S(3,2)=3 (choose the singleton among three), S(3,3)=1. Thus S(4,3)=S(3,2)+3S(3,3)=3+3=6.", "S(4,3)=3+3\\cdot1=6"),
    SolutionStep("Step 3 — If empty boxes are allowed, there may be one, two or three occupied boxes. One occupied block gives S(4,1)=1. For two blocks, sizes 1+3 give four partitions, and sizes 2+2 give C(4,2)/2=3 partitions.", "S(4,2)=4+\\frac{\\binom42}{2}=7"),
    SolutionStep("Step 4 — These cases are disjoint, and empty identical boxes contribute no ordering factor. Add the counts for occupied block numbers 1,2,3.", "S(4,1)+S(4,2)+S(4,3)=1+7+6=14"),
    SolutionStep("Conclusion: six distributions with all boxes nonempty, fourteen when empty boxes are allowed.", ""),
  ]),
  "6.2": DetailedSolution("Let p=5, and suppose 5 divides a and c but not b. Classify 5 dividing a+b, bc, and ka+lb; determine exactly when the last statement is true.", [
    SolutionStep("Step 1 — Work with residues modulo 5. Write a≡0, c≡0, and b≡r with r∈{1,2,3,4}. This encodes the hypotheses independently of particular a,b,c.", ""),
    SolutionStep("Step 2 — Reduce a+b: its residue is r, which is not zero. Thus 5 never divides a+b under these assumptions. For example a=10,b=3 gives 13.", "a+b\\equiv r\\not\\equiv0\\pmod5"),
    SolutionStep("Step 3 — Reduce bc: one factor has residue 0, therefore the product has residue 0 for every b. Thus 5 always divides bc.", "bc\\equiv r\\cdot0=0\\pmod5"),
    SolutionStep("Step 4 — Reduce ka+lb: its residue is lr. Because 5 is prime and r is nonzero modulo 5, Euclid’s lemma forces 5 to divide l whenever 5 divides lr. Conversely if 5 divides l then the residue is zero.", "ka+lb\\equiv lr\\pmod5,\\quad 5\\mid(ka+lb)\\iff5\\mid l"),
    SolutionStep("Step 5 — Example a=10,b=3,k=2: with l=5 the sum is 35, divisible; with l=1 it is 23, not divisible.", ""),
    SolutionStep("Conclusion: false, true, and conditionally true exactly when 5 divides l, respectively.", ""),
  ]),
  "6.3": DetailedSolution("Prove the recurrence S(n,k)=S(n−1,k−1)+kS(n−1,k) and compute S(5,2).", [
    SolutionStep("Step 1 — Choose a distinguished element x in an n-element set. Every partition into k nonempty unlabeled blocks belongs to exactly one case: x is alone, or it shares a block with other elements.", ""),
    SolutionStep("Step 2 — If x is alone, remove its singleton block. The remaining n−1 elements partition into k−1 nonempty blocks. Conversely any such partition gives one original partition by adding {x}. Count: S(n−1,k−1).", ""),
    SolutionStep("Step 3 — If x is not alone, remove x from its block. Exactly k nonempty blocks remain. Every partition into k blocks admits k choices for which block receives x. Count: kS(n−1,k). The two cases cannot overlap.", "S(n,k)=S(n-1,k-1)+kS(n-1,k)"),
    SolutionStep("Step 4 — Compute S(4,2): S(3,1)=1 and S(3,2)=3, hence 1+2·3=7. Then S(5,2)=S(4,1)+2S(4,2), with S(4,1)=1.", "S(5,2)=1+2\\cdot7=15"),
    SolutionStep("Conclusion: the recurrence follows by a disjoint counting argument; S(5,2)=15.", ""),
  ]),
  "6.4": DetailedSolution("A group of 40 people attends at least one of courses A,B,C. Counts are A=25, B=18, C=12; A∩B=9, A∩C=5, and A∩B∩C=2. Determine how many attend both B and C.", [
    SolutionStep("Step 1 — Set x=|B∩C|. The total union is 40 because everyone attends at least one course. Inclusion–exclusion for three sets adds single counts, subtracts pairwise overlaps and adds the triple overlap once.", "|A\\cup B\\cup C|=|A|+|B|+|C|-|A\\cap B|-|A\\cap C|-|B\\cap C|+|A\\cap B\\cap C|"),
    SolutionStep("Step 2 — Substitute all known numbers. Do not remove the triple overlap from the provided pairwise counts separately; the formula already corrects it.", "40=25+18+12-9-5-x+2"),
    SolutionStep("Step 3 — Simplify the known quantities: 55−14+2=43. Hence 40=43−x, and x=3.", "x=43-40=3"),
    SolutionStep("Step 4 — Validate against the triple count: three people attend B and C, two of whom also attend A. The pairwise overlap is at least the triple overlap, as required.", ""),
    SolutionStep("Conclusion: three people attend both B and C, including the two attending all three.", ""),
  ]),
  "6.5": DetailedSolution("Three people initially occupy three designated seats among four distinct seats. Count new seating arrangements in which nobody returns to their own original seat.", [
    SolutionStep("Step 1 — Every new assignment is injective from people to seats: four choices for person 1, three for person 2, two for person 3. Total 24 assignments.", "4\\cdot3\\cdot2=24"),
    SolutionStep("Step 2 — Let Eᵢ be the event person i occupies their old seat. Fix any one person: the remaining two choose distinct seats from three, giving 3·2=6 assignments. There are three choices of fixed person, so subtract 18.", ""),
    SolutionStep("Step 3 — For each pair of fixed people, one person remains and can sit in either of two unoccupied seats. There are three fixed pairs. Add back 6 assignments because they were subtracted twice.", ""),
    SolutionStep("Step 4 — Fix all three people: one assignment. Subtract this triple-overlap contribution. Apply inclusion–exclusion.", "24-\\binom31(6)+\\binom32(2)-\\binom33(1)=24-18+6-1=11"),
    SolutionStep("Step 5 — Generalize: fixing j selected people leaves m−j distinct people and n−j seats. The number of injective assignments is (n−j)!/(n−m)!. Alternating the signs excludes every fixed-point event.", "\\sum_{j=0}^m(-1)^j\\binom mj\\frac{(n-j)!}{(n-m)!}"),
    SolutionStep("Conclusion: 11 assignments for the concrete problem. The displayed sum handles n≥m in general.", ""),
  ]),
  "6.6": DetailedSolution("Convert decimal 23 into bases 2, 3 and 5, showing the remainders and a reverse check.", [
    SolutionStep("Step 1 — Base 2: repeatedly divide by 2. 23=2·11+1; 11=2·5+1; 5=2·2+1; 2=2·1+0; 1=2·0+1. Reverse the remainders 1,1,1,0,1 to get 10111.", "23=1\\cdot16+0\\cdot8+1\\cdot4+1\\cdot2+1"),
    SolutionStep("Step 2 — Base 3: 23=3·7+2; 7=3·2+1; 2=3·0+2. Read remainders backwards: 212. Verify using powers of three.", "(212)_3=2\\cdot9+1\\cdot3+2=23"),
    SolutionStep("Step 3 — Base 5: 23=5·4+3; 4=5·0+4. Reverse 3,4 to get 43. Verify.", "(43)_5=4\\cdot5+3=23"),
    SolutionStep("Step 4 — Every remainder is less than the base, and the process terminates at quotient zero. Reading from the last remainder to the first is necessary because the first remainder is the least significant digit.", ""),
    SolutionStep("Conclusion: 23₁₀=10111₂=212₃=43₅.", ""),
  ]),
  "7.1": DetailedSolution("For z=2−2i, compute conjugate, modulus, inverse, square, and polar form. Describe the effect of multiplication by z.", [
    SolutionStep("Step 1 — Identify a=2 and b=−2. Conjugation changes the sign of the imaginary coefficient; the modulus is the Euclidean distance from zero.", "\\overline z=2+2i,\\quad |z|=\\sqrt{2^2+(-2)^2}=2\\sqrt2"),
    SolutionStep("Step 2 — Compute the reciprocal by multiplying by the conjugate. The denominator becomes the squared modulus, 8. Separate real and imaginary parts.", "z^{-1}=\\frac{2+2i}{(2-2i)(2+2i)}=\\frac{2+2i}{8}=\\frac14+\\frac14i"),
    SolutionStep("Step 3 — Square using distributivity and i²=−1. The real terms cancel and the imaginary terms combine.", "z^2=4-8i+4i^2=-8i"),
    SolutionStep("Step 4 — The point (2,−2) is in quadrant IV, at angle −π/4; its radius is 2√2. Write the polar form and check cos(−π/4)=√2/2 and sin(−π/4)=−√2/2.", "z=2\\sqrt2\\left(\\cos(-\\frac\\pi4)+i\\sin(-\\frac\\pi4)\\right)"),
    SolutionStep("Conclusion: multiplying any nonzero complex number by z scales its modulus by 2√2 and rotates its argument clockwise by π/4.", ""),
  ]),
  "7.2": DetailedSolution("For U={(x,y,z):x+2y−z=0} and W={(x,y,z):x+2y−z=1}, determine which is a subspace of ℝ³. Find a basis and dimension for U.", [
    SolutionStep("Step 1 — U contains (0,0,0), since 0+0−0=0. W does not contain zero, so it immediately fails a necessary subspace condition.", ""),
    SolutionStep("Step 2 — Let u=(x₁,y₁,z₁) and v=(x₂,y₂,z₂) belong to U. For arbitrary real scalars α,β, evaluate the defining expression for αu+βv. Each original defining expression is zero.", "\\alpha(x_1+2y_1-z_1)+\\beta(x_2+2y_2-z_2)=0"),
    SolutionStep("Step 3 — U is closed under linear combinations and contains zero. Now find a basis: solve the equation for z=x+2y. Let x=s and y=t be free real parameters.", "(x,y,z)=(s,t,s+2t)=s(1,0,1)+t(0,1,2)"),
    SolutionStep("Step 4 — The two direction vectors span U. To check independence, assume their combination is zero. Its first coordinate is s and second is t, so s=t=0. Both basis properties hold.", ""),
    SolutionStep("Conclusion: U is a subspace with basis {(1,0,1),(0,1,2)} and dimension 2; W is not a subspace.", ""),
  ]),
  "7.3": DetailedSolution("Solve z²−4z+8=0 over ℂ, factor the polynomial, and find all cube roots of −8.", [
    SolutionStep("Step 1 — For the quadratic, a=1,b=−4,c=8. Compute the discriminant 16−32=−16. Its square roots are ±4i.", "z=\\frac{4\\pm\\sqrt{-16}}2=\\frac{4\\pm4i}2=2\\pm2i"),
    SolutionStep("Step 2 — Use the roots to factor the monic polynomial. Multiplying the conjugate factors gives (z−2)²+4, which expands to z²−4z+8.", "(z-2-2i)(z-2+2i)=z^2-4z+8"),
    SolutionStep("Step 3 — For z³=−8, express the right side in polar form: modulus 8, argument π. Each root has modulus 8^{1/3}=2, with angles (π+2πk)/3 for k=0,1,2.", "z_k=2e^{i(\\pi+2\\pi k)/3}"),
    SolutionStep("Step 4 — Substitute k: angles π/3, π, 5π/3. Convert with cos and sin: first root 1+i√3, second −2, third 1−i√3. Cubing each multiplies its angle by 3, giving π modulo 2π and modulus 8.", ""),
    SolutionStep("Conclusion: quadratic roots 2±2i; cube roots of −8 are 1+i√3, −2, 1−i√3.", ""),
  ]),
  "7.4": DetailedSolution("For v₁=(1,0,1), v₂=(0,1,1), v₃=(2,1,3), find a basis of their span, test w=(3,2,5), and extend the basis to ℝ³.", [
    SolutionStep("Step 1 — Observe v₃=2v₁+v₂, so it adds no direction to the span. Check independence of v₁,v₂: αv₁+βv₂=(α,β,α+β)=0 forces α=β=0.", "v_3=2v_1+v_2"),
    SolutionStep("Step 2 — Consequently {v₁,v₂} is an independent spanning list of the original span and its dimension is two. Test w by solving αv₁+βv₂=(3,2,5). The first two coordinates give α=3 and β=2.", ""),
    SolutionStep("Step 3 — Verify the third coordinate α+β=5, which matches. This gives an explicit combination of original generators (coefficient of v₃ can be zero).", "w=3v_1+2v_2+0v_3"),
    SolutionStep("Step 4 — To extend, try e₃=(0,0,1). Any combination of v₁ and v₂ with first two coordinates zero has third coordinate zero, so e₃ is outside their span. Add e₃. Three independent vectors in ℝ³ form a basis.", "\\{v_1,v_2,e_3\\}\\ \\text{is a basis of }\\mathbb R^3"),
    SolutionStep("Conclusion: span dimension 2, w belongs to it, and adding e₃ yields an ambient-space basis.", ""),
  ]),
  "7.5": DetailedSolution("Determine whether vectors (1,2,1), (2,1,0), and (3,3,1) are independent. Compare the first two vectors alone.", [
    SolutionStep("Step 1 — Write a linear combination equal to zero using unknowns α,β,γ. Equating coordinates gives three homogeneous equations.", "\\alpha+2\\beta+3\\gamma=0,\\quad2\\alpha+\\beta+3\\gamma=0,\\quad\\alpha+\\gamma=0"),
    SolutionStep("Step 2 — From the last equation α=−γ. Substitute into the first: −γ+2β+3γ=0, giving β=−γ. Check the second: −2γ−γ+3γ=0 for every γ.", ""),
    SolutionStep("Step 3 — Choose γ=1, α=β=−1. This is a nonzero coefficient solution, proving dependence. It also reveals the third vector equals the sum of the first two.", "-(1,2,1)-(2,1,0)+(3,3,1)=0"),
    SolutionStep("Step 4 — For the first two alone, solve α(1,2,1)+β(2,1,0)=0. The third coordinate gives α=0; then the first gives 2β=0 and β=0. Hence only the trivial solution exists.", ""),
    SolutionStep("Conclusion: all three are dependent, whereas the first two are independent.", ""),
  ]),
  "7.6": DetailedSolution("Given vectors (1,0,0), (2,0,0), (0,1,0), (1,1,0) in ℝ³, find a basis of their span and extend it to a basis of ℝ³.", [
    SolutionStep("Step 1 — The second is twice the first, so discard it without changing the span. The fourth is the sum of the first and third, so discard it too.", "(2,0,0)=2(1,0,0),\\quad (1,1,0)=(1,0,0)+(0,1,0)"),
    SolutionStep("Step 2 — The remaining vectors e₁ and e₂ span all original vectors and are independent: a e₁+b e₂=0 gives a=b=0. Thus they form a basis of the xy-plane.", "\\operatorname{span}(e_1,e_2)=\\{(x,y,0):x,y\\in\\mathbb R\\}"),
    SolutionStep("Step 3 — The span has dimension 2, not 4 despite the original list having four vectors. It is not all of ℝ³ because (0,0,1) is absent.", ""),
    SolutionStep("Step 4 — Add e₃=(0,0,1), which cannot be formed from vectors with zero third coordinate. The enlarged set spans arbitrary (x,y,z) with unique coefficients x,y,z.", "(x,y,z)=xe_1+ye_2+ze_3"),
    SolutionStep("Conclusion: {e₁,e₂} is a basis of the original span; {e₁,e₂,e₃} is a basis of ℝ³.", ""),
  ]),
  "8.1": DetailedSolution("In P₂, let B=(1,1+x,x+x²). Prove B is a basis, then find B-coordinates of p(x)=4+5x+2x².", [
    SolutionStep("Step 1 — Rewrite a combination of the basis candidates using standard monomials. Equate coefficients to the zero polynomial to test independence.", "a+b(1+x)+c(x+x^2)=(a+b)+(b+c)x+cx^2"),
    SolutionStep("Step 2 — Setting coefficients equal to zero gives c=0, then b+c=0 ⇒ b=0, then a+b=0 ⇒ a=0. The three polynomials are independent; P₂ has dimension three, so B is a basis.", ""),
    SolutionStep("Step 3 — For the target polynomial match coefficients: a+b=4, b+c=5, c=2. Solve from bottom to top: c=2, b=3, a=1.", "[p]_B=\\begin{pmatrix}1\\\\3\\\\2\\end{pmatrix}"),
    SolutionStep("Step 4 — Verify by substituting the coefficients back: 1+3(1+x)+2(x+x²)=4+5x+2x², exactly the target. Standard coordinates of p remain (4,5,2).", ""),
    SolutionStep("Conclusion: B is a basis; the coordinates are (1,3,2), not the standard monomial coefficients.", ""),
  ]),
  "8.2": DetailedSolution("For f:ℝ³→ℝ² defined by f(x,y,z)=(x+z,y+z), prove linearity, determine kernel and image bases, test injectivity/surjectivity, and verify rank–nullity.", [
    SolutionStep("Step 1 — Since every output coordinate is a sum of input coordinates with constant coefficients, distributing across αu+βv shows linearity. Evaluate on e₁,e₂,e₃ to obtain columns (1,0),(0,1),(1,1).", "A=\\begin{pmatrix}1&0&1\\\\0&1&1\\end{pmatrix}"),
    SolutionStep("Step 2 — Kernel: solve Ax=0. The equations are x+z=0 and y+z=0. Let z=t; then x=−t,y=−t. Every kernel vector has the following form, with one free parameter.", "(x,y,z)=t(-1,-1,1)"),
    SolutionStep("Step 3 — The nonzero direction (−1,−1,1) spans the kernel and is independent, so nullity=1. The nontrivial kernel also shows f is not injective.", ""),
    SolutionStep("Step 4 — Image: the first two original columns are pivots and form the standard basis of ℝ². They are independent and span the codomain. For any target (a,b), choose input (a,b,0) to reach it, proving surjectivity.", "f(a,b,0)=(a,b),\\quad\\operatorname{rank}A=2"),
    SolutionStep("Step 5 — Check the dimension formula using the input dimension (three), not the output dimension (two).", "\\dim\\ker f+\\dim\\operatorname{im}f=1+2=3"),
    SolutionStep("Conclusion: kernel basis {(-1,-1,1)}, image basis {(1,0),(0,1)}, f is surjective but not injective, and rank–nullity holds.", ""),
  ]),
  "8.3": DetailedSolution("Find bases for U∩W and U+W, where U=span(e₁,e₂), W=span(e₂,e₃) in ℝ³. Check whether the sum is direct.", [
    SolutionStep("Step 1 — A vector in U has form (a,b,0); one in W has form (0,c,d). In the intersection they must be equal. Equating coordinates gives a=0,d=0,b=c.", "U\\cap W=\\{(0,t,0):t\\in\\mathbb R\\}=\\operatorname{span}(e_2)"),
    SolutionStep("Step 2 — The intersection has basis {e₂} and dimension 1. To find the sum, collect the generating lists e₁,e₂,e₂,e₃ and remove the duplicate.", "U+W=\\operatorname{span}(e_1,e_2,e_3)=\\mathbb R^3"),
    SolutionStep("Step 3 — The remaining standard vectors are independent, so dimension of the sum is 3. Check the dimension formula.", "\\dim U+\\dim W=2+2=1+3=\\dim(U\\cap W)+\\dim(U+W)"),
    SolutionStep("Step 4 — A direct sum requires the intersection to be {0}. Here e₂ is a nonzero common vector; decomposition is not unique. For instance e₂=e₂+0=0+e₂ with the first component from U and the second from W.", ""),
    SolutionStep("Conclusion: intersection dimension 1, sum dimension 3; the sum is not direct.", ""),
  ]),
  "8.4": DetailedSolution("Is f(x,y)=(3x−y,2y) linear? Compare g(x,y)=(x+y,2y+1).", [
    SolutionStep("Step 1 — Test the zero vector: f(0,0)=(0,0), a necessary condition. For g, g(0,0)=(0,1)≠0; hence g is immediately not linear.", "g(0,0)=(0,1)\\ne(0,0)"),
    SolutionStep("Step 2 — Prove f's linearity for arbitrary u=(a,b),v=(c,d), α,β∈ℝ. Apply f to the linear combination.", "f(\\alpha u+\\beta v)=(3(\\alpha a+\\beta c)-(\\alpha b+\\beta d),2(\\alpha b+\\beta d))"),
    SolutionStep("Step 3 — Distribute and regroup by the two scalars. The resulting components are exactly α times f(u) plus β times f(v).", "(\\alpha(3a-b)+\\beta(3c-d),\\alpha(2b)+\\beta(2d))=\\alpha f(u)+\\beta f(v)"),
    SolutionStep("Step 4 — The criterion holds for all inputs and scalars. For a numerical check, u=(1,2),v=(2,1), α=2,β=−1 gives 2u−v=(0,3). Directly f(0,3)=(-3,6); separately 2f(1,2)−f(2,1)=2(1,4)−(5,2)=(-3,6).", ""),
    SolutionStep("Conclusion: f is linear, g is not. Testing zero alone can disprove linearity but cannot prove it.", ""),
  ]),
  "8.5": DetailedSolution("Let h:ℝ²→ℝ² send b₁=(1,2) to e₁ and b₂=(1,−1) to e₂. Find its formula and inverse, and show it is an isomorphism.", [
    SolutionStep("Step 1 — Express (x,y)=a(1,2)+b(1,−1). This gives a+b=x and 2a−b=y. Add equations; then substitute back. The coefficient pair is unique for every x,y.", "a=\\frac{x+y}{3},\\quad b=\\frac{2x-y}{3}"),
    SolutionStep("Step 2 — By linearity, h(x,y)=a e₁+b e₂. Thus h sends a vector to its coordinates in B, and the formula is a homogeneous linear combination.", "h(x,y)=\\left(\\frac{x+y}3,\\frac{2x-y}3\\right)"),
    SolutionStep("Step 3 — To invert, start with coordinate pair (a,b) and reconstruct the original vector using the basis. This yields a linear candidate inverse.", "h^{-1}(a,b)=(a+b,2a-b)"),
    SolutionStep("Step 4 — Verify both compositions: h(a+b,2a−b)=(a,b); and replacing a,b by the formulas in Step 1 yields (x,y). Hence h is bijective as well as linear.", ""),
    SolutionStep("Conclusion: h is a linear isomorphism with the displayed inverse.", ""),
  ]),
  "8.6": DetailedSolution("Find the standard matrices of f(x,y)=(x+y,2x,y) and g(a,b,c)=(a+c,b−c). Compute both compositions.", [
    SolutionStep("Step 1 — Evaluate f on e₁,e₂: f(1,0)=(1,2,0), f(0,1)=(1,0,1). Place images as columns of the 3×2 matrix.", "F=\\begin{pmatrix}1&1\\\\2&0\\\\0&1\\end{pmatrix}"),
    SolutionStep("Step 2 — Evaluate g on the three standard inputs: (1,0), (0,1), (1,−1). Build the 2×3 matrix.", "G=\\begin{pmatrix}1&0&1\\\\0&1&-1\\end{pmatrix}"),
    SolutionStep("Step 3 — For g∘f multiply GF (2×3 times 3×2). Row 1 dot columns gives 1 and 2; row 2 gives 2 and −1.", "GF=\\begin{pmatrix}1&2\\\\2&-1\\end{pmatrix}"),
    SolutionStep("Step 4 — Check directly: g(f(x,y))=g(x+y,2x,y)=(x+2y,2x−y), which matches GF. The reverse order FG has size 3×3. Multiply row by column.", "FG=\\begin{pmatrix}1&1&0\\\\2&0&2\\\\0&1&-1\\end{pmatrix}"),
    SolutionStep("Conclusion: GF represents g after f; FG represents f after g, with different domains and dimensions.", ""),
  ]),
  "8.7": DetailedSolution("Given A with rows (2,−1,3), (1,0,4) and column v=(1,2,−1), compute Av and interpret Ae₁,Ae₂,Ae₃.", [
    SolutionStep("Step 1 — A has size 2×3 and v has size 3×1, so the product exists and has size 2×1. Each output entry is one row dot v.", "A=\\begin{pmatrix}2&-1&3\\\\1&0&4\\end{pmatrix},\\quad v=\\begin{pmatrix}1\\\\2\\\\-1\\end{pmatrix}"),
    SolutionStep("Step 2 — First row: 2·1+(−1)·2+3·(−1)=2−2−3=−3. Second row: 1·1+0·2+4·(−1)=1−4=−3.", "Av=\\begin{pmatrix}-3\\\\-3\\end{pmatrix}"),
    SolutionStep("Step 3 — Multiplying by e₁=(1,0,0) selects the first column (2,1); e₂ selects (−1,0); e₃ selects (3,4). The other column weights are zero.", ""),
    SolutionStep("Step 4 — Verify using a linear combination of columns with coefficients from v: 1 times column 1, plus 2 times column 2, minus column 3.", "(2,1)+2(-1,0)-(3,4)=(-3,-3)"),
    SolutionStep("Conclusion: Av=(-3,-3); the columns are precisely the images of the standard unit vectors.", ""),
  ]),
  "8.8": DetailedSolution("For A=[[1,1],[0,2]] and B=[[0,1],[1,1]], calculate A+B, 2A, AB and BA. Determine whether multiplication commutes.", [
    SolutionStep("Step 1 — The shapes agree so add entries in corresponding positions; multiply each A entry by two for the scalar product.", "A+B=\\begin{pmatrix}1&2\\\\1&3\\end{pmatrix},\\quad 2A=\\begin{pmatrix}2&2\\\\0&4\\end{pmatrix}"),
    SolutionStep("Step 2 — AB: row 1 dot column 1 gives 1·0+1·1=1; row 1 dot column 2 gives 1+1=2. Row 2 gives 0·0+2·1=2 and 0·1+2·1=2.", "AB=\\begin{pmatrix}1&2\\\\2&2\\end{pmatrix}"),
    SolutionStep("Step 3 — BA: row 1 dot A's columns gives 0 and 2; row 2 gives 1 and 1+2=3.", "BA=\\begin{pmatrix}0&2\\\\1&3\\end{pmatrix}"),
    SolutionStep("Step 4 — Compare the top-left entries, 1 and 0. Since even a single differing entry suffices, AB≠BA.", ""),
    SolutionStep("Conclusion: both products exist but are not equal. Matrix multiplication is generally noncommutative.", ""),
  ]),
  "9.1": DetailedSolution("Let f(x,y)=(2x+y,x−y), with domain basis B=((1,1),(1,0)) and codomain basis C=((1,0),(1,1)). Find M from B to C and use it to find C-coordinates of f(3,2).", [
    SolutionStep("Step 1 — Compute images of the domain basis vectors: f(1,1)=(3,0), f(1,0)=(2,1). To express (p,q) in C, solve α(1,0)+β(1,1)=(p,q). Thus β=q and α=p−q.", "[(p,q)]_C=\\begin{pmatrix}p-q\\\\q\\end{pmatrix}"),
    SolutionStep("Step 2 — Express the images in C: (3,0) becomes (3,0), and (2,1) becomes (1,1). Place these as columns, preserving the order of B.", "M_{C\\leftarrow B}=\\begin{pmatrix}3&1\\\\0&1\\end{pmatrix}"),
    SolutionStep("Step 3 — Convert ordinary input u=(3,2) to B-coordinates. Solve a(1,1)+b(1,0)=(3,2), giving a=2,b=1. Do not feed the ordinary coordinates directly into M.", "[u]_B=\\begin{pmatrix}2\\\\1\\end{pmatrix}"),
    SolutionStep("Step 4 — Multiply the representation matrix by the coordinate column. Convert the result back to ordinary coordinates to verify.", "[f(u)]_C=\\begin{pmatrix}3&1\\\\0&1\\end{pmatrix}\\begin{pmatrix}2\\\\1\\end{pmatrix}=\\begin{pmatrix}7\\\\1\\end{pmatrix}"),
    SolutionStep("Step 5 — In C, 7(1,0)+1(1,1)=(8,1). Directly f(3,2)=(8,1), so the calculation is correct.", ""),
    SolutionStep("Conclusion: M has rows (3,1),(0,1); the desired C-coordinates are (7,1).", ""),
  ]),
  "9.2": DetailedSolution("Let A=[[1,2],[1,0]] and B=[[2,1],[0,1]]. Compute AB and BA; identify the matrix of f_A∘f_B and evaluate it at (1,2).", [
    SolutionStep("Step 1 — Compute AB by row-column multiplication. Top-left 1·2+2·0=2, top-right 1·1+2·1=3; bottom-left 2, bottom-right 1.", "AB=\\begin{pmatrix}2&3\\\\2&1\\end{pmatrix}"),
    SolutionStep("Step 2 — Compute BA: top-left 2·1+1·1=3; top-right 2·2+1·0=4; bottom row is (1,0).", "BA=\\begin{pmatrix}3&4\\\\1&0\\end{pmatrix}"),
    SolutionStep("Step 3 — The map f_A after f_B means apply B first then A, so the matrix is AB, not BA. For u=(1,2), apply B first to produce (4,2) and then A to produce (8,4).", "B\\begin{pmatrix}1\\\\2\\end{pmatrix}=\\begin{pmatrix}4\\\\2\\end{pmatrix}"),
    SolutionStep("Step 4 — Multiply AB directly by u: first result 2+6=8; second 2+2=4. This verifies the representation.", "AB\\begin{pmatrix}1\\\\2\\end{pmatrix}=\\begin{pmatrix}8\\\\4\\end{pmatrix}"),
    SolutionStep("Conclusion: f_A∘f_B has matrix AB and sends (1,2) to (8,4); BA represents the reverse composition.", ""),
  ]),
  "9.3": DetailedSolution("An operator f(x,y)=(3x,y) has standard matrix A=diag(3,1). Find its matrix in B=((1,1),(0,1)).", [
    SolutionStep("Step 1 — Compute f(b₁)=(3,1) and f(b₂)=(0,1). Express arbitrary (p,q) in B: α(1,1)+β(0,1)=(α,α+β)=(p,q), so α=p, β=q−p.", "[(p,q)]_B=\\begin{pmatrix}p\\\\q-p\\end{pmatrix}"),
    SolutionStep("Step 2 — The first image has B-coordinates (3,1−3)=(3,−2); the second (0,1). Arrange them as columns.", "M_{B\\leftarrow B}(f)=\\begin{pmatrix}3&0\\\\-2&1\\end{pmatrix}"),
    SolutionStep("Step 3 — Verify with change-of-basis formula. P has columns b₁,b₂, and its inverse changes ordinary coordinates to B.", "P=\\begin{pmatrix}1&0\\\\1&1\\end{pmatrix},\\quad P^{-1}=\\begin{pmatrix}1&0\\\\-1&1\\end{pmatrix}"),
    SolutionStep("Step 4 — Compute AP=[[3,0],[1,1]], then left-multiply by P⁻¹. The result is the same matrix. The order P⁻¹AP is important: convert into standard coordinates, apply A, convert back.", "P^{-1}AP=\\begin{pmatrix}3&0\\\\-2&1\\end{pmatrix}"),
    SolutionStep("Conclusion: the matrix changes with coordinates, not the linear map itself.", ""),
  ]),
  "9.4": DetailedSolution("For B=((2,1),(1,1)), construct the basis-change matrix and its inverse, then find B-coordinates of (7,4).", [
    SolutionStep("Step 1 — Put basis vectors as columns of P. Its determinant is 2·1−1·1=1, which is nonzero, confirming a basis and invertibility.", "P=\\begin{pmatrix}2&1\\\\1&1\\end{pmatrix},\\quad\\det P=1"),
    SolutionStep("Step 2 — Use the 2×2 inverse rule: interchange diagonal entries, negate off-diagonal entries, divide by the determinant.", "P^{-1}=\\frac11\\begin{pmatrix}1&-1\\\\-1&2\\end{pmatrix}"),
    SolutionStep("Step 3 — Multiply P⁻¹ by ordinary coordinates (7,4). First component 7−4=3; second −7+8=1.", "[(7,4)]_B=P^{-1}\\begin{pmatrix}7\\\\4\\end{pmatrix}=\\begin{pmatrix}3\\\\1\\end{pmatrix}"),
    SolutionStep("Step 4 — Check by reconstructing the original vector: 3(2,1)+1(1,1)=(6,3)+(1,1)=(7,4). Also P P⁻¹=I by direct multiplication.", ""),
    SolutionStep("Conclusion: P maps B-coordinates into standard coordinates; P⁻¹ maps in the opposite direction; the desired coordinate vector is (3,1).", ""),
  ]),
  "9.5": DetailedSolution("Let f:ℝ→ℝ² send t↦(t,2t) and g:ℝ²→ℝ send (x,y)↦x. Verify g∘f=id and prove what this implies for injectivity and surjectivity.", [
    SolutionStep("Step 1 — Compose the maps: f(t)=(t,2t); then g sends that to t. Hence g∘f equals the identity on ℝ.", "(g\\circ f)(t)=g(t,2t)=t"),
    SolutionStep("Step 2 — Prove injectivity of f abstractly. Assume f(u)=f(v). Apply g to both sides, using g∘f=id to simplify. The resulting equality is u=v.", "g(f(u))=g(f(v))\\Rightarrow u=v"),
    SolutionStep("Step 3 — Prove surjectivity of g: choose arbitrary target t∈ℝ; use f(t)=(t,2t) as a preimage. Its g-output is t by the identity relation.", "g(f(t))=t"),
    SolutionStep("Step 4 — Check what is not guaranteed. f is not surjective onto ℝ² because (0,1) is not of the form (t,2t). g is not injective because g(1,0)=g(1,2)=1 although the inputs differ.", ""),
    SolutionStep("Conclusion: the left inverse relation forces f injective and g surjective, but need not make either map bijective.", ""),
  ]),
  "9.6": DetailedSolution("Suppose M' = QMP with invertible P and Q. Prove M' invertible exactly when M is invertible. Illustrate using M=[[1,2],[0,1]], P=[[2,0],[0,1]], Q=I.", [
    SolutionStep("Step 1 — If M is invertible, propose N=P⁻¹M⁻¹Q⁻¹. Verify by multiplying M'N and associating the inverse pairs in their correct order.", "M'N=QMPP^{-1}M^{-1}Q^{-1}=I"),
    SolutionStep("Step 2 — Verify the other direction of multiplication, not assuming commutativity: N M'=P⁻¹M⁻¹Q⁻¹QMP=I. Thus N is the inverse.", "(QMP)^{-1}=P^{-1}M^{-1}Q^{-1}"),
    SolutionStep("Step 3 — Conversely if M' is invertible, solve M=Q⁻¹M'P⁻¹. Every factor on the right is invertible, so M is invertible with inverse PM'⁻¹Q.", ""),
    SolutionStep("Step 4 — In the example Q=I and MP=[[2,2],[0,1]]. Its determinant is 2, nonzero. M⁻¹=[[1,−2],[0,1]] and P⁻¹=diag(1/2,1), so the inverse of MP is [[1/2,−1],[0,1]].", "\\begin{pmatrix}2&2\\\\0&1\\end{pmatrix}^{-1}=\\begin{pmatrix}1/2&-1\\\\0&1\\end{pmatrix}"),
    SolutionStep("Conclusion: changing bases multiplies by invertible matrices, so it cannot change whether a map is invertible.", ""),
  ]),
  "10.1": DetailedSolution("For f:ℝ³→ℝ², f(x,y,z)=(x+2y−z,2x+4y−2z), find its standard matrix, kernel basis and image basis, and verify rank–nullity.", [
    SolutionStep("Step 1 — Evaluate on standard input vectors: f(e₁)=(1,2), f(e₂)=(2,4), f(e₃)=(-1,-2). Use these images as columns.", "A=\\begin{pmatrix}1&2&-1\\\\2&4&-2\\end{pmatrix}"),
    SolutionStep("Step 2 — Solve Ax=0 by subtracting twice row 1 from row 2. The second row becomes zero. The remaining equation is x+2y−z=0, so x=−2y+z.", "A\\sim\\begin{pmatrix}1&2&-1\\\\0&0&0\\end{pmatrix}"),
    SolutionStep("Step 3 — Let y=s,z=t and split into direction vectors. These are independent because their y and z coordinates form the standard coordinate directions.", "(x,y,z)=s(-2,1,0)+t(1,0,1)"),
    SolutionStep("Step 4 — The single pivot is in column 1; take that original column (1,2) as an image basis. The other original columns are respectively 2 and −1 times it. Thus rank=1 and nullity=2.", "\\operatorname{im}f=\\operatorname{span}\\{(1,2)\\}"),
    SolutionStep("Step 5 — Check rank–nullity: 2+1=3, the dimension of ℝ³. Neither injectivity nor surjectivity holds, because the kernel is nontrivial and the image is only a line in ℝ².", ""),
    SolutionStep("Conclusion: kernel basis {(-2,1,0),(1,0,1)}, image basis {(1,2)}, dimensions 2 and 1.", ""),
  ]),
  "10.2": DetailedSolution("Find the matrix of f with standard matrix A=[[4,1],[1,4]] in basis B=((1,1),(1,−1)); verify using the basis-change formula.", [
    SolutionStep("Step 1 — Evaluate f on both basis vectors. A(1,1)=(5,5)=5b₁, and A(1,−1)=(3,−3)=3b₂. Thus their coordinates are (5,0) and (0,3).", "M_{B\\leftarrow B}=\\begin{pmatrix}5&0\\\\0&3\\end{pmatrix}"),
    SolutionStep("Step 2 — Build P with the basis columns, then compute its inverse. The determinant of P is −2, so the basis is valid.", "P=\\begin{pmatrix}1&1\\\\1&-1\\end{pmatrix},\\quad P^{-1}=\\frac12\\begin{pmatrix}1&1\\\\1&-1\\end{pmatrix}"),
    SolutionStep("Step 3 — Multiply A by P first. This yields precisely the ordinary-coordinate images of the basis vectors.", "AP=\\begin{pmatrix}5&3\\\\5&-3\\end{pmatrix}"),
    SolutionStep("Step 4 — Premultiply by P⁻¹: the top row gives (10,0)/2; bottom gives (0,6)/2. This equals the matrix found from basis images.", "P^{-1}AP=\\frac12\\begin{pmatrix}10&0\\\\0&6\\end{pmatrix}=\\begin{pmatrix}5&0\\\\0&3\\end{pmatrix}"),
    SolutionStep("Conclusion: both methods give the same diagonal representation matrix, with diagonal entries 5 and 3.", ""),
  ]),
  "10.3": DetailedSolution("For g:ℝ²→ℝ², g(x,y)=(3x+y,6x+2y), determine rank, nullity, kernel and image.", [
    SolutionStep("Step 1 — Construct the standard matrix from coefficients. The second row is twice the first; eliminate it by subtracting 2R₁ from R₂.", "A=\\begin{pmatrix}3&1\\\\6&2\\end{pmatrix}\\sim\\begin{pmatrix}3&1\\\\0&0\\end{pmatrix}"),
    SolutionStep("Step 2 — There is one pivot and one free variable. Rank=1 and nullity=1. To obtain the kernel, solve 3x+y=0. Let x=t and then y=−3t.", "\\ker g=\\{t(1,-3):t\\in\\mathbb R\\}"),
    SolutionStep("Step 3 — The original pivot column is (3,6). The other column (1,2) is one third of it; both span the same line. We may choose (1,2) as the simpler image basis.", "\\operatorname{im}g=\\operatorname{span}\\{(1,2)\\}"),
    SolutionStep("Step 4 — Rank plus nullity is 1+1=2, matching the domain dimension. A nontrivial kernel prevents injectivity and rank smaller than codomain dimension prevents surjectivity.", ""),
    SolutionStep("Conclusion: rank 1, nullity 1, kernel basis {(1,−3)}, image basis {(1,2)}.", ""),
  ]),
  "10.4": DetailedSolution("For A=[[0,1],[0,0]] and B=[[0,0],[1,0]], compare (A+B)² with A²+2AB+B² and explain the result.", [
    SolutionStep("Step 1 — Add first: A+B=[[0,1],[1,0]]. Multiply this matrix by itself: the diagonal dot products are 1, and off-diagonal entries are 0.", "(A+B)^2=\\begin{pmatrix}1&0\\\\0&1\\end{pmatrix}"),
    SolutionStep("Step 2 — Multiply A by itself and B by itself; both give the zero matrix. Compute AB and BA separately.", "AB=\\begin{pmatrix}1&0\\\\0&0\\end{pmatrix},\\quad BA=\\begin{pmatrix}0&0\\\\0&1\\end{pmatrix}"),
    SolutionStep("Step 3 — The scalar-style expression A²+2AB+B² equals 2AB, or [[2,0],[0,0]], which differs from the identity found in Step 1.", "A^2+2AB+B^2=\\begin{pmatrix}2&0\\\\0&0\\end{pmatrix}\\ne I"),
    SolutionStep("Step 4 — Distributivity gives the correct expansion; because AB and BA are different here, they cannot be combined into 2AB. Their actual sum equals I.", "(A+B)^2=A^2+AB+BA+B^2"),
    SolutionStep("Conclusion: the familiar scalar square identity requires AB=BA; it is not generally valid for matrices.", ""),
  ]),
  "10.5": DetailedSolution("Let f(x,y)=(x−y,2y,x+y), and g(a,b,c)=(a+b,c−a). Construct the standard matrices and compute g∘f.", [
    SolutionStep("Step 1 — f maps ℝ² to ℝ³, so F is 3×2; coefficient rows are (1,−1),(0,2),(1,1). g maps ℝ³ to ℝ², so G is 2×3 with rows (1,1,0),(−1,0,1).", "F=\\begin{pmatrix}1&-1\\\\0&2\\\\1&1\\end{pmatrix},\\quad G=\\begin{pmatrix}1&1&0\\\\-1&0&1\\end{pmatrix}"),
    SolutionStep("Step 2 — Multiply GF (2×3 times 3×2). Row 1 and column 1 give 1+0=1; row 1 and column 2 give −1+2=1. Row 2 and column 1 give −1+1=0; row 2 and column 2 give 1+1=2.", "GF=\\begin{pmatrix}1&1\\\\0&2\\end{pmatrix}"),
    SolutionStep("Step 3 — Check directly: substitute f's three outputs into g. The first is (x−y)+2y=x+y. The second is (x+y)−(x−y)=2y.", "(g\\circ f)(x,y)=(x+y,2y)"),
    SolutionStep("Step 4 — Test on input (3,1): f yields (2,2,4); g then gives (4,2). GF times (3,1) also equals (4,2).", ""),
    SolutionStep("Conclusion: the composition matrix is [[1,1],[0,2]] and its domain and codomain both have dimension two.", ""),
  ]),
  "10.6": DetailedSolution("Solve the homogeneous system x+2y−z=0, 2x+4y−2z=0. Find a basis and dimension of the solution space.", [
    SolutionStep("Step 1 — Write the augmented matrix with zero right-hand side. The second row is twice the first, so perform R₂←R₂−2R₁.", "\\left(\\begin{array}{ccc|c}1&2&-1&0\\\\2&4&-2&0\\end{array}\\right)\\sim\\left(\\begin{array}{ccc|c}1&2&-1&0\\\\0&0&0&0\\end{array}\\right)"),
    SolutionStep("Step 2 — Only x is a pivot variable; y and z are free. Let y=s and z=t. Solve the remaining equation x=−2s+t.", "(x,y,z)=(-2s+t,s,t)"),
    SolutionStep("Step 3 — Split by the free parameters. This gives two candidate basis vectors, each corresponding to setting one free variable to one and the other to zero.", "(x,y,z)=s(-2,1,0)+t(1,0,1)"),
    SolutionStep("Step 4 — Verify each vector satisfies the original equations: for (-2,1,0), first equation −2+2=0, second −4+4=0; for (1,0,1), first 1−1=0, second 2−2=0. Independence follows from the y and z coordinates forcing s=t=0.", ""),
    SolutionStep("Conclusion: the solution set is the span of (-2,1,0) and (1,0,1); these form a basis and its dimension is 2.", ""),
  ]),
};
const Map<String,List<String>> generalProblems = {
  "1.1": ["Let A mean 4 is even and B mean 4 is prime. Find the truth values of A, B, A∧B and A∨B.", "Can an inclusive OR be true when both inputs are true? Does agreement in only some truth-table rows establish equivalence?"],
  "1.2": ["Write the contrapositive of “if an integer is divisible by 4, then it is even.”", "Is the converse of that claim always true? Give a counterexample."],
  "1.3": ["Express 8 and 9 in the defining forms for even and odd integers.", "Does checking a few natural numbers prove a universal primality claim? Test n²+n+41."],
  "1.4": ["A-card rule: every A has a 2 on its reverse. What happens when its reverse is 2 or 7?", "If a card shows 2, must the reverse be A? What about a non-A card with 7?"],
  "1.5": ["Give a witness proving every integer has a larger integer.", "Can one fixed integer be larger than every integer?"],
  "1.6": ["Classify A∨¬A and A∧¬A.", "Is A⇒B a tautology?"],
  "2.1": ["Given A={1,2}, B={2,3}, universe {1,2,3,4}, calculate union, intersection and A's complement.", "Does complement depend on the universe? Must two nonempty sets intersect?"],
  "2.2": ["Negate x≥3.", "Is x≤3 its negation? Test equality."],
  "2.3": ["A={1,2}, B={2,3}. Give a witness that the intersection is nonempty.", "Can a universal implication over an empty set be true?"],
  "2.4": ["List every element of the power set of {a,b}.", "Is the power set of ∅ empty? Does taking power sets commute with unions?"],
  "2.5": ["Classify f:ℝ→ℝ, f(x)=2x+3 as injective/surjective/bijective.", "What changes for x² on ℝ, or on nonnegative reals?"],
  "2.6": ["For f(x)=x+1, g(x)=2x, compute g(f(3)).", "Does f(g(3)) give the same output?"],
  "3.1": ["Identify the basic relation properties of ≤ on integers, and of equality.", "Does antisymmetric mean that distinct elements cannot be related at all?"],
  "3.2": ["Which of 1,4,7,−2 lie in the same equivalence class modulo 3?", "Can equivalence classes partially overlap? What about a symmetric nontransitive relation?"],
  "3.3": ["What are the two parts of a proof by induction? Explain with the domino analogy.", "What happens when the induction step works but the base case is missing?"],
  "3.4": ["Show that 3 divides 12, and identify two divisors of 6.", "Are 2 and 3 comparable by divisibility? What happens on negative integers?"],
  "3.5": ["Compare (1,2) and (3,5) coordinatewise.", "Are (1,5) and (3,2) comparable?"],
  "3.6": ["Give an inequality comparing 2ⁿ with n for positive n.", "What happens to an inequality when multiplying it by −1?"],
  "4.1": ["Generate the first four terms of a₀=3, aₙ₊₁=aₙ+2 and guess an explicit formula.", "Does a two-step recurrence determine a sequence from only one starting value?"],
  "4.2": ["Give an enumeration of all integers.", "Is every infinite set countable?"],
  "4.3": ["Compute the first seven Fibonacci numbers with F₀=0,F₁=1.", "Why does the starting index matter for Fibonacci identities?"],
  "4.4": ["Compare cardinalities of a two-element set and its power set.", "Can an infinite set have equal cardinality to one of its proper subsets?"],
  "4.5": ["A function is 5 only at indices 2 and 9, zero elsewhere. Find its support.", "Is a function equal to 1 at every even index finitely supported?"],
  "4.6": ["Explain a valid induction step for the sum formula.", "Why is the overlap argument invalid when an overlap is empty?"],
  "5.1": ["Check identity and inverse in the additive group of integers.", "Do natural numbers under addition form a group? Can zero be included in the multiplicative group of reals?"],
  "5.2": ["Choose two of five people as a committee, then as president and vice-president. Compare counts.", "Can we always divide an ordered count by two when repetitions are allowed?"],
  "5.3": ["Are even integers an additive subgroup of integers?", "Does closure under addition suffice for a subgroup? Test nonnegative integers."],
  "5.4": ["In ℤ/6ℤ, show that the residue 5 has a multiplicative inverse.", "Is ℤ/6ℤ a field? Find nonzero zero divisors."],
  "5.5": ["Give an example of order compatibility in the real field.", "Can ℂ be an ordered field with i²=−1?"],
  "5.6": ["How many four-position PINs exist if leading zeros are allowed?", "How many four-digit numbers exist if leading zero is prohibited? What does exactly two distinct digits mean?"],
  "5.7": ["Select an unordered team of three from eight people.", "When a leader is chosen too, is the count the same? What about equal-sized unlabeled teams?"],
  "6.1": ["List the partitions of {a,b,c} into two nonempty unlabeled blocks.", "Is S(3,4) zero? What is S(0,0)?"],
  "6.2": ["Check Euclid's prime-divisibility lemma for 7 and 21·5.", "Can we replace the prime by a composite number? Test 6 and 2·3."],
  "6.3": ["For a partition of four objects into two blocks, what possibilities exist for a distinguished object?", "In the recurrence, how many existing blocks can receive the distinguished object?"],
  "6.4": ["In a class of 30, 18 study Java, 12 Python, 5 both. Find the union count.", "Why is 18+12 incorrect for the union?"],
  "6.5": ["Give a derangement of two objects and count derangements of three.", "Can the identity on one object be a derangement? What about zero objects?"],
  "6.6": ["Convert binary 1011 to decimal.", "Is digit 2 allowed in binary? Do leading zeros change numerical value?"],
  "7.1": ["Find the real part, imaginary part, conjugate and modulus of 3+4i.", "Can zero be inverted? Does it have a unique argument?"],
  "7.2": ["Show why {(t,2t):t∈ℝ} is a subspace of the plane.", "Is {(t,2t+1):t∈ℝ} a subspace? Is the union of two distinct lines always a subspace?"],
  "7.3": ["Solve z²=−1 in ℂ.", "Does z²=0 have two distinct roots?"],
  "7.4": ["Find the span of (1,0),(0,1), and compare the span of (1,2) alone.", "Must a generating set contain zero for its span to contain zero?"],
  "7.5": ["Show that (1,0),(0,1) are independent.", "Can a list containing zero or two proportional vectors be independent?"],
  "7.6": ["Give a standard basis and its dimension for ℝ².", "Is every spanning set a basis? Is the empty set a basis of the zero space?"],
  "8.1": ["Give the standard coordinate vector of p=2−x+3x².", "Do coordinates stay identical in different bases?"],
  "8.2": ["Find kernel and image of f(x,y)=(x,0).", "Does every image equal its codomain? Does a nontrivial kernel prevent injectivity?"],
  "8.3": ["Describe how the x-axis and y-axis give a direct sum of the plane.", "Is their union a subspace? Can two identical nonzero subspaces form a direct sum?"],
  "8.4": ["Is f(x,y)=(2x+y,−y) linear?", "Is a zero-preserving function automatically linear? Test x² and x+1."],
  "8.5": ["Give a linear isomorphism between P₁ and ℝ².", "Can ℝ² and ℝ³ be linearly isomorphic just because both are infinite?"],
  "8.6": ["Find the columns of the standard matrix of f(x,y)=(x+2y,3x−y).", "May we write the basis images as rows rather than columns?"],
  "8.7": ["What happens when a 2×3 matrix acts on a three-coordinate vector?", "Can it multiply a two-coordinate column vector?"],
  "8.8": ["How do addition and multiplication of matrices differ?", "Do square matrices necessarily commute? Can rectangular product dimensions differ by order?"],
  "9.1": ["Can the identity map have a nonidentity representation if different input/output bases are used?", "Can a rectangular linear map use the same basis on both sides?"],
  "9.2": ["Compose doubling f(t)=2t with g(t)=(t,3t).", "Does the order of composition correspond to reversing matrix multiplication?"],
  "9.3": ["What is the representation of the operator that doubles both coordinates in any basis?", "Must every operator retain its standard matrix under a change of basis?"],
  "9.4": ["In basis B=((1,0),(1,1)), what ordinary vector has B-coordinates (2,3)?", "Can dependent proposed basis vectors define an invertible basis-change matrix?"],
  "9.5": ["For f(t)=(t,0) and g(x,y)=x, calculate g∘f.", "Does one-sided invertibility in unequal dimensions imply both maps are bijective?"],
  "9.6": ["Does the identity map remain invertible in any two bases?", "Can changing coordinates turn a singular map into an invertible one?"],
  "10.1": ["For f(x,y)=(x,0), identify kernel and image dimensions.", "Does a zero map have a zero-dimensional kernel?"],
  "10.2": ["What is the matrix of the operator 3I under any basis change?", "Can we reverse P and P⁻¹ in the basis-change formula?"],
  "10.3": ["A 3×4 matrix has two pivots. Find rank and nullity.", "Can we count nonzero original rows to determine rank?"],
  "10.4": ["For diagonal matrices A and B, does the scalar square identity hold?", "Give two square matrices for which AB≠BA."],
  "10.5": ["What dimensions do matrices for maps ℝ²→ℝ³ and ℝ³→ℝ have?", "Can those matrices be multiplied in both orders?"],
  "10.6": ["Why does x+y+z=0 have infinitely many solutions?", "Does every homogeneous system have a nonzero solution?"],
};
const Map<String,List<List<String>>> workedTruthTables = {
  '1.1': [["A","B","A∨B","¬(A∨B)","¬A","¬B","¬A∧¬B"],["1","1","1","0","0","0","0"],["1","0","1","0","0","1","0"],["0","1","1","0","1","0","0"],["0","0","0","1","1","1","1"]],
  '1.6': [["A","B","C","A⇒B","B⇒C","A⇒C","Formula"],["1","1","1","1","1","1","1"],["1","1","0","1","0","0","1"],["1","0","1","0","1","1","1"],["1","0","0","0","1","0","1"],["0","1","1","1","1","1","1"],["0","1","0","1","0","1","1"],["0","0","1","1","1","1","1"],["0","0","0","1","1","1","1"]],
};

import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart' as tex;
import 'package:shared_preferences/shared_preferences.dart';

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
    home: const ReadingScreen(),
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

class ReadingScreen extends StatefulWidget {
  const ReadingScreen({super.key});
  @override
  State<ReadingScreen> createState() => _ReadingScreenState();
}

class _ReadingScreenState extends State<ReadingScreen> with WidgetsBindingObserver {
  static const blue = Color(0xff38bdf8);
  static const progressKey = 'reader.progress.v2';
  static const marksKey = 'reader.unclear.v2';
  // A transparent reading-time estimate, rather than a mastery score.
  static final fullSeconds = ([
    ...sheets.expand((s) => s.topics).map((t) => t.body),
    ...workedExamples.values.expand((e) => e.take(3)),
    ...actualExercises.values,
    ...extraTheory.values.expand((t) => t),
    ...generalFallback.values, ...targetedFallback.values,
  ].fold<int>(0, (n, t) => n + t.trim().split(RegExp(r'\s+')).length) / 180 * 60).ceil();
  final ScrollController _scroll = ScrollController();
  final ValueNotifier<double> _progress = ValueNotifier(0);
  final ValueNotifier<int> _remaining = ValueNotifier(fullSeconds);
  late final List<GlobalKey> _sheetKeys = List.generate(sheets.length, (_) => GlobalKey());
  final Map<String, List<List<int>>> _marks = {};
  SharedPreferences? _prefs;
  Timer? _saveTimer, _countdown;
  bool _restoring = true, _scheduled = false, _active = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scroll.addListener(_updateProgress);
    _load();
    _countdown = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_active && !_restoring && _remaining.value > 0) _remaining.value--;
    });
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
    setState(() {});
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_scroll.hasClients) _scroll.jumpTo(saved * _scroll.position.maxScrollExtent);
      _restoring = false;
      _progress.value = saved;
      _remaining.value = (fullSeconds * (1 - saved)).ceil();
      _updateProgress();
    });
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
    _active = state == AppLifecycleState.resumed;
    if (!_active) _saveProgress();
  }

  void _updateProgress() {
    if (!mounted || !_scroll.hasClients || _restoring) return;
    final p = _scroll.position;
    if (!p.hasContentDimensions) return;
    final extent = p.maxScrollExtent - p.minScrollExtent;
    final next = extent <= 0 ? 1.0 : ((p.pixels - p.minScrollExtent) / extent).clamp(0.0, 1.0).toDouble();
    if ((next - _progress.value).abs() < 0.0000001) return;
    _progress.value = next;
    _remaining.value = (fullSeconds * (1 - next)).ceil();
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 350), _saveProgress);
  }
  void _scheduleUpdate() {
    if (_scheduled) return;
    _scheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      _updateProgress();
    });
  }
  void _jump(int index) {
    final context = _sheetKeys[index].currentContext;
    if (context == null) return;
    Scrollable.ensureVisible(context, duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOut, alignment: 0);
  }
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
    _countdown?.cancel();
    _saveProgress();
    _scroll.removeListener(_updateProgress);
    _scroll.dispose();
    _progress.dispose();
    _remaining.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final background = dark ? Colors.black : Colors.white;
    final ink = dark ? const Color(0xffeeeeee) : const Color(0xff152332);
    final accent = dark ? blue : const Color(0xff0369a1);
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Stack(children: [
          Positioned.fill(
            child: NotificationListener<ScrollMetricsNotification>(
              onNotification: (_) { _scheduleUpdate(); return false; },
              child: SingleChildScrollView(
                controller: _scroll,
                padding: const EdgeInsets.fromLTRB(17, 26, 83, 28),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      for (var i = 0; i < sheets.length; i++) ...[
                        Container(
                          key: _sheetKeys[i],
                          padding: const EdgeInsets.only(bottom: 15, top: 8),
                          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: accent.withValues(alpha: .45)))),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('ÜBUNGSBLATT ${i+1}', style: TextStyle(color: ink,
                              fontWeight: FontWeight.w800, letterSpacing: 1.0, fontSize: 12)),
                            const SizedBox(height: 8),
                            Text(sheets[i].title, style: TextStyle(color: ink, fontSize: 25, fontWeight: FontWeight.w800)),
                          ]),
                        ),
                        for (var j = 0; j < sheets[i].topics.length; j++)
                          _TopicView(topic: sheets[i].topics[j], number: '${i+1}.${j+1}',
                            marks: _marks, onMark: _editMark, onFormula: _toggleFormula),
                        const SizedBox(height: 30),
                      ],
                      Icon(Icons.flag_rounded, color: accent, size: 32),
                      const SizedBox(height: 12),
                      Text('Reading complete', textAlign: TextAlign.center, style: TextStyle(color: ink, fontWeight: FontWeight.w700)),
                    ]),
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(child: Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.only(right: 6),
              child: ValueListenableBuilder<double>(
                valueListenable: _progress,
                builder: (context, progress, _) => ValueListenableBuilder<int>(
                  valueListenable: _remaining,
                  builder: (context, remaining, _) {
                    final done = progress >= 0.999999;
                    final percent = done ? 100 : (progress * 100).floor();
                    final color = done ? const Color(0xff34d399) : accent;
                    final time = '${remaining ~/ 60}:${(remaining % 60).toString().padLeft(2, '0')}';
                    final encouragement = done ? 'Amazing!' : percent >= 90 ? 'So close!' :
                      percent >= 75 ? 'Keep going!' : percent >= 50 ? 'Halfway!' :
                      percent >= 25 ? 'Nice work!' : 'You got this!';
                    final warning = !done && remaining == 0 ? 'Time estimate elapsed' :
                      !done && remaining <= 120 ? 'Under 2 min' : !done && remaining <= 300 ? 'Under 5 min' : '';
                    return Container(
                      width: 72,
                      height: 280,
                      color: background,
                      padding: const EdgeInsets.only(top: 110),
                      child: Column(mainAxisSize: MainAxisSize.max, children: [
                        PopupMenuButton<int>(
                          tooltip: 'Jump to a sheet',
                          onSelected: _jump,
                          itemBuilder: (_) => List.generate(sheets.length, (i) =>
                            PopupMenuItem(value: i, child: Text('Blatt ${i+1} · ${sheets[i].title}'))),
                          child: Semantics(
                            label: 'Reading position, $percent percent',
                            child: SizedBox(height: 60, width: 60, child: Stack(alignment: Alignment.center, children: [
                              SizedBox.expand(child: CircularProgressIndicator(
                                value: progress, strokeWidth: 4.5, strokeCap: StrokeCap.round,
                                backgroundColor: accent.withValues(alpha: .18),
                                valueColor: AlwaysStoppedAnimation(color),
                              )),
                              Text('$percent%', style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 15)),
                            ])),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(done ? '00:00' : time, style: TextStyle(color: ink, fontSize: 14, fontWeight: FontWeight.w700)),
                        Text('est. left', style: TextStyle(color: ink.withValues(alpha: .55), fontSize: 10)),
                        const SizedBox(height: 5),
                        Text(encouragement, textAlign: TextAlign.center, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600)),
                        if (warning.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 5), child: Text(warning,
                          textAlign: TextAlign.center, style: const TextStyle(color: Color(0xffd97706), fontSize: 10))),
                      ]),
                    );
                  },
                ),
              ),
            ),
          )),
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
    ? (dark ? const Color(0xffffdf7e) : const Color(0xff785400))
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
          border: Border.all(width: 1.5, color: color),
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
          actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
        );
      }),
    );
  }

  Widget _glossary(BuildContext context, List<String> terms, Color color) {
    if (terms.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Wrap(spacing: 5, runSpacing: 0, children: [
        for (final term in terms.take(3))
          ActionChip(
            label: Text(term, style: const TextStyle(fontSize: 11)),
            side: BorderSide(color: color.withValues(alpha: .55)),
            visualDensity: VisualDensity.compact,
            onPressed: () => _showDefinitions(context, terms, single: term),
          ),
        ActionChip(
          label: Text('All definitions (' + terms.length.toString() + ')', style: const TextStyle(fontSize: 11)),
          side: BorderSide(color: color.withValues(alpha: .55)),
          visualDensity: VisualDensity.compact,
          onPressed: () => _showDefinitions(context, terms),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? const Color(0xffeeeeee) : const Color(0xff152332);
    final general = theoryColor(false, dark);
    final target = theoryColor(true, dark);
    final orange = dark ? const Color(0xffffb86b) : const Color(0xffa84406);
    final red = dark ? const Color(0xffff8989) : const Color(0xffb91c1c);
    final paragraphs = topic.body.split('\n\n');
    final examples = workedExamples[number]!;
    final extra = extraTheory[number];
    final exercise = actualExercises[number]!;
    final originalKey = number == '8.2' ? '8.2:aligned' : number;
    final textForTerms = [topic.title, topic.body, ...examples.take(3), ...?extra].join(' ');
    final terms = glossaryMatchers.entries
        .where((entry) => entry.value.hasMatch(textForTerms))
        .map((entry) => entry.key).toList()
      ..sort((a,b) {
        if (a == 'cardinality') return -1;
        if (b == 'cardinality') return 1;
        return b.length.compareTo(a.length);
      });
    return Padding(
      padding: const EdgeInsets.only(top: 23, bottom: 4),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(number, style: TextStyle(color: ink, fontWeight: FontWeight.w700, letterSpacing: 1.0)),
        const SizedBox(height: 5),
        Text(topic.title, style: TextStyle(fontSize: 21, fontWeight: FontWeight.w700, color: ink)),
        const SizedBox(height: 10),
        _glossary(context, terms, general),
        for (var p=0; p<paragraphs.length; p++)
          if (!_targetParagraph(number,p))
            _block('$originalKey:p$p', 'GENERAL THEORY / DEFINITION', paragraphs[p], general, dark),
        if (extra != null) _block('$number:extra0', 'GENERAL THEORY / PREREQUISITE', extra[0], general, dark),
        if (extra == null && !paragraphs.asMap().keys.any((p) => !_targetParagraph(number,p)))
          _block('$number:generalFallback', 'GENERAL THEORY / DEFINITION', generalFallback[number] ?? glossary[terms.isNotEmpty ? terms.first : 'statement']!, general, dark),
        for (var i=0; i<(formulae[number]?.length ?? 0); i++)
          if (!_targetFormulae.contains('$number:$i'))
            Padding(padding: const EdgeInsets.only(bottom: 12), child: _Formula(
              expression: formulae[number]![i], target: false, marked: marks.containsKey('$number:f$i'),
              onTap: () => onFormula('$number:f$i'))),
        _block('$number:example0', 'EXAMPLE', examples[0], orange, dark),
        _block('$number:example1', 'EXCEPTION / COUNTEREXAMPLE', examples[1], orange, dark),
        for (var p=0; p<paragraphs.length; p++)
          if (_targetParagraph(number,p))
            _block('$originalKey:p$p', 'TARGETED THEORY / METHOD', paragraphs[p], target, dark),
        if (extra != null) _block('$number:extra1', 'TARGETED THEORY / METHOD', extra[1], target, dark),
        if (extra == null && !paragraphs.asMap().keys.any((p) => _targetParagraph(number,p)))
          _block('$number:methodFallback', 'TARGETED THEORY / METHOD', targetedFallback[number] ?? 'Apply the relevant definition to arbitrary objects before substituting particular values. Check counterexamples separately.', target, dark),
        for (var i=0; i<(formulae[number]?.length ?? 0); i++)
          if (_targetFormulae.contains('$number:$i'))
            Padding(padding: const EdgeInsets.only(bottom: 12), child: _Formula(
              expression: formulae[number]![i], target: true, marked: marks.containsKey('$number:f$i'),
              onTap: () => onFormula('$number:f$i'))),
        _block('$number:example2', 'WORKED EXAMPLE', examples[2], orange, dark),
        Padding(padding: const EdgeInsets.only(bottom: 16), child: _Formula(
          expression: examples[3], target: false, overrideColor: orange,
          marked: marks.containsKey('$number:exFormula'), onTap: () => onFormula('$number:exFormula'))),
        if (tables[number] != null) _TheoryTable(data: tables[number]!),
        if (number == '7.1') const _ComplexPlane(),
        const SizedBox(height: 8),
        _block('$number:exercise', 'ORIGINAL WORKSHEET · AUFGABE ' + number.split('.').last,
          exercise.replaceAllMapped(RegExp(r'\s+\((\d+)\)'), (m) => '\n\n(' + m[1]! + ')'), red, dark),
        Divider(color: ink.withValues(alpha: .14), height: 20),
      ]),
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
        decoration: BoxDecoration(color: marked ? color.withValues(alpha: .16) : null, border: Border.all(width: 1.5, color: color), borderRadius: BorderRadius.circular(12)),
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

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
  static final fullSeconds = (sheets.expand((s) => s.topics)
    .fold<int>(0, (n, t) => n + t.body.trim().split(RegExp(r'\s+')).length) / 180 * 60).ceil();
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
                            Text('ÜBUNGSBLATT ${i+1}', style: TextStyle(color: accent,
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
    ? (dark ? const Color(0xffff9a9a) : const Color(0xffb91c1c))
    : (dark ? const Color(0xff8acbff) : const Color(0xff075985));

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
        style: TextStyle(backgroundColor: dark ? const Color(0xff715300) : const Color(0xffffe38a), color: dark ? Colors.white : ink)));
      offset = end;
    }
    if (offset < paragraph.length) spans.add(TextSpan(text: paragraph.substring(offset)));
    return TextSpan(children: spans, style: TextStyle(color: ink, fontSize: 16, height: 1.65));
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? const Color(0xffeeeeee) : const Color(0xff152332);
    final accent = dark ? const Color(0xff38bdf8) : const Color(0xff0369a1);
    final paragraphs = topic.body.split('\n\n');
    return Padding(
      padding: const EdgeInsets.only(top: 23, bottom: 4),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(number, style: TextStyle(color: accent, fontWeight: FontWeight.w700, letterSpacing: 1.0)),
        const SizedBox(height: 5),
        Text(topic.title, style: TextStyle(fontSize: 21, fontWeight: FontWeight.w700, color: ink)),
        const SizedBox(height: 11),
        for (var p=0; p<paragraphs.length; p++)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Container(
              padding: const EdgeInsets.only(left: 10),
              decoration: BoxDecoration(border: Border(left: BorderSide(
                width: 2, color: theoryColor(_targetParagraph(number, p), dark)))),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(_targetParagraph(number, p) ? 'TARGET THEORY / METHOD' : 'DEFINITION / GENERAL THEORY',
                  style: TextStyle(color: theoryColor(_targetParagraph(number, p), dark), fontSize: 10,
                    fontWeight: FontWeight.w700, letterSpacing: .5)),
                const SizedBox(height: 4),
                SelectableText.rich(
              _spans(paragraphs[p], marks['$number:p$p'] ?? [], theoryColor(_targetParagraph(number, p), dark), dark),
              contextMenuBuilder: (context, state) {
                final selection = state.textEditingValue.selection;
                return AdaptiveTextSelectionToolbar.buttonItems(
                  anchors: state.contextMenuAnchors,
                  buttonItems: [
                    ...state.contextMenuButtonItems,
                    if (selection.isValid && !selection.isCollapsed) ...[
                      ContextMenuButtonItem(label: 'Mark unclear', onPressed: () {
                        ContextMenuController.removeAny();
                        onMark('$number:p$p', selection.start, selection.end, true);
                      }),
                      ContextMenuButtonItem(label: 'Clear highlight', onPressed: () {
                        ContextMenuController.removeAny();
                        onMark('$number:p$p', selection.start, selection.end, false);
                      }),
                    ],
                  ],
                );
              },
                ),
              ]),
            ),
          ),
        for (var i=0; i<(formulae[number]?.length ?? 0); i++)
          Padding(padding: const EdgeInsets.only(bottom: 12), child: _Formula(
            expression: formulae[number]![i], target: _targetFormulae.contains('$number:$i'), marked: marks.containsKey('$number:f$i'),
            onTap: () => onFormula('$number:f$i'))),
        if (tables[number] != null) _TheoryTable(data: tables[number]!),
        if (number == '7.1') const _ComplexPlane(),
        const SizedBox(height: 8),
        Divider(color: ink.withValues(alpha: .14), height: 20),
      ]),
    );
  }
}
class _Formula extends StatelessWidget {
  final String expression;
  final bool marked, target;
  final VoidCallback onTap;
  const _Formula({required this.expression, required this.marked, required this.target, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = theoryColor(target, dark);
    final color = marked ? const Color(0xffeab308) : ink;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
        decoration: BoxDecoration(color: marked ? color.withValues(alpha: .16) : null, border: Border.all(color: color.withValues(alpha: marked ? 1 : .55)), borderRadius: BorderRadius.circular(9)),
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
                    color: r==0 ? blue : cell=='1' ? const Color(0xff22c55e) : ink,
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
  '8.2': [r'\dim(U+W)=\dim U+\dim W-\dim(U\cap W)'],
  '8.3': [r'U+W=\{u+w:u\in U,\ w\in W\}',r'U\oplus W\iff U\cap W=\{0\}'],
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
// and the original worksheets for sheets 9–10. No quizzes or exercises.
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
    Topic('Dimension formula for subspaces', '''For finite-dimensional subspaces U,W of V, the dimension formula is dim(U+W)=dim U+dim W−dim(U∩W). The intersection's dimension is subtracted because common directions otherwise appear twice.

To find a basis of U+W, combine spanning lists and retain independent vectors. For U∩W, equate a linear combination of a basis of U with a combination of a basis of W and solve for common vectors.'''),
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

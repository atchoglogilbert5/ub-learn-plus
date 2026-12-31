import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ub_content/haskell.dart';
import 'package:ub_content/ub_content.dart';
import 'package:ub_ui/ub_ui.dart';
import 'code_run.dart';
import 'code_typing.dart';
import 'look.dart';
import 'usage.dart';

/// The signs that are hard to reach on the keyboard of a phone.
const _signs = ['(', '[', '->', '=', '|', '::', ':', '"', '<-', '_', r'\', '++', '==', "'", '`', '.', r'$', '<', '>', '&&', '||', '-', '+', '*', ',', ')', ']'];

/// The mini IDE: an editor for Haskell, with a console in which the program runs.
class CodeScreen extends StatefulWidget {
  final String title;
  final Question question;
  final String code;
  final ValueChanged<String> onChanged;
  /// The time left in a test, as text.
  final String? Function()? clock;
  /// Outside a test the program can be checked here, and its solution can be seen.
  final bool practice;
  const CodeScreen({super.key, required this.title, required this.question, required this.code, required this.onChanged, this.clock, this.practice = false});
  @override
  State<CodeScreen> createState() => _CodeScreenState();
}

class _Run {
  final String call;
  String input = '';
  RunResult? result;
  _Run(this.call);
}

class _CodeScreenState extends State<CodeScreen> {
  CodeTask get _task => widget.question.program!;
  late final _code = CodeController(widget.code)..addListener(_changed);
  late final _call = TextEditingController(text: _task.checks.first.call);
  final _undo = UndoHistoryController(), _editor = FocusNode(), _console = FocusNode(), _end = ScrollController();
  final _runs = <_Run>[];
  late String _last = widget.code;
  late bool _taskOpen = widget.practice;
  bool _busy = false, _solution = false;
  CodeResult? _result;
  List<String> _names = const [];
  Timer? _clock, _unsaved;

  @override
  void initState() {
    super.initState();
    _editor.addListener(_focus);
    _console.addListener(_focus);
    if (widget.clock != null) _clock = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
    knownNames().then((names) { if (mounted) setState(() => _names = names); });
  }
  @override
  void dispose() {
    _clock?.cancel();
    _unsaved?.cancel();
    for (final one in [_code, _call, _undo, _editor, _console, _end]) { one.dispose(); }
    super.dispose();
  }
  void _focus() => setState(() {});
  void _changed() {
    if (_code.text != _last) {
      _last = _code.text;
      _code.wrongLine = null;
      _result = null;
      _unsaved?.cancel();
      _unsaved = Timer(const Duration(milliseconds: 400), _save);
    }
    setState(() {});
  }

  void _save() {
    if (_unsaved == null) return;
    _unsaved!.cancel();
    _unsaved = null;
    widget.onChanged(_last);
  }

  bool get _waits => _runs.isNotEmpty && (_runs.last.result?.waits ?? false);

  Future<void> _run() async {
    if (_busy) return;
    _editor.unfocus();
    // While a program waits, the line is its input.
    if (_waits) {
      _runs.last.input += '${_call.text}\n';
      _call.clear();
    } else {
      final call = _call.text.trim();
      if (call.isEmpty) return;
      _runs.add(_Run(call));
      if (_runs.length > 20) _runs.removeAt(0);
    }
    final run = _runs.last;
    setState(() { _busy = true; _taskOpen = false; _result = null; });
    final result = await runCode(_code.text, _task.given, run.call, run.input);
    if (!mounted) return;
    setState(() {
      _busy = false;
      run.result = result;
      _code.wrongLine = result.error?.line;
      if (result.waits) { _call.clear(); } else { _call.text = run.call; }
    });
    if (result.waits) _console.requestFocus();
    _toEnd();
  }
  void _toEnd() => WidgetsBinding.instance.addPostFrameCallback((_) { if (_end.hasClients) _end.jumpTo(_end.position.maxScrollExtent); });
  /// Runs again from the start, also if the program waits for input.
  void _restart() {
    if (_waits) { final call = _runs.removeLast().call; _call.text = call; }
    unawaited(_run());
  }
  Future<void> _check() async {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    setState(() { _busy = true; _taskOpen = false; });
    final result = await checkCode(_task, _code.text);
    if (!mounted) return;
    setState(() { _busy = false; _result = result; _code.wrongLine = result.error?.line; });
  }

  @override
  Widget build(BuildContext context) {
    final look = Look(context);
    final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0, typing = _editor.hasFocus && keyboard;
    return PopScope(onPopInvokedWithResult: (_, _) => _save(), child: Scaffold(
      backgroundColor: look.background,
      appBar: AppBar(
        backgroundColor: look.background, foregroundColor: look.ink, elevation: 0, scrolledUnderElevation: 0, titleSpacing: 0,
        title: Text(widget.title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
        actions: [
          if (widget.clock?.call() case final left?) Padding(padding: const EdgeInsets.only(right: 6), child: Text(left,
            style: TextStyle(color: look.muted, fontSize: 15, fontWeight: FontWeight.w600, fontFeatures: const [FontFeature.tabularFigures()]))),
          ValueListenableBuilder(valueListenable: _undo, builder: (_, state, _) => Row(mainAxisSize: MainAxisSize.min, children: [
            IconButton(tooltip: 'Undo', onPressed: state.canUndo ? _undo.undo : null, icon: const Icon(Icons.undo)),
            IconButton(tooltip: 'Redo', onPressed: state.canRedo ? _undo.redo : null, icon: const Icon(Icons.redo)),
          ])),
          Padding(padding: const EdgeInsets.only(right: 8), child: FilledButton.icon(
            onPressed: _busy ? null : _restart,
            style: FilledButton.styleFrom(backgroundColor: look.done, foregroundColor: look.onAccent, minimumSize: const Size(0, 42),
              padding: const EdgeInsets.symmetric(horizontal: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
            icon: const Icon(Icons.play_arrow, size: 22), label: const Text('Run', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)))),
        ],
      ),
      body: SafeArea(child: LayoutBuilder(builder: (context, size) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (!keyboard) _taskPart(look, size.maxHeight * .45),
        Expanded(flex: 3, child: _solution ? _solutionPart(look) : _editorPart(look)),
        if (typing) _keys(look) else ...[
          Expanded(flex: 2, child: _output(look)),
          _callLine(look, keyboard),
        ],
      ]))),
    ));
  }

  Widget _taskPart(Look look, double height) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    Semantics(button: true, expanded: _taskOpen, child: InkWell(onTap: () => setState(() => _taskOpen = !_taskOpen), child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(children: [
        Icon(Icons.assignment_outlined, size: 20, color: look.accent),
        const SizedBox(width: 10),
        Expanded(child: Text('Task', style: TextStyle(color: look.accent, fontSize: 15, fontWeight: FontWeight.w600))),
        const LearnClock(), const SizedBox(width: 10),
        Icon(_taskOpen ? Icons.expand_less : Icons.expand_more, color: look.muted),
      ]),
    ))),
    if (_taskOpen) ConstrainedBox(constraints: BoxConstraints(maxHeight: height), child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        MathText(widget.question.text, style: TextStyle(color: look.ink, fontSize: 17, height: 1.4, fontWeight: FontWeight.w600)),
        TaskDetails(_task),
      ]),
    )),
    Divider(height: 1, thickness: 1, color: look.line),
  ]);

  Widget _editorPart(Look look) {
    const style = TextStyle(fontFamily: codeFont, fontFeatures: codeFeatures, fontSize: 15, height: 1.6);
    const strut = StrutStyle(fontFamily: codeFont, fontSize: 15, height: 1.6, forceStrutHeight: true);
    final lines = '\n'.allMatches(_code.text).length + 1;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () { _editor.requestFocus(); _code.selection = TextSelection.collapsed(offset: _code.text.length); },
      child: SingleChildScrollView(child: Padding(padding: const EdgeInsets.symmetric(vertical: 10), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        ExcludeSemantics(child: Container(
          constraints: const BoxConstraints(minWidth: 38), padding: const EdgeInsets.only(left: 6, right: 8),
          child: Text.rich(TextSpan(children: [for (var i = 1; i <= lines; i++) TextSpan(text: i == lines ? '$i' : '$i\n', style: i == _code.wrongLine
            ? TextStyle(color: look.onAccent, backgroundColor: look.danger, fontWeight: FontWeight.w700) : null)]),
            textAlign: TextAlign.right, strutStyle: strut, style: style.copyWith(color: look.muted)),
        )),
        Expanded(child: LayoutBuilder(builder: (_, size) => SingleChildScrollView(scrollDirection: Axis.horizontal, child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: size.maxWidth),
          child: IntrinsicWidth(child: Padding(padding: const EdgeInsets.only(right: 24), child: CallbackShortcuts(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.tab): () => _code.indent(left: false),
              const SingleActivator(LogicalKeyboardKey.tab, shift: true): () => _code.indent(left: true),
              const SingleActivator(LogicalKeyboardKey.enter, control: true): _restart,
            },
            child: TextField(
              key: const ValueKey('code-editor'), controller: _code, focusNode: _editor, undoController: _undo,
              maxLines: null, keyboardType: TextInputType.multiline, textInputAction: TextInputAction.newline,
              autocorrect: false, enableSuggestions: false, smartDashesType: SmartDashesType.disabled, smartQuotesType: SmartQuotesType.disabled,
              textCapitalization: TextCapitalization.none, inputFormatters: const [CodeTyping()],
              cursorColor: look.accent, strutStyle: strut, style: style.copyWith(color: look.ink),
              scrollPadding: const EdgeInsets.all(28), decoration: const InputDecoration.collapsed(hintText: null),
            ),
          ))),
        )))),
      ]))),
    );
  }

  Widget _keys(Look look) {
    final start = _code.started;
    final own = RegExp(r"[A-Za-z][A-Za-z0-9_']{2,}").allMatches('${_task.given}\n${_code.text}').map((m) => m[0]!);
    final names = start.length < 2 ? const <String>[] : {...own, ..._names}.where((name) => name.startsWith(start) && name != start).take(8).toList();
    Widget key(Widget child, VoidCallback onTap, {String? label, bool name = false}) => Semantics(button: true, label: label, child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 5), child: Material(
        color: name ? look.accent.withValues(alpha: .16) : look.selected, borderRadius: BorderRadius.circular(7),
        child: InkWell(canRequestFocus: false, borderRadius: BorderRadius.circular(7), onTap: onTap,
          child: Container(constraints: const BoxConstraints(minWidth: 42, minHeight: 42), alignment: Alignment.center, padding: const EdgeInsets.symmetric(horizontal: 10), child: child)))));
    final text = TextStyle(color: look.ink, fontFamily: codeFont, fontFeatures: codeFeatures, fontSize: 17, height: 1.2);
    void move(int by) {
      final at = _code.selection.isValid ? _code.selection.extentOffset : _code.text.length;
      _code.selection = TextSelection.collapsed(offset: (at + by).clamp(0, _code.text.length));
    }
    // A tap here must not close the keyboard.
    return TextFieldTapRegion(child: DecoratedBox(
      decoration: BoxDecoration(border: Border(top: BorderSide(color: look.line))),
      child: SingleChildScrollView(key: ValueKey(names.isEmpty), scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 5), child: IntrinsicHeight(child: Row(children: [
        for (final one in names) key(Text(one, style: text.copyWith(fontSize: 15, color: look.accent)), () => _code.complete(one), name: true),
        key(Icon(Icons.format_indent_increase, size: 20, color: look.ink), () => _code.indent(left: false), label: 'Indent'),
        key(Icon(Icons.format_indent_decrease, size: 20, color: look.ink), () => _code.indent(left: true), label: 'Remove indent'),
        for (final sign in _signs) key(Text(sign, style: text), () => _code.type(sign)),
        key(Icon(Icons.chevron_left, size: 22, color: look.ink), () => move(-1), label: 'Left'),
        key(Icon(Icons.chevron_right, size: 22, color: look.ink), () => move(1), label: 'Right'),
      ]))),
    ));
  }

  Widget _output(Look look) {
    final mono = TextStyle(color: look.ink, fontFamily: codeFont, fontFeatures: codeFeatures, fontSize: 14, height: 1.5);
    return DecoratedBox(
      decoration: BoxDecoration(color: look.dark ? const Color(0xff0a141a) : const Color(0xfff3f7fa), border: Border(top: BorderSide(color: look.line))),
      child: SingleChildScrollView(controller: _end, padding: const EdgeInsets.fromLTRB(14, 10, 14, 10), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (_result case final result?) ...[
          Semantics(liveRegion: true, child: Text(result.passed ? 'All checks passed' : 'Not right yet',
            style: TextStyle(color: result.passed ? look.done : look.wrong, fontSize: 17, fontWeight: FontWeight.w700))),
          const SizedBox(height: 10),
          CodeResultView(result),
        ] else ...[
          if (_runs.isEmpty) Text('Press Run to see what your program does.', style: TextStyle(color: look.muted, fontSize: 15, height: 1.4)),
          for (final run in _runs) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text.rich(TextSpan(style: mono, children: [
            TextSpan(text: 'ghci> ', style: TextStyle(color: look.muted)),
            TextSpan(text: '${run.call}\n', style: const TextStyle(fontWeight: FontWeight.w600)),
            for (final (typed, text) in run.result?.parts ?? const <(bool, String)>[]) TextSpan(text: text, style: typed ? TextStyle(color: look.accent, fontWeight: FontWeight.w600) : null),
            if (run.result?.error case final error?) TextSpan(text: '${run.result!.parts.isEmpty || run.result!.output.endsWith('\n') ? '' : '\n'}$error',
              style: TextStyle(color: look.danger, fontFamily: 'Roboto')),
          ]))),
        ],
        if (_busy) Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text('Running…', style: TextStyle(color: look.muted, fontSize: 15))),
      ])),
    );
  }

  Widget _callLine(Look look, bool keyboard) => DecoratedBox(
    decoration: BoxDecoration(border: Border(top: BorderSide(color: look.line))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        Padding(padding: const EdgeInsets.only(left: 14), child: Text(_waits ? 'Input ' : 'ghci> ',
          style: TextStyle(color: _waits ? look.accent : look.muted, fontFamily: codeFont, fontSize: 14, fontWeight: _waits ? FontWeight.w700 : null))),
        Expanded(child: TextField(
          key: const ValueKey('code-call'), controller: _call, focusNode: _console, autocorrect: false, enableSuggestions: false,
          smartDashesType: SmartDashesType.disabled, smartQuotesType: SmartQuotesType.disabled,
          textInputAction: TextInputAction.go, onEditingComplete: () {}, onSubmitted: (_) => _run(),
          inputFormatters: [if (!_waits) const CodeTyping()],
          style: TextStyle(color: look.ink, fontFamily: codeFont, fontFeatures: codeFeatures, fontSize: 15),
          decoration: InputDecoration(border: InputBorder.none, isDense: true, contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 4),
            hintText: _waits ? 'Your input' : 'What to run', hintStyle: TextStyle(color: look.muted)),
        )),
        IconButton(tooltip: _waits ? 'Send' : 'Run this', onPressed: _busy ? null : _run, icon: Icon(Icons.keyboard_return, color: look.accent)),
      ]),
      if (!_waits) SingleChildScrollView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.fromLTRB(12, 0, 12, 8), child: Row(spacing: 8, children: [
        for (final call in {for (final one in _task.checks) one.call}.take(6)) ActionChip(
          label: Text(call, style: TextStyle(color: look.ink, fontFamily: codeFont, fontFeatures: codeFeatures, fontSize: 13)),
          backgroundColor: look.selected, side: BorderSide(color: look.line), onPressed: _busy ? null : () { _call.text = call; unawaited(_run()); }),
      ])),
      if (widget.practice && !keyboard) Padding(padding: const EdgeInsets.fromLTRB(12, 0, 12, 10), child: Row(spacing: 10, children: [
        Expanded(child: StudyButton(_solution ? 'My code' : 'Solution', () => setState(() => _solution = !_solution), primary: false)),
        Expanded(child: StudyButton('Check', _busy || _solution ? null : _check)),
      ])),
    ]),
  );

  Widget _solutionPart(Look look) => SingleChildScrollView(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    Text('One possible solution', style: TextStyle(color: look.muted, fontSize: 15)),
    const SizedBox(height: 8),
    CodeBox(_task.solution),
    const SizedBox(height: 10),
    MathText(widget.question.explanation, style: TextStyle(color: look.ink, fontSize: 16, height: 1.5)),
  ]));
}

/// What a program must do, and the code that is given for it.
class TaskDetails extends StatelessWidget {
  final CodeTask task;
  const TaskDetails(this.task, {super.key});
  @override
  Widget build(BuildContext context) {
    final look = Look(context);
    final style = TextStyle(color: look.ink, fontSize: 16, height: 1.45);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (final detail in task.details) Padding(padding: const EdgeInsets.only(top: 8), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('•  ', style: style.copyWith(color: look.accent)),
        Expanded(child: MathText(detail, style: style)),
      ])),
      if (task.given.isNotEmpty) ...[
        const SizedBox(height: 14),
        Text('Given code, ready to use', style: TextStyle(color: look.muted, fontSize: 15)),
        const SizedBox(height: 6),
        CodeBox(task.given),
      ],
    ]);
  }
}

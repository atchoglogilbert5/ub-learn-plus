/// Runs small Haskell programs inside the app, without a compiler and without the internet.
library;
import 'src/haskell/machine.dart';
import 'src/haskell/prelude.dart';
import 'src/haskell/syntax.dart';
import 'src/haskell/types.dart';

export 'src/haskell/syntax.dart' show HaskellError;

/// What a run printed. With [waits] the program needs one more line of input.
class RunResult {
  /// What was printed, and what was typed, in order.
  final List<(bool typed, String text)> parts;
  final HaskellError? error;
  final bool waits;
  const RunResult(this.parts, {this.error, this.waits = false});
  /// Only what the program printed.
  String get output => parts.where((p) => !p.$1).map((p) => p.$2).join();
}

class HaskellProgram {
  final Types _types;
  final Module _module;
  final Module _own;
  HaskellProgram._(this._types, this._module, this._own);

  static final Machine _base = () {
    // The types of the built-in functions are read like signatures of a program.
    final module = Parser(preludeSource).module();
    final modules = {for (final MapEntry(:key, :value) in moduleNames.entries) for (final name in value.split(' ')) name: key};
    final types = Types(null, modules: modules)..addLists()..declare(module);
    for (final line in nativeTypes.trim().split('\n')) {
      final at = line.indexOf(' :: ');
      final sig = Parser(line.substring(at + 4)).signature();
      for (final name in line.substring(0, at).split(', ')) { types.names[name.replaceAll(RegExp(r'^\(|\)$'), '')] = types.schemeOf(sig); }
    }
    types.binds(module.binds, types);
    return Machine(types, null, Console(''))..load(module);
  }();

  /// Reads and checks a program. Throws a [HaskellError] for the first mistake.
  /// Definitions in [given] can be used, and replaced by own ones.
  factory HaskellProgram(String source, {String given = ''}) {
    try {
      final own = Parser(source).module(), module = Module();
      final ready = Parser(given).module();
      final names = {for (final b in own.binds) ...b.name != null ? {b.name!} : patternNames(b.pat!)};
      final types = {for (final d in own.datas) d.name, for (final a in own.aliases) a.name};
      String owner(InstanceDecl i) { var t = i.type; while (t is TyApp) { t = t.f; } return '${i.className} ${t is TyCon ? t.name : ''}'; }
      final instances = own.instances.map(owner).toSet();
      module.imports..addAll(ready.imports)..addAll(own.imports);
      module.datas..addAll(ready.datas.where((d) => !types.contains(d.name)))..addAll(own.datas);
      module.aliases..addAll(ready.aliases.where((a) => !types.contains(a.name)))..addAll(own.aliases);
      module.instances..addAll(ready.instances.where((i) => !instances.contains(owner(i))))..addAll(own.instances);
      module.binds = [...ready.binds.where((b) => !names.contains(b.name)), ...own.binds];
      return HaskellProgram._(_check(module), module, own);
    } on StackOverflowError { throw const HaskellError('This program is nested too deeply.'); }
  }
  static Types _check(Module module) {
    final imported = <String>{};
    for (final one in module.imports) {
      final all = moduleNames[one.module]?.split(' ').toSet();
      if (all == null && one.module != 'Prelude') throw HaskellError('The module ${one.module} is not available here.', one.line);
      if (all == null) continue;
      if (one.names == null) { imported.addAll(all); continue; }
      for (final name in one.names!) {
        if (!all.contains(name) && _base.types.lookupAny(name) == null) throw HaskellError('${one.module} has no “$name” here.', one.line);
      }
      imported.addAll(one.hiding ? all.difference(one.names!) : one.names!);
    }
    return Types(_base.types)..imported = imported..module(module);
  }

  /// Whether the program has a definition with this name.
  bool defines(String name) => _own.binds.any((b) => b.name == name);

  /// Runs one expression, as after `ghci>`. [input] is what was typed so far.
  RunResult run(String expression, {String input = '', int steps = 3000000}) {
    final console = Console(input);
    try {
      final exp = Parser(expression).only();
      final Type type;
      try { type = _types.alone(exp); } on HaskellError catch (e) { return RunResult(const [], error: HaskellError(e.message)); }
      startSteps(steps);
      _base.console = console;
      final machine = Machine(_types, _base, console)..load(_module);
      final (name, parts) = spine(type);
      final value = machine.code(exp, null)(Env(0, null));
      if (name == 'IO') {
        final result = machine.run(value);
        if (spine(parts[0]).$1 != '()' && _types.has('Show', parts[0])) console.write('${machine.show(result, parts[0])}\n');
      } else {
        if (!_types.has('Show', type)) return RunResult(console.parts, error: HaskellError('This cannot be shown. It has the type ${showType(type)}.'));
        console.write('${machine.show(value, type)}\n');
      }
      return RunResult(console.parts);
    } on NeedsInput { return RunResult(console.parts, waits: true); }
    on TypeError { return RunResult(console.parts, error: const HaskellError('This kind of expression is not supported here.')); }
    on HaskellError catch (e) { return RunResult(console.parts, error: e); }
    on StackOverflowError { return RunResult(console.parts, error: const HaskellError('The recursion is too deep. Perhaps it never reaches its base case.')); }
  }

  /// What one own function uses: names, and the signs `recursion`, `comprehension`,
  /// `lambda`, `if`, `guards` and `patterns` with # in front.
  Set<String> usesOf(String function) {
    final result = <String>{};
    final calls = {for (final bind in _own.binds) ?bind.name: usedIn(bind)};
    for (final bind in _own.binds.where((b) => b.name == function)) {
      result.addAll(calls[function]!);
      if (bind.clauses.any((c) => c.$1.any((p) => p is! PVar && p is! PAny))) result.add('#patterns');
      if (bind.clauses.any((c) => c.$2.guarded)) result.add('#guards');
      walk(bind, (e) {
        if (e is Comp) result.add('#comprehension');
        if (e is Lam) result.add('#lambda');
        if (e is If) result.add('#if');
      });
    }
    bool reaches(String from, String to, Set<String> seen) => (calls[from] ?? const {}).any((next) => next == to || calls.containsKey(next) && seen.add(next) && reaches(next, to, seen));
    if (reaches(function, function, {})) result.add('#recursion');
    return result;
  }

  /// The names that can be completed while typing: those of the language, and of its modules.
  static final List<String> knownNames = [for (final name in {..._base.types.names.keys, ..._base.types.cons.keys, ..._base.types.datas.keys,
    'Int', 'Integer', 'Double', 'Char', 'where', 'otherwise', 'deriving', 'case', 'data', 'type', 'import', 'instance'})
    if (name.length > 2 && RegExp(r"^[A-Za-z]").hasMatch(name)) name]..sort();
}

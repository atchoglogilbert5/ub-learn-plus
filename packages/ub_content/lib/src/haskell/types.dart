// Finds the type of every expression, as Haskell does, and says in simple words what does not fit.
import 'syntax.dart';

sealed class Type {}
/// A type that is not known yet. [ref] is filled in once it is.
class TVar extends Type { Type? ref; int level; final int id; TVar(this.id, this.level); }
/// A type with a name, such as Int. With [rigid] it is a variable of a signature.
class TCon extends Type { final String name; final bool rigid; TCon(this.name, {this.rigid = false}); }
class TApp extends Type { final Type f, x; TApp(this.f, this.x); }

typedef Need = ({String cls, Type type, int line, String by});
class Scheme {
  final List<TVar> vars; final List<Need> needs; final Type type;
  Scheme(this.vars, this.needs, this.type);
}

Type prune(Type t) {
  while (t is TVar && t.ref != null) { t = t.ref!; }
  return t;
}
final tInt = TCon('Int'), tInteger = TCon('Integer'), tDouble = TCon('Double'), tChar = TCon('Char'), tBool = TCon('Bool'), tUnit = TCon('()'),
  tList = TCon('[]'), tArrow = TCon('->'), tIO = TCon('IO'), tString = TApp(tList, tChar);
Type fun(Type a, Type b) => TApp(TApp(tArrow, a), b);
Type listOf(Type a) => TApp(tList, a);
Type tuple(List<Type> items) => items.fold(TCon('(${',' * (items.length - 1)})'), TApp.new);
/// The name in front of a type, and what follows it.
(String?, List<Type>) spine(Type t) {
  final args = <Type>[];
  t = prune(t);
  while (t is TApp) { args.insert(0, t.x); t = prune(t.f); }
  return (t is TCon && !t.rigid ? t.name : null, args);
}

String showType(Type t, [Map<int, String>? names, int level = 0]) {
  names ??= {};
  t = prune(t);
  if (t is TVar) return names.putIfAbsent(t.id, () { final n = names!.length; return 't${n == 0 ? '' : n}'; });
  if (t is TCon) return t.name;
  final (name, args) = spine(t);
  if (name == '[]' && args.length == 1) {
    final item = prune(args[0]);
    return item is TCon && item.name == 'Char' ? 'String' : '[${showType(item, names)}]';
  }
  if (name == '->' && args.length == 2) {
    final text = '${showType(args[0], names, 1)} -> ${showType(args[1], names)}';
    return level > 0 ? '($text)' : text;
  }
  if (name != null && name.startsWith('(,') && args.length == name.length - 1) return '(${args.map((a) => showType(a, names)).join(', ')})';
  final app = t as TApp;
  final text = '${showType(app.f, names, 1)} ${showType(app.x, names, 2)}';
  return level > 1 ? '($text)' : text;
}

const _numbers = {'Int', 'Integer', 'Double', 'Float'};
const _above = {'Ord': ['Eq'], 'Real': ['Num', 'Ord'], 'Integral': ['Real', 'Enum'], 'Fractional': ['Num'], 'Floating': ['Fractional'],
  'RealFrac': ['Real', 'Fractional'], 'Applicative': ['Functor'], 'Monad': ['Applicative'], 'Monoid': ['Semigroup']};
bool _implies(String have, String need) => have == need || (_above[have]?.any((one) => _implies(one, need)) ?? false);

class DataInfo {
  final String name; final int params; final List<String> cons; final Set<String> classes;
  DataInfo(this.name, this.params, this.cons, this.classes);
}
class ConInfo {
  final String name, type; final int index; final Scheme scheme; final List<Type> args; final List<TVar> params; final List<String>? fields;
  ConInfo(this.name, this.type, this.index, this.scheme, this.args, this.params, this.fields);
}

/// Everything that is known about names: the Prelude, or a program on top of it.
class Types {
  final Types? base;
  final names = <String, Scheme>{}, cons = <String, ConInfo>{}, datas = <String, DataInfo>{};
  final _aliases = <String, AliasDecl>{};
  // Names that exist but need an import first.
  final Map<String, String> modules;
  int _level = 0;
  static int _count = 0;
  var _needs = <Need>[];
  // The classes that the signatures around an expression promise.
  final _given = <(String, TCon)>[];
  Types(this.base, {this.modules = const {}});

  TVar fresh() => TVar(_count++, _level);
  /// The names of other modules that this program imports. Null inside the base itself.
  Set<String>? imported;
  Scheme? lookup(String name) => names[name] ?? (base == null || base!.modules.containsKey(name) && !imported!.contains(name) ? null : base!.lookup(name));
  Scheme? lookupAny(String name) => names[name];
  ConInfo? con(String name) => cons[name] ?? base?.con(name);
  DataInfo? data(String name) => datas[name] ?? base?.data(name);
  AliasDecl? alias(String name) => _aliases[name] ?? base?.alias(name);

  // ---- From written types ----
  Type read(Ty t, Map<String, Type> vars, int line, {bool open = true}) {
    final args = <Ty>[];
    var head = t;
    while (head is TyApp) { args.insert(0, head.x); head = head.f; }
    Type apply(Type f, List<Ty> rest) => rest.fold(f, (f, x) => TApp(f, read(x, vars, line, open: open)));
    if (head is TyVar) {
      final known = vars[head.name];
      if (known == null && !open) throw HaskellError('The type variable ${head.name} must stand on the left side too.', line);
      return apply(known ?? (vars[head.name] = fresh()), args);
    }
    final name = (head as TyCon).name;
    if (alias(name) case final a?) {
      if (args.length < a.params.length) throw HaskellError('The type $name needs ${a.params.length} type${a.params.length == 1 ? '' : 's'} behind it.', line);
      final own = {for (final (i, p) in a.params.indexed) p: read(args[i], vars, line, open: open)};
      return apply(read(a.type, own, line, open: false), args.sublist(a.params.length));
    }
    final count = switch (name) { '->' => 2, '[]' || 'IO' || 'Maybe' => 1, 'Either' => 2, '()' || 'Int' || 'Integer' || 'Double' || 'Float' || 'Char' => 0,
      _ when name.startsWith('(,') => name.length - 1, _ => data(name)?.params };
    if (count == null) throw HaskellError('The type $name is not known.', line);
    if (args.length != count) {
      throw HaskellError(args.length > count ? 'The type $name has too many types behind it.'
        : 'The type $name needs ${count == 1 ? 'one type' : '$count types'} behind it, for example $name ${List.filled(count, 'Int').join(' ')}.', line);
    }
    return apply(TCon(name), args);
  }
  Scheme schemeOf(TypeSig sig) {
    final vars = <String, Type>{};
    _level++;
    final type = read(sig.type, vars, sig.line);
    final needs = [for (final (cls, t) in sig.context) _need(cls, read(t, vars, sig.line), sig.line, '')];
    _level--;
    return Scheme([for (final v in vars.values) v as TVar], needs, type);
  }
  Need _need(String cls, Type type, int line, String by) {
    if (!_classes.contains(cls)) throw HaskellError('The class $cls is not known.', line);
    return (cls: cls, type: type, line: line, by: by);
  }
  static const _classes = {'Eq', 'Ord', 'Show', 'Read', 'Enum', 'Bounded', 'Num', 'Real', 'Integral', 'Fractional', 'Floating', 'RealFrac',
    'Functor', 'Applicative', 'Monad', 'Semigroup', 'Monoid'};

  /// The constructors that have a place in the language itself.
  void addLists() {
    final a = TVar(_count++, 1), list = listOf(a);
    cons[':'] = ConInfo(':', '[]', 1, Scheme([a], const [], fun(a, fun(list, list))), [a, list], [a], null);
    cons['()'] = ConInfo('()', '()', 0, Scheme(const [], const [], tUnit), const [], const [], null);
  }
  void declare(Module module) {
    for (final a in module.aliases) {
      if (_aliases.containsKey(a.name)) throw HaskellError('The type ${a.name} is defined twice.', a.line);
      _aliases[a.name] = a;
    }
    for (final d in module.datas) {
      if (datas.containsKey(d.name) || _aliases.containsKey(d.name)) throw HaskellError('The type ${d.name} is defined twice.', d.line);
      for (final cls in d.deriving) {
        if (!const {'Eq', 'Ord', 'Show', 'Read', 'Enum', 'Bounded'}.contains(cls)) throw HaskellError('deriving $cls is not possible here.', d.line);
        if (cls == 'Ord' && !d.deriving.contains('Eq') && !module.instances.any((i) => i.className == 'Eq' && i.type is TyCon && (i.type as TyCon).name == d.name)) {
          throw HaskellError('deriving Ord also needs Eq: deriving (Eq, Ord).', d.line);
        }
      }
      datas[d.name] = DataInfo(d.name, d.params.length, [for (final c in d.cons) c.name], {...d.deriving});
    }
    for (final a in module.aliases) {
      _level++;
      read(a.type, {for (final p in a.params) p: fresh()}, a.line, open: false);
      _level--;
    }
    for (final i in module.instances) {
      if (!const {'Show', 'Eq', 'Ord'}.contains(i.className)) throw HaskellError('An own instance of ${i.className} is not supported here. Only Show, Eq and Ord are.', i.line);
      var head = i.type;
      while (head is TyApp) { head = head.f; }
      final info = head is TyCon ? datas[head.name] : null;
      if (info == null) throw HaskellError('An instance needs a data type of this program.', i.line);
      if (!info.classes.add(i.className)) throw HaskellError('${info.name} already has ${i.className}.', i.line);
    }
    for (final d in module.datas) {
      for (final (index, c) in d.cons.indexed) {
        if (cons.containsKey(c.name)) throw HaskellError('The constructor ${c.name} is defined twice.', d.line);
        _level++;
        final params = {for (final p in d.params) p: fresh()};
        final args = [for (final arg in c.args) read(arg, params, d.line, open: false)];
        _level--;
        final result = params.values.fold<Type>(TCon(d.name), TApp.new);
        final vars = params.values.toList();
        cons[c.name] = ConInfo(c.name, d.name, index, Scheme(vars, const [], args.reversed.fold(result, (r, a) => fun(a, r))), args, vars, c.fields);
        for (final (i, field) in (c.fields ?? const <String>[]).indexed) { names[field] = Scheme(vars, const [], fun(result, args[i])); }
      }
    }
    // Showing or comparing a type needs the same for its parts.
    for (final d in module.datas) {
      for (final cls in d.deriving.where((cls) => cls != 'Enum' && cls != 'Bounded')) {
        for (final c in d.cons) {
          for (final arg in cons[c.name]!.args) {
            try { _solve([(cls: cls, type: arg, line: d.line, by: '')], keep: []); }
            on HaskellError { throw HaskellError('deriving $cls is not possible for ${d.name}, because ${showType(arg)} has no $cls.', d.line); }
          }
        }
      }
    }
  }

  // ---- Making types equal ----
  bool _unify(Type a, Type b) {
    a = prune(a); b = prune(b);
    if (identical(a, b)) return true;
    if (a is TVar) return _bind(a, b);
    if (b is TVar) return _bind(b, a);
    if (a is TCon && b is TCon) return a.rigid || b.rigid ? false : a.name == b.name;
    if (a is TApp && b is TApp) return _unify(a.f, b.f) && _unify(a.x, b.x);
    return false;
  }
  bool _bind(TVar v, Type t) {
    bool free(Type t) {
      t = prune(t);
      if (identical(t, v)) return false;
      if (t is TVar && t.level > v.level) t.level = v.level;
      return t is! TApp || free(t.f) && free(t.x);
    }
    if (!free(t)) return false;
    v.ref = t;
    return true;
  }
  void _same(Type found, Type wanted, int line, String Function(String found, String wanted) say) {
    // The texts are made first, because a failed attempt changes some variables.
    final names = <int, String>{};
    final texts = (showType(found, names), showType(wanted, names));
    if (!_unify(found, wanted)) throw HaskellError(say(texts.$1, texts.$2), line);
  }

  // ---- Classes ----
  /// Checks what is needed, and collects in [keep] what still depends on an unknown type.
  void _solve(List<Need> needs, {required List<Need> keep}) {
    for (final need in needs) {
      final t = prune(need.type);
      if (t is TVar) { keep.add(need); continue; }
      var head = t;
      while (head is TApp) { head = prune(head.f); }
      if (head is TVar) { keep.add(need); continue; }
      if ((head as TCon).rigid) {
        if (_given.any((g) => identical(g.$2, head) && _implies(g.$1, need.cls))) continue;
        throw HaskellError('The type signature must promise ${need.cls} ${head.name}${need.by.isEmpty ? '' : ', because “${need.by}” is used'}. Write ${need.cls} ${head.name} => in front of the type.', need.line);
      }
      final (name, args) = spine(t);
      final parts = _instance(need.cls, name!, args);
      if (parts == null) {
        final what = showType(t), by = need.by.isEmpty ? '' : '“${need.by}” ';
        throw HaskellError(switch (need.cls) {
          'Num' || 'Integral' || 'Fractional' || 'Real' || 'Floating' || 'RealFrac' when name == '->' => 'A number was expected here, but this is a function. Perhaps an argument is missing.',
          'Num' => by.isEmpty ? 'A number stands here, but $what is needed.' : '$by${by == '“${need.by}” ' ? 'works with' : ''} numbers, not with $what.',
          'Fractional' || 'Floating' when _numbers.contains(name) => '${by.isEmpty ? 'This number' : by}needs Double, but the type is $what. For whole numbers use div, or convert with fromIntegral.',
          'Integral' => '${by.isEmpty ? 'This ' : by}needs a whole number (Int), not $what.',
          'Show' when name == '->' => 'A function cannot be shown. Perhaps an argument is missing.',
          'Eq' || 'Ord' when name == '->' => 'Functions cannot be compared. Perhaps an argument is missing.',
          _ => '${by.isEmpty ? 'This ' : by}needs ${need.cls} for $what.${data(name) != null && const {'Eq', 'Ord', 'Show'}.contains(need.cls) ? ' Add deriving (${need.cls == 'Ord' ? 'Eq, Ord' : need.cls}) to the type.' : ''}',
        }, need.line);
      }
      _solve([for (final part in parts) (cls: need.cls, type: part, line: need.line, by: need.by)], keep: keep);
    }
  }
  /// The types that need the class too, or null if there is no such instance.
  List<Type>? _instance(String cls, String name, List<Type> args) {
    if (const {'Functor', 'Applicative', 'Monad'}.contains(cls) && (name == 'Maybe' && args.isEmpty || name == 'Either' && args.length == 1)) return const [];
    if (const {'Semigroup', 'Monoid'}.contains(cls) && name == 'Maybe') return args;
    if (data(name) case final info?) return info.classes.contains(cls) ? args : null;
    final whole = name == 'Int' || name == 'Integer', broken = name == 'Double' || name == 'Float';
    return switch (cls) {
      'Eq' || 'Ord' || 'Show' || 'Read' => whole || broken || const {'Char', 'Bool', '()', '[]', 'Maybe', 'Either', 'Ordering'}.contains(name) || name.startsWith('(,') ? args : null,
      'Num' || 'Real' => whole || broken ? args : null,
      'Integral' => whole ? args : null,
      'Fractional' || 'Floating' || 'RealFrac' => broken ? args : null,
      'Enum' => whole || broken || const {'Char', 'Bool', 'Ordering', '()'}.contains(name) ? args : null,
      'Bounded' => const {'Int', 'Char', 'Bool', 'Ordering', '()'}.contains(name) || name.startsWith('(,') ? args : null,
      'Functor' || 'Applicative' || 'Monad' => const {'IO', '[]', 'Maybe'}.contains(name) || name == 'Either' && args.length == 1 ? const [] : null,
      'Semigroup' || 'Monoid' => name == '[]' ? const [] : name == 'Ordering' ? const [] : name == 'Maybe' || name.startsWith('(,') ? args : null,
      _ => null,
    };
  }
  /// Chooses a type where none is written: Integer or Double for numbers.
  void _defaults(List<Need> needs) {
    final byVar = <TVar, List<Need>>{};
    for (final need in needs) {
      var t = prune(need.type);
      while (t is TApp) { t = prune(t.f); }
      if (t is TVar) byVar.putIfAbsent(t, () => []).add(need);
    }
    for (final MapEntry(key: v, value: own) in byVar.entries) {
      if (v.ref != null) continue;
      final classes = {for (final need in own) need.cls};
      if (classes.any(const {'Fractional', 'Floating', 'RealFrac'}.contains)) { v.ref = tDouble; }
      else if (classes.any(const {'Num', 'Integral', 'Real'}.contains)) { v.ref = tInteger; }
      else if (classes.any(const {'Functor', 'Applicative', 'Monad'}.contains)) { v.ref = tIO; }
      else if (classes.contains('Read')) { throw HaskellError('It is not clear which type is read here. Write it, for example (read x :: Int).', own.first.line); }
      else if (classes.contains('Monoid') || classes.contains('Semigroup')) { v.ref = listOf(tUnit); }
      else { v.ref = tUnit; }
    }
    _solve(needs, keep: []);
  }

  // ---- Definitions ----
  Type _use(Scheme s, int line, String by) {
    final own = {for (final v in s.vars) v: fresh()};
    Type copy(Type t) {
      t = prune(t);
      if (t is TVar) return own[t] ?? t;
      return t is TApp ? TApp(copy(t.f), copy(t.x)) : t;
    }
    for (final need in s.needs) { _needs.add((cls: need.cls, type: copy(need.type), line: line, by: by)); }
    return copy(s.type);
  }

  /// Checks definitions that may use each other. Those without a signature are ordered first.
  void binds(List<Bind> all, Types env) {
    for (final bind in all) {
      if (bind.sig case final sig? when bind.name != null) env.names[bind.name!] = env.schemeOf(sig);
    }
    final owner = <String, int>{};
    for (final (i, bind) in all.indexed) {
      for (final name in bind.name != null ? [bind.name!] : patternNames(bind.pat!)) { owner[name] = i; }
    }
    // Groups of definitions that need each other, in the order of use (Tarjan).
    final index = <int, int>{}, low = <int, int>{}, stack = <int>[], groups = <List<int>>[];
    void visit(int i) {
      index[i] = low[i] = index.length;
      stack.add(i);
      for (final name in usedIn(all[i])) {
        final j = owner[name];
        if (j == null || all[j].sig != null) continue;
        if (!index.containsKey(j)) { visit(j); if (low[j]! < low[i]!) low[i] = low[j]!; }
        else if (stack.contains(j) && index[j]! < low[i]!) { low[i] = index[j]!; }
      }
      if (low[i] == index[i]) {
        final group = <int>[];
        while (true) { final j = stack.removeLast(); group.add(j); if (j == i) break; }
        groups.add(group);
      }
    }
    for (var i = 0; i < all.length; i++) { if (!index.containsKey(i)) visit(i); }
    for (final group in groups) { env._group([for (final i in group.reversed) all[i]]); }
  }
  void _group(List<Bind> group) {
    final outer = _needs;
    if (group.length == 1 && group.single.sig != null) { _signed(group.single); return; }
    _needs = [];
    _level++;
    final types = <String, Type>{};
    for (final bind in group) {
      if (bind.name case final name?) {
        final type = fresh();
        types[name] = type;
        names[name] = Scheme(const [], const [], type);
      } else {
        bind.pat!.type = _pattern(bind.pat!, names, types);
      }
    }
    for (final bind in group) {
      if (bind.name case final name?) { _clauses(bind, types[name]!); }
      else { _rhs(bind.clauses.single.$2, bind.pat!.type! as Type, this); }
    }
    _level--;
    final keep = <Need>[];
    _solve(_needs, keep: keep);
    // Values without parameters keep one type if it needs a class.
    final functions = group.every((b) => b.name != null && b.clauses.first.$1.isNotEmpty);
    final vars = <TVar>{};
    void collect(Type t) {
      t = prune(t);
      if (t is TVar && t.level > _level) vars.add(t);
      if (t is TApp) { collect(t.f); collect(t.x); }
    }
    types.values.forEach(collect);
    bool own(Need need) { var t = prune(need.type); while (t is TApp) { t = prune(t.f); } return t is TVar && t.level > _level; }
    if (functions) {
      final mine = keep.where(own).toList();
      final free = mine.where((need) { var t = prune(need.type); while (t is TApp) { t = prune(t.f); } return !vars.contains(t); }).toList();
      if (free.isNotEmpty) _defaults(free);
      final needs = mine.where((need) => !free.contains(need)).toList();
      for (final MapEntry(:key, :value) in types.entries) { names[key] = Scheme(vars.toList(), needs, value); }
      _needs = outer..addAll(keep.where((need) => !mine.contains(need)));
    } else {
      final tied = <TVar>{};
      for (final need in keep) { var t = prune(need.type); while (t is TApp) { t = prune(t.f); } if (t is TVar) { tied.add(t); t.level = t.level > _level ? _level : t.level; } }
      vars.removeAll(tied);
      for (final MapEntry(:key, :value) in types.entries) { names[key] = Scheme(vars.toList(), const [], value); }
      _needs = outer..addAll(keep);
    }
  }
  void _signed(Bind bind) {
    final scheme = names[bind.name]!;
    final before = _given.length, outer = _needs;
    _needs = [];
    _level++;
    final written = <String>[];
    void names_(Ty t) { switch (t) { case TyVar(:final name): if (!written.contains(name)) written.add(name); case TyApp(:final f, :final x): names_(f); names_(x); case TyCon(): } }
    names_(bind.sig!.type);
    // In the type the variables stand for themselves: they fit nothing else.
    final own = <TVar, TCon>{};
    Type fix(Type t) {
      t = prune(t);
      if (t is TVar && scheme.vars.contains(t)) return own[t] ??= TCon(own.length < written.length ? written[own.length] : 'a', rigid: true);
      return t is TApp ? TApp(fix(t.f), fix(t.x)) : t;
    }
    final type = fix(scheme.type);
    for (final need in scheme.needs) { if (fix(need.type) case final TCon con) _given.add((need.cls, con)); }
    _clauses(bind, type);
    _level--;
    final keep = <Need>[];
    _solve(_needs, keep: keep);
    final mine = keep.where((need) { var t = prune(need.type); while (t is TApp) { t = prune(t.f); } return t is TVar && t.level > _level; }).toList();
    _defaults(mine);
    _given.length = before;
    _needs = outer..addAll(keep.where((need) => !mine.contains(need)));
  }
  void _clauses(Bind bind, Type type) {
    var rest = type;
    final args = <Type>[];
    for (var i = 0; i < bind.clauses.first.$1.length; i++) {
      final (name, parts) = spine(rest);
      if (name == '->' && parts.length == 2) { args.add(parts[0]); rest = parts[1]; continue; }
      final a = fresh(), b = fresh();
      if (!_unify(rest, fun(a, b))) {
        throw HaskellError('“${bind.name}” has ${bind.clauses.first.$1.length} parameters, but its type ${showType(type)} allows only $i.', bind.line);
      }
      args.add(a);
      rest = b;
    }
    for (final (pats, rhs) in bind.clauses) {
      final scope = _inner();
      for (final (i, pat) in pats.indexed) {
        final own = scope._pattern(pat, scope.names, {});
        _same(own, args[i], pat.line, (f, w) => 'This pattern has the type $f, but $w is needed for “${bind.name}”.');
      }
      _checkNames(pats, bind.line);
      scope._rhs(rhs, rest, scope);
    }
  }
  static void _checkNames(List<Pat> pats, int line) {
    final seen = <String>{};
    void walk(Pat p) {
      switch (p) {
        case PVar(:final name): if (!seen.add(name)) throw HaskellError('The name “$name” stands twice in the pattern. Compare the values with == in a guard.', p.line);
        case PAs(:final name, :final pat): if (!seen.add(name)) throw HaskellError('The name “$name” stands twice in the pattern.', p.line); walk(pat);
        case PCon(:final args): args.forEach(walk);
        case PTup(:final items) || PList(:final items): items.forEach(walk);
        case PAny() || PLit():
      }
    }
    pats.forEach(walk);
  }
  /// A scope inside this one. It shares the level and everything collected.
  Types _inner() => _Inner(this);

  void _rhs(Rhs rhs, Type wanted, Types scope) {
    final own = rhs.where.isEmpty ? scope : scope._inner();
    if (rhs.where.isNotEmpty) own.binds(rhs.where, own);
    for (final (tests, exp) in rhs.cases) {
      var inner = own;
      for (final test in tests) {
        if (test.pat == null && test.binds == null) { inner.check(test.exp!, tBool, (f, w) => 'A condition must be True or False (Bool), but this is $f.'); }
        else { inner = inner._stmt(test, null); }
      }
      inner.check(exp, wanted);
    }
  }

  // ---- Patterns ----
  Type _pattern(Pat p, Map<String, Scheme> into, Map<String, Type> types) {
    Type name(String name, Type type) {
      into[name] = Scheme(const [], const [], type);
      types[name] = type;
      return type;
    }
    final Type result;
    switch (p) {
      case PVar(name: final n): result = name(n, fresh());
      case PAny(): result = fresh();
      case PAs(name: final n, :final pat): result = name(n, _pattern(pat, into, types));
      case PLit(:final kind): result = _literal(kind, p.line);
      case PTup(:final items): result = tuple([for (final item in items) _pattern(item, into, types)]);
      case PList(:final items):
        final item = fresh();
        for (final one in items) { _same(_pattern(one, into, types), item, one.line, (f, w) => 'All elements of a list have one type, but here are $w and $f.'); }
        result = listOf(item);
      case PCon(name: final n, :final args):
        final info = con(n);
        if (info == null) throw HaskellError('The constructor $n is not known.', p.line);
        if (info.args.length != args.length) {
          throw HaskellError('The constructor $n needs ${info.args.length} value${info.args.length == 1 ? '' : 's'}, but the pattern has ${args.length}.${args.isEmpty || info.args.isEmpty ? '' : ' Are brackets missing?'}', p.line);
        }
        var type = _use(info.scheme, p.line, n);
        for (final arg in args) {
          final parts = spine(type).$2;
          _same(_pattern(arg, into, types), parts[0], arg.line, (f, w) => 'This part of the pattern $n has the type $f, but $w is needed.');
          type = parts[1];
        }
        result = type;
    }
    p.type = result;
    return result;
  }
  Type _literal(Tok kind, int line) {
    if (kind == Tok.char) return tChar;
    if (kind == Tok.string) return tString;
    final type = fresh();
    _needs.add((cls: kind == Tok.integer ? 'Num' : 'Fractional', type: type, line: line, by: ''));
    return type;
  }

  // ---- Expressions ----
  void check(Exp e, Type wanted, [String Function(String, String)? say]) =>
    _same(infer(e), wanted, e.line, say ?? (f, w) => 'The types do not fit: this is $f, but $w is needed.');

  Type infer(Exp e) { final type = _infer(e); e.type = type; return type; }
  Type _infer(Exp e) {
    switch (e) {
      case Var(:final name):
        final scheme = lookup(name);
        if (scheme == null) {
          final module = _find(name);
          throw HaskellError(module != null ? '“$name” needs a line at the top: import $module' : '“$name” is not defined. Check the spelling.${_similar(name)}', e.line);
        }
        return _use(scheme, e.line, name);
      case Con(:final name):
        final info = con(name);
        if (info == null) throw HaskellError('The constructor $name is not known.${datas.containsKey(name) ? ' $name is a type.' : ''}', e.line);
        return _use(info.scheme, e.line, name);
      case Lit(:final kind): return _literal(kind, e.line);
      case App(:final f, :final x):
        final ft = infer(f);
        final (name, parts) = spine(ft);
        Exp head = f;
        var count = 1;
        while (head is App) { head = head.f; count++; }
        final what = switch (head) { Var(:final name) || Con(:final name) => '“$name”', _ => 'this function' };
        final Type from, to;
        if (name == '->' && parts.length == 2) { from = parts[0]; to = parts[1]; }
        else {
          from = fresh(); to = fresh();
          _same(ft, fun(from, to), e.line, (f, w) => count > 1 ? '$what gets too many arguments.' : '$what is not a function. It has the type $f.');
        }
        final xt = infer(x);
        _same(xt, from, x.line == 0 ? e.line : x.line, (f, w) => 'The types do not fit: ${count == 1 ? '' : 'argument $count of '}$what must be $w, but this is $f.');
        return to;
      case Lam(:final pats, :final body):
        final scope = _inner();
        final args = [for (final p in pats) scope._pattern(p, scope.names, {})];
        _checkNames(pats, e.line);
        final result = scope.infer(body);
        return args.reversed.fold(result, (r, a) => fun(a, r));
      case Let(:final binds, :final body):
        final scope = _inner();
        scope.binds(binds, scope);
        return scope.infer(body);
      case If(:final test, :final yes, :final no):
        check(test, tBool, (f, w) => 'The condition of if must be True or False (Bool), but this is $f.');
        final type = infer(yes);
        check(no, type, (f, w) => 'then and else need the same type, but here are $w and $f.');
        return type;
      case Case(:final on, :final alts):
        final from = infer(on), to = fresh();
        for (final (pat, rhs) in alts) {
          final scope = _inner();
          _same(scope._pattern(pat, scope.names, {}), from, pat.line, (f, w) => 'This pattern has the type $f, but the value after case is $w.');
          _checkNames([pat], pat.line);
          scope._rhs(rhs, to, scope);
        }
        return to;
      case Do(:final stmts):
        final monad = fresh();
        var scope = this;
        late Type last;
        for (final (i, stmt) in stmts.indexed) {
          if (i == stmts.length - 1) {
            final item = fresh();
            last = TApp(monad, item);
            scope.check(stmt.exp!, last, (f, w) => 'The last line of do must be an action, but this is $f.');
          } else { scope = scope._stmt(stmt, monad); }
        }
        _needs.add((cls: 'Monad', type: monad, line: e.line, by: 'do'));
        return last;
      case Tup(:final items): return tuple([for (final item in items) infer(item)]);
      case ListE(:final items):
        final type = fresh();
        for (final item in items) { check(item, type, (f, w) => 'All elements of a list have one type, but here are $w and $f.'); }
        return listOf(type);
      case Range(:final from, :final then, :final to):
        final type = infer(from);
        for (final other in [?then, ?to]) { check(other, type); }
        _needs.add((cls: 'Enum', type: type, line: e.line, by: '..'));
        return listOf(type);
      case Comp(:final item, :final quals):
        var scope = this;
        for (final qual in quals) {
          if (qual.exp != null && qual.pat == null) { scope.check(qual.exp!, tBool, (f, w) => 'A condition in a list must be True or False (Bool), but this is $f.'); }
          else { scope = scope._stmt(qual, tList); }
        }
        return listOf(scope.infer(item));
      case Section(:final op, :final left, :final right):
        final a = fresh(), b = fresh(), c = fresh();
        _same(infer(op), fun(a, fun(b, c)), e.line, (f, w) => 'This operator does not take two values. It has the type $f.');
        if (left != null) { check(left, a); return fun(b, c); }
        check(right!, b);
        return fun(a, c);
      case Neg(:final x):
        final type = infer(x);
        _needs.add((cls: 'Num', type: type, line: e.line, by: '-'));
        return type;
      case Typed(:final x, :final sig):
        final type = _use(schemeOf(sig), e.line, '');
        check(x, type, (f, w) => 'This has the type $f, but $w is written behind ::.');
        return type;
    }
  }
  /// The scope after one line of do, or one part of a list comprehension.
  Types _stmt(Stmt stmt, Type? monad) {
    final scope = _inner();
    if (stmt.binds case final binds?) { scope.binds(binds, scope); return scope; }
    final isList = identical(monad, tList);
    if (stmt.pat case final pat?) {
      if (monad == null) {
        // A guard such as | Just x <- lookup k xs
        final from = infer(stmt.exp!);
        _same(scope._pattern(pat, scope.names, {}), from, pat.line, (f, w) => 'This pattern has the type $f, but the value is $w.');
        return scope;
      }
      final item = fresh();
      check(stmt.exp!, TApp(monad, item), (f, w) => isList ? 'After <- must stand a list, but this is $f.' : 'After <- must stand an action, but this is $f. For a normal value use let.');
      _same(scope._pattern(pat, scope.names, {}), item, pat.line, (f, w) => 'This pattern has the type $f, but the value is $w.');
      return scope;
    }
    check(stmt.exp!, TApp(monad!, fresh()), (f, w) => 'Each line of do must be an action, but this is $f.');
    return scope;
  }
  String? _find(String name) => modules[name] ?? base?._find(name);
  String _similar(String name) {
    for (Types? t = this; t != null; t = t is _Inner ? t.outer : t.base) {
      for (final other in t.names.keys) {
        if (other != name && other.length > 2 && (other.toLowerCase() == name.toLowerCase() || _oneApart(other, name))) return ' Did you mean “$other”?';
      }
    }
    return '';
  }
  static bool _oneApart(String a, String b) {
    if (a.length > b.length) (a, b) = (b, a);
    if (b.length - a.length > 1 || a.length < 4) return false;
    var i = 0;
    while (i < a.length && a[i] == b[i]) { i++; }
    return a.length == b.length ? a.substring(i + 1) == b.substring(i + 1) : a.substring(i) == b.substring(i + 1);
  }

  /// Checks a whole program.
  void module(Module m) {
    declare(m);
    binds(m.binds, this);
    for (final i in m.instances) {
      final vars = <String, Type>{};
      _level++;
      final type = read(i.type, vars, i.line);
      for (final (cls, t) in i.context) { read(t, vars, i.line); if (!_classes.contains(cls)) throw HaskellError('The class $cls is not known.', i.line); }
      final own = {for (final MapEntry(:key, :value) in vars.entries) value as TVar: TCon(key, rigid: true)};
      for (final MapEntry(:key, :value) in own.entries) { key.ref = value; }
      final before = _given.length;
      for (final (cls, t) in i.context) { if (prune(read(t, vars, i.line)) case final TCon con) _given.add((cls, con)); }
      final methods = switch (i.className) {
        'Show' => {'show': fun(type, tString)},
        'Eq' => {'==': fun(type, fun(type, tBool)), '/=': fun(type, fun(type, tBool))},
        _ => {'compare': fun(type, fun(type, TCon('Ordering'))), for (final op in ['<', '<=', '>', '>=']) op: fun(type, fun(type, tBool))},
      };
      if (i.methods.isEmpty) throw HaskellError('This instance needs a definition of ${methods.keys.first}.', i.line);
      for (final bind in i.methods) {
        final wanted = methods[bind.name];
        if (wanted == null) throw HaskellError('“${bind.name}” does not belong to ${i.className}.', bind.line);
        _clauses(bind, wanted);
      }
      _level--;
      final keep = <Need>[];
      _solve(_needs, keep: keep);
      _needs = keep;
      _given.length = before;
    }
    final keep = <Need>[];
    _solve(_needs, keep: keep);
    _defaults(keep);
    _needs = [];
  }
  /// The type of one expression typed after ghci>.
  Type alone(Exp e) {
    _needs = [];
    final type = infer(e);
    final keep = <Need>[];
    _solve(_needs, keep: keep);
    _defaults(keep);
    _needs = [];
    return type;
  }
  bool has(String cls, Type type) {
    try { _solve([(cls: cls, type: type, line: 0, by: '')], keep: []); return true; } on HaskellError { return false; }
  }
}

class _Inner extends Types {
  final Types outer;
  _Inner(this.outer) : super(null);
  Types get _root { var t = outer; while (t is _Inner) { t = t.outer; } return t; }
  @override Scheme? lookup(String name) => names[name] ?? outer.lookup(name);
  @override ConInfo? con(String name) => _root.con(name);
  @override DataInfo? data(String name) => _root.data(name);
  @override AliasDecl? alias(String name) => _root.alias(name);
  @override String? _find(String name) => _root._find(name);
  @override int get _level => _root._level;
  @override set _level(int value) => _root._level = value;
  @override List<Need> get _needs => _root._needs;
  @override set _needs(List<Need> value) => _root._needs = value;
  @override List<(String, TCon)> get _given => _root._given;
}

/// Every name that a definition uses. It may contain names that are defined inside.
Set<String> usedIn(Bind bind) {
  final result = <String>{};
  walk(bind, (e) { if (e is Var) result.add(e.name); });
  return result;
}
/// Visits all expressions of a definition.
void walk(Bind bind, void Function(Exp) visit) {
  late void Function(Rhs) rhs;
  void binds(List<Bind> all) { for (final b in all) { for (final (_, r) in b.clauses) { rhs(r); } } }
  late void Function(Stmt) stmt;
  void exp(Exp? e) {
    if (e == null) return;
    visit(e);
    switch (e) {
      case Var() || Con() || Lit(): break;
      case App(f: final g, x: final y): exp(g); exp(y);
      case Lam(:final body): exp(body);
      case Let(binds: final own, body: final inner): binds(own); exp(inner);
      case If(:final test, :final yes, :final no): exp(test); exp(yes); exp(no);
      case Case(:final on, :final alts): exp(on); for (final (_, r) in alts) { rhs(r); }
      case Do(:final stmts): stmts.forEach(stmt);
      case Tup(:final items) || ListE(:final items): items.forEach(exp);
      case Range(:final from, :final then, :final to): exp(from); exp(then); exp(to);
      case Comp(:final item, :final quals): exp(item); quals.forEach(stmt);
      case Section(:final op, :final left, :final right): exp(op); exp(left); exp(right);
      case Neg(:final x): exp(x);
      case Typed(:final x): exp(x);
    }
  }
  stmt = (s) { exp(s.exp); if (s.binds case final own?) binds(own); };
  rhs = (r) { for (final (tests, e) in r.cases) { tests.forEach(stmt); exp(e); } binds(r.where); };
  binds([bind]);
}

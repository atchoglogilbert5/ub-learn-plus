// Runs programs. Values are only calculated when they are needed, as in Haskell.
import 'dart:math' as m;
import 'syntax.dart';
import 'types.dart';

typedef Code = Object? Function(Env env);
class Env { final List<Object?> at; final Env? up; Env(int size, this.up) : at = List.filled(size, null); }

/// A value that is calculated later, and only once.
class Thunk { Object? Function()? code; Object? value; Thunk(this.code); }
/// A call that is still to be made. So a function that ends with a call needs no more memory.
class Tail { final Object? f; final List<Object?> args; Tail(this.f, this.args); }
class Fn { final int arity; final Object? Function(List<Object?>) run; Fn(this.arity, this.run); }
class Part { final Fn f; final List<Object?> args; Part(this.f, this.args); }
class Char { final int code; const Char._(this.code); static final _all = <int, Char>{}; factory Char(int code) => _all[code] ??= Char._(code); }
class Cons { final Object? head; Object? tail; Cons(this.head, this.tail); }
class Nil { const Nil(); }
const nil = Nil();
/// A value of a data type or a tuple.
class Data { final String con, type; final int index; final List<Object?> args; const Data(this.con, this.type, this.index, [this.args = const []]); }
const yes = Data('True', 'Bool', 1), no = Data('False', 'Bool', 0), unit = Data('()', '()', 0);
Data truth(bool b) => b ? yes : no;
/// An action. It gives its result, or [Next] with the action that follows.
class Action { final Object? Function() run; Action(this.run); }
class Next { final Object? action; Next(this.action); }
/// `return x` where the kind of action is not known.
class Ret { final Object? value; Ret(this.value); }
/// The program waits for a line that was not typed yet.
class NeedsInput implements Exception { const NeedsInput(); }

const _noMatch = Object();
int _steps = 0, stepLimit = 0;
void startSteps(int limit) { _steps = 0; stepLimit = limit; }

void _step1() {
  if (++_steps > stepLimit) throw const HaskellError('Stopped, because the program ran too long. Perhaps a recursion never ends.');
}

Object? force(Object? x) {
  List<Thunk>? pending;
  while (true) {
    if (x is Thunk) {
      final code = x.code;
      if (code == null) {
        if (identical(x.value, _noMatch)) throw const HaskellError('This value needs itself, so the program never ends.');
        x = x.value;
        continue;
      }
      _step1();
      x.code = null;
      x.value = _noMatch;
      (pending ??= []).add(x);
      x = code();
    } else if (x is Tail) { x = apply(x.f, x.args); }
    else { break; }
  }
  if (pending != null) { for (final thunk in pending) { thunk.value = x; } }
  return x;
}
/// Calls a function. The result may still be a [Tail] or a [Thunk].
Object? apply(Object? f, List<Object?> args) {
  _step1();
  f = force(f);
  if (f is Part) { args = [...f.args, ...args]; f = f.f; }
  final fn = f as Fn;
  if (args.length == fn.arity) return fn.run(args);
  if (args.length < fn.arity) return Part(fn, args);
  return Tail(fn.run(args.sublist(0, fn.arity)), args.sublist(fn.arity));
}
Object? call(Object? f, List<Object?> args) => force(apply(f, args));
/// The value, where a `return x` gets the kind that is needed now.
Object? _as(Object? value, String? type) {
  final now = force(value);
  if (now is! Ret) return now;
  return switch (type) { '[]' => Cons(now.value, nil), 'Maybe' => Data('Just', 'Maybe', 1, [now.value]), 'Either' => Data('Right', 'Either', 1, [now.value]), _ => now };
}

Object? textOf(String text) {
  Object? result = nil;
  final codes = text.runes.toList();
  for (var i = codes.length - 1; i >= 0; i--) { result = Cons(Char(codes[i]), result); }
  return result;
}
Iterable<Object?> items(Object? list) sync* {
  var at = _as(list, '[]');
  while (at is Cons) { yield at.head; at = force(at.tail); }
}
String stringOf(Object? list) => String.fromCharCodes([for (final c in items(list)) (force(c) as Char).code]);

// ---- Numbers: int is Int, BigInt is Integer, double is Double. ----
double _d(Object? x) => x is BigInt ? x.toDouble() : (x as num).toDouble();
BigInt _b(Object? x) => x is BigInt ? x : BigInt.from(x as int);
Object number(Object? x, String? type) => switch (type) {
  'Int' => x is BigInt ? x.toSigned(64).toInt() : x as int, 'Integer' => _b(x), 'Double' || 'Float' => _d(x), _ => x!,
};
Object? _calc(Object? a, Object? b, int Function(int, int) i, BigInt Function(BigInt, BigInt) big, double Function(double, double) d) =>
  a is int && b is int ? i(a, b) : a is double || b is double ? d(_d(a), _d(b)) : big(_b(a), _b(b));
Object _divide(Object? a, Object? b, String how) {
  if (b == 0 || b == BigInt.zero) throw const HaskellError('divide by zero');
  if (a is int && b is int) {
    final q = a ~/ b, r = a.remainder(b), down = r != 0 && (r < 0) != (b < 0);
    return switch (how) { 'quot' => q, 'rem' => r, 'div' => down ? q - 1 : q, _ => down ? r + b : r };
  }
  final x = _b(a), y = _b(b), q = x ~/ y, r = x.remainder(y), down = r != BigInt.zero && r.isNegative != y.isNegative;
  return switch (how) { 'quot' => q, 'rem' => r, 'div' => down ? q - BigInt.one : q, _ => down ? r + y : r };
}
Object? _power(Object? base, Object? exponent) {
  final n = exponent is BigInt ? exponent.toInt() : exponent as int;
  if (n < 0) throw const HaskellError('Negative exponent');
  if (base is BigInt) return n * base.bitLength > 200000 ? throw const HaskellError('This number is too large here.') : base.pow(n);
  if (base is double) { var r = 1.0, b = base, e = n; while (e > 0) { if (e.isOdd) r *= b; b *= b; e >>= 1; } return r; }
  var r = 1, b = base as int, e = n;
  while (e > 0) { if (e.isOdd) r *= b; b *= b; e >>= 1; }
  return r;
}
String showDouble(double d) {
  if (d.isNaN) return 'NaN';
  if (d.isInfinite) return d < 0 ? '-Infinity' : 'Infinity';
  final size = d.abs();
  if (d == 0 || size >= 0.1 && size < 1e7) { final text = d.toString(); return text.contains('.') ? text : '$text.0'; }
  final [digits, power] = d.toStringAsExponential().split('e');
  return '${digits.contains('.') ? digits : '$digits.0'}e${int.parse(power)}';
}
const _names = {7: r'\a', 8: r'\b', 9: r'\t', 10: r'\n', 11: r'\v', 12: r'\f', 13: r'\r', 92: r'\\', 127: r'\DEL', 0: r'\NUL', 27: r'\ESC'};
String _escape(int code) => _names[code] ?? (code < 32 || code > 126 ? '\\$code' : String.fromCharCode(code));
String showString(String text) {
  final result = StringBuffer('"');
  var numbered = false;
  for (final code in text.runes) {
    if (numbered && code >= 48 && code <= 57) result.write(r'\&');
    result.write(code == 34 ? r'\"' : _escape(code));
    numbered = (code < 32 || code > 126) && !_names.containsKey(code);
  }
  return '$result"';
}

/// What the program printed and what was typed, in order.
class Console {
  final String input;
  final int? _limit;
  int _at = 0, length = 0;
  bool echo = true;
  final parts = <(bool typed, String text)>[];
  Console(this.input, [this._limit = 20000]);
  void write(String text, {bool typed = false}) {
    length += text.length;
    if (_limit != null && length > _limit) throw const HaskellError('Stopped, because the program printed too much.');
    if (parts.isNotEmpty && parts.last.$1 == typed) { parts.add((typed, parts.removeLast().$2 + text)); } else { parts.add((typed, text)); }
  }
  String get output => parts.where((p) => !p.$1).map((p) => p.$2).join();
  String line() {
    final end = input.indexOf('\n', _at);
    if (end < 0) throw const NeedsInput();
    final text = input.substring(_at, end);
    _at = end + 1;
    if (echo) write('$text\n', typed: true);
    return text;
  }
  int char() {
    if (_at >= input.length) throw const NeedsInput();
    final code = input.codeUnitAt(_at++);
    if (echo) write(String.fromCharCode(code), typed: true);
    return code;
  }
  String rest() { if (_at >= input.length) throw const NeedsInput(); final text = input.substring(_at); _at = input.length; return text; }
}

class _Scope { final names = <String, int>{}; final _Scope? up; _Scope(this.up); int add(String name) => names[name] ??= names.length; }

/// The program that runs now. Functions of the Prelude need it to know its types.
late Machine current;

/// The definitions of a program, ready to run.
class Machine {
  final Machine? base;
  final Types types;
  final globals = <String, Object?>{};
  final _known = <String>{};
  final _instances = <(String, String), Map<String, Object?>>{};
  Console console;
  Machine(this.types, this.base, this.console);

  void load(Module module) {
    current = this;
    for (final d in module.datas) { for (final c in d.cons) { _known.addAll(c.fields ?? const []); } }
    for (final b in module.binds) { b.name != null ? _known.add(b.name!) : _known.addAll(patternNames(b.pat!)); }
    for (final d in module.datas) {
      for (final field in [for (final c in d.cons) ...?c.fields]) {
        globals[field] = Fn(1, (args) {
          final value = force(args[0]) as Data;
          final at = current.types.con(value.con)?.fields?.indexOf(field) ?? -1;
          if (at < 0) throw HaskellError('${value.con} has no field $field.');
          return value.args[at];
        });
      }
    }
    _binds(module.binds, null, (name, value) => globals[name] = value, null);
    for (final i in module.instances) {
      var head = i.type;
      while (head is TyApp) { head = head.f; }
      final methods = <String, Object?>{};
      for (final bind in i.methods) { methods[bind.name!] = _function(bind, null)(_top); }
      _instances[(i.className, (head as TyCon).name)] = methods;
    }
  }
  static final _top = Env(0, null);
  Map<String, Object?>? _instance(String cls, String type) => _instances[(cls, type)] ?? base?._instance(cls, type);

  // ---- Definitions ----
  void _binds(List<Bind> binds, _Scope? scope, void Function(String, Object?) put, Env? env) {
    for (final bind in binds) { _bind(bind, scope)(env ?? _top, put); }
  }
  void Function(Env, void Function(String, Object?)) _bind(Bind bind, _Scope? scope) {
    if (bind.name case final name?) {
      final code = _function(bind, scope);
      return (env, put) => put(name, bind.clauses.first.$1.isEmpty ? Thunk(() => code(env)) : code(env));
    }
    final inner = _Scope(scope), match = _match(bind.pat!, inner), body = _rhs(bind.clauses.single.$2, scope);
    return (env, put) {
      final own = Env(inner.names.length, env);
      final all = Thunk(() {
        final value = body(env);
        if (identical(value, _noMatch)) throw HaskellError('No condition of this definition is true.', bind.line);
        if (!match(value, own)) throw HaskellError('The value does not fit the pattern.', bind.line);
        return unit;
      });
      for (final MapEntry(:key, :value) in inner.names.entries) { put(key, Thunk(() { force(all); return own.at[value]; })); }
    };
  }
  Code _function(Bind bind, _Scope? scope) {
    final name = bind.name!, count = bind.clauses.first.$1.length;
    Never open() => throw HaskellError('No equation of “$name” fits this value (non-exhaustive patterns).', bind.line);
    if (count == 0) {
      final body = _rhs(bind.clauses.single.$2, scope);
      return (env) { final value = body(env); return identical(value, _noMatch) ? open() : value; };
    }
    final all = [for (final (pats, rhs) in bind.clauses) () {
      final inner = _Scope(scope);
      final tests = [for (final p in pats) _match(p, inner)];
      return (inner, tests, _rhs(rhs, inner));
    }()];
    return (env) => Fn(count, (args) {
      next: for (final (inner, tests, body) in all) {
        final own = Env(inner.names.length, env);
        for (var i = 0; i < count; i++) { if (!tests[i](args[i], own)) continue next; }
        final value = body(own);
        if (!identical(value, _noMatch)) return value;
      }
      open();
    });
  }
  /// Gives [_noMatch] if no guard is true.
  Code _rhs(Rhs rhs, _Scope? scope) {
    if (rhs.where.isNotEmpty) {
      final inner = _Scope(scope);
      final fill = _let(rhs.where, inner), body = _rhs(Rhs(rhs.cases, const [], rhs.guarded), inner);
      return (env) { final own = Env(inner.names.length, env); fill(own); return body(own); };
    }
    if (!rhs.guarded) return code(rhs.cases.single.$2, scope);
    final cases = [for (final (tests, exp) in rhs.cases) () {
      var inner = scope;
      final steps = <Env? Function(Env)>[];
      for (final test in tests) {
        if (test.exp != null && test.pat == null) {
          final condition = code(test.exp!, inner);
          steps.add((env) => identical(force(condition(env)), yes) ? env : null);
        } else { final (next, step) = _step(test, inner); inner = next; steps.add(step); }
      }
      return (steps, code(exp, inner));
    }()];
    return (env) {
      next: for (final (steps, body) in cases) {
        var own = env;
        for (final step in steps) { final after = step(own); if (after == null) continue next; own = after; }
        return body(own);
      }
      return _noMatch;
    };
  }
  /// `let`, or a pattern with a plain value as in guards.
  (_Scope, Env? Function(Env)) _step(Stmt stmt, _Scope? scope) {
    final inner = _Scope(scope);
    if (stmt.binds case final binds?) {
      final fill = _let(binds, inner);
      return (inner, (env) { final own = Env(inner.names.length, env); fill(own); return own; });
    }
    final value = _later(stmt.exp!, scope), match = _match(stmt.pat!, inner);
    return (inner, (env) { final own = Env(inner.names.length, env); return match(value(env), own) ? own : null; });
  }
  void Function(Env) _let(List<Bind> binds, _Scope inner) {
    for (final bind in binds) { (bind.name != null ? [bind.name!] : patternNames(bind.pat!)).forEach(inner.add); }
    final all = [for (final bind in binds) _bind(bind, inner)];
    return (env) { for (final one in all) { one(env, (name, value) => env.at[inner.names[name]!] = value); } };
  }

  // ---- Patterns ----
  bool Function(Object?, Env) _match(Pat p, _Scope scope) {
    switch (p) {
      case PAny(): return (_, _) => true;
      case PVar(:final name): final at = scope.add(name); return (value, env) { env.at[at] = value; return true; };
      case PAs(:final name, :final pat):
        final at = scope.add(name), inner = _match(pat, scope);
        return (value, env) { env.at[at] = value; return inner(value, env); };
      case PLit(:final value, :final kind):
        if (kind == Tok.string) { final text = value as String; return (v, _) => _isText(v, text); }
        if (kind == Tok.char) { final char = Char(value as int); return (v, _) => identical(force(v), char); }
        return (v, _) => _compareNumbers(force(v), value) == 0;
      case PTup(:final items):
        final all = [for (final item in items) _match(item, scope)];
        return (value, env) {
          final data = force(value) as Data;
          for (var i = 0; i < all.length; i++) { if (!all[i](data.args[i], env)) return false; }
          return true;
        };
      case PList(:final items):
        final all = [for (final item in items) _match(item, scope)];
        return (value, env) {
          var at = _as(value, '[]');
          for (final one in all) { if (at is! Cons || !one(at.head, env)) return false; at = force(at.tail); }
          return at is Nil;
        };
      case PCon(name: ':', :final args):
        final head = _match(args[0], scope), tail = _match(args[1], scope);
        return (value, env) { final v = _as(value, '[]'); return v is Cons && head(v.head, env) && tail(v.tail, env); };
      case PCon(:final name, :final args):
        final all = [for (final arg in args) _match(arg, scope)];
        final type = types.con(name)!.type;
        return (value, env) {
          final data = _as(value, type) as Data;
          if (data.con != name) return false;
          for (var i = 0; i < all.length; i++) { if (!all[i](data.args[i], env)) return false; }
          return true;
        };
    }
  }
  static bool _isText(Object? value, String text) {
    var at = force(value);
    for (final code in text.runes) { if (at is! Cons || (force(at.head) as Char).code != code) return false; at = force(at.tail); }
    return at is Nil;
  }

  // ---- Expressions ----
  /// The value for later use: a [Thunk], or the value itself where that costs nothing.
  Code _later(Exp e, _Scope? scope) {
    final now = code(e, scope);
    return switch (e) { Var() || Con() || Lit() || Lam() || Section() => now, _ => (env) => Thunk(() => now(env)) };
  }
  static String? _head(Object? type) => type == null ? null : spine(type as Type).$1;
  static Object? _result(Object? type) { final (name, parts) = spine(type! as Type); return name == '->' ? parts[1] : null; }

  Code code(Exp e, _Scope? scope) {
    switch (e) {
      case Var(:final name):
        var up = 0;
        for (var s = scope; s != null; s = s.up, up++) {
          if (s.names[name] case final at?) {
            return switch (up) { 0 => (env) => env.at[at], 1 => (env) => env.up!.at[at],
              _ => (env) { var own = env; for (var i = 0; i < up; i++) { own = own.up!; } return own.at[at]; } };
          }
        }
        for (Machine? m = this; m != null; m = m.base) {
          final all = m.globals;
          if (m._known.contains(name)) return (_) => all[name];
        }
        return _typed(name, e.type) ?? (throw HaskellError('“$name” cannot be used here.', e.line));
      case Con(:final name): final value = construct(name); return (_) => value;
      case Lit(:final value, :final kind):
        if (kind == Tok.char) { final char = Char(value as int); return (_) => char; }
        if (kind == Tok.string) { final text = value as String; return (_) => textOf(text); }
        final name = _head(e.type), plain = number(value, name ?? (value is BigInt && value.isValidInt ? 'Int' : null));
        return (_) => plain;
      case App():
        final args = <Code>[];
        Exp f = e;
        while (f is App) { args.insert(0, _later(f.x, scope)); f = f.f; }
        final function = code(f, scope);
        if (args.length == 1) { final one = args[0]; return (env) => Tail(function(env), [one(env)]); }
        return (env) => Tail(function(env), [for (final arg in args) arg(env)]);
      case Lam(:final pats, :final body):
        final inner = _Scope(scope), tests = [for (final p in pats) _match(p, inner)], result = code(body, inner);
        return (env) => Fn(pats.length, (args) {
          final own = Env(inner.names.length, env);
          for (var i = 0; i < tests.length; i++) { if (!tests[i](args[i], own)) throw HaskellError('The value does not fit the pattern of this lambda.', e.line); }
          return result(own);
        });
      case Let(:final binds, :final body):
        final inner = _Scope(scope), fill = _let(binds, inner), result = code(body, inner);
        return (env) { final own = Env(inner.names.length, env); fill(own); return result(own); };
      case If(:final test, yes: final then, no: final other):
        final condition = code(test, scope), a = code(then, scope), b = code(other, scope);
        return (env) => identical(force(condition(env)), yes) ? a(env) : b(env);
      case Case(:final on, :final alts):
        final value = _later(on, scope);
        final all = [for (final (pat, rhs) in alts) () { final inner = _Scope(scope); final match = _match(pat, inner); return (inner, match, _rhs(rhs, inner)); }()];
        return (env) {
          final v = value(env);
          for (final (inner, match, body) in all) {
            final own = Env(inner.names.length, env);
            if (!match(v, own)) continue;
            final result = body(own);
            if (!identical(result, _noMatch)) return result;
          }
          throw HaskellError('No case fits this value (non-exhaustive patterns).', e.line);
        };
      case Do(): return _do(e, scope);
      case Tup(:final items):
        final all = [for (final item in items) _later(item, scope)], name = '(${',' * (items.length - 1)})';
        return (env) => Data(name, name, 0, [for (final one in all) one(env)]);
      case ListE(:final items):
        final all = [for (final item in items) _later(item, scope)];
        return (env) { Object? result = nil; for (var i = all.length - 1; i >= 0; i--) { result = Cons(all[i](env), result); } return result; };
      case Range(:final from, :final then, :final to):
        final a = code(from, scope), b = then == null ? null : code(then, scope), c = to == null ? null : code(to, scope);
        return (env) => _range(force(a(env)), b == null ? null : force(b(env)), c == null ? null : force(c(env)));
      case Comp(): return _comprehension(e, scope);
      case Section(:final op, :final left, :final right):
        final f = code(op, scope), x = _later((left ?? right)!, scope), isLeft = left != null;
        return (env) { final g = f(env), v = x(env); return Fn(1, (args) => Tail(g, isLeft ? [v, args[0]] : [args[0], v])); };
      case Neg(:final x): final value = code(x, scope); return (env) => _negate(force(value(env)));
      case Typed(:final x): return code(x, scope);
    }
  }
  static Object _negate(Object? x) => x is BigInt ? -x : x is double ? -x : -(x as int);

  Object? construct(String name) {
    if (name == ':') return Fn(2, (args) => Cons(args[0], args[1]));
    if (name == '()') return unit;
    if (name == 'True') return yes;
    if (name == 'False') return no;
    final info = current.types.con(name)!;
    if (info.args.isEmpty) return Data(name, info.type, info.index);
    return Fn(info.args.length, (args) => Data(name, info.type, info.index, args));
  }

  Object? _range(Object? from, Object? then, Object? to) {
    Object? go(Object? Function(int) at, bool Function(Object?) inside, [int i = 0]) {
      final value = at(i);
      return inside(value) ? Cons(value, Thunk(() => go(at, inside, i + 1))) : nil;
    }
    if (from is double || then is double || to is double) {
      final a = _d(from), step = then == null ? 1.0 : _d(then) - a, end = to == null ? null : _d(to) + step / 2;
      return go((i) => a + i * step, (v) => end == null || (step >= 0 ? (v as double) <= end : (v as double) >= end));
    }
    if (from is Char) {
      final a = from.code, step = then == null ? 1 : (then as Char).code - a, end = to == null ? (step >= 0 ? 0x10ffff : 0) : (to as Char).code;
      return go((i) => Char(a + i * step), (v) => step >= 0 ? (v as Char).code <= end : (v as Char).code >= end);
    }
    if (from is Data) {
      final cons = current.types.data(from.type)!.cons, a = from.index, step = then == null ? 1 : (then as Data).index - a;
      final end = to == null ? (step >= 0 ? cons.length - 1 : 0) : (to as Data).index;
      return go((i) => a + i * step >= 0 && a + i * step < cons.length ? construct(cons[a + i * step]) : null,
        (v) => v != null && (step >= 0 ? (v as Data).index <= end : (v as Data).index >= end));
    }
    if (from is int && then is int? && to is int?) {
      final step = then == null ? 1 : then - from;
      return go((i) => from + i * step, (v) => to == null || (step >= 0 ? (v as int) <= to : (v as int) >= to));
    }
    final a = _b(from), step = then == null ? BigInt.one : _b(then) - a, end = to == null ? null : _b(to);
    return go((i) => a + BigInt.from(i) * step, (v) => end == null || (step.isNegative ? (v as BigInt) >= end : (v as BigInt) <= end));
  }

  Code _comprehension(Comp e, _Scope? scope) {
    // Each part gets the elements that come after it.
    Object? Function(Env, Object?) from(int i, _Scope? scope) {
      if (i == e.quals.length) { final item = _later(e.item, scope); return (env, rest) => Cons(item(env), rest); }
      final qual = e.quals[i];
      if (qual.exp != null && qual.pat == null) {
        final test = code(qual.exp!, scope), next = from(i + 1, scope);
        return (env, rest) => identical(force(test(env)), yes) ? next(env, rest) : rest;
      }
      if (qual.binds != null) {
        final (inner, step) = _step(qual, scope);
        final next = from(i + 1, inner);
        return (env, rest) => next(step(env)!, rest);
      }
      final list = code(qual.exp!, scope), inner = _Scope(scope), match = _match(qual.pat!, inner), next = from(i + 1, inner);
      return (env, rest) {
        Object? go(Object? list) {
          var at = force(list);
          while (at is Cons) {
            final own = Env(inner.names.length, env), tail = at.tail;
            if (match(at.head, own)) return next(own, Thunk(() => go(tail)));
            at = force(tail);
          }
          return rest;
        }
        return go(list(env));
      };
    }
    final all = from(0, scope);
    return (env) => all(env, nil);
  }

  // ---- Actions ----
  Object? run(Object? action) {
    while (true) {
      if (++_steps > stepLimit) throw const HaskellError('Stopped, because the program ran too long. Perhaps a recursion never ends.');
      final now = force(action);
      if (now is Ret) return now.value;
      final result = (now as Action).run();
      if (result is! Next) return result;
      action = result.action;
    }
  }
  Code _do(Do e, _Scope? scope) {
    var inner = scope;
    final isIO = _head(e.type) == 'IO';
    final steps = <(Code?, bool Function(Object?, Env)?, _Scope?, Env? Function(Env)?)>[];
    for (final stmt in e.stmts.take(e.stmts.length - 1)) {
      if (stmt.binds != null) { final (next, step) = _step(stmt, inner); inner = next; steps.add((null, null, null, step)); }
      else if (stmt.pat != null) {
        final value = _later(stmt.exp!, inner), next = _Scope(inner), match = _match(stmt.pat!, next);
        inner = next;
        steps.add((value, match, next, null));
      } else { steps.add((_later(stmt.exp!, inner), null, null, null)); }
    }
    final last = code(e.stmts.last.exp!, inner);
    if (isIO) {
      return (start) => Action(() {
        var env = start;
        for (final (value, match, next, step) in steps) {
          if (step != null) { env = step(env)!; continue; }
          final result = run(value!(env));
          if (match == null) continue;
          final own = Env(next!.names.length, env);
          if (!match(result, own)) throw HaskellError('The value does not fit the pattern before <-.', e.line);
          env = own;
        }
        return Next(last(env));
      });
    }
    Object? go(int i, Env env) {
      if (i == steps.length) return last(env);
      final (value, match, next, step) = steps[i];
      if (step != null) return go(i + 1, step(env)!);
      return bind(value!(env), Fn(1, (args) {
        if (match == null) return go(i + 1, env);
        final own = Env(next!.names.length, env);
        return match(args[0], own) ? go(i + 1, own) : throw HaskellError('The value does not fit the pattern before <-.', e.line);
      }));
    }
    return (env) => go(0, env);
  }
  Object? bind(Object? m, Object? f) {
    final now = force(m);
    if (now is Action) return Action(() { final value = run(now); return Next(Tail(f, [value])); });
    if (now is Ret) return Tail(f, [now.value]);
    if (now is Cons || now is Nil) {
      Object? go(Object? list) { final at = force(list); return at is Cons ? _append(Tail(f, [at.head]), Thunk(() => go(at.tail))) : nil; }
      return go(now);
    }
    final data = now as Data;
    return data.con == 'Just' || data.con == 'Right' ? Tail(f, [data.args[0]]) : data;
  }
  static Object? _append(Object? a, Object? b) {
    var at = force(a);
    if (at is Ret) at = Cons(at.value, nil);
    return at is Cons ? Cons(at.head, Thunk(() => _append((at as Cons).tail, b))) : b;
  }
  Object? _map(Object? f, Object? m) {
    final now = force(m);
    if (now is Action) return Action(() { final value = run(now); return Thunk(() => Tail(f, [value])); });
    if (now is Ret) return Ret(Thunk(() => Tail(f, [now.value])));
    if (now is Nil) return nil;
    if (now is Cons) return Cons(Thunk(() => Tail(f, [now.head])), Thunk(() => _map(f, now.tail)));
    final data = now as Data;
    return data.con == 'Just' || data.con == 'Right' ? Data(data.con, data.type, data.index, [Thunk(() => Tail(f, [data.args[0]]))]) : data;
  }

  // ---- Comparing ----
  static int _compareNumbers(Object? a, Object? b) => a is int && b is int ? a.compareTo(b)
    : a is double || b is double ? _d(a).compareTo(_d(b)) : _b(a).compareTo(_b(b));
  bool equal(Object? a, Object? b) {
    while (true) {
      a = force(a); b = force(b);
      if (a is Ret) a = _as(a, b is Data ? b.type : b is Ret ? 'Maybe' : '[]');
      if (b is Ret) b = _as(b, a is Data ? a.type : '[]');
      if (a is Cons && b is Cons) { if (!equal(a.head, b.head)) return false; a = a.tail; b = b.tail; continue; }
      if (a is Nil || b is Nil) return a is Nil && b is Nil;
      if (a is Char) return identical(a, b);
      if (a is! Data) { return a is double || b is double ? _d(a) == _d(b) : _compareNumbers(a, b) == 0; }
      final other = b as Data;
      if (current._instance('Eq', a.type) case final own?) {
        return own['=='] != null ? identical(call(own['=='], [a, b]), yes) : identical(call(own['/='], [a, b]), no);
      }
      if (a.index != other.index) return false;
      for (var i = 0; i < a.args.length; i++) { if (!equal(a.args[i], other.args[i])) return false; }
      return true;
    }
  }
  int compare(Object? a, Object? b) {
    while (true) {
      a = force(a); b = force(b);
      if (a is Cons && b is Cons) { final first = compare(a.head, b.head); if (first != 0) return first; a = a.tail; b = b.tail; continue; }
      if (a is Nil || b is Nil) return a is Nil ? (b is Nil ? 0 : -1) : 1;
      if (a is Char) return a.code.compareTo((b as Char).code);
      if (a is! Data) return _compareNumbers(a, b);
      final other = b as Data;
      if (current._instance('Ord', a.type) case final own?) {
        if (own['compare'] case final f?) return (call(f, [a, b]) as Data).index - 1;
        if (own['<='] case final f?) return !identical(call(f, [a, b]), yes) ? 1 : identical(call(f, [b, a]), yes) ? 0 : -1;
        if (own['<'] case final f?) return identical(call(f, [a, b]), yes) ? -1 : identical(call(f, [b, a]), yes) ? 1 : 0;
        throw HaskellError('The instance Ord ${a.type} needs compare or <=.');
      }
      if (a.index != other.index) return a.index.compareTo(other.index);
      for (var i = 0; i < a.args.length; i++) { final one = compare(a.args[i], other.args[i]); if (one != 0) return one; }
      return 0;
    }
  }

  // ---- Showing and reading ----
  /// Shows a value. The type is needed for empty lists: "" or [].
  String show(Object? value, Object? type, [int level = 0]) {
    final (name, parts) = type == null ? (null, const <Type>[]) : spine(type as Type);
    final now = _as(value, name);
    if (now is Nil) return parts.isNotEmpty && _head(parts[0]) == 'Char' ? '""' : '[]';
    if (now is Cons) {
      if (force(now.head) is Char) return showString(stringOf(now));
      return '[${[for (final item in items(now)) show(item, parts.isEmpty ? null : parts[0])].join(',')}]';
    }
    if (now is Char) return now.code == 39 ? r"'\''" : "'${_escape(now.code)}'";
    if (now is! Data) {
      final n = number(now, name), text = n is double ? showDouble(n) : '$n';
      return text.startsWith('-') && level > 6 ? '($text)' : text;
    }
    if (now.con == '()') return '()';
    if (now.con.startsWith('(,')) return '(${[for (final (i, arg) in now.args.indexed) show(arg, i < parts.length ? parts[i] : null)].join(',')})';
    if (current._instance('Show', now.type) case final own?) return stringOf(call(own['show'], [now]));
    final info = current.types.con(now.con)!;
    if (now.args.isEmpty) return now.con;
    Object? typeOf(int i) => _replace(info.args[i], {for (final (j, p) in info.params.indexed) if (j < parts.length) p: parts[j]});
    final String text;
    if (info.fields case final fields?) {
      text = '${now.con} {${[for (final (i, field) in fields.indexed) '$field = ${show(now.args[i], typeOf(i))}'].join(', ')}}';
    } else if (now.con.startsWith(':')) {
      text = '${show(now.args[0], typeOf(0), 10)} ${now.con} ${show(now.args[1], typeOf(1), 10)}';
      return level > 9 ? '($text)' : text;
    } else {
      text = '${now.con} ${[for (final (i, arg) in now.args.indexed) show(arg, typeOf(i), 11)].join(' ')}';
    }
    return level > 10 ? '($text)' : text;
  }
  static Type _replace(Type t, Map<TVar, Type> by) { t = prune(t); return t is TVar ? by[t] ?? t : t is TApp ? TApp(_replace(t.f, by), _replace(t.x, by)) : t; }

  Object? read(String text, Object? type) {
    try {
      final all = tokenize(text);
      var at = 0;
      Never wrong() => throw const FormatException();
      Object? value(Object? type) {
        if (all[at].text == '(' && !(_head(type) ?? '').startsWith('(')) { at++; final v = value(type); if (all[at++].text != ')') wrong(); return v; }
        final (name, parts) = spine(type! as Type);
        final minus = all[at].text == '-' && at++ >= 0, token = all[at++];
        if (const {'Int', 'Integer', 'Double', 'Float'}.contains(name)) {
          if (token.kind != Tok.integer && (token.kind != Tok.decimal || name == 'Int' || name == 'Integer')) wrong();
          final n = number(token.value, name);
          return minus ? _negate(n) : n;
        }
        if (minus) wrong();
        if (name == 'Char') return token.kind == Tok.char ? Char(token.value! as int) : wrong();
        if (name == '[]') {
          if (token.kind == Tok.string && _head(parts[0]) == 'Char') return textOf(token.value! as String);
          if (token.text != '[') wrong();
          final result = <Object?>[];
          if (all[at].text == ']') { at++; } else {
            do { result.add(value(parts[0])); } while (all[at++].text == ',');
            if (all[at - 1].text != ']') wrong();
          }
          return result.reversed.fold<Object?>(nil, (rest, one) => Cons(one, rest));
        }
        if (name != null && name.startsWith('(')) {
          if (token.text != '(') wrong();
          final result = [for (final (i, part) in parts.indexed) () { if (i > 0 && all[at++].text != ',') wrong(); return value(part); }()];
          if (all[at++].text != ')') wrong();
          return result.isEmpty ? unit : Data(name, name, 0, result);
        }
        final info = token.kind == Tok.constructor ? current.types.con(token.text) : null;
        if (info == null || info.type != name) wrong();
        final by = {for (final (i, p) in info.params.indexed) p: parts[i]};
        final args = [for (final arg in info.args) value(_replace(arg, by))];
        return args.isEmpty ? construct(token.text) : Data(token.text, info.type, info.index, args);
      }
      final result = value(type);
      return all[at].kind == Tok.end ? result : null;
    } on FormatException { return null; } on HaskellError { return null; }
  }

  // ---- Functions whose result depends on the wanted type ----
  Code? _typed(String name, Object? type) {
    final value = _native[name] ??= _plain(name);
    if (value != null) return (_) => value;
    Object? result() => _result(type);
    Fn one(Object? Function(Object?) f) => Fn(1, (args) => f(args[0]));
    final Object? made = switch (name) {
      'show' => () { final own = spine(type! as Type).$2[0]; return one((x) => textOf(show(x, own))); }(),
      'print' => () { final own = spine(type! as Type).$2[0]; return one((x) => Action(() { _console.write('${show(x, own)}\n'); return unit; })); }(),
      'read' => () { final own = result(); return one((x) => read(stringOf(x), own) ?? (throw HaskellError(_head(own) == null ? 'It is not clear which type is read here.' : 'read cannot read “${stringOf(x)}” as ${showType(own! as Type)} (no parse).'))); }(),
      'readMaybe' => () { final own = spine(result()! as Type).$2[0]; return one((x) { final v = read(stringOf(x), own); return v == null ? const Data('Nothing', 'Maybe', 0) : Data('Just', 'Maybe', 1, [v]); }); }(),
      'fromIntegral' || 'fromInteger' || 'toInteger' || 'realToFrac' => () { final own = _head(result()); return one((x) => number(force(x), own)); }(),
      'truncate' || 'round' || 'floor' || 'ceiling' => () { final own = _head(result()); return one((x) {
        final d = _d(force(x));
        // Haskell rounds a half to the even number.
        final whole = switch (name) { 'truncate' => d.truncateToDouble(), 'floor' => d.floorToDouble(), 'ceiling' => d.ceilToDouble(),
          _ => (d - d.floorToDouble() == .5) ? (d.floorToDouble() % 2 == 0 ? d.floorToDouble() : d.ceilToDouble()) : d.roundToDouble() };
        return number(BigInt.from(whole), own ?? 'Int');
      }); }(),
      'pure' || 'return' => () { final own = _head(result()); return one((x) => switch (own) { 'IO' => Action(() => x), '[]' => Cons(x, nil),
        'Maybe' => Data('Just', 'Maybe', 1, [x]), 'Either' => Data('Right', 'Either', 1, [x]), _ => Ret(x) }); }(),
      'minBound' || 'maxBound' => _bound(name == 'minBound', type! as Type),
      'mempty' => switch (_head(type)) { '[]' => nil, 'Ordering' => const Data('EQ', 'Ordering', 1), 'Maybe' => const Data('Nothing', 'Maybe', 0), _ => Thunk(() => throw const HaskellError('mempty is only supported for lists here.')) },
      'toEnum' => () { final own = result(); return one((x) => _toEnum(force(x), _head(own))); }(),
      'pi' => 3.141592653589793,
      _ => null,
    };
    return made == null ? null : (_) => made;
  }
  Object? _bound(bool low, Type type) {
    final (name, parts) = spine(type);
    if (name == 'Int') return low ? -9223372036854775808 : 9223372036854775807;
    if (name == 'Char') return Char(low ? 0 : 0x10ffff);
    if (name != null && name.startsWith('(,')) return Data(name, name, 0, [for (final p in parts) _bound(low, p)]);
    final cons = name == null ? null : current.types.data(name)?.cons;
    if (cons == null) throw const HaskellError('It is not clear which type is meant. Write it, for example (minBound :: Int).');
    return construct(low ? cons.first : cons.last);
  }
  Object? _toEnum(Object? n, String? type) {
    final i = (number(n, 'Int') as int);
    if (type == 'Char') return Char(i);
    if (type == null || const {'Int', 'Integer', 'Double', 'Float'}.contains(type)) return number(i, type);
    final cons = current.types.data(type)!.cons;
    if (i < 0 || i >= cons.length) throw HaskellError('$type has no value with the number $i.');
    return construct(cons[i]);
  }
  Object _move(Object? x, int by) {
    if (x is Char) return Char(x.code + by);
    if (x is Data) {
      final cons = current.types.data(x.type)!.cons, i = x.index + by;
      if (i < 0 || i >= cons.length) throw HaskellError('${by > 0 ? 'succ' : 'pred'}: ${x.con} is the ${by > 0 ? 'last' : 'first'} value.');
      return construct(cons[i])!;
    }
    return _calc(x, by, (a, b) => a + b, (a, b) => a + b, (a, b) => a + b)!;
  }

  // ---- Functions of the language ----
  final _native = <String, Object?>{};
  Console get _console => current.console;
  Object? _plain(String name) {
    Fn f1(Object? Function(Object?) f) => Fn(1, (a) => f(force(a[0])));
    Fn f2(Object? Function(Object?, Object?) f) => Fn(2, (a) => f(force(a[0]), force(a[1])));
    Fn math(double Function(double) f) => f1((x) => f(_d(x)));
    Fn char(bool Function(String, int) f) => f1((c) => truth(f(String.fromCharCode((c as Char).code), c.code)));
    Object? add(Object? a, Object? b) => _calc(a, b, (a, b) => a + b, (a, b) => a + b, (a, b) => a + b);
    Object? times(Object? a, Object? b) => _calc(a, b, (a, b) => a * b, (a, b) => a * b, (a, b) => a * b);
    Object? fold(Object? f, Object? start, Object? list) {
      var result = start;
      for (final item in items(list)) { result = force(Tail(f, [result, item])); }
      return result;
    }
    bool letter(String c) => c.toLowerCase() != c.toUpperCase();
    return switch (name) {
      'seq' => Fn(2, (a) { force(a[0]); return a[1]; }),
      r'$!' => Fn(2, (a) { force(a[1]); return Tail(a[0], [a[1]]); }),
      'error' => Fn(1, (a) => throw HaskellError('error: ${stringOf(a[0])}')),
      'undefined' => Thunk(() => throw const HaskellError('undefined: this part of the program is not written yet.')),
      '+' => f2(add), '*' => f2(times),
      '-' => f2((a, b) => _calc(a, b, (a, b) => a - b, (a, b) => a - b, (a, b) => a - b)),
      'negate' => f1(_negate),
      'abs' => f1((x) => x is BigInt ? x.abs() : x is double ? x.abs() : (x as int).abs()),
      'signum' => f1((x) => x is BigInt ? BigInt.from(x.sign) : x is double ? x.sign : (x as int).sign),
      'div' || 'mod' || 'quot' || 'rem' => f2((a, b) => _divide(a, b, name)),
      '/' => f2((a, b) => _d(a) / _d(b)),
      '^' => f2(_power),
      '^^' => f2((a, b) { final n = _b(b); final p = _power(_d(a), n.abs()) as double; return n.isNegative ? 1 / p : p; }),
      '**' => f2((a, b) => m.pow(_d(a), _d(b)).toDouble()),
      'logBase' => f2((a, b) => m.log(_d(b)) / m.log(_d(a))),
      'sqrt' => math(m.sqrt), 'exp' => math(m.exp), 'log' => math(m.log), 'sin' => math(m.sin), 'cos' => math(m.cos), 'tan' => math(m.tan),
      '==' => Fn(2, (a) => truth(equal(a[0], a[1]))), '/=' => Fn(2, (a) => truth(!equal(a[0], a[1]))),
      '<' => Fn(2, (a) => truth(compare(a[0], a[1]) < 0)), '<=' => Fn(2, (a) => truth(compare(a[0], a[1]) <= 0)),
      '>' => Fn(2, (a) => truth(compare(a[0], a[1]) > 0)), '>=' => Fn(2, (a) => truth(compare(a[0], a[1]) >= 0)),
      'compare' => Fn(2, (a) { final c = compare(a[0], a[1]); return Data(c < 0 ? 'LT' : c == 0 ? 'EQ' : 'GT', 'Ordering', c < 0 ? 0 : c == 0 ? 1 : 2); }),
      '&&' => Fn(2, (a) => identical(force(a[0]), yes) ? a[1] : no), '||' => Fn(2, (a) => identical(force(a[0]), yes) ? yes : a[1]),
      'length' => Fn(1, (a) { var n = 0; for (var at = force(a[0]); at is Cons; at = force(at.tail)) { if (++_steps > stepLimit) throw const HaskellError('Stopped, because this list never ends.'); n++; } return n; }),
      'foldl' || "foldl'" => Fn(3, (a) => fold(a[0], a[1], a[2])),
      'sum' => Fn(1, (a) => items(a[0]).fold<Object?>(0, (r, x) => add(r, force(x)))),
      'product' => Fn(1, (a) => items(a[0]).fold<Object?>(1, (r, x) => times(r, force(x)))),
      'succ' => f1((x) => _move(x, 1)), 'pred' => f1((x) => _move(x, -1)),
      'fromEnum' => f1((x) => x is Char ? x.code : x is Data ? x.index : x is double ? x.truncate() : number(x, 'Int')),
      'ord' => f1((c) => (c as Char).code), 'chr' => f1((n) => Char(number(n, 'Int') as int)),
      'digitToInt' => f1((c) => int.tryParse(String.fromCharCode((c as Char).code), radix: 16) ?? (throw const HaskellError('digitToInt: this is not a digit.'))),
      'intToDigit' => f1((n) => Char((n as int).toRadixString(16).codeUnitAt(0))),
      'toUpper' => f1((c) { final t = String.fromCharCode((c as Char).code).toUpperCase(); return t.length == 1 ? Char(t.codeUnitAt(0)) : c; }),
      'toLower' => f1((c) { final t = String.fromCharCode((c as Char).code).toLowerCase(); return t.length == 1 ? Char(t.codeUnitAt(0)) : c; }),
      'isAlpha' || 'isLetter' => char((c, code) => letter(c) || c == 'ß'),
      'isUpper' => char((c, code) => letter(c) && c == c.toUpperCase() && c != 'ß'), 'isLower' => char((c, code) => letter(c) && c == c.toLowerCase() || c == 'ß'),
      'sortBy' => Fn(2, (a) {
        // Equal elements keep their order.
        var runs = [for (final item in items(a[1])) [item]];
        while (runs.length > 1) {
          runs = [for (var i = 0; i < runs.length; i += 2) if (i + 1 == runs.length) runs[i] else () {
            final x = runs[i], y = runs[i + 1], both = <Object?>[];
            var j = 0, k = 0;
            while (j < x.length && k < y.length) { both.add((call(a[0], [x[j], y[k]]) as Data).con == 'GT' ? y[k++] : x[j++]); }
            return both..addAll(x.skip(j))..addAll(y.skip(k));
          }()];
        }
        return runs.isEmpty ? nil : runs.single.reversed.fold<Object?>(nil, (rest, one) => Cons(one, rest));
      }),
      'fmap' || r'<$>' => Fn(2, (a) => _map(a[0], a[1])),
      '<*>' => Fn(2, (a) => bind(a[0], Fn(1, (f) => _map(f[0], a[1])))),
      '>>=' => Fn(2, (a) => bind(a[0], a[1])),
      '<>' => Fn(2, (a) => _join(a[0], a[1])),
      'putStr' => Fn(1, (a) => Action(() { for (final c in items(a[0])) { _console.write(String.fromCharCode((force(c) as Char).code)); } return unit; })),
      'putStrLn' => Fn(1, (a) => Action(() { for (final c in items(a[0])) { _console.write(String.fromCharCode((force(c) as Char).code)); } _console.write('\n'); return unit; })),
      'putChar' => f1((c) => Action(() { _console.write(String.fromCharCode((c as Char).code)); return unit; })),
      'getLine' => Action(() => textOf(_console.line())), 'getContents' => Action(() => textOf(_console.rest())),
      'getChar' => Action(() => Char(_console.char())),
      'stdin' || 'stdout' || 'stderr' => const Data('Handle', 'Handle', 0, [0]),
      'hFlush' => Fn(1, (a) => Action(() => unit)), 'hSetBuffering' => Fn(2, (a) => Action(() => unit)),
      'hSetEcho' => Fn(2, (a) => Action(() { _console.echo = identical(force(a[1]), yes); return unit; })),
      _ => null,
    };
  }
  Object? _join(Object? a, Object? b) {
    final now = force(a);
    if (now is Cons || now is Nil) return _append(now, b);
    final x = now as Data;
    if (x.type == 'Ordering') return x.con == 'EQ' ? b : x;
    if (x.con == 'Nothing') return b;
    if (x.con == 'Just') { final y = force(b) as Data; return y.con == 'Nothing' ? x : Data('Just', 'Maybe', 1, [Thunk(() => _join(x.args[0], y.args[0]))]); }
    final y = force(b) as Data;
    return Data(x.con, x.type, 0, [for (var i = 0; i < x.args.length; i++) Thunk(() => _join(x.args[i], y.args[i]))]);
  }
}

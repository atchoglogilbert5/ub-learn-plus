// Reads Haskell code: words, indentation and grammar. It covers what the course uses.

/// What is wrong with a program, in simple words. The line counts from 1; 0 means no place.
class HaskellError implements Exception {
  final String message;
  final int line;
  const HaskellError(this.message, [this.line = 0]);
  @override
  String toString() => line > 0 ? 'Line $line: $message' : message;
}

enum Tok { variable, constructor, operator, consOperator, integer, decimal, char, string, special, end }

class Token {
  final Tok kind;
  final String text;
  final Object? value;
  final int line, column;
  final bool first; // whether it is the first one on its line
  const Token(this.kind, this.text, this.line, this.column, this.first, [this.value]);
}

const _keywords = {'case', 'class', 'data', 'default', 'deriving', 'do', 'else', 'if', 'import', 'in', 'infix', 'infixl', 'infixr',
  'instance', 'let', 'module', 'newtype', 'of', 'then', 'type', 'where', '_'};
const _reservedOperators = {'..', ':', '::', '=', '\\', '|', '<-', '->', '@', '~', '=>'};
const _symbols = '!#\$%&*+./<=>?@\\^|-~:';
const _escapes = {'n': 10, 't': 9, 'r': 13, '\\': 92, "'": 39, '"': 34, '0': 0, 'a': 7, 'b': 8, 'f': 12, 'v': 11};

bool _digit(int c) => c >= 48 && c <= 57;
bool _lower(int c) => c >= 97 && c <= 122 || c == 95 || c > 127 && _isLetter(c) && String.fromCharCode(c).toUpperCase().codeUnitAt(0) != c;
bool _upper(int c) => c >= 65 && c <= 90 || c > 127 && _isLetter(c) && !_lower(c);
bool _isLetter(int c) => String.fromCharCode(c).toLowerCase() != String.fromCharCode(c).toUpperCase();

List<Token> tokenize(String source) {
  final result = <Token>[];
  var at = 0, line = 1, column = 1, first = true;
  int peek([int ahead = 0]) => at + ahead < source.length ? source.codeUnitAt(at + ahead) : -1;
  void step() {
    final c = source.codeUnitAt(at++);
    if (c == 10) { line++; column = 1; first = true; } else if (c == 9) { column += 8 - (column - 1) % 8; } else { column++; }
  }
  int escaped() {
    // After the backslash.
    if (_digit(peek())) {
      var code = 0;
      while (_digit(peek())) { code = code * 10 + peek() - 48; step(); }
      return code;
    }
    final code = _escapes[peek() < 0 ? '' : String.fromCharCode(peek())];
    if (code == null) throw HaskellError('This sign after \\ is not known.', line);
    step();
    return code;
  }
  while (at < source.length) {
    final c = peek();
    if (c == 32 || c == 9 || c == 10 || c == 13) { step(); continue; }
    if (c == 45 && peek(1) == 45) {
      var end = 2;
      while (peek(end) == 45) { end++; }
      if (peek(end) < 0 || !_symbols.contains(String.fromCharCode(peek(end)))) {
        while (at < source.length && peek() != 10) { step(); }
        continue;
      }
    }
    if (c == 123 && peek(1) == 45) {
      final from = line;
      var depth = 0;
      do {
        if (at >= source.length) throw HaskellError('This comment {- has no end -}.', from);
        if (peek() == 123 && peek(1) == 45) { depth++; step(); step(); }
        else if (peek() == 45 && peek(1) == 125) { depth--; step(); step(); }
        else { step(); }
      } while (depth > 0);
      continue;
    }
    final startLine = line, startColumn = column, startFirst = first, start = at;
    first = false;
    void add(Tok kind, [Object? value]) => result.add(Token(kind, source.substring(start, at), startLine, startColumn, startFirst, value));
    if (_lower(c) || _upper(c)) {
      while (at < source.length && (_lower(peek()) || _upper(peek()) || _digit(peek()) || peek() == 39)) { step(); }
      final text = source.substring(start, at);
      add(_keywords.contains(text) ? Tok.special : _upper(c) ? Tok.constructor : Tok.variable);
    } else if (_digit(c)) {
      while (_digit(peek()) || peek() == 95 && _digit(peek(1))) { step(); }
      var decimal = false;
      if (peek() == 46 && _digit(peek(1))) { decimal = true; step(); while (_digit(peek())) { step(); } }
      if ((peek() == 101 || peek() == 69) && (_digit(peek(1)) || peek(1) == 45 && _digit(peek(2)))) {
        decimal = true; step(); step();
        while (_digit(peek())) { step(); }
      }
      final text = source.substring(start, at).replaceAll('_', '');
      add(decimal ? Tok.decimal : Tok.integer, decimal ? double.parse(text) : BigInt.parse(text));
    } else if (c == 34) {
      step();
      final text = <int>[];
      while (peek() != 34) {
        if (peek() < 0 || peek() == 10) throw HaskellError('The closing " of this text is missing.', startLine);
        if (peek() == 92) {
          step();
          if (peek() == 38) { step(); continue; }
          text.add(escaped());
        } else { text.add(peek()); step(); }
      }
      step();
      add(Tok.string, String.fromCharCodes(text));
    } else if (c == 39) {
      step();
      if (peek() == 39) throw HaskellError("Between ' and ' must stand exactly one character.", startLine);
      int code;
      if (peek() == 92) { step(); code = escaped(); } else if (peek() < 0) { code = 0; } else { code = peek(); step(); }
      if (peek() != 39) throw HaskellError("Between ' and ' must stand exactly one character. A text stands between \" and \".", startLine);
      step();
      add(Tok.char, code);
    } else if ('(),;[]`{}'.contains(String.fromCharCode(c))) {
      step();
      add(Tok.special);
    } else if (_symbols.contains(String.fromCharCode(c))) {
      while (peek() >= 0 && _symbols.contains(String.fromCharCode(peek()))) { step(); }
      final text = source.substring(start, at);
      add(_reservedOperators.contains(text) && text != ':' ? Tok.special : text.startsWith(':') ? Tok.consOperator : Tok.operator);
    } else {
      final sign = String.fromCharCode(c);
      throw HaskellError('The sign $sign is not allowed here.${'“”„'.contains(sign) ? ' Use the straight quotes ".' : '‘’‚´'.contains(sign) ? " Use the straight quote '." : ''}', line);
    }
  }
  result.add(Token(Tok.end, '', line + 1, 0, true));
  return result;
}

// ---- The tree of a program ----

sealed class Exp { int line = 0; Object? type; }
class Var extends Exp { final String name; Var(this.name); }
class Con extends Exp { final String name; Con(this.name); }
class Lit extends Exp { final Object value; final Tok kind; Lit(this.value, this.kind); }
class App extends Exp { final Exp f, x; App(this.f, this.x); }
class Lam extends Exp { final List<Pat> pats; final Exp body; Lam(this.pats, this.body); }
class Let extends Exp { final List<Bind> binds; final Exp body; Let(this.binds, this.body); }
class If extends Exp { final Exp test, yes, no; If(this.test, this.yes, this.no); }
class Case extends Exp { final Exp on; final List<(Pat, Rhs)> alts; Case(this.on, this.alts); }
class Do extends Exp { final List<Stmt> stmts; Do(this.stmts); }
class Tup extends Exp { final List<Exp> items; Tup(this.items); }
class ListE extends Exp { final List<Exp> items; ListE(this.items); }
class Range extends Exp { final Exp from; final Exp? then, to; Range(this.from, this.then, this.to); }
class Comp extends Exp { final Exp item; final List<Stmt> quals; Comp(this.item, this.quals); }
/// `(x -)` has only a left side, `(- x)` only a right one.
class Section extends Exp { final Exp op; final Exp? left, right; Section(this.op, this.left, this.right); }
class Neg extends Exp { final Exp x; Neg(this.x); }
class Typed extends Exp { final Exp x; final TypeSig sig; Typed(this.x, this.sig); }

/// `pat <- exp`, `let binds`, or an expression.
class Stmt {
  final Pat? pat; final Exp? exp; final List<Bind>? binds; final int line;
  Stmt(this.line, {this.pat, this.exp, this.binds});
}
class Rhs {
  /// Without guards there is one pair with no conditions.
  final List<(List<Stmt>, Exp)> cases; final List<Bind> where; final bool guarded;
  Rhs(this.cases, this.where, this.guarded);
}

sealed class Pat { int line = 0; Object? type; }
class PVar extends Pat { final String name; PVar(this.name); }
class PAny extends Pat {}
class PLit extends Pat { final Object value; final Tok kind; PLit(this.value, this.kind); }
class PCon extends Pat { final String name; final List<Pat> args; PCon(this.name, this.args); }
class PTup extends Pat { final List<Pat> items; PTup(this.items); }
class PList extends Pat { final List<Pat> items; PList(this.items); }
class PAs extends Pat { final String name; final Pat pat; PAs(this.name, this.pat); }

/// A function or value with its equations, or a pattern that is taken apart.
class Bind {
  final String? name; final Pat? pat; final List<(List<Pat>, Rhs)> clauses; final int line;
  TypeSig? sig;
  Bind(this.line, {this.name, this.pat, required this.clauses});
}

sealed class Ty {}
class TyVar extends Ty { final String name; TyVar(this.name); }
class TyCon extends Ty { final String name; TyCon(this.name); }
class TyApp extends Ty { final Ty f, x; TyApp(this.f, this.x); }
class TypeSig { final List<(String, Ty)> context; final Ty type; final int line; TypeSig(this.context, this.type, this.line); }
Ty tyFun(Ty a, Ty b) => TyApp(TyApp(TyCon('->'), a), b);

class DataDecl {
  final String name; final List<String> params; final List<ConDecl> cons; final List<String> deriving; final int line;
  DataDecl(this.name, this.params, this.cons, this.deriving, this.line);
}
class ConDecl { final String name; final List<Ty> args; final List<String>? fields; ConDecl(this.name, this.args, this.fields); }
class AliasDecl { final String name; final List<String> params; final Ty type; final int line; AliasDecl(this.name, this.params, this.type, this.line); }
class InstanceDecl {
  final List<(String, Ty)> context; final String className; final Ty type; final List<Bind> methods; final int line;
  InstanceDecl(this.context, this.className, this.type, this.methods, this.line);
}
/// `names` is null for the whole module. With `hiding`, all names but these.
class ImportDecl { final String module; final Set<String>? names; final bool hiding; final int line; ImportDecl(this.module, this.names, this.hiding, this.line); }

class Module {
  final imports = <ImportDecl>[]; final datas = <DataDecl>[]; final aliases = <AliasDecl>[];
  final instances = <InstanceDecl>[]; var binds = <Bind>[];
}

typedef Fixity = (int level, String side);
const _fixities = <String, Fixity>{
  '.': (9, 'r'), '!!': (9, 'l'), '^': (8, 'r'), '^^': (8, 'r'), '**': (8, 'r'), '*': (7, 'l'), '/': (7, 'l'), 'div': (7, 'l'), 'mod': (7, 'l'),
  'rem': (7, 'l'), 'quot': (7, 'l'), '+': (6, 'l'), '-': (6, 'l'), ':': (5, 'r'), '++': (5, 'r'), '<>': (6, 'r'), '\\\\': (5, ''),
  '==': (4, ''), '/=': (4, ''), '<': (4, ''), '<=': (4, ''), '>': (4, ''), '>=': (4, ''), 'elem': (4, ''), 'notElem': (4, ''),
  '<\$>': (4, 'l'), '<\$': (4, 'l'), '<*>': (4, 'l'), '*>': (4, 'l'), '<*': (4, 'l'), '&&': (3, 'r'), '||': (2, 'r'),
  '>>': (1, 'l'), '>>=': (1, 'l'), '=<<': (1, 'r'), '\$': (0, 'r'), '\$!': (0, 'r'), 'seq': (0, 'r'), '&': (1, 'l'), 'on': (0, 'l'),
};

class Parser {
  final List<Token> _all;
  final Map<String, Fixity> _fixity = {..._fixities};
  final _columns = <int>[];
  int _at = 0, _opened = -1; // the token that already began an item of its block
  Parser(String source) : _all = tokenize(source) {
    for (var i = 0; i + 1 < _all.length; i++) {
      if (_all[i] case Token(kind: Tok.special, text: 'infix' || 'infixl' || 'infixr')) {
        final hasLevel = _all[i + 1].kind == Tok.integer;
        final level = hasLevel ? (_all[i + 1].value as BigInt).toInt() : 9;
        for (var j = i + (hasLevel ? 2 : 1); j < _all.length && !_all[j].first; j++) {
          if (_all[j].kind != Tok.special) _fixity[_all[j].text] = (level, _all[i].text.substring(5));
        }
      }
    }
  }

  static const _stop = Token(Tok.end, '', 0, 0, false);
  Token get _raw => _all[_at];
  // Between two items of a block nothing can be read: the expression ends there.
  Token get _now => _raw.first && _at != _opened && _columns.isNotEmpty && _raw.column <= _columns.last ? _stop : _raw;
  bool _is(String text) => _now.text == text && _now.kind != Tok.string && _now.kind != Tok.char;
  Token _take() { final now = _now; if (now != _stop && now.kind != Tok.end) _at++; return now; }
  bool _skip(String text) { if (!_is(text)) return false; _at++; return true; }
  Never _fail([String? hint]) {
    final token = _now;
    final line = token == _stop || token.kind == Tok.end ? (_at > 0 ? _all[_at - 1].line : 1) : token.line;
    if (token == _stop || token.kind == Tok.end) throw HaskellError('The code ends too early here. ${hint ?? 'Check brackets, = and the indentation.'}', line);
    throw HaskellError('“${token.text}” does not fit here.${hint == null ? '' : ' $hint'}', line);
  }
  void _need(String text, [String? hint]) { if (!_skip(text)) _fail(hint ?? '“$text” is expected.'); }
  T _on<T extends Object>(int line, T node) {
    if (node case final Exp e when e.line == 0) e.line = line;
    if (node case final Pat p when p.line == 0) p.line = line;
    return node;
  }

  /// Reads the items of a block. They stand in one column, or between { and }.
  void _block(void Function() item) {
    if (_skip('{')) {
      _columns.add(-1);
      while (true) {
        while (_skip(';')) {}
        if (_skip('}')) break;
        item();
        if (!_is(';') && !_is('}')) _fail();
      }
      _columns.removeLast();
      return;
    }
    final column = _raw.column;
    if (_raw.kind == Tok.end || _columns.isNotEmpty && column <= _columns.last) return;
    _columns.add(column);
    _opened = _at;
    while (true) {
      if (_raw.kind == Tok.end) break;
      if (_raw.first && _at != _opened) {
        if (_raw.column != column || const {'where', 'then', 'else', 'of', 'in', ')', ']', ','}.contains(_raw.text) && _raw.kind == Tok.special) break;
        _opened = _at;
      }
      if (_skip(';')) { _opened = _at; continue; }
      item();
      if (_raw.first && _at != _opened || _raw.text == ';' && _raw.kind == Tok.special) continue;
      break;
    }
    _columns.removeLast();
  }

  // ---- Types ----
  TypeSig signature() {
    final line = _now.line, start = _at;
    // A context is only known by the => behind it.
    var depth = 0, hasContext = false;
    for (var i = _at; i < _all.length && _all[i].kind != Tok.end && (i == start || !_all[i].first || _all[i].column > (_columns.isEmpty ? 0 : _columns.last)); i++) {
      final text = _all[i].text;
      if (text == '(' || text == '[') depth++;
      if (text == ')' || text == ']') { depth--; if (depth < 0) break; }
      if (text == '=>' && depth == 0) { hasContext = true; break; }
      if (depth == 0 && (text == '=' || text == ',' || text == ';')) break;
    }
    final context = <(String, Ty)>[];
    if (hasContext) {
      void one() {
        final name = _take();
        if (name.kind != Tok.constructor) throw HaskellError('Before => stand classes such as Eq a or Ord a.', name.line == 0 ? line : name.line);
        context.add((name.text, _typeAtom()));
      }
      if (_skip('(')) {
        while (!_skip(')')) { one(); if (!_is(')')) _need(','); }
      } else { one(); }
      _need('=>');
    }
    return TypeSig(context, type(), line);
  }
  Ty type() {
    final left = _typeApp();
    return _skip('->') ? tyFun(left, type()) : left;
  }
  Ty _typeApp() {
    var result = _typeAtom();
    while (_typeStart) { result = TyApp(result, _typeAtom()); }
    return result;
  }
  bool get _typeStart => _now.kind == Tok.constructor || _now.kind == Tok.variable || _is('(') || _is('[');
  Ty _typeAtom() {
    if (_now.kind == Tok.constructor) return TyCon(_take().text);
    if (_now.kind == Tok.variable) return TyVar(_take().text);
    if (_skip('[')) {
      if (_skip(']')) return TyCon('[]');
      final item = type();
      _need(']');
      return TyApp(TyCon('[]'), item);
    }
    if (_skip('(')) {
      if (_skip(')')) return TyCon('()');
      if (_skip('->')) { _need(')'); return TyCon('->'); }
      final items = [type()];
      while (_skip(',')) { items.add(type()); }
      _need(')');
      return items.length == 1 ? items.single : items.fold<Ty>(TyCon('(${',' * (items.length - 1)})'), TyApp.new);
    }
    _fail('A type is expected, for example Int or [a].');
  }

  // ---- Declarations ----
  Module module() {
    final result = Module();
    if (_is('module')) {
      while (!_is('where')) { if (_raw.kind == Tok.end) _fail('After the module name stands where.'); _at++; }
      _at++;
    }
    final items = <Object>[];
    final indented = _raw;
    if (indented.kind != Tok.end) _block(() => _top(result, items));
    if (_raw.kind != Tok.end) {
      if (_raw.first) throw HaskellError('This line does not begin in the right column.', _raw.line);
      _columns.clear();
      _fail();
    }
    result.binds = _group(items);
    return result;
  }
  void _top(Module into, List<Object> items) {
    final line = _now.line;
    if (_skip('import')) {
      if (_is('qualified') || _all[_at + 1].text == 'qualified') throw HaskellError('“import qualified” is not supported here. Use import without it.', line);
      final name = StringBuffer(_take().text);
      while (_skip('.')) { name.write('.${_take().text}'); }
      if (_is('as')) throw HaskellError('“import … as” is not supported here.', line);
      final hiding = _is('hiding') && _skip('hiding');
      Set<String>? names;
      if (_skip('(')) {
        names = {};
        while (!_skip(')')) {
          final one = _take();
          if (one.kind == Tok.end) _fail();
          if (one.text == '(') { names.add(_take().text); _need(')'); if (_is(',')) _at++; continue; }
          if (one.text != ',') {
            names.add(one.text);
            if (_skip('(')) { while (!_skip(')')) { if (_take().kind == Tok.end) _fail(); } }
          }
        }
      }
      into.imports.add(ImportDecl('$name', names, hiding, line));
    } else if (_is('data') || _is('newtype')) {
      _at++;
      final (name, params) = _head();
      final cons = <ConDecl>[];
      if (_skip('=')) { do { cons.add(_constructor()); } while (_skip('|')); }
      final deriving = <String>[];
      while (_skip('deriving')) {
        if (_skip('(')) {
          while (!_skip(')')) { deriving.add(_className()); if (!_is(')')) _need(','); }
        } else { deriving.add(_className()); }
      }
      into.datas.add(DataDecl(name, params, cons, deriving, line));
    } else if (_skip('type')) {
      final (name, params) = _head();
      _need('=');
      into.aliases.add(AliasDecl(name, params, type(), line));
    } else if (_skip('instance')) {
      final head = signature();
      final methods = <Object>[];
      if (_skip('where')) _block(() => _decl(methods));
      if (head.type case TyApp(f: TyCon(:final name), :final x)) {
        into.instances.add(InstanceDecl(head.context, name, x, _group(methods), line));
      } else { throw HaskellError('After instance stand a class and a type, for example Show Op.', line); }
    } else if (_is('class')) {
      throw HaskellError('Own classes are not supported here.', line);
    } else { _decl(items); }
  }
  String _className() { if (_now.kind != Tok.constructor) _fail('A class such as Show is expected.'); return _take().text; }
  (String, List<String>) _head() {
    if (_now.kind != Tok.constructor) _fail('The name of a type begins with a capital letter.');
    final name = _take().text, params = <String>[];
    while (_now.kind == Tok.variable) { params.add(_take().text); }
    return (name, params);
  }
  ConDecl _constructor() {
    void strict() { if (_is('!')) _at++; }
    if (_now.kind != Tok.constructor || _all[_at + 1].kind == Tok.consOperator) {
      // An operator between two types.
      if (_is('(') && _all[_at + 1].kind == Tok.consOperator) {
        _at++;
        final name = _take().text;
        _need(')');
        final args = <Ty>[];
        while (_typeStart) { args.add(_typeAtom()); }
        return ConDecl(name, args, null);
      }
      if (_now.kind == Tok.variable) _fail('The name of a constructor begins with a capital letter.');
      final left = _typeAtom();
      if (_now.kind != Tok.consOperator) _fail('The name of a constructor is expected.');
      final name = _take().text;
      return ConDecl(name, [left, _typeAtom()], null);
    }
    final name = _take().text;
    final args = <Ty>[];
    if (_skip('{')) {
      final fields = <String>[];
      while (!_skip('}')) {
        final names = [_take().text];
        while (_skip(',')) { names.add(_take().text); }
        _need('::');
        strict();
        final one = type();
        for (final field in names) { fields.add(field); args.add(one); }
        if (!_is('}')) _need(',');
      }
      return ConDecl(name, args, fields);
    }
    strict();
    while (_typeStart) { args.add(_typeAtom()); strict(); }
    return ConDecl(name, args, null);
  }

  /// Adds a [Bind] with one equation, or (names, signature).
  void _decl(List<Object> items) {
    final line = _now.line;
    if (_is('infixl') || _is('infixr') || _is('infix')) {
      while (_now != _stop && _now.kind != Tok.end && !_is(';')) { _at++; }
      return;
    }
    // Signatures: f, g :: type
    var i = _at;
    final names = <String>[];
    while (true) {
      if (_all[i].kind == Tok.variable) { names.add(_all[i].text); i++; }
      else if (_all[i].text == '(' && _all[i + 1].kind == Tok.operator && _all[i + 2].text == ')') { names.add(_all[i + 1].text); i += 3; }
      else { names.clear(); break; }
      if (_all[i].text == ',' && _all[i].kind == Tok.special) { i++; continue; }
      if (_all[i].text != '::') names.clear();
      break;
    }
    if (names.isNotEmpty) {
      _at = i + 1;
      items.add((names, signature()));
      return;
    }
    // An operator between its two parameters: x <+> y = …, or x `plus` y = …
    var depth = 0;
    int? operator;
    for (var i = _at; _all[i].kind != Tok.end && (i == _at || !_all[i].first || _all[i].column > (_columns.isEmpty ? 0 : _columns.last)); i++) {
      final Token(:kind, :text) = _all[i];
      if (kind == Tok.special && (text == '(' || text == '[' || text == '{')) depth++;
      if (kind == Tok.special && (text == ')' || text == ']' || text == '}')) depth--;
      if (depth > 0) continue;
      if (kind == Tok.special && (text == '=' || text == '|')) break;
      if (kind == Tok.operator && !(text == '-' && _all[i + 1].kind == Tok.integer) && text != '!' ||
          kind == Tok.special && text == '`' && _all[i + 1].kind == Tok.variable) { operator = i; break; }
    }
    if (operator != null) {
      final left = _patternOp();
      if (_at != operator) _fail();
      final quoted = _skip('`');
      final name = _take().text;
      if (quoted) _need('`');
      final right = _patternOp();
      items.add(Bind(line, name: name, clauses: [([left, right], _rhs('='))]));
      return;
    }
    if (_now.kind == Tok.variable && _all[_at + 1].text != '@' || _is('(') && _all[_at + 1].kind == Tok.operator && _all[_at + 2].text == ')') {
      final bracket = _skip('(');
      final name = _take().text;
      if (bracket) _need(')');
      final pats = <Pat>[];
      while (_patternStart) { pats.add(_patternAtom()); }
      if (!_is('=') && !_is('|')) _fail(_now == _stop || _now.kind == Tok.end ? 'After the name and its parameters stands =.' : '“=” is expected.');
      items.add(Bind(line, name: name, clauses: [(pats, _rhs('='))]));
      return;
    }
    final pat = _pattern();
    items.add(Bind(line, pat: pat, clauses: [(const [], _rhs('='))]));
  }
  /// Joins the equations of one function, and gives every name its signature.
  List<Bind> _group(List<Object> items) {
    final result = <Bind>[], sigs = <String, TypeSig>{};
    for (final item in items) {
      if (item case (final List<String> names, final TypeSig sig)) {
        for (final name in names) {
          if (sigs.containsKey(name)) throw HaskellError('“$name” has two type signatures.', sig.line);
          sigs[name] = sig;
        }
      } else if (item is Bind) {
        final last = result.lastOrNull;
        if (item.name != null && last?.name == item.name && item.clauses.single.$1.isNotEmpty) {
          if (last!.clauses.first.$1.length != item.clauses.single.$1.length) {
            throw HaskellError('All equations of “${item.name}” need the same number of parameters.', item.line);
          }
          last.clauses.add(item.clauses.single);
        } else { result.add(item); }
      }
    }
    final seen = <String>{};
    for (final bind in result) {
      for (final name in bind.name != null ? [bind.name!] : patternNames(bind.pat!)) {
        if (!seen.add(name)) throw HaskellError('“$name” is defined twice. All equations of one function must stand together.', bind.line);
      }
      bind.sig = sigs.remove(bind.name);
    }
    // A signature may also belong to a name inside a pattern.
    for (final MapEntry(:key, :value) in sigs.entries) {
      if (!seen.contains(key)) throw HaskellError('“$key” has a type signature, but no definition.', value.line);
    }
    return result;
  }
  Rhs _rhs(String sign) {
    final cases = <(List<Stmt>, Exp)>[];
    final guarded = _is('|');
    if (guarded) {
      while (_skip('|')) {
        final tests = [_statement()];
        while (_skip(',')) { tests.add(_statement()); }
        _need(sign, 'After the condition stands $sign.');
        cases.add((tests, expression()));
      }
    } else {
      _need(sign, 'Here $sign is expected.');
      cases.add((const [], expression()));
    }
    final where = <Object>[];
    if (_skip('where')) _block(() => _decl(where));
    return Rhs(cases, _group(where), guarded);
  }

  // ---- Patterns ----
  bool get _patternStart => _now.kind == Tok.variable || _now.kind == Tok.constructor || _now.kind == Tok.integer || _now.kind == Tok.decimal ||
    _now.kind == Tok.char || _now.kind == Tok.string || _is('(') || _is('[') || _is('_') || _is('~') || _is('!');
  Pat _pattern() => _patternOp();
  Pat _patternOp() {
    final line = _now.line;
    final items = [_patternApp()], ops = <String>[];
    while (_now.kind == Tok.consOperator) { ops.add(_take().text); items.add(_patternApp()); }
    // All of them are read from the right, like the colon.
    var result = items.last;
    for (var i = ops.length - 1; i >= 0; i--) { result = _on(line, PCon(ops[i], [items[i], result])); }
    return result;
  }
  Pat _patternApp() {
    final line = _now.line;
    if (_is('-') && _all[_at + 1].kind != Tok.variable) {
      _at++;
      final number = _take();
      return _on(line, switch (number.value) { final BigInt n => PLit(-n, number.kind), final double n => PLit(-n, number.kind), _ => _fail() });
    }
    if (_now.kind == Tok.constructor) {
      final name = _take().text, args = <Pat>[];
      while (_patternStart) { args.add(_patternAtom()); }
      return _on(line, PCon(name, args));
    }
    return _patternAtom();
  }
  Pat _patternAtom() {
    final token = _now;
    switch (token.kind) {
      case Tok.variable:
        _at++;
        if (_skip('@')) return _on(token.line, PAs(token.text, _patternAtom()));
        return _on(token.line, PVar(token.text));
      case Tok.constructor:
        _at++;
        if (_is('{')) throw HaskellError('A pattern with { } is not supported here.', token.line);
        return _on(token.line, PCon(token.text, []));
      case Tok.integer || Tok.decimal || Tok.char || Tok.string:
        _at++;
        return _on(token.line, PLit(token.value!, token.kind));
      default:
    }
    if (_skip('_')) return _on(token.line, PAny());
    if (_skip('~') || _skip('!')) return _patternAtom();
    if (_skip('(')) {
      if (_skip(')')) return _on(token.line, PCon('()', []));
      final items = [_pattern()];
      while (_skip(',')) { items.add(_pattern()); }
      _need(')', 'A bracket ) is missing in this pattern.');
      return items.length == 1 ? items.single : _on(token.line, PTup(items));
    }
    if (_skip('[')) {
      final items = <Pat>[];
      while (!_skip(']')) { items.add(_pattern()); if (!_is(']')) _need(',', 'A bracket ] is missing in this pattern.'); }
      return _on(token.line, PList(items));
    }
    _fail('A pattern is expected here.');
  }

  // ---- Expressions ----
  Exp expression() {
    final line = _now.line;
    final result = _operators();
    return _skip('::') ? _on(line, Typed(result, signature())) : result;
  }
  Exp? _operator() {
    final token = _now;
    if (token.kind == Tok.operator) { _at++; return _on(token.line, Var(token.text)); }
    if (token.kind == Tok.consOperator) { _at++; return _on(token.line, Con(token.text)); }
    if (_is('`')) {
      _at++;
      final name = _take();
      if (name.kind != Tok.variable && name.kind != Tok.constructor) throw HaskellError('Between ` and ` stands the name of a function.', token.line);
      _need('`');
      return _on(token.line, name.kind == Tok.variable ? Var(name.text) : Con(name.text));
    }
    return null;
  }
  static String _nameOf(Exp op) => op is Var ? op.name : (op as Con).name;
  Fixity _fixityOf(Exp op) => _fixity[_nameOf(op)] ?? (9, 'l');
  // The operand and operators of one expression, in the order of the text. A minus in front is null.
  Exp _operators({List<Object?>? into}) {
    final items = into ?? <Object?>[];
    while (true) {
      if (_is('-')) { items.add(_now.line); _at++; }
      items.add(_application());
      final before = _at;
      final op = _operator();
      if (op == null) break;
      if (_is(')') && into != null) { _at = before; break; } // the left part of a section
      items.add(op);
    }
    return _resolve(items);
  }
  Exp _resolve(List<Object?> items) {
    var at = 0;
    late Exp Function(int) climb;
    Exp operand() {
      if (items[at] case final int line) { at++; return _on(line, Neg(climb(7))); }
      return items[at++] as Exp;
    }
    climb = (level) {
      var left = operand();
      var last = (99, 'l');
      while (at < items.length) {
        final op = items[at] as Exp;
        final (own, side) = _fixityOf(op);
        if (own < level) break;
        if (own == last.$1 && (side == '' || side != last.$2)) {
          throw HaskellError('“${_nameOf(op)}” cannot follow the operator before it without brackets.', op.line);
        }
        at++;
        final right = climb(side == 'r' ? own : own + 1);
        left = _on(op.line, App(_on(op.line, App(op, left)), right));
        last = (own, side);
      }
      return left;
    };
    return climb(0);
  }
  Exp _application() {
    final token = _now, line = token.line;
    if (_skip('\\')) {
      if (_skip('case')) { _need('of'); return _on(line, Lam([_on(line, PVar('\\case'))], _on(line, Case(_on(line, Var('\\case')), _alternatives())))); }
      final pats = <Pat>[];
      while (_patternStart) { pats.add(_patternAtom()); }
      if (pats.isEmpty) _fail('After \\ stands a parameter.');
      _need('->', 'After the parameters of a lambda stands ->.');
      return _on(line, Lam(pats, expression()));
    }
    if (_skip('let')) {
      final binds = <Object>[];
      _block(() => _decl(binds));
      if (_raw.text == 'in' && _now == _stop) _opened = _at;
      _need('in', 'After let and its definitions stands in.');
      return _on(line, Let(_group(binds), expression()));
    }
    if (_skip('if')) {
      if (_is('|')) throw HaskellError('An if with | is not supported here. Use guards.', line);
      final test = expression();
      void word(String text) {
        _skip(';');
        if (_raw.text == text && _raw.kind == Tok.special && _columns.isNotEmpty && _raw.column == _columns.last) _opened = _at;
        _need(text, text == 'else' ? 'Every if needs then and else.' : 'After the condition of if stands then.');
      }
      word('then');
      final yes = expression();
      word('else');
      return _on(line, If(test, yes, expression()));
    }
    if (_skip('case')) {
      final on = expression();
      _need('of', 'After case and its value stands of.');
      return _on(line, Case(on, _alternatives()));
    }
    if (_skip('do')) {
      final stmts = <Stmt>[];
      _block(() => stmts.add(_statement()));
      if (stmts.isEmpty) throw HaskellError('This do has no lines. They must be indented.', line);
      if (stmts.last.exp == null || stmts.last.pat != null) throw HaskellError('The last line of do must be an expression.', stmts.last.line);
      return _on(line, Do(stmts));
    }
    var result = _atom();
    while (_expStart) {
      // f $ do …, but also f do … with a block as last argument
      result = _on(line, App(result, _is('\\') || _is('do') || _is('case') || _is('if') || _is('let') ? _fail('Put it in brackets or write \$ in front of it.') : _atom()));
    }
    return result;
  }
  List<(Pat, Rhs)> _alternatives() {
    final alts = <(Pat, Rhs)>[];
    _block(() {
      final pat = _pattern();
      alts.add((pat, _rhs('->')));
    });
    if (alts.isEmpty) _fail('After of stand the cases, each with ->.');
    return alts;
  }
  Stmt _statement() {
    final line = _now.line;
    if (_is('let')) {
      final before = _at, opened = _opened;
      _at++;
      final binds = <Object>[];
      _block(() => _decl(binds));
      if (!_is('in')) return Stmt(line, binds: _group(binds));
      _at = before; _opened = opened;
    }
    // A pattern is only known by the <- behind it.
    var depth = 0;
    for (var i = _at; _all[i].kind != Tok.end && (i == _at || !_all[i].first || _all[i].column > (_columns.isEmpty ? 0 : _columns.last)); i++) {
      final Token(:kind, :text) = _all[i];
      if (kind != Tok.special) continue;
      if (text == '(' || text == '[' || text == '{') depth++;
      if (text == ')' || text == ']' || text == '}') { depth--; if (depth < 0) break; }
      if (depth > 0) continue;
      if (text == '<-') {
        final pat = _pattern();
        _need('<-');
        return Stmt(line, pat: pat, exp: expression());
      }
      if (const {',', ';', '|', '=', '->', 'do', 'of', 'then', 'let', '\\'}.contains(text)) break;
    }
    return Stmt(line, exp: expression());
  }
  bool get _expStart => _now.kind == Tok.variable || _now.kind == Tok.constructor || _now.kind == Tok.integer || _now.kind == Tok.decimal ||
    _now.kind == Tok.char || _now.kind == Tok.string || _is('(') || _is('[') || _is('\\') || _is('do') || _is('case') || _is('if') || _is('let');
  Exp _atom() {
    final token = _now, line = token.line;
    switch (token.kind) {
      case Tok.variable:
        _at++;
        if (_is('{')) throw HaskellError('Changing a record with { } is not supported here.', line);
        return _on(line, Var(token.text));
      case Tok.constructor:
        _at++;
        if (_is('{')) throw HaskellError('Building a record with { } is not supported here. Write the values after the constructor.', line);
        return _on(line, Con(token.text));
      case Tok.integer || Tok.decimal || Tok.char || Tok.string:
        _at++;
        return _on(line, Lit(token.value!, token.kind));
      default:
    }
    if (_skip('(')) return _bracket(line);
    if (_skip('[')) return _list(line);
    if (_is('_')) throw HaskellError('“_” may only stand in a pattern, on the left side.', line);
    _fail(_is('=') ? 'For a comparison write ==.' : 'An expression is expected here.');
  }
  Exp _bracket(int line) {
    if (_skip(')')) return _on(line, Con('()'));
    if (_is(',')) {
      var count = 1;
      while (_skip(',')) { count++; }
      _need(')');
      final names = [for (var i = 0; i < count; i++) ',$i'];
      return _on(line, Lam([for (final name in names) _on(line, PVar(name))], _on(line, Tup([for (final name in names) _on(line, Var(name))]))));
    }
    final before = _at;
    final op = _is('-') && _all[_at + 1].text != ')' ? null : _operator();
    if (op != null) {
      if (_skip(')')) return op;
      final right = _operators();
      _need(')', 'A closing bracket ) is missing.');
      return _on(line, Section(op, null, right));
    }
    _at = before;
    final items = <Object?>[];
    var first = _operators(into: items);
    if (_operator() case final op?) {
      _need(')');
      return _on(line, Section(op, first, null));
    }
    if (_skip('::')) first = _on(line, Typed(first, signature()));
    if (_skip(')')) return first is Var || first is Con ? _on(line, first) : first;
    final all = [first];
    while (_skip(',')) { all.add(expression()); }
    _need(')', 'A closing bracket ) is missing.');
    return _on(line, Tup(all));
  }
  Exp _list(int line) {
    if (_skip(']')) return _on(line, ListE([]));
    final first = expression();
    if (_skip('..')) {
      final to = _is(']') ? null : expression();
      _need(']', 'A closing bracket ] is missing.');
      return _on(line, Range(first, null, to));
    }
    if (_skip('|')) {
      final quals = [_statement()];
      while (_skip(',')) { quals.add(_statement()); }
      _need(']', 'A closing bracket ] is missing.');
      return _on(line, Comp(first, quals));
    }
    final items = [first];
    while (_skip(',')) {
      items.add(expression());
      if (items.length == 2 && _skip('..')) {
        final to = _is(']') ? null : expression();
        _need(']', 'A closing bracket ] is missing.');
        return _on(line, Range(first, items[1], to));
      }
    }
    _need(']', 'A closing bracket ] is missing.');
    return _on(line, ListE(items));
  }
  /// One expression alone, as after ghci>.
  Exp only() {
    _columns.add(0);
    _opened = 0;
    final result = expression();
    if (_raw.kind != Tok.end) _fail();
    return result;
  }
}

Set<String> patternNames(Pat pat) => switch (pat) {
  PVar(:final name) => {name},
  PAs(:final name, :final pat) => {name, ...patternNames(pat)},
  PCon(:final args) => {for (final arg in args) ...patternNames(arg)},
  PTup(:final items) || PList(:final items) => {for (final item in items) ...patternNames(item)},
  _ => const {},
};

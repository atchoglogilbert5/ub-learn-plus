import 'tests/questions.dart';

/// A formula of propositional logic, read from its TeX. An atom has no [sign].
class Formula {
  final String tex, sign;
  final List<Formula> parts;
  /// The TeX of the parts together with their brackets.
  final List<String> pieces;
  const Formula(this.tex, [this.sign = '', this.parts = const [], this.pieces = const []]);

  /// The formula on several lines that are no longer than [width] signs where that is
  /// possible. A new line starts with the sign that joins it to the one before.
  List<String> lines(int width) {
    if (parts.length < 2 || _length(tex) <= width) return [tex];
    final result = <String>[];
    for (final (i, piece) in pieces.indexed) {
      var own = _length(piece) + (i > 0 ? 1 : 0) <= width ? [piece] : parts[i].lines(width - 1);
      if (own.length == 1) { own = [piece]; }
      else if (piece != parts[i].tex) { own.first = '(${own.first}'; own.last = '${own.last})'; }
      result.addAll([if (i > 0) '$sign ${own.first}' else own.first, ...own.skip(1)]);
    }
    return result;
  }
  // Every sign counts as one letter, a wide arrow as two.
  static int _length(String tex) => tex.replaceAll(RegExp(r'\\(Right|Leftright|down)arrow'), 'xx').replaceAll(RegExp(r'\\[a-z]+'), 'x').replaceAll(' ', '').length;

  static final _tokens = RegExp(r'\\(?:neg|land|lor|Rightarrow|Leftrightarrow|downarrow)(?![a-zA-Z])|[A-Z]|[()]|\s+|\\[,;!: ]');
  // The weakest sign comes first. A chain of one sign is one formula with many parts.
  static const _signs = [r'\Leftrightarrow', r'\Rightarrow', r'\lor', r'\land', r'\downarrow'];

  /// Null if the text is anything else, for example a formula with quantifiers or sets.
  static Formula? parse(String tex) {
    final tokens = <(String, int, int)>[];
    for (var at = 0; at < tex.length;) {
      final match = _tokens.matchAsPrefix(tex, at);
      if (match == null) return null;
      if (match[0]!.trim().isNotEmpty && !RegExp(r'^\\[,;!: ]$').hasMatch(match[0]!)) tokens.add((match[0]!, match.start, match.end));
      at = match.end;
    }
    var at = 0;
    String? next() => at < tokens.length ? tokens[at].$1 : null;
    Formula? read(int level) {
      final start = at;
      String source() => tex.substring(tokens[start].$2, tokens[at - 1].$3);
      if (level < _signs.length) {
        final first = read(level + 1);
        if (first == null) return null;
        final parts = [first], pieces = [source()];
        while (next() == _signs[level]) {
          final from = ++at;
          final other = read(level + 1);
          if (other == null) return null;
          parts.add(other);
          pieces.add(tex.substring(tokens[from].$2, tokens[at - 1].$3));
        }
        return parts.length == 1 ? first : Formula(source(), _signs[level], parts, pieces);
      }
      switch (next()) {
        case null || ')': return null;
        case r'\neg':
          at++;
          final part = read(level);
          return part == null ? null : Formula(source(), r'\neg', [part]);
        case '(':
          at++;
          final inner = read(0);
          if (inner == null || next() != ')') return null;
          at++;
          return inner;
        case final name:
          if (name.startsWith(r'\')) return null;
          at++;
          return Formula(name);
      }
    }
    final formula = read(0);
    return at == tokens.length ? formula : null;
  }

  Iterable<String> get atoms => sign.isEmpty ? [tex] : parts.expand((part) => part.atoms);
  /// Everything that needs a column of its own, from the inside to the outside.
  Iterable<Formula> get columns => sign.isEmpty ? const [] : [...parts.expand((part) => part.columns), this];

  bool value(Map<String, bool> atoms) {
    final values = [for (final part in parts) part.value(atoms)];
    return switch (sign) {
      '' => atoms[tex]!,
      r'\neg' => !values.single,
      r'\land' => values.every((one) => one),
      r'\lor' => values.any((one) => one),
      r'\Rightarrow' => _chain(values, (a, b) => !a || b, right: true),
      r'\Leftrightarrow' => _chain(values, (a, b) => a == b),
      _ => _chain(values, (a, b) => !(a || b)),
    };
  }
  static bool _chain(List<bool> values, bool Function(bool, bool) join, {bool right = false}) =>
    right ? values.reversed.reduce((rest, one) => join(one, rest)) : values.reduce(join);
}

/// The truth table for a question of a test: a column for each atom, for each part of
/// the formulas in the question, and for each formula to choose from.
class TruthTable {
  final List<String> atoms;
  final List<Formula> columns;
  const TruthTable(this.atoms, this.columns);
  int get rows => 1 << atoms.length;
  bool atom(int row, int column) => row >> (atoms.length - 1 - column) & 1 == 1;
  bool value(int row, int column) => columns[column].value({for (final (i, name) in atoms.indexed) name: atom(row, i)});

  // Tasks about the form of a formula. A table is no help there, or its columns would even be the answer.
  static final _other = RegExp(r'subformula|syntax tree|clause|resol|tableau|called|horn|marked|branch|commutative|distribut|multiply out|no formula|\\(?:forall|exists|Box|diamond)', caseSensitive: false);
  static final _maths = RegExp(r'\$([^$]+)\$');

  /// Null where a truth table does not help.
  static TruthTable? of(Question question) {
    if (_other.hasMatch(question.text)) return null;
    final asked = [for (final match in _maths.allMatches(question.text)) ?Formula.parse(match[1]!)];
    final columns = <String, Formula>{for (final formula in asked) for (final one in formula.columns) one.tex: one};
    if (columns.isEmpty) return null;
    final atoms = {for (final formula in asked) ...formula.atoms};
    if (atoms.length > 3) return null;
    final choices = [for (final option in question.options)
      if (_maths.stringMatch(option) == option) ?Formula.parse(option.substring(1, option.length - 1))];
    if (choices.length == question.options.length && choices.every((one) => atoms.containsAll(one.atoms))) {
      for (final one in choices) { if (one.sign.isNotEmpty) columns.putIfAbsent(one.tex, () => one); }
    }
    return TruthTable(atoms.toList()..sort(), columns.values.toList());
  }
}

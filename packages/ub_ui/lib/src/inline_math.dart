// Splits text such as r'For $f_{A}(x)=Ax$ the map ...' into pieces to draw.
//
// Simple maths becomes ordinary text in the maths fonts, so it wraps and can be
// selected. Only parts with exponents, indices, roots or matrices need a widget.

sealed class InlinePiece {
  const InlinePiece();
}

enum MathFont { none, italic, main, blackboard, code }

class TextPiece extends InlinePiece {
  final String text;
  final MathFont font;
  const TextPiece(this.text, [this.font = MathFont.none]);
}

class TexPiece extends InlinePiece {
  final String tex;
  const TexPiece(this.tex);
}

const _nbsp = '\u00a0';
const _relations = {
  '=': '=', '<': '<', '>': '>', ':': ':',
  r'\le': '≤', r'\ge': '≥', r'\in': '∈', r'\subseteq': '⊆', r'\equiv': '≡',
  r'\Rightarrow': '⇒', r'\Leftrightarrow': '⇔', r'\to': '→', r'\mapsto': '↦', r'\leftarrow': '←',
  r'\ne': null, r'\notin': null, r'\models': null, r'\nmid': null, r'\approx': '≈', r'\mid': '∣',
};
const _binary = {
  '+': '+', '-': '−', '*': '∗',
  r'\cdot': '⋅', r'\times': '×', r'\circ': '∘', r'\cap': '∩', r'\cup': '∪', r'\setminus': '∖',
  r'\bowtie': '⋈', r'\div': '÷',
  r'\land': '∧', r'\lor': '∨', r'\pm': '±', r'\oplus': '⊕', r'\downarrow': '↓',
};
const _ordinary = {r'\neg': '¬', r'\forall': '∀', r'\exists': '∃', r'\Delta': 'Δ', r'\Gamma': 'Γ', r'\emptyset': '∅', r'\bot': '⊥', r'\ldots': '…'};
// Only the font of the blackboard letters has the two modal operators.
const _modal = {r'\Box': ('□', r'\Box '), r'\diamond': ('◊', r'\Diamond ')};
const _greek = {
  r'\alpha': 'α', r'\beta': 'β', r'\gamma': 'γ', r'\epsilon': 'ϵ', r'\lambda': 'λ', r'\mu': 'μ', r'\theta': 'θ', r'\pi': 'π', r'\rho': 'ρ', r'\sigma': 'σ', r'\varphi': 'φ', r'\psi': 'ψ',
};
const _functions = {r'\dim', r'\ker', r'\det', r'\gcd', r'\max', r'\min', r'\cos', r'\sin', r'\log', r'\arg'};

enum _Kind { ordinary, open, close, relation, binary, punctuation, function, space }

class _Atom {
  final _Kind kind;
  final MathFont font;
  // Null when plain text cannot show this atom.
  String? text;
  String tex;
  _Atom(this.kind, this.tex, this.text, [this.font = MathFont.main]);
}

int _groupEnd(String tex, int open) {
  var depth = 0;
  for (var i = open; i < tex.length; i++) {
    if (tex[i] == r'\') { i++; continue; }
    if (tex[i] == '{') depth++;
    if (tex[i] == '}' && --depth == 0) return i;
  }
  throw FormatException('Unclosed group', tex, open);
}

List<_Atom> _atoms(String tex) {
  final atoms = <_Atom>[];
  final command = RegExp(r'\\(?:[A-Za-z]+|.)');
  var i = 0;
  while (i < tex.length) {
    final char = tex[i];
    if (char == ' ') { i++; continue; }
    if (char == '^' || char == '_' || char == "'") {
      final end = char == "'" ? i : tex[i + 1] == '{' ? _groupEnd(tex, i + 1) : i + 1;
      if (atoms.isEmpty) throw FormatException('Script without base', tex, i);
      atoms.last
        ..tex += tex.substring(i, end + 1)
        ..text = null;
      i = end + 1;
      continue;
    }
    if (char == '{') {
      final end = _groupEnd(tex, i);
      final inner = tex.substring(i + 1, end);
      atoms.add(_Atom(_Kind.ordinary, '{$inner}', inner.length == 1 ? inner : null));
      i = end + 1;
      continue;
    }
    if (char == r'\') {
      final name = command.matchAsPrefix(tex, i)!.group(0)!;
      i += name.length;
      String argument() {
        final end = _groupEnd(tex, i);
        final value = tex.substring(i + 1, end);
        i = end + 1;
        return value;
      }
      if (name == r'\begin') {
        final environment = argument();
        final close = '\\end{$environment}';
        final end = tex.indexOf(close, i);
        if (end < 0) throw FormatException('Unclosed environment', tex);
        atoms.add(_Atom(_Kind.ordinary, '\\begin{$environment}${tex.substring(i, end)}$close', null));
        i = end + close.length;
      } else if (name == r'\mathbb') {
        final letter = argument();
        atoms.add(_Atom(_Kind.ordinary, '\\mathbb{$letter}', letter, MathFont.blackboard));
      } else if (name == r'\text') {
        final value = argument();
        atoms.add(_Atom(_Kind.ordinary, '\\text{$value}', value));
      } else if (name == r'\operatorname') {
        final value = argument();
        atoms.add(_Atom(_Kind.function, '\\operatorname{$value}', value));
      } else if (const {r'\sqrt', r'\bar', r'\underline', r'\mathcal'}.contains(name)) {
        atoms.add(_Atom(_Kind.ordinary, '$name{${argument()}}', null));
      } else if (name == r'\frac' || name == r'\binom') {
        atoms.add(_Atom(_Kind.ordinary, '$name{${argument()}}{${argument()}}', null));
      } else if (_functions.contains(name)) {
        atoms.add(_Atom(_Kind.function, '$name ', name.substring(1)));
      } else if (_relations.containsKey(name)) {
        atoms.add(_Atom(_Kind.relation, '$name ', _relations[name]));
      } else if (_binary.containsKey(name)) {
        atoms.add(_Atom(_Kind.binary, '$name ', _binary[name]));
      } else if (_ordinary.containsKey(name)) {
        atoms.add(_Atom(_Kind.ordinary, '$name ', _ordinary[name]));
      } else if (_modal[name] case (final text, final tex)?) {
        atoms.add(_Atom(_Kind.ordinary, tex, text, MathFont.blackboard));
      } else if (_greek.containsKey(name)) {
        atoms.add(_Atom(_Kind.ordinary, '$name ', _greek[name], MathFont.italic));
      } else if (name == r'\colon') {
        atoms.add(_Atom(_Kind.punctuation, '$name ', ':'));
      } else if (name == r'\{') {
        atoms.add(_Atom(_Kind.open, name, '{'));
      } else if (name == r'\}') {
        atoms.add(_Atom(_Kind.close, name, '}'));
      } else if (name == r'\,' || name == r'\ ') {
        atoms.add(_Atom(_Kind.space, name, _nbsp));
      } else if (name == r'\sum') {
        atoms.add(_Atom(_Kind.function, '$name ', null));
      } else {
        throw FormatException('Unknown command $name', tex);
      }
      continue;
    }
    i++;
    if ('([{'.contains(char)) {
      atoms.add(_Atom(_Kind.open, char, char));
    } else if (')]'.contains(char)) {
      atoms.add(_Atom(_Kind.close, char, char));
    } else if (_relations.containsKey(char)) {
      atoms.add(_Atom(_Kind.relation, char, _relations[char]));
    } else if (_binary.containsKey(char)) {
      atoms.add(_Atom(_Kind.binary, char, _binary[char]));
    } else if (char == ',' || char == ';') {
      atoms.add(_Atom(_Kind.punctuation, char, char));
    } else {
      final letter = RegExp('[A-Za-z]').hasMatch(char);
      atoms.add(_Atom(_Kind.ordinary, char, char, letter ? MathFont.italic : MathFont.main));
    }
  }
  return atoms;
}

// Two backticks on each side allow backticks inside the code.
final _code = RegExp('``(.+?)``(?!`)|`([^`]+)`');

/// Parses text with maths between dollar signs and code between backticks.
List<InlinePiece> parseInline(String source) {
  final pieces = <InlinePiece>[];
  var end = 0;
  void text(String value) {
    if (value.contains('`')) throw FormatException('Unbalanced backticks', source);
    _parseMath(value, pieces);
  }
  for (final match in _code.allMatches(source)) {
    text(source.substring(end, match.start));
    final code = match[1] ?? match[2]!;
    // Short code stays on one line.
    pieces.add(TextPiece(code.length <= 16 ? code.replaceAll(' ', _nbsp) : code, MathFont.code));
    end = match.end;
  }
  text(source.substring(end));
  return pieces;
}

// Selection, projection, renaming or aggregation with a lower index in words.
final _algebra = RegExp(r'\\(?:pi|sigma|rho|mathcal\{G\})_\{\\text');

/// Whether a formula of relational algebra is too long for one line of a phone.
bool isLongAlgebra(String tex) => _algebra.hasMatch(tex) && tex.replaceAll(RegExp(r'\\[A-Za-z]+|[ {}_\\]'), '').length > 50;

void _parseMath(String source, List<InlinePiece> pieces) {
  final parts = source.split(r'$');
  if (parts.length.isEven) throw FormatException('Unbalanced dollar signs', source);
  void add(String text, MathFont font) {
    if (text.isEmpty) return;
    final last = pieces.lastOrNull;
    if (last is TextPiece && last.font == font) {
      pieces.last = TextPiece(last.text + text, font);
    } else {
      pieces.add(TextPiece(text, font));
    }
  }
  for (var p = 0; p < parts.length; p++) {
    if (p.isEven) { add(parts[p], MathFont.none); continue; }
    final atoms = _atoms(parts[p]);
    // Short maths stays on one line. Longer maths may break after a relation or
    // comma outside brackets (inside a set, also after a comma), and after an
    // operator only where the part between two relations is long itself.
    final widths = [for (final atom in atoms) atom.text?.length ?? atom.tex.length ~/ 3 + 1];
    final total = widths.fold(0, (sum, width) => sum + width);
    // Relational algebra is nested, so its operators are nearly always in brackets.
    final algebra = total > 24 && _algebra.hasMatch(parts[p]);
    int partWidth(int index) {
      var first = index, last = index;
      while (first > 0 && atoms[first - 1].kind != _Kind.relation) { first--; }
      while (last < atoms.length - 1 && atoms[last + 1].kind != _Kind.relation) { last++; }
      return widths.sublist(first, last + 1).fold(0, (sum, width) => sum + width);
    }
    final chunks = <List<_Atom>>[[]];
    final brackets = <String>[];
    for (var i = 0; i < atoms.length; i++) {
      final atom = atoms[i];
      chunks.last.add(atom);
      if (atom.kind == _Kind.open) brackets.add(atom.tex);
      if (atom.kind == _Kind.close && brackets.isNotEmpty) brackets.removeLast();
      final previous = i == 0 ? null : atoms[i - 1].kind;
      final sign = atom.kind == _Kind.binary &&
          (previous == null || const {_Kind.relation, _Kind.binary, _Kind.open, _Kind.punctuation}.contains(previous));
      final outside = brackets.isEmpty;
      final inSet = brackets.length == 1 && brackets.single == r'\{';
      if (i < atoms.length - 1 && !sign && total > 14 && (
          algebra && const {_Kind.relation, _Kind.binary}.contains(atom.kind) ||
          outside && const {_Kind.relation, _Kind.punctuation}.contains(atom.kind) ||
          outside && atom.kind == _Kind.binary && partWidth(i) > 22 ||
          inSet && atom.kind == _Kind.punctuation)) {
        chunks.add([]);
      }
    }
    for (var c = 0; c < chunks.length; c++) {
      final chunk = chunks[c];
      final last = c == chunks.length - 1;
      if (chunk.any((atom) => atom.text == null)) {
        var before = '', after = '';
        // A widget can be torn from the punctuation next to it at a line end,
        // so that punctuation is drawn as part of the widget.
        final preceding = c == 0 ? pieces.lastOrNull : null;
        if (preceding is TextPiece && preceding.font == MathFont.none) {
          final text = preceding.text;
          before = RegExp(r'[(\[]*$').firstMatch(text)!.group(0)!;
          pieces.removeLast();
          if (text.length > before.length) pieces.add(TextPiece(text.substring(0, text.length - before.length)));
        }
        if (last && p + 1 < parts.length) {
          after = RegExp(r'^[.,;:!?)\]-]*').firstMatch(parts[p + 1])!.group(0)!;
          parts[p + 1] = parts[p + 1].substring(after.length);
        }
        String text(String value) => value.isEmpty ? '' : '\\text{$value}';
        // The empty group gives a final operator its usual spacing.
        final operator = !last && chunk.last.kind == _Kind.binary;
        pieces.add(TexPiece('${text(before)}${chunk.map((atom) => atom.tex).join()}${operator ? '{}' : ''}${text(after)}'));
        if (!last && !operator) add(' ', MathFont.main);
        continue;
      }
      for (var i = 0; i < chunk.length; i++) {
        final atom = chunk[i];
        final previous = i > 0 ? chunk[i - 1] : c > 0 ? chunks[c - 1].last : null;
        final end = i == chunk.length - 1;
        final gap = end && !last ? ' ' : end ? '' : _nbsp;
        final sign = atom.kind == _Kind.binary && (previous == null ||
            const {_Kind.relation, _Kind.binary, _Kind.open, _Kind.punctuation}.contains(previous.kind));
        switch (atom.kind) {
          case _Kind.relation:
            add('${i == 0 ? '' : _nbsp}${atom.text}$gap', atom.font);
          case _Kind.binary when !sign:
            add('${i == 0 ? '' : _nbsp}${atom.text}$gap', atom.font);
          case _Kind.punctuation:
            add('${atom.text}$gap', atom.font);
          case _Kind.function:
            final bracket = !end && chunk[i + 1].kind == _Kind.open;
            final glued = previous != null && const {_Kind.ordinary, _Kind.function, _Kind.close}.contains(previous.kind) && i > 0;
            add('${glued && previous.kind != _Kind.function ? _nbsp : ''}${atom.text}${bracket || end ? '' : _nbsp}', atom.font);
          default:
            add(atom.text!, atom.font);
        }
      }
    }
  }
}

/// The same text without its maths and code, for searching words.
String withoutMath(String source) => source.replaceAll(_code, ' ').replaceAll(RegExp(r'\$[^$]*\$'), ' ');

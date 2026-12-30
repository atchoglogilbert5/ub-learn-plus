import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'inline_math.dart';

/// Colours by meaning. A meaning has the same colour in ordinary text, formulas,
/// tables and program code: the set ℕ looks like the type `Int`, for example.
enum Tone {
  type(Color(0xff7dd3fc), Color(0xff0369a1)), // Types and number sets
  value(Color(0xfffcd34d), Color(0xff9a5b00)), // Numbers, amounts, texts, True and False
  keyword(Color(0xffc4a7ff), Color(0xff6d28d9)), // Keywords, λ and logical connectives
  operator(Color(0xfff9a8d4), Color(0xffbe185d)), // Operators, relations and arrows
  function(Color(0xffbef264), Color(0xff4d7c0f)), // Functions
  variable(Color(0xffffa98f), Color(0xffc2410c)), // Variables, parameters and atoms
  term(Color(0xff5eead4), Color(0xff0f766e)), // Technical terms with a definition
  comment(Color(0xff8b98a5), Color(0xff64748b)); // Comments and the GHCi prompt

  final Color onDark, onLight;
  const Tone(this.onDark, this.onLight);
  Color color(bool dark) => dark ? onDark : onLight;
}

typedef ToneRange = ({int start, int end, Tone tone});

const _logic = '∧∨¬⇒⇔∀∃□◇⊕';
const _namedFunctions = {'dim', 'ker', 'det', 'gcd', 'max', 'min', 'cos', 'sin', 'log', 'arg'};
const _functionLetters = {'f', 'g', 'h'};

/// The coloured parts of one piece of a text.
List<ToneRange> tonesOf(TextPiece piece, {Set<String> functions = const {}}) => switch (piece.font) {
  MathFont.none => _proseTones(piece.text),
  MathFont.code => codeTones(piece.text, functions: functions),
  MathFont.blackboard => [(start: 0, end: piece.text.length, tone: Tone.type)],
  MathFont.italic => [
    for (var i = 0; i < piece.text.length; i++) (start: i, end: i + 1, tone: _letterTone(piece.text[i])),
  ],
  MathFont.main => [
    for (final match in _mainTokens.allMatches(piece.text))
      if (_mainTone(match) case final tone?) (start: match.start, end: match.end, tone: tone),
  ],
};

Tone _letterTone(String letter) => letter == 'λ' ? Tone.keyword
    : _functionLetters.contains(letter) ? Tone.function : Tone.variable;

final _mainTokens = RegExp(r'(\d+(?:\.\d+)?|∅)|([A-Za-z]+)|([^\s\w()\[\]{},;.…|\u00a0])');
Tone? _mainTone(Match match) => match[1] != null ? Tone.value
    : match[2] != null ? (_namedFunctions.contains(match[2]) ? Tone.function : null)
    : _logic.contains(match[0]!) ? Tone.keyword : Tone.operator;

// Amounts, connectives written as words, letters such as P in "P=1", and signs of a calculation.
final _proseTokens = RegExp(
  r'((?<![\w.,/])[€£]?\d+(?:[.,]\d+)*(?:\s?[%€]|(?!\w)))|\b(AND|OR|NOT|XOR)(?:s\b|\b)|\b([A-Z])(?=\s?=)|([=×÷≤≥→⇒]|(?<=\s)[+−<>](?=\s))');
List<ToneRange> _proseTones(String text) => [
  for (final match in _proseTokens.allMatches(text))
    (start: match.start, end: match.end, tone: match[1] != null ? Tone.value
        : match[2] != null ? Tone.keyword : match[3] != null ? Tone.variable : Tone.operator),
];

// Program code ------------------------------------------------------------

final _codeTokens = RegExp(
  r'''(--(?![!#$%&*+./<=>?@\\^|~:-]).*)|("(?:[^"\\\n]|\\.)*"|'(?:[^'\\\n]|\\.)')|(^ghci>)|\b(case|class|data|deriving|do|else|if|import|in|instance|let|module|of|otherwise|then|type|where)\b(?!')|\b(True|False)\b|\b([A-Z][\w']*)|\b(\d+(?:\.\d+)?)\b|([a-z_][\w']*)|([-+*/=<>|&:!.\\^$%?~@#]+)''',
  multiLine: true);

// Functions of the standard library that the courses use.
const _library = {
  'abs', 'all', 'and', 'any', 'concat', 'concatMap', 'const', 'curry', 'div', 'divMod', 'drop', 'dropWhile', 'elem', 'even',
  'filter', 'flip', 'foldl', 'foldr', 'fromIntegral', 'fst', 'getChar', 'getLine', 'head', 'id', 'init', 'isDigit', 'isUpper',
  'iterate', 'last', 'length', 'lines', 'lookup', 'map', 'mapM_', 'max', 'maximum', 'min', 'minimum', 'mod', 'negate', 'not',
  'notElem', 'null', 'odd', 'or', 'print', 'product', 'putChar', 'putStr', 'putStrLn', 'read', 'repeat', 'replicate', 'return',
  'reverse', 'show', 'snd', 'span', 'splitAt', 'sqrt', 'sum', 'tail', 'take', 'takeWhile', 'toLower', 'toUpper', 'uncurry',
  'unlines', 'unwords', 'words', 'zip', 'zipWith',
};

/// The functions that a program defines at the beginning of its lines: names
/// with parameters, a lambda or a function type. Plain values do not count.
Iterable<String> functionsDefinedIn(String code) => [
  for (final match in _definitions.allMatches(code))
    if (!const {'case', 'class', 'data', 'import', 'instance', 'module', 'type', 'where'}.contains(match[1])) match[1]!,
];
final _definitions = RegExp(r"^([a-z_][\w']*)(?= *::[^\n]*(?:->|\bIO\b)| *= *\\| +[^=:|\s][^=|\n]*[=|])", multiLine: true);

/// The coloured parts of Haskell code. [functions] are names defined elsewhere.
List<ToneRange> codeTones(String code, {Set<String> functions = const {}}) {
  final session = code.contains(RegExp('^ghci>', multiLine: true));
  final known = {..._library, ..._functionLetters, ...functions, if (!session) ...functionsDefinedIn(code)};
  final ranges = <ToneRange>[];
  var lineEnd = -1;
  var output = false; // A line that GHCi printed: its words are not program code.
  var parameters = false; // Between the backslash and the arrow of a lambda.
  for (final match in _codeTokens.allMatches(code)) {
    if (match.start > lineEnd) {
      final start = match.start == 0 ? 0 : code.lastIndexOf('\n', match.start - 1) + 1;
      final next = code.indexOf('\n', match.start);
      lineEnd = next < 0 ? code.length : next;
      output = session && !code.startsWith('ghci>', start);
      parameters = false;
    }
    void add(Tone tone, [int? start, int? end]) =>
      ranges.add((start: start ?? match.start, end: end ?? match.end, tone: tone));
    if (match[1] != null || match[3] != null) {
      add(Tone.comment);
    } else if (match[2] != null || match[5] != null || match[7] != null) {
      add(Tone.value);
    } else if (match[4] != null) {
      if (!output) add(Tone.keyword);
    } else if (match[6] != null) {
      add(Tone.type);
    } else if (match[8] case final name?) {
      if (output || name == '_') continue;
      final quoted = match.start > 0 && code[match.start - 1] == '`';
      add(!parameters && (quoted || known.contains(name)) ? Tone.function : Tone.variable);
    } else if (match[9] case final sign?) {
      if (output) continue;
      if (sign.endsWith(r'\')) {
        // The backslash of a lambda is its λ.
        if (sign.length > 1) add(Tone.operator, match.start, match.end - 1);
        add(Tone.keyword, match.end - 1);
        parameters = true;
      } else {
        add(Tone.operator);
        if (sign == '->') parameters = false;
      }
    }
  }
  return ranges;
}

// Formulas ----------------------------------------------------------------

final _texTokens = RegExp(
  r'(\\begin\{array\}\{[^}]*\}|\\(?:begin|end|text|operatorname|mathrm|mathcal)\{[^}]*\}|\\(?:left|right|big|Big|bigl|bigr)(?![A-Za-z])(?:\\[A-Za-z]+|\\.|.))|(\\mathbb(?:\{[^}]*\}|\s*[A-Z]))|(\\not(?![A-Za-z])\s*(?:\\[A-Za-z]+|.)|\\[A-Za-z]+|\\.)|(\d+(?:\.\d+)?)|([A-Za-z])|([=<>+*:-])');
const _texLogic = {r'\land', r'\lor', r'\neg', r'\Rightarrow', r'\Leftrightarrow', r'\forall', r'\exists', r'\Box', r'\diamond', r'\oplus', r'\lambda', r'\iff', r'\Longrightarrow'};
const _texVariables = {r'\alpha', r'\beta', r'\gamma', r'\epsilon', r'\theta', r'\pi', r'\varphi', r'\psi'};
const _texOperators = {
  r'\le', r'\ge', r'\in', r'\notin', r'\ne', r'\subseteq', r'\equiv', r'\to', r'\mapsto', r'\leftarrow', r'\cdot', r'\times',
  r'\circ', r'\cap', r'\cup', r'\setminus', r'\pm', r'\sum', r'\div', r'\approx', r'\models', r'\vdash', r'\geq', r'\cong', r'\mid',
};

final _beforeArgument = RegExp(r'(?:[\^_]|\\(?:pmod|bar|overline|sqrt|mathcal)|\\(frac|binom))\s*$');

/// The same formula with the colour of each meaning written into its TeX.
String colouredTex(String tex, bool dark) {
  final result = StringBuffer();
  var end = 0;
  for (final match in _texTokens.allMatches(tex)) {
    final token = match[0]!;
    final Tone? tone;
    if (match[1] != null) {
      tone = null;
    } else if (match[2] != null) {
      tone = Tone.type;
    } else if (match[3] != null) {
      tone = _texLogic.contains(token) ? Tone.keyword : _texVariables.contains(token) ? Tone.variable
          : _texOperators.contains(token) || token.startsWith(r'\not') ? Tone.operator
          : _namedFunctions.contains(token.substring(1)) ? Tone.function
          : token == r'\emptyset' || token == r'\varnothing' ? Tone.value : null;
    } else if (match[4] != null) {
      tone = Tone.value;
    } else if (match[5] != null) {
      tone = _letterTone(token);
    } else {
      tone = Tone.operator;
    }
    if (tone == null) continue;
    final hex = (tone.color(dark).toARGB32() & 0xffffff).toRadixString(16).padLeft(6, '0');
    result.write(tex.substring(end, match.start));
    String coloured(String part) => '\\textcolor{#$hex}{$part}';
    // An exponent, or an argument without braces as in \pmod m.
    final before = _beforeArgument.firstMatch(tex.substring(0, match.start));
    if (before == null) {
      result.write(coloured(token));
    } else if (match[4] == null) {
      result.write('{${coloured(token)}}');
    } else {
      // Only one digit belongs to the exponent in x^12, but two to \frac12.
      final own = math.min(before[1] == null ? 1 : 2, token.length);
      for (var i = 0; i < own; i++) { result.write('{${coloured(token[i])}}'); }
      if (own < token.length) result.write(coloured(token.substring(own)));
    }
    end = match.end;
  }
  result.write(tex.substring(end));
  return result.toString();
}

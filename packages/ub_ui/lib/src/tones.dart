import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'inline_math.dart';

/// Three colours by meaning; everything else keeps the text colour. A meaning
/// looks the same in ordinary text, formulas, tables and program code: the set ℕ
/// has the colour of the type `Int`, for example.
enum Tone {
  type(Color(0xff7dd3fc), Color(0xff0369a1)), // Types and number sets
  value(Color(0xfffcd34d), Color(0xff9a5b00)), // Numbers, amounts, texts, True and False
  keyword(Color(0xffc4a7ff), Color(0xff6d28d9)), // Keywords, λ and logical connectives
  comment(Color(0xff8b98a5), Color(0xff64748b)); // Grey: comments and the GHCi prompt

  final Color onDark, onLight;
  const Tone(this.onDark, this.onLight);
  Color color(bool dark) => dark ? onDark : onLight;
}

typedef ToneRange = ({int start, int end, Tone tone});

/// The coloured parts of one piece of a text.
List<ToneRange> tonesOf(TextPiece piece) => switch (piece.font) {
  MathFont.none => _find(_prose, piece.text, const [Tone.value, Tone.keyword]),
  MathFont.code => _find(_code, piece.text, const [Tone.comment, Tone.value, Tone.keyword, Tone.type]),
  MathFont.blackboard => [(start: 0, end: piece.text.length, tone: Tone.type)],
  MathFont.italic => _find(_lambda, piece.text, const [Tone.keyword]),
  MathFont.main => _find(_main, piece.text, const [Tone.value, Tone.keyword]),
};

// Group n of the pattern has tone n.
List<ToneRange> _find(RegExp pattern, String text, List<Tone> tones) => [
  for (final match in pattern.allMatches(text))
    for (final (i, tone) in tones.indexed)
      if (match[i + 1] != null) (start: match.start, end: match.end, tone: tone),
];

final _lambda = RegExp('(λ)');
final _main = RegExp(r'(\d+(?:\.\d+)?|∅)|([∧∨¬⇒⇔∀∃□◇⊕])');
// Amounts and connectives written as words.
final _prose = RegExp(r'((?<![\w.,/])[€£]?\d+(?:[.,]\d+)*(?:\s?[%€]|(?!\w)))|\b(AND|OR|NOT|XOR)(?:s\b|\b)');
// The backslash of a lambda is its λ. Lower-case names match last, without a
// group, so that no digit inside x1 counts as a number.
final _code = RegExp(
  r'''(--(?![!#$%&*+./<=>?@\\^|~:-]).*|^ghci>)|("(?:[^"\\\n]|\\.)*"|'(?:[^'\\\n]|\\.)'|\b(?:True|False)\b|\b\d+(?:\.\d+)?\b)|(\b(?:case|class|data|deriving|do|else|if|import|in|instance|let|module|of|otherwise|then|type|where)\b(?!')|\\(?=[a-z_(\[]))|(\b[A-Z][\w']*)|[a-z_][\w']*''',
  multiLine: true);

// Groups: skipped, set, command, number.
final _tex = RegExp(
  r'(\\begin\{array\}\{[^}]*\}|\\(?:begin|end|text|operatorname|mathrm|mathcal)\{[^}]*\})|(\\mathbb(?:\{[^}]*\}|\s*[A-Z]))|(\\[A-Za-z]+|\\.)|(\d+(?:\.\d+)?)');
const _texLogic = {r'\land', r'\lor', r'\neg', r'\Rightarrow', r'\Leftrightarrow', r'\forall', r'\exists', r'\Box', r'\diamond', r'\oplus', r'\lambda', r'\iff', r'\Longrightarrow'};
final _beforeArgument = RegExp(r'(?:[\^_]|\\(?:pmod|bar|overline|sqrt|mathcal)|\\(frac|binom))\s*$');

/// The same formula with the colour of each meaning written into its TeX.
String colouredTex(String tex, bool dark) {
  final result = StringBuffer();
  var end = 0;
  for (final match in _tex.allMatches(tex)) {
    final token = match[0]!;
    final tone = match[2] != null ? Tone.type
        : match[4] != null || token == r'\emptyset' || token == r'\varnothing' ? Tone.value
        : _texLogic.contains(token) ? Tone.keyword : null;
    // The sign after \not belongs to it.
    if (tone == null || tex.substring(0, match.start).trimRight().endsWith(r'\not')) continue;
    final hex = (tone.color(dark).toARGB32() & 0xffffff).toRadixString(16).padLeft(6, '0');
    result.write(tex.substring(end, match.start));
    String coloured(String part) => '\\textcolor{#$hex}{$part}';
    // An exponent, or an argument without braces as in \pmod 5.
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

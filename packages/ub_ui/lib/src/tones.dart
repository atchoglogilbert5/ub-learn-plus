import 'package:flutter/material.dart';

/// The colours of program code.
enum Tone {
  type(Color(0xff7dd3fc), Color(0xff0369a1)),
  keyword(Color(0xffc4a7ff), Color(0xff6d28d9)),
  comment(Color(0xff8b98a5), Color(0xff64748b)); // Comments and the GHCi prompt

  final Color onDark, onLight;
  const Tone(this.onDark, this.onLight);
  Color color(bool dark) => dark ? onDark : onLight;
}

/// Clickable glossary terms use the app's original blue.
Color definitionColor(bool dark) => dark ? const Color(0xff38bdf8) : const Color(0xff0369a1);

typedef ToneRange = ({int start, int end, Tone tone});

/// The coloured parts of Haskell or SQL code. Numbers, texts, True and False stay plain.
/// SQL words are written in capitals, so both languages can share one pattern.
List<ToneRange> codeTones(String code) => [
  for (final match in _code.allMatches(code))
    for (final (i, tone) in const [Tone.comment, null, Tone.keyword, Tone.type].indexed)
      if (tone != null && match[i + 1] != null) (start: match.start, end: match.end, tone: tone),
];

// The backslash of a lambda is its λ. Lower-case names match last, without a
// group, so that no digit inside x1 counts as a number.
final _code = RegExp(
  r'''(--(?![!#$%&*+./<=>?@\\^|~:-]).*|^ghci>)|("(?:[^"\\\n]|\\.)*"|'(?:[^'\\\n]|\\.)'|'[^'\n]{2,}'|\b(?:True|False)\b|\b\d+(?:\.\d+)?\b)|(\b(?:case|class|data|deriving|do|else|if|import|in|instance|let|module|of|otherwise|then|type|where|ADD|ALL|ALTER|AND|AS|ASC|BETWEEN|BY|CASCADE|CHECK|COLUMN|CREATE|DEFAULT|DELETE|DESC|DISTINCT|DROP|EXCEPT|EXISTS|FALSE|FOREIGN|FROM|GROUP|HAVING|IN|INNER|INSERT|INTERSECT|INTO|IS|JOIN|KEY|LEFT|LIKE|NATURAL|NOT|NULL|ON|OR|ORDER|OUTER|PRIMARY|REFERENCES|SELECT|SET|TABLE|TRUE|UNION|UNIQUE|UPDATE|VALUES|WHERE|WITH)\b(?!')|\\(?=[a-z_(\[]))|(\b[A-Z][\w']*)|[a-z_][\w']*''',
  multiLine: true);

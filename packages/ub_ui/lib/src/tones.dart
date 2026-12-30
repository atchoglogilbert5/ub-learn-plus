import 'package:flutter/material.dart';

/// The colours of program code.
enum Tone {
  type(Color(0xff7dd3fc), Color(0xff0369a1)),
  value(Color(0xfffcd34d), Color(0xff9a5b00)), // Numbers, texts, True and False
  keyword(Color(0xffc4a7ff), Color(0xff6d28d9)),
  comment(Color(0xff8b98a5), Color(0xff64748b)); // Comments and the GHCi prompt

  final Color onDark, onLight;
  const Tone(this.onDark, this.onLight);
  Color color(bool dark) => dark ? onDark : onLight;
}

/// In ordinary text only two things have a colour: technical words that have a
/// definition, and the sentence of a lesson that is worth remembering.
Color termColor(bool dark) => dark ? const Color(0xff7dd3fc) : const Color(0xff0369a1);
Color keyPointColor(bool dark) => dark ? const Color(0xfffcd34d) : const Color(0xff9a5b00);

typedef ToneRange = ({int start, int end, Tone tone});

/// The coloured parts of Haskell code.
List<ToneRange> codeTones(String code) => [
  for (final match in _code.allMatches(code))
    for (final (i, tone) in const [Tone.comment, Tone.value, Tone.keyword, Tone.type].indexed)
      if (match[i + 1] != null) (start: match.start, end: match.end, tone: tone),
];

// The backslash of a lambda is its λ. Lower-case names match last, without a
// group, so that no digit inside x1 counts as a number.
final _code = RegExp(
  r'''(--(?![!#$%&*+./<=>?@\\^|~:-]).*|^ghci>)|("(?:[^"\\\n]|\\.)*"|'(?:[^'\\\n]|\\.)'|\b(?:True|False)\b|\b\d+(?:\.\d+)?\b)|(\b(?:case|class|data|deriving|do|else|if|import|in|instance|let|module|of|otherwise|then|type|where)\b(?!')|\\(?=[a-z_(\[]))|(\b[A-Z][\w']*)|[a-z_][\w']*''',
  multiLine: true);

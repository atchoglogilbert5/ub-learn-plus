import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:flutter_math_fork/tex.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ub_content/ub_content.dart';
import 'package:ub_ui/ub_ui.dart';

Map<String, Tone> tones(String source) => {
  for (final piece in parseInline(source))
    if (piece is TextPiece)
      for (final range in tonesOf(piece)) piece.text.substring(range.start, range.end): range.tone,
};
Map<String, Tone> code(String source) => {
  for (final range in codeTones(source)) source.substring(range.start, range.end): range.tone,
};

void main() {
  test('a meaning has the same tone in text, maths and code', () {
    expect(tones(r'$\mathbb{N}$')['ℕ'] ?? tones(r'$\mathbb{N}$')['N'], Tone.type);
    expect(tones('`Int`')['Int'], Tone.type);
    expect([tones('It costs €20 now')['€20'], tones(r'$x=20$')['20'], tones('`20`')['20']], everyElement(Tone.value));
    expect(tones(r'$\lambda x\to f(x)$'), {'λ': Tone.keyword, 'x': Tone.variable, '→': Tone.operator, 'f': Tone.function});
    expect(code(r'\x -> f x'), {r'\': Tone.keyword, 'x': Tone.variable, '->': Tone.operator, 'f': Tone.function});
    expect(tones(r'$P\land\neg Q$'), {'P': Tone.variable, '∧': Tone.keyword, '¬': Tone.keyword, 'Q': Tone.variable});
  });
  test('program code', () {
    expect(code('isLonger :: String -> Int -> Bool\nisLonger text n = length text > n'), {
      'isLonger': Tone.function, '::': Tone.operator, 'String': Tone.type, '->': Tone.operator, 'Int': Tone.type,
      'Bool': Tone.type, 'text': Tone.variable, 'n': Tone.variable, '=': Tone.operator, 'length': Tone.function, '>': Tone.operator,
    });
    // Words that GHCi printed are not coloured, its values are.
    expect(code('ghci> even 4\nTrue\nghci> x\nerror: no x'), {
      'ghci>': Tone.comment, 'even': Tone.function, '4': Tone.value, 'True': Tone.value, 'x': Tone.variable,
    });
    expect(functionsDefinedIn('total = 5\ndouble x = 2 * x\ninc = \\x -> x + 1'), ['double', 'inc']);
  });
  test('ordinary words and dates stay plain', () {
    expect(tones('A set is a well-known collection.'), isEmpty);
    expect(tones('6 loaves AND 5.6%'), {'6': Tone.value, 'AND': Tone.keyword, '5.6%': Tone.value});
  });
  test('every coloured formula of every course parses', () {
    final broken = <String>[];
    const settings = TexParserSettings(strict: Strict.ignore);
    for (final script in scripts.values) {
      for (final sheet in script.sheets) {
        for (final lesson in sheet.lessons) {
          for (final block in lesson.blocks) {
            final formulas = switch (block) {
              MathBlock(:final tex) => [tex],
              TextBlock(:final text) => [for (final p in parseInline(text)) if (p is TexPiece) p.tex],
              TableBlock(:final rows) => [for (final row in rows) for (final cell in row) for (final p in parseInline(cell)) if (p is TexPiece) p.tex],
              _ => <String>[],
            };
            for (final tex in formulas) {
              for (final dark in [true, false]) {
                try {
                  TexParser(colouredTex(tex, dark), settings).parse();
                } on ParseException {
                  broken.add('${script.course.id} ${block.id}: ${colouredTex(tex, dark)}');
                }
              }
            }
          }
        }
      }
    }
    expect(broken, isEmpty);
  });
  test('arguments without braces keep their meaning', () {
    String plain(String tex) => colouredTex(tex, true).replaceAll(RegExp(r'\\textcolor\{#[0-9a-f]{6}\}'), '');
    expect(plain(r'\frac12'), r'\frac{{1}}{{2}}');
    expect(plain(r'\binom42'), r'\binom{{4}}{{2}}');
    expect(plain(r'x^12'), r'{x}^{{1}}{2}');
    expect(plain(r'\pmod m'), r'\pmod {{m}}');
  });
  test('all tones are readable on black and on white', () {
    double contrast(Color a, Color b) {
      final x = a.computeLuminance(), y = b.computeLuminance();
      return ((x > y ? x : y) + .05) / ((x > y ? y : x) + .05);
    }
    for (final tone in Tone.values) {
      expect(contrast(tone.color(true), Colors.black), greaterThan(4.5), reason: '$tone');
      expect(contrast(tone.color(false), Colors.white), greaterThan(4.5), reason: '$tone');
    }
  });
}

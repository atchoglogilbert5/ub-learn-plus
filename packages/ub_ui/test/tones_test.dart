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
void main() {
  test('a meaning has the same tone in text, maths and code', () {
    expect(tones(r'$\mathbb{N}$')['ℕ'] ?? tones(r'$\mathbb{N}$')['N'], Tone.type);
    expect(tones('`Int`')['Int'], Tone.type);
    expect([tones('It costs €20 now')['€20'], tones(r'$x=20$')['20'], tones('`20`')['20']], everyElement(Tone.value));
    expect(tones(r'$\lambda x\to f(x)$'), {'λ': Tone.keyword});
    expect(tones(r'`\x -> f x`'), {r'\': Tone.keyword});
    expect(tones(r'$P\land\neg Q$'), {'∧': Tone.keyword, '¬': Tone.keyword});
  });
  test('program code', () {
    Map<String, Tone> code(String source) => {
      for (final range in tonesOf(TextPiece(source, MathFont.code))) source.substring(range.start, range.end): range.tone,
    };
    expect(code('isLonger :: String -> Int\nisLonger text x1 = length text + 5 -- why'), {
      'String': Tone.type, 'Int': Tone.type, '5': Tone.value, '-- why': Tone.comment,
    });
    expect(code("ghci> if a' then True else 'b'"), {
      'ghci>': Tone.comment, 'if': Tone.keyword, 'then': Tone.keyword, 'True': Tone.value, 'else': Tone.keyword, "'b'": Tone.value,
    });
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
    expect(plain(r'x^12'), r'x^{{1}}{2}');
    expect(plain(r'\pmod 5'), r'\pmod {{5}}');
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

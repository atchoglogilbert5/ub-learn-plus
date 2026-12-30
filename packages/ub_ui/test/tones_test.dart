import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ub_ui/ub_ui.dart';

Map<String, Tone> code(String source) => {
  for (final range in codeTones(source)) source.substring(range.start, range.end): range.tone,
};

void main() {
  test('program code', () {
    expect(code('isLonger :: String -> Int\nisLonger text x1 = length text + 5 -- why'), {
      'String': Tone.type, 'Int': Tone.type, '-- why': Tone.comment,
    });
    expect(code("ghci> if a' then True else 'b'"), {
      'ghci>': Tone.comment, 'if': Tone.keyword, 'then': Tone.keyword, 'else': Tone.keyword,
    });
  });
  test('SQL has its words in capitals', () {
    expect(code("SELECT name FROM Harbour WHERE town = 'Alt Ona' AND n IS NOT NULL -- why"), {
      for (final word in ['SELECT', 'FROM', 'WHERE', 'AND', 'IS', 'NOT', 'NULL']) word: Tone.keyword,
      'Harbour': Tone.type, '-- why': Tone.comment,
    });
  });
  test('all colours are readable on black and on white', () {
    double contrast(Color a, Color b) {
      final x = a.computeLuminance(), y = b.computeLuminance();
      return ((x > y ? x : y) + .05) / ((x > y ? y : x) + .05);
    }
    for (final dark in [true, false]) {
      for (final color in [definitionColor(dark), for (final tone in Tone.values) tone.color(dark)]) {
        expect(contrast(color, dark ? Colors.black : Colors.white), greaterThan(4.5));
      }
    }
  });
}

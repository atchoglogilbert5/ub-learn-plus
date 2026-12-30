import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ub_ui/ub_ui.dart';

Map<String, Tone> code(String source) => {
  for (final range in codeTones(source)) source.substring(range.start, range.end): range.tone,
};

void main() {
  test('program code', () {
    expect(code('isLonger :: String -> Int\nisLonger text x1 = length text + 5 -- why'), {
      'String': Tone.type, 'Int': Tone.type, '5': Tone.value, '-- why': Tone.comment,
    });
    expect(code("ghci> if a' then True else 'b'"), {
      'ghci>': Tone.comment, 'if': Tone.keyword, 'then': Tone.keyword, 'True': Tone.value, 'else': Tone.keyword, "'b'": Tone.value,
    });
  });
  test('all colours are readable on black and on white', () {
    double contrast(Color a, Color b) {
      final x = a.computeLuminance(), y = b.computeLuminance();
      return ((x > y ? x : y) + .05) / ((x > y ? y : x) + .05);
    }
    for (final dark in [true, false]) {
      for (final color in [termColor(dark), keyPointColor(dark), for (final tone in Tone.values) tone.color(dark)]) {
        expect(contrast(color, dark ? Colors.black : Colors.white), greaterThan(4.5));
      }
    }
  });
}

import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:ub_content/ub_content.dart';

void main() {
  test('all worksheet topics have three examples, a real task and glossary coverage', () {
    var count = 0;
    for (var i = 0; i < sheets.length; i++) {
      for (var j = 0; j < sheets[i].topics.length; j++) {
        final id = '${i+1}.${j+1}';
        expect(workedExamples[id], hasLength(4));
        expect(actualExercises[id], isNotEmpty);
        expect(generalProblems[id], hasLength(2));
        expect(detailedSolutions[id]!.problem, isNotEmpty);
        expect(detailedSolutions[id]!.steps.length, greaterThanOrEqualTo(5));
        count++;
      }
    }
    expect(count, 63);
    expect(glossary.length, greaterThanOrEqualTo(200));
    expect(glossary['cardinality'], contains('size'));
  });
  test('every course with content has a complete script', () {
    expect(scripts.keys, courses.where((c) => c.hasContent).map((c) => c.id));
    for (final MapEntry(:key, value: script) in scripts.entries) {
      expect(script.course.id, key);
      final ids = <String>{};
      for (final (i, sheet) in script.sheets.indexed) {
        for (final (j, lesson) in sheet.lessons.indexed) {
          expect(lesson.number, '${i + 1}.${j + 1}');
          final parts = [lesson.general, lesson.targeted, lesson.worksheet,
            for (final example in [lesson.example, lesson.exception, lesson.worked]) ...[example.problem, example.solution]];
          for (final part in parts) { expect(part, isNotEmpty, reason: '$key ${lesson.number}'); }
          for (final block in lesson.blocks) { expect(ids.add(block.id), isTrue, reason: '$key ${block.id}'); }
        }
      }
    }
    expect([for (final sheet in functionalProgrammingScript.sheets) sheet.lessons.length], [6, 4, 4, 4, 6]);
    expect(mathematik1Script.sheets.expand((s) => s.lessons), hasLength(63));
  });
  test('lesson texts become blocks', () {
    final blocks = parseBlocks('x', 'one\ntwo\n\n\$\$ a+b \$\$\n\n| a | b |\n| `x \\| y` | 2 |\n\n```hs\nf x =\n  x\n```');
    expect((blocks[0] as TextBlock).text, 'one two');
    expect((blocks[1] as MathBlock).tex, 'a+b');
    expect((blocks[2] as TableBlock).rows, [['a', 'b'], ['`x | y`', '2']]);
    expect((blocks[3] as CodeBlock).code, 'f x =\n  x');
    expect(blocks.map((b) => b.id), ['x0', 'x1', 'x2', 'x3']);
  });
  test('every course has a unique id and a picture', () {
    expect(courses.map((c) => c.id).toSet(), hasLength(courses.length));
    for (final course in courses) {
      expect(File(course.image).existsSync(), isTrue, reason: course.image);
    }
  });
}

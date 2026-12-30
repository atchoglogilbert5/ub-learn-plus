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
    for (final word in ['conclusion', 'statement', 'even']) { expect(glossary, isNot(contains(word))); }
    expect(scripts['mathematik_1']!.glossary, isNot(contains('term')));
  });
  test('every course with content has a complete script', () {
    expect(scripts.keys, unorderedEquals(courses.where((c) => c.hasContent).map((c) => c.id)));
    for (final MapEntry(:key, value: script) in scripts.entries) {
      expect(script.course.id, key);
      final ids = <String>{};
      for (final (i, sheet) in script.sheets.indexed) {
        for (final (j, lesson) in sheet.lessons.indexed) {
          expect(lesson.number, '${script.numberOf(i)}.${j + 1}');
          final parts = <List<Object>>[
            lesson.general, lesson.examples,
            for (final example in [for (final (_, example) in lesson.examples) example, ?lesson.worked]) ...[example.problem, example.solution],
            if (!isTheoryOnly(script.course)) ...[lesson.targeted, lesson.worked!.solution],
            if (key == 'mathematik_1' || key == 'functional_programming') lesson.worksheet,
          ];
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
  test('BWL and VWL contain complete general theory and worked examples for provided lecture files', () {
    for (final course in [bwl, vwl]) {
      expect(course.hasContent, isTrue);
      expect(isTheoryOnly(course), isTrue);
      final units = sheetsForCourse(course);
      expect(units, hasLength(9));
      expect(units.map((unit) => unit.number), course.id == 'bwl' ? [1,2,3,4,5,6,7,8,9] : [1,2,3,4,5,6,7,8,10]);
      expect(units.expand((unit) => unit.topics), hasLength(37));
      for (final topic in units.expand((unit) => unit.topics)) {
        expect(topic.body, isNotEmpty);
        expect(topic.examples, isNotEmpty);
        expect(topic.examples.first.problem, isNotEmpty);
        expect(topic.examples.first.solution, isNotEmpty);
      }
    }
    expect(economicsGlossary['opportunity cost'], isNotEmpty);
  });
  test('Formal Logic covers eleven sheets with complete original examples', () {
    expect(formalLogic.hasContent, isTrue);
    expect(sheetsForCourse(formalLogic), same(formalLogicSheets));
    expect(formalLogicSheets, hasLength(11));
    for (final sheet in formalLogicSheets) {
      expect(sheet.topics, hasLength(4));
      for (final topic in sheet.topics.cast<StudyTopic>()) {
        for (final value in [topic.title, topic.body, topic.generalProblem, topic.generalAnswer,
          topic.method, topic.workedProblem, topic.workedAnswer]) {
          expect(value.trim(), isNotEmpty);
          expect(RegExp(r'\$').allMatches(value).length.isEven, isTrue, reason: topic.title);
        }
        expect(topic.readingWeight, greaterThan(400));
      }
    }
  });
  test('every lesson has one sentence to remember, word for word from its general theory', () {
    for (final script in scripts.values) {
      final points = keyPoints[script.course.id]!;
      final lessons = {for (final sheet in script.sheets) for (final lesson in sheet.lessons) lesson.number: lesson};
      expect(points.keys, unorderedEquals(lessons.keys), reason: script.course.id);
      for (final MapEntry(:key, :value) in points.entries) {
        final texts = [for (final block in lessons[key]!.general) if (block is TextBlock) block.text];
        expect(texts.where((text) => text.contains(value)), hasLength(1), reason: '${script.course.id} $key');
        // Cutting it out must not tear a formula or a piece of code apart.
        expect(r'$'.allMatches(value).length.isEven && '`'.allMatches(value).length.isEven, isTrue, reason: '${script.course.id} $key');
      }
    }
  });
}

import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:ub_content/src/databases/figures.dart';
import 'package:ub_content/src/economics/bwl_figures.dart';
import 'package:ub_content/src/economics/vwl_figures.dart';
import 'package:ub_content/src/formal_logic/figures.dart';
import 'package:ub_content/src/formal_logic/practice_figures.dart';
import 'package:ub_content/src/functional_programming/figures.dart';
import 'package:ub_content/src/functional_programming/practice_figures.dart';
import 'package:ub_content/src/mathematik_1/figures.dart';
import 'package:ub_content/src/mathematik_1/practice_figures.dart';
import 'package:ub_content/ub_content.dart';

void main() {
  test('all worksheet topics have examples, a real task in two languages and glossary coverage', () {
    var count = 0;
    for (var i = 0; i < sheets.length; i++) {
      for (var j = 0; j < sheets[i].topics.length; j++) {
        final id = '${i+1}.${j+1}';
        expect(workedExamples[id], hasLength(3));
        expect(actualExercises[id], isNotEmpty);
        expect(englishExercises[id], isNotEmpty);
        expect(generalProblems[id], isNotEmpty);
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
            if (!isTheoryOnly(script.course)) lesson.worked!.solution,
            if (key == 'mathematik_1' || key == 'functional_programming' || key == 'databases') ...[lesson.worksheet, lesson.worksheetEnglish],
          ];
          for (final part in parts) { expect(part, isNotEmpty, reason: '$key ${lesson.number}'); }
          for (final block in lesson.blocks) { expect(ids.add(block.id), isTrue, reason: '$key ${block.id}'); }
        }
      }
    }
    expect([for (final sheet in functionalProgrammingScript.sheets) sheet.lessons.length], [6, 4, 4, 4, 6]);
    expect(mathematik1Script.sheets.expand((s) => s.lessons), hasLength(63));
  });
  test('Formal Logic leads to the exercises 1 to 44 and answers every part of its examples', () {
    final lessons = scripts['formal_logic']!.sheets.expand((sheet) => sheet.lessons).toList();
    expect([for (final lesson in lessons) lesson.worksheetLabel], [for (var i = 1; i <= 44; i++) 'Exercise $i']);
    expect(lessons.first.worksheetUrl, endsWith('/logic26-01.pdf'));
    expect(lessons.last.worksheetUrl, endsWith('/logic26-11.pdf'));
    expect(formalLogicExamples.keys, [for (final lesson in lessons) lesson.number]);
    List<String> labels(List<Block> blocks) => [
      for (final block in blocks.whereType<TextBlock>())
        ?RegExp(r'^(\([a-e]\)|[1-6]\.) ').firstMatch(block.text)?[1],
    ];
    for (final lesson in lessons) { expect(labels(lesson.worked!.solution), labels(lesson.worked!.problem), reason: lesson.number); }
  });
  test('every original task is named after its Aufgabe', () {
    for (final lesson in scripts.values.expand((script) => script.sheets).expand((sheet) => sheet.lessons)) {
      if (lesson.worksheetUrl != null) continue;
      expect(lesson.worksheetLabel, lesson.worksheet.isEmpty ? isEmpty : matches(r'^Aufgabe \d+( [a-f]\))?( – Zusatzaufgabe)?$'), reason: lesson.number);
    }
  });
  test('the example has the same parts as the original task, with other values', () {
    // The labels (1), a) or 1. at the beginning of the paragraphs.
    List<String> labels(List<Block> blocks) => [
      for (final block in blocks.whereType<TextBlock>()) for (final paragraph in block.text.split('\n\n'))
        if (RegExp(r'^(?:([a-f])\) )?(?:\(([1-6a-b])\)|([1-5])\. )?').firstMatch(paragraph) case final match? when match[0]!.isNotEmpty)
          ...[?match[1], ?match[2], ?match[3]],
    ];
    for (final lesson in mathematik1Script.sheets.expand((sheet) => sheet.lessons)) {
      final reason = lesson.number;
      expect(labels(lesson.worked!.problem), labels(lesson.worksheetEnglish), reason: reason);
      expect(labels(lesson.worked!.solution).toSet(), containsAll(labels(lesson.worksheetEnglish)), reason: reason);
      expect(lesson.worked!.problem.whereType<TextBlock>().map((b) => b.text).join(),
        isNot(lesson.worksheetEnglish.whereType<TextBlock>().map((b) => b.text).join()), reason: reason);
    }
    for (final number in ['1.1', '1.3', '1.4', '2.4', '4.2', '4.4']) {
      final lesson = functionalProgrammingScript.sheets.expand((sheet) => sheet.lessons).firstWhere((one) => one.number == number);
      expect(labels(lesson.worked!.problem), labels(lesson.worksheetEnglish), reason: 'functional_programming $number');
    }
  });
  test('Databases answers every part of its examples, which have the same parts as the original', () {
    List<String> labels(List<Block> blocks) => [
      for (final block in blocks.whereType<TextBlock>()) ?RegExp(r'^([a-j]\)) ').firstMatch(block.text)?[1],
    ];
    expect([for (final sheet in databasesScript.sheets) sheet.lessons.length], [4, 3, 4, 4]);
    for (final lesson in databasesScript.sheets.expand((sheet) => sheet.lessons)) {
      expect(labels(lesson.worked!.problem), labels(lesson.worksheet), reason: lesson.number);
      expect(labels(lesson.worked!.solution), labels(lesson.worksheet), reason: lesson.number);
      expect(labels(lesson.worksheetEnglish), labels(lesson.worksheet), reason: lesson.number);
    }
  });
  test('the English task has the same formulas, code and parts as the original', () {
    List<String> parts(List<Block> blocks) => [
      for (final block in blocks) ...switch (block) {
        TextBlock(:final text) => [for (final match in RegExp(r'\$[^$]+\$|`[^`]+`').allMatches(text)) match[0]!],
        MathBlock(:final tex) => [tex],
        CodeBlock(:final code) => [code],
        TableBlock(:final rows) => rows.expand((row) => row),
        DiagramBlock(:final diagram) => [diagram.description],
        _ => <String>[],
      },
    ]..sort();
    for (final script in [mathematik1Script, functionalProgrammingScript, databasesScript]) {
      for (final lesson in script.sheets.expand((sheet) => sheet.lessons)) {
        final reason = '${script.course.id} ${lesson.number}';
        expect(parts(lesson.worksheetEnglish), parts(lesson.worksheet), reason: reason);
        expect(lesson.worksheetEnglish.length, lesson.worksheet.length, reason: reason);
      }
    }
  });
  test('the general theory has numbered titles where it has several topics', () {
    for (final script in scripts.values) {
      for (final lesson in script.sheets.expand((sheet) => sheet.lessons)) {
        final reason = '${script.course.id} ${lesson.number}', general = lesson.general;
        final titles = general.whereType<HeadingBlock>().toList();
        // The titles are counted on every level, and none is left out.
        final numbers = <int>[];
        for (final title in titles) {
          final last = title.level > numbers.length ? 0 : numbers[title.level - 1];
          expect(title.level, lessThanOrEqualTo(numbers.length + 1), reason: '$reason ${title.title}');
          numbers..length = title.level - 1 ..add(last + 1);
          expect(title.position, numbers.join('.'), reason: reason);
        }
        expect({for (final title in titles) title.title}, hasLength(titles.length), reason: reason);
        if (titles.isNotEmpty) expect(general.first, isA<HeadingBlock>(), reason: reason);
        for (final (i, block) in general.indexed) {
          if (block is HeadingBlock) expect(general.elementAtOrNull(i + 1), allOf(isNotNull, isNot(isA<HeadingBlock>())), reason: reason);
        }
        if ({'functional_programming', 'bwl', 'vwl', 'databases'}.contains(script.course.id)) expect(titles, isNotEmpty, reason: reason);
        expect({for (final (label, _) in lesson.examples) label}, {'Example'}, reason: reason);
      }
    }
  });
  test('every drawing stands behind its text and has a caption', () {
    final all = {
      'mathematik_1': {...mathsFigures, ...mathsPracticeFigures}, 'functional_programming': {...haskellFigures, ...haskellPracticeFigures},
      'formal_logic': {...logicFigures, ...logicPracticeFigures}, 'databases': databasesFigures, 'bwl': bwlFigures, 'vwl': vwlFigures,
    };
    expect(all.keys, unorderedEquals(scripts.keys));
    // Every lesson shows at least one drawing.
    for (final MapEntry(:key, :value) in scripts.entries) {
      for (final lesson in value.sheets.expand((sheet) => sheet.lessons)) {
        expect(lesson.blocks.any((block) => block is FigureBlock || block is DiagramBlock), isTrue, reason: '$key ${lesson.number}');
      }
    }
    for (final MapEntry(:key, value: figures) in all.entries) {
      final blocks = scripts[key]!.sheets.expand((sheet) => sheet.lessons).expand((lesson) => lesson.blocks).toList();
      // A drawing stands behind the text with its key, or where the text calls it by its name.
      final placed = [for (final block in blocks) if (block is FigureBlock)
        if (block.id.endsWith(':figure')) block.id.replaceAll(':figure', '') else if (RegExp(r'^([\d.]+):\w*@(.+)$').firstMatch(block.id) case final name?) '${name[1]}:${name[2]}'];
      expect(placed, unorderedEquals(figures.keys), reason: key);
      expect(figures.length, greaterThan(20), reason: key);
      for (final (i, block) in blocks.indexed) {
        if (block is! FigureBlock) continue;
        // A drawing has an id of its own, so the highlights in the texts keep their place.
        if (block.id.endsWith(':figure')) expect(block.id, '${blocks[i - 1].id}:figure');
        final Figure(:caption, :height, :marks) = block.figure;
        expect(caption, matches(RegExp(r'^[A-Z0-9$`€(].*[.]$')), reason: block.id);
        expect(height, inInclusiveRange(30, 260), reason: block.id);
        expect(marks, isNotEmpty, reason: block.id);
        for (final text in [caption, for (final mark in marks) if (mark is Note) mark.text]) {
          expect(r'$'.allMatches(text).length.isEven && '`'.allMatches(text).length.isEven, isTrue, reason: '${block.id}: $text');
        }
      }
    }
  });
  test('diagrams and relational algebra are read from plain text', () {
    final diagram = Diagram.parse('entity Red_Car 0 0\nisa ISA#1 1 0\nRed_Car [1..*] == ISA#1');
    expect([for (final node in diagram.nodes) node.label], ['Red Car', 'ISA']);
    expect(diagram.lines.single, (from: diagram.nodes.first, to: diagram.nodes.last, range: '[1..*]', doubled: true));
    for (final wrong in ['', 'circle A 0 0', 'entity A 0', 'entity A 0 0\nA -- B']) {
      expect(() => Diagram.parse(wrong), throwsFormatException, reason: wrong);
    }
    String tex(String source) => (parseBlocks('x', source).single as MathBlock).tex;
    expect(tex(r'$$ ⟦π[a, b](σ[a ≥ 2](R ⋈ S))⟧ $$'), r'\pi_{\text{a},\, \text{b}}(\sigma_{\text{a} \ge  2}(\text{R} \bowtie  \text{S}))');
    expect(tex(r'$$ ⟦[a]𝒢[sum(b)](R)⟧ $$'), r'{}_{\text{a}}\mathcal{G}_{\text{sum}(\text{b})}(\text{R})');
    expect(tex(r'$$ ⟦R(‹a›, b)⟧ $$'), r'\text{R}(\underline{\text{a}},\, \text{b})');
  });
  test('lesson texts become blocks', () {
    final blocks = parseBlocks('x', 'one\ntwo\n\n\$\$ a+b \$\$\n\n| a | b |\n| `x \\| y` | 2 |\n\n```hs\nf x =\n  x\n```');
    expect((blocks[0] as TextBlock).text, 'one two');
    expect((blocks[1] as MathBlock).tex, 'a+b');
    expect((blocks[2] as TableBlock).rows, [['a', 'b'], ['`x | y`', '2']]);
    expect((blocks[3] as CodeBlock).code, 'f x =\n  x');
    expect(blocks.map((b) => b.id), ['x0', 'x1', 'x2', 'x3']);
    // A title does not move the ids of the texts, under which highlights are stored.
    final titled = parseBlocks('x', '## One\n\nfirst\n\n## Two\n\nsecond');
    expect(titled.map((b) => b.id), ['xh1', 'x0', 'xh2', 'x1']);
    expect((titled[2] as HeadingBlock).title, 'Two');
    final levels = parseBlocks('9.4:t', '## A\none\n### B\ntwo\n@ grid\nthree\n#### C\nfour\n### D\nfive\n## E\nsix');
    expect([for (final block in levels.whereType<HeadingBlock>()) block.position], ['1', '1.1', '1.1.1', '1.2', '2']);
    expect([for (final block in levels.whereType<TextBlock>()) block.id], [for (var i = 0; i < 6; i++) '9.4:t$i']);
    expect((levels.whereType<FigurePlace>().single.id, levels.whereType<FigurePlace>().single.key), ('9.4:t@grid', '9.4:grid'));
    expect(() => parseBlocks('x', '### A\n\none'), throwsFormatException);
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
          topic.workedProblem, topic.workedAnswer]) {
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

import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:ub_content/src/databases/figures.dart';
import 'package:ub_content/src/economics/lectures.dart';
import 'package:ub_content/src/example_places.dart';
import 'package:ub_content/src/formal_logic/figures.dart';
import 'package:ub_content/src/formal_logic/practice_figures.dart';
import 'package:ub_content/src/functional_programming/figures.dart';
import 'package:ub_content/src/functional_programming/practice_figures.dart';
import 'package:ub_content/src/mathematik_1/figures.dart';
import 'package:ub_content/src/mathematik_1/practice_figures.dart';
import 'package:ub_content/src/term_places.dart';
import 'package:ub_content/ub_content.dart';

// Lessons whose examples belong to nothing in their theory: examplePlaces leaves all of them out.
bool _withoutExample(String course, Lesson lesson) => examplePlaces[course]?[lesson.number]?.every((place) => place.isEmpty) ?? false;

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
          if (isTheoryOnly(script.course)) {
            final page = int.parse(lesson.number.split('.').last);
            expect(lesson.number, '${script.numberOf(i)}.$page');
            expect(lesson.page, matches(RegExp('^Pages? $page(–| )')));
            if (j > 0) {
              final previous = sheet.lessons[j - 1].page!;
              final range = RegExp(r'^Pages? (\d+)(?:–(\d+))?').firstMatch(previous)!;
              expect(page, greaterThan(int.parse(range[2] ?? range[1]!)), reason: '$key $previous');
            }
          } else {
            expect(lesson.number, '${script.numberOf(i)}.${j + 1}');
          }
          final parts = <List<Object>>[
            if (lesson.page == null) ...[lesson.general, if (!_withoutExample(key, lesson)) lesson.examples] else lesson.slide,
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
        // A title has either text or other titles directly below it, never both. Only the one with text can be marked.
        for (final (i, block) in general.indexed) {
          if (block is! HeadingBlock) continue;
          final parent = titles.any((title) => title.position.startsWith('${block.position}.')), next = general.elementAtOrNull(i + 1);
          expect(next, allOf(isNotNull, parent ? isA<HeadingBlock>() : isNot(isA<HeadingBlock>())), reason: '$reason.${block.position}');
          expect(lesson.concepts.contains(block), !parent, reason: '$reason.${block.position}');
          expect(lesson.conceptOf(block), parent ? next : block, reason: '$reason.${block.position}');
        }
        if (lesson.page != null) {
          expect(titles, isEmpty);
          expect(lesson.examples.map((e) => e.$1), everyElement(isIn(['Example', 'Old exam task'])));
          continue;
        }
        if ({'functional_programming', 'databases'}.contains(script.course.id)) expect(titles, isNotEmpty, reason: reason);
        expect({for (final (label, _) in lesson.examples) label}, {if (!_withoutExample(script.course.id, lesson)) 'Example'}, reason: reason);
      }
    }
  });
  test('every drawing stands behind its text and has a caption', () {
    final all = {
      'mathematik_1': {...mathsFigures, ...mathsPracticeFigures}, 'functional_programming': {...haskellFigures, ...haskellPracticeFigures},
      'formal_logic': {...logicFigures, ...logicPracticeFigures}, 'databases': databasesFigures, 'bwl': bwlFigures, 'vwl': vwlFigures,
    };
    expect(all.keys, unorderedEquals(scripts.keys));
    // Practice lessons include diagrams. Lecture pages use them where needed.
    for (final MapEntry(:key, :value) in scripts.entries) {
      if (isTheoryOnly(value.course)) continue;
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
      if (!isTheoryOnly(scripts[key]!.course)) expect(figures.length, greaterThan(20), reason: key);
      for (final (i, block) in blocks.indexed) {
        if (block is! FigureBlock) continue;
        // A drawing has an id of its own, so the highlights in the texts keep their place.
        if (block.id.endsWith(':figure')) expect(block.id, '${blocks[i - 1].id}:figure');
        final Figure(:caption, :height, :marks) = block.figure;
        expect(caption, matches(RegExp(r'^[A-Z0-9$`€(“].*[.?]$')), reason: block.id);
        expect(height, inInclusiveRange(30, 270), reason: block.id);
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
    // After a text is taken out, the others keep their ids, and with them the marks of the readers.
    final kept = parseBlocks('x', '## A {h2}\n\n~3\nthree\n\nfour\n\n### B {h3i}\n~9\n- nine\n- ten\n\n## C\n\neleven');
    expect(kept.map((b) => b.id), ['xh2', 'x3', 'x4', 'xh3i', 'x9', 'x10', 'xh4', 'x11']);
    expect([for (final block in kept.whereType<HeadingBlock>()) block.title], ['A', 'B', 'C']);
  });
  test('every course has a unique id and a picture', () {
    expect(courses.map((c) => c.id).toSet(), hasLength(courses.length));
    for (final course in courses) {
      expect(File(course.image).existsSync(), isTrue, reason: course.image);
    }
  });
  test('each example stands at the end of a title that its lesson has', () {
    for (final MapEntry(:key, :value) in examplePlaces.entries) {
      final lessons = {for (final lesson in scripts[key]!.sheets.expand((sheet) => sheet.lessons)) lesson.number: lesson};
      expect(value.keys, everyElement(isIn(lessons.keys)), reason: key);
      for (final MapEntry(key: number, value: places) in value.entries) {
        final titles = [for (final block in lessons[number]!.general) if (block is HeadingBlock) block.position];
        expect(places.where((place) => place.isNotEmpty), everyElement(isIn(titles)), reason: '$key $number');
        expect(lessons[number]!.explained.where((one) => one.example != null), hasLength(lessons[number]!.examples.length), reason: '$key $number');
      }
    }
  });
  test('the lengths of removed texts belong to lessons that exist', () {
    for (final MapEntry(:key, :value) in removedLengths.entries) {
      final lessons = {for (final sheet in scripts[key]!.sheets) for (final lesson in sheet.lessons) lesson.number};
      expect(value.keys.where((number) => !lessons.contains(number)), isEmpty, reason: key);
    }
  });
  test('a formula or a table directly below a text is a block of its own', () {
    expect(parseBlocks('x', 'one\ntwo\n\$\$! a=b \$\$\nthree\n| a | b |').map((block) => (block.runtimeType, block.id)), [(TextBlock, 'x0'), (MathBlock, 'x1'), (TextBlock, 'x2'), (TableBlock, 'x3')]);
    for (final script in scripts.values) {
      for (final block in script.sheets.expand((sheet) => sheet.lessons).expand((lesson) => lesson.blocks).whereType<TextBlock>()) {
        expect(block.text, isNot(contains(r'$$')), reason: '${script.course.id} ${block.id}');
      }
    }
  });
  test('no id stands twice, and no concept is empty', () {
    for (final MapEntry(:key, :value) in scripts.entries) {
      for (final lesson in value.sheets.expand((sheet) => sheet.lessons)) {
        final ids = [for (final block in lesson.general) block.id];
        expect(ids.toSet(), hasLength(ids.length), reason: '$key ${lesson.number}');
        for (final concept in lesson.concepts) {
          final next = lesson.general.skip(lesson.general.indexOf(concept) + 1).firstOrNull;
          expect(next != null && next is! HeadingBlock, isTrue, reason: '$key ${lesson.number} ${concept.title}');
        }
      }
    }
  });
  test('each word with a place of its own leads to a title of the theory', () {
    for (final MapEntry(:key, :value) in termPlaces.entries) {
      final script = scripts[key]!;
      for (final MapEntry(key: term, value: place) in value.entries) {
        expect(script.glossary, contains(term), reason: key);
        if (place.isNotEmpty) expect(script.partFor(term), isNotNull, reason: '$key $term $place');
      }
    }
  });
  test('BWL and VWL show just the slides in PDF order with questions for every section', () {
    for (final course in [bwl, vwl]) {
      expect(course.hasContent, isTrue);
      expect(isTheoryOnly(course), isTrue);
      final units = scripts[course.id]!.sheets;
      expect(units, hasLength(9));
      expect(units.map((unit) => unit.number), course.id == 'bwl' ? [1,2,3,4,5,6,7,8,9] : [1,2,3,4,5,6,7,8,10]);
      for (final unit in units) {
        expect(unit.lessons, isNotEmpty);
        final pool = questions[course.id]!.where((q) => q.section == unit.number);
        expect(pool.length, greaterThanOrEqualTo(30));
        expect(pool.map((q) => q.lesson).toSet(), unit.lessons.map((l) => l.number).toSet());
        for (final lesson in unit.lessons) {
          expect(pool.where((q) => q.lesson == lesson.number).length, greaterThanOrEqualTo(2),
              reason: '${course.id} ${lesson.number}');
          expect(lesson.slide, isNotEmpty);
          for (final block in lesson.slide.whereType<TextBlock>()) {
            // A table or formula that ran into a sentence would be shown as raw text.
            expect(block.text, isNot(matches(r'\| | \||\$\$|(^|[^\\$]) ?\\(frac|text|sum)\{')), reason: block.id);
          }
          expect(lesson.general, isEmpty);
          expect(lesson.examples, isEmpty);
          expect(lesson.blocks, orderedEquals(lesson.slide));
          // Each page stands in the outline, right behind the page before it.
          expect(lesson.shown, matches(RegExp('^${unit.number}[.][0-9]+([.][0-9]+)?\$')));
          if (lesson.topic case (final number, final title)?) {
            expect(title, isNotEmpty);
            expect(lesson.shown, '$number.1');
          }
          expect(lesson.slide.every((block) => block.id.startsWith('${lesson.number}:s')), isTrue);
        }
        // Below a point with a colon stand others, and never one alone at the top.
        for (final lesson in unit.lessons) {
          final points = lesson.slide.whereType<PointBlock>().toList();
          if (points.isNotEmpty) expect(lesson.below, isNot(contains(points.first.id)), reason: lesson.number);
          expect([for (final point in points) point.id], containsAll(lesson.below));
        }
        expect({for (final lesson in unit.lessons) lesson.shown}, hasLength(unit.lessons.length));
        expect([for (final lesson in unit.lessons) lesson.shown.split('.')[1]].toSet(), hasLength(greaterThan(3)));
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
  test('each theory text has balanced formula and code markers', () {
    for (final script in scripts.values) {
      for (final lesson in script.sheets.expand((s) => s.lessons)) {
        final texts = (lesson.page == null ? lesson.general : lesson.slide).whereType<TextBlock>();
        if (lesson.page == null) expect(texts, isNotEmpty, reason: lesson.number);
        for (final block in texts) {
          expect(r'$'.allMatches(block.text).length.isEven && '`'.allMatches(block.text).length.isEven, isTrue, reason: block.id);
        }
      }
    }
  });

  test('technical words of the exercises are found in the theory, in English and German', () {
    // Words as they stand in the original tasks, also with other endings than in the theory.
    const words = {
      'mathematik_1': 'Gleichwertigkeit Wahrheitstafel Quantoren Kontraposition Gegenbeispiel Teilmenge Potenzmenge Injektivität Surjektivität Bijektivität Komposition '
        'Reflexivität Symmetrie Transitivität Äquivalenzklasse Induktion Halbordnung Bijektion Mächtigkeit Cantor-Bernstein-Schröder Fibonacci Gruppe Untergruppe Körper '
        'Schubfachprinzip Binomialkoeffizient Stirling Primzahl Binärsystem Ternärsystem Realteil Polarkoordinaten Unterraum Linearkombination Unabhängigkeit Basis Polynom Dimension '
        'Linearität Kern Bild Isomorphismus Darstellungsmatrix Basiswechselmatrix Standardbasis invertierbar Lösungsmenge kommutieren Eigenvektor',
      'formal_logic': 'Teilformel Belegung Tautologie erfüllbar Junktoren Wahrheitstafel Induktion Absorption assoziativ KNF DNF Literal Hornformel Markierungsalgorithmus '
        'polynomiell Folgerung König Teilbaum Resolvente Klausel Tableau Äquivalenzrelation zirkulär Term Matrix Universum Struktur Modell Allquantor Skolemform Pränexform '
        'Unifikator Substitution Herbrand Identität Rahmen Modalrang transitiv',
      'functional_programming': 'Lambda-Ausdruck Beta-Reduktion Signatur Mustererkennung Wächter Wahrheitstabelle Rekursion Fakultät Prädikat Faltung Typalias Konstruktor '
        'Binärbaum Teilbaum Post-Order-Traversierung Suchbaum Komposition Listenkomprehension Teiler Tupel Countdown Potenz Insertion-Sort Quicksort Pivotelement Zeichenkette Aktion Echo Zustand',
      'databases': 'Datenbank Datenmodell Redundanz Schema Instanz Transaktion DDL DML Primärschlüssel Fremdschlüssel Entität Beziehungsmenge Kardinalität Spezialisierung '
        'Diskriminator Projektion Selektion Verbund Aggregation Division Gruppe Unterabfrage Alias CASCADE CHECK HAVING Relationenschema',
    };
    final missing = <String>[];
    for (final script in scripts.values) {
      for (final word in (words[script.course.id] ?? '').split(' ').where((word) => word.isNotEmpty)) {
        if (script.suggest(word).isEmpty) missing.add('${script.course.id}: $word');
      }
      // Each title of the script can be found too, and every suggestion leads to an existing place.
      for (final concept in script.concepts) {
        final reason = '${script.course.id}: ${concept.number} ${concept.name}';
        if (!script.suggest(concept.name).any((one) => one.concept == concept)) missing.add(reason);
        if (concept.block != null) expect(concept.lesson.general.map((block) => block.id), contains(concept.block), reason: reason);
      }
      expect(script.concepts.length, greaterThan(100), reason: script.course.id);
    }
    String first(String course, String typed) { final (:concept, :german) = scripts[course]!.suggest(typed).first; return '${concept.name} ${german ?? ''}'.trim(); }
    expect(first('mathematik_1', 'Menge'), 'Set Menge');
    expect(first('mathematik_1', 'power s'), 'Power set');
    expect(first('mathematik_1', 'Reflexivität'), 'Reflexivity');
    expect(first('databases', 'Fremdschl'), 'Foreign key Fremdschlüssel');
    expect(first('vwl', 'price el'), 'Price elasticity of demand');
    expect(scripts['mathematik_1']!.suggest('qqqq'), isEmpty);
    expect(scripts['mathematik_1']!.suggest(' '), isEmpty);
    expect(words.keys.where((id) => !scripts.containsKey(id)), isEmpty);
    expect(missing, isEmpty);
  });
}

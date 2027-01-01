import 'package:flutter_test/flutter_test.dart';
import 'package:ub_content/src/tests/figures.dart';
import 'package:ub_content/ub_content.dart';

/// The parts of an Aufgabe, read from the text of the sheet: '(1)', '(2)', ...
Set<String> _partsIn(List<Block> sheet) {
  final text = sheet.map((block) => switch (block) { TextBlock(:final text) => text, MathBlock(:final tex) => tex, _ => '' }).join('\n');
  return {for (final match in RegExp(r'(?:^|\s)(\(\d\))', multiLine: true).allMatches(text)) match[1]!};
}

/// The parts of the other sheets, by lesson. An Aufgabe without parts is not listed.
const _parts = {
  'functional_programming': {
    '1.1': 'a) (1) ; a) (2) ; a) (3) ; b) (1) ; b) (2) ; b) (3)', '1.2': '(1) ; (2) ; (3) ; (4)', '1.3': '(1) ; (2) ; (3) ; (4)',
    '1.4': 'a) (1) ; a) (2) ; a) (3) ; a) (4) ; a) (5) ; b) ; c) ; d)', '1.5': '(1) ; (2) ; (3)',
    '2.2': '(1) ; (2)', '2.4': '1. (a) ; 1. (b) ; 2. ; 3. ; 4.',
    '3.1': '1. ; 2. ; 3. ; 4. ; 5.', '3.2': '1. ; 2. ; 3. ; 4. ; 5.', '3.3': '1. ; 2. ; 3. ; 4.', '3.4': '1. ; 2. ; 3. ; 4. ; 5.',
    '4.1': 'a) ; b)', '4.2': 'a) ; b) ; c)', '4.3': 'a) ; b)', '4.4': 'a) ; b) ; c) ; d)',
    '5.3': '(1) ; (2) ; (3) ; (4)', '5.5': '(1) ; (2) ; (3)',
  },
  'formal_logic': {
    '1.2': '(a) ; (b) ; (c) ; (d) ; (e)', '1.3': '(a) ; (b)', '1.4': '(a) ; (b) ; (c)',
    '2.1': '(a) ; (b) ; (c)', '2.2': '(a) ; (b) ; (c) ; (d)', '2.3': '(a) ; (b) ; (c) ; (d)', '2.4': '(a) ; (b)',
    '3.3': '(a) ; (b)', '3.4': '(a) ; (b) ; (c)', '4.1': '(a) ; (b)', '4.2': '(a) ; (b)',
    '5.2': '(a) ; (b)', '5.3': '(a) ; (b)', '5.4': '(a) ; (b) ; (c) ; (d)',
    '6.1': '(a) ; (b)', '6.2': '(a) ; (b) ; (c) ; (d)', '6.3': '(a) ; (b)', '6.4': '1. ; 2. ; 3. ; 4. ; 5. ; 6.',
    '7.2': '(a) ; (b) ; (c) ; (d)', '7.3': '(a) ; (b)', '7.4': '(a) ; (b)',
    '10.2': '(a) ; (b) ; (c) ; (d)', '10.3': '(a) ; (b) ; (c) ; (d)', '10.4': '(a) ; (b) ; (c) ; (d)',
    '11.1': '(a) ; (b) ; (c) ; (d)', '11.2': '(a) ; (b)', '11.3': '(a) ; (b)', '11.4': '(a) ; (b)',
  },
  'databases': {
    '1.1': 'a) ; b) ; c) ; d) ; e) ; f) ; g) ; h) ; i) ; j)', '1.2': 'a) ; b) ; c) ; d)', '1.3': 'a) ; b) ; c)', '1.4': 'a) ; b) ; c)',
    '2.1': 'a) ; b) ; c) ; d) ; e) ; f) ; g) ; h)', '2.2': 'a) ; b) ; c) ; d)', '2.3': 'a) ; b)',
    '3.1': 'a) ; b) ; c) ; d) ; e) ; f)', '3.2': 'a) ; b) ; c) ; d) ; e) ; f)', '3.4': 'a) ; b)',
    '4.1': 'a) ; b) ; c) ; d)', '4.2': 'a) ; b) ; c) ; d) ; e)', '4.3': 'a) ; b) ; c) ; d) ; e) ; f)',
  },
};

void main() {
  test('every sheet of every course has enough sound questions', () {
    expect(questions.keys, unorderedEquals(scripts.keys));
    for (final MapEntry(key: id, value: script) in scripts.entries) {
      final lessons = {for (final sheet in script.sheets) for (final lesson in sheet.lessons) lesson.number};
      final all = questions[id]!;
      expect(all.map((q) => '${q.text}\n${q.code}').toSet(), hasLength(all.length), reason: '$id repeats a question');
      for (var i = 0; i < script.sheets.length; i++) {
        expect(all.where((q) => q.section == script.numberOf(i)).length, greaterThanOrEqualTo(10), reason: '$id ${script.numberOf(i)}');
      }
      for (final q in all) {
        final reason = '$id ${q.lesson}: ${q.text}';
        expect(lessons, contains(q.lesson), reason: reason);
        expect(q.options.toSet(), hasLength(q.isTyped || q.program != null ? 0 : 4), reason: reason);
        expect(q.accepts(q.solution), isTrue, reason: reason);
        for (final wrong in q.options.skip(1)) { expect(q.accepts(wrong), isFalse, reason: reason); }
        for (final text in [q.text, q.explanation, ...q.options]) {
          expect(r'$'.allMatches(text).length.isEven, isTrue, reason: '$reason\n$text');
          expect('`'.allMatches(text).length.isEven, isTrue, reason: '$reason\n$text');
        }
        // The options are shuffled, so no explanation may count them.
        expect(q.explanation, isNot(matches(RegExp(
          r'\b(first|second|third|fourth|last|other|others) (option|answer|set|formula)\b', caseSensitive: false))), reason: reason);
      }
    }
  });
  test('the tests of a course with sheets ask every part of every sheet, and nothing else', () {
    for (final MapEntry(key: id, value: script) in scripts.entries) {
      final all = questions[id]!;
      expect(all.map((q) => q.likeSheet).toSet(), {!isTheoryOnly(script.course)}, reason: id);
      for (final lesson in script.sheets.expand((sheet) => sheet.lessons)) {
        final own = all.where((q) => q.lesson == lesson.number);
        expect(own, isNotEmpty, reason: '$id ${lesson.number}');
        if (isTheoryOnly(script.course)) continue;
        final reason = '$id ${lesson.number} ${lesson.worksheetLabel}';
        expect(own.length, greaterThanOrEqualTo(2), reason: reason);
        final parts = id == 'mathematik_1' ? _partsIn(lesson.worksheet) : (_parts[id]![lesson.number] ?? '').split(' ; ').where((one) => one.isNotEmpty).toSet();
        expect(own.expand((q) => q.sheetParts).toSet(), parts, reason: reason);
        // In the order of the sheet. Questions about the whole Aufgabe have no part.
        final order = [for (final q in own) if (q.sheetParts.isNotEmpty) q.sheetParts.last];
        expect(order, [...order]..sort(), reason: reason);
      }
      // Tests show the questions in this order.
      final places = [for (final q in all) q.section * 100 + q.task];
      expect(places, [...places]..sort(), reason: id);
    }
  });
  test('every question leads to an existing title of the general theory', () {
    for (final MapEntry(key: id, value: script) in scripts.entries) {
      for (final q in questions[id]!) {
        final place = placeOf(script, q), reason = '$id ${q.lesson} ${q.sheetParts} ${q.theory}: ${q.text}';
        expect(place.title, startsWith(q.theory ?? q.lesson), reason: reason);
        if (place.block != null) expect(place.lesson.general.map((b) => b.id), contains(place.block), reason: reason);
        // A task like one on the sheet always names the title that helps.
        if (q.likeSheet) { expect(place.block, isNotNull, reason: reason); } else { expect(place.lesson.number, q.lesson, reason: reason); }
        // Where a lesson has titles, no question may stop at its beginning.
        if (place.block == null) expect(place.lesson.general.whereType<HeadingBlock>(), isEmpty, reason: reason);
      }
    }
  });
  test('a question can show an E-R diagram', () {
    final question = parseQuestions('# 1.1 a)\n? x\n```er\nentity A 0 0\nrelation r 1 0\nA [1..*] -- r\n```\n= 1\n! y', likeSheet: true).single;
    expect(question.code, isNull);
    expect(question.diagram!.lines.single.range, '[1..*]');
  });
  test('questions and answers have drawings', () {
    expect({for (final all in questions.values) for (final question in all) ?question.figure}, questionFigures.values.toSet(), reason: 'a drawing is not used');
    for (final MapEntry(key: name, value: Figure(:caption, :height, :marks)) in questionFigures.entries) {
      expect(caption, matches(RegExp(r'^[A-Z].*[.]$')), reason: name);
      expect(height, inInclusiveRange(30, 260), reason: name);
      for (final text in [caption, for (final mark in marks) if (mark is Note) mark.text]) { expect(r'$'.allMatches(text).length.isEven, isTrue, reason: '$name: $text'); }
    }
    expect(() => parseQuestions('# 1.1\n? x\n@ nothing\n= 1\n! y'), throwsFormatException);
  });
  test('typed answers do not depend on how a number is written', () {
    Question typed(String answer) => parseQuestions('# 1.1\n? x\n= $answer\n! y').single;
    for (final answer in ['3000', ' 3,000', '3.000 €', '€3000']) { expect(typed('3000').accepts(answer), isTrue, reason: answer); }
    for (final answer in ['-0.4', '−0,4', '-0,40']) { expect(typed('-0.4').accepts(answer), isTrue, reason: answer); }
    for (final answer in ['', '300', '30000', '3', null]) { expect(typed('3000').accepts(answer), isFalse, reason: answer); }
    expect(typed('3 | the third').accepts('The Third'), isTrue);
    expect(typed('20').accepts('20 %'), isTrue);
    expect(typed('0.125').accepts('0,125'), isTrue);
  });
  test('broken questions are rejected', () {
    for (final source in ['# 1.1\n? x\n! y', '# 1.1\n? x\n+ a\n- b\n! y', '? x\n= 1\n! y', '# 1.1\n? x\n= 1\n+ a\n! y', '# 1.1\n? x\n= 1\nmore']) {
      expect(() => parseQuestions(source), throwsFormatException, reason: source);
    }
  });
}

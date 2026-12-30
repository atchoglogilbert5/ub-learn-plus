import 'package:flutter_test/flutter_test.dart';
import 'package:ub_content/ub_content.dart';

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
        expect(q.options.toSet(), hasLength(q.isTyped ? 0 : 4), reason: reason);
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
  test('Mathematics I has tasks like every Aufgabe of its sheets', () {
    final tasks = questions['mathematik_1']!.where((q) => q.likeSheet).toList();
    for (final lesson in actualExercises.keys) {
      expect(tasks.where((q) => q.lesson == lesson).length, greaterThanOrEqualTo(2), reason: lesson);
    }
    expect({for (final q in tasks) q.lesson}, actualExercises.keys.toSet());
    expect(questions['mathematik_1']!.where((q) => !q.likeSheet).length, 100);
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

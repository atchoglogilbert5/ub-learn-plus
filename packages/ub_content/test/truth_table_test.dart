import 'package:flutter_test/flutter_test.dart';
import 'package:ub_content/ub_content.dart';

// The rows as one text of 0 and 1, with the atoms in the order of the alphabet.
String column(String tex, [List<String>? atoms]) {
  final formula = Formula.parse(tex)!;
  final table = TruthTable(atoms ?? ({...formula.atoms}.toList()..sort()), [formula]);
  return [for (var row = 0; row < table.rows; row++) table.value(row, 0) ? '1' : '0'].join();
}

void main() {
  test('formulas are read with the usual strength of the signs', () {
    expect(column(r'A \land B'), '0001');
    expect(column(r'A \lor B'), '0111');
    expect(column(r'A \Rightarrow B'), '1101');
    expect(column(r'A \Leftrightarrow B'), '1001');
    expect(column(r'P \downarrow Q'), '1000');
    expect(column(r'\neg A \land B'), '0100');
    expect(column(r'\neg (A \land B)'), '1110');
    expect(column(r'A \lor B \land C'), column(r'A \lor (B \land C)'));
    expect(column(r'A \land B \Rightarrow C'), column(r'(A \land B) \Rightarrow C'));
    expect(column(r'A \Rightarrow B \Rightarrow C'), column(r'A \Rightarrow (B \Rightarrow C)'));
    expect(column(r'\neg \neg A'), '01');
  });

  test('other mathematics is not taken for a formula', () {
    for (final tex in [r'\forall x \, P(x)', r'x^{2} > 3', r'\Box A', r'A \land', r'(A \lor B', r'A = 0', '', r'\{A,B\}', r'N(P,Q)']) {
      expect(Formula.parse(tex), isNull, reason: tex);
    }
  });

  test('a table has a column for each part, from the inside to the outside', () {
    final question = questions['mathematik_1']!.firstWhere((one) => one.text.startsWith('In which rows is'));
    final table = TruthTable.of(question)!;
    expect(table.atoms, ['A', 'B', 'C']);
    expect(table.columns.map((one) => one.tex), [r'A \Rightarrow B', r'B \Rightarrow C', r'C \Rightarrow A',
      r'(A \Rightarrow B) \land (B \Rightarrow C) \land (C \Rightarrow A)']);
    expect([for (var row = 0; row < 8; row++) table.value(row, 3)], [true, for (var i = 0; i < 6; i++) false, true]);
  });

  test('long formulas are broken at their signs, without losing anything', () {
    expect(Formula.parse(r'A \Rightarrow B')!.lines(7), [r'A \Rightarrow B']);
    expect(Formula.parse(r'(A \Rightarrow B) \land (B \Rightarrow C) \land (C \Rightarrow A)')!.lines(7),
      [r'(A \Rightarrow B)', r'\land (B \Rightarrow C)', r'\land (C \Rightarrow A)']);
    for (final question in [...questions['mathematik_1']!, ...questions['formal_logic']!]) {
      for (final column in TruthTable.of(question)?.columns ?? const <Formula>[]) {
        String plain(String tex) => tex.replaceAll(' ', '');
        expect(plain(column.lines(7).join()), plain(column.tex), reason: question.text);
      }
    }
  });

  test('the tables agree with the answers of the questions', () {
    var counted = 0, equivalent = 0, tautologies = 0;
    for (final question in [...questions['mathematik_1']!, ...questions['formal_logic']!]) {
      final table = TruthTable.of(question);
      if (table == null) continue;
      expect(table.atoms.length, inInclusiveRange(1, 3), reason: question.text);
      String values(int column) => [for (var row = 0; row < table.rows; row++) table.value(row, column) ? '1' : '0'].join();
      if (RegExp('In how many of the 8 rows|How many valuations').hasMatch(question.text)) {
        expect('${'1'.allMatches(values(table.columns.length - 1)).length}', question.solution, reason: question.text);
        counted++;
      }
      if (question.text.contains('a tautology?')) {
        expect(!values(table.columns.length - 1).contains('0'), question.solution.startsWith('Yes'), reason: question.text);
        tautologies++;
      }
      if (RegExp('equivalent to|What is the [CD]NF|How do you write').hasMatch(question.text) && question.options.length == 4) {
        // The options have their own columns. Only the right one is equal to the formula asked for.
        final asked = Formula.parse(RegExp(r'\$([^$]+)\$').allMatches(question.text.replaceFirst(RegExp(r'^.* stands for [^.]*\. '), '')).first[1]!);
        final options = [for (final option in question.options) if (option.startsWith(r'$')) Formula.parse(option.substring(1, option.length - 1))];
        if (asked == null || options.length < 4 || options.contains(null)) continue;
        expect([for (final option in options) column(option!.tex, table.atoms) == column(asked.tex, table.atoms)].first, isTrue, reason: question.text);
        equivalent++;
      }
    }
    expect((counted > 3, equivalent > 5, tautologies > 2), (true, true, true), reason: '$counted $equivalent $tautologies');
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_math_fork/tex.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ub_content/ub_content.dart';
import 'package:ub_ui/ub_ui.dart';

String show(String source) => parseInline(source)
    .map((p) => switch (p) { TextPiece(:final text) => text, TexPiece(:final tex) => '<$tex>' })
    .join().replaceAll('\u00a0', '~');

Iterable<Block> _blocks(Script script) =>
    script.sheets.expand((sheet) => sheet.lessons).expand((lesson) => lesson.blocks);

Iterable<String> allTexts() sync* {
  for (final sheet in sheets) { for (final topic in sheet.topics) { yield topic.title; yield topic.body; } }
  yield* generalProblems.values;
  for (final list in extraTheory.values) { yield* list; }
  for (final list in workedExamples.values) { yield* list.take(2); }
  yield* [...actualExercises.values, ...glossary.values, ...generalFallback.values];
  for (final script in [mathematik1Script, functionalProgrammingScript, databasesScript]) {
    yield* script.glossary.values;
    for (final block in _blocks(script)) {
      if (block is TextBlock) yield block.text;
      if (block is TableBlock) { for (final row in block.rows) { yield* row; } }
    }
  }
  final logic = scripts['formal_logic']!.sheets.expand((sheet) => sheet.lessons);
  for (final block in logic.expand((lesson) => [...lesson.general, ...lesson.worked!.problem, ...lesson.worked!.solution])) {
    if (block is TextBlock) yield block.text;
    if (block is TableBlock) { for (final row in block.rows) { yield* row; } }
  }
  for (final table in tables.values) { for (final row in table) { yield* row; } }
}

void main() {
  test('simple maths becomes text, scripts become widgets', () {
    expect(show(r'Let $A \Rightarrow B$.'), 'Let A~⇒~B.');
    expect(show(r'map $f_{A}(x)=Ax$ and'), r'map <f_{A}(x)=Ax> and');
    expect(show(r'($2^{n}$ rows'), r'<\text{(}2^{n}> rows');
    expect(show(r'space $\mathbb{R}^{3}$.'), r'space <\mathbb{R}^{3}\text{.}>');
    expect(show(r'$x=-1$'), 'x~=~−1');
    expect(show(r'$f(x,y)=(x+2y,-y)$'), 'f(x,~y)~= (x~+~2y,~−y)');
    expect(show(r'$\dim U$, $\ker f$'), 'dim~U, ker~f');
    expect(show(r'$P_{B}$-basis'), r'<P_{B}\text{-}>basis');
    expect(show(r'$M_{D\leftarrow C}(g) = M_{C\leftarrow B}(f)\circ g$'), contains('=> <'));
    expect(show('plain 12 text'), 'plain 12 text');
  });
  test('long relational algebra may break after its operators', () {
    const short = r'\pi_{\text{a}}(\text{R} \bowtie \text{S})';
    const long = r'\pi_{\text{name}}(\sigma_{\text{age}=\text{total}}(\text{Person} \bowtie \rho_{\text{T}(\text{personID},\,\text{total})}({}_{\text{director}}\mathcal{G}_{\text{sum}(\text{minutes})}(\text{Film}))))';
    expect(parseInline('\$$short\$').whereType<TexPiece>(), hasLength(1));
    expect(parseInline('\$$long\$').whereType<TexPiece>(), hasLength(2));
    expect([isLongAlgebra(short), isLongAlgebra(long), isLongAlgebra(r'\sum_{k=0}^{n}' * 9)], [false, true, false]);
  });
  test('code between backticks is not read as maths', () {
    final pieces = parseInline(r'Use `f $ x` for $x$ or ``n `mod` 2``.');
    expect(pieces.whereType<TextPiece>().where((p) => p.font == MathFont.code).map((p) => p.text.replaceAll('\u00a0', ' ')),
      [r'f $ x', 'n `mod` 2']);
    expect(withoutMath(r'Use `f $ x` for $x$ here').contains('x'), isFalse);
    expect(() => parseInline('one ` only'), throwsFormatException);
  });
  test('every test question can be drawn, and its code is in one piece', () {
    for (final question in questions.values.expand((all) => all)) {
      for (final text in [question.text, ...question.options, question.explanation]) {
        // Code that has backticks itself needs two on each side, or it falls apart here.
        final code = parseInline(text).whereType<TextPiece>().where((piece) => piece.font == MathFont.code);
        for (final piece in code) { expect(piece.text.replaceAll('\u00a0', ' '), piece.text.replaceAll('\u00a0', ' ').trim(), reason: text); }
      }
    }
  });
  test('every formula on its own line is valid', () {
    for (final block in scripts.values.expand(_blocks).whereType<MathBlock>()) {
      expect(() => TexParser(block.tex, const TexParserSettings()).parse(), returnsNormally, reason: block.id);
    }
  });
  test('every Formal Logic formula parses, including modal notation', () {
    expect(show(r'$\Box P\Rightarrow\diamond P$'), '□P~⇒~◊P');
    for (final sheet in formalLogicSheets) {
      for (final topic in sheet.topics.cast<StudyTopic>()) {
        for (final text in [topic.title, topic.body, topic.generalProblem, topic.generalAnswer,
          topic.workedProblem, topic.workedAnswer]) {
          for (final piece in parseInline(text)) {
            if (piece is TexPiece) {
              TexParser(piece.tex, const TexParserSettings()).parse();
            }
          }
        }
      }
    }
  });
  test('every text of every script can be read', () {
    for (final block in scripts.values.expand(_blocks).whereType<TextBlock>()) {
      expect(() => parseInline(block.text), returnsNormally, reason: block.id);
    }
  });
  test('every text in the courses is valid', () {
    // Maths characters that must not be left in ordinary text.
    final leftover = RegExp(r'[−·⇒⇔∈∉→↦←¬≤≥≠∩∪∘×∧∨∀∃≡⊆∖∅√αβγφψθπℝℤℕℚℂ²³ⁿᵏ₀₁₂₃ₙ=^_\\]');
    final problems = <String>[];
    var widgets = 0;
    for (final text in allTexts()) {
      try {
        for (final piece in parseInline(text)) {
          if (piece is TexPiece) {
            widgets++;
            TexParser(piece.tex, const TexParserSettings()).parse();
          } else if (piece is TextPiece && piece.font == MathFont.none && leftover.hasMatch(piece.text)) {
            problems.add('left in text: ${piece.text}');
          }
        }
      } catch (error) {
        problems.add('$error in $text');
      }
    }
    expect(problems, isEmpty);
    expect(widgets, greaterThan(300));
  });
  testWidgets('MathText draws words and maths', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: SizedBox(width: 200,
      child: MathText(r'The matrix $A=\begin{pmatrix}1&2\\0&1\end{pmatrix}$ maps $\mathbb{R}^{2}$ to itself.',
        style: TextStyle(fontSize: 16))))));
    expect(tester.takeException(), isNull);
  });
}

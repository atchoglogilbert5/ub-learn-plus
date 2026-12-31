import '../figure.dart';
import '../figure_kinds.dart';

/// A sentence above, its two statements below it with their letters, and the formula at the bottom.
Figure sentenceToFormula(String caption, String sentence, (String, String) first, String sign, (String, String) second, String formula) => Figure(caption, 178, [
  ...graphMarks({
    's': Node(sentence, 175, 20, look: Look.box, width: 340),
    'a': Node(first.$1, 66, 76, look: Look.box, width: 130, tint: Tint.blue, fill: .14), 'w': Node(sign, 175, 76, look: Look.plain, bold: true), 'b': Node(second.$1, 284, 76, look: Look.box, width: 130, tint: Tint.orange, fill: .16),
    'f': Node(formula, 175, 156, look: Look.box, width: 120, size: 15, tint: Tint.teal, fill: .14),
  }, const [Link('s', 'a'), Link('s', 'w'), Link('s', 'b')]),
  Note(first.$2, 66, 118, size: 15), Note(second.$2, 284, 118, size: 15),
  const Stroke([(66, 92), (66, 108)], tint: Tint.blue, arrow: true), const Stroke([(284, 92), (284, 108)], tint: Tint.orange, arrow: true),
  const Stroke([(80, 124), (130, 140)], arrow: true), const Stroke([(270, 124), (220, 140)], arrow: true),
]);

/// Further drawings of Formal Logic, in the order of the lessons.
final Map<String, Figure> moreLogicFigures = {
  '1.2:sentence': sentenceToFormula('The sentence is split into its two statements. The words between them give the sign.',
    'If it is cold, then I wear a coat.', ('it is cold', r'$C$'), 'if … then', ('I wear a coat', r'$W$'), r'$C\Rightarrow W$'),
  '7.2:allSome': Figure('Left: every cat lies inside “likes milk”. Right: at least one point lies in both sets.', 134, [
    const Oval(84, 64, 80, 52, tint: Tint.blue, fill: .1), const Oval(84, 74, 44, 28, tint: Tint.orange, fill: .18), const Note('likes milk', 84, 26, size: 12), const Note('cats', 84, 74, bold: true),
    const Oval(226, 64, 48, 46, tint: Tint.orange, fill: .14), const Oval(290, 64, 48, 46, tint: Tint.blue, fill: .12), const Note('cats', 204, 64, bold: true), const Note('likes\nmilk', 314, 64, size: 12),
    const Oval(258, 64, 4.5, 4.5, fill: 1, line: false),
    const Note(r'all: $C(x)\Rightarrow M(x)$', 84, 118, side: Side.below, gap: 0), const Note(r'some: $C(x)\land M(x)$', 258, 118, side: Side.below, gap: 0),
  ]),
  '1.4:allOnes': logicTable('In the last row all four connectives give 1. So formulas made only of them can never be 0 there.', const [r'$A$', r'$B$', r'$A\land B$', r'$A\lor B$', r'$A\Rightarrow B$', r'$A\Leftrightarrow B$'],
    const ['0 0 0 0 1 1', '0 1 0 1 1 0', '1 0 0 1 0 0', '1 1 1 1 1 1'], tints: const {(3, 2): Tint.orange, (3, 3): Tint.orange, (3, 4): Tint.orange, (3, 5): Tint.orange}, weights: const [.6, .6, 1, 1, 1, 1]),
  '2.1:negated': logicTable(r'$\neg(A\Rightarrow B)$ and $A\land\neg B$ have the same column. Both are 1 only for $A=1$, $B=0$.', const [r'$A$', r'$B$', r'$A\Rightarrow B$', r'$\neg(A\Rightarrow B)$', r'$A\land\neg B$'],
    const ['0 0 1 0 0', '0 1 1 0 0', '1 0 0 1 1', '1 1 1 0 0'], tints: tintColumns(4, const {3: Tint.blue, 4: Tint.blue}), weights: const [.6, .6, 1, 1.3, 1.1]),
  '2.2:count': logicTable(r'For $\oplus$ only the number of ones counts: odd gives 1, even gives 0. The brackets do not matter.', const [r'$A,B,C$', 'ones', 'even or odd', r'$A\oplus B\oplus C$'],
    const ['0,0,0 0 even 0', '1,0,0 1 odd 1', '1,1,0 2 even 0', '1,1,1 3 odd 1'], tints: const {(1, 2): Tint.orange, (1, 3): Tint.orange, (3, 2): Tint.orange, (3, 3): Tint.orange}, weights: const [1, .7, 1.1, 1.3]),
  '2.3:swap': logicTable('The negation turns every 1 into a 0. A column with only ones becomes a column with only zeros.', const [r'$A$', r'$F=A\lor\neg A$', r'$\neg F$'],
    const ['0 1 0', '1 1 0'], tints: tintColumns(2, const {1: Tint.blue, 2: Tint.orange}), under: const [(1, 1, 'tautology', Tint.blue), (2, 2, 'unsatisfiable', Tint.orange)], weights: const [.6, 1.2, 1]),
  '2.3:noRow': logicTable(r'If $F\Rightarrow G$ is a tautology, the orange row never occurs. So wherever $F$ is 1, $G$ is 1 too.', const [r'$F$', r'$G$', r'$F\Rightarrow G$', 'occurs?'],
    const ['0 0 1 possible', '0 1 1 possible', '1 0 0 never', '1 1 1 possible'], tints: const {(2, 0): Tint.orange, (2, 1): Tint.orange, (2, 2): Tint.orange, (2, 3): Tint.orange}),
  '2.4:rings': Figure('Neighbours must differ. With four steps the values fit. With three steps the last one meets an equal value.', 118, graphMarks(const {
    'a': Node('0', 30, 18, tint: Tint.blue, fill: .16), 'b': Node('1', 130, 18, tint: Tint.orange, fill: .16), 'c': Node('0', 130, 98, tint: Tint.blue, fill: .16), 'd': Node('1', 30, 98, tint: Tint.orange, fill: .16),
    'x': Node('0', 270, 18, tint: Tint.blue, fill: .16), 'y': Node('1', 326, 98, tint: Tint.orange, fill: .16), 'z': Node('0', 214, 98, tint: Tint.blue, fill: .16),
  }, const [Link('a', 'b', arrow: false), Link('b', 'c', arrow: false), Link('c', 'd', arrow: false), Link('d', 'a', arrow: false), Link('x', 'y', arrow: false), Link('y', 'z', arrow: false),
    Link('z', 'x', arrow: false, dashed: true, tint: Tint.orange, label: 'equal', side: Side.left)])),
  '3.1:way': ladder(r'One formula on its way to a CNF. Each step changes only one kind of thing.', const [
    ('start', r'$\neg(A\Rightarrow B)\lor C$'), (r'replace $\Rightarrow$', r'$\neg(\neg A\lor B)\lor C$'), ('De Morgan', r'$(A\land\neg B)\lor C$'), ('distribute', r'$(A\lor C)\land(\neg B\lor C)$'),
  ], tints: const [Tint.soft, Tint.blue, Tint.blue, Tint.orange]),
  '3.2:model': logicTable('Marked atoms get 1, all others get 0. This gives the smallest model of the example.', const ['atom', 'marked?', 'value'], const [r'$A$ yes 1', r'$B$ yes 1', r'$C$ no 0'],
    tints: const {(0, 1): Tint.blue, (0, 2): Tint.blue, (1, 1): Tint.blue, (1, 2): Tint.blue}),
  '3.3:direction': Figure('The arrow starts at the condition. The words “only if” turn it round.', 92, [
    ...graphMarks(const {
      'b': Node('B comes', 172, 18, look: Look.box, width: 80, tint: Tint.blue, fill: .14), 'a': Node('A comes', 300, 18, look: Look.box, width: 80, tint: Tint.orange, fill: .14),
      'c': Node('A comes', 172, 72, look: Look.box, width: 80, tint: Tint.orange, fill: .14), 'd': Node('B comes', 300, 72, look: Look.box, width: 80, tint: Tint.blue, fill: .14),
    }, const [Link('b', 'a'), Link('c', 'd')]),
    const Note('A if B', 6, 18, side: Side.right, bold: true, gap: 0), const Note('A only if B', 6, 72, side: Side.right, bold: true, gap: 0),
  ]),
  '3.4:opposite': logicTable(r'One of $A$ and $\neg A$ is always 1. So the clause is 1 in every row, whatever $B$ is.', const [r'$A$', r'$\neg A$', r'$B$', r'$A\lor\neg A\lor B$'],
    const ['0 1 0 1', '0 1 1 1', '1 0 0 1', '1 0 1 1'], tints: const {(0, 1): Tint.blue, (1, 1): Tint.blue, (2, 0): Tint.blue, (3, 0): Tint.blue}, weights: const [.7, .7, .7, 1.4]),
  '4.1:ponens': Figure('The same rule used forwards with modus ponens and backwards with modus tollens.', 156, [
    for (final (i, (name, given, result, there)) in const [('Modus ponens', r'$F$ is true', r'$G$ is true', true), ('Modus tollens', r'$F$ is false', r'$G$ is false', false)].indexed) if (30.0 + i * 78 case final y) ...[
      Note(name, 1, y - 20, side: Side.right, bold: true, gap: 0),
      ...graphMarks({
        'f': Node(given, 80, y + 18, look: Look.box, width: 110, height: 32, tint: there ? Tint.blue : Tint.orange, fill: .15), 'g': Node(result, 270, y + 18, look: Look.box, width: 110, height: 32, tint: there ? Tint.orange : Tint.blue, fill: .15),
      }, [Link(there ? 'f' : 'g', there ? 'g' : 'f', label: r'$F\Rightarrow G$')]),
    ],
  ]),
  '4.1:refute': logicTable(r'In the marked row both premises are 1, but $F$ is 0. This one row refutes the consequence.', const [r'$F$', r'$G$', r'$F\Rightarrow G$', r'premise $G$', r'conclusion $F$'],
    const ['0 0 1 0 0', '0 1 1 1 0', '1 0 0 0 1', '1 1 1 1 1'], tints: const {(1, 2): Tint.blue, (1, 3): Tint.blue, (1, 4): Tint.orange}, weights: const [.6, .6, 1, 1.1, 1.3]),
  '4.2:wide': Figure('Infinitely many vertices, but every path has only one edge. The infinity lies in the width.', 92, [
    ...graphMarks({'r': const Node('root', 175, 16, look: Look.box, tint: Tint.blue, fill: .15), for (var i = 0; i < 6; i++) '$i': Node('${i + 1}', 24.0 + i * 50, 74)}, [for (var i = 0; i < 6; i++) Link('r', '$i', arrow: false)]),
    const Note('…', 320, 74, size: 18), 
  ]),
  '4.3:sequences': Figure('All valuations for this rule: only the place of the change is different. Two sequences never change.', 132, [
    for (final (r, ones) in const [0, 1, 2, 5].indexed) ...[
      ...cellMarks([for (var i = 0; i < 5; i++) i < ones ? '1' : '0'], 2, 2 + r * 32.0, marked: {for (var i = 0; i < ones; i++) i}), Note('…', 188, 16 + r * 32.0),
      Note(const ['never 1', r'change after $A_1$', r'change after $A_2$', 'always 1'][r], 206, 16 + r * 32.0, side: Side.right, gap: 0),
    ],
  ]),
  '4.4:degree': Figure('Left: a vertex with four edges. Right: no vertex has more than three edges, so there is no place for a copy.', 104, graphMarks({
    'm': const Node('4', 76, 50, tint: Tint.orange, fill: .2), for (final (i, (x, y)) in const [(20.0, 14.0), (132.0, 14.0), (20.0, 88.0), (132.0, 88.0)].indexed) 's$i': Node('1', x, y),
    'p': const Node('3', 232, 50, tint: Tint.blue, fill: .16), 'q': const Node('3', 294, 50, tint: Tint.blue, fill: .16), for (final (i, (x, y)) in const [(204.0, 14.0), (204.0, 88.0), (324.0, 14.0), (324.0, 88.0)].indexed) 't$i': Node('1', x, y),
  }, [for (var i = 0; i < 4; i++) Link('m', 's$i', arrow: false), const Link('p', 'q', arrow: false), const Link('p', 't0', arrow: false), const Link('p', 't1', arrow: false), const Link('q', 't2', arrow: false), const Link('q', 't3', arrow: false)])),
  '5.1:derive': Figure('Two steps lead to the empty clause. So the three clauses at the top cannot be true together.', 150, graphMarks(const {
    'a': Node(r'$\{A,B\}$', 70, 18, look: Look.box, width: 86, tint: Tint.blue, fill: .14), 'b': Node(r'$\{\neg A\}$', 190, 18, look: Look.box, width: 86, tint: Tint.blue, fill: .14), 'c': Node(r'$\{\neg B\}$', 296, 18, look: Look.box, width: 86, tint: Tint.blue, fill: .14),
    'd': Node(r'$\{B\}$', 130, 76, look: Look.box, width: 70), 'e': Node(r'$\{\}$', 213, 132, look: Look.box, width: 70, tint: Tint.orange, fill: .22),
  }, const [Link('a', 'd'), Link('b', 'd'), Link('d', 'e'), Link('c', 'e')])),
  '5.2:example': Figure(r'The premises $A$ and $A\Rightarrow B$ together with the negated conclusion $\neg B$ lead to the empty clause.', 168, [
    const Note('premises', 130, 2, side: Side.below, size: 12, gap: 0), const Note('negated conclusion', 286, 2, side: Side.below, size: 12, gap: 0),
    ...graphMarks(const {
      'a': Node(r'$\{A\}$', 70, 38, look: Look.box, width: 86, tint: Tint.blue, fill: .14), 'b': Node(r'$\{\neg A,B\}$', 184, 38, look: Look.box, width: 86, tint: Tint.blue, fill: .14), 'c': Node(r'$\{\neg B\}$', 296, 38, look: Look.box, width: 86, tint: Tint.orange, fill: .14),
      'd': Node(r'$\{B\}$', 127, 94, look: Look.box, width: 70), 'e': Node(r'$\{\}$', 213, 150, look: Look.box, width: 70, tint: Tint.orange, fill: .22),
    }, const [Link('a', 'd'), Link('b', 'd'), Link('d', 'e'), Link('c', 'e')]),
  ]),
  '5.3:grow': Figure(r'$A$ and $\neg A$ fall away. Two clauses with three literals become one with four.', 104, [
    ...cellMarks(const [r'$A$', r'$B$', r'$C$'], 30, 4, width: 40, marked: const {0}), ...cellMarks(const [r'$\neg A$', r'$D$', r'$E$'], 192, 4, width: 40, marked: const {0}),
    const Stroke([(94, 38), (140, 66)], arrow: true), const Stroke([(256, 38), (210, 66)], arrow: true), ...cellMarks(const [r'$B$', r'$C$', r'$D$', r'$E$'], 90, 72, width: 40),
  ]),
  '5.4:pure': Figure(r'$\neg A$ occurs nowhere. So $A=1$ satisfies two clauses at once and harms none.', 82, [
    for (final (i, (one, two)) in const [(r'$A$', r'$B$'), (r'$A$', r'$\neg C$'), (r'$B$', r'$C$')].indexed) ...[
      ...cellMarks([one, two], 14 + i * 116.0, 4, width: 42, marked: i < 2 ? const {0} : const {}), Note(i < 2 ? 'satisfied' : 'remains', 57.5 + i * 116, 40, side: Side.below, bold: i == 2),
    ],
  ]),
  '6.3:three': Figure('Reflexive: every point has a loop. Symmetric: every arrow has one back. Transitive: two arrows have a shortcut.', 122, [
    ...graphMarks(const {
      'a': Node('1', 28, 62), 'b': Node('2', 82, 62), 'c': Node('1', 142, 62, tint: Tint.blue), 'd': Node('2', 206, 62, tint: Tint.blue), 'e': Node('1', 256, 74), 'f': Node('2', 296, 26), 'g': Node('3', 334, 74),
    }, const [Link('a', 'a', side: Side.above), Link('b', 'b', side: Side.above), Link('c', 'd', bend: -8), Link('d', 'c', bend: -8), Link('e', 'f'), Link('f', 'g'), Link('e', 'g', tint: Tint.orange)]),
    const Note('reflexive', 55, 98, side: Side.below, bold: true), const Note('symmetric', 174, 98, side: Side.below, bold: true), const Note('transitive', 295, 98, side: Side.below, bold: true),
  ]),
  '6.3:loop': Figure(r'The arrow and the loop count as two arrows $x\to y\to y$. Circularity then demands the orange arrow back.', 82, graphMarks(const {
    'x': Node(r'$x$', 110, 52, tint: Tint.blue, fill: .14), 'y': Node(r'$y$', 230, 52, tint: Tint.blue, fill: .14),
  }, const [Link('x', 'y', bend: -8, label: 'first'), Link('y', 'y', side: Side.right, label: 'second'), Link('y', 'x', bend: -8, tint: Tint.orange)])),
  '6.4:digit': Figure('Numbers with the same last digit are sent to the same value. Each value gives one class.', 136, mappingMarks(const ['12', '32', '5', '15', '7'], const ['2', '5', '7'], const [(0, 0), (1, 0), (2, 1), (3, 1), (4, 2)],
    left: 80, width: 190, top: 18, height: 116, fromName: 'number', toName: 'last digit')),
  '7.1:parts': tree('Every node is a partial formula, four in all. The terms inside the brackets are not formulas.', const Branch(r'$\exists x\,(P(x)\land Q(a))$', [Branch(r'$P(x)\land Q(a)$', [Branch(r'$P(x)$', [], Tint.blue), Branch(r'$Q(a)$', [], Tint.blue)])]), look: Look.box),
  '7.1:terms': tree(r'The atomic formula $R(x,f(g(a)))$. All nodes below $R$ begin a term: $x$, $f(g(a))$, $g(a)$ and $a$.', const Branch(r'$R$', [Branch(r'$x$', [], Tint.blue), Branch(r'$f$', [Branch(r'$g$', [Branch(r'$a$', [], Tint.blue)], Tint.blue)], Tint.blue)], Tint.orange), level: 44),
  '7.2:quantifiers': Figure(r'Coloured elements have the property $F$. One is enough for $\exists$, but $\forall$ needs all of them.', 118, [
    for (final (r, (count, all, some)) in const [(3, 'true', 'true'), (1, 'false', 'true'), (0, 'false', 'false')].indexed) if (40.0 + r * 32 case final y) ...[
      Box(2, y - 14, 130, 28, tint: Tint.soft, radius: 14), for (var i = 0; i < 3; i++) Oval(32 + i * 35, y, 8, 8, tint: i < count ? Tint.blue : Tint.soft, fill: i < count ? 1 : 0),
      Note(all, 200, y, bold: all == 'true'), Note(some, 300, y, bold: some == 'true'),
    ],
    const Note(r'$\forall x\,F(x)$', 200, 12), const Note(r'$\exists x\,F(x)$', 300, 12),
  ]),
  '7.3:incoming': Figure('Every point has an outgoing arrow. But no arrow ends at 1, so not every point has an incoming one.', 70, graphMarks(const {
    '1': Node('1', 90, 44, tint: Tint.orange, fill: .18), '2': Node('2', 180, 44), '3': Node('3', 270, 44),
  }, const [Link('1', '2'), Link('2', '3', bend: -8), Link('3', '2', bend: -8)])),
  '7.4:differ': Figure(r'Three elements need three inequalities: one for each pair.', 112, graphMarks(const {
    'x': Node(r'$x$', 175, 18, tint: Tint.blue, fill: .15), 'y': Node(r'$y$', 105, 94, tint: Tint.blue, fill: .15), 'z': Node(r'$z$', 245, 94, tint: Tint.blue, fill: .15),
  }, const [Link('x', 'y', arrow: false, label: r'$\ne$', side: Side.left), Link('x', 'z', arrow: false, label: r'$\ne$', side: Side.right), Link('y', 'z', arrow: false, label: r'$\ne$', side: Side.below)])),
  '8.1:join': logicTable(r'If the columns $F$ and $G$ are full, the column $F\land G$ is full too. So two $\forall$ may be joined with $\land$.', const ['element', r'$F$', r'$G$', r'$F\land G$'],
    const ['1 1 1 1', '2 1 1 1', '3 1 1 1'], tints: tintColumns(3, const {1: Tint.blue, 2: Tint.blue, 3: Tint.orange})),
  '8.2:steps': ladder('One formula on its way to the clauses.', const [
    ('start', r'$\forall x\exists y\,R(x,y)\land\neg\exists z\,P(z)$'), ('negation', r'$\forall x\exists y\,R(x,y)\land\forall z\,\neg P(z)$'), ('to the front', r'$\forall x\exists y\forall z\,(R(x,y)\land\neg P(z))$'),
    ('Skolem', r'$\forall x\forall z\,(R(x,f(x))\land\neg P(z))$'), ('clauses', r'$\{R(x,f(x))\},\ \{\neg P(z)\}$'),
  ], box: 92, step: 46, tints: const [Tint.soft, Tint.blue, Tint.blue, Tint.orange, Tint.teal]),
  '8.3:groups': Figure('Every valid formula is also satisfiable. Outside lie the formulas that no structure makes true.', 176, const [
    Box(1, 1, 348, 174, tint: Tint.soft, fill: .05), Oval(130, 88, 118, 78, tint: Tint.blue, fill: .1), Oval(130, 112, 78, 40, tint: Tint.orange, fill: .16),
    Note('satisfiable', 130, 26, bold: true), Note(r'$\exists x\,P(x)$', 130, 52), Note('valid', 130, 98, bold: true), Note(r'$P(a)\lor\neg P(a)$', 130, 120), Note('unsatisfiable', 296, 70, bold: true), Note(r'$P(a)\land\neg P(a)$', 292, 100, size: 11),
  ]),
  '9.1:fit': logicTable('Only a variable can be replaced. In the last row the replacement would never end.', const ['pair', 'fits?', 'reason'],
    [r'$x,\,a$ yes $[x/a]$', r'$a,\,b$ no constants', r'$f(x),\,g(y)$ no functions', r'$x,\,f(x)$ no $x$~in~$f(x)$'.replaceAll('~', '\u00a0')], tints: const {(0, 1): Tint.blue, (1, 1): Tint.orange, (2, 1): Tint.orange, (3, 1): Tint.orange}),
  '9.2:proof': Figure(r'With $[x/a]$ both clauses speak about $P(a)$. They cancel, and the empty clause remains.', 118, graphMarks(const {
    'a': Node(r'$\{P(x)\}$', 90, 18, look: Look.box, width: 96, tint: Tint.blue, fill: .14), 'b': Node(r'$\{\neg P(a)\}$', 260, 18, look: Look.box, width: 96, tint: Tint.blue, fill: .14), 'c': Node(r'$\{\}$', 175, 98, look: Look.box, width: 70, tint: Tint.orange, fill: .22),
  }, const [Link('a', 'c'), Link('b', 'c')])..add(const Note(r'$[x/a]$', 106, 62, side: Side.left, gap: 0))),
  '9.4:names': Figure(r'The names $a$ and $b$ lead to the same object, so $a=b$ is true. The name $c$ leads to another one.', 112, mappingMarks(const [r'$a$', r'$b$', r'$c$'], const ['1', '2'], const [(0, 0), (1, 0), (2, 1)],
    left: 85, width: 180, top: 18, height: 92, fromName: 'names', toName: 'objects')),
  '9.4:everybody': Figure('Everybody likes Mia. So Mia also likes Mia: the orange loop belongs to it.', 104, graphMarks(const {
    'm': Node('Mia', 175, 58, tint: Tint.orange, fill: .18, look: Look.box), 'n': Node('Noah', 50, 58, look: Look.box), 'p': Node('Lea', 300, 58, look: Look.box),
  }, const [Link('n', 'm'), Link('p', 'm'), Link('m', 'm', side: Side.above, tint: Tint.orange)])),
  '10.2:negation': Figure('Coloured days have rain. In the first row some days are dry. In the second row all are dry.', 92, [
    for (final (r, (formula, rain)) in const [(r'$\neg\Box R$', {0, 2}), (r'$\Box\neg R$', <int>{})].indexed) ...[
      Note(formula, 4, 18 + r * 48.0, side: Side.right, gap: 0, size: 14), ...cellMarks([for (var i = 0; i < 4; i++) rain.contains(i) ? 'rain' : 'dry'], 66, 4 + r * 48.0, width: 46, tint: Tint.soft, marked: rain),
      Note(r == 0 ? 'not always' : 'always not', 268, 18 + r * 48.0, side: Side.right, gap: 0),
    ],
  ]),
  '10.3:inner': Figure(r'From $t$ only worlds with $F$ are reachable. So $\Box F$ holds in $t$, and $\diamond\Box F$ holds in $s$.', 122, graphMarks(const {
    's': Node(r'$s$', 50, 60, tint: Tint.blue, fill: .16), 't': Node(r'$t$', 160, 60, tint: Tint.orange, fill: .18), 'u': Node(r'$u:F$', 290, 22, look: Look.box), 'v': Node(r'$v:F$', 290, 98, look: Look.box),
  }, const [Link('s', 't'), Link('t', 'u'), Link('t', 'v')])),
  '11.1:tree': tree(r'The rank is counted from the leaves to the root: only $\Box$ and $\diamond$ add 1. The result is 3.', const Branch(r'$\diamond$: 3', [Branch(r'$\land$: 2', [Branch(r'$A$: 0', []), Branch(r'$\Box$: 2', [Branch(r'$\neg$: 1', [Branch(r'$\diamond$: 1', [Branch(r'$B$: 0', [])], Tint.orange)])], Tint.orange)])], Tint.orange), level: 42, look: Look.box),
  '11.2:contradiction': Figure(r'The diamond creates $t$ with $A$. The box writes $\neg A$ into the same world, so the path is closed.', 96, graphMarks(const {
    's': Node('\$s:\\diamond A\$\n\$s:\\Box\\neg A\$', 75, 46, look: Look.box, width: 100, height: 56, tint: Tint.blue, fill: .14), 't': Node('\$t:A\$\n\$t:\\neg A\$', 270, 46, look: Look.box, width: 90, height: 56, tint: Tint.orange, fill: .18),
  }, const [Link('s', 't', label: r'$sRt$')])),
  '11.3:cases': tree(r'The negated biconditional gives two branches. Both must be closed.', const Branch(r'$s:\neg(F\Leftrightarrow G)$', [Branch('\$s:F\$\n\$s:\\neg G\$', [], Tint.blue), Branch('\$s:\\neg F\$\n\$s:G\$', [], Tint.orange)]), look: Look.box, level: 66, height: 120),
};

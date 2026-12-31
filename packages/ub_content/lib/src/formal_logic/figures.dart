import 'dart:math' as math;
import '../extra_figures.dart';
import '../figure.dart';
import '../figure_kinds.dart';
import 'more_figures.dart';

const _p = Branch(r'$P$', [], Tint.blue, .14), _q = Branch(r'$Q$', [], Tint.blue, .14);

/// Two clauses with a line down to the clause that follows from them.
List<Link> _resolve(String a, String b, String result) => [Link(a, result, arrow: false), Link(b, result, arrow: false)];

/// One branch of a tableau from top to bottom, with a word at its end.
List<Mark> _path(double x, List<String> lines, String end, Tint tint) => [
  ...graphMarks({for (final (i, line) in lines.indexed) '$i': Node(line, x, 14 + i * 36, look: Look.plain)}, [for (var i = 1; i < lines.length; i++) Link('${i - 1}', '$i', arrow: false)]),
  Box(x - 34, 16 + lines.length * 34, 68, 22, tint: tint, fill: .22), Note(end, x, 27 + lines.length * 34, size: 12, bold: true),
];

/// A universe with the sets P and Q in it, its objects at their places, and what holds there.
List<Mark> world(double x, List<(String, double, double)> objects, String holds) => [
  Box(x - 82, 2, 164, 86, tint: Tint.soft), Oval(x - 36, 34, 36, 24, tint: Tint.blue, fill: .14), Oval(x + 40, 34, 36, 24, tint: Tint.teal, fill: .14), Note(r'$P$', x - 58, 34), Note(r'$Q$', x + 62, 34),
  for (final (name, px, py) in objects) ...[Oval(px, py, 4, 4, tint: Tint.orange, fill: 1, line: false), Note(name, px + 6, py, side: Side.right, gap: 0)],
  Note(holds, x, 90, side: Side.below, size: 12, bold: true, gap: 3),
];

/// The drawings of Formal Logic, by the block behind which they stand.
final Map<String, Figure> logicFigures = {
  ...moreLogicFigures,
  ...extraLogicFigures,
  '1.1:generalExample': tree('Each node is the root of one subformula: four nodes, four subformulas.',
    const Branch(r'$\land$', [_p, Branch(r'$\neg$', [_q])])),
  '1.3:t0': Figure(r'$F\oplus G$ is true where exactly one of the two holds, so not in the middle.', 92, const [
    Overlap([Oval(143, 46, 62, 42)], outside: [Oval(207, 46, 62, 42)]), Overlap([Oval(207, 46, 62, 42)], outside: [Oval(143, 46, 62, 42)]), Oval(143, 46, 62, 42), Oval(207, 46, 62, 42),
    Note(r'only $F$', 113, 46), Note('both', 175, 46), Note(r'only $G$', 237, 46),
  ]),
  '1.3:workedExample': tree(r'Five nodes, but $P$ stands there twice: four different subformulas.', const Branch(r'$\lor$', [Branch(r'$\land$', [_p, _p]), _q])),
  '2.3:t0': Figure('Every formula belongs to one of these three groups.', 100, const [
    Box(1, 2, 112, 48, tint: Tint.teal, fill: .16), Note('valid\nalways true', 57, 26, size: 12), Box(119, 2, 112, 48, tint: Tint.blue, fill: .16), Note('sometimes true', 175, 26, size: 12),
    Box(237, 2, 112, 48, tint: Tint.orange, fill: .16), Note('unsatisfiable\nnever true', 293, 26, size: 12),
    Stroke([(3, 58), (3, 66), (229, 66), (229, 58)], tint: Tint.soft), Note('satisfiable', 116, 66, side: Side.below, size: 12, bold: true),
  ]),
  '2.3:workedExample': Figure(r'The overlap $P\land Q$ lies completely inside $Q$. But $P$ reaches out of $Q$: there lies the countermodel.', 116, const [
    Overlap([Oval(130, 58, 104, 50), Oval(230, 58, 104, 50)], tint: Tint.teal), Oval(130, 58, 104, 50, tint: Tint.blue), Oval(230, 58, 104, 50, tint: Tint.teal),
    Note(r'$P$', 62, 34, size: 14), Note(r'$Q$', 298, 34, size: 14), Note(r'$P\land Q$', 180, 58), Oval(82, 54, 4, 4, tint: Tint.orange, fill: 1, line: false), Note(r'$P=1$, $Q=0$', 80, 60, side: Side.below, size: 12),
  ]),
  '3.2:workedExample': Figure('The mark moves along the rules. W is never reached and stays 0.', 62, graphMarks(const {
    'x': Node('X', 40, 24, tint: Tint.teal, fill: .3, bold: true, note: 'fact', side: Side.below), 'y': Node('Y', 130, 24, tint: Tint.teal, fill: .3, bold: true, note: 'step 1', side: Side.below),
    'z': Node('Z', 220, 24, tint: Tint.teal, fill: .3, bold: true, note: 'step 2', side: Side.below), 'w': Node('W', 310, 24, tint: Tint.soft, bold: true, note: 'not marked', side: Side.below),
  }, const [Link('x', 'y'), Link('y', 'z')])),
  '4.2:t0': Figure('Infinitely many nodes, but only two below each one: then one path never ends.', 170, [
    ..._binary(175, 14, 88, 0, true), const Stroke([(331, 139), (341, 166)], tint: Tint.orange, width: 2.4, dashed: true, arrow: true),
  ]),
  '4.4:workedExample': Figure('The middle of the star has three neighbours. On the path every vertex has at most two.', 104, [
    ...graphMarks(const {'m': Node('', 82, 56, look: Look.dot, tint: Tint.orange), 'a': Node('', 82, 14, look: Look.dot), 'b': Node('', 42, 86, look: Look.dot), 'c': Node('', 122, 86, look: Look.dot)},
      const [Link('m', 'a', arrow: false), Link('m', 'b', arrow: false), Link('m', 'c', arrow: false)]),
    ...graphMarks({for (var i = 0; i < 4; i++) '$i': Node('', 200 + i * 32, 56, look: Look.dot, tint: Tint.blue)}, [for (var i = 0; i < 3; i++) Link('$i', '${i + 1}', arrow: false)]),
    const Note('…', 182, 54), const Note('…', 314, 54),
  ]),
  '5.1:workedExample': Figure('Opposite literals cancel. The empty clause at the bottom shows the contradiction.', 146, graphMarks(const {
    'a': Node(r'$\{A\}$', 70, 18, look: Look.box, width: 76, tint: Tint.blue, fill: .12), 'b': Node(r'$\{\neg A,B\}$', 175, 18, look: Look.box, width: 86, tint: Tint.blue, fill: .12), 'c': Node(r'$\{\neg B\}$', 285, 18, look: Look.box, width: 76, tint: Tint.blue, fill: .12),
    'd': Node(r'$\{B\}$', 122, 74, look: Look.box, width: 76), 'e': Node(r'$\{\}$', 204, 128, look: Look.box, width: 76, tint: Tint.orange, fill: .25),
  }, [..._resolve('a', 'b', 'd'), ..._resolve('d', 'c', 'e')])),
  '6.1:generalExample': tree('AND stays on one branch, OR splits it. Both branches stay open, so there are models.',
    const Branch(r'$P\land(Q\lor R)$', [Branch(r'$P$', [Branch(r'$Q\lor R$', [Branch(r'$Q$', [], Tint.teal, .25, 'open'), Branch(r'$R$', [], Tint.teal, .25, 'open')])])]), look: Look.box, level: 44, height: 188),
  '6.1:workedExample': tree('On each branch a letter meets its own negation. All branches close: unsatisfiable.',
    const Branch(r'$(P\lor Q)\land\neg P\land\neg Q$', [Branch(r'$\neg P$, $\neg Q$', [Branch(r'$P$', [], Tint.orange, .25, r'closed by $\neg P$'), Branch(r'$Q$', [], Tint.orange, .25, r'closed by $\neg Q$')])]), look: Look.box, level: 48, height: 154, loose: 3),
  '6.3:generalExample': Figure('Both loops: reflexive. No arrow back from b to a: not symmetric.', 62, graphMarks(const {
    'a': Node('a', 125, 34, tint: Tint.blue, fill: .14), 'b': Node('b', 225, 34, tint: Tint.blue, fill: .14),
  }, const [Link('a', 'a', side: Side.left), Link('b', 'b', side: Side.right), Link('a', 'b')])),
  '6.4:workedExample': Figure('Every integer lies in exactly one class, together with its opposite.', 58, [
    for (final (i, text) in const ['0', '1   −1', '2   −2', '3   −3', '…'].indexed) if (const [26.0, 94.0, 176.0, 258.0, 328.0][i] case final x) ...[
      if (i < 4) Box(x - (i == 0 ? 22 : 37), 8, i == 0 ? 44 : 74, 42, tint: i == 0 ? Tint.orange : Tint.blue, fill: .14, radius: 20), Note(text, x, 29, size: 14),
    ],
  ]),
  '7.1:generalExample': tree('The predicate stands at the root. All below it are terms.', const Branch(r'$R$', [Branch(r'$f$', [Branch(r'$a$', [], Tint.blue, .14, 'constant')]), Branch(r'$x$', [], Tint.teal, .14, 'variable')], Tint.orange, .2), height: 160, loose: 3),
  '7.2:workedExample': Figure(r'Every $x$ has an arrow to a $y$ with $x+y=2$, so the sentence is true.', 132,
    mappingMarks(const ['0', '1', '2'], const ['0', '1', '2'], const [(0, 2), (1, 1), (2, 0)], left: 75, width: 200, top: 20, height: 110, fromName: r'$x$', toName: r'$y$')),
  '7.3:t0': quantifierOrder(r'Left: each $x$ may have its own $y$. Right: one $y$ must fit every $x$.', r'$\forall x\,\exists y$', r'$\exists y\,\forall x$', from: 'x', to: 'y'),
  '7.4:workedExample': Figure('Each of the six lines stands for one inequality. Together: at least four objects.', 128, graphMarks(const {
    'a': Node('a', 115, 20, tint: Tint.blue, fill: .14), 'b': Node('b', 235, 20, tint: Tint.blue, fill: .14), 'c': Node('c', 115, 108, tint: Tint.blue, fill: .14), 'd': Node('d', 235, 108, tint: Tint.blue, fill: .14),
  }, [for (final (from, to) in const [('a', 'b'), ('a', 'c'), ('a', 'd'), ('b', 'c'), ('b', 'd'), ('c', 'd')]) Link(from, to, arrow: false, tint: Tint.orange)])),
  '8.2:workedExample': Figure(r'A witness depends on every $\forall$ before it. That is what the Skolem function takes as input.', 128, [
    ...graphMarks(const {
      'u': Node(r'$\forall u$', 44, 22, look: Look.box, width: 62, tint: Tint.blue, fill: .14), 'v': Node(r'$\exists v$', 131, 22, look: Look.box, width: 62, tint: Tint.orange, fill: .18),
      'w': Node(r'$\forall w$', 218, 22, look: Look.box, width: 62, tint: Tint.blue, fill: .14), 'z': Node(r'$\exists z$', 305, 22, look: Look.box, width: 62, tint: Tint.orange, fill: .18),
      'f': Node(r'$v=f(u)$', 131, 104, look: Look.box, width: 92), 'g': Node(r'$z=g(u,w)$', 290, 104, look: Look.box, width: 104),
    }, const [Link('u', 'f', tint: Tint.blue), Link('u', 'g', tint: Tint.blue), Link('w', 'g', tint: Tint.blue)]),
  ]),
  '9.1:workedExample': Figure(r'First make both literals equal with $x\mapsto c$. Then they cancel as usual.', 146, graphMarks(const {
    'a': Node(r'$\{\neg P(x),Q(x)\}$', 72, 18, look: Look.box, width: 128, tint: Tint.blue, fill: .12), 'b': Node(r'$\{P(c)\}$', 192, 18, look: Look.box, width: 78, tint: Tint.blue, fill: .12), 'c': Node(r'$\{\neg Q(c)\}$', 296, 18, look: Look.box, width: 92, tint: Tint.blue, fill: .12),
    'd': Node(r'$\{Q(c)\}$', 132, 74, look: Look.box, width: 86, note: r'$x\mapsto c$', side: Side.left), 'e': Node(r'$\{\}$', 214, 128, look: Look.box, width: 76, tint: Tint.orange, fill: .25),
  }, [..._resolve('a', 'b', 'd'), ..._resolve('d', 'c', 'e')])),
  '9.4:generalExample': Figure(r'One constant and one function already give infinitely many terms.', 60, graphMarks(const {
    'a': Node(r'$a$', 24, 38, look: Look.box, width: 40, tint: Tint.blue, fill: .14), 'b': Node(r'$f(a)$', 116, 38, look: Look.box, width: 54, tint: Tint.blue, fill: .14), 'c': Node(r'$f(f(a))$', 226, 38, look: Look.box, width: 74, tint: Tint.blue, fill: .14), 'd': Node('…', 326, 38, look: Look.plain, width: 20),
  }, const [Link('a', 'b', label: r'$f$'), Link('b', 'c', label: r'$f$'), Link('c', 'd', label: r'$f$')])),
  '10.2:workedExample': Figure(r'From today both operators look only at later days. $\Box D$ fails here, $\diamond D$ holds.', 92, [
    ...graphMarks(const {
      '0': Node('today', 40, 62, look: Look.box, width: 62, bold: true), '1': Node('dry', 132, 62, look: Look.box, width: 56, tint: Tint.teal, fill: .2), '2': Node('rain', 220, 62, look: Look.box, width: 56, tint: Tint.orange, fill: .2), '3': Node('dry', 308, 62, look: Look.box, width: 56, tint: Tint.teal, fill: .2),
    }, const [Link('0', '1'), Link('0', '2', bend: -20), Link('0', '3', bend: -31)]),
  ]),
  '10.3:workedExample': Figure(r'From $u$ a world with $P$ can be reached, from $v$ none. So $\Box\diamond P$ is false at $w$.', 132, graphMarks(const {
    'w': Node('w', 40, 66, tint: Tint.blue, fill: .14, bold: true), 'u': Node('u', 170, 26, tint: Tint.teal, fill: .22, note: r'$\diamond P$: true', side: Side.below), 'v': Node('v', 170, 92, tint: Tint.orange, fill: .22, note: r'$\diamond P$: false', side: Side.below), 't': Node('t', 300, 26, tint: Tint.blue, fill: .14, note: r'$P$: true', side: Side.below),
  }, const [Link('w', 'u'), Link('w', 'v'), Link('u', 't')])),
  '10.4:workedExample': Figure(r'Without an arrow $\diamond P$ is false at $w$. With the loop $w$ sees itself.', 82, graphMarks(const {
    'w': Node('w', 88, 26, tint: Tint.orange, fill: .2, bold: true, note: '\$P\$: true\n\$\\diamond P\$: false', side: Side.below), 'x': Node('w', 254, 26, tint: Tint.teal, fill: .2, bold: true, note: '\$P\$: true\n\$\\diamond P\$: true', side: Side.below),
  }, const [Link('x', 'x', side: Side.right)])),
  '11.1:workedExample': tree('Count from the leaves up: only box and diamond add 1.',
    const Branch(r'$\diamond$ : 3', [Branch(r'$\land$ : 2', [Branch(r'$\Box$ : 1', [Branch(r'$P$ : 0', [], Tint.soft, .1)], Tint.blue, .14), Branch(r'$\diamond$ : 2', [Branch(r'$\Box$ : 1', [Branch(r'$Q$ : 0', [], Tint.soft, .1)], Tint.blue, .14)], Tint.blue, .14)])], Tint.blue, .14), look: Look.box, level: 44, loose: 3),
  '11.2:workedExample': Figure(r'The diamond creates $u$, the box sends $\neg Q$ there. $Q$ and $\neg Q$ meet: closed.', 56, [
    ...graphMarks(const {'w': Node('w', 128, 28, tint: Tint.blue, fill: .14, bold: true), 'u': Node('u', 252, 28, tint: Tint.orange, fill: .22, bold: true)}, const [Link('w', 'u')]),
    const Note('\$\\diamond(P\\land Q)\$\n\$\\Box\\neg Q\$', 108, 28, side: Side.left), const Note('\$P\$, \$Q\$\n\$\\neg Q\$', 270, 28, side: Side.right),
  ]),
  '11.4:t0': Figure('Two steps in a row need a direct shortcut.', 100, graphMarks(const {
    'w': Node(r'$r$', 85, 78, tint: Tint.blue, fill: .14), 'u': Node(r'$s$', 175, 20, tint: Tint.blue, fill: .14), 'v': Node(r'$t$', 265, 78, tint: Tint.blue, fill: .14),
  }, const [Link('w', 'u'), Link('u', 'v'), Link('w', 'v', dashed: true, tint: Tint.orange)])),
  '1.2:generalExample': grid('Only one of the four cases opens the library: staff present and no alarm.', const [['open', 'closed'], ['closed', 'closed']],
    columns: const ['alarm off', 'alarm on'], rows: const ['staff present', 'no staff'], names: 92, row: 36, marked: const {(0, 0)}),
  '1.4:t0': ladder(r'With $\neg$ and $\land$ alone the other connectives can be written.', const [
    (r'$F\lor G$', r'$\neg(\neg F\land\neg G)$'), (r'$F\Rightarrow G$', r'$\neg(F\land\neg G)$'), (r'$F\Leftrightarrow G$', r'$\neg(F\land\neg G)\land\neg(G\land\neg F)$')], box: 100, step: 42, arrows: false),
  '2.1:workedExample': Figure(r'$P\lor Q$ and $P\lor\neg Q$ share exactly the set $P$.', 86, [
    ...pairMarks(58, 28, r'$P\lor Q$', left: true, middle: true, right: true, a: 'P', b: 'Q', scale: .82), ...pairMarks(175, 28, r'$P\lor\neg Q$', left: true, middle: true, rest: true, a: 'P', b: 'Q', scale: .82),
    ...pairMarks(292, 28, r'both: $P$', left: true, middle: true, a: 'P', b: 'Q', scale: .82),
  ]),
  '2.2:generalExample': Figure('The same three numbers in the same order. Other parentheses give another result.', 150, [
    ...treeMarks(const Branch('−', [Branch('−', [Branch('5', [], Tint.blue, .14), Branch('2', [], Tint.blue, .14)]), Branch('1', [], Tint.blue, .14)]), left: 0, right: 165, level: 44),
    ...treeMarks(const Branch('−', [Branch('5', [], Tint.blue, .14), Branch('−', [Branch('2', [], Tint.blue, .14), Branch('1', [], Tint.blue, .14)])]), left: 185, right: 350, level: 44),
    const Note('(5 − 2) − 1 = 2', 82, 138, bold: true), const Note('5 − (2 − 1) = 4', 268, 138, bold: true),
  ]),
  '2.4:workedExample': grid(r'No column has a 1 in all three rows. So the three formulas are never true together.', const [['0', '1', '1', '1'], ['1', '1', '0', '0'], ['1', '0', '1', '0']],
    over: r'values of $P$, $Q$', columns: const ['0, 0', '0, 1', '1, 0', '1, 1'], rows: const [r'$P\lor Q$', r'$\neg P$', r'$\neg Q$'], names: 62, row: 30, marked: const {(0, 1), (0, 2), (0, 3), (1, 0), (1, 1), (2, 0), (2, 2)}),
  '3.1:generalExample': Figure(r'CNF: $\land$ at the top, $\lor$ below it. DNF: the other way round.', 150, [
    ...treeMarks(const Branch(r'$\land$', [Branch(r'$\lor$', [_p, Branch(r'$\neg Q$', [], Tint.blue, .14)]), Branch(r'$R$', [], Tint.blue, .14)]), left: 0, right: 160, level: 46),
    ...treeMarks(const Branch(r'$\lor$', [Branch(r'$\land$', [_p, _q]), Branch(r'$\land$', [_p, Branch(r'$R$', [], Tint.blue, .14)])]), left: 180, right: 350, level: 46),
    const Note('CNF', 80, 142, bold: true), const Note('DNF', 265, 142, bold: true),
  ]),
  '3.3:workedExample': chain('The mark reaches P, but P is forbidden. So the three conditions contradict each other.', const [(r'$O$', 'fact'), (r'$P$', 'must be true'), (r'$\neg P$', 'forbidden')], tints: const [Tint.teal, Tint.teal, Tint.orange]),
  '4.1:workedExample': Figure('What is true above the line makes the sentence below it true.', 104, const [
    Note(r'$H$', 40, 28), Note(r'$H\Rightarrow J$', 106, 28), Stroke([(16, 42), (148, 42)]), Note(r'$J$', 82, 58), Note('modus ponens', 82, 76, side: Side.below, size: 12, bold: true),
    Note(r'$P\lor Q$', 220, 28), Note(r'$\neg Q\lor R$', 300, 28), Stroke([(188, 42), (336, 42)]), Note(r'$P\lor R$', 262, 58), Note('resolution', 262, 76, side: Side.below, size: 12, bold: true),
  ]),
  '4.3:workedExample': Figure('Neighbours must be equal. So only two valuations are left.', 74, [
    for (final (r, value) in const ['0', '1'].indexed) ...[...cellMarks([for (var i = 0; i < 7; i++) value], 48, 2 + r * 36, tint: r == 0 ? Tint.soft : Tint.blue), Note('…', 304, 16 + r * 36)],
  ]),
  '5.2:t0': chain('To show that F is valid, look for a contradiction in its negation.', const [(r'$F$', 'valid?'), (r'$\neg F$', 'negate'), ('CNF', 'clauses'), (r'$\{\}$', 'so F is valid')], tints: const [Tint.blue, Tint.blue, Tint.blue, Tint.teal]),
  '5.3:workedExample': columns(r'Clauses over $n=3$ atoms, by their number of literals: there are at most 42.', [column('none', 1, '1'), column('one', 6, '6'), column('two', 15, '15'), column('three', 20, '20')], height: 150),
  '5.4:workedExample': Figure(r'In the coloured part $P\lor Q$ is true and $P$ is false. So the rule is not sound.', 92, pairMarks(175, 34, r'$Q$ without $P$', right: true, a: 'P', b: 'Q')),
  '6.2:workedExample': Figure(r'Left: $P$ meets $\neg P$, the claim is valid. Right: no conflict, so there is a countermodel.', 140, [
    ..._path(88, const [r'$\neg((P\land Q)\Rightarrow P)$', r'$P$, $Q$', r'$\neg P$'], 'closed', Tint.orange), ..._path(268, const [r'$\neg(P\lor Q)$', r'$\neg P$', r'$\neg Q$'], 'open', Tint.teal),
  ]),
  '8.1:generalExample': Figure(r'Coloured objects have $P$. If one is missing, not all have it. If none has it, all lack it.', 88, [
    for (final (left, with_) in const [(24.0, {0, 1, 3}), (206.0, <int>{})]) for (var i = 0; i < 4; i++)
      Oval(left + i * 34, 18, 12, 12, tint: with_.contains(i) ? Tint.blue : Tint.soft, fill: with_.contains(i) ? .7 : 0),
    const Note(r'$\neg\forall x\,P(x)$', 75, 36, side: Side.below, size: 13), const Note(r'$\exists x\,\neg P(x)$', 75, 58, side: Side.below, size: 13),
    const Note(r'$\neg\exists x\,P(x)$', 257, 36, side: Side.below, size: 13), const Note(r'$\forall x\,\neg P(x)$', 257, 58, side: Side.below, size: 13),
  ]),
  '8.3:workedExample': Figure('One structure makes the sentence true, another one makes it false.', 112, [
    ...world(88, const [('a', 58, 40)], 'true'), ...world(262, const [('a', 262, 74)], 'false'),
  ]),
  '8.4:generalExample': Figure(r'The quantifier only reaches as far as its box. The first $x$ stands outside.', 78, const [
    Box(166, 6, 104, 32, tint: Tint.blue, fill: .14), Note(r'$P(x)$', 106, 22, size: 15), Note(r'$\land$', 147, 22, size: 15), Note(r'$\forall x\,Q(x)$', 218, 22, size: 15),
    Stroke([(106, 54), (106, 38)], arrow: true, tint: Tint.orange), Stroke([(218, 54), (218, 42)], arrow: true, tint: Tint.blue), Note('free', 106, 54, side: Side.below, bold: true), Note('bound', 218, 54, side: Side.below, bold: true),
  ]),
  '9.2:generalExample': Figure(r'Some object is in $P$, but not all are: $b$ is outside.', 84, const [
    Box(90, 2, 170, 78, tint: Tint.soft), Oval(145, 41, 40, 30, tint: Tint.blue, fill: .18), Note(r'$P$', 124, 30), Oval(150, 44, 4, 4, fill: 1, line: false), Note('a', 158, 44, side: Side.right, gap: 0),
    Oval(218, 44, 4, 4, tint: Tint.orange, fill: 1, line: false), Note('b', 226, 44, side: Side.right, gap: 0), Note(r'$U$', 104, 14),
  ]),
  '9.3:workedExample': Figure('The object d gets two opposite answers. So there is no such device.', 106, graphMarks(const {
    'd': Node('d', 40, 52, tint: Tint.blue, fill: .16), 'a': Node('active', 135, 22, look: Look.box, tint: Tint.blue, fill: .12, width: 76), 'b': Node('damaged', 135, 82, look: Look.box, tint: Tint.blue, fill: .12, width: 76),
    'c': Node('can connect', 282, 22, look: Look.box, tint: Tint.orange, fill: .2, width: 110), 'e': Node('cannot connect', 282, 82, look: Look.box, tint: Tint.orange, fill: .2, width: 110),
  }, const [Link('d', 'a'), Link('d', 'b'), Link('a', 'c'), Link('b', 'e'), Link('c', 'e', arrow: false, dashed: true, tint: Tint.orange, label: 'conflict', side: Side.right)])),
  '10.1:workedExample': Figure('Left: the terms never end. Right: a world with one object makes all of them true.', 92, [
    ...graphMarks(const {'a': Node(r'$a$', 24, 40, tint: Tint.blue, fill: .16), 'b': Node(r'$f(a)$', 96, 40, tint: Tint.blue, fill: .16), 'c': Node(r'$f(f(a))$', 184, 40, tint: Tint.blue, fill: .16), 'd': Node('0', 306, 40, tint: Tint.teal, fill: .22)},
      const [Link('a', 'b'), Link('b', 'c'), Link('d', 'd', side: Side.above)]),
    const Note('…', 232, 38), const Note(r'$P$ holds everywhere', 110, 66, side: Side.below, size: 12), const Note(r'$f(0)=0$', 306, 66, side: Side.below, size: 12),
  ]),
  '11.3:workedExample': Figure(r'The $\diamond$ creates world $u$, and the $\Box$ also counts there. In $u$ the two contradict each other.', 96, graphMarks(const {
    'w': Node(r'$w$', 92, 24, tint: Tint.blue, fill: .16, note: r'$\Box(P\land Q)$' '\n' r'$\diamond\neg P$', side: Side.below), 'u': Node(r'$u$', 258, 24, tint: Tint.orange, fill: .25, note: r'$P\land Q$' '\n' r'$\neg P$', side: Side.below),
  }, const [Link('w', 'u')])),
  '1.1:parts': tree(r'The tree of $\neg A\lor(A\land B)$. The two leaves A are the same partial formula.', const Branch(r'$\lor$', [Branch(r'$\neg$', [Branch(r'$A$', [], Tint.blue, .14)]), Branch(r'$\land$', [Branch(r'$A$', [], Tint.blue, .14), Branch(r'$B$', [], Tint.blue, .14)])])),
  '1.1:kinds': grid('Three final columns. The first two formulas are satisfiable, only the first is a tautology.', const [['1', '0', '0'], ['1', '1', '0'], ['1', '1', '0'], ['1', '0', '0']],
    columns: const [r'$A\lor\neg A$', r'$A\oplus B$', r'$A\land\neg A$'], rows: const ['0, 0', '0, 1', '1, 0', '1, 1'], names: 40, row: 27, marked: const {(0, 0), (1, 0), (2, 0), (3, 0), (1, 1), (2, 1)}),
  '1.2:agree': grid('Speaker and sentence always fit together. The other two cases are impossible.', const [['possible', 'impossible'], ['impossible', 'possible']],
    columns: const ['sentence true', 'sentence false'], rows: const ['A is honest', 'A lies'], names: 84, row: 36, marked: const {(0, 0), (1, 1)}),
  '1.3:count': tree('Three leaves and two connectives with two parts. The negation adds no leaf.', const Branch(r'$\lor$', [Branch(r'$\land$', [Branch(r'$A$', [], Tint.blue, .14), Branch(r'$B$', [], Tint.blue, .14)], Tint.orange, .2), Branch(r'$\neg$', [Branch(r'$A$', [], Tint.blue, .14)])], Tint.orange, .2)),
  '1.4:nor': grid('NOR of a formula with itself reverses the value. So it replaces the negation.', const [['0', '1', '1'], ['1', '0', '0']],
    columns: const [r'$F$', r'$F\downarrow F$', r'$\neg F$'], row: 30, marked: const {(0, 1), (0, 2)}),
  '2.1:t1': Figure('Above: the two negations. Below left: blue in both pictures above. Below right: blue in at least one of them.', 188, [
    ...pairMarks(84, 34, r'$\neg F$', right: true, rest: true, a: 'F', b: 'G'), ...pairMarks(266, 34, r'$\neg G$', left: true, rest: true, a: 'F', b: 'G'),
    ...pairMarks(84, 130, r'$\neg F\land\neg G\equiv\neg(F\lor G)$', rest: true, a: 'F', b: 'G'),
    ...pairMarks(266, 130, r'$\neg F\lor\neg G\equiv\neg(F\land G)$', left: true, right: true, rest: true, a: 'F', b: 'G'),
  ]),
  '2.1:absorb': Figure(r'The part $F\land G$ already lies inside $F$. So it adds nothing.', 92, pairMarks(175, 34, r'$F\lor(F\land G)$', left: true, middle: true, a: 'F', b: 'G')),
  '2.2:swap': grid('Only the coloured rows change when the two parts are exchanged. NAND passes the test.', const [['0', '0', '1'], ['0', '1', '1'], ['1', '0', '1'], ['1', '1', '0']],
    columns: const [r'$F$', r'$G$', 'NAND'], row: 27, marked: const {(1, 0), (1, 1), (1, 2), (2, 0), (2, 1), (2, 2)}),
  '2.2:brackets': Figure('Same letters, same order, other brackets. With three zeros the results are different.', 150, [
    ...treeMarks(const Branch(r'$\Rightarrow$', [Branch(r'$\Rightarrow$', [Branch('0', [], Tint.blue, .14), Branch('0', [], Tint.blue, .14)]), Branch('0', [], Tint.blue, .14)]), left: 0, right: 165, level: 46),
    ...treeMarks(const Branch(r'$\Rightarrow$', [Branch('0', [], Tint.blue, .14), Branch(r'$\Rightarrow$', [Branch('0', [], Tint.blue, .14), Branch('0', [], Tint.blue, .14)])]), left: 185, right: 350, level: 46),
    const Note('result 0', 82, 138, bold: true), const Note('result 1', 268, 138, bold: true),
  ]),
  '2.3:rows': grid('Both formulas have a row with 1, but not the same one. So they are never true together.', const [['0', '1', '0'], ['1', '0', '0']],
    columns: const [r'$A$', r'$\neg A$', 'both'], row: 30, marked: const {(0, 1), (1, 0)}),
  '2.4:circle': Figure('Each line names a valuation for its two formulas. No valuation fits all three.', 142, [
    ...graphMarks(const {'a': Node(r'$A$', 90, 24, width: 40, tint: Tint.blue, fill: .14), 'b': Node(r'$B$', 260, 24, width: 40, tint: Tint.blue, fill: .14), 'c': Node(r'$\neg(A\land B)$', 175, 118, look: Look.box, tint: Tint.orange, fill: .2)},
      const [Link('a', 'b', arrow: false), Link('a', 'c', arrow: false), Link('b', 'c', arrow: false)]),
    const Note('1, 1', 175, 28, side: Side.below), const Note('1, 0', 122, 74, side: Side.left), const Note('0, 1', 228, 74, side: Side.right),
  ]),
  '2.4:pattern': grid('Four formulas and one valuation for each group of three. Setting one atom to 0 removes the contradiction.', const [['0', '1', '1'], ['1', '0', '1'], ['1', '1', '0'], ['1', '1', '1']],
    columns: const [r'$A$', r'$B$', r'$C$'], rows: const [r'without $A$', r'without $B$', r'without $C$', 'without the ban'], names: 104, row: 28, marked: const {(0, 0), (1, 1), (2, 2)}),
  '3.1:forms': Figure(r'In a CNF the root is $\land$, in a DNF it is $\lor$. The literals always stand at the bottom.', 150, [
    ...treeMarks(const Branch(r'$\land$', [Branch(r'$\lor$', [Branch(r'$A$', [], Tint.blue, .14), Branch(r'$\neg B$', [], Tint.blue, .14)]), Branch(r'$\lor$', [Branch(r'$B$', [], Tint.blue, .14), Branch(r'$C$', [], Tint.blue, .14)])]), left: 0, right: 165, level: 46),
    ...treeMarks(const Branch(r'$\lor$', [Branch(r'$\land$', [Branch(r'$A$', [], Tint.blue, .14), Branch(r'$\neg B$', [], Tint.blue, .14)]), Branch(r'$\land$', [Branch(r'$B$', [], Tint.blue, .14), Branch(r'$C$', [], Tint.blue, .14)])]), left: 185, right: 350, level: 46),
    const Note('CNF', 82, 142, bold: true), const Note('DNF', 268, 142, bold: true),
  ]),
  '3.2:marking': Figure('A is a fact, so B must be true. C has no mark, so the prohibition is not reached.', 92, graphMarks(const {
    'a': Node('A', 45, 26, tint: Tint.teal, fill: .3, bold: true, note: 'fact', side: Side.below), 'b': Node('B', 145, 26, tint: Tint.teal, fill: .3, bold: true, note: 'marked', side: Side.below),
    'c': Node('C', 235, 74, tint: Tint.soft, bold: true, note: 'not marked', side: Side.left), 'n': Node('0', 315, 26, look: Look.box, tint: Tint.orange, fill: .2, bold: true, note: 'prohibition', side: Side.below),
  }, const [Link('a', 'b'), Link('b', 'n', dashed: true), Link('c', 'n', dashed: true)])),
  '3.3:rules': grid('Only one of the four cases breaks the wish. This case is the prohibition.', const [['broken', 'fine'], ['fine', 'fine']],
    columns: const ['B comes', 'B stays away'], rows: const ['A comes', 'A stays away'], names: 92, row: 34, marked: const {(0, 0)}),
  '3.3:options': tree('Two atoms without a mark give at most four cases. Each one must be tested.', const Branch('C comes?', [
    Branch('yes', [Branch('D yes', [], Tint.blue, .14), Branch('D no', [], Tint.blue, .14)]), Branch('no', [Branch('D yes', [], Tint.blue, .14), Branch('D no', [], Tint.blue, .14)]),
  ]), look: Look.box),
  '3.4:intersect': grid('The intersection keeps only the ones that both models have.', const [['1', '1', '0', '1'], ['1', '0', '0', '1'], ['1', '0', '0', '1']],
    columns: const [r'$A$', r'$B$', r'$C$', r'$D$'], rows: const ['model 1', 'model 2', 'intersection'], names: 84, row: 30, marked: const {(2, 0), (2, 3)}),
  '3.4:growth': plot(r'$2^{n}$ soon grows much faster than $n^{2}$. So a truth table is no fast method.', [
    curve((x) => math.pow(2, x) * 1.0, 0, 8, tint: Tint.orange, label: r'$2^{n}$', side: Side.right), curve((x) => x * x, 0, 9, label: r'$n^{2}$', side: Side.right),
    guide(4, 16, onX: '4', onY: '16'), dot(4, 16),
  ], maxX: 10, maxY: 260, x: 'n', height: 180, left: 36),
  '4.1:inside': Figure('Every valuation that satisfies the premises lies inside the region of G.', 116, const [
    Box(1, 1, 348, 114, tint: Tint.soft), Oval(175, 58, 130, 50, tint: Tint.teal, fill: .1), Oval(150, 58, 78, 30, tint: Tint.blue, fill: .18), Note('all premises true', 150, 58), Note('G true', 266, 58), Note('all valuations', 342, 9, side: Side.left, size: 12),
  ]),
  '4.1:cases': tree('Each valuation belongs to one of the two cases. The conclusion holds in both.', const Branch('value of L?', [
    Branch('L = 1', [Branch('first premise: F', [], Tint.teal, .2)]), Branch('L = 0', [Branch('second premise: F', [], Tint.teal, .2)]),
  ]), look: Look.box),
  '4.2:choose': tree('The root has infinitely many descendants. The child in the middle keeps infinitely many: go on there.', const Branch('infinite', [
    Branch('5 below', [], Tint.soft, .1), Branch('infinite', [Branch('3 below', [], Tint.soft, .1), Branch('infinite', [], Tint.orange, .2)], Tint.orange, .2), Branch('9 below', [], Tint.soft, .1),
  ], Tint.orange, .2), look: Look.box),
  '4.3:chain': Figure(r'The condition $A_{i+1}\Rightarrow A_i$ allows only one change, from 1 to 0. Here it happens after $A_4$.', 62, [
    for (var i = 0; i < 8; i++) ...[...cellMarks([i < 4 ? '1' : '0'], 26 + i * 37, 2, tint: i < 4 ? Tint.blue : Tint.soft), Note('\$A_${i + 1}\$', 42 + i * 37, 34, side: Side.below, size: 12)], const Note('…', 332, 16),
  ]),
  '4.4:copy': Figure('The small tree is found inside the large one. Its orange copy uses three vertices and two edges.', 112, [
    ...graphMarks(const {'a': Node('', 24, 56, look: Look.dot, tint: Tint.orange), 'b': Node('', 56, 56, look: Look.dot, tint: Tint.orange), 'c': Node('', 88, 56, look: Look.dot, tint: Tint.orange)}, const [Link('a', 'b', arrow: false, tint: Tint.orange), Link('b', 'c', arrow: false, tint: Tint.orange)]),
    ...graphMarks(const {
      'm': Node('', 240, 56, look: Look.dot, tint: Tint.orange), 'a': Node('', 200, 56, look: Look.dot, tint: Tint.orange), 'b': Node('', 280, 56, look: Look.dot, tint: Tint.orange),
      'c': Node('', 240, 16, look: Look.dot), 'd': Node('', 312, 26, look: Look.dot), 'e': Node('', 312, 86, look: Look.dot), 'f': Node('', 170, 86, look: Look.dot),
    }, const [Link('a', 'm', arrow: false, tint: Tint.orange, width: 2.6), Link('m', 'b', arrow: false, tint: Tint.orange, width: 2.6), Link('m', 'c', arrow: false), Link('b', 'd', arrow: false), Link('b', 'e', arrow: false), Link('a', 'f', arrow: false)]),
    const Note('S', 56, 72, side: Side.below, bold: true), const Note('T', 240, 84, side: Side.below, bold: true),
  ]),
  '4.4:shift': Figure('The whole path fits into its own part from the second vertex on: each vertex moves one place.', 92, [
    ...graphMarks({for (var r = 0; r < 2; r++) for (var i = 0; i < 6; i++) '$r$i': Node('', 40 + i * 50, 18 + r * 52, look: Look.dot, tint: r == 0 ? Tint.blue : i == 0 ? Tint.soft : Tint.orange)}, [
      for (var r = 0; r < 2; r++) for (var i = 0; i < 5; i++) Link('$r$i', '$r${i + 1}', arrow: false), for (var i = 0; i < 5; i++) Link('0$i', '1${i + 1}', dashed: true, tint: Tint.soft, width: 1.1),
    ]), const Note('…', 306, 16), const Note('…', 306, 68),
  ]),
  '5.1:step': Figure(r'$A$ and $\neg A$ are removed. The rest of both clauses is united.', 100, graphMarks(const {
    'a': Node(r'$\{A,B\}$', 100, 18, look: Look.box, width: 96, tint: Tint.blue, fill: .12), 'b': Node(r'$\{\neg A,C,\neg D\}$', 250, 18, look: Look.box, width: 124, tint: Tint.blue, fill: .12), 'c': Node(r'$\{B,C,\neg D\}$', 175, 82, look: Look.box, width: 116, tint: Tint.orange, fill: .2),
  }, _resolve('a', 'b', 'c'))),
  '5.2:proof': Figure('The proof that B follows from A and the implication. The negated conclusion stands on the right.', 146, graphMarks(const {
    'a': Node(r'$\{A\}$', 62, 18, look: Look.box, width: 76, tint: Tint.blue, fill: .12), 'b': Node(r'$\{\neg A,B\}$', 165, 18, look: Look.box, width: 86, tint: Tint.blue, fill: .12), 'c': Node(r'$\{\neg B\}$', 285, 18, look: Look.box, width: 76, tint: Tint.teal, fill: .2),
    'd': Node(r'$\{B\}$', 114, 74, look: Look.box, width: 76), 'e': Node(r'$\{\}$', 200, 128, look: Look.box, width: 76, tint: Tint.orange, fill: .25),
  }, [..._resolve('a', 'b', 'd'), ..._resolve('d', 'c', 'e')])),
  '5.3:choice': grid('One literal is chosen from each clause. The choices do not contradict each other.', const [[r'$\{C,\neg E\}$', r'$C$', r'$C=1$'], [r'$\{\neg D,E\}$', r'$\neg D$', r'$D=0$'], [r'$\{C,D,E\}$', r'$C$', r'$C=1$']],
    columns: const ['Clause', 'Choice', 'Value'], row: 32, marked: const {(0, 1), (1, 1), (2, 1)}),
  '5.3:sizes': columns('Clauses with 3 atoms by their number of literals: 1 + 6 + 15 = 22.', [column('0', 1, '1'), column('1', 6, '6'), column('2', 15, '15')], height: 150),
  '5.4:lost': grid('The clause {B} does not follow from {B, C}. The coloured valuation would be lost.', const [['1', '1'], ['1', '1'], ['1', '0']],
    columns: const [r'$\{B,C\}$', r'$\{B\}$'], rows: const ['B = 1, C = 0', 'B = 1, C = 1', 'B = 0, C = 1'], names: 96, row: 30, marked: const {(2, 0), (2, 1)}),
  '5.4:subset': Figure('Whatever satisfies the short clause also satisfies the long one. So the long one adds no condition.', 104, const [
    Oval(175, 52, 150, 48, tint: Tint.teal, fill: .12), Oval(130, 52, 72, 30, tint: Tint.blue, fill: .2), Note(r'$\{B\}$ is true', 130, 52), Note(r'$\{B,C\}$ is true', 262, 52),
  ]),
  '6.1:rules': Figure('Left: both parts must hold, so they stand on one path. Right: one part is enough, so the path splits.', 134, [
    ...graphMarks(const {'r': Node(r'$F\land G$', 85, 16, look: Look.plain), 'a': Node(r'$F$', 85, 66, look: Look.plain), 'b': Node(r'$G$', 85, 116, look: Look.plain)}, const [Link('r', 'a', arrow: false), Link('a', 'b', arrow: false)]),
    ...graphMarks(const {'r': Node(r'$F\lor G$', 260, 16, look: Look.plain), 'a': Node(r'$F$', 215, 76, look: Look.plain), 'b': Node(r'$G$', 305, 76, look: Look.plain)}, const [Link('r', 'a', arrow: false), Link('r', 'b', arrow: false)]),
  ]),
  '6.1:example': tree(r'The tableau for $(A\lor B)\land\neg A$. The open path gives $A=0$, $B=1$.', const Branch(r'$(A\lor B)\land\neg A$', [Branch(r'$A\lor B$, $\neg A$', [
    Branch(r'$A$', [], Tint.orange, .25, 'closed'), Branch(r'$B$', [], Tint.teal, .25, 'open')])]), look: Look.box, height: 160),
  '6.2:reading': Figure('A closed tableau for the negation leaves no valuation in which F is false.', 68, graphMarks(const {
    'a': Node(r'$\neg F$', 50, 28, look: Look.box, width: 72, height: 36, tint: Tint.blue, fill: .14, note: 'root', side: Side.below), 'b': Node('all closed', 175, 28, look: Look.box, width: 90, height: 36, tint: Tint.orange, fill: .2, note: 'result', side: Side.below),
    'c': Node('F is a\ntautology', 300, 28, look: Look.box, width: 90, height: 40, tint: Tint.teal, fill: .2),
  }, const [Link('a', 'b'), Link('b', 'c')])),
  '6.2:proof': Figure(r'The tableau for the negation of $A\Rightarrow(A\lor B)$. $A$ and $\neg A$ close the only path.', 148, _path(175, const [r'$\neg(A\Rightarrow(A\lor B))$', r'$A$, $\neg(A\lor B)$', r'$\neg A$, $\neg B$'], 'closed', Tint.orange)),
  '6.3:third': Figure('The same two arrows, but another third arrow. Pay attention to its direction.', 122, [
    ...graphMarks(const {'x': Node('x', 28, 78, width: 28), 'y': Node('y', 82, 22, width: 28), 'z': Node('z', 136, 78, width: 28)}, const [Link('x', 'y'), Link('y', 'z'), Link('x', 'z', dashed: true, tint: Tint.orange)]),
    ...graphMarks(const {'x': Node('x', 214, 78, width: 28), 'y': Node('y', 268, 22, width: 28), 'z': Node('z', 322, 78, width: 28)}, const [Link('x', 'y'), Link('y', 'z'), Link('z', 'x', dashed: true, tint: Tint.orange)]),
    const Note('transitive', 82, 100, side: Side.below, bold: true), const Note('circular', 268, 100, side: Side.below, bold: true),
  ]),
  '6.3:fit': Figure('Left: the arrows meet in b, so the rule may be used. Right: both arrows end in b, so it may not.', 84, [
    ...graphMarks(const {'a': Node('a', 24, 26, width: 28), 'b': Node('b', 82, 26, width: 28, tint: Tint.teal, fill: .2), 'c': Node('c', 140, 26, width: 28)}, const [Link('a', 'b'), Link('b', 'c')]),
    ...graphMarks(const {'a': Node('a', 210, 26, width: 28), 'b': Node('b', 268, 26, width: 28, tint: Tint.orange, fill: .2), 'c': Node('c', 326, 26, width: 28)}, const [Link('a', 'b'), Link('c', 'b')]),
    const Note('fits', 82, 50, side: Side.below, bold: true), const Note('does not fit', 268, 50, side: Side.below, bold: true),
  ]),
  '6.4:bridge': Figure('The 2 is related to both neighbours. But the dashed connection is missing, so the relation is not transitive.', 100, graphMarks(const {
    '1': Node('1', 75, 34, width: 30), '2': Node('2', 175, 34, width: 30, tint: Tint.orange, fill: .2), '3': Node('3', 275, 34, width: 30),
  }, const [Link('1', '2', arrow: false), Link('2', '3', arrow: false), Link('1', '3', arrow: false, dashed: true, bend: 46, tint: Tint.orange, label: 'missing', side: Side.below)])),
  '6.4:partition': Figure('The numbers from 1 to 25 with the same last digit form one class. Each number lies in one box.', 86, [
    for (final (i, text) in const ['1  11  21', '2  12  22', '3  13  23', '…'].indexed) if (3.0 + i * 98 case final x) ...[if (i < 3) Box(x, 8, 92, 40, tint: const [Tint.blue, Tint.orange, Tint.teal][i], fill: .14, radius: 18), Note(text, i < 3 ? x + 46 : 318, 28), if (i < 3) Note('[${i + 1}]', x + 46, 52, side: Side.below, bold: true)],
  ]),
  '7.1:levels': Figure('Terms name objects. A predicate makes a statement from them.', 122, [
    const Box(140, 6, 70, 30, tint: Tint.orange, fill: .2), const Note(r'$R(x,f(a))$', 175, 21), const Note('atomic formula', 222, 21, side: Side.right, size: 12),
    ...graphMarks(const {'x': Node(r'$x$', 120, 66, look: Look.box, width: 44, tint: Tint.blue, fill: .14), 'f': Node(r'$f(a)$', 220, 66, look: Look.box, width: 56, tint: Tint.blue, fill: .14), 'a': Node(r'$a$', 220, 108, look: Look.box, width: 44, tint: Tint.blue, fill: .14)}, const [Link('f', 'a', arrow: false)]),
    const Stroke([(160, 38), (128, 52)]), const Stroke([(192, 38), (212, 52)]), const Note('terms', 262, 88, side: Side.right, size: 12),
  ]),
  '7.1:structure': Figure(r'A structure with three elements: $a$ is 2, the function is $f(x)=4-x$, and $P$ holds for 1 and 3.', 138, [
    const Box(20, 2, 310, 134, tint: Tint.soft),
    ...graphMarks(const {'1': Node('1', 85, 73, width: 32, tint: Tint.blue, fill: .2, note: r'$P$', side: Side.left), '2': Node(r'$a$: 2', 175, 73, width: 46), '3': Node('3', 265, 73, width: 32, tint: Tint.blue, fill: .2, note: r'$P$', side: Side.right)},
      const [Link('1', '3', bend: -46, label: r'$f$'), Link('3', '1', bend: -46), Link('2', '2', side: Side.above)]),
  ]),
  '7.2:arrows': Figure(r'Left: every point has an outgoing arrow. Right: one point has arrows to all, also to itself.', 122, [
    ...graphMarks(const {'a': Node('1', 40, 24, width: 28), 'b': Node('2', 126, 24, width: 28), 'c': Node('3', 83, 80, width: 28)}, const [Link('a', 'b'), Link('b', 'c'), Link('c', 'a')]),
    ...graphMarks(const {'a': Node('1', 260, 24, width: 28, tint: Tint.orange, fill: .2), 'b': Node('2', 215, 80, width: 28), 'c': Node('3', 305, 80, width: 28)}, const [Link('a', 'a', side: Side.right), Link('a', 'b'), Link('a', 'c')]),
    const Note(r'$\forall x\,\exists y\,P(x,y)$', 83, 100, side: Side.below), const Note(r'$\exists x\,\forall y\,P(x,y)$', 260, 100, side: Side.below),
  ]),
  '7.2:limits': Figure('Each number needs a larger one. In the finite universe the last number has none.', 92, [
    ...graphMarks({for (var i = 0; i < 4; i++) '$i': Node('$i', 90 + i * 60, 16, width: 26, tint: Tint.blue, fill: .14)}, [for (var i = 0; i < 3; i++) Link('$i', '${i + 1}')]), const Note('…', 312, 14),
    ...graphMarks({for (var i = 0; i < 3; i++) '$i': Node('$i', 90 + i * 60, 72, width: 26, tint: i == 2 ? Tint.orange : Tint.blue, fill: i == 2 ? .25 : .14)}, [for (var i = 0; i < 2; i++) Link('$i', '${i + 1}')]), const Note('no larger one', 234, 72, side: Side.right, size: 12),
    const Note('infinite', 64, 16, side: Side.left, size: 12), const Note('finite', 64, 72, side: Side.left, size: 12),
  ]),
  '7.3:split': Figure(r'Something has $F$ and something has $G$. But no object has both.', 104, const [
    Box(50, 2, 250, 100, tint: Tint.soft), Oval(120, 52, 52, 34, tint: Tint.blue, fill: .16), Oval(230, 52, 52, 34, tint: Tint.orange, fill: .16), Note(r'$F$', 88, 52), Note(r'$G$', 262, 52),
    Oval(122, 52, 4, 4, fill: 1, line: false), Note('1', 128, 52, side: Side.right), Oval(222, 52, 4, 4, fill: 1, line: false), Note('2', 228, 52, side: Side.right),
  ]),
  '7.4:patterns': grid('With two predicates there are four patterns. No element can have two of them.', const [['yes', 'yes', 'no', 'no'], ['yes', 'no', 'yes', 'no']],
    columns: const ['pattern 1', 'pattern 2', 'pattern 3', 'pattern 4'], rows: const [r'$P$', r'$Q$'], names: 30, row: 32, marked: const {(0, 0), (0, 1), (1, 0), (1, 2)}),
  '7.4:copies': Figure('The copy has the same properties and the same arrows as 1. A formula without = sees no difference.', 104, graphMarks(const {
    'a': Node('1', 100, 24, width: 32, tint: Tint.blue, fill: .2, note: r'$P$', side: Side.left), 'c': Node('copy', 100, 82, width: 48, tint: Tint.orange, fill: .2, note: r'$P$', side: Side.left), 'b': Node('2', 250, 52, width: 32),
  }, const [Link('a', 'b'), Link('c', 'b')])),
  '8.1:pass': Figure('The negation passes one quantifier after the other. Each one is exchanged.', 128, [
    for (final (i, text) in const [r'$\neg\forall x\,\exists y\,R(x,y)$', r'$\exists x\,\neg\exists y\,R(x,y)$', r'$\exists x\,\forall y\,\neg R(x,y)$'].indexed) ...[Box(85, 2 + i * 46, 180, 30, tint: i == 2 ? Tint.teal : Tint.blue, fill: .14), Note(text, 175, 17 + i * 46, size: 14), if (i < 2) Stroke([(175, 33 + i * 46), (175, 46 + i * 46)], arrow: true)],
  ]),
  '8.1:rename': Figure('The two variables x belong to different quantifiers. After renaming, nothing can be confused.', 96, const [
    Box(35, 2, 280, 32, tint: Tint.soft), Note(r'$\forall x\,P(x)\ \lor\ \exists x\,Q(x)$', 175, 18, size: 14), Stroke([(175, 38), (175, 58)], arrow: true), Note('rename', 184, 48, side: Side.right, size: 12), Box(35, 62, 280, 32, tint: Tint.teal, fill: .14), Note(r'$\forall x\,P(x)\ \lor\ \exists y\,Q(y)$', 175, 78, size: 14),
  ]),
  '8.2:way': chain('The way to the clauses. After the Skolem form only satisfiability is kept.', const [('cleaned', 'own\nvariables'), ('prenex', 'quantifiers\nin front'), ('Skolem', r'no $\exists$'), ('CNF', 'clauses')], tints: const [Tint.blue, Tint.blue, Tint.orange, Tint.teal]),
  '8.2:skolem': Figure(r'Each $x$ may have another $y$. The function $f$ gives a name to this choice.', 132,
    mappingMarks(const ['1', '2', '3'], const ['f(1)', 'f(2)', 'f(3)'], const [(0, 0), (1, 1), (2, 2)], left: 65, width: 220, top: 20, height: 110, rx: 34, reach: 20, fromName: r'$x$', toName: r'$y$')),
  '8.3:constant': Figure('One element and always false atoms: no formula without a negation can become true here.', 84, graphMarks(const {
    'a': Node('all atoms\nfalse', 60, 40, look: Look.box, width: 92, height: 46, tint: Tint.orange, fill: .2), 'b': Node(r'$\land,\ \lor,\ \forall,\ \exists$', 175, 40, look: Look.box, width: 92, height: 46), 'c': Node('formula\nfalse', 290, 40, look: Look.box, width: 92, height: 46, tint: Tint.orange, fill: .2),
  }, const [Link('a', 'b'), Link('b', 'c')])),
  '8.3:steps': tree('The induction follows the tree. The value false moves from the leaves up to the root.', const Branch(r'$\exists x$ : 0', [Branch(r'$\lor$ : 0', [Branch(r'$P(x)$ : 0', [], Tint.orange, .2), Branch(r'$Q(x)$ : 0', [], Tint.orange, .2)])]), look: Look.box),
  '8.4:scope': Figure(r'The quantifier reaches only its box. The last $x$ stands outside and is free.', 78, const [
    Box(66, 6, 104, 32, tint: Tint.blue, fill: .14), Note(r'$\forall x\,P(x)$', 118, 22, size: 15), Note(r'$\land$', 192, 22, size: 15), Note(r'$Q(x)$', 240, 22, size: 15),
    Stroke([(118, 54), (118, 42)], arrow: true, tint: Tint.blue), Stroke([(240, 54), (240, 38)], arrow: true, tint: Tint.orange), Note('bound', 118, 54, side: Side.below, bold: true), Note('free', 240, 54, side: Side.below, bold: true),
  ]),
  '8.4:sides': grid('A quantifier on the left of the arrow changes on its way to the front. On the right it stays.', const [[r'$\exists$', r'$\forall$'], [r'$\forall$', r'$\exists$']],
    columns: const ['from the left', 'from the right'], rows: const [r'$\forall$ becomes', r'$\exists$ becomes'], names: 78, row: 34, size: 15, marked: const {(0, 0), (1, 0)}),
  '9.1:unify': grid('Compare the arguments place by place. Each difference gives one replacement.', const [[r'$x$', r'$f(y)$'], [r'$a$', r'$z$'], [r'$[x/a]$', r'$[z/f(y)]$']],
    columns: const ['argument 1', 'argument 2'], rows: const [r'$P(x,f(y))$', r'$P(a,z)$', 'unifier'], names: 80, row: 32, marked: const {(2, 0), (2, 1)}),
  '9.1:step': Figure('The substitution makes both atoms equal. Then they cancel as in propositional logic.', 100, graphMarks(const {
    'a': Node(r'$\{\neg P(x),Q(x)\}$', 95, 18, look: Look.box, width: 134, tint: Tint.blue, fill: .12), 'b': Node(r'$\{P(a)\}$', 260, 18, look: Look.box, width: 90, tint: Tint.blue, fill: .12), 'c': Node(r'$\{Q(a)\}$', 175, 82, look: Look.box, width: 90, tint: Tint.orange, fill: .2, note: r'$[x/a]$', side: Side.right),
  }, _resolve('a', 'b', 'c'))),
  '9.2:way': chain('From the valid formula to the contradiction. Start with the negation.', const [(r'$\neg F$', 'negate'), ('clauses', 'normal form'), (r'$\{\}$', 'resolution'), ('F valid', 'result')], tints: const [Tint.blue, Tint.blue, Tint.orange, Tint.teal]),
  '9.2:choice': Figure(r'If $\exists y$ stands in front, a constant is enough. Behind $\forall x$ a function is needed.', 88, graphMarks(const {
    'a': Node(r'$\exists y\,\forall x$', 90, 20, look: Look.box, width: 88, tint: Tint.blue, fill: .14, size: 14), 'b': Node(r'$y$ becomes $a$', 250, 20, look: Look.box, width: 112, tint: Tint.teal, fill: .16), 'c': Node(r'$\forall x\,\exists y$', 90, 68, look: Look.box, width: 88, tint: Tint.blue, fill: .14, size: 14), 'd': Node(r'$y$ becomes $f(x)$', 250, 68, look: Look.box, width: 112, tint: Tint.orange, fill: .16),
  }, const [Link('a', 'b'), Link('c', 'd')])),
  '9.3:self': Figure('The barber shaves all who do not shave themselves. The dashed loop can neither exist nor be missing.', 112, graphMarks(const {
    'b': Node('barber', 110, 54, width: 66, tint: Tint.orange, fill: .2), 'x': Node('Ali', 260, 22, width: 40), 'y': Node('Bo', 260, 88, width: 40, note: 'shaves\nBo', side: Side.left),
  }, const [Link('b', 'b', side: Side.left, dashed: true, tint: Tint.orange, label: '?'), Link('b', 'x', label: 'shaves'), Link('y', 'y', side: Side.right)])),
  '9.3:both': Figure(r'If $x$ and $y$ are both replaced by $a$, the two rules speak about the same pair.', 96, graphMarks(const {
    'p': Node(r'first rule: $S(x,y)$', 85, 18, look: Look.box, width: 150, tint: Tint.blue, fill: .12), 'q': Node(r'second rule: $\neg S(x,y)$', 265, 18, look: Look.box, width: 164, tint: Tint.blue, fill: .12),
    'r': Node(r'$S(a,a)$', 85, 78, look: Look.box, width: 90, tint: Tint.orange, fill: .2), 's': Node(r'$\neg S(a,a)$', 265, 78, look: Look.box, width: 90, tint: Tint.orange, fill: .2),
  }, const [Link('p', 'r'), Link('q', 's'), Link('r', 's', arrow: false, dashed: true, tint: Tint.orange, label: 'conflict')])),
  '9.4:replace': Figure('Both names stand for the same object. So one may replace the other.', 100, graphMarks(const {
    'a': Node(r'$\{a=b\}$', 100, 18, look: Look.box, width: 96, tint: Tint.blue, fill: .12), 'b': Node(r'$\{P(a),Q(c)\}$', 250, 18, look: Look.box, width: 124, tint: Tint.blue, fill: .12), 'c': Node(r'$\{P(b),Q(c)\}$', 175, 82, look: Look.box, width: 124, tint: Tint.orange, fill: .2),
  }, _resolve('a', 'b', 'c'))),
  '9.4:herbrand': grid('Constants alone give a finite set. A function symbol makes it infinite.', const [[r'$a,\ b$'], [r'$a,\ f(a),\ f(f(a)),\ \ldots$']], rows: const [r'$a$, $b$', r'$a$, $f$'], columns: const ['Herbrand universe'], names: 60, row: 34, marked: const {(1, 0)}),
  '10.1:endless': Figure('Each resolvent has one more f. None of them is empty, and they never end.', 82, graphMarks(const {
    'a': Node(r'$P(x)\Rightarrow P(f(x))$', 175, 12, look: Look.plain), 'b': Node(r'$P(x)\Rightarrow P(f(f(x)))$', 175, 40, look: Look.plain), 'c': Node(r'$P(x)\Rightarrow P(f(f(f(x))))$', 175, 68, look: Look.plain),
  }, const [Link('a', 'b'), Link('b', 'c')])),
  '10.1:one': Figure('A universe with one element. The function can only lead back to it.', 82, graphMarks(const {
    'o': Node('1', 175, 48, width: 36, tint: Tint.blue, fill: .16, note: 'only element', side: Side.below),
  }, const [Link('o', 'o', side: Side.right, label: r'$f$')])),
  '10.2:operators': Figure(r'From $s$ three worlds can be reached. In all of them $F$ holds, in one of them $G$ too.', 134, [
    ...graphMarks(const {'s': Node(r'$s$', 80, 66, width: 36, tint: Tint.blue, fill: .16), 'a': Node('', 190, 18, look: Look.dot), 'b': Node('', 190, 66, look: Look.dot), 'c': Node('', 190, 114, look: Look.dot)}, const [Link('s', 'a'), Link('s', 'b'), Link('s', 'c')]),
    const Note(r'$F$', 200, 18, side: Side.right), const Note(r'$F$, $G$', 200, 66, side: Side.right), const Note(r'$F$', 200, 114, side: Side.right), const Note(r'$\Box F$, $\diamond G$', 56, 66, side: Side.left),
  ]),
  '10.2:time': Figure('From today only later days can be reached. Today itself does not belong to them.', 84, graphMarks(const {
    '0': Node('today', 40, 58, look: Look.box, width: 58, tint: Tint.orange, fill: .2), '1': Node('day 1', 135, 58, look: Look.box, width: 56, tint: Tint.blue, fill: .14), '2': Node('day 2', 225, 58, look: Look.box, width: 56, tint: Tint.blue, fill: .14), '3': Node('…', 315, 58, look: Look.box, width: 40, tint: Tint.blue, fill: .14),
  }, const [Link('0', '1'), Link('0', '2', bend: -22), Link('0', '3', bend: -34)])),
  '10.3:last': Figure(r'World 4 has no arrow to another world. So $\Box F$ is true there and $\diamond F$ is false.', 96, graphMarks({
    for (var i = 1; i <= 4; i++) '$i': Node('$i', 40.0 + (i - 1) * 90, 62, width: 32, tint: i == 4 ? Tint.orange : Tint.blue, fill: i == 4 ? .25 : .14),
  }, const [Link('1', '2'), Link('2', '3'), Link('3', '4'), Link('1', '3', bend: -20), Link('2', '4', bend: -20), Link('1', '4', bend: -38)])),
  '10.3:table': Figure(r'For $\diamond A$ in world 2 only the values of $A$ further to the right count. One 1 is enough.', 82, [
    for (var i = 1; i <= 4; i++) Note('$i', 116.0 + (i - 1) * 50, 10, bold: true),
    const Note(r'$A$', 84, 36, side: Side.left), ...[for (var i = 0; i < 4; i++) ...cellMarks([const ['1', '0', '1', '0'][i]], 100 + i * 50, 22, tint: i > 1 ? Tint.blue : Tint.soft)],
    const Note(r'$\diamond A$', 84, 68, side: Side.left), ...cellMarks(const ['1'], 150, 54, marked: const {0}),
  ]),
  '10.4:kinds': Figure('Three small frames for counterexamples: no arrow, one arrow without a loop, and two steps.', 84, [
    ...graphMarks(const {'a': Node(r'$s$', 36, 26, width: 30, tint: Tint.blue, fill: .14), 'b': Node(r'$s$', 98, 26, width: 30, tint: Tint.blue, fill: .14), 'c': Node(r'$t$', 158, 26, width: 30), 'd': Node(r'$s$', 218, 26, width: 30, tint: Tint.blue, fill: .14), 'e': Node(r'$t$', 274, 26, width: 30), 'f': Node(r'$u$', 330, 26, width: 30)}, const [Link('b', 'c'), Link('d', 'e'), Link('e', 'f')]),
    const Note('no arrow', 36, 50, side: Side.below, size: 12), const Note('no loop', 128, 50, side: Side.below, size: 12), const Note('two steps', 274, 50, side: Side.below, size: 12),
  ]),
  '10.4:both': Figure(r'The box puts $F$ into every successor. So the successor with $G$ has both.', 104, [
    ...graphMarks(const {'s': Node(r'$s$', 110, 52, width: 34, tint: Tint.blue, fill: .16), 'a': Node('', 220, 20, look: Look.dot), 'b': Node('', 220, 84, look: Look.dot, tint: Tint.orange)}, const [Link('s', 'a'), Link('s', 'b')]),
    const Note(r'$\Box F$, $\diamond G$', 86, 52, side: Side.left), const Note(r'$F$', 230, 20, side: Side.right), const Note(r'$F\land G$', 230, 84, side: Side.right, tint: Tint.orange),
  ]),
  '11.1:nested': Figure(r'In $\Box(A\land\diamond B)$ the diamond stands inside the box. So the rank is 2.', 96, const [
    Box(50, 4, 250, 88, tint: Tint.blue, fill: .1), Note(r'$\Box$', 72, 48, size: 18), Note(r'$A\ \land$', 122, 48, size: 15), Box(158, 20, 126, 56, tint: Tint.orange, fill: .16), Note(r'$\diamond$', 184, 48, size: 18), Note(r'$B$', 232, 48, size: 15),
  ]),
  '11.1:steps': Figure('A formula of rank 2 sees worlds up to two arrows away. The third one has no influence.', 74, graphMarks(const {
    'a': Node(r'$s$', 40, 24, width: 32, tint: Tint.blue, fill: .2, note: '0 steps', side: Side.below), 'b': Node('', 130, 24, width: 32, tint: Tint.blue, fill: .14, note: '1 step', side: Side.below), 'c': Node('', 220, 24, width: 32, tint: Tint.blue, fill: .14, note: '2 steps', side: Side.below), 'd': Node('', 310, 24, width: 32, tint: Tint.soft, note: 'not seen', side: Side.below),
  }, const [Link('a', 'b'), Link('b', 'c'), Link('c', 'd', dashed: true)])),
  '11.2:rules': Figure('Left: each diamond creates its own world. Right: the box writes its formula into every existing successor.', 130, [
    ...graphMarks(const {'s': Node(r'$s$', 40, 54, width: 30, tint: Tint.blue, fill: .16), 'a': Node(r'$t$', 112, 22, width: 30, tint: Tint.orange, fill: .2), 'b': Node(r'$u$', 112, 86, width: 30, tint: Tint.orange, fill: .2)}, const [Link('s', 'a', dashed: true, tint: Tint.orange), Link('s', 'b', dashed: true, tint: Tint.orange)]),
    const Note(r'$F$', 132, 22, side: Side.right), const Note(r'$G$', 132, 86, side: Side.right), const Note(r'$s:\diamond F,\ \diamond G$', 80, 106, side: Side.below),
    ...graphMarks(const {'s': Node(r'$s$', 226, 54, width: 30, tint: Tint.blue, fill: .16), 'a': Node(r'$t$', 298, 22, width: 30), 'b': Node(r'$u$', 298, 86, width: 30)}, const [Link('s', 'a'), Link('s', 'b')]),
    const Note(r'$H$', 318, 22, side: Side.right, tint: Tint.orange), const Note(r'$H$', 318, 86, side: Side.right, tint: Tint.orange), const Note(r'$s:\Box H$', 266, 106, side: Side.below),
  ]),
  '11.2:close': Figure(r'Left: $A$ and $\neg A$ in different worlds are allowed. Right: in the same world they close the path.', 84, [
    ...graphMarks(const {'s': Node(r'$s$', 40, 24, width: 30, note: r'$A$', side: Side.below), 't': Node(r'$t$', 120, 24, width: 30, note: r'$\neg A$', side: Side.below)}, const [Link('s', 't')]),
    ...graphMarks(const {'s': Node(r'$s$', 230, 24, width: 30), 't': Node(r'$t$', 310, 24, width: 30, tint: Tint.orange, fill: .25, note: r'$A$, $\neg A$', side: Side.below)}, const [Link('s', 't')]),
    const Note('open', 80, 62, side: Side.below, bold: true), const Note('closed', 270, 62, side: Side.below, bold: true),
  ]),
  '11.3:plan': chain('The same plan as in propositional logic. Only the worlds are new.', const [(r'$s:\neg F$', 'start'), ('new worlds', 'diamonds'), ('entries', 'boxes'), ('all closed', 'tautology')], tints: const [Tint.blue, Tint.orange, Tint.blue, Tint.teal], size: 12),
  '11.3:flow': Figure(r'The negated conclusion creates $t$. The premise is then applied to $t$, and there they meet.', 92, [
    ...graphMarks(const {'s': Node(r'$s$', 120, 40, width: 34, tint: Tint.blue, fill: .16), 't': Node(r'$t$', 240, 40, width: 34, tint: Tint.orange, fill: .22)}, const [Link('s', 't', label: 'new')]),
    const Note(r'$\diamond\neg H$', 96, 28, side: Side.left), const Note(r'$\Box F$', 96, 54, side: Side.left), const Note(r'$\neg H$', 264, 28, side: Side.right), const Note(r'$F$', 264, 54, side: Side.right),
  ]),
  '11.4:gap': Figure(r'$F$ holds only in $u$. The box in $s$ reaches only $t$, so there is no contradiction.', 82, [
    ...graphMarks(const {'s': Node(r'$s$', 70, 26, width: 32, tint: Tint.blue, fill: .16, note: r'$\Box\neg F$', side: Side.below), 't': Node(r'$t$', 175, 26, width: 32, note: r'$\neg F$', side: Side.below), 'u': Node(r'$u$', 280, 26, width: 32, note: r'$F$', side: Side.below)}, const [Link('s', 't'), Link('t', 'u')]),
  ]),
  '11.4:closed': Figure(r'With the additional arrow the box also reaches $u$. Now $F$ and $\neg F$ meet there.', 100, [
    ...graphMarks(const {'s': Node(r'$s$', 70, 50, width: 32, tint: Tint.blue, fill: .16, note: r'$\Box\neg F$', side: Side.below), 't': Node(r'$t$', 175, 50, width: 32, note: r'$\neg F$', side: Side.below), 'u': Node(r'$u$', 280, 50, width: 32, tint: Tint.orange, fill: .25, note: r'$F$, $\neg F$', side: Side.below)}, const [Link('s', 't'), Link('t', 'u'), Link('s', 'u', bend: -38, dashed: true, tint: Tint.orange)]),
  ]),
};

List<Mark> _binary(double x, double y, double spread, int depth, bool path) => [
  if (depth < 4) for (final side in const [-1, 1]) ...[
    Stroke([(x, y), (x + side * spread, y + 40)], tint: path && side == 1 ? Tint.orange : Tint.soft, width: path && side == 1 ? 2.4 : 1.2),
    ..._binary(x + side * spread, y + 40, spread / 2, depth + (depth == 2 ? 2 : 1), path && side == 1),
  ],
  Oval(x, y, math.max(5.5 - depth, 2.5), math.max(5.5 - depth, 2.5), tint: path ? Tint.orange : Tint.blue, fill: 1, line: false),
];

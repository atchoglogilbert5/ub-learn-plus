import 'dart:math' as math;
import '../figure.dart';
import '../figure_kinds.dart';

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
  '1.1:t1': chain(r'Formula.', [(r'True implies false', ''), (r'False', '')], size: 11),
  '1.1:t2': chain(r'Subformula.', [(r'A and not B', ''), (r'not B', ''), (r'B', '')], size: 11),
  '1.1:t4': chain(r'Truth table.', [(r'1 atom', ''), (r'2 rows', ''), (r'2 atoms: 4', '')], size: 11),
  '1.1:t5': chain(r'Tautology.', [(r'1,1,1,1', ''), (r'Always true', '')], size: 11),
  '1.1:t6': chain(r'Satisfiability.', [(r'0,1,0,0', ''), (r'Witness row 2', '')], size: 11),
  '1.2:t0': chain(r'Truth-teller constraint.', [(r'Speaker true', ''), (r'Claim true', '')], size: 11),
  '1.2:t1': chain(r'Biconditional.', [(r'False, false', ''), (r'Agreement', '')], size: 11),
  '1.3:t1': chain(r'Contradiction.', [(r'A versus not A', ''), (r'Never equal', '')], size: 11),
  '1.3:t2': chain(r'Formula size.', [(r'One binary node', ''), (r'Two leaves', '')], size: 11),
  '2.1:t0': chain(r'Absorption.', [(r'A and (A or B)', ''), (r'A', '')], size: 11),
  '2.1:t1': chain(r"De Morgan's laws.", [(r'Not both', ''), (r'At least one false', '')], size: 11),
  '2.2:t0': chain(r'Commutativity.', [(r'A then B', ''), (r'Swap', ''), (r'Compare', '')], size: 11),
  '2.2:t1': chain(r'Associativity.', [(r'(AB)C', ''), (r'A(BC)', '')], size: 11),
  '2.3:t1': chain(r'Countervaluation.', [(r'Premises 1', ''), (r'Conclusion 0', ''), (r'Refuted', '')], size: 11),
  '2.4:t0': chain(r'Joint satisfiability.', [(r'Each pair passes', ''), (r'Check all three', '')], size: 11),
  '3.1:t1': chain(r'Clause.', [(r'A or B', ''), (r'One true', ''), (r'Clause true', '')], size: 11),
  '3.1:t2': chain(r'Conjunctive normal form.', [(r'OR groups', ''), (r'Join by AND', '')], size: 11),
  '3.1:t3': chain(r'Disjunctive normal form.', [(r'AND groups', ''), (r'Join by OR', '')], size: 11),
  '3.2:t0': chain(r'Horn clause.', [(r'Not A or B', ''), (r'A implies B', '')], size: 11),
  '3.2:t3': chain(r'Marking algorithm.', [(r'Mark facts', ''), (r'Fire rules', ''), (r'Check goals', '')], size: 11),
  '3.3:t0': chain(r'Rule system.', [(r'If A and B', ''), (r'Then C', '')], size: 11),
  '3.4:t0': chain(r'Uniform assignment.', [(r'One positive each', ''), (r'All true works', '')], size: 11),
  '3.4:t1': chain(r'Horn model intersection.', [(r'Two models', ''), (r'Shared truths', ''), (r'Test result', '')], size: 11),
  '4.1:t0': chain(r'Sound inference.', [(r'True premises', ''), (r'True result', '')], size: 11),
  '4.2:t1': chain(r'Finite branching.', [(r'Finite children', ''), (r'More levels', ''), (r'Infinite tree', '')], size: 11),
  '4.3:t0': chain(r'Infinite chain of implications.', [(r'First true', ''), (r'Next true', ''), (r'All later true', '')], size: 11),
  '4.4:t0': chain(r'Tree.', [(r'10 vertices', ''), (r'9 edges', '')], size: 11),
  '5.1:t1': chain(r'Resolvent.', [(r'A or P', ''), (r'Not P or B', ''), (r'A or B', '')], size: 11),
  '5.3:t0': chain(r'Clause coverage.', [(r'Choose A true', ''), (r'B false', ''), (r'Check clauses', '')], size: 11),
  '5.4:t0': chain(r'Soundness of a rule variant.', [(r'Parents true', ''), (r'Child false', ''), (r'Unsound', '')], size: 11),
  '6.1:t1': chain(r'Branching rule.', [(r'A or B', ''), (r'Branch A or B', '')], size: 11),
  '6.1:t2': chain(r'Closed branch.', [(r'A and not A', ''), (r'Closed', '')], size: 11),
  '6.2:t0': chain(r'Tableau refutation.', [(r'Negate goal', ''), (r'Expand', ''), (r'All closed?', '')], size: 11),
  '6.3:t1': chain(r'Reflexivity.', [(r'a', ''), (r'a', '')], size: 11),
  '6.3:t2': chain(r'Symmetry.', [(r'a to b', ''), (r'b to a', '')], size: 11),
  '6.3:t3': chain(r'Transitivity.', [(r'a to b to c', ''), (r'a to c', '')], size: 11),
  '6.3:t4': chain(r'Circularity.', [(r'a to b to c', ''), (r'c to a', '')], size: 11),
  '6.4:t0': chain(r'Equivalence class.', [(r'Even integers', ''), (r'Class of zero', '')], size: 11),
  '7.1:t0': chain(r'Term.', [(r'x', ''), (r'f(x)', ''), (r'f(f(x))', '')], size: 11),
  '7.1:t2': chain(r'Interpretation.', [(r'Term', ''), (r'Object', ''), (r'Predicate test', '')], size: 11),
  '7.2:t0': chain(r'Universal quantifier.', [(r'Every input', ''), (r'Test all', '')], size: 11),
  '7.2:t2': chain(r'Model.', [(r'Structure', ''), (r'Sentence true', ''), (r'Model', '')], size: 11),
  '7.4:t0': chain(r'Domain size.', [(r'4 objects', ''), (r'6 pairs', '')], size: 11),
  '7.4:t2': chain(r'Distinction without equality.', [(r'P true', ''), (r'P false', ''), (r'Different objects', '')], size: 11),
  '8.1:t0': chain(r'Quantifier duality.', [(r'Not every', ''), (r'Some fail', '')], size: 11),
  '8.2:t1': chain(r'Skolem constant.', [(r'No dependency', ''), (r'New constant', '')], size: 11),
  '8.2:t2': chain(r'Skolem function.', [(r'For every x', ''), (r'Witness f(x)', '')], size: 11),
  '8.3:t0': chain(r'Positive formula.', [(r'All atoms false', ''), (r'All parts false', '')], size: 11),
  '8.4:t0': chain(r'Bound-variable renaming.', [(r'Two binders x', ''), (r'Rename one y', '')], size: 11),
  '9.1:t1': chain(r'Unification.', [(r'P(x) and P(a)', ''), (r'x becomes a', '')], size: 11),
  '9.2:t0': chain(r'Countermodel.', [(r'Claim false', ''), (r'Countermodel', '')], size: 11),
  '9.3:t0': chain(r'Self-reference.', [(r'R(x,y)', ''), (r'Set y to x', ''), (r'R(x,x)', '')], size: 11),
  '9.4:t0': chain(r'Identity.', [(r'Two names', ''), (r'One object', '')], size: 11),
  '9.4:t1': chain(r'Herbrand universe.', [(r'a', ''), (r'f(a)', ''), (r'f(f(a))', '')], size: 11),
  '10.2:t1': chain(r'Necessity.', [(r'All successors', ''), (r'All true', ''), (r'Box true', '')], size: 11),
  '10.2:t2': chain(r'Possibility.', [(r'One successor true', ''), (r'Diamond true', '')], size: 11),
  '10.3:t0': chain(r'World evaluation.', [(r'No successors', ''), (r'Box true', '')], size: 11),
  '10.4:t1': chain(r'Reflexive frame.', [(r'w sees w', ''), (r'Box P implies P', '')], size: 11),
  '10.4:t2': chain(r'Symmetric frame.', [(r'w sees v', ''), (r'v sees w', '')], size: 11),
  '11.1:t0': chain(r'Modal rank.', [(r'Atom 0', ''), (r'Diamond 1', ''), (r'Box outside 2', '')], size: 11),
  '11.2:t1': chain(r'Diamond rule.', [(r'w: diamond P', ''), (r'New v: P', '')], size: 11),
  '11.2:t2': chain(r'Box rule.', [(r'w: box P', ''), (r'All children: P', '')], size: 11),

  '1.1:generalExample': tree('Each node is the root of one subformula: four nodes, four subformulas.',
    const Branch(r'$\land$', [_p, Branch(r'$\neg$', [_q])])),
  '1.3:t0': Figure(r'$P\oplus Q$ is true where exactly one of the two holds, so not in the middle.', 92, const [
    Overlap([Oval(143, 46, 62, 42)], outside: [Oval(207, 46, 62, 42)]), Overlap([Oval(207, 46, 62, 42)], outside: [Oval(143, 46, 62, 42)]), Oval(143, 46, 62, 42), Oval(207, 46, 62, 42),
    Note(r'only $P$', 113, 46), Note('both', 175, 46), Note(r'only $Q$', 237, 46),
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
    'w': Node('w', 85, 78, tint: Tint.blue, fill: .14), 'u': Node('u', 175, 20, tint: Tint.blue, fill: .14), 'v': Node('v', 265, 78, tint: Tint.blue, fill: .14),
  }, const [Link('w', 'u'), Link('u', 'v'), Link('w', 'v', dashed: true, tint: Tint.orange)])),
  '1.2:generalExample': grid('Only one of the four cases opens the library: staff present and no alarm.', const [['open', 'closed'], ['closed', 'closed']],
    columns: const ['alarm off', 'alarm on'], rows: const ['staff present', 'no staff'], names: 92, row: 36, marked: const {(0, 0)}),
  '1.4:t0': ladder(r'With $\neg$ and $\land$ alone the other connectives can be written.', const [
    (r'$P\lor Q$', r'$\neg(\neg P\land\neg Q)$'), (r'$P\Rightarrow Q$', r'$\neg(P\land\neg Q)$'), (r'$P\Leftrightarrow Q$', r'$\neg(P\land\neg Q)\land\neg(Q\land\neg P)$')], box: 100, step: 42, arrows: false),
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
  '3.4:workedExample': chain('One term without a conflict is enough for a DNF.', const [(r'$A\land\neg B$', 'no conflict'), (r'$B\land\neg B$', 'conflict'), (r'$C\land\neg C$', 'conflict')], arrows: false, tints: const [Tint.teal, Tint.orange, Tint.orange]),
  '4.1:workedExample': Figure('What is true above the line makes the sentence below it true.', 104, const [
    Note(r'$H$', 40, 28), Note(r'$H\Rightarrow J$', 106, 28), Stroke([(16, 42), (148, 42)]), Note(r'$J$', 82, 58), Note('modus ponens', 82, 76, side: Side.below, size: 12, bold: true),
    Note(r'$P\lor Q$', 220, 28), Note(r'$\neg Q\lor R$', 300, 28), Stroke([(188, 42), (336, 42)]), Note(r'$P\lor R$', 262, 58), Note('resolution', 262, 76, side: Side.below, size: 12, bold: true),
  ]),
  '4.3:workedExample': Figure('Neighbours must be equal. So only two valuations are left.', 74, [
    for (final (r, value) in const ['0', '1'].indexed) ...[...cellMarks([for (var i = 0; i < 7; i++) value], 48, 2 + r * 36, tint: r == 0 ? Tint.soft : Tint.blue), Note('…', 304, 16 + r * 36)],
  ]),
  '5.2:t0': chain('To show that H is valid, look for a contradiction in its negation.', const [(r'$H$', 'valid?'), (r'$\neg H$', 'negate'), ('CNF', 'clauses'), (r'$\{\}$', 'so H is valid')], tints: const [Tint.blue, Tint.blue, Tint.blue, Tint.teal]),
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
};

List<Mark> _binary(double x, double y, double spread, int depth, bool path) => [
  if (depth < 4) for (final side in const [-1, 1]) ...[
    Stroke([(x, y), (x + side * spread, y + 40)], tint: path && side == 1 ? Tint.orange : Tint.soft, width: path && side == 1 ? 2.4 : 1.2),
    ..._binary(x + side * spread, y + 40, spread / 2, depth + (depth == 2 ? 2 : 1), path && side == 1),
  ],
  Oval(x, y, math.max(5.5 - depth, 2.5), math.max(5.5 - depth, 2.5), tint: path ? Tint.orange : Tint.blue, fill: 1, line: false),
];

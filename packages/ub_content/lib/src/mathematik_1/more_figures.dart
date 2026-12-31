import 'dart:math' as math;
import '../figure.dart';
import '../figure_kinds.dart';
import '../formal_logic/more_figures.dart' show sentenceToFormula;

List<Mark> _set(double x, double y, double rx, double ry, String name, double nx, double ny, {Tint tint = Tint.blue, double fill = .12}) =>
  [Oval(x, y, rx, ry, tint: tint, fill: fill), Note(name, nx, ny, bold: true)];

/// A point with its name next to it.
List<Mark> _point(double x, double y, String name, {Side side = Side.right, Tint tint = Tint.text}) =>
  [Oval(x, y, 4, 4, tint: tint, fill: 1, line: false), Note(name, x, y, side: side, size: 12)];

/// Further drawings of Mathematics I, in the order of the lessons.
final Map<String, Figure> moreMathsFigures = {
  '1.1:double': logicTable('Two negations lead back to the start: the first and the last column are equal.',
    const ['A', r'$\neg A$', r'$\neg(\neg A)$'], const ['0 1 0', '1 0 1'], tints: tintColumns(2, const {0: Tint.blue, 2: Tint.blue})),
  '1.1:promise': grid('The promise “If it rains, I bring an umbrella” is broken in one case only.', const [
    ['kept', 'broken'], ['kept', 'kept'],
  ], columns: const ['umbrella', 'no umbrella'], rows: const ['rain', 'no rain'], marked: const {(0, 1)}, row: 34),
  '1.1:doubling': tree('Each letter splits every branch in two. Two letters give 4 rows, three letters would give 8.', const Branch('start', [
    Branch('A = 0', [Branch('B = 0', [], Tint.blue, .12, 'row 1'), Branch('B = 1', [], Tint.blue, .12, 'row 2')]),
    Branch('A = 1', [Branch('B = 0', [], Tint.blue, .12, 'row 3'), Branch('B = 1', [], Tint.blue, .12, 'row 4')]),
  ]), height: 160, look: Look.box),
  '1.1:rows': logicTable('The ones stand in blocks of 4, then 2, then 1. So no row is missing and none comes twice.',
    const ['A', 'B', 'C', r'$B\land C$', r'$A\Rightarrow(B\land C)$'],
    const ['0 0 0 0 1', '0 0 1 0 1', '0 1 0 0 1', '0 1 1 1 1', '1 0 0 0 0', '1 0 1 0 0', '1 1 0 0 0', '1 1 1 1 1'],
    tints: const {
      (4, 0): Tint.blue, (5, 0): Tint.blue, (6, 0): Tint.blue, (7, 0): Tint.blue, (2, 1): Tint.orange, (3, 1): Tint.orange, (6, 1): Tint.orange, (7, 1): Tint.orange,
      (1, 2): Tint.teal, (3, 2): Tint.teal, (5, 2): Tint.teal, (7, 2): Tint.teal,
    }, under: const [(0, 0, 'blocks\nof 4', Tint.blue), (1, 1, 'blocks\nof 2', Tint.orange), (2, 2, 'blocks\nof 1', Tint.teal), (3, 3, 'inner\nfirst', Tint.soft), (4, 4, 'then the\narrow', Tint.soft)],
    weights: const [1, 1, 1, 1.2, 1.9]),
  '1.1:same': logicTable(r'The two blue columns agree in every row. $B\Rightarrow A$ differs in the two orange cells.',
    const ['A', 'B', r'$A\Rightarrow B$', r'$\neg A\lor B$', r'$B\Rightarrow A$'], const ['0 0 1 1 1', '0 1 1 1 0', '1 0 0 0 1', '1 1 1 1 1'],
    tints: {...tintColumns(4, const {2: Tint.blue, 3: Tint.blue}), (1, 4): Tint.orange, (2, 4): Tint.orange},
    under: const [(2, 3, 'equivalent', Tint.blue), (4, 4, 'not equivalent', Tint.orange)], weights: const [.7, .7, 1.2, 1.2, 1.4]),
  '1.1:deMorgan': Figure('Top: the two single negations. Laid over each other they colour the same area as “not both”.', 206, [
    ...pairMarks(84, 34, r'$\neg A$', right: true, rest: true), ...pairMarks(266, 34, r'$\neg B$', left: true, rest: true),
    const Note('or', 175, 34, bold: true), const Note('=', 175, 142, bold: true, size: 18),
    ...pairMarks(84, 142, r'$\neg A\lor\neg B$', left: true, right: true, rest: true), ...pairMarks(266, 142, r'$\neg(A\land B)$', left: true, right: true, rest: true),
  ]),

  '1.2:sentence': sentenceToFormula('The sentence is split into its two statements. The words between them give the sign.',
    'If the sun shines, then I go swimming.', ('the sun shines', r'$S$'), 'if … then', ('I go swimming', r'$G$'), r'$S\Rightarrow G$'),
  '1.2:outside': Figure('The fish lies outside “four legs”. So it also lies outside “dogs”: no four legs, no dog.', 130, [
    const Box(1, 1, 348, 128, tint: Tint.soft), ..._set(130, 66, 112, 56, 'four legs', 130, 24), ..._set(130, 78, 58, 30, 'dogs', 130, 68, tint: Tint.orange),
    ..._point(118, 90, 'Rex'), ..._point(272, 66, 'fish'),
  ]),
  '1.2:conclusions': Figure('Only the first two conclusions follow from “dog, so four legs”. A cat refutes the other two.', 152, [
    for (final (i, (from, to, good, why)) in const [('dog', 'four legs', true, 'allowed'), ('not four legs', 'no dog', true, 'allowed'), ('four legs', 'dog', false, 'wrong: cat'), ('no dog', 'not four legs', false, 'wrong: cat')].indexed) ...[
      ...graphMarks({
        'a': Node(from, 52, 18 + i * 38, look: Look.box, width: 96, tint: good ? Tint.blue : Tint.orange, fill: .12), 'b': Node(to, 186, 18 + i * 38, look: Look.box, width: 96, tint: good ? Tint.blue : Tint.orange, fill: .12),
      }, [Link('a', 'b', dashed: !good)]), Note(why, 242, 18 + i * 38, side: Side.right, bold: true),
    ],
  ]),
  '1.2:contradiction': Figure(r'The assumption $A$ leads to $B$. But $\neg B$ is known, so the assumption was wrong.', 118, graphMarks(const {
    'a': Node('assume A', 60, 24, look: Look.box, width: 104, tint: Tint.orange, fill: .15), 'b': Node('B', 178, 24, look: Look.box, width: 50, tint: Tint.blue, fill: .12),
    'n': Node(r'known: $\neg B$', 60, 94, look: Look.box, width: 104, tint: Tint.blue, fill: .12), 'c': Node('impossible\ntogether', 300, 60, look: Look.box, width: 90, bold: true, tint: Tint.orange, fill: .25),
  }, const [Link('a', 'b', label: 'rule'), Link('b', 'c'), Link('n', 'c')])),
  '1.3:product': Figure('Three rows of four: every row consists of pairs. One more dot stays alone, so the total is odd.', 98, [
    for (var r = 0; r < 3; r++) for (var p = 0; p < 2; p++) ...[Oval(60.0 + p * 62, 18.0 + r * 31, 26, 13, tint: Tint.soft), ...dotMarks(50.0 + p * 62, 18.0 + r * 31, 2, step: 20)],
    const Note('+', 180, 49, size: 18), const Oval(216, 49, 6, 6, tint: Tint.orange, fill: .85, line: false), const Note(r'$3\cdot 4+1=13$', 245, 49, side: Side.right),
  ]),
  '1.3:search': logicTable(r'Testing the claim “$6n+5$ is always prime”. The search stops at $n=5$: one failure refutes the claim.',
    const [r'$n$', r'$6n+5$', 'divisible?', 'prime?'], const ['1 11 no yes', '2 17 no yes', '3 23 no yes', '4 29 no yes', r'5 35 $5\cdot{7}$ no'],
    tints: const {(4, 0): Tint.orange, (4, 1): Tint.orange, (4, 2): Tint.orange, (4, 3): Tint.orange}, under: const [(0, 3, 'counterexample found: n = 5', Tint.orange)]),
  '1.5:forAll': grid(r'$\forall b$ looks along a whole row. Only lid 2 fits every pot.', const [
    ['fits', '–', 'fits'], ['fits', 'fits', 'fits'], ['–', '–', 'fits'],
  ], columns: const ['pot 1', 'pot 2', 'pot 3'], rows: const ['lid 1', 'lid 2', 'lid 3'], marked: const {(1, 0), (1, 1), (1, 2)}, row: 30),
  '1.5:exists': grid(r'$\exists a$ looks down a column. For pot 2 one fitting lid is enough.', const [
    ['fits', '–', 'fits'], ['fits', 'fits', 'fits'], ['–', '–', 'fits'],
  ], columns: const ['pot 1', 'pot 2', 'pot 3'], rows: const ['lid 1', 'lid 2', 'lid 3'], marked: const {(1, 1)}, row: 30),
  '1.5:kinds': Figure('“Not all” needs only one empty dot. “None” needs all dots to be empty.', 122, [
    for (final (i, (name, full)) in const [('all', 5), ('not all', 4), ('at least one', 1), ('none', 0)].indexed) ...[
      Note(name, 118, 16.0 + i * 30, side: Side.left, bold: true),
      for (var j = 0; j < 5; j++) Oval(144.0 + j * 40, 16.0 + i * 30, 9, 9, tint: j < full ? Tint.blue : Tint.orange, fill: j < full ? .8 : 0),
    ],
  ]),
  '1.5:noLid': grid('No lid fits every pot: each row has a gap, but the gaps stand at different pots.', const [
    ['fits', 'gap', 'fits'], ['gap', 'fits', 'fits'], ['fits', 'fits', 'gap'],
  ], columns: const ['pot 1', 'pot 2', 'pot 3'], rows: const ['lid 1', 'lid 2', 'lid 3'], marked: const {(0, 1), (1, 0), (2, 2)}, row: 30),
  '1.6:force': tree(r'To be false, $A\Rightarrow(B\Rightarrow A)$ would need $A=1$ and $A=0$ at once. No row can do that.', const Branch('this formula has to be 0:\n\$A\\Rightarrow(B\\Rightarrow A)\$', [
    Branch(r'$A=1$', [], Tint.orange, .2), Branch(r'$B\Rightarrow A$ is 0', [Branch(r'$B=1$', [], Tint.blue, .12), Branch(r'$A=0$', [], Tint.orange, .2)]),
  ]), look: Look.box, height: 150),

  '2.1:subset': Figure(r'Every point of A also lies in B. So $A\subseteq B$, but B has a point more.', 112, [
    ..._set(175, 56, 130, 54, 'B', 272, 50), ..._set(140, 60, 66, 36, 'A', 92, 60, tint: Tint.orange), ..._point(128, 48, '1'), ..._point(150, 74, '2'), ..._point(232, 74, '3'),
  ]),
  '2.1:three': Figure(r'$(A\cap B)\cup C$: the overlap of A and B, and all of C.', 156, () {
    const a = Oval(140, 58, 60, 46), b = Oval(210, 58, 60, 46), c = Oval(175, 104, 60, 46);
    return [const Overlap([a, b], outside: [c]), const Overlap([c]), a, b, c, const Note('A', 104, 46, bold: true), const Note('B', 246, 46, bold: true), const Note('C', 175, 132, bold: true)];
  }()),
  '2.1:cancel': Figure(r'$A\cup B$ and $A\cup C$ are both $\{1,2,3\}$, although $B=\{2,3\}$ and $C=\{3\}$ differ.', 98, [
    for (final (i, name) in const ['B', 'C'].indexed) if (i * 182.0 case final x) ...[
      Oval(x + 62, 48, 58, 46, tint: Tint.blue, fill: .12), Note('A', x + 22, 48, bold: true), ..._point(x + 46, 30, '1'),
      if (i == 0) Oval(x + 108, 54, 54, 32, tint: Tint.orange, fill: .14) else Oval(x + 138, 54, 26, 32, tint: Tint.orange, fill: .14),
      ..._point(x + 74, 58, '2'), ..._point(x + 128, 58, '3'), Note(name, x + 138, 36, bold: true),
    ],
  ]),
  '2.2:broken': Figure(r'The negation of $A\Rightarrow B$ is the coloured part: in A, but not in B.', 92, pairMarks(175, 34, r'$A\land\neg B$', left: true)),
  '2.2:steps': ladder('The sign “not” moves one place to the right in each line and turns what it passes.', const [
    (r'$\neg\,\forall x\ \exists y:\ y>x$', 'start'), (r'$\exists x\ \neg\,\exists y:\ y>x$', r'$\forall$ becomes $\exists$'),
    (r'$\exists x\ \forall y:\ \neg(y>x)$', r'$\exists$ becomes $\forall$'), (r'$\exists x\ \forall y:\ y\le x$', r'$>$ becomes $\le$'),
  ], box: 190, step: 46),
  '2.3:differences': Figure('The order matters: each difference keeps another part.', 92, [...pairMarks(84, 34, r'$A\setminus B$', left: true), ...pairMarks(266, 34, r'$B\setminus A$', right: true)]),
  '2.3:two': Figure(r'“In A and in B, so in T” means: the overlap $A\cap B$ lies inside T. A and B may stick out.', 128, () {
    const a = Oval(128, 64, 84, 42), b = Oval(222, 64, 84, 42);
    return [const Overlap([a, b], fill: .4), const Oval(175, 64, 58, 60, tint: Tint.orange, fill: .1), a, b, const Note('A', 72, 64, bold: true), const Note('B', 278, 64, bold: true), const Note('T', 175, 16, bold: true)];
  }()),
  '2.4:choices': tree(r'Two choices for each element: $2\cdot 2=4$ subsets of $\{a,b\}$.', const Branch('start', [
    Branch('with a', [Branch('with b', [], Tint.blue, .12, r'$\{a,b\}$'), Branch('without b', [], Tint.blue, .12, r'$\{a\}$')]),
    Branch('without a', [Branch('with b', [], Tint.blue, .12, r'$\{b\}$'), Branch('without b', [], Tint.blue, .12, r'$\emptyset$')]),
  ]), look: Look.box, height: 160),
  '2.5:valid': Figure('Only the left one is a function: every input needs exactly one arrow.', 138, [
    for (final (i, (name, arrows)) in const [('function', [(0, 1), (1, 1), (2, 0)]), ('2 has none', [(0, 0), (2, 1)]), ('2 has two', [(0, 0), (1, 0), (1, 1), (2, 1)])].indexed) ...[
      ...mappingMarks(const ['1', '2', '3'], const ['a', 'b'], arrows, left: 1 + i * 121, width: 106, top: 20, height: 114, rx: 21), Note(name, 54 + i * 121, 1, side: Side.below, size: 12, gap: 0, bold: true),
    ],
  ]),
  '2.5:preimages': Figure('The element a has two preimages, b has one, and c has none.', 134, mappingMarks(const ['1', '2', '3'], const ['a', 'b', 'c'], const [(0, 0), (1, 0), (2, 1)],
    left: 75, width: 200, top: 18, height: 114, fromName: 'inputs', toName: 'values', missed: const {2})),
  '2.6:lost': Figure(r'$f$ sends 1 and 2 to the same point. Behind it $g$ can no longer separate them.', 132, twoMapsMarks(const [['1', '2'], ['a', 'b'], ['x', 'y']],
    const [(0, 0), (1, 0)], const [(0, 0), (1, 1)], names: const ['A', 'B', 'C'], maps: const [r'$f$', r'$g$'])),

  '3.1:draw': Figure(r'$R=\{(1,1),(1,2),(2,3),(3,2)\}$: one arrow for each pair, and a loop for $(1,1)$.', 74, graphMarks(const {
    '1': Node('1', 70, 40, tint: Tint.blue, fill: .12), '2': Node('2', 180, 40, tint: Tint.blue, fill: .12), '3': Node('3', 290, 40, tint: Tint.blue, fill: .12),
  }, const [Link('1', '1', side: Side.left), Link('1', '2'), Link('2', '3', bend: 10), Link('3', '2', bend: 10)])),
  '3.1:empty': Figure('No arrow at all: no rule about arrows is broken, but all three loops are missing.', 66, [
    ...graphMarks(const {'1': Node('1', 28, 32, tint: Tint.blue, fill: .12), '2': Node('2', 78, 32, tint: Tint.blue, fill: .12), '3': Node('3', 128, 32, tint: Tint.blue, fill: .12)}, const []),
    const Note('symmetric: yes\ntransitive: yes\nreflexive: no', 172, 32, side: Side.right, bold: true),
  ]),
  '3.2:add': Figure(r'Modulo 5: $a-b=10$ and $b-c=5$ are multiples of 5, so the whole way $a-c=15$ is one too.', 82, [
    ...scaleMarks((v) => 30 + v * 18, 50, const [0, 5, 10, 15], left: 14, right: 336),
    for (final (at, name) in const [(1, 'c'), (6, 'b'), (16, 'a')]) ..._point(30 + at * 18, 50, name, side: Side.above, tint: Tint.orange),
    const Stroke([(48, 24), (138, 24)], tint: Tint.blue, arrow: true), const Note('5', 93, 24, side: Side.above, gap: 1), const Stroke([(138, 24), (318, 24)], tint: Tint.orange, arrow: true), const Note('10', 228, 24, side: Side.above, gap: 1),
  ]),
  '3.2:partition': Figure('Each number lies in exactly one field. The fields are the classes modulo 3 of the numbers 0 to 8.', 82, [
    for (final (i, (name, numbers, tint)) in const [('[0]', '0   3   6', Tint.blue), ('[1]', '1   4   7', Tint.orange), ('[2]', '2   5   8', Tint.teal)].indexed) ...[
      Box(1 + i * 116, 20, 116, 60, tint: tint, fill: .16, radius: 0), Note(numbers, 59 + i * 116, 50, size: 14), Note(name, 59 + i * 116, 20, side: Side.above, gap: 2, bold: true),
    ],
  ]),
  '3.3:newTerm': Figure(r'The blue steps $1+2+3+4$ are known from the hypothesis. Only the orange step $k+1=5$ is new.', 116, [
    for (var c = 0; c < 5; c++) for (var r = 0; r <= c; r++) Box(70 + c * 22, 88 - r * 21, 20, 19, tint: c == 4 ? Tint.orange : Tint.blue, fill: .3, radius: 2),
    const Note('known: 10', 200, 88, side: Side.right), const Note('+ new: 5', 200, 60, side: Side.right), const Note('= 15', 200, 32, side: Side.right, bold: true),
  ]),
  '3.4:groups': Figure('Twenty dots form 5 full groups of four. Of ten dots two are left over.', 92, [
    for (var g = 0; g < 5; g++) ...[Box(6 + g * 68, 4, 62, 24, tint: Tint.soft, radius: 12), ...dotMarks(16.0 + g * 68, 16, 4, step: 14, r: 5)],
    for (var g = 0; g < 2; g++) ...[Box(6 + g * 68, 52, 62, 24, tint: Tint.soft, radius: 12), ...dotMarks(16.0 + g * 68, 64, 4, step: 14, r: 5)],
    ...dotMarks(152, 64, 2, step: 14, r: 5, tint: Tint.orange), const Note(r'$4\nmid 10$', 200, 64, side: Side.right), const Note(r'$4\mid 20$', 175, 28, side: Side.below, gap: 3),
  ]),
  '3.4:chain': Figure(r'2 fits three times into 6, and 6 three times into 18. So 2 fits $3\cdot 3=9$ times into 18.', 96, [
    const Box(20, 4, 324, 26, tint: Tint.blue, fill: .2, radius: 2), const Note('18', 182, 17, bold: true),
    for (var i = 0; i < 3; i++) ...[Box(20 + i * 108, 36, 108, 26, tint: Tint.teal, fill: .2, radius: 2), Note('6', 74 + i * 108, 49)],
    for (var i = 0; i < 9; i++) ...[Box(20 + i * 36, 68, 36, 26, tint: Tint.orange, fill: .2, radius: 2), Note('2', 38 + i * 36, 81)],
  ]),
  '3.4:oneWay': Figure('Left: 2 divides 6, but there is no way back. Right: both directions exist only from a number to itself.', 60, [
    ...graphMarks(const {'2': Node('2', 40, 34, tint: Tint.blue, fill: .12), '6': Node('6', 140, 34, tint: Tint.blue, fill: .12)}, const [Link('2', '6', label: 'divides')]),
    ...graphMarks(const {'2': Node('6', 268, 34, tint: Tint.orange, fill: .15)}, const [Link('2', '2', side: Side.right)]),
  ]),
  '3.6:chain': bars('Each bar is at most as long as the one above it. So the first is longer than the target.', const [('left side', 10, ''), ('middle', 7.5, ''), ('target', 5, '')], tints: const [Tint.blue, Tint.blue, Tint.orange]),
  '3.6:doubling': columns(r'Every bar is two copies of the one before: $2^{k+1}=2^{k}+2^{k}$.', [
    for (final (k, value) in const [2, 4, 8, 16].indexed) column('\$2^{${k + 1}}\$', value * 1.0, '$value', tint: k == 3 ? Tint.orange : Tint.blue),
  ], height: 170),

  '4.1:twoWays': Figure(r'The recursion takes every single step. The formula $4+3n$ jumps straight to $a_4$.', 104, [
    ...graphMarks({for (var i = 0; i < 5; i++) '$i': Node('${4 + 3 * i}', 28 + i * 73, 62, tint: i == 4 ? Tint.orange : Tint.blue, fill: .14, width: 36, note: '\$a_$i\$', side: Side.below)},
      [for (var i = 0; i < 4; i++) Link('$i', '${i + 1}', label: '+3', side: Side.below), const Link('0', '4', bend: -27, tint: Tint.orange, dashed: true, label: r'$4+3\cdot 4$')]),
  ]),
  '4.1:factors': logicTable(r'The exponent equals the index, because each step brings one more factor 2.', const [r'$n$', r'$a_n$', 'factors visible'],
    const [r'0 5 $5\cdot{2}^{0}$', r'1 10 $5\cdot{2}^{1}$', r'2 20 $5\cdot{2}^{2}$', r'3 40 $5\cdot{2}^{3}$'], tints: tintColumns(4, const {0: Tint.orange, 2: Tint.blue}), weights: const [1, 1, 2]),
  '4.1:start': plot(r'The same rule $b_{n+1}=2b_n-3$ with three starts: above 3 it grows, at 3 it stays, below 3 it falls.', [
    path([for (final (i, b) in const [4, 5, 7, 11].indexed) (i * 1.0, b * 1.0)], label: 'start 4'), path([for (var i = 0; i < 4; i++) (i * 1.0, 3)], tint: Tint.teal, label: 'start 3'),
    path([for (final (i, b) in const [2, 1, -1, -5].indexed) (i * 1.0, b * 1.0)], tint: Tint.orange, label: 'start 2'),
    for (final (i, b) in const [4, 5, 7, 11].indexed) dot(i * 1.0, b * 1.0, tint: Tint.blue), for (var i = 0; i < 4; i++) dot(i * 1.0, 3, tint: Tint.teal), for (final (i, b) in const [2, 1, -1, -5].indexed) dot(i * 1.0, b * 1.0, tint: Tint.orange),
  ], maxX: 3.8, minY: -6, maxY: 12, left: 20, height: 170, under: 6),
  '4.2:pairs': Figure(r'$n\mapsto n+5$ gives every number below exactly one partner above. So both sets have the same size.', 96, [
    for (var i = 0; i < 6; i++) if (30.0 + i * 58 case final x) ...[Note(i == 5 ? '…' : '${i + 1}', x, 14, size: 14), Note(i == 5 ? '…' : '${i + 6}', x, 80, size: 14), if (i < 5) Stroke([(x, 26), (x, 68)], tint: Tint.blue, arrow: true)],
  ]),
  '4.2:turns': Figure('Always one from each list. So every element gets its turn after finitely many steps.', 104, () {
    Point at(int i) => (74 + i * 46.0, i.isEven ? 22 : 84);
    return [
      const Note('X', 24, 22, bold: true), const Note('Y', 24, 84, bold: true),
      for (var i = 0; i < 5; i++) if ((at(i), at(i + 1)) case ((final a, final b), (final c, final d))) Stroke([(a + (c - a) * .28, b + (d - b) * .28), (a + (c - a) * .72, b + (d - b) * .72)], tint: Tint.soft, arrow: true),
      for (var i = 0; i < 6; i++) ...Node('${i + 1}', at(i).$1, at(i).$2, width: 30, tint: i.isEven ? Tint.blue : Tint.orange, fill: .15).marks,
    ];
  }()),
  '4.2:blocks': Figure('One finite block after the other. The small numbers are the places in the list.', 68, [
    for (var b = 0; b < 3; b++) ...[
      Box(2 + b * 109, 4, 104, 34, tint: b.isEven ? Tint.blue : Tint.orange, fill: .1),
      for (final (i, letter) in const ['p', 'q'].indexed) ...[Note('(${b + 1}, $letter)', 29 + b * 109 + i * 50, 21), Note('${b * 2 + i + 1}', 29 + b * 109 + i * 50, 40, side: Side.below, size: 12, gap: 4)],
    ], const Note('…', 340, 21),
  ]),
  '4.3:two': Figure('Each statement needs the two before it. So the first two must be checked directly.', 96, graphMarks({
    for (var i = 0; i < 5; i++) '$i': Node('A($i)', 36 + i * 69, 52, width: 46, tint: i < 2 ? Tint.orange : Tint.blue, fill: .15, note: i < 2 ? 'base case' : '', side: Side.below),
  }, const [Link('1', '2'), Link('0', '2', bend: -19), Link('2', '3'), Link('1', '3', bend: 19), Link('3', '4'), Link('2', '4', bend: -19)])),
  '4.4:imageSet': Figure(r'The subset $X=\{1,2\}$ is sent to $f(X)=\{a,b\}$.', 134, [
    const Oval(104, 60, 20, 32, tint: Tint.orange, fill: .22), const Oval(246, 60, 20, 32, tint: Tint.orange, fill: .22),
    ...mappingMarks(const ['1', '2', '3'], const ['a', 'b', 'c'], const [(0, 1), (1, 0), (2, 2)], left: 75, width: 200, top: 18, height: 114, fromName: 'A', toName: 'B'),
    const Note(r'$X$', 66, 60, side: Side.left, size: 13), const Note(r'$f(X)$', 284, 60, side: Side.right, size: 13),
  ]),
  '4.4:growing': columns(r'A set with 2 elements has 4 subsets, and those form 16 sets of subsets. It never stops.', [
    column(r'$A$', 2, '2'), column(r'$P(A)$', 4, '4'), column(r'$P(P(A))$', 16, '16', tint: Tint.orange),
  ], height: 160),
  '4.5:digits': logicTable(r'The ones stand at the places 4 and 1. So $\{1,4\}$ has the code $16+2=18$.', const [r'$2^{4}$', r'$2^{3}$', r'$2^{2}$', r'$2^{1}$', r'$2^{0}$'],
    const ['1 0 0 1 0', '16 – – 2 –'], tints: const {(0, 0): Tint.orange, (1, 0): Tint.orange, (0, 3): Tint.orange, (1, 3): Tint.orange}),
  '4.6:broken': Figure('One missing step is enough: nothing behind the gap is proved.', 58, graphMarks({
    for (var i = 1; i < 6; i++) '$i': Node('A($i)', 34 + (i - 1) * 70, 36, width: 46, tint: i < 2 ? Tint.blue : Tint.orange, fill: i < 2 ? .2 : .06),
  }, const [Link('1', '2', dashed: true, tint: Tint.orange, label: 'gap'), Link('2', '3'), Link('3', '4'), Link('4', '5')])),

  '5.1:closed': Figure(r'Left: every result stays in the set. Right: $a*b$ falls out, so the set is not closed.', 108, [
    const Oval(84, 52, 80, 50, tint: Tint.blue, fill: .1), const Oval(244, 52, 58, 50, tint: Tint.blue, fill: .1), const Note(r'$G$', 84, 14), const Note(r'$G$', 244, 14),
    for (final (a, r) in const [(44.0, 128.0), (212.0, 326.0)]) ...[
      ..._point(a, 40, 'a', side: Side.above), ..._point(a, 68, 'b', side: Side.below), Oval(r, 54, 4, 4, tint: Tint.orange, fill: 1, line: false), Note(r'$a*b$', r - 2, 56, side: Side.below, size: 12),
      Stroke([(a + 7, 41), (r - 7, 52)], tint: Tint.soft, arrow: true), Stroke([(a + 7, 67), (r - 7, 56)], tint: Tint.soft, arrow: true),
    ],
  ]),
  '5.1:nested': Figure('Each inner box demands one thing more. Every group is a monoid, and every monoid a semigroup.', 150, const [
    Box(1, 1, 348, 148, tint: Tint.soft, fill: .06), Note('semigroup: closed, associative', 175, 16, bold: true),
    Box(28, 34, 294, 106, tint: Tint.blue, fill: .1), Note('monoid: also a neutral element', 175, 50, bold: true),
    Box(56, 68, 238, 62, tint: Tint.orange, fill: .15), Note('group: also inverses', 175, 90, bold: true), Note(r'$\mathbb{Z}$ with +', 175, 112),
  ]),
  '5.2:worst': Figure('Worst case: 8 objects fill four boxes with two each. The ninth object must make a three.', 86, [
    for (var i = 0; i < 4; i++) ...[
      Stroke([(12 + i * 86, 26), (12 + i * 86, 80), (74 + i * 86, 80), (74 + i * 86, 26)], width: 2), ...dotMarks(31.0 + i * 86, 66, 2, step: 24, r: 9),
    ], ...dotMarks(129, 40, 1, r: 9, tint: Tint.orange), const Stroke([(129, 4), (129, 24)], tint: Tint.orange, arrow: true), const Note('number 9', 138, 10, side: Side.right, size: 12),
  ]),
  '5.2:orders': Figure('Six ordered lists belong to one selection of three. So the ordered number is divided by 3! = 6.', 100, graphMarks({
    for (final (i, word) in const ['ABC', 'ACB', 'BAC', 'BCA', 'CAB', 'CBA'].indexed) '$i': Node(word, 30 + i * 58, 18, look: Look.box, width: 46, tint: Tint.blue, fill: .12),
    'set': const Node('{A, B, C}', 175, 82, look: Look.box, width: 90, tint: Tint.orange, fill: .2, bold: true),
  }, [for (var i = 0; i < 6; i++) Link('$i', 'set')])),
  '5.2:opposite': Figure('Taking away the few forbidden cases is easier than counting all allowed ones.', 74, const [
    Box(1, 26, 272, 30, tint: Tint.blue, fill: .2, radius: 2), Note('allowed = ?', 137, 41, bold: true), Box(273, 26, 76, 30, tint: Tint.orange, fill: .3, radius: 2), Note('forbidden', 311, 41, size: 12),
    Stroke([(2, 20), (2, 14), (348, 14), (348, 20)], tint: Tint.soft), Note('all', 175, 14, side: Side.above, gap: 0, bold: true),
  ]),
  '5.3:oneSide': Figure(r'The positive numbers are closed under +, but the inverse $-3$ of 3 is missing.', 66, [
    ...scaleMarks((v) => 175 + v * 38, 36, const [-4, -3, -2, -1, 0, 1, 2, 3, 4]), for (var n = 1; n < 5; n++) Oval(175 + n * 38, 36, 6, 6, tint: Tint.blue, fill: .9, line: false),
    const Oval(61, 36, 7, 7, tint: Tint.orange), const Note('missing', 61, 27, side: Side.above, gap: 2, size: 12), const Note('in the set', 270, 27, side: Side.above, gap: 2, size: 12),
  ]),
  '5.4:rectangle': Figure(r'The whole rectangle is $a(b+c)$. Its two parts are $ab$ and $ac$.', 104, const [
    Box(60, 24, 160, 76, tint: Tint.blue, fill: .18, radius: 0), Box(220, 24, 100, 76, tint: Tint.orange, fill: .2, radius: 0),
    Note(r'$ab$', 140, 62, size: 16), Note(r'$ac$', 270, 62, size: 16), Note(r'$a$', 58, 62, side: Side.left), Note(r'$b$', 140, 22, side: Side.above, gap: 2), Note(r'$c$', 270, 22, side: Side.above, gap: 2),
  ]),
  '5.4:laws': grid('A ring asks more of the addition than of the multiplication.', const [
    ['yes', 'yes'], ['yes', 'yes'], ['yes', 'not needed'], ['yes', 'not needed'], ['yes', 'not needed'],
  ], columns: const ['+', '·'], rows: const ['closed', 'associative', 'identity', 'inverses', 'commutative'], marked: const {(0, 0), (1, 0), (2, 0), (3, 0), (4, 0), (0, 1), (1, 1)}, row: 28, names: 92),
  '5.5:shift': Figure(r'Adding the same $c$ moves both numbers equally far. $a$ stays to the left of $b$.', 92, [
    const Stroke([(6, 52), (344, 52)], tint: Tint.soft, arrow: true, width: 1.2),
    for (final (x, name, moved) in const [(50.0, 'a', r'$a+c$'), (110.0, 'b', r'$b+c$')]) ...[
      Oval(x, 52, 4, 4, tint: Tint.blue, fill: 1, line: false), Note(name, x, 52, side: Side.below), Oval(x + 170, 52, 4, 4, tint: Tint.orange, fill: 1, line: false), Note(moved, x + 170, 52, side: Side.below),
      Stroke([for (var i = 0; i <= 40; i++) (x + 3 + i * 4.1, 45 - 26 * _arch(i / 40))], tint: name == 'a' ? Tint.blue : Tint.orange, arrow: true),
    ], const Note(r'both $+c$', 165, 16, side: Side.above, gap: 0),
  ]),
  '5.5:mirror': Figure(r'If $a$ lies to the left of 0, then $-a$ lies equally far to the right.', 66, const [
    Stroke([(6, 40), (344, 40)], tint: Tint.soft, arrow: true, width: 1.2), Stroke([(175, 34), (175, 46)], tint: Tint.soft), Note('0', 175, 46, side: Side.below, gap: 2),
    Oval(65, 40, 4.5, 4.5, tint: Tint.orange, fill: 1, line: false), Note(r'$a<0$', 65, 42, side: Side.below), Oval(285, 40, 4.5, 4.5, tint: Tint.blue, fill: 1, line: false), Note(r'$-a>0$', 285, 42, side: Side.below),
    Stroke([(172, 24), (68, 24)], tint: Tint.orange, arrow: true), Stroke([(178, 24), (282, 24)], tint: Tint.blue, arrow: true), Note('same distance', 175, 20, side: Side.above, gap: 2, size: 12),
  ]),
  '5.6:twoSigns': grid(r'All $2^{3}=8$ words from A and B. Two of them use only one letter, so 6 are left.', const [
    ['AAA', 'AAB', 'ABA', 'ABB'], ['BAA', 'BAB', 'BBA', 'BBB'],
  ], marked: const {(0, 0), (1, 3)}, row: 32),
  '5.7:twoTeams': Figure('First 2 of 9, then 3 of the remaining 7. The last 4 need no choice.', 72, [
    for (final (from, count, name, tint) in const [(0, 2, r'$\binom{9}{2}=36$', Tint.orange), (2, 3, r'$\binom{7}{3}=35$', Tint.blue), (5, 4, 'rest', Tint.soft)]) if (from * 36.0 + (from == 0 ? 0 : from == 2 ? 10 : 20) + 14 case final x) ...[
      ...dotMarks(x, 16, count, step: 36, r: 10, tint: tint), Note(name, x + (count - 1) * 18, 32, side: Side.below),
    ],
  ]),

  '6.1:conditions': Figure('Only the left one is a partition. In the middle 2 lies in two blocks, on the right 3 lies in none.', 104, [
    for (final (i, name) in const ['partition', 'overlap', '3 is missing'].indexed) if (i * 119.0 case final x) ...[
      Box(x + 1, 1, 110, 74, tint: Tint.soft, radius: 10),
      if (i == 0) ...[Oval(x + 38, 38, 30, 20, tint: Tint.blue, fill: .18), Oval(x + 88, 38, 17, 20, tint: Tint.orange, fill: .18)],
      if (i == 1) ...[Oval(x + 40, 38, 32, 20, tint: Tint.blue, fill: .18), Oval(x + 74, 38, 32, 20, tint: Tint.orange, fill: .18)],
      if (i == 2) ...[Oval(x + 24, 38, 16, 20, tint: Tint.blue, fill: .18), Oval(x + 60, 38, 16, 20, tint: Tint.orange, fill: .18)],
      Note('1', x + 24, 38), Note('2', x + 57, 38), Note('3', x + 90, 38), Note(name, x + 56, 76, side: Side.below, size: 12, bold: i == 0),
    ],
  ]),
  '6.1:names': Figure('With names on the boxes these are two distributions. Without names it is one partition, so divide by 2! = 2.', 90, [
    for (final (i, (one, two)) in const [('a  b', 'c'), ('c', 'a  b')].indexed) if (i * 190.0 case final x) ...[
      Box(x + 4, 22, 72, 36, tint: Tint.blue, fill: .14), Note(one, x + 40, 40, size: 14), Box(x + 84, 22, 72, 36, tint: Tint.orange, fill: .14), Note(two, x + 120, 40, size: 14),
      Note('box 1', x + 40, 20, side: Side.above, size: 12, gap: 2), Note('box 2', x + 120, 20, side: Side.above, size: 12, gap: 2),
    ], const Note('without names both are {a, b}, {c}', 175, 64, side: Side.below, bold: true),
  ]),

  '6.2:parts': Figure('Ten dots fill two groups of five. So only the other seven decide: two dots are left over.', 58, [
    for (var g = 0; g < 3; g++) ...[Box(4 + g * 88 + (g == 2 ? 14 : 0), 4, 80, 26, tint: g < 2 ? Tint.blue : Tint.soft, radius: 13), ...dotMarks(16.0 + g * 88 + (g == 2 ? 14 : 0), 17, 5, step: 14, r: 5, tint: g < 2 ? Tint.blue : Tint.teal)],
    ...dotMarks(292, 17, 2, step: 14, r: 5, tint: Tint.orange), const Note('10, divisible', 88, 32, side: Side.below, size: 12), const Note('7 = 5 + 2', 254, 32, side: Side.below, size: 12),
  ]),
  '6.3:triangle': logicTable(r'The entry $S(4,2)$ comes from the row above: $1+2\cdot 3=7$. The orange 3 counts twice because $k=2$.', const [r'$n$', r'$k=1$', r'$k=2$', r'$k=3$', r'$k=4$'],
    const ['1 1 – – –', '2 1 1 – –', '3 1 3 1 –', '4 1 7 6 1'], tints: const {(2, 1): Tint.blue, (2, 2): Tint.orange, (3, 2): Tint.teal}),
  '6.4:twoSets': Figure(r'In $|A|+|B|$ the middle is counted twice. So it is subtracted once.', 116, const [
    Overlap([Oval(140, 56, 88, 50), Oval(210, 56, 88, 50)], tint: Tint.orange, fill: .3), Oval(140, 56, 88, 50, tint: Tint.blue), Oval(210, 56, 88, 50, tint: Tint.blue),
    Note('A', 80, 38, bold: true), Note('B', 270, 38, bold: true), Note('once', 88, 62), Note('twice', 175, 56, bold: true), Note('once', 262, 62),
  ]),
  '6.4:filled': Figure('The drink example: 3 in the middle first, then the pairs, then the rest. Together the numbers give 40.', 196, () {
    const a = Oval(130, 74, 84, 62), b = Oval(220, 74, 84, 62), c = Oval(175, 128, 84, 62);
    return const [
      Overlap([a, b, c], tint: Tint.orange, fill: .3), Oval(130, 74, 84, 62, tint: Tint.blue), Oval(220, 74, 84, 62, tint: Tint.blue), Oval(175, 128, 84, 62, tint: Tint.blue),
      Note('tea 25', 36, 14, bold: true), Note('coffee 20', 312, 14, bold: true), Note('milk 10', 296, 176, bold: true),
      Note('15', 80, 62, size: 15), Note('10', 270, 62, size: 15), Note('3', 175, 166, size: 15), Note('5', 175, 40, size: 15), Note('2', 117, 112, size: 15), Note('2', 233, 112, size: 15), Note('3', 175, 96, size: 15, bold: true),
    ];
  }()),
  '6.6:divisions': Figure(r'Divide by 4 again and again. The remainders, read from the bottom to the top, give $(113)_4$.', 136, [
    for (final (i, (line, rest)) in const [(r'$23=5\cdot 4+3$', '3'), (r'$5=1\cdot 4+1$', '1'), (r'$1=0\cdot 4+1$', '1')].indexed) ...[
      Box(30, 4 + i * 44, 150, 32, tint: Tint.blue, fill: .12), Note(line, 105, 20 + i * 44), Box(210, 4 + i * 44, 36, 32, tint: Tint.orange, fill: .2), Note(rest, 228, 20 + i * 44, bold: true),
      if (i < 2) Stroke([(105, 38 + i * 44), (105, 46 + i * 44)], arrow: true),
    ],
    const Stroke([(272, 122), (272, 10)], tint: Tint.orange, arrow: true, width: 2), const Note('read\nthis way', 280, 64, side: Side.right, size: 12),
  ]),
  '7.1:polar': plot(r'The same point twice: by $a$ and $b$, or by its distance $r$ and its angle $\varphi$.', [
    path([(3, 0), (3, 3)], tint: Tint.soft, dashed: true, width: 1.2), path([(0, 0), (3, 3)], width: 2.2), dot(3, 3, label: r'$z$', tint: Tint.blue), words(r'$r$', 1.4, 1.4, side: Side.aboveLeft),
    path([for (var i = 0; i <= 20; i++) (1.1 * math.cos(i * math.pi / 80), 1.1 * math.sin(i * math.pi / 80))], tint: Tint.orange), words(r'$\varphi$', 1.15, .5, side: Side.right),
    words(r'$a$', 1.9, 0, side: Side.below), words(r'$b$', 3, 1.4, side: Side.right),
  ], minX: -.6, maxX: 6, maxY: 3.6, x: 'Re', y: 'Im', left: 20, height: 170, under: 24),
  '7.1:powers': plot(r'Powers of $z=1+i$: each step turns by $45^{\circ}$ and multiplies the length by $\sqrt{2}$.', [
    for (final (x, y) in const [(1.0, 1.0), (0.0, 2.0), (-2.0, 2.0), (-4.0, 0.0)]) path([(0, 0), (x, y)], arrow: true, width: 1.6),
    dot(1, 1, label: r'$z$', tint: Tint.orange, side: Side.right), dot(0, 2, label: r'$z^{2}$', tint: Tint.orange, side: Side.right), dot(-2, 2, label: r'$z^{3}$', tint: Tint.orange, side: Side.above), dot(-4, 0, label: r'$z^{4}$', tint: Tint.orange, side: Side.above),
  ], minX: -5, maxX: 2.6, minY: -.4, maxY: 2.8, x: 'Re', y: 'Im', left: 14, right: 326, height: 160, under: 14),
  '7.3:triangle': plot(r'Length $r$ and angle $\varphi$ give a triangle. Its two short sides are $a$ and $b$.', [
    area([(0, 0), (4, 0), (4, 2.3)], fill: .12), path([(0, 0), (4, 2.3)], width: 2.2), path([(0, 0), (4, 0)], tint: Tint.orange, width: 2.2), path([(4, 0), (4, 2.3)], tint: Tint.teal, width: 2.2),
    words(r'$r$', 2, 1.25, side: Side.aboveLeft), words(r'$a=r\cos\varphi$', 2, 0, side: Side.below), words(r'$b=r\sin\varphi$', 4, 1.1, side: Side.right), words(r'$\varphi$', 1.1, .3),
  ], maxX: 6.4, maxY: 2.6, left: 30, height: 140, under: 26, axes: false),
  '8.1:system': logicTable(r'Comparing $\lambda_1b_1+\lambda_2b_2$ with $5+2x$: each power gives one equation.', const ['power', 'combination', r'$p$'],
    const [r'1 $\lambda_1+\lambda_2$ 5', r'$x$ $\lambda_2$ 2'], tints: tintColumns(2, const {1: Tint.blue, 2: Tint.orange}), weights: const [1, 1.6, 1]),
  '8.2:sizes': Figure('Left: three directions do not fit into two, so something is lost. Right: two directions never fill three.', 92, [
    for (final (i, (from, to)) in const [(3, 2), (2, 3)].indexed) if (i * 190.0 case final x) ...[
      for (final (j, n) in [from, to].indexed) ...[
        for (var k = 0; k < n; k++) Box(x + 6 + j * 96, 10 + k * 20, 50, 17, tint: j == 0 ? Tint.blue : Tint.orange, fill: j == 1 && k >= from ? 0 : .25, radius: 3),
        Note('\$\\mathbb{R}^{$n}\$', x + 31 + j * 96, 70, side: Side.below),
      ], Stroke([(x + 62, 34), (x + 96, 34)], arrow: true, width: 2),
    ],
  ]),
  '8.3:planes': Figure(r'Two different planes through 0 meet in a line. This line is $U\cap W$.', 150, const [
    Area([(40, 112), (250, 112), (312, 58), (102, 58)], tint: Tint.blue, fill: .2), Area([(120, 148), (232, 90), (232, 6), (120, 64)], tint: Tint.orange, fill: .22),
    Stroke([(134, 105), (222, 60)], width: 2.6), Oval(176, 83.5, 4, 4, fill: 1, line: false), Note('0', 176, 84, side: Side.belowRight, gap: 3),
    Note(r'$U$', 284, 70), Note(r'$W$', 216, 28), Note(r'$U\cap W$', 238, 44, side: Side.right),
  ]),
  '8.4:additive': Figure('Both ways lead to the same vector. Then the map is additive.', 132, graphMarks(const {
    'uv': Node(r'$u,\ v$', 70, 24, look: Look.box, width: 110, height: 34, tint: Tint.blue, fill: .14), 's': Node(r'$u+v$', 280, 24, look: Look.box, width: 110, height: 34, tint: Tint.blue, fill: .14),
    'f': Node(r'$f(u),\ f(v)$', 70, 108, look: Look.box, width: 110, height: 34, tint: Tint.orange, fill: .14), 'e': Node(r'$f(u+v)$', 280, 108, look: Look.box, width: 110, height: 34, tint: Tint.orange, fill: .14),
  }, const [Link('uv', 's', label: 'add'), Link('s', 'e', label: r'$f$', side: Side.right), Link('uv', 'f', label: r'$f$', side: Side.left), Link('f', 'e', label: 'add')])),
  '8.6:size': Figure(r'From $\mathbb{R}^{4}$ to $\mathbb{R}^{2}$: one column for each input, one row for each output.', 92, [
    for (var r = 0; r < 2; r++) for (var c = 0; c < 4; c++) Box(110 + c * 44, 24 + r * 32, 40, 28, tint: Tint.blue, fill: .16, radius: 3),
    const Note('4 columns = 4 inputs', 196, 20, side: Side.above, size: 12, gap: 3), const Note('2 rows =\n2 outputs', 102, 54, side: Side.left, size: 12),
  ]),
  '8.7:columnView': plot(r'Two times the column $(1,3)$, then minus the column $(2,1)$: the way ends at $(0,5)$.', [
    path([(0, 0), (1, 3)], arrow: true), path([(1, 3), (2, 6)], arrow: true), path([(2, 6), (0, 5)], tint: Tint.orange, arrow: true), dot(0, 5, label: r'$(0,5)$', side: Side.left, tint: Tint.teal),
    words(r'$2\cdot(1,3)$', 1.3, 3, side: Side.right), words(r'$-(2,1)$', 1, 5.6, side: Side.above),
  ], minX: -2.4, maxX: 5, maxY: 6.6, left: 20, height: 190, under: 12),
  '8.8:orders': Figure('The same two matrices in both orders. All four entries of the results differ.', 122, [
    for (final (i, (one, two, result)) in const [
      ([['1', '3'], ['0', '2']], [['4', '1'], ['1', '0']], [['7', '1'], ['2', '0']]), ([['4', '1'], ['1', '0']], [['1', '3'], ['0', '2']], [['4', '14'], ['1', '3']]),
    ].indexed) if (30.0 + i * 62 case final y) ...[
      Note(i == 0 ? r'$AB$' : r'$BA$', 24, y), ...matrixMarks(one, 56, y), ...matrixMarks(two, 138, y),
      Note('=', 222, y, size: 15), ...matrixMarks(result, 240, y, marked: const {(0, 0), (0, 1), (1, 0), (1, 1)}, tint: i == 0 ? Tint.blue : Tint.orange),
    ],
  ]),
  '9.2:column': Figure(r'The marked column of $B$ alone decides about the same column of the product: $A$ times $(3,1)$ is $(5,1)$.', 66, [
    ...matrixMarks(const [['1', '2'], ['0', '1']], 30, 32), ...matrixMarks(const [['3', '1'], ['1', '4']], 124, 32, marked: const {(0, 0), (1, 0)}, tint: Tint.orange), const Note('=', 212, 32, size: 15),
    ...matrixMarks(const [['5', '9'], ['1', '4']], 232, 32, marked: const {(0, 0), (1, 0)}, tint: Tint.orange),
  ]),
  '9.3:diagonal': Figure('In a diagonal matrix each coordinate is only multiplied by its own number.', 62, [
    ...matrixMarks(const [['3', '0'], ['0', '2']], 60, 30, marked: const {(0, 0), (1, 1)}), ...matrixMarks(const [['x'], ['y']], 142, 30), const Note('=', 200, 30, size: 15), ...matrixMarks(const [['3x'], ['2y']], 222, 30, width: 40, marked: const {(0, 0), (1, 0)}),
  ]),
  '9.4:area': Figure(r'Left: the columns $(2,0)$ and $(1,2)$ span the area 4, so $\det=4$. Right: both columns lie on one line, so $\det=0$.', 130, [
    ...plotMarks([area([(0, 0), (2, 0), (3, 2), (1, 2)]), path([(0, 0), (2, 0)], arrow: true), path([(0, 0), (1, 2)], tint: Tint.orange, arrow: true), words('4', 1.5, 1, bold: true)], minX: -.3, maxX: 3.6, minY: -.3, maxY: 2.6, left: 6, right: 150, top: 14, bottom: 124),
    ...plotMarks([path([(0, 0), (3, 1.5)], arrow: true), path([(0, 0), (1.6, .8)], tint: Tint.orange, arrow: true, width: 3), words('no area', 1.6, 1.9)], minX: -.3, maxX: 3.6, minY: -.3, maxY: 2.6, left: 190, right: 334, top: 14, bottom: 124),
  ]),
  '9.4:undo': Figure(r'$A$ leads from $x$ to $y$, and $A^{-1}$ leads back. Together they change nothing.', 78, graphMarks(const {
    'x': Node(r'$x$', 80, 38, width: 60, height: 36, tint: Tint.blue, fill: .14, size: 15), 'y': Node(r'$y$', 270, 38, width: 60, height: 36, tint: Tint.orange, fill: .14, size: 15),
  }, const [Link('x', 'y', label: r'$A$', bend: -9), Link('y', 'x', label: r'$A^{-1}$', bend: -9, side: Side.below)])),
  '9.6:shoes': Figure('What was put on last comes off first. In the same way the inverse of a product turns the order round.', 112, [
    ...chainMarks(const [(r'$B$: socks on', ''), (r'$A$: shoes on', '')], top: 4, left: 50, right: 300), const Stroke([(306, 23), (330, 23), (330, 89), (306, 89)], arrow: true),
    ...graphMarks(const {'a': Node(r'$A^{-1}$: shoes off', 243, 89, look: Look.box, width: 113, height: 38, tint: Tint.orange, fill: .14, bold: true), 'b': Node(r'$B^{-1}$: socks off', 106, 89, look: Look.box, width: 113, height: 38, tint: Tint.orange, fill: .14, bold: true)}, const [Link('a', 'b')]),
  ]),
  '10.3:cases': Figure('What is left of the plane: everything, a line or only the zero point.', 116, [
    for (final (i, name) in const ['rank 2', 'rank 1', 'rank 0'].indexed) if (i * 119.0 case final x) ...[
      Box(x + 1, 1, 110, 84, tint: Tint.soft, fill: 0, radius: 4), if (i == 0) Box(x + 1, 1, 110, 84, tint: Tint.blue, fill: .25, radius: 4, line: false),
      if (i == 1) Stroke([(x + 12, 76), (x + 100, 10)], tint: Tint.blue, width: 3), Oval(x + 56, 43, 4, 4, tint: i == 2 ? Tint.blue : Tint.text, fill: 1, line: false), Note(name, x + 56, 88, side: Side.below, bold: true),
    ],
  ]),
  '10.5:narrow': Figure('The narrow space in the middle lets only one direction through. The rest is lost for ever.', 92, [
    for (final (i, n) in const [3, 1, 3].indexed) ...[
      for (var k = 0; k < n; k++) Box(20 + i * 125, 6 + (n == 1 ? 20 : k * 20), 60, 17, tint: i == 1 ? Tint.orange : Tint.blue, fill: i == 2 && k != 1 ? 0 : .28, radius: 3),
      Note('\$\\mathbb{R}^{$n}\$', 50 + i * 125, 68, side: Side.below), if (i < 2) Stroke([(86 + i * 125, 34.5), (139 + i * 125, 34.5)], arrow: true, width: 2),
    ],
    const Note(r'$f$', 112, 32, side: Side.above), const Note(r'$g$', 238, 32, side: Side.above),
  ]),
  '10.6:rowStep': Figure('Second row minus two times the first row. Below the first pivot there is now a 0.', 66, [
    ...matrixMarks(const [['1', '1', '1'], ['2', '3', '1']], 14, 32, marked: const {(1, 0)}, tint: Tint.orange), const Stroke([(128, 32), (218, 32)], arrow: true), const Note(r'II $-\ 2\cdot$ I', 173, 32, side: Side.above),
    ...matrixMarks(const [['1', '1', '1'], ['0', '1', '−1']], 232, 32, marked: const {(1, 0)}, tint: Tint.blue),
  ]),
};

/// A bow from 0 up to 1 and back.
double _arch(double t) => 4 * t * (1 - t);

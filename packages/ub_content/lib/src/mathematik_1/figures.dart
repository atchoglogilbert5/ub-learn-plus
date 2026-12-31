import 'dart:math' as math;
import '../figure.dart';
import '../figure_kinds.dart';

final complexPlane = plot(r'The number $z=a+bi$ is a point. $|z|$ is its distance from 0, and $\bar{z}$ is its mirror image.', [
  guide(4, 3, onX: 'a', onY: 'b'), path([(0, 0), (4, 3)], arrow: true), path([(0, 0), (4, -3)], tint: Tint.orange, arrow: true),
  dot(4, 3, label: r'$z=a+bi$', side: Side.right, tint: Tint.blue), dot(4, -3, label: r'$\bar{z}=a-bi$', side: Side.right, tint: Tint.orange), words(r'$|z|$', 1.7, 1.7, side: Side.above),
], minX: -1.5, maxX: 7, minY: -3.6, maxY: 4, x: 'Re', y: 'Im', left: 10, height: 210, under: 10);

List<Mark> _pair(double x, double y, String name, {bool left = false, bool middle = false, bool right = false, bool outside = false}) {
  final a = Oval(x - 20, y, 34, 26), b = Oval(x + 20, y, 34, 26);
  return [
    if (outside) Overlap(const [], frame: Box(x - 66, y - 32, 132, 64), outside: [a]),
    if (left) Overlap([a], outside: [b]), if (middle) Overlap([a, b]), if (right) Overlap([b], outside: [a]),
    Box(x - 66, y - 32, 132, 64, tint: Tint.soft), a, if (!outside) b,
    Note('A', x - (outside ? 20 : 38), y, size: 12), if (!outside) Note('B', x + 38, y, size: 12),
    Note(name, x, y + 32, side: Side.below, size: 13, gap: 4),
  ];
}

List<Mark> _small(double x, String name, Map<String, Node> nodes, List<Link> links) => [
  ...graphMarks(nodes, links), Note(name, x, 104, side: Side.below, size: 12, gap: 0),
];

/// A map above and its matrix below. The arrows down turn vectors into coordinates.
Figure coordinateSquare(String caption, List<String> corners, String map, String matrix, String left, String right, {bool back = false}) => Figure(caption, 124, [
  ...graphMarks({
    for (final (i, name) in corners.indexed) '$i': Node(name, i.isEven ? 118 : 246, i < 2 ? 18 : 104, look: Look.box, tint: i < 2 ? Tint.blue : Tint.orange, fill: .12),
  }, [
    Link('0', '1', label: map), Link('2', '3', label: matrix, side: Side.below),
    back ? Link('2', '0', label: left, side: Side.left) : Link('0', '2', label: left, side: Side.left), back ? Link('3', '1', label: right, side: Side.right) : Link('1', '3', label: right, side: Side.right),
  ]),
]);

/// The drawings of Mathematics I, by the block behind which they stand.
final Map<String, Figure> mathsFigures = {
  '1.1:t1': chain(r'Negation.', [(r'1', ''), (r'0', ''), (r'1', '')], size: 11),
  '1.1:t2': chain(r'Conjunction.', [(r'1 and 0', ''), (r'0', '')], size: 11),
  '1.1:t4': chain(r'Implication.', [(r'A = 1', ''), (r'B = 0', ''), (r'False', '')], size: 11),
  '1.1:t5': chain(r'Biconditional.', [(r'0 and 0', ''), (r'Match', ''), (r'True', '')], size: 11),
  '1.1:t6': chain(r'Truth table.', [(r'00, 01', ''), (r'10, 11', ''), (r'4 rows', '')], size: 11),
  '1.2:t3': chain(r'Modus tollens.', [(r'No wet road', ''), (r'No rain', '')], size: 11),
  '1.3:t1': chain(r'Counterexample.', [(r'All odd?', ''), (r'Test 6', ''), (r'Fails', '')], size: 11),
  '1.3:t2': chain(r'Parity.', [(r'2k', ''), (r'Even', ''), (r'2k + 1 odd', '')], size: 11),
  '1.3:t3': chain(r'Prime number.', [(r'15', ''), (r'3 × 5', ''), (r'Composite', '')], size: 11),
  '1.5:t0': chain(r'Predicate.', [(r'Lid a', ''), (r'Fits?', ''), (r'Pot b', '')], size: 11),
  '1.5:t3': chain(r'Quantifier negation.', [(r'Not all', ''), (r'Some fail', '')], size: 11),
  '2.1:t1': chain(r'Subset.', [(r'{1}', ''), (r'{1,2}', '')], size: 11),
  '2.1:t3': chain(r'Intersection.', [(r'{1,2} ∩ {2,3}', ''), (r'{2}', '')], size: 11),
  '2.1:t4': chain(r'Complement.', [(r'M = {1,2,3}', ''), (r'Remove {2}', ''), (r'{1,3}', '')], size: 11),
  '2.2:t0': chain(r'Negation of comparisons.', [(r'Not ≥', ''), (r'Strictly <', '')], size: 11),
  '2.3:t1': chain(r'Disjoint sets.', [(r'{1,3} ∩ {2}', ''), (r'∅', '')], size: 11),
  '2.3:t2': chain(r'Set difference.', [(r'{1,2} minus {2}', ''), (r'{1}', '')], size: 11),
  '2.5:t3': chain(r'Surjectivity.', [(r'Integers', ''), (r'Double', ''), (r'Odds missing', '')], size: 11),
  '2.5:t5': chain(r'Bijectivity.', [(r'Real y', ''), (r'Half of y', ''), (r'Double to y', '')], size: 11),
  '2.6:t0': chain(r'Composition.', [(r'x', ''), (r'f(x)', ''), (r'g(f(x))', '')], size: 11),
  '3.1:t1': chain(r'Reflexivity.', [(r'1 → 1', ''), (r'2 → 2', '')], size: 11),
  '3.1:t2': chain(r'Symmetry.', [(r'1 → 2', ''), (r'2 → 1', '')], size: 11),
  '3.1:t3': chain(r'Transitivity.', [(r'1 → 2 → 3', ''), (r'Need 1 → 3', '')], size: 11),
  '3.2:t0': chain(r'Divisibility.', [(r'12', ''), (r'3 × 4', '')], size: 11),
  '3.2:t1': chain(r'Congruence.', [(r'2, 5, 8', ''), (r'Remainder 2', '')], size: 11),
  '3.2:t3': chain(r'Equivalence class.', [(r'0, 3, 6', ''), (r'Class of 0', '')], size: 11),
  '3.3:t3': chain(r'Induction step.', [(r'Old sum', ''), (r'Next term', ''), (r'New sum', '')], size: 11),
  '3.5:t1': chain(r'Comparability.', [(r'(1,2) vs (2,1)', ''), (r'Opposite signs', ''), (r'No order', '')], size: 11),
  '3.6:t0': chain(r'Induction for inequalities.', [(r'Old bound', ''), (r'Scale', ''), (r'New target', '')], size: 11),
  '4.1:t0': chain(r'Recurrence.', [(r'1', ''), (r'3', ''), (r'9', '')], size: 11),
  '4.1:t2': chain(r'Geometric sequence.', [(r'Start a', ''), (r'aq', ''), (r'aq²', '')], size: 11),
  '4.2:t0': chain(r'Cardinality.', [(r'1, 2, 3', ''), (r'Double', ''), (r'2, 4, 6', '')], size: 11),
  '4.2:t1': chain(r'Countable infinity.', [(r'0, 1, −1', ''), (r'2, −2', ''), (r'3, −3, …', '')], size: 11),
  '4.3:t3': chain(r'Two-step induction.', [(r'Cases 0,1', ''), (r'Cases k,k+1', ''), (r'Case k+2', '')], size: 11),
  '4.5:t0': chain(r'Finite support.', [(r'1, 0, 1, 0, …', ''), (r'Positions 1,3', '')], size: 11),
  '5.1:t1': chain(r'Closure.', [(r'Two integers', ''), (r'Add', ''), (r'Integer', '')], size: 11),
  '5.1:t2': chain(r'Associativity.', [(r'(a+b)+c', ''), (r'a+(b+c)', '')], size: 11),
  '5.1:t3': chain(r'Neutral element.', [(r'a + 0', ''), (r'a', ''), (r'0 + a', '')], size: 11),
  '5.2:t2': chain(r'Combination without repetition.', [(r'AB and BA', ''), (r'One pair', '')], size: 11),
  '5.2:t4': chain(r'Combination with repetition.', [(r'3 scoops', ''), (r'2 flavours', ''), (r'4 splits', '')], size: 11),
  '5.3:t0': chain(r'Subgroup.', [(r'Even integers', ''), (r'Subtract', ''), (r'Even integer', '')], size: 11),
  '5.4:t0': chain(r'Ring.', [(r'Additive group', ''), (r'Product laws', ''), (r'Ring', '')], size: 11),
  '5.4:t4': chain(r'Additive identity.', [(r'a + 0', ''), (r'a', '')], size: 11),
  '5.4:t5': chain(r'Additive inverse.', [(r'a + (−a)', ''), (r'0', '')], size: 11),
  '5.4:t6': chain(r'Multiplicative identity.', [(r'1 · a', ''), (r'a', ''), (r'a · 1', '')], size: 11),
  '5.6:t1': chain(r'Ordered selection.', [(r'10 digits', ''), (r'9 left', ''), (r'8 left', '')], size: 11),
  '5.7:t0': chain(r'Unlabelled groups.', [(r'A then B', ''), (r'B then A', ''), (r'Same split', '')], size: 11),
  '6.1:t0': chain(r'Partition.', [(r'{a,b,c}', ''), (r'{a,b} and {c}', '')], size: 11),
  '6.1:t1': chain(r'Stirling numbers of the second kind.', [(r'3 objects', ''), (r'2 groups', ''), (r'3 partitions', '')], size: 11),
  '6.3:t0': chain(r'Stirling recurrence.', [(r'New object', ''), (r'Alone or joins', '')], size: 11),
  '6.4:t0': chain(r'Inclusion–exclusion.', [(r'Singles', ''), (r'Subtract pairs', ''), (r'Add triple', '')], size: 11),
  '6.6:t1': chain(r'Binary system.', [(r'101', ''), (r'4 + 0 + 1', ''), (r'5', '')], size: 11),
  '6.6:t2': chain(r'Ternary system.', [(r'12', ''), (r'3 + 2', ''), (r'5', '')], size: 11),
  '6.6:t3': chain(r'Base five.', [(r'10', ''), (r'1 × 5', ''), (r'5', '')], size: 11),
  '7.1:t1': chain(r'Complex conjugate.', [(r'3 + 4i', ''), (r'3 − 4i', '')], size: 11),
  '7.1:t6': chain(r'Polar coordinates.', [(r'Radius r', ''), (r'Multiply by z', ''), (r'Scale by modulus', '')], size: 11),
  '7.1:t11': chain(r'Linear factors.', [(r'Roots u,v', ''), (r'(x−u)(x−v)', '')], size: 11),
  '7.2:t1': chain(r'Subspace.', [(r'Two members', ''), (r'Scale and add', ''), (r'Still inside', '')], size: 11),
  '7.2:t5': chain(r'Linear combination.', [(r'Scale u', ''), (r'Include 2v', ''), (r'u + 2v', '')], size: 11),
  '7.2:t8': chain(r'Dimension.', [(r'Two free values', ''), (r'Two vectors', ''), (r'Dimension 2', '')], size: 11),
  '7.3:t0': chain(r'Complex roots.', [(r'Cube roots', ''), (r'Full turn ÷ 3', ''), (r'120° apart', '')], size: 11),
  '7.4:t4': chain(r'Basis extension.', [(r'Line', ''), (r'Plane', ''), (r'Space', '')], size: 11),
  '8.1:t0': chain(r'Polynomial space.', [(r'2 + 3x²', ''), (r'(2,0,3)', '')], size: 11),
  '8.2:t0': chain(r'Linear map.', [(r'Scale and add', ''), (r'Apply map', ''), (r'Same result', '')], size: 11),
  '8.2:t3': chain(r'Image.', [(r'All inputs', ''), (r'Apply f', ''), (r'Image', '')], size: 11),
  '8.3:t0': chain(r'Intersection of subspaces.', [(r'Constraints U', ''), (r'Also V', ''), (r'Intersection', '')], size: 11),
  '8.4:t0': chain(r'Zero-vector test.', [(r'Zero', ''), (r'Shift', ''), (r'Nonzero', '')], size: 11),
  '8.5:t0': chain(r'Isomorphism.', [(r'Input basis', ''), (r'Isomorphism', ''), (r'Output basis', '')], size: 11),
  '8.6:t0': chain(r'Standard matrix.', [(r'3 inputs', ''), (r'2 outputs', ''), (r'2 × 3', '')], size: 11),
  '8.6:t1': chain(r'Matrix product.', [(r'2 × 3 times 3 × 4', ''), (r'2 × 4', '')], size: 11),
  '8.8:t1': chain(r'Scalar multiplication.', [(r'Entry −3', ''), (r'Times 2', ''), (r'Entry −6', '')], size: 11),
  '9.4:t0': chain(r'Identity matrix.', [(r'Vector u', ''), (r'Apply I', ''), (r'Same u', '')], size: 11),
  '9.4:t2': chain(r'Determinant.', [(r'Area 1', ''), (r'Scale by 3', ''), (r'Area 3', '')], size: 11),
  '9.4:t4': chain(r'Inverse matrix.', [(r'Vector u', ''), (r'Apply A', ''), (r'Undo with A⁻¹', '')], size: 11),
  '9.4:t13': chain(r'Change-of-basis matrix.', [(r'First vector', ''), (r'Column one', '')], size: 11),
  '9.4:t17': chain(r'Coordinates of a vector in a basis.', [(r'2 times b₁', ''), (r'Add 3 times b₂', ''), (r'Weights (2,3)', '')], size: 11),
  '7.1:t0': complexPlane,
  '9.4:t10': grid('The diagonal entries swap places. The other two change sign.', [
    ['a   b', 'd   −b'], ['c   d', '−c   a'],
  ], columns: ['Original', 'Before division']),

  '1.2:t0': grid('A wet street alone cannot prove that it rained.', [
    ['Rain', 'Wet street', 'Yes'],
    ['No rain', 'Wet street', 'Yes'],
    ['Rain', 'Dry street', 'No'],
  ], columns: ['Weather', 'Observation', 'Fits the rule?'], marked: {(1, 0), (1, 1)}),
  '1.2:t2': chain('The contrapositive uses the same rule in reverse with both parts negated.', [
    ('Dry street', 'Not wet'), ('No rain', 'Rain ruled out'),
  ]),
  '1.5:t2': quantifierOrder(r'Left: each $b$ may have its own $a$. Right: one and the same $a$ must fit every $b$.', r'$\forall b\,\exists a$', r'$\exists a\,\forall b$', from: 'b', to: 'a'),
  '2.1:t2': Figure('The coloured part belongs to the new set.', 186, [
    ..._pair(84, 34, r'$A\cup B$', left: true, middle: true, right: true), ..._pair(266, 34, r'$A\cap B$', middle: true),
    ..._pair(84, 128, r'$A\setminus B$', left: true), ..._pair(266, 128, r'$A^{c}=M\setminus A$', outside: true),
  ]),
  '2.3:t0': Figure('Left: x lies in both sets. Right: the sets have no common element.', 98, const [
    Overlap([Oval(66, 36, 46, 34), Oval(118, 36, 46, 34)]), Oval(66, 36, 46, 34), Oval(118, 36, 46, 34), Note('A', 42, 36), Note('B', 142, 36),
    Oval(92, 44, 3.5, 3.5, fill: 1, line: false), Note('x', 92, 32), Oval(222, 36, 40, 34), Oval(308, 36, 40, 34), Note('A', 222, 36), Note('B', 308, 36),
    Note(r'$A\cap B\ne\emptyset$', 92, 70, side: Side.below, size: 13), Note(r'$A\cap B=\emptyset$', 265, 70, side: Side.below, size: 13),
  ]),
  '2.4:t0': Figure(r'All subsets of $\{a,b,c\}$: $2^{3}=8$. A line leads from a set to a larger one.', 186, graphMarks(const {
    '0': Node(r'$\emptyset$', 175, 172, look: Look.plain), 'a': Node(r'$\{a\}$', 75, 120, look: Look.plain), 'b': Node(r'$\{b\}$', 175, 120, look: Look.plain), 'c': Node(r'$\{c\}$', 275, 120, look: Look.plain),
    'ab': Node(r'$\{a,b\}$', 75, 66, look: Look.plain), 'ac': Node(r'$\{a,c\}$', 175, 66, look: Look.plain), 'bc': Node(r'$\{b,c\}$', 275, 66, look: Look.plain), 'abc': Node(r'$\{a,b,c\}$', 175, 14, look: Look.plain),
  }, [for (final (from, to) in const [('0', 'a'), ('0', 'b'), ('0', 'c'), ('a', 'ab'), ('a', 'ac'), ('b', 'ab'), ('b', 'bc'), ('c', 'ac'), ('c', 'bc'), ('ab', 'abc'), ('ac', 'abc'), ('bc', 'abc')])
    Link(from, to, arrow: false, tint: Tint.blue)])),
  '2.5:t1': Figure('Injective: no output is hit twice. Surjective: none is missed. Bijective: both.', 142, [
    for (final (i, (name, from, to, arrows, missed)) in const [
      ('injective', ['1', '2'], ['a', 'b', 'c'], [(0, 0), (1, 2)], {1}), ('surjective', ['1', '2', '3'], ['a', 'b'], [(0, 0), (1, 1), (2, 1)], <int>{}), ('bijective', ['1', '2', '3'], ['a', 'b', 'c'], [(0, 1), (1, 0), (2, 2)], <int>{})].indexed) ...[
      ...mappingMarks(from, to, arrows, left: 1 + i * 121, width: 106, top: 20, height: 118, rx: 21, missed: missed), Note(name, 54 + i * 121, 1, side: Side.below, size: 12, gap: 0, bold: true),
    ],
  ]),
  '2.6:example0': Figure(r'First $f$, then $g$: the 3 becomes 4 and then 8.', 142, [
    for (final (x, name) in const [(40.0, 'A'), (175.0, 'B'), (310.0, 'C')]) ...[Oval(x, 80, 30, 58, tint: Tint.soft), Note(name, x, 21, side: Side.above, size: 12, bold: true, gap: 2)],
    for (final (i, y) in const [48.0, 80.0, 112.0].indexed) ...[
      Note('${i + 1}', 40, y), Note('${i + 2}', 175, y), Note('${2 * i + 4}', 310, y),
      Stroke([(54, y), (161, y)], tint: i == 2 ? Tint.orange : Tint.blue, arrow: true, width: i == 2 ? 2.2 : 1.4), Stroke([(189, y), (296, y)], tint: i == 2 ? Tint.orange : Tint.blue, arrow: true, width: i == 2 ? 2.2 : 1.4),
    ],
    const Note(r'$f(x)=x+1$', 107, 44, side: Side.above, size: 12), const Note(r'$g(x)=2x$', 243, 44, side: Side.above, size: 12),
  ]),
  '3.1:t0': Figure('An arrow from x to y means xRy. The dashed arrow must exist, too.', 122, [
    ..._small(40, 'reflexive', const {'a': Node('a', 40, 34, width: 26), 'b': Node('b', 40, 80, width: 26)}, const [Link('a', 'a', side: Side.right), Link('b', 'b', side: Side.right)]),
    ..._small(125, 'symmetric', const {'a': Node('a', 125, 26, width: 26), 'b': Node('b', 125, 82, width: 26)}, const [Link('a', 'b', bend: 7), Link('b', 'a', bend: 7)]),
    ..._small(210, 'antisymmetric', const {'a': Node('a', 210, 26, width: 26), 'b': Node('b', 210, 82, width: 26)}, const [Link('a', 'b')]),
    ..._small(302, 'transitive', const {'a': Node('a', 270, 82, width: 26), 'b': Node('b', 302, 26, width: 26), 'c': Node('c', 334, 82, width: 26)}, const [Link('a', 'b'), Link('b', 'c'), Link('a', 'c', dashed: true, tint: Tint.orange)]),
  ]),
  '3.2:example0': Figure('Modulo 3 every integer lies in exactly one of three classes.', 128, [
    for (final (i, (name, numbers, tint)) in const [('[0]', '−6   −3\n0\n3   6', Tint.soft), ('[1]', '−5   −2\n1\n4   7', Tint.blue), ('[2]', '−4   −1\n2\n5   8', Tint.soft)].indexed) ...[
      Box(1 + i * 119, 22, 110, 104, tint: tint, fill: .12, radius: 22), Note(numbers, 56 + i * 119, 74, size: 14), Note(name, 56 + i * 119, 20, side: Side.above, gap: 2, bold: true),
    ],
  ]),
  '3.3:t0': Figure('The first one falls, and each one knocks over the next. So all of them fall.', 104, [
    const Stroke([(6, 78), (344, 78)], tint: Tint.soft, width: 1.2),
    for (final (i, turn) in const [58.0, 46.0, 33.0, 19.0, 6.0, 0.0, 0.0].indexed) if (turn * math.pi / 180 case final a) if (52.0 + i * 42 case final x) ...[
      Area([(x, 78), (x - 9 * math.cos(a), 78 - 9 * math.sin(a)), (x - 9 * math.cos(a) + 56 * math.sin(a), 78 - 9 * math.sin(a) - 56 * math.cos(a)), (x + 56 * math.sin(a), 78 - 56 * math.cos(a))], tint: i == 0 ? Tint.orange : Tint.blue, fill: .85),
      Note(i == 6 ? '…' : '${i + 1}', x - 4, 80, side: Side.below, size: 12),
    ],
    const Stroke([(8, 34), (40, 34)], tint: Tint.orange, width: 2, arrow: true),
  ]),
  '3.4:t0': Figure('A way upwards means “divides”. There is none between 4 and 6: neither divides the other.', 186, graphMarks(const {
    '1': Node('1', 175, 168, tint: Tint.blue, fill: .12), '2': Node('2', 125, 118, tint: Tint.blue, fill: .12), '3': Node('3', 225, 118, tint: Tint.blue, fill: .12),
    '4': Node('4', 75, 68, tint: Tint.orange, fill: .2), '6': Node('6', 175, 68, tint: Tint.orange, fill: .2), '12': Node('12', 125, 18, tint: Tint.blue, fill: .12),
  }, [for (final (from, to) in const [('1', '2'), ('1', '3'), ('2', '4'), ('2', '6'), ('3', '6'), ('4', '12'), ('6', '12')]) Link(from, to, arrow: false)])),
  '3.5:t0': plot(r'Everything in the blue area is $\ge(1,2)$. The point $(4,1)$ is neither larger nor smaller.', [
    area([(1, 2), (1, 6), (6.4, 6), (6.4, 2)]), path([(1, 6), (1, 2), (6.4, 2)], width: 1.4),
    dot(1, 2, label: r'$(1,2)$', side: Side.belowRight), dot(3, 5, label: r'$(3,5)$', side: Side.right, tint: Tint.blue), dot(4, 1, label: r'$(4,1)$', side: Side.right, tint: Tint.orange),
  ], maxX: 7, maxY: 6.4, height: 190, left: 24, under: 14),
  '4.1:example0': Figure('Each term comes from the one before: add 2.', 56, graphMarks({
    for (final (i, value) in const ['3', '5', '7', '9'].indexed) '$i': Node(value, 30 + i * 84, 34, tint: Tint.blue, fill: .14, width: 38), '4': const Node('…', 342, 34, look: Look.plain, width: 14),
  }, const [Link('0', '1', label: '+2'), Link('1', '2', label: '+2'), Link('2', '3', label: '+2'), Link('3', '4')])),
  '4.2:example0': Figure('Every integer gets its own number in the list. So there are countably many.', 92, [
    const Note('Place', 54, 16, side: Side.left, size: 12), const Note('Integer', 54, 74, side: Side.left, size: 12),
    for (final (i, value) in const ['0', '1', '−1', '2', '−2', '3', '…'].indexed) if (74.0 + i * 43 case final x) ...[
      Note(i == 6 ? '…' : '$i', x, 16), if (i < 6) Stroke([(x, 28), (x, 58)], tint: Tint.blue, arrow: true), if (i < 6) Box(x - 17, 62, 34, 26, tint: Tint.blue, fill: .14), Note(value, x, 75),
    ],
  ]),
  '4.3:t0': Figure('The side of each new square is the sum of the two before it.', 164, [
    for (final (x, y, side, tint) in const [(0, 0, 8, Tint.blue), (8, 0, 5, Tint.orange), (10, 5, 3, Tint.teal), (8, 6, 2, Tint.blue), (8, 5, 1, Tint.orange), (9, 5, 1, Tint.teal)]) ...[
      Box(46 + x * 20 + 1, 2 + y * 20 + 1, side * 20 - 2, side * 20 - 2, tint: tint, fill: .2, radius: 2), Note('$side', 46 + (x + side / 2) * 20, 2 + (y + side / 2) * 20, size: side > 2 ? 15 : 12),
    ],
  ]),
  '4.4:t0': Figure(r'The set $\{a,b\}$ has 2 elements, its power set has 4. Two subsets are always missed.', 146,
    mappingMarks(const [r'$a$', r'$b$'], const [r'$\emptyset$', r'$\{a\}$', r'$\{b\}$', r'$\{a,b\}$'], const [(0, 1), (1, 2)], left: 55, width: 240, top: 20, height: 124, rx: 42, reach: 24, fromName: 'A', toName: r'$P(A)$', missed: const {0, 3})),
  '4.5:example0': plot('Only the inputs 2 and 9 have a value other than 0. They form the support.', [
    for (var n = 0; n <= 11; n++) if (n == 2 || n == 9) ...[path([(n * 1.0, 0), (n * 1.0, 5)], tint: Tint.orange), dot(n * 1.0, 5, tint: Tint.orange), words('$n', n * 1.0, 0, side: Side.below)] else dot(n * 1.0, 0, tint: Tint.blue),
    words('5', 0, 5, side: Side.left),
  ], minX: -.6, maxX: 12, maxY: 6, x: 'n', y: 'f(n)', left: 30, height: 150),
  '5.1:t4': Figure('In the integers with +, the inverse −7 leads back to the neutral element 0.', 78, [
    const Stroke([(10, 50), (340, 50)], tint: Tint.soft, arrow: true, width: 1.2),
    for (final (x, name) in const [(80.0, '0'), (270.0, '7')]) ...[Oval(x, 50, 4.5, 4.5, tint: Tint.text, fill: 1, line: false), Note(name, x, 54, side: Side.below)],
    Stroke([for (var i = 0; i <= 40; i++) (82 + i * 4.6, 42 - 22 * math.sin(i * math.pi / 40))], tint: Tint.blue, arrow: true, width: 1.8), const Note('+7', 175, 18, side: Side.above, gap: 1),
    const Stroke([(262, 60), (88, 60)], tint: Tint.orange, arrow: true, width: 1.8), const Note('−7', 175, 60, side: Side.below, gap: 1),
  ]),
  '5.2:t0': Figure('Four objects in three boxes: at least one box holds two.', 62, [
    for (var i = 0; i < 3; i++) ...[
      Stroke([(40 + i * 95, 10), (40 + i * 95, 56), (120 + i * 95, 56), (120 + i * 95, 10)], width: 2),
      for (var j = 0; j < (i == 1 ? 2 : 1); j++) Oval(80 + i * 95 + (i == 1 ? j * 28 - 14 : 0), 42, 11, 11, tint: i == 1 ? Tint.orange : Tint.blue, fill: .9, line: false),
    ],
  ]),
  '5.3:example0': Figure('The difference of two even numbers is even again, so nothing leads out.', 48, [
    const Stroke([(4, 18), (346, 18)], tint: Tint.soft, width: 1.2),
    for (var n = -6; n <= 6; n++) ...[Oval(175 + n * 26, 18, 5, 5, tint: n.isEven ? Tint.blue : Tint.soft, fill: n.isEven ? 1 : .25, line: false), if (n.isEven) Note(n < 0 ? '−${-n}' : '$n', 175 + n * 26, 24, side: Side.below, size: 12)],
  ]),
  '5.4:t12': Figure(r'Modulo 6: 1 and 5 (blue) are units. 2, 3 and 4 (orange) are zero divisors, since $2\cdot 3=0$ and $4\cdot 3=0$.', 164, [
    const Oval(175, 82, 60, 60, tint: Tint.soft),
    for (var n = 0; n < 6; n++) if (n * math.pi / 3 case final a) ...Node('$n', 175 + 60 * math.sin(a), 82 - 60 * math.cos(a), tint: n == 0 ? Tint.soft : n == 1 || n == 5 ? Tint.blue : Tint.orange, fill: 1, width: 32, bold: true).marks,
  ]),
  '5.6:t0': Figure(r'Ten digits are possible at each place: $10\cdot 10\cdot 10\cdot 10=10^{4}$ PINs.', 62, [
    for (var i = 0; i < 4; i++) ...[Box(27 + i * 78, 4, 52, 34, tint: Tint.blue, fill: .14), Note('0–9', 53 + i * 78, 21, bold: true), if (i < 3) Note(r'$\cdot$', 92 + i * 78, 21, size: 18), Note('10', 53 + i * 78, 38, side: Side.below, size: 12, gap: 4)],
  ]),
  '5.7:example0': Figure('One team of three out of eight. Only who is in it counts, not the order.', 48, [
    for (var i = 0; i < 8; i++) if (28.0 + i * 42 case final x) if (const {1, 4, 6}.contains(i)) ...[
      Oval(x, 13, 7, 7, tint: Tint.orange, fill: .95, line: false), Area([(x - 13, 44), (x - 9, 25), (x + 9, 25), (x + 13, 44)], tint: Tint.orange, fill: .95),
    ] else ...[Oval(x, 13, 7, 7, tint: Tint.soft, fill: .5, line: false), Area([(x - 13, 44), (x - 9, 25), (x + 9, 25), (x + 13, 44)], tint: Tint.soft, fill: .5)],
  ]),
  '6.1:example0': Figure(r'The three ways to split $\{a,b,c\}$ into two blocks, so $S(3,2)=3$.', 62, [
    for (final (i, (one, two, three)) in const [('a', 'b', 'c'), ('b', 'a', 'c'), ('c', 'a', 'b')].indexed) if (i * 119.0 case final x) ...[
      Box(x + 1, 1, 110, 60, tint: Tint.soft, radius: 10), Oval(x + 26, 31, 16, 16, tint: Tint.orange, fill: .2), Note(one, x + 26, 31), Oval(x + 75, 31, 29, 16, tint: Tint.blue, fill: .2), Note(two, x + 63, 31), Note(three, x + 87, 31),
    ],
  ]),
  '6.3:example0': Figure(r'The object d has two possibilities: $S(4,2)=1+2\cdot 3=7$.', 138, [
    ...graphMarks(const {
      'd': Node('Where does d go?', 175, 18, look: Look.box, bold: true),
      'a': Node('d alone', 85, 72, look: Look.box, width: 130, tint: Tint.orange, fill: .15), 'j': Node('d joins a block', 265, 72, look: Look.box, width: 130, tint: Tint.blue, fill: .15),
    }, const [Link('d', 'a'), Link('d', 'j')]),
    const Note('a, b, c form\nthe other block:\n1 way', 85, 86, side: Side.below, size: 12), const Note('3 ways to split a, b, c,\nthen 2 blocks for d:\n6 ways', 265, 86, side: Side.below, size: 12),
  ]),
  '6.4:example0': Figure(r'$18+12-5=25$ students know at least one language. The 5 in the middle would count twice.', 142, const [
    Box(1, 1, 348, 140, tint: Tint.soft), Oval(138, 74, 76, 50, tint: Tint.blue, fill: .18), Oval(226, 74, 66, 50, tint: Tint.orange, fill: .18),
    Note('Java 18', 120, 14, size: 12, bold: true), Note('Python 12', 246, 14, size: 12, bold: true), Note('13', 108, 74, size: 15), Note('5', 187, 74, size: 15), Note('7', 254, 74, size: 15), Note('5 neither', 320, 126, size: 12),
  ]),
  '6.5:t0': Figure('Left: nobody stays in place, a derangement. Right: 1 stays in place, a fixed point.', 116, [
    ...graphMarks(const {'1': Node('1', 88, 20, tint: Tint.blue, fill: .14), '2': Node('2', 134, 94, tint: Tint.blue, fill: .14), '3': Node('3', 42, 94, tint: Tint.blue, fill: .14)}, const [Link('1', '2', bend: -7), Link('2', '3', bend: -7), Link('3', '1', bend: -7)]),
    ...graphMarks(const {'1': Node('1', 262, 28, tint: Tint.orange, fill: .2), '2': Node('2', 306, 94, tint: Tint.blue, fill: .14), '3': Node('3', 218, 94, tint: Tint.blue, fill: .14)}, const [Link('1', '1', side: Side.right), Link('2', '3', bend: 7), Link('3', '2', bend: 7)]),
  ]),
  '7.2:example0': plot('The blue line goes through 0 and is a subspace. The orange one misses 0 and is none.', [
    path([(-1.4, -2.8), (2.1, 4.2)], label: r'$(t,2t)$', side: Side.right), path([(-2.9, -2.8), (.6, 4.2)], tint: Tint.orange), dot(0, 0), words('0', 0, 0, side: Side.belowRight),
  ], minX: -5, maxX: 5, minY: -3, maxY: 4.4, left: 10, right: 330, height: 180, under: 8),
  '7.3:example0': plot(r'$i$ and $-i$ lie on the unit circle, a quarter turn from the real axis.', [
    path([for (var i = 0; i <= 72; i++) (math.cos(i * math.pi / 36), math.sin(i * math.pi / 36))], tint: Tint.soft, width: 1.4),
    dot(0, 1, label: r'$i$', tint: Tint.blue), dot(0, -1, label: r'$-i$', side: Side.belowRight, tint: Tint.blue), dot(1, 0, label: r'$1$', tint: Tint.soft), dot(-1, 0, label: r'$-1$', side: Side.aboveLeft, tint: Tint.soft),
  ], minX: -2.4, maxX: 2.4, minY: -1.35, maxY: 1.35, x: 'Re', y: 'Im', left: 20, right: 320, height: 200, under: 8),
  '7.4:t0': plot(r'Multiples of $v_1$ and $v_2$ added together reach every point of the plane, here $2v_1+v_2$.', [
    path([(0, 0), (4, 1)], tint: Tint.soft, width: 1.3, dashed: true), path([(4, 1), (4.7, 3.4)], tint: Tint.soft, width: 1.3, dashed: true), path([(.7, 2.4), (4.7, 3.4)], tint: Tint.soft, width: 1.3, dashed: true),
    path([(0, 0), (2, .5)], arrow: true, label: r'$v_1$', side: Side.above), path([(0, 0), (.7, 2.4)], tint: Tint.orange, arrow: true, label: r'$v_2$', side: Side.aboveRight),
    path([(0, 0), (4.62, 3.34)], tint: Tint.text, arrow: true, width: 1.6), dot(4.7, 3.4, label: r'$2v_1+v_2$', side: Side.right),
  ], minX: -.6, maxX: 7, minY: -.5, maxY: 3.9, left: 10, height: 190, under: 8),
  '7.5:t0': Figure('Left: two directions, independent. Right: both on one line, so one of them is superfluous.', 128, [
    ...plotMarks([path([(0, 0), (3, .8)], arrow: true, label: r'$v_1$', side: Side.right), path([(0, 0), (1, 2.6)], tint: Tint.orange, arrow: true, label: r'$v_2$', side: Side.right)], maxX: 4, maxY: 3, minX: -.4, minY: -.4, left: 6, right: 150, top: 14, bottom: 124),
    ...plotMarks([path([(0, 0), (3.4, 2.38)], tint: Tint.orange, arrow: true, label: r'$v_2=2v_1$', side: Side.above), path([(0, 0), (1.7, 1.19)], arrow: true, label: r'$v_1$', side: Side.belowRight)], maxX: 4, maxY: 3, minX: -.4, minY: -.4, left: 190, right: 334, top: 14, bottom: 124),
  ]),
  '7.6:t0': plot(r'The point $(3,2)$ is $3e_1+2e_2$, and no other combination gives it.', [
    for (var i = 0; i < 3; i++) path([(i * 1.0, 0), (i + 1.0, 0)], arrow: true), for (var i = 0; i < 2; i++) path([(3, i * 1.0), (3, i + 1.0)], tint: Tint.orange, arrow: true),
    words(r'$3e_1$', 1.5, 0, side: Side.above), words(r'$2e_2$', 3, 1, side: Side.right), dot(3, 2, label: r'$(3,2)$', side: Side.aboveRight),
  ], minX: -.5, maxX: 5, maxY: 2.7, left: 30, right: 320, height: 150, under: 12),
  '8.2:t2': Figure('The kernel is all that becomes 0. The image is all that is reached.', 146, const [
    Oval(80, 82, 66, 62, tint: Tint.soft), Oval(270, 82, 66, 62, tint: Tint.soft), Note('V', 80, 18, side: Side.above, bold: true, gap: 1), Note('W', 270, 18, side: Side.above, bold: true, gap: 1),
    Oval(80, 108, 40, 21, tint: Tint.orange, fill: .22), Note('kernel', 80, 108, size: 12), Oval(268, 90, 46, 40, tint: Tint.blue, fill: .18), Note('image', 278, 72, size: 12),
    Oval(262, 108, 4, 4, tint: Tint.text, fill: 1, line: false), Note('0', 268, 108, side: Side.right, gap: 3),
    Stroke([(121, 98), (255, 106)], tint: Tint.orange, arrow: true), Stroke([(116, 122), (255, 110)], tint: Tint.orange, arrow: true), Stroke([(98, 56), (232, 72)], tint: Tint.blue, arrow: true), Note(r'$f$', 172, 60, side: Side.above),
  ]),
  '8.3:t1': plot(r'$u$ lies in $U$ and $w$ in $W$, but $u+w$ in neither. The union of the two lines is no subspace.', [
    path([(-1, 0), (5, 0)], width: 2.6), path([(0, -.6), (0, 3)], tint: Tint.orange, width: 2.6), words(r'$U$', 5, 0, side: Side.above), words(r'$W$', 0, 3, side: Side.left),
    path([(3, 0), (3, 2)], tint: Tint.soft, width: 1.2, dashed: true), path([(0, 2), (3, 2)], tint: Tint.soft, width: 1.2, dashed: true),
    dot(3, 0, label: r'$u$', side: Side.below, tint: Tint.blue), dot(0, 2, label: r'$w$', side: Side.left, tint: Tint.orange), dot(3, 2, label: r'$u+w$', side: Side.aboveRight),
  ], minX: -1, maxX: 6, minY: -.8, maxY: 3.1, left: 20, height: 170, under: 6, axes: false),
  '8.5:example0': Figure('The map only renames: nothing is lost, and it can be reversed.', 70, graphMarks(const {
    'p': Node(r'$a+bx$', 70, 35, look: Look.box, width: 110, height: 40, tint: Tint.blue, fill: .14, size: 14), 'r': Node(r'$(a,b)$', 280, 35, look: Look.box, width: 110, height: 40, tint: Tint.orange, fill: .14, size: 14),
  }, const [Link('p', 'r', bend: -9, label: 'read off'), Link('r', 'p', bend: -9, label: 'put in', side: Side.below)])),
  '8.6:example0': Figure(r'Where $e_1$ and $e_2$ go is all you need. The new vectors are the columns.', 176, [
    ...plotMarks([path([(0, 0), (1, 0)], arrow: true, label: r'$e_1$', side: Side.below), path([(0, 0), (0, 1)], tint: Tint.orange, arrow: true, label: r'$e_2$', side: Side.left)], minX: -1, maxX: 2, minY: -1.8, maxY: 3.2, left: 4, right: 118, top: 16, bottom: 170),
    const Stroke([(142, 88), (192, 88)], arrow: true, width: 2), const Note(r'$f$', 167, 88, side: Side.above),
    ...plotMarks([path([(0, 0), (1, 3)], arrow: true, label: r'$(1,3)$', side: Side.right), path([(0, 0), (2, -1)], tint: Tint.orange, arrow: true, label: r'$(2,-1)$', side: Side.below)], minX: -.7, maxX: 3, minY: -1.8, maxY: 3.2, left: 212, right: 334, top: 16, bottom: 170),
  ]),
  '8.8:t0': Figure('The inner numbers must agree. The outer ones give the size of the product.', 104, const [
    Box(8, 14, 76, 48, tint: Tint.blue, fill: .16), Note(r'$A$', 46, 38, size: 15), Note(r'$2\times 3$', 46, 62, side: Side.below, size: 14), Note(r'$\cdot$', 101, 38, size: 20),
    Box(118, 4, 98, 68, tint: Tint.orange, fill: .16), Note(r'$B$', 167, 38, size: 15), Note(r'$3\times 4$', 167, 72, side: Side.below, size: 14), Note(r'$=$', 236, 38, size: 16),
    Box(256, 14, 88, 48, tint: Tint.teal, fill: .16), Note(r'$AB$', 300, 38, size: 15), Note(r'$2\times 4$', 300, 62, side: Side.below, size: 14),
  ]),
  '9.2:t0': Figure(r'$B$ acts first although it stands on the right: $(AB)x=A(Bx)$.', 62, graphMarks(const {
    'x': Node(r'$x$', 34, 38, width: 44, tint: Tint.soft, fill: .1, size: 14), 'b': Node(r'$Bx$', 172, 38, width: 50, tint: Tint.blue, fill: .14, size: 14), 'a': Node(r'$ABx$', 314, 38, width: 60, tint: Tint.teal, fill: .14, size: 14),
  }, const [Link('x', 'b', label: r'first $B$'), Link('b', 'a', label: r'then $A$')])),
  '9.4:t16': Figure(r'$P$ leads from the coordinates in $B$ to the standard coordinates, and $P^{-1}$ leads back.', 96, graphMarks(const {
    'b': Node(r'$[u]_B$', 62, 42, width: 84, height: 38, tint: Tint.orange, fill: .14, size: 14, note: 'coordinates in B', side: Side.below),
    'e': Node(r'$u$', 288, 42, width: 84, height: 38, tint: Tint.blue, fill: .14, size: 14, note: 'standard coordinates', side: Side.below),
  }, const [Link('b', 'e', label: r'$P$', bend: 16), Link('e', 'b', label: r'$P^{-1}$', bend: 16)])),
  '9.4:example0': plot(r'The coordinates $(2,3)$ mean: 2 steps along $b_1$ and 3 along $b_2$. That is the point $(5,3)$.', [
    for (var j = 0; j <= 3; j++) path([(j * 1.0, j * 1.0), (j + 2.0, j * 1.0)], tint: Tint.soft, width: .8), for (var i = 0; i <= 2; i++) path([(i * 1.0, 0), (i + 3.0, 3)], tint: Tint.soft, width: .8),
    for (var i = 0; i < 2; i++) path([(i * 1.0, 0), (i + 1.0, 0)], arrow: true), for (var i = 0; i < 3; i++) path([(2.0 + i, i * 1.0), (3.0 + i, i + 1.0)], tint: Tint.orange, arrow: true),
    words(r'$2b_1$', 1, 0, side: Side.below), guide(5, 3, onX: '5', onY: '3'), dot(5, 3, label: r'$(5,3)$', side: Side.right),
  ], minX: -.4, maxX: 7.6, maxY: 3.7, left: 20, height: 180, under: 24),
  '10.1:t0': Figure('Every dimension of U either disappears in the kernel or shows up in the image.', 74, const [
    Box(1, 8, 128, 34, tint: Tint.orange, fill: .22), Note(r'$\dim\ker f$', 65, 25), Box(132, 8, 217, 34, tint: Tint.blue, fill: .18), Note(r'$\dim\operatorname{im} f$', 240, 25),
    Stroke([(2, 48), (2, 54), (348, 54), (348, 48)], tint: Tint.soft), Note(r'$\dim U$', 175, 54, side: Side.below, gap: 3),
  ]),
  '10.2:t0': Figure(r'Two ways with the same goal: directly with $P^{-1}AP$, or via the standard basis.', 146, graphMarks(const {
    'b': Node(r'$[x]_B$', 70, 118, look: Look.box, width: 76, height: 34, tint: Tint.orange, fill: .14, size: 14), 'c': Node(r'$[f(x)]_B$', 280, 118, look: Look.box, width: 76, height: 34, tint: Tint.orange, fill: .14, size: 14),
    's': Node(r'$x$', 70, 24, look: Look.box, width: 76, height: 34, tint: Tint.blue, fill: .14, size: 14), 't': Node(r'$f(x)$', 280, 24, look: Look.box, width: 76, height: 34, tint: Tint.blue, fill: .14, size: 14),
  }, const [Link('b', 's', label: r'$P$', side: Side.left), Link('s', 't', label: r'$A$'), Link('t', 'c', label: r'$P^{-1}$', side: Side.right), Link('b', 'c', label: r'$P^{-1}AP$', side: Side.above, tint: Tint.orange)])),
  '10.3:example0': Figure('Four columns: two with a pivot (rank 2) and two free ones (nullity 2).', 100, [
    for (final (r, row) in const [['1', '*', '0', '*'], ['0', '0', '1', '*'], ['0', '0', '0', '0']].indexed) for (final (c, value) in row.indexed) ...[
      Box(75 + c * 50, 2 + r * 25, 48, 23, tint: c.isEven ? Tint.blue : Tint.soft, fill: c.isEven ? .22 : .08, line: false, radius: 3), Note(value, 99 + c * 50, 13.5 + r * 25, bold: value == '1'),
    ],
    for (var c = 0; c < 4; c++) Note(c.isEven ? 'pivot' : 'free', 99 + c * 50, 77, side: Side.below, size: 12, gap: 4),
  ]),
  '10.5:t0': Figure(r'$f$ first, then $g$: together the matrix $GF$ leads from $\mathbb{R}^{n}$ to $\mathbb{R}^{p}$.', 84, graphMarks(const {
    'n': Node(r'$\mathbb{R}^{n}$', 40, 34, look: Look.box, width: 62, height: 36, tint: Tint.blue, fill: .14, size: 15), 'm': Node(r'$\mathbb{R}^{m}$', 175, 34, look: Look.box, width: 62, height: 36, tint: Tint.soft, fill: .1, size: 15), 'p': Node(r'$\mathbb{R}^{p}$', 310, 34, look: Look.box, width: 62, height: 36, tint: Tint.teal, fill: .14, size: 15),
  }, const [Link('n', 'm', label: r'$F$'), Link('m', 'p', label: r'$G$'), Link('n', 'p', bend: 25, label: r'$GF$', side: Side.below, tint: Tint.orange)])),
  // Lessons whose theory is short: what the picture shows is said in the text or in its example.
  '1.1:t3': Figure('De Morgan: only the part in both is missing on the left. On the right everything in A or B is missing.', 92, [
    ...pairMarks(84, 34, r'$\neg(A\land B)$', left: true, right: true, rest: true), ...pairMarks(266, 34, r'$\neg(A\lor B)$', rest: true),
  ]),
  '1.3:example0': Figure('8 splits into pairs, so it is even. In 9 one dot is left over, so it is odd.', 92, [
    for (final (start, count) in const [(30.0, 8), (206.0, 9)]) ...[
      for (var i = 0; i < count; i++) Oval(start + (i ~/ 2) * 26, i.isEven ? 20.0 : 44.0, 7, 7, tint: count == 9 && i == 8 ? Tint.orange : Tint.blue, fill: .85, line: false),
      for (var i = 0; i < count ~/ 2; i++) Box(start + i * 26 - 11, 8, 22, 48, tint: Tint.soft, radius: 11),
      Note(count == 8 ? r'$8=2\cdot 4$' : r'$9=2\cdot 4+1$', start + 39 + (count == 9 ? 12 : 0), 60, side: Side.below, size: 13),
    ],
  ]),
  '1.4:t0': grid(r'$A\Rightarrow B$ is broken in one case only: A is true and B is false.', const [['holds', 'broken'], ['holds', 'holds']],
    columns: const ['B true', 'B false'], rows: const ['A true', 'A false'], names: 70, row: 36, marked: const {(0, 1)}),
  '1.6:t0': grid('Each column is the result column of a truth table.', const [['1', '1', '0'], ['1', '0', '0'], ['1', '1', '0'], ['1', '0', '0']],
    columns: const ['tautology', 'contingency', 'contradiction'], row: 26, marked: const {(0, 0), (1, 0), (2, 0), (3, 0), (0, 1), (2, 1)}),
  '2.2:example0': Figure(r'The two statements share no number and leave none out. The 3 belongs to $x\ge 3$.', 92, [
    ...scaleMarks((x) => 20 + x * 50, 50, const [0, 1, 2, 3, 4, 5, 6]),
    const Stroke([(6, 50), (165, 50)], tint: Tint.orange, width: 4), const Stroke([(170, 50), (330, 50)], tint: Tint.blue, width: 4),
    const Oval(170, 50, 5.5, 5.5, tint: Tint.blue, fill: 1, line: false), const Note(r'$x<3$', 85, 36, side: Side.above, size: 13), const Note(r'$x\ge 3$', 255, 36, side: Side.above, size: 13),
  ]),
  '3.6:example0': plot(r'$2^{n}$ is already larger for $n=1$, and the distance grows.', [
    path([for (var n = 1; n < 6; n++) (n * 1.0, math.pow(2, n) * 1.0)], label: r'$2^{n}$', side: Side.left), path([for (var n = 1; n < 6; n++) (n * 1.0, n * 1.0)], tint: Tint.orange, label: r'$n$', side: Side.above),
    for (var n = 1; n < 6; n++) ...[dot(n * 1.0, math.pow(2, n) * 1.0, tint: Tint.blue), dot(n * 1.0, n * 1.0, tint: Tint.orange), guide(n * 1.0, 0, onX: '$n')],
  ], maxX: 5.4, maxY: 33, x: 'n', height: 190),
  '4.6:t0': Figure('The start must hold, and no arrow may be missing. Only then every number is reached.', 74, [
    ...graphMarks({for (var i = 0; i < 5; i++) '$i': Node(i == 4 ? '…' : '${i + 1}', 40 + i * 67, 24, tint: i == 0 ? Tint.orange : Tint.blue, fill: .15, width: 34)}, [for (var i = 0; i < 4; i++) Link('$i', '${i + 1}')]),
    const Note('base case', 40, 44, side: Side.below, size: 12), const Note('step from n to n + 1', 208, 44, side: Side.below, size: 12),
  ]),
  '5.5:t0': plot(r'A square is never below 0. So no real number has the square $-1$.', [
    curve((x) => x * x, -2, 2, label: r'$x^{2}$'), path(const [(-2.4, -1), (2.4, -1)], tint: Tint.orange, dashed: true, label: r'$-1$', side: Side.above),
  ], minX: -2.6, maxX: 2.8, minY: -1.6, maxY: 4.2, left: 20, right: 320, height: 176, under: 8),
  '6.2:t0': Figure('The prime 7 cannot be split, so it lies in one factor. The 6 can take its 2 and its 3 from different factors.', 108, [
    for (final (top, name, left, right, hit) in const [
      (4.0, r'$7\mid 21\cdot 5$', ['3', '7'], ['5'], {1, 9}), (60.0, r'$6\mid 4\cdot 9$', ['2', '2'], ['3', '3'], {1, 2})]) ...[
      Note(name, 4, top + 22, side: Side.right, size: 13, gap: 0),
      Box(112, top, 100, 44, tint: Tint.soft), Box(236, top, 100, 44, tint: Tint.soft), Note(r'$\cdot$', 224, top + 22, size: 16),
      for (final (i, one) in left.indexed) ...cellMarks([one], 128 + i * 38, top + 8, marked: hit.contains(i) ? {0} : {}),
      for (final (i, one) in right.indexed) ...cellMarks([one], (right.length == 1 ? 270 : 252) + i * 38, top + 8, marked: hit.contains(i + 2) ? {0} : {}),
    ],
  ]),
  '6.6:example0': Figure(r'11 dots in groups of 8, 2 and 1. There is no group of 4, so that digit is 0.', 86, [
    for (final (x, columns, count, digit) in const [(40.0, 4, 8, '1'), (150.0, 2, 0, '0'), (222.0, 1, 2, '1'), (300.0, 1, 1, '1')]) ...[
      Box(x - 14, 4, (columns - 1) * 18 + 28, 46, tint: Tint.soft, radius: 10),
      for (var i = 0; i < count; i++) Oval(x + (i ~/ 2) * 18, count == 1 ? 27.0 : i.isEven ? 18.0 : 36.0, 6, 6, tint: Tint.blue, fill: .85, line: false),
      Note(digit, x + (columns - 1) * 9, 52, side: Side.below, size: 14, bold: true),
    ],
  ]),
  '8.1:example0': Figure('Each coefficient moves into the place of its basis vector.', 106, [
    for (final (i, (basis, part, number)) in const [(r'$1$', r'$2$', '2'), (r'$x$', r'$-1x$', '−1'), (r'$x^{2}$', r'$3x^{2}$', '3')].indexed) if (110.0 + i * 95 case final x) ...[
      Note(part, x, 14, size: 14), Stroke([(x, 26), (x, 48)], arrow: true, tint: Tint.blue), ...cellMarks([number], x - 16, 52), Note(basis, x, 80, side: Side.below, size: 13),
    ],
    const Note('p =', 40, 14, size: 14), const Note('+', 157, 14, size: 14), const Note('+', 252, 14, size: 14), const Note('basis', 40, 80, side: Side.below, size: 12), const Note('coordinates', 40, 66, size: 12),
  ]),
  '8.4:example0': Figure(r'Adding first and then mapping leads to the same point as mapping first and then adding.', 134, [
    ...plotMarks([
      area(const [(0, 0), (1, 0), (1, 1), (0, 1)], fill: .12), path(const [(0, 0), (1, 0)], arrow: true, label: 'u', side: Side.belowRight), path(const [(0, 0), (0, 1)], arrow: true, label: 'v', side: Side.aboveLeft),
      path(const [(0, 0), (1, 1)], arrow: true, tint: Tint.orange, label: 'u + v', side: Side.aboveRight),
    ], minX: -.4, maxX: 1.7, minY: -.5, maxY: 1.3, left: 6, right: 126, top: 20, bottom: 122, axes: false),
    const Stroke([(140, 78), (176, 78)], arrow: true, width: 2), const Note('f', 158, 74, side: Side.above, size: 14),
    ...plotMarks([
      area(const [(0, 0), (2, 0), (3, -1), (1, -1)], fill: .12), path(const [(0, 0), (2, 0)], arrow: true, label: 'f(u)', side: Side.above), path(const [(0, 0), (1, -1)], arrow: true, label: 'f(v)', side: Side.below),
      path(const [(0, 0), (3, -1)], arrow: true, tint: Tint.orange, label: 'f(u + v)', side: Side.below),
    ], minX: -.2, maxX: 3.6, minY: -1.6, maxY: .6, left: 184, right: 344, top: 34, bottom: 126, axes: false),
  ]),
  '8.7:t0': Figure(r'The first row meets the vector: $1\cdot 2+2\cdot 1+0\cdot 4=4$.', 82, [
    ...matrixMarks(const [['1', '2', '0'], ['3', '1', '1']], 40, 40, marked: const {(0, 0), (0, 1), (0, 2)}), const Note(r'$\cdot$', 152, 40, size: 18),
    ...matrixMarks(const [['2'], ['1'], ['4']], 166, 40, marked: const {(0, 0), (1, 0), (2, 0)}), const Note('=', 224, 40, size: 15),
    ...matrixMarks(const [['4'], ['11']], 244, 40, marked: const {(0, 0)}, tint: Tint.orange),
  ]),
  '9.1:t0': coordinateSquare(r'Both ways lead to the coordinates of $f(u)$. The matrix only works with coordinates.', const ['u', 'f(u)', r'$[u]_B$', r'$[f(u)]_C$'], 'f', 'M', 'coordinates in B', 'coordinates in C'),
  '9.3:example0': plot('Every arrow becomes twice as long and keeps its direction. This looks the same in every basis.', [
    for (final (x, y) in const [(1.0, 1.0), (-1.2, .5), (.8, -.8)]) ...[path([(0, 0), (2 * x, 2 * y)], arrow: true, tint: Tint.orange), path([(0, 0), (x, y)], arrow: true, width: 3)],
    words('v', .8, 1.05, side: Side.above), words('f(v) = 2v', 2, 2, side: Side.right),
  ], minX: -3, maxX: 3.4, minY: -1.9, maxY: 2.3, left: 10, height: 170, under: 8),
  '9.5:t0': Figure(r'$g\circ f$ brings 1 and 2 back to themselves. So $f$ keeps them apart, and $g$ reaches both.', 130,
    twoMapsMarks(const [['1', '2'], ['a', 'b', 'c'], ['1', '2']], const [(0, 0), (1, 1)], const [(0, 0), (1, 1), (2, 1)], names: const ['U', 'V', 'U'], maps: const ['f', 'g'])),
  '9.6:t0': coordinateSquare(r'Both matrices describe the same map. P and Q only translate, and each can be undone.', const [r'$[v]_{B}$', r'$[f(v)]_{C}$', r"$[v]_{B'}$", r"$[f(v)]_{C'}$"], 'A', "A'", 'P', 'Q', back: true),
  '10.4:t0': Figure(r'$(A+B)^{2}$ has four parts. $2AB$ may stand for $AB+BA$ only if the two are equal.', 128, [
    for (final (r, row) in const [[r'$A^{2}$', r'$AB$'], [r'$BA$', r'$B^{2}$']].indexed) for (final (c, text) in row.indexed) ...[
      Box(120 + c * 74, 24 + r * 50, c == 0 ? 72 : 48, r == 0 ? 48 : 32, tint: r == c ? Tint.blue : Tint.orange, fill: .18, radius: 3), Note(text, 120 + c * 74 + (c == 0 ? 36 : 24), 24 + r * 50 + (r == 0 ? 24 : 16), size: 14)],
    const Note('A', 156, 20, side: Side.above, size: 13, gap: 3), const Note('B', 218, 20, side: Side.above, size: 13, gap: 3), const Note('A', 114, 48, side: Side.left, size: 13), const Note('B', 114, 90, side: Side.left, size: 13),
  ]),
  '10.6:t0': plot(r'All solutions of $x-2y=0$ are multiples of $(2,1)$. The line goes through 0.', [
    path(const [(-4.4, -2.2), (4.6, 2.3)], tint: Tint.soft), path(const [(0, 0), (2, 1)], arrow: true, width: 3, label: '(2, 1)', side: Side.aboveLeft),
    dot(0, 0, label: '0', side: Side.belowRight, tint: Tint.orange), dot(-2, -1, label: '(−2, −1)', side: Side.belowRight), dot(4, 2, label: '(4, 2)', side: Side.belowRight),
  ], minX: -5, maxX: 5.4, minY: -2.6, maxY: 2.8, x: 'x', y: 'y', left: 10, height: 170, under: 8),
};

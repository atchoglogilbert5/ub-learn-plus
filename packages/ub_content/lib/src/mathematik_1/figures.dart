import 'dart:math' as math;
import '../extra_figures.dart';
import '../figure.dart';
import '../figure_kinds.dart';
import 'more_figures.dart';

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
  ...moreMathsFigures,
  ...extraMathsFigures,
  '7.1:t0': complexPlane,
  '9.4:inversion': grid('The diagonal entries swap places. The other two change sign.', [
    ['a   b', 'd   −b'], ['c   d', '−c   a'],
  ], columns: ['Original', 'Before division']),

  '1.1:andOr': grid('The last row shows why “or” also allows both statements to hold.', const [
    ['0','0','0','0'],['0','1','0','1'],['1','0','0','1'],['1','1','1','1'],
  ], columns: const ['A','B','A and B','A or B'], marked: const {(3,2),(3,3)}, row: 28),
  '1.1:directions': grid('The arrow fails in just one row. The double arrow fails in both unequal rows.', const [
    ['0','0','1','1'],['0','1','1','0'],['1','0','0','0'],['1','1','1','1'],
  ], columns: const ['A','B',r'$A\Rightarrow B$',r'$A\Leftrightarrow B$'], marked: const {(2,2),(2,3),(1,3)}, row: 28),
  '1.3:pairs': Figure('Both rows have three pairs. Only the second row has an extra dot.', 92, [
    for (final (j,y) in [24.0,68.0].indexed) ...[
      Note(j==0?'6 even':'7 odd',45,y),
      for(var i=0;i<3;i++) ...[
        Oval(121+i*62,y,26,17,tint: Tint.soft),
        for(final d in [-10,10]) Oval(121.0+i*62+d,y,6,6,tint: Tint.blue,fill:.85),
      ],
      if(j==1) Oval(305,y,6,6,tint: Tint.orange,fill:.85),
    ],
  ]),
  '1.3:factors': Figure('Seven dots only form a single row or column. Nine also makes a square with three rows of three.', 110, [
    for(var i=0;i<7;i++) Oval(18.0+i*22,44,6,6,tint: Tint.blue,fill:.85),
    for(var i=0;i<9;i++) Oval(238.0+(i%3)*22,22.0+(i~/3)*22,6,6,tint: Tint.orange,fill:.85),
    const Note('1 × 7',84,93), const Note('3 × 3',260,93),
  ]),
  '1.5:order': quantifierOrder(r'Left: each $b$ may have its own $a$. Right: one and the same $a$ must fit every $b$.', r'$\forall b\,\exists a$', r'$\exists a\,\forall b$', from: 'b', to: 'a'),
  '2.1:sets': Figure('The coloured part belongs to the new set.', 186, [
    ..._pair(84, 34, r'$A\cup B$', left: true, middle: true, right: true), ..._pair(266, 34, r'$A\cap B$', middle: true),
    ..._pair(175, 128, r'$A^{c}=M\setminus A$', outside: true),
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
  '2.5:maps': Figure('Injective: no output is hit twice. Surjective: none is missed. Bijective: both.', 142, [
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
  '3.1:relations': Figure('An arrow from x to y means xRy. The dashed arrow must exist, too.', 122, [
    ..._small(40, 'reflexive', const {'a': Node('a', 40, 34, width: 26), 'b': Node('b', 40, 80, width: 26)}, const [Link('a', 'a', side: Side.right), Link('b', 'b', side: Side.right)]),
    ..._small(125, 'symmetric', const {'a': Node('a', 125, 26, width: 26), 'b': Node('b', 125, 82, width: 26)}, const [Link('a', 'b', bend: 7), Link('b', 'a', bend: 7)]),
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
  '5.4:union': Figure('The original set stays inside the union. Adding another set cannot remove the first dot.', 92, [
    ..._pair(84,34,r'$A$',left:true,middle:true),
    ..._pair(266,34,r'$A\cup B$',left:true,middle:true,right:true),
    for(final x in [57.0,239.0]) Oval(x,47,3,3,fill:1),
  ]),
  '5.4:reciprocal': Figure('Both sets contain 2. Only the larger set contains its reciprocal.', 122, const [
    Oval(175,60,165,57,tint:Tint.blue,fill:.08),
    Oval(115,64,88,36,tint:Tint.orange,fill:.12),
    Note('Integers',115,48), Note('−2     0     2',115,76),
    Note('Rationals',258,45), Note(r'$\frac{1}{2}$',258,76),
  ]),
  '9.4:identity': grid('The highlighted diagonal copies the two input coordinates.',const [
    ['1','0','x'],['0','1','y'],
  ], columns:const ['Weight of x','Weight of y','Result'], marked:const {(0,0),(1,1)}),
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
  '8.8:dimensions': Figure('The inner numbers must agree. The outer ones give the size of the product.', 104, const [
    Box(8, 14, 76, 48, tint: Tint.blue, fill: .16), Note(r'$A$', 46, 38, size: 15), Note(r'$2\times 3$', 46, 62, side: Side.below, size: 14), Note(r'$\cdot$', 101, 38, size: 20),
    Box(118, 4, 98, 68, tint: Tint.orange, fill: .16), Note(r'$B$', 167, 38, size: 15), Note(r'$3\times 4$', 167, 72, side: Side.below, size: 14), Note(r'$=$', 236, 38, size: 16),
    Box(256, 14, 88, 48, tint: Tint.teal, fill: .16), Note(r'$AB$', 300, 38, size: 15), Note(r'$2\times 4$', 300, 62, side: Side.below, size: 14),
  ]),
  '9.2:t0': Figure(r'$B$ acts first although it stands on the right: $(AB)x=A(Bx)$.', 62, graphMarks(const {
    'x': Node(r'$x$', 34, 38, width: 44, tint: Tint.soft, fill: .1, size: 14), 'b': Node(r'$Bx$', 172, 38, width: 50, tint: Tint.blue, fill: .14, size: 14), 'a': Node(r'$ABx$', 314, 38, width: 60, tint: Tint.teal, fill: .14, size: 14),
  }, const [Link('x', 'b', label: r'first $B$'), Link('b', 'a', label: r'then $A$')])),
  '9.4:conversion': Figure(r'$P$ leads from the coordinates in $B$ to the standard coordinates, and $P^{-1}$ leads back.', 96, graphMarks(const {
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
  '1.3:example0': Figure('8 splits into pairs, so it is even. In 9 one dot is left over, so it is odd.', 92, [
    for (final (start, count) in const [(30.0, 8), (206.0, 9)]) ...[
      for (var i = 0; i < count; i++) Oval(start + (i ~/ 2) * 26, i.isEven ? 20.0 : 44.0, 7, 7, tint: count == 9 && i == 8 ? Tint.orange : Tint.blue, fill: .85, line: false),
      for (var i = 0; i < count ~/ 2; i++) Box(start + i * 26 - 11, 8, 22, 48, tint: Tint.soft, radius: 11),
      Note(count == 8 ? r'$8=2\cdot 4$' : r'$9=2\cdot 4+1$', start + 39 + (count == 9 ? 12 : 0), 60, side: Side.below, size: 13),
    ],
  ]),
  '1.4:violation': grid(r'$A\Rightarrow B$ is broken in one case only: A is true and B is false.', const [['holds', 'broken'], ['holds', 'holds']],
    columns: const ['B true', 'B false'], rows: const ['A true', 'A false'], names: 70, row: 36, marked: const {(0, 1)}),
  '1.6:results': grid('Each column is the result column of a truth table.', const [['1', '1', '0'], ['1', '0', '0'], ['1', '1', '0'], ['1', '0', '0']],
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
  '4.6:overlap': Figure('Groups of one from two elements share nothing. Groups of two from three elements share the middle one.', 110, [
    for(final x in [46.0,116.0,204.0,258.0,312.0]) Oval(x,45,7,7,fill:.8),
    for(final x in [46.0,116.0]) Oval(x,45,23,23,tint:x==46?Tint.blue:Tint.orange),
    const Oval(231,45,46,26,tint:Tint.blue), const Oval(285,45,46,26,tint:Tint.orange),
    const Note('No overlap',81,91), const Note('One shared element',258,91),
  ]),
  '5.5:t0': plot(r'A square is never below 0. So no real number has the square $-1$.', [
    curve((x) => x * x, -2, 2, label: r'$x^{2}$'), path(const [(-2.4, -1), (2.4, -1)], tint: Tint.orange, dashed: true, label: r'$-1$', side: Side.right),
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
  '1.2:regions': Figure('Every dog lies inside the animals with four legs. The cat lies there too, but it is no dog.', 146, const [
    Box(1, 1, 348, 144, tint: Tint.soft), Oval(160, 66, 146, 54, tint: Tint.blue, fill: .08), Oval(100, 66, 66, 32, tint: Tint.orange, fill: .17),
    Note('Dogs', 100, 66), Note('Four legs', 226, 34), Oval(220, 74, 4, 4, tint: Tint.text, fill: 1, line: false), Note('cat', 226, 74, side: Side.right),
    Oval(300, 122, 4, 4, tint: Tint.text, fill: 1, line: false), Note('bird', 294, 122, side: Side.left),
  ]),
  '1.2:converse': grid('The cat fits the rule, but it breaks the converse. So the two are different statements.', const [
    ['1', '1', '1', '1'], ['1', '0', '0', '1'], ['0', '1', '1', '0'], ['0', '0', '1', '1'],
  ], columns: const [r'$D$', r'$L$', r'$D\Rightarrow L$', r'$L\Rightarrow D$'], rows: const ['dog', 'hurt dog', 'cat', 'bird'], names: 70, marked: const {(2, 2), (2, 3)}, row: 28),
  '1.4:cards': grid('Each column is one guest. Only beer and the age 16 can hide the broken case.', const [
    ['under 18', 'under 18', 'beer', 'beer'], ['check', 'leave', 'check', 'leave'],
  ], columns: const ['Beer', 'Juice', 'Age 16', 'Age 25'], rows: const ['Worst case', 'Decision'], names: 84, row: 34, marked: const {(1, 0), (1, 2)}),
  '2.1:morgan': Figure('Above: the two complements. Below left: blue in both pictures above. Below right: blue in at least one of them.', 188, [
    ...pairMarks(84, 34, r'$A^{c}$', right: true, rest: true), ...pairMarks(266, 34, r'$B^{c}$', left: true, rest: true),
    ...pairMarks(84, 130, r'$A^{c}\cap B^{c}=(A\cup B)^{c}$', rest: true), ...pairMarks(266, 130, r'$A^{c}\cup B^{c}=(A\cap B)^{c}$', left: true, right: true, rest: true),
  ]),
  '2.2:line': Figure(r'The point 3 belongs to $x\ge 3$. Every number lies in exactly one of the two parts.', 92, [
    ...scaleMarks((x) => 20 + x * 50, 50, const [0, 1, 2, 3, 4, 5, 6]),
    const Stroke([(6, 50), (165, 50)], tint: Tint.orange, width: 4), const Stroke([(170, 50), (330, 50)], tint: Tint.blue, width: 4),
    const Oval(170, 50, 5.5, 5.5, tint: Tint.blue, fill: 1, line: false), const Note(r'$\neg(x\ge 3)$', 85, 36, side: Side.above, size: 13), const Note(r'$x\ge 3$', 255, 36, side: Side.above, size: 13),
  ]),
  '2.3:inside': Figure(r'Left: $S\subseteq T$, so nothing of S lies outside T. Right: the coloured rest $S\setminus T$ is not empty.', 104, const [
    Oval(85, 42, 72, 38), Oval(66, 42, 32, 20, tint: Tint.orange, fill: .2), Note('S', 66, 42), Note('T', 126, 42),
    Overlap([Oval(232, 42, 46, 34)], outside: [Oval(288, 42, 46, 34)], tint: Tint.orange), Oval(232, 42, 46, 34, tint: Tint.orange), Oval(288, 42, 46, 34), Note('S', 212, 42), Note('T', 310, 42),
    Note(r'$S\setminus T=\emptyset$', 85, 80, side: Side.below, size: 13), Note(r'$S\setminus T\ne\emptyset$', 260, 80, side: Side.below, size: 13),
  ]),
  '2.4:mixed': Figure(r'The set X takes one element from A and one from B. It lies in $A\cup B$, but in neither A nor B.', 104, const [
    Oval(125, 52, 100, 46), Oval(225, 52, 100, 46, tint: Tint.teal), Note('A', 48, 52, bold: true), Note('B', 302, 52, bold: true),
    Oval(175, 52, 98, 22, tint: Tint.orange, fill: .18), Note('X', 175, 52, bold: true),
    Oval(100, 52, 4, 4, tint: Tint.text, fill: 1, line: false), Oval(250, 52, 4, 4, tint: Tint.text, fill: 1, line: false),
  ]),
  '2.5:horizontal': Figure('Left: each horizontal line meets the graph once, so it is bijective. Right: one line meets it twice, another never.', 142, [
    ...plotMarks([curve((x) => 1.2 * x + .3, -1.7, 1.7), path(const [(-2, 1.2), (2, 1.2)], tint: Tint.orange, dashed: true), dot(.75, 1.2)], minX: -2, maxX: 2, minY: -2, maxY: 2.4, left: 6, right: 146, top: 16, bottom: 138),
    ...plotMarks([curve((x) => x * x * x * x, -1.24, 1.24), path(const [(-2, 1), (2, 1)], tint: Tint.orange, dashed: true), path(const [(-2, -1), (2, -1)], tint: Tint.orange, dashed: true), dot(-1, 1), dot(1, 1, side: Side.right)], minX: -2, maxX: 2, minY: -2, maxY: 2.4, left: 194, right: 334, top: 16, bottom: 138),
  ]),
  '2.6:order': Figure(r'The same two functions in both orders: $f(x)=x+4$ and $g(x)=3x$ give 15 or 7.', 116, graphMarks(const {
    'a': Node('1', 40, 26, look: Look.box, width: 44, tint: Tint.soft, fill: .1), 'b': Node('5', 175, 26, look: Look.box, width: 44, tint: Tint.blue, fill: .14), 'c': Node('15', 310, 26, look: Look.box, width: 44, tint: Tint.orange, fill: .2),
    'd': Node('1', 40, 92, look: Look.box, width: 44, tint: Tint.soft, fill: .1), 'e': Node('3', 175, 92, look: Look.box, width: 44, tint: Tint.blue, fill: .14), 'f': Node('7', 310, 92, look: Look.box, width: 44, tint: Tint.orange, fill: .2),
  }, const [Link('a', 'b', label: r'first $f$'), Link('b', 'c', label: r'then $g$'), Link('d', 'e', label: r'first $g$'), Link('e', 'f', label: r'then $f$')])),
  '2.6:missed': Figure(r'$f$ misses the coloured element c. But $g$ sends c to z, which is reached through b anyway.', 130,
    twoMapsMarks(const [['1', '2'], ['a', 'b', 'c'], ['y', 'z']], const [(0, 0), (1, 1)], const [(0, 0), (1, 1), (2, 1)], names: const ['A', 'B', 'C'], maps: const ['f', 'g'], missed: const {2})),
  '3.1:back': Figure('With arrows there and back, transitivity demands a loop at both points.', 90, graphMarks(const {
    'x': Node('x', 110, 46, width: 30, tint: Tint.blue, fill: .14), 'y': Node('y', 240, 46, width: 30, tint: Tint.blue, fill: .14),
  }, const [Link('x', 'y', bend: -11), Link('y', 'x', bend: -11), Link('x', 'x', side: Side.left, dashed: true, tint: Tint.orange), Link('y', 'y', side: Side.right, dashed: true, tint: Tint.orange)])),
  '3.2:classes': Figure('Modulo 5 every fifth number belongs to the same class. The orange numbers are the class [3].', 74, [
    for (var n = -3; n <= 9; n++) ...cellMarks([n < 0 ? '−${-n}' : '$n'], 1 + (n + 3) * 26.9, 31, width: 25, height: 26, tint: Tint.soft, marked: n % 5 == 3 ? {0} : {}),
    for (final n in const [-2, 3]) ...[Stroke([(14 + (n + 3) * 26.9, 28), (14 + (n + 3) * 26.9, 19), (10 + (n + 8) * 26.9, 19), (10 + (n + 8) * 26.9, 29)], arrow: true, width: 1.2), Note('+5', 12 + (n + 5.5) * 26.9, 16, side: Side.above, size: 12, gap: 0)],
  ]),
  '3.3:stairs': Figure(r'Two staircases $1+2+3+4$ form a rectangle with $4\cdot5$ squares. One staircase is half of it.', 100, [
    for (var r = 0; r < 4; r++) for (var c = 0; c < 5; c++) Box(118 + c * 23, 4 + r * 23, 21, 21, tint: c <= r ? Tint.blue : Tint.orange, fill: c <= r ? .4 : .22, radius: 3),
    const Note('4', 110, 49, side: Side.left), const Note('5', 240, 49, side: Side.right),
  ]),
  '3.5:quarters': plot(r'The point $(2,7)$ lies further up but further left than $(5,0)$. So the two are not comparable.', [
    path(const [(2, 7), (5, 7), (5, 0)], tint: Tint.soft, width: 1.2, dashed: true), path(const [(2, 7), (2, 0)], tint: Tint.soft, width: 1.2, dashed: true),
    dot(5, 0, label: r'$(5,0)$', side: Side.aboveRight, tint: Tint.blue), dot(2, 7, label: r'$(2,7)$', side: Side.above, tint: Tint.orange), words('5 > 2', 3.5, 0, side: Side.below), words('0 < 7', 5, 3.5, side: Side.right),
  ], maxX: 8, maxY: 8, height: 170, left: 30, under: 28),
  '4.1:shift': Figure('The distance from the fixed point 3 doubles in each step: 2, 4, 8, 16.', 172, [
    const Stroke([(30, 150), (336, 150)], tint: Tint.orange, width: 1.6, dashed: true), const Note('s = 3', 34, 150, side: Side.below, size: 12),
    for (final (i, b) in const [5, 7, 11, 19].indexed) if ((90.0 + i * 70, 150.0 - (b - 3) * 8) case (final x, final y)) ...[
      Stroke([(x, 150), (x, y)], tint: Tint.blue, width: 3), Oval(x, y, 4.5, 4.5, tint: Tint.blue, fill: 1, line: false), Note('$b', x - 5, y, side: Side.left, bold: true), Note('+${b - 3}', x + 4, (150 + y) / 2, side: Side.right, size: 12), Note('n = $i', x, 152, side: Side.below, size: 12),
    ],
  ]),
  '4.3:roots': plot(r'The parabola $r^{2}$ and the line $r+1$ meet at $\psi$ and $\varphi$. There the equation is fulfilled.', [
    curve((x) => x * x, -1.6, 2, label: r'$r^{2}$', side: Side.right), path(const [(-1.6, -.6), (2.6, 3.6)], tint: Tint.orange, label: r'$r+1$', side: Side.right),
    guide(1.618, 2.618, onX: r'$\varphi$'), guide(-.618, .382, onX: r'$\psi$'), dot(1.618, 2.618), dot(-.618, .382),
  ], minX: -2, maxX: 3.4, minY: -.8, maxY: 4, left: 20, right: 320, height: 186, under: 14),
  '4.4:diagonal': grid(r'Row a shows which elements lie in $f(a)$. The set D reverses the marked diagonal: here $D=\{2,3\}$.', const [
    ['yes', 'no', 'yes'], ['yes', 'no', 'no'], ['no', 'yes', 'no'],
  ], columns: const ['contains 1?', 'contains 2?', 'contains 3?'], rows: const [r'$f(1)$', r'$f(2)$', r'$f(3)$'], names: 50, row: 32, marked: const {(0, 0), (1, 1), (2, 2)}),
  '4.5:support': Figure('Only the places 1 and 4 have the value 1. So the support is {1, 4}.', 74, [
    const Note('Place', 62, 14, side: Side.left, size: 12), const Note('Value', 62, 48, side: Side.left, size: 12),
    for (var n = 1; n <= 7; n++) ...[Note('$n', 88 + (n - 1) * 36, 14), ...cellMarks([n == 1 || n == 4 ? '1' : '0'], 72 + (n - 1) * 36, 34, tint: Tint.soft, marked: n == 1 || n == 4 ? {0} : {})],
    const Note('…', 336, 48),
  ]),
  '4.5:flip': Figure('The new sequence g has another digit than each row at the orange place. So g is not in the list.', 158, [
    for (final (r, line) in const [['0', '1', '0', '1'], ['1', '1', '0', '0'], ['0', '0', '0', '1'], ['1', '0', '1', '1']].indexed) ...[Note('\$f_{${r + 1}}\$', 88, 15 + r * 30.0, side: Side.left), ...cellMarks(line, 100, 1 + r * 30.0, tint: Tint.soft, marked: {r}), Note('…', 254, 15 + r * 30.0)],
    const Note(r'$g$', 88, 143, side: Side.left, bold: true), ...cellMarks(const ['1', '0', '1', '0'], 100, 129), const Note('…', 254, 143),
  ]),
  '5.1:oneway': Figure('The minimum can only lead to smaller numbers. No partner brings 2 back up to 9.', 74, [
    ...scaleMarks((x) => 30 + x * 30, 44, const [0, 1, 2, 3, 4, 5, 6, 7, 8, 9]),
    const Oval(90, 44, 5, 5, tint: Tint.blue, fill: 1, line: false), const Oval(300, 44, 5, 5, tint: Tint.orange, fill: 1, line: false),
    const Stroke([(294, 34), (270, 20), (120, 20), (97, 35)], tint: Tint.blue, arrow: true), const Note('min(9, 2) = 2', 195, 18, side: Side.above, size: 12, gap: 1),
  ]),
  '5.2:stars': Figure('Two choices from four kinds: two stars and three bars. This arrangement means kind 1 and kind 3.', 74, [
    for (final (i, sign) in const ['★', '|', '|', '★', '|'].indexed) if (sign == '|') Stroke([(75 + i * 50, 8), (75 + i * 50, 42)], width: 2.6) else Oval(75 + i * 50, 25, 10, 10, tint: Tint.orange, fill: .9, line: false),
    for (final (x, name) in const [(75.0, 'kind 1'), (150.0, 'kind 2'), (225.0, 'kind 3'), (310.0, 'kind 4')]) Note(name, x, 48, side: Side.below, size: 12),
  ]),
  '5.3:nested': Figure('H uses the same operation as G. It has the same e, and with a also its inverse.', 128, const [
    Oval(175, 64, 172, 62, tint: Tint.soft), Oval(150, 66, 104, 40, tint: Tint.blue, fill: .14), Note('G', 312, 64, bold: true), Note('H', 232, 66, bold: true),
    Oval(150, 52, 4, 4, tint: Tint.orange, fill: 1, line: false), Note(r'$e$', 150, 48, side: Side.above),
    Oval(92, 74, 4, 4, tint: Tint.text, fill: 1, line: false), Note(r'$a$', 92, 78, side: Side.below), Oval(196, 74, 4, 4, tint: Tint.text, fill: 1, line: false), Note(r'$a^{-1}$', 196, 78, side: Side.below),
    Stroke([(99, 74), (189, 74)], width: 1.2, dashed: true, tint: Tint.soft),
  ]),
  '5.6:less': Figure(r'Without repetition one letter is used up at each place: $5\cdot 4\cdot 3=60$ words.', 84, [
    for (final (i, letters) in const ['ABCDE', 'ACDE', 'ADE'].indexed) ...[Box(4 + i * 120, 4, 102, 34, tint: Tint.blue, fill: .14), Note(letters, 55 + i * 120, 21, bold: true), if (i < 2) Note(r'$\cdot$', 115 + i * 120, 21, size: 18),
      Note('${5 - i}', 55 + i * 120, 38, side: Side.below, size: 13, gap: 3)],
    const Note('Example: B first, then C', 175, 62, side: Side.below, size: 12, gap: 2),
  ]),
  '5.7:twice': Figure('Two different sequences of choices, but the same division into pairs. So divide by 2!.', 116, [
    for (final (r, pairs) in const [['A B', 'C D'], ['C D', 'A B']].indexed) ...[
      for (final (c, name) in pairs.indexed) ...[Box(48 + c * 95, 24 + r * 46, 64, 34, tint: name == 'A B' ? Tint.blue : Tint.orange, fill: .18, radius: 17), Note(name, 80 + c * 95, 41 + r * 46, bold: true)],
      Stroke([(214, 41 + r * 46), (246, r == 0 ? 58 : 70)], arrow: true),
    ],
    const Note('first', 80, 12, size: 12), const Note('second', 175, 12, size: 12),
    const Note('AB | CD', 252, 64, side: Side.right, bold: true),
  ]),
  '6.1:boxes': Figure('Four balls in three identical boxes. One box may stay empty: this is a partition into two blocks.', 66, [
    for (var i = 0; i < 3; i++) Stroke([(30 + i * 105, 12), (30 + i * 105, 60), (112 + i * 105, 60), (112 + i * 105, 12)], width: 2),
    for (final (x, y, name) in const [(56.0, 45.0, '1'), (86.0, 45.0, '3'), (71.0, 21.0, '4'), (176.0, 45.0, '2')]) ...[Oval(x, y, 12, 12, tint: Tint.orange, fill: .25), Note(name, x, y)],
  ]),
  '6.3:cases': tree('The last element is either alone or in company. There is no third case.', const Branch('Where is n?', [
    Branch('alone', [Branch('one block disappears', [], Tint.orange, .15)], Tint.orange, .15), Branch('with others', [Branch('all blocks remain', [], Tint.blue, .15)], Tint.blue, .15),
  ]), look: Look.box),
  '6.4:three': Figure('The numbers say how often each area is counted by the three single sets. The middle is counted three times.', 172, const [
    Oval(135, 62, 70, 52, tint: Tint.blue, fill: .12), Oval(215, 62, 70, 52, tint: Tint.orange, fill: .12), Oval(175, 112, 70, 52, tint: Tint.teal, fill: .12),
    Note('A', 58, 40, bold: true), Note('B', 292, 40, bold: true), Note('C', 252, 140, bold: true),
    Note('1', 98, 52), Note('1', 252, 52), Note('1', 175, 144), Note('2', 175, 34), Note('2', 124, 97), Note('2', 226, 97), Note('3', 175, 82, bold: true, size: 16),
  ]),
  '6.5:terms': grid('The more persons are fixed, the fewer seats are left. The signs alternate.', const [
    ['all arrangements', '+'], ['1 person fixed', '−'], ['2 persons fixed', '+'], ['3 persons fixed', '−'],
  ], columns: const ['Counted', 'Sign'], rows: const [r'$j=0$', r'$j=1$', r'$j=2$', r'$j=3$'], names: 60, row: 30, marked: const {(0, 1), (2, 1)}),
  '6.6:places': Figure(r'The digits of $(113)_4$ stand on the places 16, 4 and 1: $16+4+3=23$.', 102, [
    for (final (i, (weight, digit, value)) in const [('16', '1', '16'), ('4', '1', '4'), ('1', '3', '3')].indexed) if (130.0 + i * 80 case final x) ...[
      Note(weight, x, 12), ...cellMarks([digit], x - 18, 26, width: 36, height: 32), Note(value, x, 82, bold: true), if (i < 2) Note('+', x + 40, 82)],
    const Note('Place value', 100, 12, side: Side.left, size: 12), const Note('Digit', 100, 42, side: Side.left, size: 12), const Note('Part', 100, 82, side: Side.left, size: 12),
  ]),
  '7.1:turn': plot(r'Multiplying $w$ by $z=2i$ turns it by $90^{\circ}$ and doubles its length.', [
    path(const [(0, 0), (2, 1)], arrow: true, label: r'$w$', side: Side.right), path(const [(0, 0), (-2, 4)], arrow: true, tint: Tint.orange, label: r'$z\cdot w$', side: Side.left),
    path([for (var i = 0; i <= 30; i++) (math.cos(.464 + i * math.pi / 60) * 1.1, math.sin(.464 + i * math.pi / 60) * 1.1)], tint: Tint.soft, width: 1.4, arrow: true), words(r'$90^{\circ}$', .5, 1.4, side: Side.above),
  ], minX: -5, maxX: 5, minY: -.6, maxY: 4.4, x: 'Re', y: 'Im', left: 10, height: 190, under: 8),
  '7.2:origin': plot('The blue line goes through 0 and is a subspace. The orange one is not: 0 is missing.', [
    path(const [(-3, -1.5), (4, 2)]), path(const [(-3, .5), (3, 3.5)], tint: Tint.orange), dot(0, 0, label: '0', side: Side.belowRight),
  ], minX: -4, maxX: 5, minY: -1.8, maxY: 3.7, left: 10, height: 170, under: 8),
  '7.2:parameters': chain('One equation for three variables leaves two free variables and so two basis vectors.', const [
    ('3 variables', 'x, y, z'), ('1 equation', 'fixes x'), ('2 free', 'y = s, z = t'),
  ]),
  '7.3:roots': plot(r'The three solutions of $z^{3}=1$ lie on a circle. The angle between neighbours is $120^{\circ}$.', [
    path([for (var i = 0; i <= 72; i++) (math.cos(i * math.pi / 36), math.sin(i * math.pi / 36))], tint: Tint.soft, width: 1.3),
    for (var k = 0; k < 3; k++) if ((math.cos(k * 2 * math.pi / 3), math.sin(k * 2 * math.pi / 3)) case (final x, final y)) ...[path([(0, 0), (x, y)], width: 1.6), dot(x, y, label: '\$z_$k\$', side: k == 0 ? Side.aboveRight : Side.left, tint: Tint.orange)],
  ], minX: -2.4, maxX: 2.4, minY: -1.3, maxY: 1.3, x: 'Re', y: 'Im', left: 20, right: 320, height: 196, under: 8),
  '7.4:extend': Figure(r'The vectors $u$ and $v$ span only the plane. $e_3$ leads out of it, so the three span the space.', 132, const [
    Area([(40, 112), (120, 62), (320, 62), (240, 112)], fill: .14), Stroke([(170, 90), (110, 100)], arrow: true, width: 2.2), Note(r'$u$', 106, 100, side: Side.left),
    Stroke([(170, 90), (250, 80)], arrow: true, width: 2.2), Note(r'$v$', 254, 80, side: Side.right), Stroke([(170, 90), (170, 12)], tint: Tint.orange, arrow: true, width: 2.2), Note(r'$e_3$', 176, 18, side: Side.right),
  ]),
  '7.5:plane': plot(r'$w=u+v$ lies in the plane of the other two. No two arrows are parallel, but the three are dependent.', [
    path(const [(3, .6), (4, 2.6)], tint: Tint.soft, width: 1.3, dashed: true), path(const [(1, 2), (4, 2.6)], tint: Tint.soft, width: 1.3, dashed: true),
    path(const [(0, 0), (3, .6)], arrow: true, label: r'$u$', side: Side.right), path(const [(0, 0), (1, 2)], arrow: true, label: r'$v$', side: Side.above), path(const [(0, 0), (4, 2.6)], arrow: true, tint: Tint.orange, label: r'$w=u+v$', side: Side.right),
  ], minX: -.6, maxX: 7, minY: -.3, maxY: 3.1, left: 20, height: 164, under: 8, axes: false),
  '7.6:sizes': grid(r'Lists in $\mathbb{R}^{3}$ by their length. Only with exactly 3 vectors are both properties possible.', const [
    ['possible', 'possible', 'impossible'], ['impossible', 'possible', 'possible'],
  ], columns: const ['2 vectors', '3 vectors', '4 vectors'], rows: const ['independent', 'spanning'], names: 86, row: 36, marked: const {(0, 1), (1, 1)}),
  '8.1:coordinates': Figure(r'The polynomial $4-x^{2}$ and its coordinates in the standard basis. The missing $x$ gives a 0.', 106, [
    for (final (i, (basis, part, number)) in const [(r'$1$', r'$4$', '4'), (r'$x$', r'$0x$', '0'), (r'$x^{2}$', r'$-1x^{2}$', '−1')].indexed) if (120.0 + i * 90 case final x) ...[
      Note(part, x, 14, size: 14), Stroke([(x, 26), (x, 48)], arrow: true, tint: Tint.blue), ...cellMarks([number], x - 16, 52, marked: i == 1 ? {0} : {}), Note(basis, x, 80, side: Side.below, size: 13),
    ],
    const Note('p =', 50, 14, size: 14), const Note('basis', 50, 88, size: 12), const Note('coordinates', 50, 66, size: 12),
  ]),
  '8.2:split': Figure('A map from a space with dimension 5. Two dimensions disappear, three appear in the image.', 78, [
    ...cellMarks(const ['1', '2', '3', '4', '5'], 88, 4, marked: const {0, 1}), const Note(r'$\dim V=5$', 76, 18, side: Side.left, size: 12),
    const Stroke([(88, 38), (88, 44), (155, 44), (155, 38)], tint: Tint.orange), const Note('kernel: 2', 121, 46, side: Side.below, size: 12), const Stroke([(159, 38), (159, 44), (260, 44), (260, 38)]), const Note('image: 3', 209, 46, side: Side.below, size: 12),
  ]),
  '8.3:shared': Figure('U has the directions 1 and 2, W has 2 and 3. Direction 2 is shared and counts only once.', 104, const [
    Oval(130, 50, 88, 42, tint: Tint.blue, fill: .14), Oval(220, 50, 88, 42, tint: Tint.orange, fill: .14), Note('U', 56, 50, bold: true), Note('W', 294, 50, bold: true),
    Note('1', 96, 50, size: 15), Note('2', 175, 50, size: 15, bold: true), Note('3', 254, 50, size: 15),
  ]),
  '8.4:zero': Figure('Left: a stretching keeps the zero point. Right: a translation moves it, so it is not linear.', 136, [
    ...plotMarks([path(const [(0, 0), (2, 2)], arrow: true, tint: Tint.orange, label: r'$f(v)$', side: Side.right), path(const [(0, 0), (1, 1)], width: 4, arrow: true, label: r'$v$', side: Side.belowRight), dot(0, 0, label: '0', side: Side.belowRight)], minX: -1, maxX: 3, minY: -.8, maxY: 2.4, left: 6, right: 146, top: 16, bottom: 130),
    ...plotMarks([path(const [(0, 0), (0, 1.5)], arrow: true, tint: Tint.orange), dot(0, 0, label: '0', side: Side.belowRight), dot(0, 1.5, label: r'$f(0)$', side: Side.right, tint: Tint.orange)], minX: -1, maxX: 3, minY: -.8, maxY: 2.4, left: 194, right: 334, top: 16, bottom: 130),
  ]),
  '8.5:factors': Figure('The map exchanges the basis vectors by their images. The factors 2 and 1 stay the same.', 146, [
    ...plotMarks([path(const [(2, 0), (3, 1)], arrow: true, tint: Tint.orange), path(const [(0, 0), (1, 0)], arrow: true), path(const [(1, 0), (2, 0)], arrow: true), dot(3, 1, label: r'$2b_1+b_2$', side: Side.above)], minX: -.3, maxX: 3.8, minY: -.6, maxY: 2.4, left: 6, right: 140, top: 14, bottom: 138, axes: false),
    const Stroke([(150, 96), (184, 96)], arrow: true, width: 2), const Note(r'$h$', 167, 92, side: Side.above),
    ...plotMarks([path(const [(0, 0), (.4, 1)], arrow: true), path(const [(.4, 1), (.8, 2)], arrow: true), path(const [(.8, 2), (2.2, 1.6)], arrow: true, tint: Tint.orange), dot(2.2, 1.6, label: r'$2h(b_1)+h(b_2)$', side: Side.below)], minX: -.3, maxX: 3.8, minY: -.6, maxY: 2.4, left: 200, right: 344, top: 14, bottom: 138, axes: false),
  ]),
  '8.5:back': Figure(r'The inverse goes the same way back: it sends the images to the basis vectors again.', 92, graphMarks(const {
    'b': Node(r'$b_1,b_2$', 70, 46, look: Look.box, width: 100, height: 40, tint: Tint.blue, fill: .14, size: 14), 'e': Node(r'$e_1,e_2$', 280, 46, look: Look.box, width: 100, height: 40, tint: Tint.orange, fill: .14, size: 14),
  }, const [Link('b', 'e', bend: -12, label: r'$h$'), Link('e', 'b', bend: -12, label: r'$h^{-1}$', side: Side.below)])),
  '8.6:columns': Figure(r'For $f(x,y)=(4x-y,3y)$ the images of $e_1$ and $e_2$ are the two columns.', 100, [
    ...matrixMarks(const [['4', '−1'], ['0', '3']], 142, 60, marked: const {(0, 0), (1, 0)}),
    const Note(r'$f(e_1)=(4,0)$', 126, 14, side: Side.left, size: 13), const Note(r'$f(e_2)=(-1,3)$', 222, 14, side: Side.right, size: 13),
    const Stroke([(128, 18), (156, 32)], arrow: true), const Stroke([(220, 18), (196, 32)], arrow: true),
  ]),
  '8.6:product': Figure(r'The marked row times the marked column gives one entry: $1\cdot5+2\cdot1=7$.', 78, [
    ...matrixMarks(const [['1', '2'], ['0', '3']], 30, 38, marked: const {(0, 0), (0, 1)}), const Note(r'$\cdot$', 110, 38, size: 18),
    ...matrixMarks(const [['4', '5'], ['0', '1']], 122, 38, marked: const {(0, 1), (1, 1)}), const Note('=', 206, 38, size: 15), ...matrixMarks(const [['4', '7'], ['0', '3']], 222, 38, marked: const {(0, 1)}, tint: Tint.orange),
  ]),
  '8.7:select': Figure(r'The vector $e_2$ has its 1 at the second place. So the second column remains.', 90, [
    ...matrixMarks(const [['1', '5', '0'], ['3', '4', '1']], 40, 42, marked: const {(0, 1), (1, 1)}), const Note(r'$\cdot$', 152, 42, size: 18),
    ...matrixMarks(const [['0'], ['1'], ['0']], 166, 42, marked: const {(1, 0)}), const Note('=', 224, 42, size: 15), ...matrixMarks(const [['5'], ['4']], 244, 42, marked: const {(0, 0), (1, 0)}, tint: Tint.orange),
  ]),
  '8.8:entries': Figure('In a sum only entries at the same place meet each other.', 78, [
    ...matrixMarks(const [['1', '3'], ['0', '2']], 30, 38, marked: const {(0, 1)}), const Note('+', 112, 38, size: 15), ...matrixMarks(const [['4', '1'], ['1', '0']], 124, 38, marked: const {(0, 1)}),
    const Note('=', 206, 38, size: 15), ...matrixMarks(const [['5', '4'], ['1', '2']], 222, 38, marked: const {(0, 1)}, tint: Tint.orange),
  ]),
  '9.1:steps': chain('This is how one column is made. Repeat it for each vector of B.', const [
    (r'$b_j$', 'take it from B'), (r'$f(b_j)$', 'use the formula'), (r'$[f(b_j)]_C$', 'solve in C'),
  ]),
  '9.2:swap': Figure('S stretches the first component by 2, T exchanges the components. The order changes the result.', 116, graphMarks(const {
    'a': Node('(1, 0)', 45, 26, look: Look.box, width: 62, tint: Tint.soft, fill: .1), 'b': Node('(2, 0)', 175, 26, look: Look.box, width: 62, tint: Tint.blue, fill: .14), 'c': Node('(0, 2)', 305, 26, look: Look.box, width: 62, tint: Tint.orange, fill: .2),
    'd': Node('(1, 0)', 45, 92, look: Look.box, width: 62, tint: Tint.soft, fill: .1), 'e': Node('(0, 1)', 175, 92, look: Look.box, width: 62, tint: Tint.blue, fill: .14), 'f': Node('(0, 1)', 305, 92, look: Look.box, width: 62, tint: Tint.orange, fill: .2),
  }, const [Link('a', 'b', label: 'first S'), Link('b', 'c', label: 'then T'), Link('d', 'e', label: 'first T'), Link('e', 'f', label: 'then S')])),
  '9.3:t0': plot(r'For $f(x,y)=(3x+y,2y)$ both arrows keep their direction. $b_1$ is stretched by 3, $b_2$ by 2.', [
    path(const [(0, 0), (3, 0)], arrow: true, label: r'$3b_1$', side: Side.above), path(const [(0, 0), (1, 0)], arrow: true, width: 3.4), words(r'$b_1$', .8, 0, side: Side.above),
    path(const [(0, 0), (2, -2)], arrow: true, tint: Tint.orange, label: r'$2b_2$', side: Side.right), path(const [(0, 0), (1, -1)], arrow: true, width: 3.4, tint: Tint.orange), words(r'$b_2$', .55, -.75, side: Side.left),
  ], minX: -1.6, maxX: 4.6, minY: -2.4, maxY: .8, left: 20, height: 164, under: 8),
  '9.5:lost': Figure(r'$g$ sends $(1,5)$ to 1, and $f$ sends 1 to $(1,2)$. The number 5 is lost.', 68, graphMarks(const {
    'a': Node('(1, 5)', 45, 42, look: Look.box, width: 62, tint: Tint.blue, fill: .14), 'b': Node('1', 175, 42, look: Look.box, width: 50, tint: Tint.soft, fill: .1), 'c': Node('(1, 2)', 305, 42, look: Look.box, width: 62, tint: Tint.orange, fill: .2),
  }, const [Link('a', 'b', label: r'$g$'), Link('b', 'c', label: r'$f$')])),
  '9.6:factors': chain(r'$A^{\prime}$ is a product of three matrices. The outer two can always be undone.', const [
    (r'$P$', 'always\ninvertible'), (r'$A$', 'the question'), (r'$Q^{-1}$', 'always\ninvertible'),
  ], boxHeight: 56),
  '10.1:direction': Figure('A whole line of inputs is sent to the single point 0. Its direction is the basis of the kernel.', 130, const [
    Box(8, 8, 150, 114, tint: Tint.soft), Note('domain', 14, 20, side: Side.right, size: 12), Stroke([(30, 112), (140, 30)], tint: Tint.orange, width: 2.4), Note('kernel', 104, 44, side: Side.left, size: 12),
    Oval(85, 71, 4, 4, tint: Tint.text, fill: 1, line: false), Box(214, 8, 128, 114, tint: Tint.soft), Note('codomain', 220, 20, side: Side.right, size: 12),
    Oval(278, 71, 4, 4, tint: Tint.orange, fill: 1, line: false), Note('0', 284, 71, side: Side.right), Stroke([(124, 48), (270, 68)], arrow: true), Stroke([(93, 73), (270, 72)], arrow: true), Stroke([(50, 100), (270, 76)], arrow: true),
  ]),
  '10.2:stretch': plot(r'In the basis $B$ the map only stretches: $b_1$ by 4 and $b_2$ by 3. So $M$ is diagonal.', [
    path(const [(0, 0), (4, 4)], arrow: true, label: r'$4b_1$', side: Side.right), path(const [(0, 0), (1, 1)], arrow: true, width: 3.4), words(r'$b_1$', 1, .9, side: Side.right),
    path(const [(0, 0), (0, 3)], arrow: true, tint: Tint.orange, label: r'$3b_2$', side: Side.left), path(const [(0, 0), (0, 1)], arrow: true, width: 3.4, tint: Tint.orange), words(r'$b_2$', 0, .8, side: Side.left),
  ], minX: -2, maxX: 7, minY: -.4, maxY: 4.4, left: 20, height: 180, under: 8),
  '10.3:t0': Figure(r'Left the kernel of $f(x,y)=(x+3y,2x+6y)$, right its image. Both are lines, but in different planes.', 148, [
    ...plotMarks([path(const [(-3.6, 1.2), (3.6, -1.2)], tint: Tint.orange), dot(-3, 1, label: '(−3, 1)', side: Side.above)], minX: -4, maxX: 4, minY: -3, maxY: 3, left: 6, right: 146, top: 16, bottom: 122),
    ...plotMarks([path(const [(-1.5, -3), (1.5, 3)]), dot(1, 2, label: '(1, 2)', side: Side.right)], minX: -4, maxX: 4, minY: -3, maxY: 3, left: 194, right: 334, top: 16, bottom: 122),
    const Note('domain', 76, 124, side: Side.below, size: 12), const Note('codomain', 264, 124, side: Side.below, size: 12),
  ]),
  '10.3:balance': grid('The three possible divisions of the two dimensions. The sum is always 2.', const [
    ['0', '2', '2'], ['1', '1', '2'], ['2', '0', '2'],
  ], columns: const ['dim kernel', 'dim image', 'Sum'], rows: const ['rank 2', 'rank 1', 'rank 0'], names: 60, row: 30, marked: const {(1, 0), (1, 1)}),
  '10.4:commute': Figure('Two diagonal matrices give the same product in both orders. Only the diagonal numbers meet.', 78, [
    ...matrixMarks(const [['2', '0'], ['0', '3']], 30, 38, marked: const {(0, 0), (1, 1)}), const Note(r'$\cdot$', 110, 38, size: 18), ...matrixMarks(const [['5', '0'], ['0', '4']], 122, 38, marked: const {(0, 0), (1, 1)}),
    const Note('=', 206, 38, size: 15), ...matrixMarks(const [['10', '0'], ['0', '12']], 222, 38, marked: const {(0, 0), (1, 1)}, tint: Tint.orange),
  ]),
  '10.5:sizes': Figure('The orange numbers in the middle belong to the space between the maps. They must agree and disappear.', 82, const [
    Note(r'$G$', 70, 14, size: 15), Note(r'$F$', 180, 14, size: 15), Note(r'$GF$', 296, 14, size: 15), Note('=', 240, 44, size: 16), Note(r'$\cdot$', 125, 44, size: 18),
    Box(34, 28, 72, 32, tint: Tint.soft, fill: .08), Note('2  ×', 60, 44, size: 14), Note('3', 90, 44, size: 14, tint: Tint.orange, bold: true),
    Box(144, 28, 72, 32, tint: Tint.soft, fill: .08), Note('3', 162, 44, size: 14, tint: Tint.orange, bold: true), Note('×  2', 192, 44, size: 14), Box(260, 28, 72, 32, tint: Tint.blue, fill: .14), Note('2  ×  2', 296, 44, size: 14),
    Stroke([(90, 62), (90, 72), (162, 72), (162, 62)], tint: Tint.orange),
  ]),
  '10.6:echelon': Figure('The pivots are orange. The third column has none, so its variable is free.', 104, [
    ...matrixMarks(const [['1', '1', '1'], ['0', '1', '−1'], ['0', '0', '0']], 122, 40, marked: const {(0, 0), (1, 1)}, tint: Tint.orange),
    for (final (i, name) in const ['x', 'y', 'z'].indexed) Note(name, 141 + i * 30.0, 80, side: Side.below), const Note('free', 214, 90, side: Side.right, size: 12), const Note('zero row', 232, 64, side: Side.right, size: 12),
  ]),
  '3.6:growth': plot(r'$3n$ is larger at first. From $n=4$ on the powers of two are ahead, and the distance grows.', [
    path([for (var n = 1; n < 6; n++) (n * 1.0, math.pow(2, n) * 1.0)], label: r'$2^{n}$', side: Side.right), path([for (var n = 1; n < 6; n++) (n * 1.0, n * 3.0)], tint: Tint.orange, label: r'$3n$', side: Side.right),
    for (var n = 1; n < 6; n++) ...[dot(n * 1.0, math.pow(2, n) * 1.0, tint: Tint.blue), dot(n * 1.0, n * 3.0, tint: Tint.orange), guide(n * 1.0, 0, onX: '$n')],
  ], maxX: 5.8, maxY: 33, x: 'n', height: 190),
  '4.2:diagonals': Figure('Each diagonal is finite. So every pair is reached after finitely many steps.', 168, [
    for (var a = 1; a <= 4; a++) for (var b = 1; b <= 4; b++) if (a + b <= 5) Note('$a/$b', 70 + (b - 1) * 70, 18 + (a - 1) * 44, size: 14) else Note('…', 70 + (b - 1) * 70, 18 + (a - 1) * 44, tint: Tint.soft),
    for (var a = 1; a <= 3; a++) for (var b = 2; a + b <= 5; b++) if ((70 + (b - 1) * 70.0, 18 + (a - 1) * 44.0) case (final x, final y)) Stroke([(x - 17, y + 11), (x - 53, y + 33)], tint: (a + b).isOdd ? Tint.blue : Tint.orange, width: 1.4, arrow: true),
  ]),
};

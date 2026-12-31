import 'dart:math' as math;
import '../figure.dart';
import '../figure_kinds.dart';
import 'figures.dart';

// Three sets in a frame, with the parts that are asked for coloured.
const _a = Oval(150, 52, 50, 36), _b = Oval(200, 52, 50, 36), _c = Oval(175, 92, 50, 36);

List<Mark> _relation(double x, String name, List<Link> links) => [
  ...graphMarks({'1': Node('1', x, 24, width: 26), '2': Node('2', x - 24, 78, width: 26), '3': Node('3', x + 24, 78, width: 26)}, links),
  Note(name, x, 112, side: Side.below, size: 13, gap: 0),
];

/// Arrows from 0 that a map only makes longer: before in blue, after in orange.
Figure _stretch(String caption, List<(Point, double, String, Side)> arrows, {required double minX, required double maxX, required double minY, required double maxY, double height = 200}) => plot(caption, [
  for (final ((x, y), factor, label, side) in arrows) ...[
    path([(0, 0), (x * factor, y * factor)], arrow: true, tint: Tint.orange), path([(0, 0), (x, y)], arrow: true, width: 3.2), words(label, x * factor, y * factor, side: side),
  ],
], minX: minX, maxX: maxX, minY: minY, maxY: maxY, left: 10, height: height, under: 8);

/// The drawings in the practice tasks of Mathematics I, by the block behind which they stand.
final Map<String, Figure> mathsPracticeFigures = {
  '1.4:ms5': Figure(r'Only a vowel and an odd number can break the rule.', 92, [
    for (final (i, (sign, turn)) in const [('U', true), ('T', false), ('9', true), ('2', false)].indexed) if (52.0 + i * 82 case final x) ...[
      Box(x - 22, 4, 44, 56, tint: turn ? Tint.orange : Tint.soft, fill: turn ? .25 : .08), Note(sign, x, 32, size: 22, bold: true),
      Note(turn ? 'turn over' : 'leave', x, 62, side: Side.below, size: 12, bold: turn),
    ],
  ]),
  '2.1:ms0': Figure(r'Coloured: everything except the part that is in A but not in B.', 92, pairMarks(175, 34, r'$(A\setminus B)^{c}=A^{c}\cup B$', middle: true, right: true, rest: true)),
  '2.1:ms2': Figure(r'Coloured: in C, and also in A or in B.', 156, const [
    Overlap([_c, _a]), Overlap([_c, _b], outside: [_a]), Box(80, 6, 190, 128, tint: Tint.soft), _a, _b, _c,
    Note('A', 116, 42), Note('B', 234, 42), Note('C', 175, 114), Note(r'$(A\cup B)\cap C$', 175, 136, side: Side.below, size: 13, gap: 3),
  ]),
  '2.5:ms6': plot(r'$g(x)=x^{2}+1$: 1 and $-1$ have the same image, and 0 is not reached.', [
    path(const [(-1, 2), (1, 2)], tint: Tint.soft, dashed: true, width: 1.2), curve((x) => x * x + 1, -1.75, 1.75, label: 'g', side: Side.right),
    dot(-1, 2, label: '(−1, 2)', side: Side.left), dot(1, 2, label: '(1, 2)', side: Side.right), dot(0, 0, tint: Tint.orange, label: 'never reached', side: Side.belowRight),
  ], minX: -3, maxX: 3, minY: -.7, maxY: 4.2, left: 10, height: 176, under: 8),
  '2.6:ms3': Figure(r'All of C is reached, but $f$ misses the 2 in B.', 130,
    twoMapsMarks(const [['1'], ['1', '2'], ['1']], const [(0, 0)], const [(0, 0), (1, 0)], names: const ['A', 'B', 'C = D'], maps: const ['f', r'$h\circ g$'], missed: const {1})),
  '3.1:ms4': Figure('The arrows of the four relations. A loop at a number stands for a pair such as (1,1).', 134, [
    ..._relation(46, r'$R_1$', const [Link('1', '1', side: Side.right), Link('2', '2', side: Side.below), Link('3', '3', side: Side.below), Link('2', '3', bend: 5), Link('3', '2', bend: 5)]),
    ..._relation(132, r'$R_2$', const [Link('1', '3'), Link('3', '2'), Link('1', '2')]),
    ..._relation(218, r'$R_3$', const [Link('1', '3', bend: 5), Link('3', '1', bend: 5), Link('2', '3')]),
    ..._relation(304, r'$R_4$', const [Link('1', '1', side: Side.right)]),
  ]),
  '3.3:ms2': Figure(r'$2+4+6+8$ is two times $1+2+3+4$. The two stairs of dots fill 4 rows of 5.', 122, [
    for (var row = 0; row < 4; row++) for (var i = 0; i < 5; i++)
      Oval(82 + i * 25, 16 + row * 24, 8, 8, tint: i <= row ? Tint.blue : Tint.orange, fill: .85, line: false),
    const Note('4 rows', 62, 52, side: Side.left, size: 12), const Note('5 dots each', 132, 102, side: Side.below, size: 12),
    const Note('blue: 1 + 2 + 3 + 4\norange: 4 + 3 + 2 + 1', 204, 52, side: Side.right, size: 12, gap: 0),
  ]),
  '3.6:ms4': plot(r'$3n$ is the stronger bound: it lies above $2n+1$ from $n=2$ on.', [
    path(const [(1, 3), (2, 9), (3, 27)], label: r'$3^{n}$', side: Side.left), path(const [(1, 3), (2, 6), (3, 9)], tint: Tint.orange, label: r'$3n$'), path(const [(1, 3), (2, 5), (3, 7)], tint: Tint.teal, label: r'$2n+1$', side: Side.belowRight),
    for (final (x, y, tint) in const [(1.0, 3.0, Tint.text), (2.0, 9.0, Tint.blue), (3.0, 27.0, Tint.blue), (2.0, 6.0, Tint.orange), (3.0, 9.0, Tint.orange), (2.0, 5.0, Tint.teal), (3.0, 7.0, Tint.teal)]) dot(x, y, tint: tint),
    for (var n = 1; n < 4; n++) guide(n * 1.0, 0, onX: '$n'),
  ], maxX: 3.6, maxY: 28, x: 'n', height: 200),
  '4.2:ms1': Figure('Each natural number gets one odd integer, and none is left out.', 104, [
    for (final (i, value) in const ['1', '−1', '3', '−3', '5', '−5', '…'].indexed) if (88.0 + i * 38 case final x) ...[
      Note(i == 6 ? '…' : '${i + 1}', x, 14), Stroke([(x, 26), (x, 54)], arrow: true, tint: Tint.blue), Note(value, x, 68)],
    const Note(r'$n$', 34, 14, size: 13), const Note(r'in $U$', 34, 68, size: 13), const Note(r'even $n$ go to negative numbers', 200, 84, side: Side.below, size: 12, gap: 0),
  ]),
  '4.6:ms3': Figure('With 4 people the two groups share 2 people. With 2 people they share nobody.', 100, [
    for (final (x, people, wide) in const [(92.0, 4, 60.0), (270.0, 2, 30.0)]) ...[
      if (people == 4) const Overlap([Oval(74, 36, 60, 28), Oval(110, 36, 60, 28)]),
      Oval(people == 4 ? x - 18 : x - 34, 36, wide, 28, tint: Tint.blue), Oval(people == 4 ? x + 18 : x + 34, 36, wide, 28, tint: Tint.orange),
      for (var i = 0; i < people; i++) Oval(x + (i - (people - 1) / 2) * (people == 4 ? 38 : 68), 36, 5, 5, fill: 1, line: false),
    ],
    const Note('connected', 92, 68, side: Side.below, size: 12.5), const Note('not connected', 270, 68, side: Side.below, size: 12.5, bold: true),
  ]),
  '5.2:ms1': Figure('Every month already has 3 guests. So guest 37 makes a fourth one somewhere.', 104, [
    for (var i = 0; i < 12; i++) if ((6 + (i % 6) * 48.0, 4 + (i ~/ 6) * 50.0) case (final x, final y)) ...[
      Box(x, y, 42, 42, tint: Tint.soft), for (var k = 0; k < 3; k++) Oval(x + 10 + k * 11, y + 15, 4, 4, tint: Tint.blue, fill: 1, line: false),
      Note('${i + 1}', x + 21, y + 32, size: 10.5)],
    const Oval(320, 26, 5, 5, tint: Tint.orange, fill: 1, line: false), const Note('37', 320, 34, side: Side.below, size: 12, bold: true),
  ]),
  '5.3:ms4': plot(r'Multiplying by $i$ turns by 90 degrees. So the four numbers stay among themselves.', [
    path([for (var i = 0; i <= 72; i++) (math.cos(i * math.pi / 36), math.sin(i * math.pi / 36))], tint: Tint.soft, width: 1.2),
    for (var i = 0; i < 4; i++) path([for (var k = 3; k <= 15; k++) (1.0 * math.cos((i * 18 + k) * math.pi / 36), 1.0 * math.sin((i * 18 + k) * math.pi / 36))], arrow: true),
    dot(1, 0, label: '1', side: Side.aboveRight, tint: Tint.orange), dot(0, 1, label: 'i', side: Side.aboveRight, tint: Tint.orange), dot(-1, 0, label: '−1', side: Side.aboveLeft, tint: Tint.orange), dot(0, -1, label: '−i', side: Side.belowRight, tint: Tint.orange),
  ], minX: -1.5, maxX: 1.5, minY: -1.35, maxY: 1.35, left: 85, right: 265, height: 190, under: 8),
  '5.6:ms3': chain('At each position one digit less is left.', const [('10', '1st'), ('9', '2nd'), ('8', '3rd'), ('7', '4th'), ('6', '5th')], arrows: false, size: 16),
  '6.3:ms5': Figure(r'In the triangle of binomial coefficients each number is the sum of the two above it: $4+6=10$.', 158, [
    for (var n = 0; n < 6; n++) for (var k = 0; k <= n; k++) if ((n == 4 && (k == 1 || k == 2), n == 5 && k == 2) case (final from, final to)) ...[
      if (from || to) Oval(175 + (k - n / 2) * 46, 14 + n * 26, 14, 11, tint: to ? Tint.orange : Tint.blue, fill: .25),
      Note('${[for (var i = 0; i < k; i++) i].fold(1, (value, i) => value * (n - i) ~/ (i + 1))}', 175 + (k - n / 2) * 46, 14 + n * 26),
    ],
  ]),
  '6.4:ms3': Figure('Each student is counted in exactly one part. The seven parts add up to 120.', 196, const [
    Overlap([Oval(130, 72, 80, 62), Oval(220, 72, 80, 62), Oval(175, 126, 80, 62)]),
    Oval(130, 72, 80, 62), Oval(220, 72, 80, 62), Oval(175, 126, 80, 62),
    Note('English', 62, 20, side: Side.above, size: 12, gap: 0, bold: true), Note('French', 290, 20, side: Side.above, size: 12, gap: 0, bold: true), Note('Spanish', 268, 168, side: Side.right, size: 12, gap: 0, bold: true),
    Note('65', 92, 60, size: 14), Note('8', 262, 60, size: 14), Note('17', 175, 164, size: 14), Note('7', 175, 44, size: 14), Note('13', 118, 108, size: 14), Note('5', 232, 108, size: 14), Note('5', 175, 90, size: 14, bold: true),
  ]),
  '6.5:ms4': columns('Take away, add back, take away: each step corrects the one before.', [
    column('all', 60, '60'), column('one keeps', 24, '− 36', from: 60, tint: Tint.orange), column('two keep', 33, '+ 9', from: 24, tint: Tint.teal), column('three keep', 32, '− 1', from: 33, tint: Tint.orange), column('result', 32, '32'),
  ], steps: true, height: 176),
  '6.6:ms1': Figure('Divide by 2 again and again. The remainders from right to left are 111010.', 98, [
    for (final (i, value) in const ['58', '29', '14', '7', '3', '1', '0'].indexed) if (26.0 + i * 49 case final x) ...[
      Note(value, x, 16, size: 14, bold: i == 0), if (i < 6) ...[Stroke([(x + 13, 16), (x + 36, 16)], arrow: true), Note(const ['0', '1', '0', '1', '1', '1'][i], x + 25, 38, size: 14)]],
    const Stroke([(306, 60), (40, 60)], tint: Tint.orange, arrow: true, width: 2), const Note('read the remainders this way', 175, 64, side: Side.below, size: 12),
  ]),
  '7.1:ms4': plot(r'$z=2+2i$ lies on the diagonal. Its distance from 0 is $2\sqrt{2}$.', [
    guide(2, 2, onX: '2', onY: '2'), path(const [(0, 0), (2, 2)], arrow: true), dot(2, 2, label: r'$z=2+2i$', side: Side.right),
    path([for (var i = 0; i <= 12; i++) (.7 * math.cos(i * math.pi / 48), .7 * math.sin(i * math.pi / 48))], tint: Tint.orange), words(r'$\pi/4$', .75, .3, side: Side.right), words(r'$2\sqrt{2}$', .95, 1.15, side: Side.aboveLeft),
  ], minX: -.8, maxX: 4, minY: -.3, maxY: 2.6, x: 'Re', y: 'Im', left: 20, height: 180, under: 18),
  '7.3:ms6': plot('The three solutions lie on a circle with radius 3, each 120 degrees further.', [
    path([for (var i = 0; i <= 72; i++) (3 * math.cos(i * math.pi / 36), 3 * math.sin(i * math.pi / 36))], tint: Tint.soft, width: 1.2),
    for (final (angle, label, side) in const [(30, r'$z_0$', Side.aboveRight), (150, r'$z_1$', Side.aboveLeft), (270, r'$z_2=-3i$', Side.belowRight)]) if ((3 * math.cos(angle * math.pi / 180), 3 * math.sin(angle * math.pi / 180)) case (final x, final y)) ...[
      path([(0, 0), (x, y)]), dot(x, y, label: label, side: side, tint: Tint.orange)],
  ], minX: -4, maxX: 4, minY: -3.8, maxY: 3.4, x: 'Re', y: 'Im', left: 65, right: 285, height: 214, under: 8),
  '8.4:ms3': plot(r'$g$ moves every point down by 3, even the zero vector.', [
    path(const [(0, 0), (0, -3)], tint: Tint.orange, arrow: true), path(const [(2, 1), (2, -2)], tint: Tint.orange, arrow: true),
    dot(0, 0, label: '(0, 0)', side: Side.aboveLeft), dot(2, 1, label: '(2, 1)', side: Side.aboveRight), dot(0, -3, label: '(0, −3)', side: Side.left), dot(2, -2, label: '(2, −2)', side: Side.right),
  ], minX: -3, maxX: 5, minY: -3.5, maxY: 1.6, x: 'x', y: 'y', left: 10, height: 180, under: 8),
  '8.6:ms5': Figure('First F, then G. The sizes fit because both have the 3 in the middle.', 92, [
    ...graphMarks(const {'a': Node(r'$\mathbb{R}^{2}$', 40, 34, look: Look.box, tint: Tint.blue, fill: .12, size: 14), 'b': Node(r'$\mathbb{R}^{3}$', 175, 34, look: Look.box, tint: Tint.blue, fill: .12, size: 14), 'c': Node(r'$\mathbb{R}^{2}$', 310, 34, look: Look.box, tint: Tint.blue, fill: .12, size: 14)},
      const [Link('a', 'b', label: 'F'), Link('b', 'c', label: 'G'), Link('a', 'c', bend: -24, tint: Tint.orange)]),
    const Note(r'$GF$, a $2\times 2$ matrix', 175, 78, side: Side.below, size: 13, gap: 0), const Note(r'$3\times 2$', 107, 36, side: Side.below, size: 11.5), const Note(r'$2\times 3$', 243, 36, side: Side.below, size: 11.5),
  ]),
  '8.7:ms0': Figure(r'The first row with the vector gives 4. In the same way the second row gives 3.', 82, [
    ...matrixMarks(const [['2', '0', '1'], ['1', '−1', '3']], 40, 40, marked: const {(0, 0), (0, 1), (0, 2)}), const Note(r'$\cdot$', 152, 40, size: 18),
    ...matrixMarks(const [['1'], ['4'], ['2']], 166, 40, marked: const {(0, 0), (1, 0), (2, 0)}), const Note('=', 224, 40, size: 15),
    ...matrixMarks(const [['4'], ['3']], 244, 40, marked: const {(0, 0)}, tint: Tint.orange),
  ]),
  '9.1:ms5': coordinateSquare('Above are the vectors, below their coordinates. M leads from the lower left to the lower right.', const ['(5, 2)', '(3, 12, 6)', '(3, 2)', '(−9, 6, 6)'], 'f', 'M', 'coordinates in B', 'coordinates in C'),
  '9.3:ms3': _stretch('(1, 2) becomes five times as long, and (1, −2) stays as it is.', const [((1, 2), 5, '(5, 10)', Side.right), ((1, -2), 1, '(1, −2)', Side.right)], minX: -4, maxX: 8, minY: -3, maxY: 10.6),
  '9.4:ms6': plot(r'$(7,3)$ is four times $(2,1)$ and then one step back along $(1,1)$.', [
    path(const [(0, 0), (8, 4)], arrow: true), path(const [(8, 4), (7, 3)], arrow: true, tint: Tint.orange, width: 2.4), dot(7, 3, label: '(7, 3)', side: Side.belowRight),
    for (var i = 1; i < 4; i++) dot(2.0 * i, 1.0 * i, tint: Tint.blue), words(r'$4\cdot(2,1)$', 3.6, 2.1, side: Side.aboveLeft), words(r'$-(1,1)$', 8, 4, side: Side.right),
  ], minX: -.4, maxX: 10, minY: -.4, maxY: 4.6, x: 'x', y: 'y', left: 10, height: 170, under: 10),
  '9.5:ms4': Figure(r'$f\circ g$ brings every $v$ back to itself. So $g$ keeps them apart, and $f$ reaches all of V.', 130,
    twoMapsMarks(const [['1', '2'], ['a', 'b', 'c'], ['1', '2']], const [(0, 0), (1, 1)], const [(0, 0), (1, 1), (2, 1)], names: const ['V', 'U', 'V'], maps: const ['g', 'f'])),
  '9.6:ms1': coordinateSquare("From the lower left up with P, along A and down again: this is A'.", const [r'$[v]_{B}$', r'$[f(v)]_{B}$', r"$[v]_{B'}$", r"$[f(v)]_{B'}$"], 'A', "A'", 'P', 'P', back: true),
  '10.2:ms1': _stretch('Along (1, 1) the map stretches by 4, along (1, −1) by 2.', const [((1, 1), 4, '(4, 4)', Side.right), ((1, -1), 2, '(2, −2)', Side.right)], minX: -4, maxX: 8, minY: -2.6, maxY: 4.4, height: 176),
  '10.3:ms3': Figure(r'The whole line on the left goes to 0. All other points land on the line on the right.', 172, [
    ...plotMarks([path(const [(-1, -3), (1, 3)]), dot(0, 0, tint: Tint.orange), words('(1, 3)', 1, 3, side: Side.right)], minX: -2.2, maxX: 2.2, minY: -3.3, maxY: 3.3, left: 4, right: 134, top: 22, bottom: 146),
    const Stroke([(156, 84), (188, 84)], arrow: true, width: 2), const Note('f', 172, 80, side: Side.above, size: 14),
    ...plotMarks([path(const [(-1.6, -3.2), (1.6, 3.2)]), dot(0, 0, tint: Tint.orange), dot(1, 2, tint: Tint.blue, label: '(1, 2)', side: Side.right)], minX: -2.2, maxX: 2.2, minY: -3.3, maxY: 3.3, left: 200, right: 334, top: 22, bottom: 146),
    const Note('kernel', 69, 150, side: Side.below, size: 12.5, bold: true), const Note('image', 267, 150, side: Side.below, size: 12.5, bold: true),
  ]),
};

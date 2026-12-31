import 'dart:math' as math;
import '../figure.dart';
import '../figure_kinds.dart';
import 'extra_figures.dart';
import 'bwl_figures.dart' show stackMarks;

// Drawings for the pages of VWL. `3.7:d` stands at the end of page 3.7, `7.7:s1` behind the block with this id.

const _b = Look.box;

/// A game of two players: the payoff of the row player stands first. The best answers to the other player are underlined.
Figure _game(String caption, String row, String column, List<String> choices, List<List<(String, String)>> cells, {(int, int)? marked}) => Figure(caption, 160, [
  Note(column, 226, 8, bold: true, size: 12), Note(row, 0, 46, side: Side.right, bold: true, size: 12, gap: 0),
  for (final (i, name) in choices.indexed) ...[Note(name, 164 + i * 124, 30, size: 12), Note(name, 0, 78 + i * 54, side: Side.right, size: 12, gap: 0)],
  for (final (r, line) in cells.indexed) for (final (c, (first, second)) in line.indexed) ...[
    Box(104 + c * 124, 54 + r * 54, 120, 50, tint: marked == (r, c) ? Tint.orange : Tint.soft, fill: marked == (r, c) ? .22 : .05),
    Note(first.replaceAll('*', ''), 138 + c * 124, 79 + r * 54, tint: Tint.blue, bold: first.contains('*'), size: 15), Note(second.replaceAll('*', ''), 190 + c * 124, 79 + r * 54, tint: Tint.teal, bold: second.contains('*'), size: 15),
    if (first.contains('*')) Stroke([(126 + c * 124, 93 + r * 54), (150 + c * 124, 93 + r * 54)], tint: Tint.blue, width: 2),
    if (second.contains('*')) Stroke([(178 + c * 124, 93 + r * 54), (202 + c * 124, 93 + r * 54)], tint: Tint.teal, width: 2),
  ],
]);

/// Small charts next to each other, each with its name below.
Figure _charts(String caption, List<(String, List<Item>)> charts, {double maxX = 10, double maxY = 10, String x = '', String y = '', double height = 100}) => Figure(caption, height + 70, [
  for (final (i, (name, items)) in charts.indexed) if (350 / charts.length case final width) ...[
    ...plotMarks(items, maxX: maxX, maxY: maxY, left: i * width + 22, right: (i + 1) * width - 20, top: 26, bottom: 26 + height, x: x, y: y),
    Note(name, (i + .5) * width, 26 + height + 18, side: Side.below, size: 12, bold: true, gap: 2),
  ],
]);

/// People as circles in one row; the first [ones] are coloured.
List<Mark> _people(double y, int all, int ones, Tint tint, {double left = 20, double step = 34, Tint rest = Tint.soft}) => [
  for (var i = 0; i < all; i++) ...[
    Oval(left + i * step, y, 6, 6, tint: i < ones ? tint : rest, fill: .5), Stroke([(left + i * step - 9, y + 20), (left + i * step - 6, y + 9), (left + i * step + 6, y + 9), (left + i * step + 9, y + 20)], tint: i < ones ? tint : rest),
  ],
];

/// The preferences of the three groups of voters, best on top.
List<Mark> _votes(List<(String, String)> groups, {String win = '', String second = ''}) => [
  for (final (i, (name, order)) in groups.indexed) if (350 / groups.length case final width) ...[
    Note(name, (i + .5) * width, 8, bold: true, size: 12),
    for (final (r, letter) in order.split('').indexed) ...[
      Box((i + .5) * width - 26, 20 + r * 28, 52, 25, tint: letter == win ? Tint.orange : letter == second ? Tint.blue : Tint.soft, fill: letter == win || letter == second ? .22 : .06), Note(letter, (i + .5) * width, 32.5 + r * 28, bold: true),
    ],
  ],
];

/// How willing the three flatmates are to pay (the frame) and what each one pays (the filled part).
Figure _dishwasher(String caption, List<double> worth, List<double> pays) => Figure(caption, 172, [
  for (final (i, r) in worth.indexed) if ((62.0 + i * 113, 138.0) case (final x, final ground)) ...[
    Box(x - 30, ground - r * .75, 60, r * .75, tint: Tint.blue, fill: .06, radius: 2),
    Box(x - 30, ground - pays[i] * .75, 60, pays[i] * .75, tint: Tint.orange, fill: .28, radius: 2),
    Note('€${r.round()}', x, ground - math.max(r, pays[i]) * .75, side: Side.above, bold: true, gap: 3), Note('pays ${pays[i].round()}', x, ground - pays[i] * .375, size: 11.5),
    Note('flatmate ${i + 1}', x, 142, side: Side.below, size: 12, gap: 3),
  ],
  const Stroke([(10, 138), (340, 138)], tint: Tint.soft),
]);

/// The population from the highest to the lowest risk. The first part, up to [border], is insured.
Figure _selection(String caption, double border) => plot(caption, [
  area([(0, 0), (0, 9), (border, 9 - .8 * border), (border, 0)], tint: Tint.teal, fill: .16), path(const [(0, 9), (10, 1)], tint: Tint.text), path(const [(0, 9.8), (10, 2.4)], tint: Tint.blue),
  path([(0, 9 - .4 * border), (10, 9 - .4 * border)], tint: Tint.orange, dashed: true), guide(border, 9 - .4 * border), words('price', 9.2, 9.7 - .4 * border), words('insured', border / 2, .9, size: 12),
  if (border < 9) words('not insured', (10 + border) / 2, .9, size: 12), words('damage', 1.5, border == 6.5 ? 5.2 : 6.2, size: 12), words('would pay', 3.3, 8.9, size: 12),
], maxX: 10, maxY: 10, x: '1', y: '€', height: 190);

final vwlPageFigures = <String, Figure>{
  ...extraVwlFigures,
  // ---- 1
  '1.5:d': Figure('Needs are larger than the resources, so three questions must be answered.', 150, [
    const Box(1, 4, 348, 26, tint: Tint.orange, fill: .18), const Note('needs', 175, 17, bold: true), const Box(1, 36, 170, 26, tint: Tint.blue, fill: .18), const Note('resources', 86, 49, bold: true), const Note('scarcity', 260, 49, size: 12.5), const Box(175, 36, 174, 26, tint: Tint.soft),
    for (final (i, text) in const ['What?', 'How?', 'For whom?'].indexed) ...[Box(i * 120 + 1, 104, 108, 32, tint: Tint.teal, fill: .14), Note(text, i * 120 + 55, 120, bold: true), Stroke([(262 - (2 - i) * 40, 66), (i * 120 + 55, 100)], arrow: true, tint: Tint.soft)],
  ]),
  '1.6:d': const Figure('Three levels, from one person to the whole economy.', 174, [
    Box(1, 1, 348, 172, tint: Tint.teal, fill: .1), Note('3  The whole economy', 14, 18, side: Side.right, bold: true, gap: 0), Box(20, 36, 310, 124, tint: Tint.blue, fill: .12), Note('2  Interaction on markets', 32, 54, side: Side.right, bold: true, gap: 0),
    Box(40, 74, 190, 74, tint: Tint.orange, fill: .18), Note('1  Individual decisions', 52, 92, side: Side.right, bold: true, gap: 0), Note('households, producers', 52, 122, side: Side.right, size: 12, gap: 0), Note('micro', 324, 122, side: Side.left, size: 12), Note('macro', 344, 18, side: Side.left, size: 12),
  ]),
  '1.7:d': Figure('Households and producers decide for themselves and meet on markets.', 112, graphMarks(const {
    'h': Node('Households', 54, 56, look: _b, tint: Tint.blue, fill: .12, bold: true), 'p': Node('Producers', 300, 56, look: _b, tint: Tint.orange, fill: .16, bold: true),
  }, const [Link('h', 'p', bend: -28, label: 'money, work'), Link('p', 'h', bend: -28, label: 'goods, wages', side: Side.below)])),
  '1.8:d': tree('Kinds of markets and what is traded there.', const Branch('Markets', [
    Branch('Goods', [], Tint.blue, .12, 'products'), Branch('Financial', [], Tint.teal, .12, 'shares'), Branch('Labour', [], Tint.orange, .12, 'work'), Branch('Credit', [], Tint.blue, .12, 'loans'),
  ]), look: _b, level: 58, height: 112),
  '1.9:d': plot('Economic growth is the long trend. Business cycles are the ups and downs around it.', [
    path(const [(0, 2), (10, 8)], tint: Tint.soft, dashed: true), curve((x) => 2 + .6 * x + 1.1 * math.sin(x * 1.7), 0, 10), words('growth', 8.6, 5.4), words('cycles', 3.4, 7),
  ], maxX: 10, maxY: 10, x: 'Time', y: 'BIP', height: 176),
  '1.10:d': Figure('A decision depends on many things that nobody knows for sure.', 124, graphMarks(const {
    'd': Node('Decision', 300, 62, look: _b, tint: Tint.orange, fill: .16, bold: true), 'e': Node('Expectations', 172, 62, look: _b, tint: Tint.blue, fill: .12), 'a': Node('politics', 46, 16, look: _b), 'b': Node('technology', 46, 62, look: _b), 'c': Node('other people', 48, 108, look: _b),
  }, const [Link('a', 'e'), Link('b', 'e'), Link('c', 'e'), Link('e', 'd')])),
  '1.11:d': plot('If all choose 50, then 2/3 of the average is 33. If all think like this, it is 22, and so on.', [
    path(const [(0, 50), (1, 33.3), (2, 22.2), (3, 14.8), (4, 9.9), (5, 6.6)], tint: Tint.soft, dashed: true), dot(0, 50, label: '50', side: Side.right), dot(1, 33.3, label: '33', side: Side.aboveRight), dot(2, 22.2, label: '22', side: Side.aboveRight), dot(3, 14.8, label: '15', side: Side.aboveRight), dot(4, 9.9, label: '10', side: Side.aboveRight), dot(5, 6.6, label: '7', side: Side.above),
  ], maxX: 5.5, maxY: 60, x: 'steps of thinking', y: 'number', height: 176),
  '1.12:d': Figure('In the stadium: first all sit, then one stands up, in the end all stand and see no better.', 104, [
    for (final (i, up) in const [[0, 0, 0], [0, 1, 0], [1, 1, 1]].indexed) ...[
      for (final (j, stands) in up.indexed) if ((22.0 + i * 122 + j * 30, stands == 1 ? 22.0 : 42.0) case (final x, final y)) ...[Oval(x, y, 6, 6, tint: stands == 1 ? Tint.orange : Tint.blue, fill: .5), Stroke([(x, y + 6), (x, 66)], tint: stands == 1 ? Tint.orange : Tint.blue, width: 2.4)],
      Stroke([(6.0 + i * 122, 68), (98.0 + i * 122, 68)], tint: Tint.soft), Note(const ['all sit', 'one stands', 'all stand'][i], 52.0 + i * 122, 74, side: Side.below, size: 12, gap: 2), if (i < 2) Stroke([(103.0 + i * 122, 46), (121.0 + i * 122, 46)], arrow: true),
    ],
  ]),
  '1.14:d': tree('Ways to study an economic question.', const Branch('Question', [
    Branch('Data', [], Tint.blue, .12, 'statistics,\nsurveys'), Branch('Experiment', [], Tint.teal, .12, 'laboratory\nor field'), Branch('Model', [], Tint.orange, .12, 'theory or\nsimulation'),
  ]), look: _b, level: 58, height: 126),
  // ---- 2
  '2.2:d': Figure('Four people and four pizzas: no scarcity. Four people and two pizzas: scarcity.', 116, [
    for (final (i, pizzas) in const [4, 2].indexed) ...[
      ..._people(16, 4, 4, Tint.blue, left: 24.0 + i * 190), for (var j = 0; j < 4; j++) Oval(24.0 + i * 190 + j * 34, 62, 12, 12, tint: j < pizzas ? Tint.orange : Tint.soft, fill: j < pizzas ? .5 : 0),
      Note(const ['enough for all', 'scarcity'][i], 75.0 + i * 190, 84, side: Side.below, bold: true, size: 12, gap: 3),
    ],
  ]),
  '2.3:d': Figure('Allocation: which scarce good goes to which use?', 124, graphMarks(const {
    'g': Node('Scarce\ngoods', 50, 62, look: _b, tint: Tint.orange, fill: .16, bold: true), 'q': Node('?', 160, 62, tint: Tint.soft, fill: .1), 'a': Node('use A', 290, 16, look: _b, tint: Tint.blue, fill: .12), 'b': Node('use B', 290, 62, look: _b, tint: Tint.blue, fill: .12), 'c': Node('use C', 290, 108, look: _b, tint: Tint.blue, fill: .12),
  }, const [Link('g', 'q'), Link('q', 'a'), Link('q', 'b'), Link('q', 'c')])),
  '2.4:d': Figure('Two ways to share eight pieces between four people. Which one is fair is a value judgement.', 132, [
    for (final (i, shares) in const [[2, 2, 2, 2], [4, 2, 1, 1]].indexed) ...[
      ..._people(86, 4, 4, Tint.blue, left: 24.0 + i * 190), for (final (j, n) in shares.indexed) for (var k = 0; k < n; k++) Box(15.0 + i * 190 + j * 34, 60.0 - k * 15, 18, 12, tint: Tint.orange, fill: .4, radius: 2),
      Note(const ['equal', 'unequal'][i], 75.0 + i * 190, 110, side: Side.below, bold: true, size: 12, gap: 2),
    ],
  ]),
  '2.7:d': cycle('A negotiation ends only when everybody agrees.', const ['Proposal', 'Everybody agrees?', 'Veto', 'Compromise'], rx: 104, height: 164, tints: const [Tint.blue, Tint.orange, Tint.soft, Tint.blue]),
  '2.8:d': const Figure('How many of 100 votes are needed for each kind of majority?', 128, [
    Note('relative', 78, 18, side: Side.left, size: 12), Note('absolute', 78, 56, side: Side.left, size: 12), Note('two thirds', 78, 94, side: Side.left, size: 12),
    Box(86, 6, 106, 24, tint: Tint.orange, fill: .22, radius: 2), Box(192, 6, 79, 24, tint: Tint.soft, fill: .1, radius: 2), Box(271, 6, 78, 24, tint: Tint.soft, fill: .1, radius: 2), Note('40', 139, 18, bold: true), Note('30', 231, 18), Note('30', 310, 18),
    Box(86, 44, 134, 24, tint: Tint.orange, fill: .22, radius: 2), Box(220, 44, 129, 24, tint: Tint.soft, fill: .1, radius: 2), Note('51', 153, 56, bold: true), Note('49', 284, 56),
    Box(86, 82, 176, 24, tint: Tint.orange, fill: .22, radius: 2), Box(262, 82, 87, 24, tint: Tint.soft, fill: .1, radius: 2), Note('67', 174, 94, bold: true), Note('33', 305, 94),
  ]),
  '2.9:d': Figure('Six people wait, but there are only four goods. Who comes late gets nothing.', 80, [
    ..._people(20, 6, 4, Tint.teal, left: 96, step: 42), const Box(6, 10, 60, 34, tint: Tint.orange, fill: .18), const Note('4 goods', 36, 27, size: 12), const Note('get one', 159, 50, side: Side.below, size: 12), const Note('too late', 285, 50, side: Side.below, size: 12),
  ]),
  '2.10:d': const Figure('A rule decides who is inside and who stays outside.', 112, [
    Oval(110, 54, 104, 48, tint: Tint.teal, fill: .14), Note('inclusion:\nhas the feature', 110, 54), Note('exclusion:\ndoes not have it', 290, 54),
  ]),
  '2.13:d': Figure('One person decides and all others follow.', 104, graphMarks(const {
    'r': Node('Ruler', 175, 18, look: _b, tint: Tint.orange, fill: .18, bold: true), 'a': Node('A', 60, 86, tint: Tint.blue, fill: .12), 'b': Node('B', 137, 86, tint: Tint.blue, fill: .12), 'c': Node('C', 213, 86, tint: Tint.blue, fill: .12), 'd': Node('D', 290, 86, tint: Tint.blue, fill: .12),
  }, const [Link('r', 'a'), Link('r', 'b'), Link('r', 'c'), Link('r', 'd')])),
  '2.15:d': Figure('Everybody decides alone. The price brings the plans together.', 88, graphMarks(const {
    'b': Node('Buyers', 48, 30, look: _b, tint: Tint.blue, fill: .12), 'p': Node('Price', 175, 30, look: _b, tint: Tint.orange, fill: .18, bold: true), 's': Node('Sellers', 302, 30, look: _b, tint: Tint.teal, fill: .14),
  }, const [Link('b', 'p'), Link('s', 'p')]) + const [Note('what is it worth\nto me?', 48, 46, side: Side.below, size: 12), Note('is it worth\nselling?', 302, 46, side: Side.below, size: 12)]),
  '2.16:d': Figure('The price does four jobs at the same time.', 150, graphMarks(const {
    'p': Node('Price', 175, 75, look: _b, tint: Tint.orange, fill: .18, bold: true), 'a': Node('signal:\nshows scarcity', 62, 22, look: _b, tint: Tint.blue, fill: .1), 'b': Node('steering:\nto the best use', 290, 22, look: _b, tint: Tint.blue, fill: .1), 'c': Node('coordination:\nbuyer meets seller', 70, 128, look: _b, tint: Tint.blue, fill: .1), 'd': Node('selection:\nentry and exit', 290, 128, look: _b, tint: Tint.blue, fill: .1),
  }, const [Link('p', 'a'), Link('p', 'b'), Link('p', 'c'), Link('p', 'd')])),
  '2.18:d': plot('Pareto optimum: on the curve nobody can win without another one losing. From P both can still win.', [
    curve((x) => math.sqrt(64 - x * x), 0, 8), area([(3.6, 4), (6.93, 4), for (var x = 6.6; x > 3.6; x -= .4) (x, math.sqrt(64 - x * x)), (3.6, 7.14)], tint: Tint.teal), dot(3.6, 4, label: 'P', side: Side.belowLeft), dot(5.66, 5.66, tint: Tint.orange, label: 'optimum', side: Side.aboveRight),
  ], maxX: 10, maxY: 9, x: 'welfare of A', y: 'welfare of B', height: 200),
  '2.20:d': Figure('One side is fixed, the other one is made as large or as small as possible.', 156, _principle()),
  // ---- 3
  '3.3:d': Figure('Companies compete for the same customers with price, quality and service.', 116, graphMarks(const {
    'a': Node('Company A', 50, 22, look: _b, tint: Tint.blue, fill: .12), 'b': Node('Company B', 50, 94, look: _b, tint: Tint.teal, fill: .14), 'c': Node('Customers', 294, 58, look: _b, tint: Tint.orange, fill: .18, bold: true),
  }, const [Link('a', 'c'), Link('b', 'c')]) + const [Note('price, quality, service', 128, 58, size: 12)]),
  '3.4:d': Figure('Three questions decide who belongs to the same market.', 98, [
    ...chainMarks(const [('Product', 'the same\nkind of good?'), ('Place', 'Bielefeld or\nDortmund?'), ('Time', 'weekend or\nweekday?')], arrows: false, tints: const [Tint.blue, Tint.teal, Tint.orange]),
  ]),
  '3.5:d': tree('Goods markets and other markets.', const Branch('Markets', [
    Branch('Goods', [Branch('cars'), Branch('machines')], Tint.blue, .12), Branch('Others', [Branch('labour'), Branch('credit'), Branch('houses')], Tint.teal, .12),
  ]), look: _b, size: 11.5, level: 58),
  '3.6:d': Figure('Hairdressing has thousands of small sellers. For operating systems one seller is very large.', 122, [
    for (var i = 0; i < 40; i++) Box(12.0 + (i % 10) * 14, 10.0 + (i ~/ 10) * 18, 10, 14, tint: Tint.blue, fill: .35, radius: 2),
    const Box(206, 8, 94, 72, tint: Tint.orange, fill: .22), const Note('Windows\nabout 70%', 253, 44, size: 12), const Box(303, 8, 38, 72, tint: Tint.soft, fill: .1), const Note('others', 322, 44, size: 10.5),
    const Note('hairdressers', 80, 90, side: Side.below, bold: true, size: 12), const Note('operating systems', 273, 90, side: Side.below, bold: true, size: 12),
  ]),
  '3.7:d': Figure('Blue are the sellers and orange are the buyers.', 226, [
    for (final (i, (name, sellers, buyers)) in const [('perfect competition', 5, 5), ('monopoly', 1, 5), ('monopsony', 5, 1), ('oligopoly', 2, 5)].indexed) if ((87.0 + (i % 2) * 176, (i ~/ 2) * 114.0) case (final x, final y)) ...[
      for (final (n, high, tint) in [(sellers, y + 14, Tint.blue), (buyers, y + 62, Tint.orange)]) for (var j = 0; j < n; j++) Oval(x + (j - (n - 1) / 2) * 26, high, n == 1 ? 12 : n == 2 ? 10 : 7, n == 1 ? 12 : n == 2 ? 10 : 7, tint: tint, fill: .4),
      Stroke([(x, y + 30), (x, y + 48)], tint: Tint.soft, arrow: true), Note(name, x, y + 78, side: Side.below, bold: true, size: 12, gap: 1),
    ],
  ]),
  '3.9:d': Figure('Homogeneous good: for the buyer both are the same, so only the price counts.', 104, graphMarks(const {
    'a': Node('Seller A\n€3', 60, 24, look: _b, tint: Tint.blue, fill: .12), 'b': Node('Seller B\n€2.90', 60, 80, look: _b, tint: Tint.teal, fill: .14), 'c': Node('Buyer', 290, 52, look: _b, tint: Tint.orange, fill: .18, bold: true),
  }, const [Link('a', 'c', dashed: true, arrow: false), Link('c', 'b', tint: Tint.teal)])),
  '3.10:d': Figure('Four things decide how much of a good a person buys.', 140, graphMarks(const {
    'q': Node('Quantity\ndemanded', 290, 70, look: _b, tint: Tint.orange, fill: .18, bold: true), 'a': Node('preferences', 80, 14, look: _b, tint: Tint.blue, fill: .1), 'b': Node('income', 80, 52, look: _b, tint: Tint.blue, fill: .1), 'c': Node('price of the good', 80, 90, look: _b, tint: Tint.blue, fill: .1), 'd': Node('prices of other goods', 80, 128, look: _b, tint: Tint.blue, fill: .1),
  }, const [Link('a', 'q'), Link('b', 'q'), Link('c', 'q'), Link('d', 'q')])),
  '3.12:d': plot('One small company sees a fixed market price. It chooses only its quantity.', [path(const [(0, 5), (10, 5)], tint: Tint.orange), words('market price p', 7.4, 5.8), guide(3, 5, onX: '?'), guide(5, 5, onX: '?'), guide(7, 5, onX: '?')], maxX: 10, maxY: 8, x: 'q', y: 'p', height: 160),
  '3.13:d': plot('Profit is the distance between revenue and costs. It is largest where both have the same slope.', [
    path(const [(0, 0), (8, 8)], tint: Tint.blue), curve((x) => .5 + x * x / 8, 0, 8.6, tint: Tint.orange), path(const [(4, 4), (4, 2.5)], tint: Tint.teal, width: 3), path(const [(2.2, .7), (6.4, 4.9)], tint: Tint.soft, dashed: true), guide(4, 2.5, onX: 'q(p)'), words('profit', 3, 4.7), words('revenue', 5.6, 7.1), words('costs', 8.3, 6.4, side: Side.center),
  ], maxX: 9.4, maxY: 9.4, x: 'q', y: '€'),
  '3.15:d': plot('Two equal companies: at the price 4 each one offers 2, together they offer 4.', [
    path(const [(0, 0), (4, 8)], label: 'one', side: Side.above), path(const [(0, 0), (8, 8)], tint: Tint.orange, label: 'market', side: Side.above), dot(2, 4), dot(4, 4, tint: Tint.orange), guide(2, 4, onX: '2', onY: '4'), guide(4, 4, onX: '4'),
  ], maxX: 9, maxY: 9, x: 'q', y: 'p', height: 190),
  '3.17:d': plot('At a price above p* more is offered than wanted. The price falls until both are equal.', [
    path(const [(0, 1), (9, 8)], tint: Tint.orange, label: 'A', side: Side.above), path(const [(0, 8), (9, 1)], label: 'N', side: Side.above), path(const [(2.57, 6), (6.43, 6)], tint: Tint.teal, width: 3), words('excess supply', 4.5, 7), guide(4.5, 4.5, onX: 'q*', onY: 'p*'), (at) => [Stroke([at(.6, 6), at(.6, 4.8)], tint: Tint.teal, width: 2.4, arrow: true)], dot(4.5, 4.5), (at) => [Note('p', at(0, 6).$1, at(0, 6).$2, side: Side.left)],
  ], maxX: 10, maxY: 9, x: 'q', y: 'p'),
  '3.18:d': _charts('US cars since 2017: in 2020 first too many cars stood around, then too few, and the price rose.', [
    ('stock / sales', [path(const [(0, 5), (3, 5), (3.6, 9), (4.4, 4), (5.6, 1.4), (7, 1.8), (10, 3.8)], tint: Tint.orange)]), ('price', [path(const [(0, 2.6), (3.6, 2.8), (6.6, 7.6), (10, 7.8)])]),
  ], x: 'Time', height: 84),
  '3.20:d': _charts('The same rise in costs (dashed). With steep demand the price rises much more.', [
    ('flat demand', [path(const [(0, 6), (9, 3.3)]), path(const [(0, 1), (8, 9)], tint: Tint.orange), path(const [(0, 3), (6, 9)], tint: Tint.orange, dashed: true), dot(3.85, 4.85), dot(2.31, 5.31)]),
    ('steep demand', [path(const [(1.6, 9.35), (6, .55)]), path(const [(0, 1), (8, 9)], tint: Tint.orange), path(const [(0, 3), (6, 9)], tint: Tint.orange, dashed: true), dot(3.85, 4.85), dot(3.18, 6.18)]),
  ], x: 'q', y: 'p', height: 106),
  '3.21:d': bars('If the price of new cars rises by 1%, demand falls by this many percent.', const [('20,000 dollars', 5.5, '5.5%'), ('60,000 dollars', 4, '4%')], names: 96, tints: const [Tint.orange, Tint.blue]),
  '3.23:d': plot('The monopolist sells less (M) at a higher price than under competition (W).', [
    area(const [(0, 8), (0, 5.2), (3.5, 5.2)], tint: Tint.blue), area(const [(0, 5.2), (3.5, 5.2), (3.5, 2.4), (0, 1)], tint: Tint.orange), path(const [(0, 8), (9.5, .4)], label: ''), path(const [(0, 1), (9.5, 4.8)], tint: Tint.orange), words('marginal costs', 8.1, 5.7), words('demand', 8.7, 2.5),
    dot(3.5, 5.2, label: 'M', side: Side.aboveRight), dot(5.83, 3.33, label: 'W', side: Side.above), guide(3.5, 5.2, onX: r'$q_M$', onY: r'$p_M$'), words('profit', 1.7, 3.6), words('consumer', 1, 6.1, size: 10.5),
  ], maxX: 10.4, maxY: 9, x: 'q', y: 'p', height: 220),
  // ---- 4
  '4.5:d': Figure('Who should decide? Both groups are affected.', 116, graphMarks(const {
    'o': Node('Olympic bid', 175, 20, look: _b, tint: Tint.orange, fill: .18, bold: true), 'm': Node('People in Munich', 74, 90, look: _b, tint: Tint.blue, fill: .12), 'g': Node('People in Germany', 272, 90, look: _b, tint: Tint.teal, fill: .14),
  }, const [Link('o', 'm'), Link('o', 'g', dashed: true)]) + const [Note('strongly', 104, 54, side: Side.left, size: 12), Note('by the costs', 244, 54, side: Side.right, size: 12)]),
  '4.12:d': tree('One public budget and many wishes.', const Branch('Public budget', [
    Branch('Investment', [], Tint.blue, .12, 'transport, education,\nclimate'), Branch('Consumption', [], Tint.orange, .14, 'social benefits,\nsalaries, defence'),
  ]), look: _b, level: 58, height: 126),
  '4.16:d': bars('“Raise the pension age to 70”: right direction, say so many percent of the supporters.', const [('CDU/CSU', 30, '30'), ('Grüne', 20, '20'), ('SPD', 9, '9'), ('AfD', 4, '4'), ('Linke', 2, '2')], names: 66, row: 28, tints: const [Tint.orange, Tint.blue, Tint.blue, Tint.blue, Tint.blue]),
  '4.17:d': Figure('All state power comes from the people.', 132, graphMarks(const {
    'p': Node('The people', 175, 114, look: _b, tint: Tint.orange, fill: .18, bold: true), 'l': Node('legislation', 54, 20, look: _b, tint: Tint.blue, fill: .12), 'e': Node('executive', 175, 20, look: _b, tint: Tint.blue, fill: .12), 'c': Node('courts', 290, 20, look: _b, tint: Tint.blue, fill: .12),
  }, const [Link('p', 'l'), Link('p', 'e'), Link('p', 'c')]) + const [Note('elections and votes', 226, 114, side: Side.right, size: 12)]),
  '4.19:d': Figure('Prices decide about goods. What decides about society?', 104, [
    ...chainMarks(const [('many wishes', ''), ('price', ''), ('goods', '')], boxHeight: 30), ...chainMarks(const [('many opinions', ''), ('?', ''), ('one decision', '')], top: 58, boxHeight: 30, tints: const [Tint.orange, Tint.orange, Tint.orange]),
  ]),
  '4.23:d': Figure('The wish: many preferences go into one rule, and a decision for all comes out.', 118, graphMarks(const {
    'a': Node('A > B > C', 50, 16, look: _b, tint: Tint.blue, fill: .1), 'b': Node('B > C > A', 50, 58, look: _b, tint: Tint.blue, fill: .1), 'c': Node('C > A > B', 50, 100, look: _b, tint: Tint.blue, fill: .1), 'r': Node('Rule', 180, 58, look: _b, tint: Tint.orange, fill: .18, bold: true), 'd': Node('Decision ?', 296, 58, look: _b, tint: Tint.teal, fill: .14),
  }, const [Link('a', 'r'), Link('b', 'r'), Link('c', 'r'), Link('r', 'd')])),
  '4.25:d': const Figure('With two options, A wins exactly when it has more than half of the votes.', 82, [
    Box(1, 26, 200, 32, tint: Tint.orange, fill: .22, radius: 2), Box(201, 26, 148, 32, tint: Tint.blue, fill: .14, radius: 2), Note('A', 100, 42, bold: true), Note('B', 275, 42, bold: true), Stroke([(175, 18), (175, 66)], dashed: true), Note('50%', 175, 17, side: Side.above, size: 12, gap: 2),
  ]),
  '4.32:d1': Figure('Each group puts another alternative on top.', 106, _votes(const [('40%', 'ABC'), ('35%', 'BCA'), ('25%', 'CAB')])),
  '4.32:d2': Figure('The voting cycle: every alternative loses against another one.', 146, graphMarks(const {
    'A': Node('A', 175, 20, tint: Tint.orange, fill: .18, bold: true), 'B': Node('B', 275, 124, tint: Tint.blue, fill: .14, bold: true), 'C': Node('C', 75, 124, tint: Tint.teal, fill: .16, bold: true),
  }, const [Link('A', 'B'), Link('B', 'C', label: 'wins 75 : 25', side: Side.below), Link('C', 'A')]) + const [Note('wins 65 : 35', 236, 66, side: Side.right, size: 12), Note('wins 60 : 40', 114, 66, side: Side.left, size: 12)]),
  '4.35:d': Figure('An election with a possible runoff.', 124, graphMarks(const {
    'f': Node('First round', 50, 62, look: _b, tint: Tint.blue, fill: .12), 'w': Node('Winner', 300, 20, look: _b, tint: Tint.teal, fill: .16, bold: true), 'r': Node('Runoff of the\ntwo best', 200, 100, look: _b, tint: Tint.orange, fill: .16),
  }, const [Link('f', 'w'), Link('f', 'r'), Link('r', 'w')]) + const [Note('more than 50%', 150, 28, side: Side.above, size: 12), Note('nobody', 96, 92, side: Side.below, size: 12)]),
  '4.38:d1': bars('First round in Bielefeld, 14 September 2025, in percent. Nobody has more than half.', const [('CDU', 33, '33.0'), ('SPD', 30.3, '30.3'), ('AfD', 11.2, '11.2'), ('Grüne', 8.7, '8.7'), ('Die Linke', 8.7, '8.7'), ('Others', 8.1, '8.1')], names: 62, row: 26, tints: const [Tint.orange, Tint.orange, Tint.soft, Tint.soft, Tint.soft, Tint.soft]),
  '4.38:d2': bars('The runoff on 28 September 2025, in percent.', const [('CDU', 51.4, '51.4'), ('SPD', 48.6, '48.6')], names: 62, row: 28, tints: const [Tint.orange, Tint.soft]),
  '4.39:d': Figure('A gets 40% and B gets 35% on top, so both reach the runoff. There group C votes for A: 65 to 35.', 106, _votes(const [('40%', 'ABC'), ('35%', 'BCA'), ('25%', 'CAB')], win: 'A', second: 'B')),
  '4.42:d': bars('Compared only with C, the winner A loses: 60% like C better.', const [('for C', 60, '60%'), ('for A', 40, '40%')], names: 50, row: 28, tints: const [Tint.teal, Tint.orange]),
  '4.45:d': Figure('D splits the group of A. Now B and C have the most votes on top, and B wins the runoff.', 134, _votes(const [('20%', 'ADBC'), ('20%', 'DABC'), ('35%', 'BCAD'), ('25%', 'CABD')], win: 'B', second: 'C')),
  // ---- 5
  '5.6:d': Figure('My result depends on both decisions.', 96, graphMarks(const {
    'm': Node('My action', 56, 20, look: _b, tint: Tint.blue, fill: .12), 'o': Node('Action of others', 62, 76, look: _b, tint: Tint.orange, fill: .16), 'r': Node('My result', 290, 48, look: _b, tint: Tint.teal, fill: .16, bold: true),
  }, const [Link('m', 'r'), Link('o', 'r')])),
  '5.7:d': Figure('Adam Smith: if all do what is best for themselves, society reaches its optimum.', 78, [
    for (var i = 0; i < 12; i++) Oval(16.0 + (i % 4) * 26, 14.0 + (i ~/ 4) * 24, 7, 7, tint: Tint.blue, fill: .4), const Stroke([(116, 38), (196, 38)], arrow: true), const Note('invisible hand', 156, 36, side: Side.above, size: 12, gap: 3), const Box(202, 18, 146, 40, tint: Tint.teal, fill: .16), const Note('social optimum', 275, 38, bold: true),
  ]),
  '5.8:d': plot('Individual optimisation can end on the lower hill, although a higher one exists.', [
    path([for (var i = 0; i <= 60; i++) (i / 6, 5 * math.exp(-math.pow((i / 6 - 2.6) / 1.4, 2)) + 8 * math.exp(-math.pow((i / 6 - 7.2) / 1.6, 2)) + .4)]), dot(2.6, 5.4, label: 'equilibrium', side: Side.above), dot(7.2, 8.4, label: 'better level', side: Side.above, tint: Tint.teal),
  ], maxX: 10, maxY: 10, y: 'welfare', height: 176),
  '5.9:d': _charts('More supply lowers the oil price. More demand raises it.', [
    ('more supply', [path(const [(0, 8.5), (9, 1)]), path(const [(0, 2.5), (6.5, 9)], tint: Tint.orange), path(const [(1.6, 1), (9, 8.4)], tint: Tint.orange, dashed: true), dot(3.27, 5.77), dot(4.96, 4.36, tint: Tint.teal)]),
    ('more demand', [path(const [(0, 7), (7.2, 1)]), path(const [(1.4, 9), (9.4, 2.33)], dashed: true), path(const [(0, 1), (8, 9)], tint: Tint.orange), dot(3.27, 4.27), dot(5, 6, tint: Tint.teal)]),
  ], x: 'q', y: 'p', height: 100),
  '5.10:d': _game('Profit of Saudi Arabia (blue, first) and Venezuela (green, second).', 'Saudi Arabia', 'Venezuela', const ['High', 'Low'], const [[('2', '2'), ('4', '1')], [('1', '4'), ('3', '3')]]),
  '5.15:d': _game('Underlined: the best answer to the other country. Both produce a lot, although 3 and 3 would be better.', 'Saudi Arabia', 'Venezuela', const ['High', 'Low'], const [[('2*', '2*'), ('4*', '1')], [('1', '4*'), ('3', '3')]], marked: (0, 0)),
  '5.16:d': Figure('An externality: my decision also changes the profit of somebody else.', 92, graphMarks(const {
    'd': Node('Decision of A', 60, 46, look: _b, tint: Tint.orange, fill: .16), 'a': Node('profit of A', 290, 18, look: _b, tint: Tint.blue, fill: .12), 'b': Node('profit of B', 290, 74, look: _b, tint: Tint.teal, fill: .14),
  }, const [Link('d', 'a'), Link('d', 'b', dashed: true)]) + const [Note('externality', 164, 72, side: Side.below, size: 12)]),
  '5.18:d': _game('Alex (blue, first) and Bob (green, second). A minus means years in prison or a ticket.', 'Alex', 'Bob', const ['Confess', 'Deny'], const [[('−5', '−5'), ('0', '−10')], [('−10', '0'), ('−1', '−1')]]),
  '5.23:d': _game('Underlined: the best answer to the other person. Both confess, although both deny would be better.', 'Alex', 'Bob', const ['Confess', 'Deny'], const [[('−5*', '−5*'), ('0*', '−10')], [('−10', '0*'), ('−1', '−1')]], marked: (0, 0)),
  '5.25:d': _game('How happy Alex (blue, first) and Chris (green, second) are.', 'Alex', 'Chris', const ['Pub', 'Opera'], const [[('4', '3'), ('1', '1')], [('0', '0'), ('3', '4')]]),
  '5.27:d': _game('There are two good results: both in the pub or both in the opera. Without talking they can miss each other.', 'Alex', 'Chris', const ['Pub', 'Opera'], const [[('4*', '3*'), ('1', '1')], [('0', '0'), ('3*', '4*')]]),
  '5.28:d': const Figure('Two ways from Augsburg to Berlin: X is longer, Y gets full.', 124, [
    Oval(28, 74, 8, 8, tint: Tint.orange, fill: 1), Oval(320, 74, 8, 8, tint: Tint.teal, fill: 1), Note('Augsburg', 28, 86, side: Side.below, size: 12), Note('Berlin', 320, 86, side: Side.below, size: 12),
    Stroke([(36, 68), (90, 30), (174, 16), (258, 30), (312, 68)], tint: Tint.blue, width: 5), Stroke([(38, 74), (310, 74)], tint: Tint.orange, width: 2.4), Note('X: wide, with a detour', 174, 24, side: Side.below, size: 12), Note('Y: direct, but traffic jams', 174, 80, side: Side.below, size: 12),
  ]),
  '5.29:d': plot('Fishing for all: a little more effort first brings more fish. Then the pond is overused.', [curve((x) => 8 - .32 * (x - 5) * (x - 5), 0, 10), dot(5, 8, label: 'best for all', side: Side.above, tint: Tint.teal), dot(8.4, 4.3, label: 'overuse', side: Side.aboveRight, tint: Tint.orange)], maxX: 11.6, maxY: 10, x: 'fishing', y: 'catch', height: 176),
  '5.30:d': Figure('One dam protects all houses. It does not get smaller when another house is built.', 96, [
    const Area([(0, 40), (70, 40), (70, 84), (0, 84)], fill: .35), const Area([(70, 84), (84, 24), (100, 24), (114, 84)], tint: Tint.orange, fill: .5), const Note('water', 34, 28, size: 12), const Note('dam', 92, 14, size: 12), const Stroke([(114, 84), (346, 84)]),
    for (final x in const [140.0, 195.0, 250.0, 305.0]) ...[Box(x, 58, 30, 26, tint: Tint.teal, fill: .18, radius: 1), Stroke([(x - 4, 58), (x + 15, 40), (x + 34, 58)], tint: Tint.teal)],
  ]),
  '5.31:d': grid('What the two kinds of goods have in common, and what not.', const [['nobody', 'nobody'], ['yes', 'no'], ['overuse', 'free riders']], columns: const ['Common resource', 'Public good'], rows: const ['Excluded?', 'Used up?', 'Problem'], names: 70, row: 34, marked: const {(2, 0), (2, 1)}),
  '5.32:d': plot('Without rules the quantity can be too large or too small. The best one lies between.', [curve((x) => 8 - .32 * math.pow(x - 5, 2), 0, 10), dot(5, 8, label: 'efficient', side: Side.above, tint: Tint.teal), dot(1.4, 3.85, label: 'too little', side: Side.right, tint: Tint.orange), dot(8.6, 3.85, label: 'too much', side: Side.left, tint: Tint.orange)], maxX: 10, maxY: 10, x: 'quantity', y: 'welfare', height: 176),
  '5.36:d': plot('The number of certificates is fixed. More demand can only raise the price.', [path(const [(5, 0), (5, 9)], tint: Tint.orange), path(const [(1, 7.6), (9, 1.2)]), path(const [(2, 9.2), (10, 2.8)], dashed: true), dot(5, 4.4), dot(5, 6.8), guide(5, 4.4, onX: 'fixed'), words('supply', 6.4, 8.8), words('demand', 8, .9, side: Side.left)], maxX: 10.6, maxY: 10, x: 'certificates', y: 'price', height: 190),
  // ---- 6
  '6.3:d': grid('A risk is large when it is likely and the damage is high.', const [['small risk', 'medium risk'], ['medium risk', 'large risk']], columns: const ['small damage', 'large damage'], rows: const ['unlikely', 'likely'], names: 58, marked: const {(1, 1)}),
  '6.4:d': Figure('Today it is open which state will come. Each state has its own payoff.', 104, graphMarks(const {
    't': Node('today', 34, 52, look: _b), 'h': Node('I am healthy', 160, 20, look: _b, tint: Tint.teal, fill: .14), 'i': Node('I am ill', 160, 84, look: _b, tint: Tint.orange, fill: .16), 'x': Node('high payoff', 298, 20, look: _b), 'y': Node('low payoff', 298, 84, look: _b),
  }, const [Link('t', 'h'), Link('t', 'i'), Link('h', 'x'), Link('i', 'y')])),
  '6.5:d': Figure('The example as a lottery. On average it pays 0.8 · 4,000 = €3,200.', 100, _lottery(50, '€4,000', '€0', '0.8', '0.2')),
  '6.7:d': Figure('Lottery A is a risk, lottery B is safe. On average A pays €3,200 and B €3,000.', 158, [..._lottery(50, '€4,000', '€0', '0.8', '0.2', name: 'A'), ...graphMarks(const {'s': Node('B', 60, 138, tint: Tint.teal, fill: .16, bold: true), 'z': Node('€3,000', 270, 138, look: _b, tint: Tint.teal, fill: .14)}, const [Link('s', 'z', label: '1')])]),
  '6.8:d': Figure('Heads ends the game. Tails doubles the money and the coin is thrown again.', 130, [
    ...graphMarks(const {
      '1': Node('€1', 40, 26, tint: Tint.blue, fill: .14), '2': Node('€2', 125, 26, tint: Tint.blue, fill: .14), '3': Node('€4', 210, 26, tint: Tint.blue, fill: .14), '4': Node('€8', 295, 26, tint: Tint.blue, fill: .14),
      'a': Node('take €1', 40, 106, look: _b, tint: Tint.teal, fill: .14), 'b': Node('take €2', 125, 106, look: _b, tint: Tint.teal, fill: .14), 'c': Node('take €4', 210, 106, look: _b, tint: Tint.teal, fill: .14), 'd': Node('take €8', 295, 106, look: _b, tint: Tint.teal, fill: .14),
    }, const [Link('1', '2', label: 'tails'), Link('2', '3', label: 'tails'), Link('3', '4', label: 'tails'), Link('1', 'a'), Link('2', 'b'), Link('3', 'c'), Link('4', 'd')]),
    const Note('heads', 44, 64, side: Side.right, size: 11.5), const Note('…', 330, 26),
  ]),
  '6.9:d': columns('Probability times payoff is always ½. Endless many halves add up to infinity.', [for (final (i, text) in const ['1/2 · 1', '1/4 · 2', '1/8 · 4', '1/16 · 8', '1/32 · 16'].indexed) column(text, .5 * (i + 1), '½', from: .5 * i, tint: Tint.blue)], steps: true, height: 180),
  '6.11:d': Figure('Money flows to the insurer always, and back only after damage.', 92, graphMarks(const {
    'p': Node('Insured person', 60, 46, look: _b, tint: Tint.blue, fill: .12), 'i': Node('Insurer', 304, 46, look: _b, tint: Tint.orange, fill: .16),
  }, const [Link('p', 'i', bend: -14), Link('i', 'p', bend: -14, dashed: true)]) + const [Note('contribution, always', 190, 22, side: Side.above, size: 12), Note('payment, after damage', 190, 70, side: Side.below, size: 12)]),
  '6.12:d': _charts('The insurance pays exactly where the damage is, so together both payoffs are level.', [
    ('own payoff', _pair(9, 3, Tint.blue)), ('insurance', _pair(0, 5, Tint.orange)), ('together', _pair(8, 8, Tint.teal)),
  ], height: 70),
  '6.13:d': bars('Damage of €5,000: what the driver pays, with an example deductible of €500.', const [('no insurance', 5000, '5,000'), ('deductible', 500, '500'), ('full cover', 0, '0')], names: 84, row: 28, tints: const [Tint.orange, Tint.blue, Tint.teal]),
  '6.15:d': plot('All points on the line are without risk. A cheap insurance ends higher up than an expensive one.', [
    path(const [(0, 0), (9, 9)], tint: Tint.soft, dashed: true), dot(8, 2, label: 'risk', side: Side.right), dot(5, 5, label: 'cheap', side: Side.aboveLeft, tint: Tint.teal), dot(3.4, 3.4, label: 'expensive', side: Side.aboveLeft, tint: Tint.orange), (at) => [Stroke([at(7.7, 2.3), at(5.3, 4.7)], tint: Tint.teal, arrow: true), Stroke([at(7.6, 2.12), at(3.8, 3.28)], tint: Tint.orange, arrow: true)],
  ], maxX: 10, maxY: 10, x: 'state 1', y: 'state 2', height: 200),
  '6.17:d': _charts('Payoffs over the years, without and with insurance.', [
    ('without', [path(const [(0, 7), (2, 7), (2.5, 1), (3, 7), (6, 7), (6.5, .6), (7, 7), (10, 7)], tint: Tint.orange)]), ('with', [path(const [(0, 5.8), (10, 5.8)], tint: Tint.teal)]),
  ], x: 'Time', height: 72),
  '6.18:d': const Figure('Between what the risk costs on average and what people would pay there is room for an insurer.', 88, [
    Stroke([(6, 44), (344, 44)], tint: Tint.soft, arrow: true), Box(110, 34, 140, 20, tint: Tint.teal, fill: .3, line: false, radius: 1), Oval(110, 44, 5, 5, tint: Tint.blue, fill: 1), Oval(250, 44, 5, 5, tint: Tint.orange, fill: 1),
    Note('expected damage', 110, 52, side: Side.below, size: 12, gap: 5), Note('would pay at most', 250, 52, side: Side.below, size: 12, gap: 5), Note('possible price', 180, 30, side: Side.above, bold: true, size: 12, gap: 3), Note('€', 340, 30, side: Side.above, size: 12),
  ]),
  '6.19:d': plot('Seen from one corner of the box. Every point in the lens is better for both sides.', [
    area([for (var x = 2.0; x <= 8.01; x += .25) (x, 16 / x), for (var x = 8.0; x >= 1.99; x -= .25) (x, 10 - x)], tint: Tint.teal, fill: .35), curve((x) => 16 / x, 1.7, 9.6), path(const [(1, 9), (9, 1)], tint: Tint.orange), dot(8, 2, label: 'risk', side: Side.aboveRight),
    words('Iso-profit', 4.4, 7.4), words('indifference', 3.1, 3.3),
  ], maxX: 10.4, maxY: 10.4, x: 'state 1', y: 'state 2', height: 220),
  '6.20:d': Figure('Ten people each pay €100. One of them has damage of €1,000, and the pool pays it.', 136, [
    ..._people(18, 10, 1, Tint.orange, left: 20, step: 34, rest: Tint.blue), for (var i = 0; i < 10; i++) Stroke([(20.0 + i * 34, 42), (130 + i * 10.0, 84)], tint: Tint.soft, width: 1), const Box(110, 88, 130, 34, tint: Tint.teal, fill: .2), const Note('pool €1,000', 175, 105, bold: true),
    const Stroke([(106, 105), (20, 105), (20, 46)], tint: Tint.orange, width: 2.2, arrow: true), const Note('pays the damage', 64, 109, side: Side.below, size: 12),
  ]),
  '6.21:d': const Figure('Risk pooling: some people win and nobody loses.', 98, [
    Box(20, 38, 50, 40, tint: Tint.blue, fill: .16, radius: 2), Box(74, 38, 50, 40, tint: Tint.blue, fill: .16, radius: 2), Box(222, 18, 50, 60, tint: Tint.teal, fill: .22, radius: 2), Box(276, 38, 50, 40, tint: Tint.blue, fill: .16, radius: 2), Stroke([(144, 56), (202, 56)], arrow: true),
    Note('Ada', 45, 58, size: 12), Note('Ben', 99, 58, size: 12), Note('Ada', 247, 48, size: 12), Note('Ben', 301, 58, size: 12), Note('before', 72, 80, side: Side.below, size: 12, gap: 1), Note('after', 274, 80, side: Side.below, size: 12, gap: 1),
  ]),
  '6.22:d': bars('An example: the expected damage differs, but all pay the same contribution.', const [('low risk', 10, '€10'), ('middle risk', 30, '€30'), ('high risk', 140, '€140')], names: 74, line: (60, 'contribution €60'), tints: const [Tint.teal, Tint.blue, Tint.orange]),
  '6.24:d': _selection('The price is the average damage of all. People on the right would pay less than this, so they leave.', 10),
  '6.25:d': _selection('Without them the average damage is higher, so the price rises and more people leave.', 6.5),
  '6.26:d': _selection('In the end only people with a high risk are insured, at a very high price.', 2.5),
  '6.27:d': cycle('Adverse selection: this circle makes the insurance dearer and dearer.', const ['Price rises', 'Low risks leave', 'Average damage rises'], rx: 104, height: 164, tints: const [Tint.orange, Tint.blue, Tint.blue]),
  // ---- 7
  '7.3:d': Figure('Justice is not the same as equality: the same help for all, or help by need.', 126, [
    for (final (i, shares) in const [[1, 1, 1], [2, 1, 0]].indexed) ...[
      for (final (j, own) in const [34.0, 46.0, 58.0].indexed) if ((40.0 + i * 180 + j * 40, 96.0) case (final x, final ground)) ...[
        for (var k = 0; k < shares[j]; k++) Box(x - 14, ground - 12 * (k + 1), 28, 12, tint: Tint.orange, fill: .35, radius: 1), Stroke([(x, ground - 12 * shares[j]), (x, ground - 12 * shares[j] - own + 12)], tint: Tint.blue, width: 3), Oval(x, ground - 12 * shares[j] - own + 6, 6, 6, tint: Tint.blue, fill: .6),
      ],
      Stroke([(20.0 + i * 180, 96), (144.0 + i * 180, 96)], tint: Tint.soft), Note(const ['the same for all', 'by need'][i], 80.0 + i * 180, 100, side: Side.below, bold: true, size: 12, gap: 3),
    ],
  ]),
  '7.5:d': tree('Where inequality comes from.', const Branch('Inequality', [
    Branch('Economic', [], Tint.blue, .12, 'endowments, abilities,\nrisk, preferences'), Branch('Not economic', [], Tint.orange, .14, 'protection, market power,\npolitics, institutions'),
  ]), look: _b, level: 58, height: 126),
  '7.6:d': Figure('The state changes the distribution of the market.', 100, [
    ...chainMarks(const [('Primary', 'earned on\nthe market'), ('State', 'taxes and\nsupport'), ('Secondary', 'after\nredistribution')], tints: const [Tint.blue, Tint.orange, Tint.teal]),
  ]),
  '7.7:s1': plot('A typical income distribution with mode, median and average.', [path(const [(0, 0), (1, 4.5), (2, 8.2), (2.8, 8.9), (4, 8.2), (6, 6.4), (8, 4.9), (9, 4.3), (12, 2.9), (15, 2), (20, 1.2), (25, 0.8), (30, 0.5)], tint: Tint.blue), guide(2.8, 8.9, onX: 'mode'), guide(8, 4.9, onX: 'median'), guide(14.5, 2.1, onX: 'average')], maxX: 32, maxY: 10, x: 'y', y: 'p(y)'),
  '7.9:d1': bars('The highest tenth in Germany 2018: its share of all income and of all wealth.', const [('income', 23, 'about 23%'), ('wealth', 59, 'almost 60%')], names: 60, tints: const [Tint.blue, Tint.orange]),
  '7.9:d2': columns('Average wealth in thousands of euros. Half of the people own almost nothing.', [column('bottom', 0, '0'), column('at 50', 100, '100'), column('at 70', 300, '300'), column('at 90', 700, 'over 700', tint: Tint.orange)], height: 180),
  '7.10:d': bars('Incomes in Germany 2025 in euros. Compare them with the median.', const [('Poor (40%)', 11568, '11,568'), ('At risk (60%)', 17352, '17,352'), ('Median', 28920, '28,920'), ('Rich (300%)', 86760, '86,760')], names: 84, row: 28, tints: const [Tint.orange, Tint.orange, Tint.blue, Tint.teal]),
  '7.11:d': ladder('Four questions about social support. Only the last one is left to elections.', const [('Why?', 'dignity, article 1'), ('What?', 'the constitution says it'), ('How?', 'the constitution says it'), ('How much?', 'the majority decides')], arrows: false, step: 42, box: 92, tints: const [Tint.blue, Tint.blue, Tint.blue, Tint.orange]),
  '7.12:d': const Figure('Aristotle: justice lies in the middle.', 72, [
    Stroke([(20, 30), (330, 30)], tint: Tint.soft), Oval(20, 30, 5, 5, tint: Tint.orange, fill: 1), Oval(330, 30, 5, 5, tint: Tint.orange, fill: 1), Oval(175, 30, 8, 8, tint: Tint.teal, fill: 1), Note('too little', 14, 38, side: Side.belowRight, size: 12, gap: 1), Note('justice', 175, 42, side: Side.below, bold: true, gap: 1), Note('too much', 336, 38, side: Side.belowLeft, size: 12, gap: 1),
  ]),
  '7.13:d': bars('Some of the numbers in billions of euros.', const [('Budget 2027', 560, '560'), ('New debt', 210, '210'), ('Pension subsidy', 127.8, '127.8'), ('Basic support', 51, '51')], names: 98, row: 28, tints: const [Tint.blue, Tint.orange, Tint.soft, Tint.soft]),
  '7.14:d': tree('Two reasons for the state to act.', const Branch('State acts', [
    Branch('Unjust', [], Tint.orange, .14, 'market incomes seem\nunfair to the majority'), Branch('Market fails', [], Tint.blue, .12, 'public goods, insurance,\ncredit, labour'),
  ]), look: _b, level: 58, height: 126),
  '7.15:d': const Figure('Of 100 people with basic support, only about 33 are unemployed and able to work.', 92, [
    Box(1, 24, 93, 34, tint: Tint.soft, fill: .16, radius: 2), Box(94, 24, 116, 34, tint: Tint.orange, fill: .22, radius: 2), Box(210, 24, 139, 34, tint: Tint.blue, fill: .16, radius: 2), Note('27', 47, 41, bold: true), Note('33', 152, 41, bold: true), Note('40', 280, 41, bold: true),
    Note('not able\nto work', 47, 60, side: Side.below, size: 11.5, gap: 1), Note('unemployed', 152, 60, side: Side.below, size: 11.5, gap: 1), Note('in work, school,\ncare and others', 280, 60, side: Side.below, size: 11.5, gap: 1),
  ]),
  '7.16:d': Figure('Share of all income (blue) and of the income tax (orange) in percent.', 164, [
    for (final (i, (name, income, tax)) in const [('Top 1%', 12.0, 22.8), ('Upper 4%', 24.9, 41.7), ('Upper 15%', 47.6, 66.4), ('Lower 50%', 15.8, 5.3)].indexed) ...[
      Note(name, 74, 18 + i * 41, side: Side.left, size: 12), for (final (j, value) in [income, tax].indexed) ...[Box(82, 3.0 + i * 41 + j * 16, value * 3.2, 14, tint: j == 0 ? Tint.blue : Tint.orange, fill: .75, line: false, radius: 2), Note('$value', 82 + value * 3.2, 10.0 + i * 41 + j * 16, side: Side.right, size: 11.5, gap: 4)],
    ],
  ]),
  // ---- 8
  '8.4:d': plot('A better product: at each price more is demanded, so the demand curve moves to the right.', [path(const [(0, 7), (7, 0)], tint: Tint.soft), path(const [(1.4, 8.6), (9.6, .4)], tint: Tint.orange), (at) => [Stroke([at(3.7, 3.7), at(5.9, 3.7)], tint: Tint.teal, width: 2.2, arrow: true)], words('before', 1.7, 3.6), words('after', 7.2, 5)], maxX: 10, maxY: 9, x: 'q', y: 'p', height: 176),
  '8.5:d': Figure('The same robot arm is a product for one company and a process for the other.', 96, graphMarks(const {
    'm': Node('Machine builder', 64, 26, look: _b, tint: Tint.blue, fill: .12), 'c': Node('Car producer', 292, 26, look: _b, tint: Tint.orange, fill: .16),
  }, const [Link('m', 'c', label: 'robot arm')]) + const [Note('product\ninnovation', 64, 42, side: Side.below, bold: true, size: 12), Note('process innovation:\nlower unit costs', 292, 42, side: Side.below, bold: true, size: 12)]),
  '8.6:d': _charts('Small steps on the same road, or one jump to a new technology.', [
    ('incremental', [path(const [(0, 1), (2, 1), (2, 2.2), (4, 2.2), (4, 3.4), (6, 3.4), (6, 4.6), (8, 4.6), (8, 5.8), (10, 5.8)])]), ('radical', [path(const [(0, 1), (5, 1.6), (5, 8), (10, 8.6)], tint: Tint.orange)]),
  ], x: 'Time', height: 80),
  '8.7:d': chain('From the idea to its spread.', const [('Invention', 'idea for a\nnew vaccine'), ('Innovation', 'first sold on\nthe market'), ('Diffusion', 'many use it,\nothers copy')], tints: const [Tint.blue, Tint.orange, Tint.teal]),
  '8.8:d': grid('Schumpeter saw two sources of innovation.', const [['single founder', 'large company'], ['courage, risk', 'planned research'], ['takes up inventions', 'own R&D']], columns: const ['Mark 1', 'Mark 2'], rows: const ['Who?', 'How?', 'Source'], names: 56, row: 34, size: 12),
  '8.9:d': bars('An example: sales of €100 million and €3 million for research give an intensity of 3%.', const [('Sales', 100, '100'), ('R&D', 3, '3')], names: 44, tints: const [Tint.soft, Tint.orange]),
  '8.11:d': plot('Innovation spending in Germany in billions of euros.', [path(const [(0, 130), (12, 203.4)]), path(const [(12, 203.4), (14, 204.2)], dashed: true), dot(0, 130, label: 'about 130', side: Side.belowRight), dot(12, 203.4, label: '203.4', side: Side.above), guide(12, 203.4, onX: '2023'), (at) => [Note('2011', at(0, 0).$1, at(0, 0).$2, side: Side.below, size: 12)]], maxX: 15, maxY: 240, height: 180),
  '8.12:d': bars('Spending on innovation 2023 in billions of euros.', const [('Industry', 145.1, '145.1'), ('Services', 58.3, '58.3'), ('Large firms', 170.8, '170.8'), ('KMU', 32.6, '32.6')], names: 72, row: 28, tints: const [Tint.blue, Tint.blue, Tint.orange, Tint.orange]),
  '8.13:d': bars('Innovation intensity 2023 in percent, for some of the industries.', const [('Electrical', 9.6, '9.6'), ('Vehicles', 8.6, '8.6'), ('Chemicals', 8.5, '8.5'), ('Machines', 5.4, '5.4'), ('Metal', 1.7, '1.7'), ('Wholesale', .6, '0.6'), ('Supply, mining', .4, '0.4')], names: 90, row: 24, tints: const [Tint.orange, Tint.orange, Tint.orange, Tint.blue, Tint.soft, Tint.soft, Tint.soft]),
  '8.14:d': _charts('Both effects became smaller between 2011 and 2023, in percent.', [
    ('sales share of new products', _pair(14.5 / 1.8, 12.2 / 1.8, Tint.blue, first: '14.5', second: '12.2')), ('cost reduction', _pair(3.5 * 2, 2.6 * 2, Tint.orange, first: '3.5', second: '2.6')),
  ], height: 84),
  '8.15:d': bars('Share of sales from new products in percent, 2023.', const [('Vehicles', 45, '45'), ('Information', 22, '22'), ('Machines', 15, '15'), ('Chemicals', 13, '13'), ('Metal', 6, '6'), ('Wholesale', 5, '5')], names: 74, row: 25, tints: const [Tint.orange, Tint.blue, Tint.blue, Tint.blue, Tint.soft, Tint.soft]),
  '8.16:d': cycle('Schumpeter’s hypothesis as a circle.', const ['Market power', 'Profit and reserves', 'Large research projects', 'Successful innovation'], rx: 92, height: 172, tints: const [Tint.orange, Tint.blue, Tint.blue, Tint.teal]),
  '8.17:d': Figure('The model: the same product, so all consumers go to the lower price.', 104, graphMarks(const {
    'a': Node('Firm 1\nprice €5', 50, 24, look: _b, tint: Tint.soft, fill: .1), 'b': Node('Firm 2\nprice €4', 50, 80, look: _b, tint: Tint.teal, fill: .16), 'c': Node('All consumers', 280, 52, look: _b, tint: Tint.blue, fill: .12),
  }, const [Link('c', 'a', dashed: true, arrow: false), Link('c', 'b', tint: Tint.teal)])),
  '8.21:d': plot('In a monopoly: the blue profit before and the green profit after the innovation.', [
    area(const [(0, 6), (2.5, 6), (2.5, 4), (0, 4)]), area(const [(0, 5), (3.75, 5), (3.75, 2), (0, 2)], tint: Tint.teal, fill: .22), path(const [(0, 8), (10, 0)], tint: Tint.text), path(const [(0, 4), (9, 4)], dashed: true), path(const [(0, 2), (9, 2)], tint: Tint.teal, dashed: true), dot(2.5, 6, label: 'before', side: Side.aboveRight), dot(3.75, 5, label: 'after', side: Side.aboveRight, tint: Tint.teal),
    words('old costs', 7.6, 4.7), words('new costs', 7, 1.2),
  ], maxX: 10, maxY: 9, x: 'q', y: 'p', height: 200),
  '8.22:d': Figure('The extra profit by the same innovation, with the numbers of a simple example.', 148, stackMarks(const [('Competition', [('extra: 10', 10, Tint.teal)]), ('Monopoly', [('extra: 6.25', 6.25, Tint.teal), ('had before: 5', 5, Tint.blue)])], height: 118)),
  '8.23:d': Figure('A patent helps before the innovation and hurts after it.', 106, [
    for (final (x, title, text, tint) in const [(2.0, 'before', 'more reason to invest,\nmore innovation', Tint.teal), (180.0, 'after', 'higher prices,\nslower spread', Tint.orange)]) ...[Box(x, 26, 168, 56, tint: tint, fill: .16), Note(text, x + 84, 54), Note(title, x + 84, 24, side: Side.above, bold: true, gap: 3)],
    const Note('+', 86, 94, bold: true, size: 16), const Note('−', 264, 94, bold: true, size: 16),
  ]),
  '8.24:d': Figure('An example: growth of 3%. What the inputs cannot explain counts as technological change.', 150, stackMarks(const [('Growth', [('3%', 3, Tint.blue)]), ('Explained by', [('TFP: the rest 1%', 1, Tint.orange), ('energy, … 0.8%', .8, Tint.soft), ('labour 1.2%', 1.2, Tint.soft)])], height: 122)),
  '8.25:d': plot('Productivity compared with 2017 (value 1), in a rough drawing.', [path(const [(0, .25), (65, 1)], tint: Tint.orange), path(const [(0, .5), (30, .85), (65, 1)]), path(const [(0, .7), (65, 1)], tint: Tint.teal), guide(63, 1, onX: '2017', onY: '1'), (at) => [Note('1954', at(0, 0).$1, at(0, 0).$2, side: Side.below, size: 12)], words('Taiwan', 26, .4), words('Germany', 35, 1.1), words('US', 5, .82)], maxX: 72, maxY: 1.25, height: 190),
  '8.27:d': Figure('Four conditions carry the innovations of a region.', 140, graphMarks(const {
    'i': Node('Innovation', 175, 70, look: _b, tint: Tint.orange, fill: .18, bold: true), 'a': Node('education', 60, 18, look: _b, tint: Tint.blue, fill: .1), 'b': Node('research', 290, 18, look: _b, tint: Tint.blue, fill: .1), 'c': Node('financing', 60, 122, look: _b, tint: Tint.blue, fill: .1), 'd': Node('networks', 290, 122, look: _b, tint: Tint.blue, fill: .1),
  }, const [Link('a', 'i'), Link('b', 'i'), Link('c', 'i'), Link('d', 'i')])),
  '8.28:d': Figure('AI is a general purpose technology: many sectors use it.', 126, graphMarks(const {
    'k': Node('AI', 175, 22, tint: Tint.orange, fill: .2, bold: true), 'a': Node('smart\nproducts', 48, 100, look: _b, tint: Tint.blue, fill: .12), 'b': Node('better\nprocesses', 175, 100, look: _b, tint: Tint.blue, fill: .12), 'c': Node('work and\njobs', 302, 100, look: _b, tint: Tint.blue, fill: .12),
  }, const [Link('k', 'a'), Link('k', 'b'), Link('k', 'c')])),
  // ---- 10
  '10.4:d': Figure('The effort is only mine, the clean city is for all. So everybody waits for the others.', 112, [
    const Box(6, 36, 92, 40, tint: Tint.orange, fill: .18), const Note('my effort', 52, 56, bold: true), ..._people(20, 5, 5, Tint.teal, left: 196), ..._people(66, 5, 5, Tint.teal, left: 196), const Stroke([(102, 56), (176, 56)], arrow: true), const Note('clean city', 139, 54, side: Side.above, size: 12),
  ]),
  '10.8:d': Figure('Rivalry: one apple is gone after one person. A dam or a website is still there for all.', 98, [
    const Oval(40, 34, 14, 14, tint: Tint.orange, fill: .4), const Stroke([(60, 34), (92, 34)], arrow: true), const Oval(114, 34, 14, 14, tint: Tint.soft), const Note('rivalry', 77, 64, side: Side.below, bold: true, size: 12),
    const Box(196, 20, 40, 28, tint: Tint.teal, fill: .3), const Stroke([(240, 34), (276, 34)], arrow: true), const Box(282, 20, 40, 28, tint: Tint.teal, fill: .3), const Note('no rivalry', 259, 64, side: Side.below, bold: true, size: 12),
  ]),
  '10.11:d': grid('Two questions give four kinds of goods.', const [['public good:\ndefence', 'common good:\npark, road'], ['club good:\npay TV', 'private good:\npizza']], columns: const ['not used up', 'used up'], rows: const ['open to\nall', 'others\nexcluded'], names: 62, row: 54, marked: const {(0, 0)}),
  '10.13:d': bars('Free riders make the private quantity smaller than the efficient one.', const [('efficient', 100, ''), ('private', 45, '')], names: 60, tints: const [Tint.teal, Tint.orange]),
  '10.16:d': tree('Who provides public goods?', const Branch('Provided by', [
    Branch('State', [], Tint.blue, .12, 'defence, public\ntelevision'), Branch('Donations', [], Tint.teal, .14, 'Wikipedia,\nopen source'), Branch('Nobody alone', [], Tint.orange, .16, 'climate: a\nglobal good'),
  ]), look: _b, level: 58, height: 126),
  '10.19:d': bars('Supporters who want to spend more on defence, in percent.', const [('CDU/CSU', 80, '80'), ('SPD', 77, '77'), ('Grüne', 75, '75'), ('AfD', 55, '55'), ('Linke', 46, '46'), ('BSW', 39, '39')], names: 66, row: 25),
  '10.20:d': columns('Which monthly fee would be right? Almost half say €1 to €5.', [column('€1–5', 49, '49%', tint: Tint.orange), column('€6–10', 25, '25%'), column('€11–15', 9, '9%'), column('€16–20', 6, '6%'), column('€21–25', 2, '2%')], height: 176),
  '10.21:d': Figure('One dishwasher for €300. All three can use it, also who did not pay.', 104, graphMarks(const {
    'd': Node('Dishwasher\n€300', 175, 24, look: _b, tint: Tint.orange, fill: .18, bold: true), '1': Node('flatmate 1', 52, 88, look: _b, tint: Tint.blue, fill: .12), '2': Node('flatmate 2', 175, 88, look: _b, tint: Tint.blue, fill: .12), '3': Node('flatmate 3', 298, 88, look: _b, tint: Tint.blue, fill: .12),
  }, const [Link('d', '1'), Link('d', '2'), Link('d', '3')])),
  '10.25:d': _dishwasher('Each would pay up to €120, but pays only €100. So all three win €20.', const [120, 120, 120], const [100, 100, 100]),
  '10.29:d': const Figure('Below €300 no split makes all happy. Above €300 there is one.', 74, [
    Box(6, 24, 169, 20, tint: Tint.orange, fill: .22, line: false, radius: 1), Box(175, 24, 160, 20, tint: Tint.teal, fill: .25, line: false, radius: 1), Stroke([(175, 18), (175, 50)], width: 2), Note('€300', 175, 17, side: Side.above, bold: true, gap: 2), Note('do not buy', 90, 34, size: 12), Note('buying is efficient', 255, 34, size: 12), Note('sum of the willingness to pay', 175, 52, side: Side.below, size: 12, gap: 2),
  ]),
  '10.34:d': grid('The net gain of one flatmate. “Do not buy” is always better for her.', const [['−€180', '−€180'], ['€120', '€0']], columns: const ['another one buys', 'nobody else buys'], rows: const ['I buy', 'I do not'], names: 58, marked: const {(1, 0), (1, 1)}),
  '10.38:d': Figure('Side payments: each one pays €100 in the end and wins €20.', 96, graphMarks(const {
    '2': Node('flatmate 2', 48, 48, look: _b, tint: Tint.blue, fill: .12), '1': Node('flatmate 1\npays €300', 175, 48, look: _b, tint: Tint.orange, fill: .18, bold: true), '3': Node('flatmate 3', 302, 48, look: _b, tint: Tint.blue, fill: .12),
  }, const [Link('2', '1', label: '€100'), Link('3', '1', label: '€100')])),
  '10.41:d': _dishwasher('In the vote each one compares €120 with a price of €100, so all three say yes.', const [120, 120, 120], const [100, 100, 100]),
  '10.45:d': _dishwasher('Together it is worth €310, but two would have to pay more than their €80. The vote fails.', const [150, 80, 80], const [100, 100, 100]),
  '10.50:d': Figure('How the mechanism works.', 104, graphMarks(const {
    's': Node('State the\namounts', 44, 52, look: _b, tint: Tint.blue, fill: .12), 'q': Node('Sum at least\n€300?', 168, 52, look: _b, tint: Tint.orange, fill: .16), 'y': Node('buy, pay your\namount', 294, 24, look: _b, tint: Tint.teal, fill: .14), 'n': Node('do not buy', 294, 86, look: _b, tint: Tint.soft, fill: .1),
  }, const [Link('s', 'q'), Link('q', 'y', label: 'yes', side: Side.above), Link('q', 'n', label: 'no', side: Side.below)])),
  '10.52:d1': _dishwasher('First solution: 140 + 80 + 80 = 300.', const [150, 80, 80], const [140, 80, 80]),
  '10.52:d2': _dishwasher('Second solution: 150 + 80 + 70 = 300.', const [150, 80, 80], const [150, 80, 70]),
};

List<Item> _pair(double a, double b, Tint tint, {String first = '1', String second = '2'}) => [
  (at) => [for (final (i, (value, name)) in [(a, first), (b, second)].indexed) if ((at(2.8 + i * 4.2, 0), at(0, value).$2) case (final foot, final top)) ...[
    if (value > 0) Box(foot.$1 - 13, top, 26, foot.$2 - top, tint: tint, fill: .3, radius: 1), Note(name, foot.$1, foot.$2, side: Side.below, size: 11.5, gap: 2)]],
];

List<Mark> _lottery(double y, String good, String bad, String p, String q, {String name = 'A'}) => graphMarks({
  's': Node(name, 60, y, tint: Tint.blue, fill: .14, bold: true), 'g': Node(good, 270, y - 30, look: _b, tint: Tint.teal, fill: .14), 'b': Node(bad, 270, y + 30, look: _b, tint: Tint.orange, fill: .16),
}, [Link('s', 'g', label: p, side: Side.above), Link('s', 'b', label: q, side: Side.below)]);

List<Mark> _principle() => [
  for (final (i, (name, fixed, open)) in const [('maximum principle', 'given means', 'success as\nlarge as possible'), ('minimum principle', 'given success', 'means as\nsmall as possible')].indexed) ...[
    Box(8.0 + i * 180, 50, 66, 56, tint: Tint.soft, fill: .2, radius: 2), Box(90.0 + i * 180, i == 0 ? 20 : 72, 66, i == 0 ? 86 : 34, tint: Tint.teal, fill: .25, radius: 2), Stroke(i == 0 ? const [(123, 66), (123, 28)] : const [(303, 28), (303, 66)], tint: Tint.teal, width: 2.2, arrow: true),
    Note(fixed.replaceFirst(' ', '\n'), 41.0 + i * 180, 78, size: 11.5), Note(open, 123.0 + i * 180, 108, side: Side.below, size: 11, gap: 1), Note(name, 82.0 + i * 180, 138, side: Side.below, bold: true, size: 12, gap: 2),
  ],
];

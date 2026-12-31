import '../figure.dart';
import '../figure_kinds.dart';

/// The drawings of test questions, by the name behind `@` in the question.
/// They show only what the question says, never its answer.
final Map<String, Figure> questionFigures = {
  // Mathematics I
  'cards': _cards('The four cards on the table.', const ['B', 'E', '3', '6']),
  'guests': _cards('What you know about the four guests.', const ['beer', 'juice', '25', '15']),
  'maps_injective': Figure('The two maps one after the other.', 130, twoMapsMarks(const [['1'], ['1', '2'], ['1']], const [(0, 0)], const [(0, 0), (1, 0)],
    names: const ['', '', ''], maps: const ['f', 'g'])),
  'maps_surjective': Figure('The two maps one after the other.', 130, twoMapsMarks(const [['1'], ['1', '2', '3'], ['5']], const [(0, 1)], const [(0, 0), (1, 0), (2, 0)],
    names: const ['', '', ''], maps: const ['f', 'g'])),
  'relation_chain': _relation(3, const [Link('1', '1', side: Side.above), Link('2', '2', side: Side.left), Link('3', '3', side: Side.right), Link('1', '2'), Link('2', '3')]),
  'relation_pair': _relation(2, const [Link('1', '2', bend: 9), Link('2', '1', bend: 9)]),
  'relation_single': _relation(3, const [Link('1', '3')]),
  'relation_empty': _relation(2, const [], caption: 'The relation is empty, so there is no arrow at all.'),
  'relation_loops': _relation(4, const [Link('1', '1', side: Side.left), Link('2', '2', side: Side.right), Link('3', '3', side: Side.right), Link('4', '4', side: Side.left),
    Link('3', '4', bend: 9), Link('4', '3', bend: 9)]),
  'relation_none': _relation(4, const [Link('1', '4', bend: 9), Link('4', '1', bend: 9), Link('2', '3')]),
  'integers': grid('How the list begins.', const [['0', '1', '−1', '2', '−2', '…']], columns: const ['1', '2', '3', '4', '5', ''], rows: const ['Number'], over: 'position', names: 62, row: 36),
  'image_map': Figure('The map f.', 132, mappingMarks(const ['1', '2'], const ['a', 'b', 'c'], const [(0, 0), (1, 2)], left: 95)),
  'cantor': grid('Which numbers lie in which set.', const [['yes', 'yes', 'no'], ['no', 'no', 'yes'], ['no', 'no', 'no']],
    columns: const ['1', '2', '3'], rows: const [r'$f(1)$', r'$f(2)$', r'$f(3)$'], names: 62, row: 34),
  'seats_3': _seats(3, 2), 'seats_5': _seats(5, 3), 'seats_4': _seats(4, 3),
  'complex_modulus': plot('The number as a point of the plane.', [
    path(const [(0, 0), (3, -4)], arrow: true), guide(3, -4, onX: '3', xSide: Side.above), dot(3, -4, label: r'$3-4i$', side: Side.right),
  ], minX: -1.5, maxX: 6.5, minY: -5, maxY: 1.6, x: 'real', y: 'imaginary', height: 190, under: 10),
  'complex_polar': plot('The number as a point of the plane.', [
    path(const [(0, 0), (1.732, 1)], arrow: true), guide(1.732, 1, onX: r'$\sqrt{3}$', onY: '1'), dot(1.732, 1, label: r'$\sqrt{3}+i$', side: Side.right),
  ], maxX: 3.2, maxY: 1.7, x: 'real', y: 'imaginary', height: 170),
  // Formal Logic
  'infinite_children': Figure('Under child number n hangs a path of length n. To the right it goes on like this.', 178, [
    for (var n = 1; n <= 4; n++) ...[
      Stroke([(150, 14), (62.0 + (n - 1) * 62, 50)], width: 1.4),
      Stroke([(62.0 + (n - 1) * 62, 50), (62.0 + (n - 1) * 62, 50.0 + n * 28)], width: 1.4),
      for (var i = 0; i <= n; i++) Oval(62.0 + (n - 1) * 62, 50.0 + i * 28, 4.5, 4.5, tint: i == 0 ? Tint.blue : Tint.text, fill: 1, line: false),
      Note('$n', 62.0 + (n - 1) * 62, 50, side: n < 3 ? Side.left : Side.right, size: 12, gap: 8),
    ],
    const Oval(150, 14, 5.5, 5.5, tint: Tint.orange, fill: 1, line: false), const Note('root', 142, 14, side: Side.left, size: 12, gap: 2), const Note('…', 300, 48, size: 18),
  ]),
  'endless_paths': Figure('The arrows say that the path goes on forever.', 92, [
    for (final (y, name, both) in const [(22.0, 'T', false), (70.0, "T'", true)]) ...[
      Note(name, 30, y, bold: true, size: 13), Stroke([(both ? 100.0 : 130.0, y), (324, y)], arrow: true, width: 1.4),
      if (both) Stroke([(130, y), (78, y)], arrow: true, width: 1.4),
      for (var i = 0; i < 5; i++) Oval(130.0 + i * 38, y, 5, 5, tint: Tint.blue, fill: 1, line: false),
    ],
  ]),
  'pairs_chain': _relation(3, const [Link('1', '2'), Link('2', '3')]),
  'pairs_single': _relation(2, const [Link('1', '2')]),
  'worlds_loop': Figure('The arrows are the edges. P holds only at world 3.', 136, graphMarks(const {
    '1': Node('1', 100, 22), '2': Node('2', 100, 108), '3': Node('3', 230, 65, tint: Tint.blue, fill: .16, note: 'P', side: Side.below),
  }, const [Link('1', '2'), Link('1', '3'), Link('2', '3'), Link('3', '3', side: Side.right)])),
  'worlds_line': _worlds('The arrows are the edges. P holds only at world 3.', const ['1', '2', '3'], const ['', '', 'P']),
  'worlds_even': _worlds('Each world sees all larger ones. Only the arrows to the next world are drawn.', const ['0', '1', '2', '3', '4'], const ['A', '', 'A', '', 'A']),
  'worlds_small': _worlds('Each world sees all larger ones. Only the arrows to the next world are drawn.', const ['0', '1', '2', '3', '4'], const ['B', 'B', 'B', '', '']),
  'worlds_both': _worlds('Each world sees all larger ones. Only the arrows to the next world are drawn.', const ['0', '1', '2', '3', '4'], const ['A, B', 'B', 'A, B', '', 'A']),
  'worlds_box': _worlds('The worlds of the tableau and their edges.', const ['w', 'u', 'v'], const [r'$\Box R$', '', '']),
  'worlds_transitive': _worlds('The only edges of the frame.', const ['w', 'u', 'v'], const ['', '', '']),
  'worlds_four': _worlds('The edges of the frame.', const ['1', '2', '3', '4'], const ['', '', '', '']),
  // Functional Programming
  'tree_small': _tree(const {'': '5', 'l': '2', 'r': '8'}),
  'tree_right_child': _tree(const {'': '8', 'l': '3', 'r': '9', 'lr': '5'}),
  'tree_five': _tree(const {'': '6', 'l': '4', 'r': '9', 'll': '1', 'lr': '5'}),
  'tree_seven': _tree(const {'': '6', 'l': '4', 'r': '9', 'll': '1', 'lr': '7'}),
  // Databases
  'cooks': _cooks, 'bus_plan': _busPlan,
  'bus_rename': Figure('Part of the two tables before the new name.', 118, [
    const Note('Stop', 40, 12, side: Side.right, bold: true, gap: 0), const Note('Plan', 180, 12, side: Side.right, bold: true, gap: 0),
    for (final (i, row) in const [['name'], ['Mitte'], ['Hafen']].indexed) ...cellMarks(row, 40, 24.0 + i * 30, width: 80, height: 27, tint: Tint.soft, fill: i == 0 ? .25 : .06),
    for (final (i, row) in const [['vehicle', 'direction'], ['BUS-01', 'Mitte'], ['BUS-02', 'Hafen']].indexed) ...cellMarks(row, 180, 24.0 + i * 30, width: 80, height: 27, tint: Tint.soft, fill: i == 0 ? .25 : .06),
  ]),
  // Business Administration
  'pump_years': Figure('The history of the pump.', 82, [
    const Stroke([(8, 50), (342, 50)], tint: Tint.soft, width: 1.4, arrow: true),
    for (final (x, year, text) in const [(45.0, '2021', 'developed'), (125.0, '2024', 'first sold'), (285.0, '2032', 'used by most farms')]) ...[
      Oval(x, 50, 5, 5, tint: Tint.blue, fill: 1, line: false), Note(text, x, 50, side: Side.above, size: 12, gap: 10), Note(year, x, 50, side: Side.below, bold: true, gap: 10)],
  ]),
  'tax_free': Figure('The income is cut at €10,000.', 76, const [
    Box(5, 24, 136, 32, tint: Tint.soft, fill: .1), Box(141, 24, 204, 32, tint: Tint.orange, fill: .25), Note('tax-free', 73, 40), Note('taxed at 20 %', 243, 40),
    Note('€0', 5, 20, side: Side.aboveRight, size: 12, gap: 0), Note('€10,000', 141, 20, side: Side.above, size: 12, gap: 0), Note('€25,000', 345, 20, side: Side.aboveLeft, size: 12, gap: 0),
  ]),
  'balance': _balance('Both sides of the balance sheet are equally high.', 'Assets\n€80,000', 'Equity: ?', 'Liabilities\n€30,000', 30 / 80),
  'profit': columns('The expenses are taken away from the revenue one after the other.', [
    column('Revenue', 20, '€20,000'), column('Other\nexpenses', 8, '−€12,000', from: 20, tint: Tint.orange), column('Depre-\nciation', 5, '−€3,000', from: 8, tint: Tint.orange), column('Profit', 5, '?', tint: Tint.teal),
  ], steps: true, height: 180),
  'cash': columns('From the opening cash to the closing cash.', [
    column('Opening', 5, '€5,000'), column('Operating', 13, '+€8,000', from: 5, tint: Tint.teal), column('Investing', 7, '−€6,000', from: 13, tint: Tint.orange),
    column('Financing', 9, '+€2,000', from: 7, tint: Tint.teal), column('Closing', 9, '?'),
  ], steps: true, height: 180),
  'two_years': Figure('The money comes in two years. You look for its value today.', 82, [
    const Stroke([(20, 44), (336, 44)], tint: Tint.soft, width: 1.4, arrow: true),
    for (final (x, time, money) in const [(50.0, 'today', '?'), (170.0, 'in 1 year', ''), (290.0, 'in 2 years', '€1,210')]) ...[
      Oval(x, 44, 5, 5, tint: Tint.blue, fill: 1, line: false), if (money.isNotEmpty) Note(money, x, 44, side: Side.above, bold: true, gap: 10), Note(time, x, 44, side: Side.below, size: 12, gap: 10)],
  ]),
  'morphological': Figure('A combination takes one box from each row.', 112, [
    for (final (i, (name, cells)) in const [('Material', ['wood', 'metal', 'glass', 'paper']), ('Shape', ['round', 'square', 'oval']), ('Colour', ['red', 'blue'])].indexed) ...[
      Note(name, 66, 19 + i * 37, side: Side.left, bold: true, size: 12), ...cellMarks(cells, 74, 4.0 + i * 37, width: 64, height: 30)],
  ]),
  'stations': Figure('The three stations of the line, in units per hour.', 56, chainMarks(const [('70', ''), ('40', ''), ('55', '')], top: 8, size: 15)),
  'stations_improved': Figure('The line after the improvement, in units per hour.', 56, chainMarks(const [('70', ''), ('60', ''), ('55', '')], top: 8, size: 15)),
  // Economics
  'high_price': plot('The orange line is the price at the moment.', [
    path(const [(1.4, 8.6), (8.6, 1.4)], label: 'Demand', side: Side.right), path(const [(1.4, 1.4), (8.6, 8.6)], label: 'Supply', side: Side.right),
    path(const [(0, 7), (9.6, 7)], tint: Tint.orange, dashed: true),
  ], maxX: 11.5, maxY: 10, x: 'Quantity', y: 'Price', height: 190),
  'ticket': columns('What the person would pay and what the ticket costs.', [column('would pay', 50, '€50'), column('price', 35, '€35', tint: Tint.orange)], height: 160),
  'monopoly': plot('Demand and marginal cost of the monopolist.', [
    path(const [(0, 40), (40, 0)]), words(r'$p=40-q$', 14, 27, side: Side.aboveRight), path(const [(0, 10), (40, 10)], tint: Tint.orange, label: r'$MC=10$', side: Side.above),
    words('40', -.8, 40, side: Side.left, size: 12), words('10', -.8, 10, side: Side.left, size: 12),
  ], maxX: 47, maxY: 45, x: 'Quantity q', y: 'Euro', height: 190),
  'condorcet': grid('How the three groups rank the options.', const [['A', 'B', 'C'], ['B', 'C', 'A'], ['C', 'A', 'B']],
    columns: const ['Rank 1', 'Rank 2', 'Rank 3'], rows: const ['Group 1', 'Group 2', 'Group 3'], names: 66, row: 34),
  'majorities': cycle('An arrow leads from the option that the majority prefers to the other one.', const ['A', 'B', 'C'], height: 150, rx: 90),
  'first_votes': bars('The first votes.', const [('A', 40, '40 %'), ('B', 35, '35 %'), ('C', 25, '25 %')], names: 30),
  'game_coordination': grid('The first number belongs to player 1, the second to player 2.', const [['4, 4', '0, 0'], ['0, 0', '3, 3']],
    over: 'player 2', columns: const ['A', 'B'], rows: const ['player 1: A', 'player 1: B'], names: 82, row: 38),
  'game_dilemma': grid('The first number belongs to player 1, the second to player 2.', const [['3, 3', '0, 5'], ['5, 0', '1, 1']],
    over: 'player 2', columns: const ['cooperate', 'defect'], rows: const ['cooperate', 'defect'], names: 74, row: 38),
  'delay': columns('What the trip brings the driver and what it costs the others.', [column('benefit', 12, '€12', tint: Tint.teal), column('delay for others', 20, '€20', tint: Tint.orange)], height: 160),
  'lottery': _chances('The two results and their probabilities.', const [('0.3', '€100'), ('0.7', '€0')]),
  'wealth': _chances('The two possible values of the wealth.', const [('0.5', '€100'), ('0.5', '€900')]),
  'net_wealth': _balance('What the household owns, and what belongs to it after the debts.', 'Assets\n€60,000', 'Net wealth: ?', 'Debts\n€25,000', 25 / 60),
  'incomes': bars('The five incomes.', const [('Person 1', 1000, '€1,000'), ('Person 2', 1300, '€1,300'), ('Person 3', 1600, '€1,600'), ('Person 4', 2000, '€2,000'), ('Person 5', 6000, '€6,000')], names: 66, row: 26),
  'transfer': bars('The two incomes before the tax.', const [('Person 1', 1200, '€1,200'), ('Person 2', 4200, '€4,200')], names: 66),
  'research': bars('Cost and gains of the research, in million euros.', const [('cost', 2, '2'), ('gain of society', 5, '5'), ('gain of the firm', 1, '1')], tints: const [Tint.orange, Tint.teal, Tint.blue], names: 104),
  'lamp': columns('How much the lamp is worth to each neighbour, and what it costs.', [column('A', 50, '€50'), column('B', 80, '€80'), column('C', 60, '€60'), column('cost', 170, '€170', tint: Tint.orange)], height: 180),
  'vote_values': columns('How much the project is worth to each of the three.', [column('Person 1', 150, '€150'), column('Person 2', 60, '€60'), column('Person 3', 60, '€60')], height: 160),
};

Figure _cards(String caption, List<String> cards) => Figure(caption, 84, [
  for (final (i, card) in cards.indexed) ...[
    Box(28.0 + i * 76, 4, 62, 76, tint: Tint.blue, fill: .1, radius: 8), Note(card, 59.0 + i * 76, 42, size: card.length > 2 ? 16 : 24, bold: true)],
]);

/// The numbers 1, 2, ... with an arrow for each pair.
Figure _relation(int count, List<Link> links, {String caption = 'An arrow from 1 to 2 stands for the pair (1,2).'}) {
  final places = switch (count) {
    2 => const [(125.0, 30.0), (225.0, 30.0)],
    3 => const [(175.0, 44.0), (112.0, 116.0), (238.0, 116.0)],
    _ => const [(120.0, 24.0), (230.0, 24.0), (230.0, 104.0), (120.0, 104.0)],
  };
  return Figure(caption, switch (count) {2 => 60, 3 => 140, _ => 128}, graphMarks({
    for (final (i, (x, y)) in places.indexed) '${i + 1}': Node('${i + 1}', x, y, tint: Tint.blue, fill: .12),
  }, links));
}

/// Worlds in a row, each with an edge to the next one, and below them what holds there.
Figure _worlds(String caption, List<String> names, List<String> holds) {
  final step = 300 / names.length, wide = holds.any((one) => one.isNotEmpty);
  return Figure(caption, wide ? 66 : 42, graphMarks({
    for (final (i, name) in names.indexed) name: Node(name, 25 + step * (i + .5), 20,
      tint: holds[i].isEmpty ? Tint.text : Tint.blue, fill: holds[i].isEmpty ? 0 : .16, note: holds[i], side: Side.below),
  }, [for (var i = 0; i + 1 < names.length; i++) Link(names[i], names[i + 1])]));
}

/// A binary tree. The key of a node is the way to it: l for left, r for right.
Figure _tree(Map<String, String> values) {
  double x(String way) => way.split('').indexed.fold(175, (x, step) => x + (step.$2 == 'l' ? -1 : step.$2 == 'r' ? 1 : 0) * (step.$1 == 0 ? 80 : 44));
  return Figure('The tree of the question.', values.keys.any((way) => way.length > 1) ? 142 : 92, graphMarks({
    for (final MapEntry(key: way, value: text) in values.entries) way: Node(text, x(way), 20.0 + way.length * 50, tint: Tint.blue, fill: .12),
  }, [for (final way in values.keys) if (way.isNotEmpty) Link(way.substring(0, way.length - 1), way, arrow: false)]));
}

Figure _seats(int seats, int students) {
  final left = 175 - seats * 29.0;
  return Figure('Before the break: $students students (blue) on $seats seats.', 50, [
    for (var i = 0; i < seats; i++) ...[
      Box(left + i * 58 + 4, 4, 50, 42, tint: i < students ? Tint.blue : Tint.soft, fill: i < students ? .2 : .05),
      if (i < students) Note('ABC'[i], left + i * 58 + 29, 25, bold: true, size: 14),
    ],
  ]);
}

/// One high box on the left, two on the right that are together as high.
Figure _balance(String caption, String whole, String unknown, String known, double part) => Figure(caption, 142, [
  Box(60, 4, 110, 134, tint: Tint.blue, fill: .16), Note(whole, 115, 71),
  Box(180, 4, 110, 134 * (1 - part) - 2, tint: Tint.teal, fill: .16), Note(unknown, 235, 4 + 67 * (1 - part), bold: true),
  Box(180, 138 - 134 * part, 110, 134 * part, tint: Tint.orange, fill: .18), Note(known, 235, 138 - 67 * part),
]);

Figure _chances(String caption, List<(String, String)> results) => Figure(caption, 112, [
  for (final (i, (chance, result)) in results.indexed) ...[
    Stroke([(98, 56), (226, 22.0 + i * 68)], arrow: true), Note(chance, 160, 39.0 + i * 34, side: i == 0 ? Side.above : Side.below, size: 12.5, gap: 5),
    Box(230, 6.0 + i * 68, 76, 32, tint: Tint.blue, fill: .14), Note(result, 268, 22.0 + i * 68, bold: true),
  ],
  const Oval(92, 56, 5, 5, tint: Tint.orange, fill: 1, line: false),
]);

final _cooks = Figure('Each arrow is a foreign key.', 142, graphMarks(const {
  'c': Node('Cook', 70, 22, look: Look.box, width: 90, tint: Tint.blue, fill: .14), 'r': Node('Recipe', 280, 22, look: Look.box, width: 90, tint: Tint.blue, fill: .14),
  'v': Node('Vote', 175, 116, look: Look.box, width: 90, tint: Tint.orange, fill: .16),
}, const [Link('r', 'c', label: 'author'), Link('v', 'c', label: 'cookID', side: Side.belowLeft), Link('v', 'r', label: 'recipeID', side: Side.belowRight)]));

final _busPlan = Figure('Each arrow is a foreign key.', 122, graphMarks(const {
  'p': Node('Plan', 48, 100, look: Look.box, width: 80, tint: Tint.orange, fill: .16), 'v': Node('Vehicle', 180, 100, look: Look.box, width: 80, tint: Tint.blue, fill: .14),
  'l': Node('Line', 306, 100, look: Look.box, width: 74, tint: Tint.blue, fill: .14), 's': Node('Stop', 48, 20, look: Look.box, width: 80, tint: Tint.blue, fill: .14),
}, const [Link('p', 'v', label: 'vehicle'), Link('v', 'l', label: 'line'), Link('p', 's', label: 'stop, direction', side: Side.right)]));

import 'dart:math' as math;
import '../figure.dart';
import '../figure_kinds.dart';
import 'extra_figures.dart';
import 'bwl_2.dart';

// Drawings for the pages of BWL. `4.7:d` stands at the end of page 4.7, `4.7:s2` behind the block with this id.

const _b = Look.box;

/// Columns of boxes on top of each other, as high as their values: balance sheets and the parts of a price.
List<Mark> stackMarks(List<(String, List<(String, double, Tint)>)> stacks, {double top = 22, double height = 130, double gap = 60, double left = 0, double right = 350, double full = 0}) {
  final width = (right - left - gap * (stacks.length - 1)) / stacks.length;
  final most = full > 0 ? full : stacks.map((one) => one.$2.fold(0.0, (sum, part) => sum + part.$2)).reduce(math.max);
  final marks = <Mark>[];
  for (final (i, (name, parts)) in stacks.indexed) {
    final x = left + i * (width + gap);
    var y = top;
    if (name.isNotEmpty) marks.add(Note(name, x + width / 2, top, side: Side.above, bold: true, size: 12, gap: 5));
    for (final (text, value, tint) in parts) {
      final high = height * value / most;
      marks.addAll([Box(x + 1, y + 1, width - 2, high - 2, tint: tint, fill: .16, radius: 4), Note(text, x + width / 2, y + high / 2, size: 12)]);
      y += high;
    }
  }
  return marks;
}

/// The nine fields of the canvas. The [marked] ones are coloured.
Figure canvas(String caption, Set<String> marked) => Figure(caption, 188, [
  for (final (name, text, x, y, w, h) in const [
    ('KP', 'Key\npartners', 0.0, 0.0, 70.0, 128.0), ('KA', 'Key\nactivities', 70.0, 0.0, 70.0, 64.0), ('KR', 'Key\nresources', 70.0, 64.0, 70.0, 64.0),
    ('VP', 'Value\nproposition', 140.0, 0.0, 70.0, 128.0), ('CR', 'Customer\nrelations', 210.0, 0.0, 70.0, 64.0), ('CH', 'Channels', 210.0, 64.0, 70.0, 64.0),
    ('CS', 'Customer\nsegments', 280.0, 0.0, 70.0, 128.0), ('C', 'Cost structure', 0.0, 128.0, 175.0, 56.0), ('R', 'Revenue streams', 175.0, 128.0, 175.0, 56.0),
  ]) ...[
    Box(x + 1, y + 1, w - 2, h - 2, tint: marked.contains(name) ? Tint.orange : Tint.soft, fill: marked.contains(name) ? .22 : .05, radius: 3),
    Note(text, x + w / 2, y + h / 2, size: 11, bold: marked.contains(name)),
  ],
]);

/// The four forces around a business model. The [now] one is coloured.
Figure _around(String caption, String now) => Figure(caption, 166, graphMarks({
  for (final (name, x, y) in const [('Trends', 175.0, 18.0), ('Industry', 50.0, 82.0), ('Market', 300.0, 82.0), ('Macroeconomy', 175.0, 146.0)])
    name: Node(name, x, y, look: _b, tint: name == now ? Tint.orange : Tint.soft, fill: name == now ? .22 : .06, bold: name == now),
  'model': const Node('Business\nmodel', 175, 82, look: _b, tint: Tint.blue, fill: .14, bold: true),
}, [for (final name in const ['Trends', 'Industry', 'Market', 'Macroeconomy']) Link(name, 'model', tint: name == now ? Tint.orange : Tint.soft)]));

/// Lying bars that start and end at given places from 0 to 1.
List<Mark> _spans(List<(String, double, double, String, Tint)> rows, {double left = 96, double top = 4, double row = 32}) => [
  for (final (i, (name, from, to, text, tint)) in rows.indexed) if (top + (i + .5) * row case final y) ...[
    if (name.isNotEmpty) Note(name, left - 4, y, side: Side.left, size: 12),
    Box(left + (350 - left) * from, y - 11, (350 - left) * (to - from), 22, tint: tint, fill: .2, radius: 4),
    if (text.isNotEmpty) Note(text, left + (350 - left) * (from + to) / 2, y, size: 11.5),
  ],
];

/// Small charts next to each other, each with its name below.
List<Mark> _small(List<(String, Item)> charts, {double maxX = 10, double maxY = 10, String x = '', String y = '', double height = 74}) {
  final width = 350 / charts.length;
  return [
    for (final (i, (name, item)) in charts.indexed) ...[
      ...plotMarks([item], maxX: maxX, maxY: maxY, left: i * width + 16, right: (i + 1) * width - 20, top: 26, bottom: 26 + height, x: x, y: y),
      Note(name, (i + .5) * width, 26 + height + 18, side: Side.below, size: 12, bold: true, gap: 2),
    ],
  ];
}

List<Mark> _balance(double x, String name, double left, double right, {Tint a = Tint.soft, Tint b = Tint.soft, List<Mark> more = const []}) => [
  Stroke([(x - 36, 26), (x + 36, 26)]), Stroke([(x, 26), (x, 92)]),
  Box(x - 32, 90 - left, 28, left, tint: a, fill: .25, radius: 2), Box(x + 4, 90 - right, 28, right, tint: b, fill: .25, radius: 2),
  Note(name, x, 96, side: Side.below, size: 11.5, gap: 2), ...more,
];

final bwlPageFigures = <String, Figure>{
  // ---- 1
  '1.20:d': tree('The centre for founding companies (ZUg) and its two sides.', const Branch('ZUg', [
    Branch('Scientific\nmanagement', [], Tint.blue, .12, 'teaching,\nmotivation'),
    Branch('Start-up support', [], Tint.teal, .12, 'advice on grants,\napplications, IP'),
  ], Tint.orange, .16), level: 62, height: 142, look: _b),
  '1.30:d': Figure('Four things that new companies do for the economy.', 150, graphMarks(const {
    'new': Node('New\ncompanies', 175, 75, look: _b, tint: Tint.orange, fill: .16, bold: true),
    'a': Node('new technologies', 70, 20, look: _b, tint: Tint.blue, fill: .12), 'b': Node('prosperity', 290, 20, look: _b, tint: Tint.blue, fill: .12),
    'c': Node('jobs', 60, 130, look: _b, tint: Tint.blue, fill: .12), 'd': Node('younger companies', 275, 130, look: _b, tint: Tint.blue, fill: .12),
  }, const [Link('new', 'a'), Link('new', 'b'), Link('new', 'c'), Link('new', 'd')])),
  '1.33:d': chain('One question leads to the next one.', const [('Goal', 'What do\nI want?'), ('Company', 'Which\nkind?'), ('Risk', 'Do I\naccept it?'), ('Strategy', 'When\nand how?')],
    tints: const [Tint.blue, Tint.blue, Tint.orange, Tint.teal], size: 12),
  // ---- 2
  '2.7:d': chain('New machines change production, and production changes society.', const [('New machines', 'steam engine,\nmachine tools'), ('Factories', 'instead of work\nby hand'), ('Society', 'new economic and\nsocial structures')],
    tints: const [Tint.orange, Tint.blue, Tint.teal]),
  '2.9:d': const Figure('The pump lifts the ground water, so that people can work deeper in the mine.', 160, [
    Stroke([(0, 50), (130, 50)]), Stroke([(170, 50), (350, 50)]), Stroke([(130, 50), (130, 150), (300, 150), (300, 110), (170, 110), (170, 50)]),
    Area([(130, 134), (300, 134), (300, 150), (130, 150)], fill: .35), Note('ground water', 235, 122, size: 12),
    Stroke([(150, 142), (150, 22)], tint: Tint.blue, width: 2.4, arrow: true), Stroke([(154, 14), (196, 14)], tint: Tint.blue, width: 2.4, arrow: true),
    Box(30, 14, 84, 32, tint: Tint.orange, fill: .2), Note('steam engine', 72, 30, size: 12), Stroke([(116, 30), (146, 30)], arrow: true),
    Note('water flows away', 202, 14, side: Side.right, size: 12), Note('coal mine', 60, 100, size: 12),
  ]),
  '2.10:d': timeline('From the first pump to the improved engine and electricity.', const [(.12, '1712', 'Newcomen:\npump'), (.45, '1769', 'Watt: higher\nefficiency'), (.88, 'until today', 'basis of\nelectrification')], tints: const [Tint.soft, Tint.orange, Tint.teal]),
  '2.12:d': Figure('Many conditions came together in Great Britain.', 170, graphMarks(const {
    'r': Node('Industrial\nrevolution', 175, 85, look: _b, tint: Tint.orange, fill: .18, bold: true),
    'a': Node('peace', 60, 18, look: _b, tint: Tint.blue, fill: .1), 'b': Node('productive farming', 235, 18, look: _b, tint: Tint.blue, fill: .1),
    'c': Node('coal', 32, 85, look: _b, tint: Tint.blue, fill: .1), 'd': Node('many workers', 300, 85, look: _b, tint: Tint.blue, fill: .1),
    'e': Node('one customs area', 85, 152, look: _b, tint: Tint.blue, fill: .1), 'f': Node('world empire', 265, 152, look: _b, tint: Tint.blue, fill: .1),
  }, const [Link('a', 'r'), Link('b', 'r'), Link('c', 'r'), Link('d', 'r'), Link('e', 'r'), Link('f', 'r')])),
  '2.15:d': const Figure('The product moves and every worker does one step.', 104, [
    Box(10, 58, 330, 10, tint: Tint.soft, fill: .3, radius: 5), Oval(22, 78, 7, 7, tint: Tint.soft), Oval(328, 78, 7, 7, tint: Tint.soft),
    Box(30, 46, 34, 10, tint: Tint.blue, fill: .5), Box(118, 46, 34, 10, tint: Tint.blue, fill: .5), Box(124, 36, 20, 10, tint: Tint.blue, fill: .5),
    Box(206, 46, 34, 10, tint: Tint.blue, fill: .5), Box(212, 36, 20, 10, tint: Tint.blue, fill: .5), Oval(214, 56, 5, 5, tint: Tint.orange, fill: 1), Oval(232, 56, 5, 5, tint: Tint.orange, fill: 1),
    Note('worker 1', 47, 14, size: 12), Note('worker 2', 135, 14, size: 12), Note('worker 3', 223, 14, size: 12), Note('finished', 308, 40, size: 12, bold: true),
    Stroke([(120, 94), (230, 94)], arrow: true),
  ]),
  '2.17:d': bars('Before the First World War most chemical products came from Germany.', const [('Germany', 80, '80%'), ('all others', 20, '20%')], tints: const [Tint.orange, Tint.soft]),
  '2.21:d': ladder('The most important areas of each revolution.', const [('1  Steam', 'farming, food, glass, mining, railway'), ('2  Electricity', 'physics, chemistry, electric light'), ('3  Electronics', 'computers, software, World Wide Web')],
    step: 44, box: 118, tints: const [Tint.orange, Tint.blue, Tint.teal]),
  '2.27:d': Figure('Every stage of value creation sends its data and is controlled in real time.', 124, [
    ...chainMarks(const [('Supplier', ''), ('Production', ''), ('Customer', '')], top: 70),
    const Box(60, 6, 230, 30, tint: Tint.orange, fill: .16), const Note('data in the cloud', 175, 21, bold: true),
    for (final x in const [51.0, 175.0, 299.0]) ...[Stroke([(math.max(70, math.min(x, 280)) - 5, 66), (math.max(70, math.min(x, 280)) - 5, 40)], tint: Tint.orange, dashed: true, arrow: true), Stroke([(math.max(70, math.min(x, 280)) + 5, 40), (math.max(70, math.min(x, 280)) + 5, 66)], tint: Tint.orange, dashed: true, arrow: true)],
  ]),
  '2.29:d': Figure('The criticism: perhaps there is no fourth revolution, only a second phase of the third one.', 92, [
    const Note('announced', 84, 14, side: Side.left, size: 12), const Note('criticism', 84, 58, side: Side.left, size: 12),
    const Box(90, 0, 126, 28, tint: Tint.blue, fill: .15), const Note('third', 153, 14), const Box(220, 0, 128, 28, tint: Tint.orange, fill: .15), const Note('fourth', 284, 14),
    const Box(90, 42, 258, 34, tint: Tint.blue, fill: .06), const Box(94, 46, 122, 26, tint: Tint.blue, fill: .15), const Note('phase 1', 155, 59), const Box(222, 46, 122, 26, tint: Tint.blue, fill: .15), const Note('phase 2', 283, 59),
  ]),
  '2.34:d': const Figure('Innovations from three worlds grow together (Schwab).', 172, [
    Overlap([Oval(130, 62, 78, 54), Oval(220, 62, 78, 54), Oval(175, 114, 78, 54)], tint: Tint.orange, fill: .45),
    Oval(130, 62, 78, 54, tint: Tint.blue, fill: .1), Oval(220, 62, 78, 54, tint: Tint.teal, fill: .1), Oval(175, 114, 78, 54, tint: Tint.orange, fill: .1),
    Note('physical', 92, 50, size: 12), Note('digital', 260, 50, size: 12), Note('biological', 175, 146, size: 12),
  ]),
  '2.36:d': plot('A transformation would end at a new equilibrium. The real process never ends.', [
    path(const [(0, 1), (3, 1), (4, 6), (9, 6)], dashed: true), path(const [(0, 1), (9, 8.6)], tint: Tint.orange),
    words('transformation', 6.9, 4.6), words('constant learning', 5.4, 8.4),
  ], maxX: 9, maxY: 10, x: 'Time', y: 'State', height: 180),
  '2.38:d': Figure('Three kinds of environment: calm, changing and turbulent.', 134, _small([
    ('certain', path(const [(0, 4), (10, 4)], tint: Tint.teal)), ('foreseeable', path(const [(0, 2), (3, 3.2), (6, 5.5), (10, 7.5)])),
    ('open', path(const [(0, 4), (1.5, 8), (2.6, 2), (4, 6.5), (5, 1), (6.6, 9), (8, 3.5), (10, 7)], tint: Tint.orange)),
  ])),
  // ---- 3
  '3.9:d': tree('Two legal forms of European law and the group they belong to.', const Branch('European law', [
    Branch('EWIV', [], Tint.blue, .12, 'partnership,\nlike the OHG'), Branch('SE', [], Tint.orange, .12, 'corporation,\nat least €120,000'),
  ]), loose: 3, level: 58, height: 126, look: _b),
  '3.14:d': tree('One subject, three questions.', const Branch('Taxes', [
    Branch('Law', [], Tint.blue, .12, 'What does\nit mean?'), Branch('Economics', [], Tint.teal, .12, 'What are\nthe effects?'), Branch('Business', [], Tint.orange, .12, 'How can a\nfirm plan?'),
  ]), level: 58, height: 126, look: _b),
  '3.17:d': Figure('Without an agreement both countries tax the same income.', 128, graphMarks(const {
    'i': Node('one income', 175, 22, look: _b, tint: Tint.orange, fill: .16), 'a': Node('Country A\ntax', 60, 72, look: _b, tint: Tint.blue, fill: .12), 'b': Node('Country B\ntax', 290, 72, look: _b, tint: Tint.blue, fill: .12),
    'd': Node('agreement (DBA)', 175, 114, look: _b, tint: Tint.teal, fill: .12),
  }, const [Link('i', 'a'), Link('i', 'b'), Link('d', 'a', dashed: true, arrow: false), Link('d', 'b', dashed: true, arrow: false)])),
  '3.18:d': tree('Three ways in which companies react to their tax burden.', const Branch('Tax burden', [
    Branch('invest\ntoo much', [], Tint.blue, .12), Branch('move to\nanother place', [], Tint.blue, .12), Branch('act\nillegally', [], Tint.orange, .16),
  ]), arrows: true, level: 62, look: _b),
  '3.23:d': tree('The three kinds of tax base.', const Branch('Tax on …', [
    Branch('Earnings', [], Tint.blue, .12, 'what you\nearn'), Branch('Transactions', [], Tint.teal, .12, 'what\nhappens'), Branch('Assets', [], Tint.orange, .12, 'what you\nown'),
  ]), level: 58, height: 126, look: _b),
  '3.24:d': Figure('An indirect tax: the company pays it to the state, but the customer carries it in the price.', 76, graphMarks(const {
    'c': Node('Customer', 46, 30, look: _b, tint: Tint.orange, fill: .16), 'f': Node('Company', 175, 30, look: _b, tint: Tint.blue, fill: .12), 's': Node('State', 310, 30, look: _b, tint: Tint.teal, fill: .12),
  }, const [Link('c', 'f', label: 'price'), Link('f', 's', label: 'tax')]) + const [Note('carries the tax', 46, 46, side: Side.below, size: 11.5), Note('sends it', 175, 46, side: Side.below, size: 11.5)]),
  '3.28:d': plot('The average rate is the slope of the line from zero to the point on the tariff.', [
    curve((x) => x * x / 10, 0, 10, tint: Tint.blue), path(const [(0, 0), (7, 4.9)], tint: Tint.orange, dashed: true), dot(7, 4.9), guide(7, 4.9, onX: 'BMG', onY: 'S'), words('average rate', 2.7, 3.9),
  ], maxX: 10, maxY: 10, x: 'Tax base', y: 'Tax', height: 180),
  '3.31:d': chain('How the tax base of an employee is found.', const [('Wage', ''), ('− allowances', ''), ('− expenses', ''), ('= tax base', '')], tints: const [Tint.blue, Tint.soft, Tint.soft, Tint.teal], size: 11.5, arrows: false),
  '3.36:d': grid('The most important differences in short.', const [['at least partly unlimited', 'limited'], ['none', 'needed'], ['none', 'far-reaching'], ['simple, cheaper', 'complicated, dearer']],
    columns: const ['Partnership', 'Corporation'], rows: const ['Liability', 'Capital', 'Publishing', 'Founding'], names: 74, row: 34, size: 11.5, marked: const {(0, 1), (1, 0), (2, 0), (3, 0)}),
  // ---- 4
  '4.4:d': cycle('The four steps of controlling. After the check, planning starts again.', const ['Plan', 'Decide', 'Implement', 'Check'], rx: 100, height: 160),
  '4.5:d': Figure('Who starts the planning: the top, the bottom, or both in turns.', 126, [
    for (final (i, name) in const ['top-down', 'bottom-up', 'circular'].indexed) ...[
      ...graphMarks({
        'a': Node('Management', 58 + i * 117, 20, look: _b, tint: Tint.blue, fill: .12, size: 11.5), 'b': Node('Departments', 58 + i * 117, 84, look: _b, tint: Tint.teal, fill: .12, size: 11.5),
      }, [if (i == 0) const Link('a', 'b'), if (i == 1) const Link('b', 'a'), if (i == 2) ...const [Link('a', 'b', bend: 8), Link('b', 'a', bend: 8)]]),
      Note(name, 58 + i * 117, 104, side: Side.below, bold: true, size: 12),
    ],
  ]),
  '4.7:d': Figure('One view starts inside the company, the other one in the market. Both lead to action.', 98, graphMarks(const {
    'r': Node('Resources\ninside the firm', 58, 26, look: _b, tint: Tint.blue, fill: .12), 'm': Node('Market\noutside the firm', 290, 26, look: _b, tint: Tint.teal, fill: .12), 'p': Node('Implement and measure', 175, 82, look: _b, tint: Tint.orange, fill: .16),
  }, const [Link('r', 'p'), Link('m', 'p')])),
  '4.8:d': Figure('Each plan needs the one before it. In the end all plans become numbers.', 122, [
    ...chainMarks(const [('Sales', ''), ('Production', ''), ('Procurement', '')], boxHeight: 32),
    ...graphMarks(const {'n': Node('Profit plan, financial plan, planned balance sheet', 175, 100, look: _b, tint: Tint.orange, fill: .16)}, const []),
    for (final x in const [51.0, 175.0, 299.0]) Stroke([(x, 42), (x, 80)], arrow: true, tint: Tint.soft),
  ]),
  '4.10:d': Figure('A usual budget starts from last year. Zero-base budgeting starts from nothing.', 158, stackMarks(const [
    ('Usual', [('change', 24, Tint.orange), ("last year's budget", 100, Tint.soft)]), ('Zero-base', [('reason 3', 34, Tint.teal), ('reason 2', 40, Tint.teal), ('reason 1', 50, Tint.teal)]),
  ])),
  '4.11:d': plot('Today the forecast shows a gap to the target. At the end the actual value is compared.', [
    path(const [(0, 0), (10, 9)], tint: Tint.soft, dashed: true), path(const [(0, 0), (5, 3.4)], width: 2.4), path(const [(5, 3.4), (10, 7)], tint: Tint.orange, dashed: true),
    dot(5, 3.4), dot(10, 9, label: 'target', side: Side.aboveLeft), dot(10, 7, tint: Tint.orange), words('forecast', 8.6, 4.2), words('actual', 3.4, 1.2), guide(5, 3.4, onX: 'today'),
  ], maxX: 10, maxY: 10, y: 'Sales', height: 184),
  '4.12:d': plot('A deviation report is written only when a value leaves the allowed range.', [
    area(const [(0, 3), (10, 3), (10, 7), (0, 7)], tint: Tint.teal, fill: .14), path(const [(0, 5), (1.5, 6), (3, 4.2), (4.5, 5.6), (6, 4.6), (7.5, 8.6), (9, 5.4)]), dot(7.5, 8.6, label: 'report', tint: Tint.orange, side: Side.left),
    words('allowed range', 2, 3.6, size: 11.5),
  ], maxX: 10, maxY: 10, x: 'Weeks', y: 'Costs', height: 170),
  '4.13:d': tree('The two families of key figures.', const Branch('Key figures', [
    Branch('Absolute', [], Tint.blue, .12, 'sum, difference,\naverage'), Branch('Ratios', [], Tint.teal, .12, 'one number divided\nby another'),
  ]), level: 58, height: 126, look: _b),
  '4.14:d': Figure('The return on investment is taken apart step by step.', 210, treeMarks(const Branch('Return on investment', [
    Branch('Capital\nturnover', [Branch('Sales'), Branch('Total\ncapital')], Tint.blue, .12), Branch('Return\non sales', [Branch('Profit'), Branch('Sales')], Tint.teal, .12),
  ], Tint.orange, .18), look: _b, level: 66) + const [Note('×', 175, 86, size: 18, bold: true), Note('divide', 90, 180, size: 11.5), Note('divide', 262, 180, size: 11.5)]),
  '4.16:d': Figure('External accounting informs people outside the company.', 162, graphMarks(const {
    'a': Node('External\naccounting', 60, 80, look: _b, tint: Tint.orange, fill: .16, bold: true), 'o': Node('Owners', 270, 16, look: _b, tint: Tint.blue, fill: .12), 'l': Node('Lenders', 270, 58, look: _b, tint: Tint.blue, fill: .12),
    's': Node('Suppliers', 270, 100, look: _b, tint: Tint.blue, fill: .12), 't': Node('Tax authorities', 270, 142, look: _b, tint: Tint.blue, fill: .12),
  }, const [Link('a', 'o'), Link('a', 'l'), Link('a', 's'), Link('a', 't')])),
  '4.17:d': Figure('The same documents feed both kinds of accounting.', 126, graphMarks(const {
    'd': Node('Documents\n(Belege)', 46, 62, look: _b, tint: Tint.orange, fill: .16), 'e': Node('External', 168, 22, look: _b, tint: Tint.blue, fill: .12, bold: true), 'i': Node('Internal', 168, 102, look: _b, tint: Tint.teal, fill: .12, bold: true),
    'x': Node('shareholders,\ntax authorities', 292, 22, look: _b), 'm': Node('management,\nmarketing', 292, 102, look: _b),
  }, const [Link('d', 'e'), Link('d', 'i'), Link('e', 'x'), Link('i', 'm')])),
  '4.18:d': tree('Three ways to be a merchant.', const Branch('Merchant', [
    Branch('Istkaufmann', [], Tint.blue, .12, 'runs a commercial\nbusiness'), Branch('Kannkaufmann', [], Tint.teal, .12, 'entry in the\nregister'), Branch('Formkaufmann', [], Tint.orange, .12, 'through its\nlegal form'),
  ]), level: 58, height: 126, size: 12, look: _b),
  '4.19:d': Figure('Two views of the same money, so both sides are equally high.', 172, stackMarks(const [
    ('Assets: use of funds', [('Fixed assets', 60, Tint.blue), ('Current assets', 40, Tint.teal)]), ('Liabilities: origin of funds', [('Equity', 45, Tint.orange), ('Debt capital', 55, Tint.soft)]),
  ], height: 144, gap: 20)),
  '4.20:d': Figure('Where the items stand in the balance sheet.', 200, stackMarks(const [
    ('Assets', [('buildings, machines', 40, Tint.blue), ('shareholdings', 20, Tint.blue), ('stocks', 20, Tint.teal), ('receivables', 20, Tint.teal), ('cash and bank', 20, Tint.teal)]),
    ('Liabilities', [('share capital', 30, Tint.orange), ('profit reserves', 24, Tint.orange), ('provisions', 26, Tint.soft), ('liabilities', 40, Tint.soft)]),
  ], height: 172, gap: 14)),
  '4.21:d': Figure('Four kinds of change. Orange grows and blue shrinks.', 246, [
    ..._balance(88, 'extension:\nboth sides rise', 56, 56, a: Tint.orange, b: Tint.orange), ..._balance(262, 'reduction:\nboth sides fall', 30, 30, a: Tint.blue, b: Tint.blue),
    for (final (x, name, assets) in const [(88.0, 'exchange of assets:\ntotal unchanged', true), (262.0, 'exchange of liabilities:\ntotal unchanged', false)]) ...[
      Stroke([(x - 36, 146), (x + 36, 146)]), Stroke([(x, 146), (x, 212)]),
      Box(assets ? x + 4 : x - 32, 166, 28, 44, tint: Tint.soft, fill: .25, radius: 2),
      Box(assets ? x - 32 : x + 4, 166, 28, 28, tint: Tint.orange, fill: .3, radius: 2), Box(assets ? x - 32 : x + 4, 194, 28, 16, tint: Tint.blue, fill: .3, radius: 2),
      Note(name, x, 214, side: Side.below, size: 11.5, gap: 2),
    ],
    const Stroke([(134, 84), (134, 36)], tint: Tint.orange, arrow: true, width: 2), const Stroke([(308, 36), (308, 84)], tint: Tint.blue, arrow: true, width: 2),
  ]),
  '4.22:d': columns('Money in and money out explain the change of the liquid funds.', [column('start', 40, '40', tint: Tint.soft), column('payments in', 90, '+50', from: 40, tint: Tint.teal), column('payments out', 60, '−30', from: 90, tint: Tint.orange), column('end', 60, '60')], steps: true, height: 170),
  '4.23:d': columns('An example of net monetary assets.', [column('liquid funds', 50, '50'), column('+ receivables', 80, '+30', from: 50, tint: Tint.teal), column('− liabilities', 60, '−20', from: 80, tint: Tint.orange), column('net', 60, '60')], steps: true, height: 170),
  '4.24:d': columns('Three cash flows together change the cash funds.', [column('operating', 70, '+70', tint: Tint.teal), column('investment', 20, '−50', from: 70, tint: Tint.orange), column('financing', 50, '+30', from: 20, tint: Tint.teal), column('change', 50, '+50')], steps: true, height: 170),
  '4.25:d': columns('Income raises equity and expenses lower it.', [column('equity, start', 60, '60', tint: Tint.soft), column('income', 110, '+50', from: 60, tint: Tint.teal), column('expenses', 80, '−30', from: 110, tint: Tint.orange), column('equity, end', 80, '80')], steps: true, height: 170),
  '4.26:d': timeline('Raw material: three moments and three different terms.', const [(.12, 'delivered', 'Expenditure\n(Ausgabe)'), (.5, 'paid', 'Outgoing payment\n(Auszahlung)'), (.86, 'used', 'Expense\n(Aufwand)')], tints: const [Tint.blue, Tint.orange, Tint.teal]),
  '4.27:d': Figure('Left: income is higher, so there is a profit. Right: expenses are higher, so there is a loss.', 156, [
    ...stackMarks(const [('Income', [('100', 100, Tint.teal)]), ('Expenses', [('profit 30', 30, Tint.blue), ('70', 70, Tint.orange)])], right: 158, gap: 10, height: 124, full: 110),
    ...stackMarks(const [('Income', [('loss 30', 30, Tint.blue), ('80', 80, Tint.teal)]), ('Expenses', [('110', 110, Tint.orange)])], left: 192, gap: 10, height: 124, full: 110),
  ]),
  '4.28:d': columns('From the operating result to the annual profit, with example numbers.', [column('operating', 80, '80'), column('financial', 65, '−15', from: 80, tint: Tint.orange), column('other', 75, '+10', from: 65, tint: Tint.teal), column('taxes', 50, '−25', from: 75, tint: Tint.orange), column('profit', 50, '50')], steps: true, height: 170),
  '4.30:d': Figure('Interest flows in for money invested outside, and out for money that others invest.', 82, graphMarks(const {
    'o': Node('Other firms', 46, 40, look: _b, tint: Tint.blue, fill: .12), 'c': Node('Company', 175, 40, look: _b, tint: Tint.orange, fill: .16, bold: true), 'l': Node('Lenders', 310, 40, look: _b, tint: Tint.blue, fill: .12),
  }, const [Link('o', 'c', label: 'interest'), Link('c', 'l', label: 'interest')])),
  '4.31:d': Figure('The balance sheet of XYZ GmbH on 1 January 2024.', 146, stackMarks(const [
    ('Assets', [('Fixed €100,000', 100, Tint.blue), ('Current €50,000', 50, Tint.teal)]), ('Liabilities', [('Equity €150,000', 150, Tint.orange)]),
  ], height: 118, gap: 14)),
  // ---- 5
  '5.6:d': tree('The parts of internal accounting.', const Branch('Internal accounting', [
    Branch('Cost accounting', [Branch('Cost\nobjects'), Branch('Profit'), Branch('Decisions,\ncontrol')], Tint.blue, .12), Branch('Statistics', [], Tint.teal, .12),
  ], Tint.orange, .16), level: 58, look: _b, size: 12, height: 166),
  '5.7:d': const Figure('Most costs are expenses too. Additional costs, such as imputed interest, are no expenses.', 122, [
    Overlap([Oval(130, 52, 112, 46), Oval(220, 52, 112, 46)], fill: .25), Oval(130, 52, 112, 46, tint: Tint.orange, fill: .08), Oval(220, 52, 112, 46, tint: Tint.blue, fill: .08),
    Note('Expenses', 58, 52, bold: true), Note('basic\ncosts', 175, 52), Note('additional\ncosts', 286, 52), Note('External accounting', 84, 104, side: Side.below, size: 12, gap: 0), Note('Cost accounting', 270, 104, side: Side.below, size: 12, gap: 0),
  ]),
  '5.8:d': Figure('Direct costs go straight to the product. Overheads take the way through the cost centres.', 124, graphMarks(const {
    't': Node('Cost types\nwhich?', 48, 66, look: _b, tint: Tint.blue, fill: .12), 'c': Node('Cost centres\nwhere?', 175, 98, look: _b, tint: Tint.orange, fill: .14), 'o': Node('Cost objects\nwhat for?', 302, 66, look: _b, tint: Tint.teal, fill: .14),
  }, const [Link('t', 'o', bend: -30, label: 'direct costs'), Link('t', 'c', side: Side.belowLeft, label: ''), Link('c', 'o')]) + const [Note('overheads', 88, 104, side: Side.left, size: 11.5, gap: 0)]),
  '5.9:d': grid('Material and staff: each has direct costs and overheads.', const [['raw materials, goods', 'auxiliary materials'], ['production wages', 'salaries, auxiliary wages']],
    columns: const ['Direct costs', 'Overheads'], rows: const ['Material', 'Staff'], names: 62, size: 11.5),
  '5.10:d': Figure('The frame belongs to one bicycle. The rent must be divided between all by a key.', 132, graphMarks(const {
    'f': Node('Frame', 60, 20, look: _b, tint: Tint.teal, fill: .14), 'r': Node('Rent', 270, 20, look: _b, tint: Tint.orange, fill: .14), 'k': Node('key', 270, 66, tint: Tint.orange, fill: .1),
    'a': Node('Bicycle A', 60, 114, look: _b, tint: Tint.blue, fill: .12), 'b': Node('Bicycle B', 270, 114, look: _b, tint: Tint.blue, fill: .12),
  }, const [Link('f', 'a', label: 'direct', side: Side.left), Link('r', 'k'), Link('k', 'a'), Link('k', 'b')])),
  '5.11:d': Figure('Costs K over activity x: four ways in which they can behave.', 250, [
    for (final (i, (name, points)) in const [('fixed', [(0.0, 5.0), (10.0, 5.0)]), ('step-fixed', [(0.0, 2.0), (3.3, 2.0), (3.3, 5.0), (6.6, 5.0), (6.6, 8.0), (10.0, 8.0)]), ('proportional', [(0.0, 0.0), (10.0, 9.0)]),
      ('degressive', [(0.0, 0.0), (1.0, 2.8), (2.0, 4.0), (3.0, 4.9), (4.0, 5.7), (5.0, 6.4), (6.0, 7.0), (7.0, 7.5), (8.0, 8.0), (9.0, 8.5), (10.0, 9.0)])].indexed) ...[
      ...plotMarks([path(points, tint: i < 2 ? Tint.blue : Tint.orange)], maxX: 10, maxY: 10, left: 24 + (i % 2) * 180, right: 144 + (i % 2) * 180, top: 24 + (i ~/ 2) * 126, bottom: 90 + (i ~/ 2) * 126, x: 'x', y: 'K'),
      Note(name, 84 + (i % 2) * 180, 94 + (i ~/ 2) * 126, side: Side.below, bold: true, size: 12, gap: 2),
    ],
  ]),
  '5.12:d': plot('Value of a machine that cost 100. Straight line: the same loss each year. Declining: 40% of the rest.', [
    path(const [(0, 100), (5, 0)]), path(const [(0, 100), (1, 60), (2, 36), (3, 21.6), (4, 13), (5, 7.8)], tint: Tint.orange), words('straight-line', 3.5, 58), words('declining', .75, 38),
    for (final year in const [1, 2, 3, 4, 5]) (at) => [Note('$year', at(year.toDouble(), 0).$1, at(0, 0).$2, side: Side.below, size: 12)],
  ], maxX: 5, maxY: 100, y: 'Value', x: '', height: 180),
  '5.14:d': Figure('Internal services first go to the final cost centres, and from there to the products.', 118, graphMarks(const {
    'e': Node('Energy', 40, 58, look: _b, tint: Tint.soft, fill: .1), 'p': Node('Production', 172, 22, look: _b, tint: Tint.blue, fill: .12), 'a': Node('Administration', 172, 94, look: _b, tint: Tint.blue, fill: .12), 'o': Node('Product', 312, 58, look: _b, tint: Tint.teal, fill: .14),
  }, const [Link('e', 'p'), Link('e', 'a'), Link('p', 'o'), Link('a', 'o')]) + const [Note('preliminary', 40, 78, side: Side.below, size: 11.5), Note('final', 172, 58, size: 11.5)]),
  '5.15:d': Figure('Rent of €1,000, divided by the area of each cost centre.', 124, graphMarks(const {
    'r': Node('Rent €1,000', 175, 20, look: _b, tint: Tint.orange, fill: .16), 'm': Node('Materials\n€200', 50, 84, look: _b, tint: Tint.blue, fill: .12), 'p': Node('Production\n€600', 175, 84, look: _b, tint: Tint.blue, fill: .12), 's': Node('Sales\n€200', 300, 84, look: _b, tint: Tint.blue, fill: .12),
  }, const [Link('r', 'm'), Link('r', 'p'), Link('r', 's')]) + const [Note('20 m²', 50, 104, side: Side.below, size: 11.5), Note('60 m²', 175, 104, side: Side.below, size: 11.5), Note('20 m²', 300, 104, side: Side.below, size: 11.5)]),
  '5.16:d': tree('The products decide which method fits.', const Branch('How many products?', [
    Branch('one', [], Tint.blue, .12, 'division\ncosting'), Branch('related', [], Tint.teal, .12, 'equivalence\nnumbers'), Branch('different', [], Tint.orange, .12, 'overhead\ncosting'),
  ]), level: 58, height: 126, loose: 2.6, look: _b),
  '5.17:d': const Figure('Total costs of €100 for ten equal units: each one carries €10.', 88, [
    Box(1, 4, 348, 30, tint: Tint.orange, fill: .18), Note('K = €100', 175, 19, bold: true),
    Box(1, 50, 31, 26, tint: Tint.blue, fill: .16), Box(36.2, 50, 31, 26, tint: Tint.blue, fill: .16), Box(71.4, 50, 31, 26, tint: Tint.blue, fill: .16), Box(106.6, 50, 31, 26, tint: Tint.blue, fill: .16), Box(141.8, 50, 31, 26, tint: Tint.blue, fill: .16),
    Box(177, 50, 31, 26, tint: Tint.blue, fill: .16), Box(212.2, 50, 31, 26, tint: Tint.blue, fill: .16), Box(247.4, 50, 31, 26, tint: Tint.blue, fill: .16), Box(282.6, 50, 31, 26, tint: Tint.blue, fill: .16), Box(317.8, 50, 31, 26, tint: Tint.blue, fill: .16),
    Note('€10', 16.5, 63, size: 11.5), Note('€10', 51.7, 63, size: 11.5), Note('€10', 86.9, 63, size: 11.5), Note('€10', 122.1, 63, size: 11.5), Note('€10', 157.3, 63, size: 11.5),
    Note('€10', 192.5, 63, size: 11.5), Note('€10', 227.7, 63, size: 11.5), Note('€10', 262.9, 63, size: 11.5), Note('€10', 298.1, 63, size: 11.5), Note('€10', 333.3, 63, size: 11.5),
  ]),
  '5.18:d': bars('The equivalence number says how many times the cost of the basic product a product carries.', const [('small, Az = 1', 30, '€30'), ('medium, Az = 1.5', 45, '€45'), ('large, Az = 2', 60, '€60')], names: 110, tints: const [Tint.blue, Tint.teal, Tint.orange]),
  '5.19:d': Figure('How the full cost is put together from direct costs and overheads.', 196, stackMarks(const [
    ('Parts', [('FEK', 40, Tint.blue), ('FGK', 30, Tint.orange), ('MEK', 45, Tint.blue), ('MGK', 20, Tint.orange)]),
    ('Manufacturing costs', [('HK', 135, Tint.teal)]),
    ('Full cost', [('VtGK', 20, Tint.orange), ('VwGK', 20, Tint.orange), ('HK', 95, Tint.teal)]),
  ], height: 168, gap: 16)),
  '5.20:d': columns('From the full cost to the gross price, with 20% profit, 4% cash discount, 20% rebate and 19% VAT.', [column('full\ncost', 80, '80'), column('cash', 96, '96', tint: Tint.teal), column('target', 100, '100', tint: Tint.teal), column('net', 125, '125', tint: Tint.teal), column('gross', 148.75, '148.75', tint: Tint.orange)], height: 190, under: 42),
  '5.21:d': bars('Costs of one bicycle in euros: materials are blue, production is orange.', const [('Frame', 80, '80'), ('Tyres', 15, '15'), ('Paint', 5, '5'), ('Wages', 30, '30'), ('Machines', 10, '10')], names: 70, row: 28, tints: const [Tint.blue, Tint.blue, Tint.blue, Tint.orange, Tint.orange]),
  '5.22:d': bars('Overheads are blue and imputed costs are orange, in euros per bicycle.', const [('Rent', 5, '5.00'), ('Administration', 3, '3.00'), ('Certification', 2, '2.00'), ('Depreciation', 1, '1.00'), ('Interest', .5, '0.50')], row: 28, tints: const [Tint.blue, Tint.blue, Tint.blue, Tint.orange, Tint.orange]),
  '5.23:d': columns('The costs of one bicycle add up to €151.50.', [column('materials', 100, '100'), column('production', 140, '+40', from: 100, tint: Tint.teal), column('overheads', 150, '+10', from: 140, tint: Tint.orange), column('imputed', 151.5, '+1.50', from: 150, tint: Tint.orange), column('total', 151.5, '151.50')], steps: true, height: 190),
  '5.26:d': chain('Costs follow the processes. The cost driver says what causes them.', const [('Order', 'number of\norders'), ('Produce', 'hours at\nthe machine'), ('Serve', 'number of\ncalls')], tints: const [Tint.blue, Tint.blue, Tint.blue]),
  '5.28:d': tree('The methods for profit calculations.', const Branch('Profit calculation', [
    Branch('Full cost', [], Tint.blue, .12, 'total cost method,\ncost of sales method'), Branch('Partial cost', [], Tint.teal, .12, 'contribution\naccounting'),
  ]), level: 58, height: 126, look: _b),
  '5.29:d': Figure('First the variable costs are subtracted. The rest covers the fixed costs and gives the profit.', 170, stackMarks(const [
    ('Sales revenue', [('100', 100, Tint.blue)]), ('Step 1', [('contribution\nmargin', 40, Tint.teal), ('variable costs', 60, Tint.soft)]), ('Step 2', [('profit', 15, Tint.orange), ('fixed costs', 25, Tint.soft), ('variable costs', 60, Tint.soft)]),
  ], height: 142, gap: 14)),
  '5.30:d': bars('The variable costs of €90,000 in thousands of euros.', const [('Material', 40, '40'), ('Wages', 25, '25'), ('Sales costs', 15, '15'), ('Others', 10, '10')], names: 78, row: 28),
  '5.31:d': bars('The fixed costs of €40,000 in thousands of euros.', const [('Salaries', 20, '20'), ('Rent', 10, '10'), ('Depreciation', 5, '5'), ('Others', 5, '5')], names: 88, row: 28, tints: const [Tint.orange, Tint.orange, Tint.orange, Tint.orange]),
  '5.32:d': columns('From sales to the result, in thousands of euros.', [column('sales', 150, '150'), column('variable', 60, '−90', from: 150, tint: Tint.orange), column('DB I', 60, '60', tint: Tint.teal), column('fixed', 20, '−40', from: 60, tint: Tint.orange), column('result', 20, '20')], steps: true, height: 190),
  '5.35:d': grid('One machine is the bottleneck. B earns less per piece, but more per hour, so B comes first.', const [['€8', '2 hours', '€4'], ['€5', '1 hour', '€5']], columns: const ['per piece', 'time needed', 'per hour'], rows: const ['Product A', 'Product B'], names: 74, marked: const {(1, 2)}),
  '5.36:d': const Figure('The two lower price limits of a product, with example numbers.', 96, [
    Box(1, 36, 116, 24, tint: Tint.orange, fill: .22, radius: 2), Box(117, 36, 116, 24, tint: Tint.blue, fill: .16, radius: 2), Box(233, 36, 116, 24, tint: Tint.teal, fill: .22, radius: 2),
    Note('never', 59, 48, size: 12), Note('for a short time', 175, 48, size: 12), Note('always', 291, 48, size: 12),
    Stroke([(117, 28), (117, 68)]), Stroke([(233, 28), (233, 68)]), Note('€60', 117, 28, side: Side.above, bold: true, gap: 3), Note('€100', 233, 28, side: Side.above, bold: true, gap: 3),
    Note('variable costs', 117, 68, side: Side.below, size: 11.5, gap: 4), Note('full cost', 233, 68, side: Side.below, size: 11.5, gap: 4),
  ]),
  '5.37:d': plot('Before the break-even point the costs are higher than the revenue. After it there is a profit.', [
    area(const [(0, 3), (5, 5), (0, 0)], tint: Tint.orange), area(const [(5, 5), (9, 9), (9, 6.6)], tint: Tint.teal), path(const [(0, 0), (9, 9)]), path(const [(0, 3), (9, 6.6)], tint: Tint.orange),
    dot(5, 5), guide(5, 5, onX: r'$x_{Be}$'), (at) => [Note(r'$K_f$', at(0, 3).$1, at(0, 3).$2, side: Side.left)], words('loss', 1.3, 2.4), words('profit', 7.9, 7.0), words('revenue', 6.9, 8.6), words('costs', 7.6, 4.9),
  ], maxX: 9, maxY: 9, x: 'x', y: '€'),
  '5.38:d': bars('An example: making costs €8 of variable costs, buying costs €10. So the company makes the part.', const [('Make', 8, '€8'), ('Buy', 10, '€10')], names: 50, tints: const [Tint.teal, Tint.soft]),
  '5.39:d': plot('Plan: €120,000 for 8,000 units. At 6,000 units there are two variances.', [
    path(const [(0, 50), (8, 120)]), path(const [(0, 0), (8, 120)], tint: Tint.orange), dot(8, 120, label: 'plan', side: Side.right), dot(6, 110, label: 'actual 110', side: Side.left), dot(6, 102.5), dot(6, 90, tint: Tint.orange),
    path(const [(6, 110), (6, 90)], tint: Tint.teal, width: 3), words('target costs', 1.9, 82), words('charged costs', 2.5, 12, side: Side.right), guide(6, 90, onX: '6,000'),
    (at) => [Note('ΔV = 7.5 (110 − 102.5)', at(6, 0).$1 + 8, at(0, 66).$2, side: Side.right, size: 11.5, gap: 4), Note('ΔB = 12.5 (102.5 − 90)', at(6, 0).$1 + 8, at(0, 52).$2, side: Side.right, size: 11.5, gap: 4)],
  ], maxX: 11, maxY: 125, x: 'x', y: 'Costs in €1,000', height: 230),
  // ---- 6
  '6.4:d': const Figure('How long the capital stays in the company.', 84, [
    Stroke([(6, 48), (344, 48)], tint: Tint.soft, arrow: true), Box(6, 20, 60, 24, tint: Tint.orange, fill: .2, radius: 2), Box(66, 20, 150, 24, tint: Tint.blue, fill: .16, radius: 2), Box(216, 20, 118, 24, tint: Tint.teal, fill: .2, radius: 2),
    Note('short', 36, 32, size: 12), Note('medium', 141, 32, size: 12), Note('long', 275, 32, size: 12), Note('1 year', 66, 52, side: Side.below, size: 12, gap: 3), Note('5 years', 216, 52, side: Side.below, size: 12, gap: 3),
  ]),
  '6.5:d': Figure('Owners get a share of the profit. Lenders get interest and their money back.', 122, graphMarks(const {
    'o': Node('Owner', 40, 24, look: _b, tint: Tint.orange, fill: .16), 'l': Node('Lender', 310, 24, look: _b, tint: Tint.blue, fill: .12), 'c': Node('Company', 175, 100, look: _b, tint: Tint.teal, fill: .14, bold: true),
  }, const [Link('o', 'c', bend: 7), Link('c', 'o', bend: 7, dashed: true), Link('l', 'c', bend: 7), Link('c', 'l', bend: 7, dashed: true)]) + const [Note('profit', 122, 46, side: Side.right, size: 12), Note('equity', 84, 76, side: Side.left, size: 12), Note('loan', 266, 78, side: Side.right, size: 12), Note('interest', 228, 46, side: Side.left, size: 12)]),
  '6.6:d': grid('Two questions give the four forms: where the money comes from, and who gives it.', const [['kept profits', 'owners pay in'], ['provisions', 'bank loan']], columns: const ['from inside', 'from outside'], rows: const ['Equity', 'Debt'], names: 58, marked: const {(0, 0), (0, 1)}),
  '6.7:d': cycle('The four phases of financing.', const ['Planning', 'Decision', 'Implementation', 'Control'], rx: 110, height: 160, middle: 'able to pay'),
  '6.8:d': chain('From private to public equity.', const [('Start-up', 'venture\ncapital'), ('IPO', 'first shares\nare sold'), ('Listed AG', 'new shares on\nthe exchange')], tints: const [Tint.blue, Tint.orange, Tint.teal]),
  '6.9:d': Figure('A profit of €100: what is not paid out becomes a reserve and raises equity.', 142, stackMarks(const [
    ('Profit', [('€100', 100, Tint.blue)]), ('Used for', [('paid out €40', 40, Tint.soft), ('kept €60', 60, Tint.teal)]),
  ], height: 114, right: 224, gap: 34) + const [Stroke([(98, 80), (122, 80)], arrow: true), Stroke([(228, 102), (252, 102)], arrow: true), Note('reserves', 256, 102, side: Side.right, bold: true, gap: 2)]),
  '6.10:d': Figure('Before the bank lends money, it checks the borrower and asks for security.', 96, graphMarks(const {
    'b': Node('Bank', 40, 48, look: _b, tint: Tint.blue, fill: .12, bold: true), 'c': Node('Company', 304, 48, look: _b, tint: Tint.orange, fill: .16, bold: true),
  }, const [Link('c', 'b', bend: 14, label: 'rating and security', side: Side.above), Link('b', 'c', bend: 14, label: 'loan', side: Side.above)])
    .map((mark) => mark is Note && mark.text == 'loan' ? const Note('loan', 172, 66, side: Side.below, size: 11.5) : mark is Note && mark.text.startsWith('rating') ? const Note('rating and security', 172, 30, side: Side.above, size: 11.5) : mark).toList()),
  '6.11:d': Figure('Both are credits, but in the other direction in time.', 112, [
    for (final (y, name, first, second) in const [(26.0, 'Customer\ncredit', 'customer pays', 'goods arrive'), (84.0, 'Supplier\ncredit', 'goods arrive', 'company pays')]) ...[
      Note(name, 70, y, side: Side.left, size: 12, bold: true), Stroke([(84, y), (340, y)], tint: Tint.soft, arrow: true),
      Oval(130, y, 5, 5, tint: Tint.blue, fill: 1), Oval(280, y, 5, 5, tint: Tint.orange, fill: 1), Note(first, 130, y, side: Side.below, size: 11.5, gap: 9), Note(second, 280, y, side: Side.below, size: 11.5, gap: 9),
    ],
  ]),
  '6.13:d': const Figure('Until the pension is due, the company can work with the money.', 90, [
    Stroke([(6, 42), (344, 42)], tint: Tint.soft, arrow: true), Box(44, 26, 250, 32, tint: Tint.teal, fill: .18, line: false, radius: 2), Note('money is free to use', 169, 24, side: Side.above, size: 12, gap: 3),
    Oval(44, 42, 5, 5, tint: Tint.blue, fill: 1), Oval(294, 42, 5, 5, tint: Tint.orange, fill: 1), Note('today:\nset aside', 44, 60, side: Side.below, size: 11.5, gap: 1), Note('later:\npaid out', 294, 60, side: Side.below, size: 11.5, gap: 1),
  ]),
  '6.14:d': Figure('Factoring: the company sells its claim and has its money at once.', 118, graphMarks(const {
    'c': Node('Company', 50, 24, look: _b, tint: Tint.orange, fill: .16), 'k': Node('Customer', 298, 24, look: _b, tint: Tint.blue, fill: .12), 'f': Node('Factor', 174, 98, look: _b, tint: Tint.teal, fill: .14),
  }, const [Link('c', 'k', label: '1  goods'), Link('f', 'c'), Link('k', 'f')]) + const [Note('2  money now', 100, 80, side: Side.left, size: 12), Note('3  pays later', 248, 80, side: Side.right, size: 12)]),
  '6.15:d': Figure('Across: long-term assets need long-term capital. Down: equity against debt.', 184, stackMarks(const [
    ('Assets', [('Fixed assets', 60, Tint.blue), ('Current assets', 50, Tint.teal)]), ('Liabilities', [('Equity', 50, Tint.orange), ('Debt capital', 60, Tint.soft)]),
  ], height: 156, gap: 110, right: 330) + const [
    Stroke([(114, 58), (216, 58)], arrow: true), Stroke([(216, 62), (114, 62)], arrow: true), Note('golden rule', 165, 54, side: Side.above, size: 11.5, gap: 2),
    Stroke([(114, 142), (216, 142)], arrow: true), Stroke([(216, 146), (114, 146)], arrow: true), Note('liquidity', 165, 138, side: Side.above, size: 11.5, gap: 2),
    Stroke([(340, 58), (340, 130)], arrow: true), Stroke([(344, 130), (344, 58)], arrow: true),
  ]),
  '6.16:d': bars('An example in thousands of euros. From grade to grade more assets are counted.', const [('Liquid funds', 30, '30'), ('+ receivables', 80, '80'), ('All current assets', 150, '150')], names: 108, line: (100, 'short-term debt 100'), tints: const [Tint.orange, Tint.blue, Tint.teal]),
  '6.18:d': tree('Investments by their object, each with an example.', const Branch('Investment', [
    Branch('Real', [], Tint.blue, .12, 'machine'), Branch('Financial', [], Tint.teal, .12, 'shares'), Branch('Intangible', [], Tint.orange, .12, 'patent'),
  ]), level: 58, height: 112, loose: 2.4, look: _b),
  '6.20:d': chain('The four phases of an investment.', const [('Plan', 'collect\ndata'), ('Decide', 'compare and\nchoose'), ('Implement', 'carry\nout'), ('Control', 'check the\nresult')], size: 12, tints: const [Tint.blue, Tint.orange, Tint.blue, Tint.teal]),
  '6.21:d': grid('Machine A is cheaper, but machine B gives more profit. The two methods can disagree.', const [['€700', '€900'], ['€300', '€500']], columns: const ['Machine A', 'Machine B'], rows: const ['Costs', 'Profit'], names: 60, marked: const {(0, 0), (1, 1)}),
  '6.22:d': columns('Investment of €100 and a return of €40 each year. The bar crosses zero after two and a half years.', [column('start', -100, '−100', tint: Tint.orange), column('1', -60, '−60', tint: Tint.orange), column('2', -20, '−20', tint: Tint.orange), column('3', 20, '+20', tint: Tint.teal), column('4', 60, '+60', tint: Tint.teal)], height: 190),
  '6.23:d': const Figure('Interest leads forward in time. Discounting goes the same way back, here with 10%.', 116, [
    Box(1, 40, 90, 34, tint: Tint.teal, fill: .16), Box(130, 40, 90, 34, tint: Tint.blue, fill: .12), Box(259, 40, 90, 34, tint: Tint.blue, fill: .12), Note('€100', 46, 57, bold: true), Note('€110', 175, 57, bold: true), Note('€121', 304, 57, bold: true),
    Stroke([(60, 34), (85, 20), (135, 20), (160, 34)], arrow: true, tint: Tint.soft), Stroke([(190, 34), (215, 20), (265, 20), (290, 34)], arrow: true, tint: Tint.soft), Note('× 1.1', 110, 18, side: Side.above, size: 12, gap: 2), Note('× 1.1', 240, 18, side: Side.above, size: 12, gap: 2),
    Stroke([(160, 80), (135, 94), (85, 94), (60, 80)], arrow: true, tint: Tint.orange), Stroke([(290, 80), (265, 94), (215, 94), (190, 80)], arrow: true, tint: Tint.orange), Note('÷ 1.1', 110, 96, side: Side.below, size: 12, gap: 2), Note('÷ 1.1', 240, 96, side: Side.below, size: 12, gap: 2),
  ]),
  '6.24:d': columns('The discounted returns in thousands of euros pile up. What lies above the investment is the net present value.', [
    column('1\n273', 272.7, ''), column('2\n248', 520.7, '', from: 272.7), column('3\n225', 746.1, '', from: 520.7), column('4\n205', 951, '', from: 746.1), column('5\n310', 1261.4, '', from: 951, tint: Tint.teal)], steps: true, line: (1000, 'investment 1,000'), lineSide: Side.aboveRight, height: 210, under: 42),
  '6.26:d': columns('The discounted cash flows in thousands of euros. The last bar ends 6.65 above the machine price.', [
    column('1', 13.89, '13.89'), column('2', 28.03, '14.14', from: 13.89), column('3', 42.32, '14.29', from: 28.03), column('4', 56.65, '14.33', from: 42.32, tint: Tint.teal)], steps: true, line: (50, 'machine 50'), lineSide: Side.aboveRight, height: 200),
  // ---- 7
  '7.6:d': chain('Evaluation comes only after the ideas have been collected.', const [('Collect', 'flip chart,\nno criticism'), ('Order', 'groups of\nideas'), ('Evaluate', 'choose the\nbest ones')], tints: const [Tint.blue, Tint.blue, Tint.orange]),
  '7.7:d': plot('After ten minutes few ideas come. Do not stop: the original ones follow.', [
    curve((x) => 7 * math.exp(-math.pow((x - 5) / 2.4, 2)) + 5 * math.exp(-math.pow((x - 15) / 2.2, 2)) + .8, 0, 18), words('many ideas', 5, 9.3), words('original ideas', 15, 7.2), guide(5, 7.8, onX: '5'), guide(10, .95, onX: '10'), guide(15, 5.8, onX: '15'),
  ], maxX: 18, maxY: 10, x: '', y: 'Ideas', height: 190),
  '7.8:d': Figure('Six hats look at the same problem from six sides.', 172, graphMarks(const {
    'p': Node('Problem', 175, 84, look: _b, tint: Tint.orange, fill: .18, bold: true), 'w': Node('white\nfacts', 50, 24, look: _b, tint: Tint.blue, fill: .1), 'b': Node('black\nrisks', 175, 22, look: _b, tint: Tint.blue, fill: .1), 'r': Node('red\nfeelings', 300, 24, look: _b, tint: Tint.blue, fill: .1),
    'y': Node('yellow\nchances', 50, 146, look: _b, tint: Tint.blue, fill: .1), 'g': Node('green\nnew ideas', 175, 148, look: _b, tint: Tint.blue, fill: .1), 'u': Node('blue\noverview', 300, 146, look: _b, tint: Tint.blue, fill: .1),
  }, const [Link('w', 'p'), Link('b', 'p'), Link('r', 'p'), Link('y', 'p'), Link('g', 'p'), Link('u', 'p')])),
  '7.11:d': tree('Two drives and three car bodies give 2 × 3 = 6 solutions.', const Branch('Car', [
    Branch('petrol', [Branch('van'), Branch('estate'), Branch('sports')], Tint.blue, .12), Branch('electric', [Branch('van'), Branch('estate'), Branch('sports')], Tint.teal, .12),
  ]), look: _b, size: 11.5, level: 52),
  '7.14:d': Figure('Each line through the box is one possible coffee machine.', 176, [
    for (final (r, row) in const [('boil', 'coil', 'plate', 'induction'), ('filter', 'paper', 'porcelain', 'centrifuge'), ('warm', 'insulation', 'heating', 'cover'), ('serve', 'tap', 'pump', 'pour')].indexed) ...[
      Note(row.$1, 58, 22 + r * 44, side: Side.left, size: 12, bold: true),
      for (final (c, text) in [row.$2, row.$3, row.$4].indexed) ...[Box(66 + c * 96, 4 + r * 44, 91, 32, tint: Tint.soft, fill: .06), Note(text, 74 + c * 96, 20 + r * 44, side: Side.right, size: 11, gap: 0)],
    ],
    for (final (tint, way, shift) in const [(Tint.orange, [0, 0, 1, 2], -4.0), (Tint.teal, [2, 1, 2, 0], 4.0)]) ...[
      Stroke([for (final (r, c) in way.indexed) (146.0 + c * 96 + shift, 20.0 + r * 44)], tint: tint, width: 2.2), for (final (r, c) in way.indexed) Oval(146.0 + c * 96 + shift, 20.0 + r * 44, 3.5, 3.5, tint: tint, fill: 1),
    ],
  ]),
  '7.15:d': Figure('First away from nature to the principle, then down to the technical solution.', 126, graphMarks(const {
    'n': Node('Biology', 50, 96, look: _b, tint: Tint.teal, fill: .16), 'p': Node('Principle', 175, 22, look: _b, tint: Tint.orange, fill: .16), 't': Node('Technology', 296, 96, look: _b, tint: Tint.blue, fill: .14),
  }, const [Link('n', 'p'), Link('p', 't')]) + const [Note('abstract', 92, 48, side: Side.left, size: 12), Note('make concrete', 252, 48, side: Side.right, size: 12)]),
  '7.17:d': Figure('Six steps. From every step the way can lead back.', 118, [
    for (final (i, name) in const ['under-\nstand', 'observe', 'define', 'ideas', 'proto-\ntype', 'test'].indexed) ...[
      Box(i * 59.6 + 1, 40, 50, 38, tint: i < 3 ? Tint.blue : Tint.teal, fill: .14), Note(name, i * 59.6 + 26, 59, size: 11),
      if (i < 5) Stroke([(i * 59.6 + 51, 59), (i * 59.6 + 60, 59)]),
    ],
    Stroke([for (var i = 0; i <= 30; i++) (324 - i * 119.2 / 30, 36 - 26 * math.sin(i * math.pi / 30))], tint: Tint.orange, dashed: true, arrow: true),
    Stroke([for (var i = 0; i <= 30; i++) (264.4 - i * 178.8 / 30, 82 + 28 * math.sin(i * math.pi / 30))], tint: Tint.orange, dashed: true, arrow: true),
  ]),
  '7.21:d': canvas('The nine fields of the Business Model Canvas.', const {}),
  '7.22:d': canvas('The customer side of the canvas.', const {'CS', 'VP', 'CH', 'CR'}),
  '7.23:d': canvas('Revenue, key resources and key activities.', const {'R', 'KR', 'KA'}),
  '7.24:d': canvas('Key partners and the cost structure.', const {'KP', 'C'}),
  '7.25:d': canvas('Customer segments: for whom?', const {'CS'}),
  '7.26:d': canvas('The value proposition stands in the middle and connects both sides.', const {'VP'}),
  '7.27:d': chain('The five phases of a channel.', const [('1', 'attention'), ('2', 'evaluation'), ('3', 'purchase'), ('4', 'delivery'), ('5', 'after the\npurchase')], tints: const [Tint.blue, Tint.blue, Tint.orange, Tint.blue, Tint.teal]),
  '7.28:d': canvas('Customer relationships: how do we stay in contact?', const {'CR'}),
  '7.29:d': Figure('One-off payments and recurring payments over a year.', 122, _small([
    ('one sale', (at) => [Stroke([at(1.5, 0), at(1.5, 9)], tint: Tint.orange, width: 7)]), ('membership', (at) => [for (var i = 0; i < 6; i++) Stroke([at(1 + i * 1.6, 0), at(1 + i * 1.6, 3)], tint: Tint.teal, width: 7)]),
  ], height: 62)),
  '7.30:d': canvas('Key resources: what do we need?', const {'KR'}),
  '7.31:d': canvas('Key activities: what must we do well?', const {'KA'}),
  '7.32:d': canvas('Key partners: who helps us?', const {'KP'}),
  '7.33:d': plot('Advantage of quantity: the more is made, the smaller is the share of the fixed costs in each unit.', [curve((x) => 1.5 + 7 / x, 1, 10, tint: Tint.orange), words('costs per unit', 5.4, 4.6)], maxX: 10, maxY: 9, x: 'Quantity', y: '€', height: 160),
  '7.35:d': _around('Market forces: customers and what they pay for.', 'Market'),
  '7.36:d': _around('Industry forces: competitors, new entrants and substitutes.', 'Industry'),
  '7.37:d': _around('Trends in technology, law, society and among customers.', 'Trends'),
  '7.38:d': _around('Macroeconomic forces: growth, capital markets, prices and infrastructure.', 'Macroeconomy'),
  '7.39:d': grid('Strengths and weaknesses lie inside the company, opportunities and risks outside.', const [['Strengths', 'Weaknesses'], ['Opportunities', 'Risks']], columns: const ['helps', 'hurts'], rows: const ['inside', 'outside'], names: 62, marked: const {(0, 0), (1, 0)}),
  // ---- 8
  '8.3:d': Figure('Both kinds of management share research and development.', 164, [
    ..._spans(const [('Technology\nmanagement', 0, .52, '', Tint.blue), ('Innovation\nmanagement', .27, 1, '', Tint.orange)], left: 84, top: 78, row: 42),
    for (final (i, name) in const ['buy\nknowledge', 'R&D', 'intro-\nduction', 'market\nlaunch'].indexed) ...[Note(name, 84 + (i + .5) * 66.5, 36, size: 11.5, bold: i == 1), if (i > 0) Stroke([(84 + i * 66.5, 14), (84 + i * 66.5, 160)], tint: Tint.soft, width: 1, dashed: true)],
  ]),
  '8.5:d': Figure('Two companies that survived by changing their business field.', 134, [
    const Note('Nokia', 0, 8, side: Side.right, bold: true, gap: 0), ...chainMarks(const [('rubber boots', ''), ('mobile phones', ''), ('networks', '')], top: 20, boxHeight: 30, size: 11.5),
    const Note('Mannesmann', 0, 76, side: Side.right, bold: true, gap: 0), ...chainMarks(const [('steel', ''), ('telecom (D2)', ''), ('Vodafone', '')], top: 88, boxHeight: 30, size: 11.5, tints: const [Tint.teal, Tint.teal, Tint.teal]),
  ]),
  '8.6:d': Figure('TUI and 3M also earn their money with something new today.', 134, [
    const Note('TUI', 0, 8, side: Side.right, bold: true, gap: 0), ...chainMarks(const [('mining and metal', ''), ('tourism', '')], top: 20, boxHeight: 30, size: 11.5),
    const Note('3M', 0, 76, side: Side.right, bold: true, gap: 0), ...chainMarks(const [('mining', ''), ('sandpaper', ''), ('over 50 fields', '')], top: 88, boxHeight: 30, size: 11.5, tints: const [Tint.teal, Tint.teal, Tint.teal]),
  ]),
  '8.7:d': tree('Piëch in one picture: standing still is the bigger danger.', const Branch('Company', [
    Branch('innovates', [Branch('takes a risk', [], Tint.teal, .14)], Tint.blue, .12), Branch('does not', [Branch('goes under', [], Tint.orange, .18)], Tint.soft, .1),
  ]), arrows: true, loose: 2.2, level: 52, look: _b),
  '8.8:d': plot('The number of vehicle types rises slowly at first and then steeply.', [curve((x) => .5 + 8 * math.pow(x / 10, 3), 0, 10, tint: Tint.orange)], maxX: 10, maxY: 9, x: 'Time', y: 'Vehicle types', height: 160),
  '8.9:d': bwl2Figures['2.3:s12']!,
  '8.10:d': columns('Average age of the ten largest companies in years. In the US young companies took over.', [column('US 2003', 108, '108', tint: Tint.soft), column('US 2025', 45, '45', tint: Tint.teal), column('DE 2003', 94, '94', tint: Tint.soft), column('DE 2025', 119, '119', tint: Tint.orange)], height: 170),
  '8.12:d': chain('Why countries support innovation.', const [('Innovation', ''), ('Productivity', ''), ('Growth', '')], tints: const [Tint.orange, Tint.blue, Tint.teal]),
  '8.14:d': Figure('From knowing to doing. New questions go back.', 118, [
    ...chainMarks(const [('Theory', 'why?'), ('Technology', 'what helps?'), ('Technique', 'done!')], top: 30, tints: const [Tint.blue, Tint.orange, Tint.teal]),
    const Stroke([(280, 26), (260, 12), (210, 12), (190, 26)], tint: Tint.soft, dashed: true, arrow: true), const Stroke([(156, 26), (136, 12), (90, 12), (70, 26)], tint: Tint.soft, dashed: true, arrow: true),
  ]),
  '8.15:d': Figure('The two examples of the slide in short.', 134, [
    const Note('Glass fusing', 0, 8, side: Side.right, bold: true, gap: 0), ...chainMarks(const [('heat melts', ''), ('special kiln', ''), ('washbasin', '')], top: 20, boxHeight: 30, size: 11.5),
    const Note('Diesel', 0, 76, side: Side.right, bold: true, gap: 0), ...chainMarks(const [('pressure ignites', ''), ('pump-nozzle', ''), ('car engine', '')], top: 88, boxHeight: 30, size: 11.5, tints: const [Tint.teal, Tint.teal, Tint.teal]),
  ]),
  '8.16:d': timeline('Three steps in time.', const [(.12, 'Invention', 'new knowledge'), (.5, 'Innovation', 'on the market'), (.86, 'Imitation', 'others copy')], height: 72, tints: const [Tint.blue, Tint.orange, Tint.teal]),
  '8.18:d': plot('The level of activity over time: after the euphoria comes a low point.', [
    path(const [(0, 0), (1, 2), (2, 6), (2.6, 7.6), (3.2, 7.4), (4, 4.6), (4.8, 2.6), (5.6, 2.4), (6.6, 3.4), (7.6, 5.6), (8.6, 7.8), (9.6, 8.8)], tint: Tint.orange),
    words('euphoria', 2.8, 8.9, size: 11.5), words('disillusion', 5.2, 1.2, size: 11.5), words('rise', 7.1, 6.8, size: 11.5), words('diffusion', 8.4, 9.9, size: 11.5), words('discovery', 1.5, .8, size: 11.5),
  ], maxX: 10, maxY: 10, x: 'Time', y: 'Activity', height: 186),
  '8.19:d': plot('The hype cycle: expectations are first too high and then too low.', [
    path(const [(0, .4), (.8, 2), (1.6, 6), (2.2, 8), (2.7, 8), (3.4, 5.6), (4.2, 2.4), (4.9, 1.6), (5.8, 2.2), (7, 3.8), (8, 4.6), (9, 5), (10, 5.1)]), words('peak', 2.45, 9.1), words('trough', 4.9, .7), words('slope', 6.3, 4.4), words('plateau', 9, 6.1), words('trigger', 2.1, 1.2),
  ], maxX: 10, maxY: 10, x: 'Time', y: 'Expectations', height: 186),
  '8.20:d': plot('Two S-curves. The new technology starts lower, but later it rises above the old one.', [
    curve((x) => 5.4 / (1 + math.exp(-1.7 * (x - 2.8))), 0, 7.4), curve((x) => 1.6 + 7.2 / (1 + math.exp(-1.6 * (x - 7))), 4.6, 10, tint: Tint.orange), words('old', 2, 3.8), words('new', 6.4, 7.2), words('promising?', 6.4, 1),
  ], maxX: 10, maxY: 10, x: 'R&D spending', y: 'Performance', height: 190),
  '8.21:d': ladder('The five phases of the innovation process.', const [('1  Trigger', 'something must change'), ('2  Ideas', 'collect many of them'), ('3  Selection', 'evaluate and choose'), ('4  Implementation', 'develop and build'), ('5  Market', 'introduce the product')], step: 46, tints: const [Tint.blue, Tint.blue, Tint.orange, Tint.blue, Tint.teal]),
  '8.22:d': Figure('Of 3,000 rough ideas, one becomes a success.', 190, [
    for (final (i, (number, name, half)) in const [('3,000', 'rough ideas', 100.0), ('300', 'minimal activity', 80.0), ('125', 'small projects', 62.0), ('9', 'with potential', 46.0), ('4', 'important projects', 34.0), ('1.7', 'reach the market', 25.0), ('1', 'success', 18.0)].indexed) ...[
      Area([(110 - half, i * 27 + 1), (110 + half, i * 27 + 1), (110 + (const [80.0, 62.0, 46.0, 34.0, 25.0, 18.0, 14.0])[i], i * 27 + 25), (110 - (const [80.0, 62.0, 46.0, 34.0, 25.0, 18.0, 14.0])[i], i * 27 + 25)], tint: i == 6 ? Tint.teal : Tint.blue, fill: .28),
      Note(number, 110, i * 27 + 13, bold: true, size: 12), Note(name, 216, i * 27 + 13, side: Side.right, size: 12),
    ],
  ]),
  '8.25:d': const Figure('The group talks about what everybody knows. What only one person knows stays unsaid.', 122, [
    Overlap([Oval(130, 60, 100, 52), Oval(220, 60, 100, 52)], fill: .35, tint: Tint.teal), Oval(130, 60, 100, 52), Oval(220, 60, 100, 52), Note('only Ada\nknows', 74, 60), Note('both know:\nis discussed', 175, 60, size: 11.5, bold: true), Note('only Ben\nknows', 278, 60),
  ]),
  '8.27:d': Figure('Three effects of resistance on a project that should end at the dashed line.', 126, [
    for (final (i, (name, end, tint)) in const [('planned', 230.0, Tint.teal), ('prevented', 140.0, Tint.orange), ('delayed', 320.0, Tint.orange), ('deformed', 230.0, Tint.orange)].indexed) ...[
      Note(name, 72, 16 + i * 31, side: Side.left, size: 12), Stroke(i == 3 ? const [(80, 109), (120, 109), (150, 97), (190, 119), (228, 97)] : [(80, 16.0 + i * 31), (end, 16.0 + i * 31)], tint: tint, width: 2.2, arrow: i != 1),
      if (i == 1) ...const [Stroke([(144, 40), (156, 54)], tint: Tint.orange, width: 2.2), Stroke([(156, 40), (144, 54)], tint: Tint.orange, width: 2.2)],
    ],
    const Stroke([(236, 4), (236, 122)], tint: Tint.soft, dashed: true, width: 1),
  ]),
  '8.28:d': Figure('The process promoter links knowledge and power.', 150, graphMarks(const {
    'e': Node('Expert\nknowledge', 50, 28, look: _b, tint: Tint.blue, fill: .12), 'p': Node('Process\ncoordination', 175, 28, look: _b, tint: Tint.orange, fill: .16), 'm': Node('Power\nresources', 300, 28, look: _b, tint: Tint.blue, fill: .12), 'r': Node('Relationship\ncontacts', 175, 122, look: _b, tint: Tint.teal, fill: .14),
  }, const [Link('e', 'p', arrow: false), Link('p', 'm', arrow: false), Link('e', 'r', arrow: false), Link('m', 'r', arrow: false)])),
  '8.30:d': const Figure('Success needs all three fits at the same time.', 172, [
    Overlap([Oval(130, 62, 78, 54), Oval(220, 62, 78, 54), Oval(175, 114, 78, 54)], tint: Tint.teal, fill: .5), Oval(130, 62, 78, 54, tint: Tint.blue, fill: .1), Oval(220, 62, 78, 54, tint: Tint.orange, fill: .1), Oval(175, 114, 78, 54, tint: Tint.teal, fill: .1),
    Note('market', 92, 50, size: 12), Note('costs', 260, 50, size: 12), Note('time', 175, 146, size: 12),
  ]),
  '8.33:d': tree('Three analyses carry the strategy.', const Branch('Strategy', [
    Branch('Market\nanalysis', [], Tint.blue, .12), Branch('Technology\nanalysis', [], Tint.blue, .12), Branch('Company\nanalysis', [], Tint.blue, .12),
  ], Tint.orange, .18), level: 64, look: _b),
  // ---- 9
  '9.3:d': chain('Procurement brings goods into the company.', const [('Suppliers', 'materials,\nproducts, goods'), ('Procurement', 'enough, at the\nright time'), ('Production', 'uses them up')], tints: const [Tint.blue, Tint.orange, Tint.teal], size: 12),
  '9.5:d': tree('Long-term questions and everyday tasks of procurement.', const Branch('Procurement', [
    Branch('Strategic', [], Tint.blue, .12, 'make or buy?\nwhich suppliers?'), Branch('Operational', [], Tint.teal, .12, 'how much? when?\nwhat is in stock?'),
  ]), level: 58, height: 126, look: _b),
  '9.6:d': plot('The Lorenz curve: 20% of the quantity already makes 80% of the value.', [
    path(const [(0, 0), (20, 80), (60, 95), (100, 100)], tint: Tint.orange), path(const [(0, 0), (100, 100)], tint: Tint.soft, dashed: true), dot(20, 80), dot(60, 95), guide(20, 80, onX: '20', onY: '80'), guide(60, 95, onX: '60'), words('A', 14, 34, bold: true), words('B', 40, 22, bold: true), words('C', 80, 40, bold: true),
  ], maxX: 100, maxY: 100, x: '', y: 'Value in %', height: 200),
  '9.7:d': Figure('The use of material over time for X, Y and Z goods.', 134, _small([
    ('X: constant', path(const [(0, 5), (2, 5.3), (4, 4.8), (6, 5.2), (8, 4.9), (10, 5)], tint: Tint.teal)), ('Y: seasonal', curve((x) => 5 + 3 * math.sin(x * 1.25), 0, 10)),
    ('Z: irregular', path(const [(0, 1), (1.4, 1), (2, 8), (2.6, 1), (5, 2), (5.6, 5), (6.4, .5), (8.4, 1), (9, 9), (10, 1)], tint: Tint.orange)),
  ])),
  '9.8:d1': plot('Total costs are lowest where storage costs and ordering costs are equal.', [
    path(const [(0, 0), (10, 5)], tint: Tint.teal), curve((x) => 8 / x, 1, 10), curve((x) => x / 2 + 8 / x, 1.15, 10, tint: Tint.orange), dot(4, 4), guide(4, 4, onX: r'$q_{opt}$'), words('total', 6.7, 5.7), words('storage', 8.2, 3.2), words('ordering', 8.4, 1.75),
  ], maxX: 10, maxY: 9, x: 'q', y: 'Costs'),
  '9.8:d2': plot('The s-q policy: when the stock falls to s, the fixed quantity q is ordered.', [
    path(const [(0, 9), (3, 2), (3, 9), (6, 2), (6, 9), (9, 2)]), path(const [(0, 3.6), (9.4, 3.6)], tint: Tint.orange, dashed: true), (at) => [Note('s', at(0, 3.6).$1, at(0, 3.6).$2, side: Side.left)], (at) => [Note('q', at(3, 7).$1 + 2, at(3, 6.4).$2, side: Side.left, gap: 7)],
  ], maxX: 9.4, maxY: 10, x: 'Time', y: 'Stock', height: 170),
  '9.9:d': grid('Who has more power decides the strategy.', const [['emancipation:\nless dependence', 'business friends:\nwork together'], ['adaptation:\naccept the market', 'use the\nopportunity']], columns: const ['Buyer weak', 'Buyer strong'], rows: const ['Supplier\nstrong', 'Supplier\nweak'], names: 62, row: 54, size: 11.5, marked: const {(0, 1)}),
  '9.12:d': Figure('Goods wait in three stores on their way to the customer.', 116, [
    for (final (i, (name, below)) in const [('Supplier', ''), ('Store', 'materials'), ('Store', 'unfinished'), ('Store', 'finished'), ('Customer', '')].indexed) ...[
      Box(i * 72.5 + 1, 24, 58, 36, tint: i == 0 || i == 4 ? Tint.blue : Tint.orange, fill: .14), Note(name, i * 72.5 + 30, 42, size: 11), if (below.isNotEmpty) Note(below, i * 72.5 + 30, 60, side: Side.below, size: 11.5, gap: 3),
      if (i < 4) Stroke([(i * 72.5 + 60, 42), (i * 72.5 + 72, 42)], arrow: true),
    ],
    const Stroke([(74, 88), (276, 88)], tint: Tint.soft), const Note('inside the company', 175, 90, side: Side.below, size: 12, gap: 3),
  ]),
  '9.14:d': Figure('From goods to a loading unit.', 126, graphMarks(const {
    'g': Node('Goods', 40, 22, look: _b, tint: Tint.blue, fill: .12), 'b': Node('Box', 40, 66, look: _b, tint: Tint.soft, fill: .1), 'p': Node('Package', 160, 44, look: _b, tint: Tint.teal, fill: .14), 'l': Node('Pallet', 160, 104, look: _b, tint: Tint.soft, fill: .1), 'u': Node('Loading unit', 296, 74, look: _b, tint: Tint.orange, fill: .18, bold: true),
  }, const [Link('g', 'p'), Link('b', 'p'), Link('p', 'u'), Link('l', 'u')])),
  '9.15:d': Figure('Orders run from retail to the supplier. In supply chain management all share their data too.', 116, [
    ...graphMarks(const {
      'r': Node('Retail', 40, 30, look: _b, tint: Tint.blue, fill: .12), 'm': Node('Manufacturer', 175, 30, look: _b, tint: Tint.blue, fill: .12), 's': Node('Supplier', 306, 30, look: _b, tint: Tint.blue, fill: .12), 'd': Node('shared data on sales and production', 175, 98, look: _b, tint: Tint.orange, fill: .16),
    }, const [Link('r', 'm', label: 'order'), Link('m', 's', label: 'order')]),
    for (final x in const [70.0, 175.0, 280.0]) ...[Stroke([(x - 4, 50), (x - 4, 78)], tint: Tint.orange, dashed: true, arrow: true), Stroke([(x + 4, 78), (x + 4, 50)], tint: Tint.orange, dashed: true, arrow: true)],
  ]),
  '9.16:d': Figure('Push: a control point tells every step what to do. Pull: each step orders from the one before it.', 214, [
    const Note('Push', 0, 10, side: Side.right, bold: true, gap: 0),
    ...graphMarks(const {
      'c': Node('Control', 175, 18, look: _b, tint: Tint.orange, fill: .18), '1': Node('Step 1', 60, 82, look: _b, tint: Tint.blue, fill: .12), '2': Node('Step 2', 175, 82, look: _b, tint: Tint.blue, fill: .12), '3': Node('Step 3', 290, 82, look: _b, tint: Tint.blue, fill: .12),
    }, const [Link('c', '1', tint: Tint.orange, dashed: true), Link('c', '2', tint: Tint.orange, dashed: true), Link('c', '3', tint: Tint.orange, dashed: true), Link('1', '2'), Link('2', '3')]),
    const Note('Pull', 0, 126, side: Side.right, bold: true, gap: 0),
    ...graphMarks(const {
      '1': Node('Step 1', 60, 170, look: _b, tint: Tint.blue, fill: .12), '2': Node('Step 2', 175, 170, look: _b, tint: Tint.blue, fill: .12), '3': Node('Step 3', 290, 170, look: _b, tint: Tint.blue, fill: .12),
    }, const [Link('1', '2'), Link('2', '3'), Link('2', '1', tint: Tint.orange, dashed: true, bend: 22), Link('3', '2', tint: Tint.orange, dashed: true, bend: 22)]),
    const Note('orders', 117, 138, size: 11.5), const Note('goods', 117, 174, side: Side.below, size: 11.5, gap: 1),
  ]),
  '9.18:d': Figure('Production turns the three factors into something new.', 126, graphMarks(const {
    'a': Node('Labour', 46, 18, look: _b, tint: Tint.blue, fill: .12), 'l': Node('Land', 46, 62, look: _b, tint: Tint.blue, fill: .12), 'c': Node('Capital', 46, 106, look: _b, tint: Tint.blue, fill: .12), 'p': Node('Production', 180, 62, look: _b, tint: Tint.orange, fill: .18, bold: true), 'g': Node('Products,\nservices', 306, 62, look: _b, tint: Tint.teal, fill: .14),
  }, const [Link('a', 'p'), Link('l', 'p'), Link('c', 'p'), Link('p', 'g')])),
  '9.19:d': Figure('Blue steps follow a forecast. Orange steps start only with the order of a customer.', 168, [
    for (final (c, name) in const ['procure', 'produce', 'assemble'].indexed) Note(name, 163 + c * 78, 8, size: 12, bold: true),
    for (final (r, (name, blue)) in const [('Make to stock', 3), ('Assemble to order', 2), ('Make to order', 1), ('Purchase and make', 0)].indexed) ...[
      Note(name, 118, 40 + r * 36, side: Side.left, size: 12), for (var c = 0; c < 3; c++) Box(126 + c * 76, 26 + r * 36, 70, 28, tint: c < blue ? Tint.blue : Tint.orange, fill: .3, radius: 3),
    ],
  ]),
  '9.20:d': const Figure('A variable test measures. An attribute test only says yes or no.', 104, [
    Stroke([(14, 52), (156, 52)], tint: Tint.soft), Stroke([(14, 44), (14, 60)], tint: Tint.soft), Stroke([(85, 44), (85, 60)], tint: Tint.soft), Stroke([(156, 44), (156, 60)], tint: Tint.soft), Box(60, 46, 50, 12, tint: Tint.teal, fill: .3, line: false), Oval(98, 52, 5, 5, tint: Tint.orange, fill: 1),
    Note('10.2 cm', 98, 40, side: Side.above, size: 12, gap: 2), Note('variable: how long?', 85, 76, side: Side.below, size: 12, bold: true),
    Box(214, 32, 46, 36, tint: Tint.teal, fill: .16), Box(284, 32, 46, 36, tint: Tint.orange, fill: .16), Note('yes', 237, 50), Note('no', 307, 50), Note('attribute: does it work?', 272, 76, side: Side.below, size: 12, bold: true),
  ]),
  '9.21:d': chain('From the customers to the parts.', const [('Orders and\nforecasts', 'programme\nplanning'), ('Finished\nproducts', 'quantity\nplanning'), ('Parts and\ncomponents', '')], boxHeight: 44, tints: const [Tint.blue, Tint.orange, Tint.teal], size: 12),
  '9.22:d': Figure('Forward planning starts today. Backward planning starts at the deadline.', 144, [
    ..._spans(const [('', .02, .3, 'frame', Tint.blue), ('', .3, .52, 'paint', Tint.blue)], left: 80, top: 26, row: 24), ..._spans(const [('', .5, .78, 'frame', Tint.orange), ('', .78, 1, 'paint', Tint.orange)], left: 80, top: 86, row: 24),
    const Note('forward', 72, 50, side: Side.left, bold: true, size: 12), const Note('backward', 72, 110, side: Side.left, bold: true, size: 12),
    const Stroke([(85, 20), (85, 140)], tint: Tint.soft, dashed: true, width: 1), const Stroke([(349, 20), (349, 140)], tint: Tint.soft, dashed: true, width: 1), const Note('today', 85, 10, side: Side.right, size: 12, gap: 0), const Note('deadline', 349, 10, side: Side.left, size: 12, gap: 0),
  ]),
  '9.23:d': bars('The numbers of the bicycle company.', const [('Capacity', 200, '200'), ('Demand', 150, '150'), ('Stock', 30, '30')], names: 66, tints: const [Tint.soft, Tint.blue, Tint.teal]),
  ...extraBwlFigures,
};

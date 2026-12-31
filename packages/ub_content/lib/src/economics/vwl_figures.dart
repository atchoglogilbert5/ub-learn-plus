import 'dart:math' as math;
import '../figure.dart';
import '../figure_kinds.dart';

/// The drawings of Economics, by the block behind which they stand.
final Map<String, Figure> vwlFigures = {
  '1.1:example0': tree('Whoever studies gives up the best alternative: €45. That is the opportunity cost.',
    const Branch('3 free hours', [Branch('Study', [], Tint.blue, .15, 'chosen'), Branch('Work: €45', [], Tint.orange, .15, 'opportunity cost')]), height: 112),
  '1.2:p0': Figure('Micro looks at single decisions and markets, macro at the whole economy.', 150, const [
    Box(1, 1, 348, 148, tint: Tint.soft, fill: .06), Note('Whole economy: output, unemployment, inflation', 175, 18, size: 12, bold: true),
    Box(28, 34, 294, 104, tint: Tint.teal, fill: .1), Note('Markets: prices and quantities', 175, 51, size: 12, bold: true),
    Box(58, 70, 112, 54, tint: Tint.blue, fill: .16), Note('Households\nconsume, work', 114, 97, size: 12),
    Box(180, 70, 112, 54, tint: Tint.blue, fill: .16), Note('Firms\nproduce, hire', 236, 97, size: 12),
  ]),
  '1.3:example0': Figure('Warm weather is the common cause. Ice cream does not cause swimming.', 128, graphMarks(const {
    'w': Node('Warm weather', 175, 20, look: Look.box, tint: Tint.orange, fill: .15),
    'i': Node('Ice cream sales', 70, 100, look: Look.box, tint: Tint.blue, fill: .12),
    's': Node('Swimming', 280, 100, look: Look.box, tint: Tint.blue, fill: .12),
  }, const [Link('w', 'i', label: 'causes', side: Side.aboveLeft), Link('w', 's', label: 'causes', side: Side.aboveRight),
    Link('i', 's', label: 'only correlation', dashed: true, arrow: false, tint: Tint.soft)])),
  '2.1:p1': plot('From A, every point in the blue area makes someone better off and nobody worse off.', [
    curve((x) => math.sqrt(100 - x * x), 0, 10, tint: Tint.text), 
    area([(4, 4), for (var i = 0; i <= 20; i++) if (4 + (math.sqrt(84) - 4) * i / 20 case final x) (x, math.sqrt(100 - x * x))]),
    dot(4, 4, label: 'A', side: Side.belowLeft), dot(6.6, math.sqrt(100 - 6.6 * 6.6), label: 'efficient', side: Side.aboveRight, tint: Tint.blue),
    path([(4.25, 4.35), (6.35, 7.15)], arrow: true, width: 1.6),
  ], maxX: 12, maxY: 11, x: 'Benefit of Alice', y: 'Benefit of Bob', height: 200),
  '2.3:p0': Figure('One price does three jobs.', 142, graphMarks(const {
    'p': Node('Price rises', 175, 20, look: Look.box, tint: Tint.orange, fill: .15, bold: true),
    's': Node('Signal', 58, 92, look: Look.box, width: 100, tint: Tint.blue, fill: .12, bold: true, note: 'the good\nis scarce', side: Side.below),
    'i': Node('Incentive', 175, 92, look: Look.box, width: 100, tint: Tint.blue, fill: .12, bold: true, note: 'sell more,\nbuy less', side: Side.below),
    'a': Node('Allocation', 292, 92, look: Look.box, width: 100, tint: Tint.blue, fill: .12, bold: true, note: 'who gets\nthe good', side: Side.below),
  }, const [Link('p', 's'), Link('p', 'i'), Link('p', 'a')]).toList()),
  '3.1:p0': Figure('The fewer sellers, the more market power each of them has.', 128, [
    for (final (i, (name, count, text)) in const [('Competition', 12, 'many sellers'), ('Oligopoly', 3, 'a few sellers'), ('Monopoly', 1, 'one seller')].indexed) ...[
      Box(2 + i * 118, 22, 110, 82, tint: Tint.soft, fill: .06),
      Note(name, 57 + i * 118, 20, side: Side.above, bold: true, gap: 3),
      for (var j = 0; j < count; j++)
        if (count == 12) Oval(24 + (j % 4) * 22 + i * 118, 41 + (j ~/ 4) * 22, 6, 6, tint: Tint.blue, fill: .9, line: false)
        else if (count == 3) Oval(27 + j * 30 + i * 118, 63, 12, 12, tint: Tint.blue, fill: .9, line: false)
        else Oval(57 + i * 118, 63, 28, 28, tint: Tint.blue, fill: .9, line: false),
      Note(text, 57 + i * 118, 104, side: Side.below, size: 12, gap: 5),
    ],
  ]),
  '3.2:p1': plot('Above the equilibrium price goods are left over, below it goods are missing.', [
    path([(1.4, 8.6), (8.6, 1.4)], label: 'Demand', side: Side.aboveRight), path([(1.4, 1.4), (8.6, 8.6)], tint: Tint.orange, label: 'Supply', side: Side.above),
    path([(2.5, 7.5), (7.5, 7.5)], tint: Tint.soft, width: 1.4), words('excess supply', 5, 7.5, side: Side.above, size: 12),
    path([(2.5, 2.5), (7.5, 2.5)], tint: Tint.soft, width: 1.4), words('excess demand', 5, 2.5, side: Side.below, size: 12),
    guide(5, 5, onY: r'$p^*$'), dot(5, 5, label: 'Equilibrium', side: Side.right, gap: 18),
  ], maxX: 10, maxY: 10, x: 'Quantity', y: 'Price'),
  '3.2:example0': plot('The two lines cross at price 20 and quantity 60.', [
    path([(100, 0), (20, 40)], label: 'Demand', side: Side.aboveRight), path([(20, 0), (100, 40)], tint: Tint.orange, label: 'Supply', side: Side.above),
    guide(60, 20, onX: '60', onY: '20'), dot(60, 20, label: 'Equilibrium', side: Side.right, gap: 18),
  ], maxX: 125, maxY: 45, x: 'Quantity', y: 'Price', height: 200),
  '3.3:example0': plot('Up to 6 units each unit brings in more than it costs. After that it costs more.', [
    area([(0, 0), (0, 12), (6, 12)], tint: Tint.teal), path([(0, 0), (9, 18)], tint: Tint.orange, label: r'$MC=2q$', side: Side.aboveLeft),
    path([(0, 12), (10, 12)], label: r'$p=12$', side: Side.above), guide(6, 12, onX: '6', onY: '12'), dot(6, 12),
  ], maxX: 11, maxY: 19, x: 'Quantity q', y: 'Euro', height: 200),
  '3.4:p0': plot('The price rises by the same amount. The steep demand hardly reacts, the flat one a lot.', [
    path([(4.478, 9.6), (6.478, .6)], tint: Tint.orange, label: 'inelastic', side: Side.aboveRight), path([(.6, 7), (10.1, 3.122)], label: 'elastic', side: Side.aboveRight),
    path([(0, 5), (11, 5)], tint: Tint.soft, width: 1, dashed: true), path([(0, 6.5), (11, 6.5)], tint: Tint.soft, width: 1, dashed: true),
    path([(0, 5), (0, 6.5)], tint: Tint.text, arrow: true), dot(5.5, 5), dot(5.167, 6.5, tint: Tint.orange), dot(1.825, 6.5, tint: Tint.blue),
  ], maxX: 12, maxY: 10, x: 'Quantity', y: 'Price', height: 200),
  '3.4:p1': plot('Buyers gain the area above the price, sellers the area below it.', [
    area([(0, 9.5), (0, 5), (4.5, 5)]), area([(0, .5), (0, 5), (4.5, 5)], tint: Tint.orange),
    path([(0, 9.5), (8.6, .9)], label: 'Demand', side: Side.aboveRight), path([(0, .5), (9, 9.5)], tint: Tint.orange, label: 'Supply', side: Side.above),
    guide(4.5, 5, onX: r'$Q^*$', onY: r'$p^*$'), dot(4.5, 5),
    words('Consumer\nsurplus', 1.2, 6.05, size: 11.5), words('Producer\nsurplus', 1.2, 3.95, size: 11.5),
  ], maxX: 10.5, maxY: 10.5, x: 'Quantity', y: 'Price', height: 220),
  '3.5:example0': plot('The monopolist sells 20 instead of 40 units at 30 instead of 10. The orange trades never happen.', [
    area([(20, 30), (20, 10), (40, 10)], tint: Tint.orange, fill: .35), area([(0, 30), (20, 30), (20, 10), (0, 10)], fill: .14),
    path([(0, 50), (50, 0)], label: 'Demand', side: Side.aboveRight), path([(0, 50), (25, 0)], tint: Tint.teal), words('MR', 24.6, 4, side: Side.right),
    path([(0, 10), (57, 10)], tint: Tint.text, label: 'MC', side: Side.right),
    guide(20, 30, onX: '20', onY: '30'), guide(40, 10, onX: '40', onY: '10'),
    dot(20, 30, label: 'Monopoly', side: Side.right), dot(40, 10, label: 'Competition', side: Side.aboveRight),
    words('profit', 9, 20, size: 12), words('lost', 26, 15.5, size: 12),
  ], maxX: 62, maxY: 54, x: 'Quantity', y: 'Price', height: 230),
  '4.2:example0': Figure('A beats B, B beats C, C beats A: a circle without a winner.', 148, graphMarks(const {
    'a': Node('A', 175, 22, tint: Tint.blue, fill: .15, bold: true, width: 34), 'b': Node('B', 260, 122, tint: Tint.blue, fill: .15, bold: true, width: 34),
    'c': Node('C', 90, 122, tint: Tint.blue, fill: .15, bold: true, width: 34),
  }, const [Link('a', 'b', label: 'groups 1 and 3', side: Side.aboveRight), Link('b', 'c', label: 'groups 1 and 2', side: Side.above), Link('c', 'a', label: 'groups 2 and 3', side: Side.aboveLeft)])),
  '4.3:example0': columns('C is out after the first round, although C would beat both others in a duel.', [
    column('A', 40, '40%'), column('B', 35, '35%', tint: Tint.orange), column('C', 25, '25%', tint: Tint.teal),
    column('A\nrunoff', 40, '40%'), column('B\nrunoff', 60, '60%', tint: Tint.orange),
  ], height: 180),
  '5.1:example0': grid('Two stable outcomes: nobody wants to change alone. A is better for both.',
    [['4 , 4', '0 , 0'], ['0 , 0', '3 , 3']], over: 'Other player', columns: ['A', 'B'], rows: ['You: A', 'You: B'], marked: {(0, 0), (1, 1)}, names: 62, bold: true, size: 14),
  '5.2:example0': grid('Defecting is always better for one player, so both end at 1 instead of 3.',
    [['3 , 3', '0 , 5'], ['5 , 0', '1 , 1']], over: 'Other player', columns: ['cooperate', 'defect'], rows: ['You:\ncooperate', 'You:\ndefect'], marked: {(1, 1)}, names: 74, bold: true, size: 14),
  '5.3:p1': plot('The user sees only the private cost and uses too much.', [
    area([(4, 6), (5.6, 4.4), (5.6, 7.6)], tint: Tint.orange, fill: .35),
    path([(0, 10), (8.6, 1.4)], label: 'Benefit', side: Side.aboveRight), path([(0, 1.05), (9.2, 6.55)], tint: Tint.text, label: 'private cost', side: Side.above),
    path([(0, 2), (8, 10)], tint: Tint.orange, label: 'social cost', side: Side.right),
    guide(4, 6, onX: 'efficient', xSide: Side.belowLeft), guide(5.6, 4.4, onX: 'actual', xSide: Side.belowRight), dot(4, 6), dot(5.6, 4.4),
  ], maxX: 11.5, maxY: 10.5, x: '', y: 'Euro per unit', height: 220),
  '6.1:example0': plot('€250 for certain is worth more (15.81) than the lottery with the same average (15).', [
    curve(math.sqrt, 0, 440), path([(100, 10), (400, 20)], tint: Tint.orange, width: 1.6),
    guide(100, 10, onX: '100', onY: '10'), guide(400, 20, onX: '400', onY: '20'), guide(250, 15, onX: '250'),
    dot(100, 10), dot(400, 20), dot(250, 15, label: 'lottery: 15', side: Side.belowRight, tint: Tint.orange), dot(250, math.sqrt(250), label: 'certain: 15.81', side: Side.aboveLeft, tint: Tint.blue),
  ], maxX: 540, maxY: 22, x: 'Wealth', y: 'Utility', height: 220),
  '6.2:example0': plot('A certain €225 feels as good as the lottery. The gap to €250 is the risk premium.', [
    curve(math.sqrt, 0, 440), path([(100, 10), (400, 20)], tint: Tint.orange, width: 1.6),
    path([(0, 15), (250, 15)], tint: Tint.soft, width: 1, dashed: true), words('15', 0, 15, side: Side.left, size: 12),
    guide(225, 15, onX: '225', xSide: Side.belowLeft), guide(250, 15, onX: '250', xSide: Side.belowRight), area([(225, 0), (225, 15), (250, 15), (250, 0)], tint: Tint.teal, fill: .4),
    dot(225, 15, label: 'certain', side: Side.aboveLeft, tint: Tint.blue), dot(250, 15, label: 'lottery', side: Side.belowRight, tint: Tint.orange),
    words('risk premium 25', 262, 5, side: Side.right, size: 12),
  ], maxX: 470, maxY: 22, x: 'Wealth', y: 'Utility', height: 220),
  '6.3:example0': columns('With full insurance the wealth is the same in both cases.', [
    column('no loss\nwithout', 1000, '€1,000', tint: Tint.orange), column('loss\nwithout', 600, '€600', tint: Tint.orange),
    column('no loss\ninsured', 960, '€960'), column('loss\ninsured', 960, '€960'),
  ], height: 180),
  '6.4:p0': cycle('Each round the good risks leave and insurance becomes more expensive.',
    ['Premium rises', 'Low risks leave', 'Average cost rises'], tints: [Tint.orange, Tint.blue, Tint.orange], height: 160, rx: 120),
  '7.1:p0': Figure('Income flows during a period. Wealth is what has collected at one date.', 92, [
    const Box(120, 14, 110, 60, tint: Tint.blue, fill: .15), const Note('Wealth\nat one date', 175, 44, bold: true),
    const Stroke([(8, 30), (114, 30)], tint: Tint.teal, width: 2, arrow: true), const Note('Income\nper month', 56, 34, side: Side.below, size: 12),
    const Stroke([(236, 30), (342, 30)], tint: Tint.orange, width: 2, arrow: true), const Note('Spending\nper month', 290, 34, side: Side.below, size: 12),
  ]),
  '7.2:example0': columns('One high income pulls the mean above the median.', [
    column('Person 1\n€1,000', 1000, ''), column('2\n€1,200', 1200, ''), column('3\n€1,500', 1500, 'median', tint: Tint.teal), column('4\n€1,800', 1800, ''), column('5\n€4,500', 4500, ''),
  ], line: (2000, 'mean €2,000'), lineSide: Side.aboveRight, height: 250),
  '7.3:p0': plot('The further the curve hangs below the diagonal, the more unequal the distribution.', [
    area([for (var i = 0; i <= 40; i++) (i * 2.5, math.pow(i / 40, 2.4) * 100.0)], fill: .22),
    path([(0, 0), (100, 100)], tint: Tint.text, width: 1.5), curve((x) => math.pow(x / 100, 2.4) * 100, 0, 100),
    guide(100, 100, onX: '100%', onY: '100%'), words('perfect equality', 52, 64, side: Side.aboveLeft, size: 12), words('Lorenz curve', 80, 11, size: 12),
  ], maxX: 150, maxY: 106, x: 'Population', y: 'Income', left: 50, height: 220),
  '7.3:example0': plot('Gini = blue area divided by the whole triangle below the diagonal = 0.30.', [
    area([(0, 0), (.5, .2), (1, 1)], fill: .3), area([(0, 0), (.5, .2), (1, 1), (1, 0)], tint: Tint.soft, fill: .15),
    path([(0, 0), (1, 1)], tint: Tint.text, width: 1.5), path([(0, 0), (.5, .2), (1, 1)]),
    guide(.5, .2, onX: '0.5', onY: '0.2'), guide(1, 1, onX: '1', onY: '1'), dot(.5, .2), words('0.15', .5, .36, size: 12), words('0.35', .74, .24, size: 12),
  ], maxX: 1.28, maxY: 1.06, x: 'Population', y: 'Income', height: 220),
  '7.4:example0': columns('The gap shrinks from €3,000 to €2,200.', [
    column('low\nbefore', 1000, '1,000'), column('high\nbefore', 4000, '4,000', tint: Tint.orange), column('low\nafter', 1400, '1,400'), column('high\nafter', 3600, '3,600', tint: Tint.orange),
  ], height: 180),
  '8.2:example0': columns('Only the additional profit counts, and it must pay for the development.', [
    column('profit with\ninnovation', 50, '50,000'), column('without', 50, '−20,000', from: 30, tint: Tint.orange), column('develop-\nment', 30, '−24,000', from: 6, tint: Tint.orange), column('gain', 6, '6,000', tint: Tint.teal),
  ], height: 190),
  '8.3:example0': bars('Society gains far more than the inventor, who would lose money.', const [
    ('Cost', 1, '€1,000,000'), ('For the inventor', .6, '€600,000'), ('For society', 3, '€3,000,000')], tints: [Tint.orange, Tint.blue, Tint.teal], names: 100),
  '8.4:example0': plot('Better technology lifts the whole curve: 10% more output from the same inputs.', [
    curve((x) => 100 * math.sqrt(x / 5), 0, 6.6, tint: Tint.text, label: 'before', side: Side.belowRight), curve((x) => 110 * math.sqrt(x / 5), 0, 6.6, label: 'after', side: Side.aboveRight),
    guide(5, 110, onX: 'same K and L', onY: '110'), guide(5, 100, onY: '100'), dot(5, 100), dot(5, 110, tint: Tint.blue),
  ], maxX: 8.5, maxY: 135, x: 'Inputs', y: 'Output', height: 240),
  '10.1:p0': grid('Two questions decide which kind of good it is.', [
    ['Private good\nsandwich', 'Common resource\nfish in the sea'], ['Club good\nstreaming', 'Public good\nwarning siren']],
    columns: ['excludable', 'not excludable'], rows: ['rival', 'not rival'], marked: {(1, 1)}, names: 62, row: 50),
  '10.2:example0': Figure('Together the neighbours value the lights at €260. That is more than the cost of €220.', 128, const [
    Note('Value', 44, 28, side: Side.left, size: 12), Note('Cost', 44, 78, side: Side.left, size: 12),
    Box(46, 14, 75, 28, tint: Tint.blue, fill: .85, line: false, radius: 3), Box(123, 14, 108, 28, tint: Tint.teal, fill: .85, line: false, radius: 3), Box(233, 14, 97, 28, tint: Tint.orange, fill: .85, line: false, radius: 3),
    Note('€70', 83, 42, side: Side.below, size: 12, gap: 2), Note('€100', 177, 42, side: Side.below, size: 12, gap: 2), Note('€90', 275, 42, side: Side.below, size: 12, gap: 2),
    Box(46, 64, 240, 28, tint: Tint.soft, fill: .7, line: false, radius: 3), Note('€220', 166, 92, side: Side.below, size: 12, gap: 2),
    Stroke([(286, 60), (286, 106)], tint: Tint.soft, width: 1, dashed: true), Stroke([(330, 60), (330, 106)], tint: Tint.soft, width: 1, dashed: true),
    Note('€40 left', 308, 106, side: Side.below, size: 12, gap: 3, bold: true),
  ]),
  '10.4:example0': columns('Two of three values lie below the equal share of €90, so the vote fails. Together they are worth €300.', [
    column('Person 1\n€160', 160, '', tint: Tint.teal), column('Person 2\n€70', 70, '', tint: Tint.orange), column('Person 3\n€70', 70, '', tint: Tint.orange),
  ], line: (90, 'share €90'), height: 180),
  '1.4:example0': plot('Every additional car makes the trip slower for all the others too.', [
    curve((x) => 2 + .012 * x * x * x, 0, 8.4), guide(4, 2.768), guide(8, 8.144), dot(4, 2.768, label: 'few cars', side: Side.above), dot(8, 8.144, label: 'too many cars', side: Side.left, tint: Tint.orange),
  ], maxX: 10, maxY: 10, x: 'Cars on the road', y: 'Travel time', height: 200),
  '2.2:example0': Figure('Twenty students, ten places (coloured). Each rule picks different people.', 128, [
    for (final (i, (name, picked)) in const [('Queue', {0, 1, 2, 3, 4, 5, 6, 7, 8, 9}), ('Lottery', {1, 3, 4, 8, 9, 12, 14, 15, 17, 19}), ('Need', {2, 5, 6, 7, 10, 11, 13, 16, 18, 19})].indexed) ...[
      Note(name, 62, 24 + i * 40, side: Side.left, bold: true),
      for (var j = 0; j < 20; j++) Oval(78 + j * 13.8, 24 + i * 40, 5.4, 5.4, tint: picked.contains(j) ? Tint.blue : Tint.soft, fill: picked.contains(j) ? .9 : 0)],
    const Note('registered first', 74, 6, side: Side.right, size: 11.5, gap: 0), const Note('registered last', 346, 6, side: Side.left, size: 11.5, gap: 0),
  ]),
  '2.4:example0': grid('Two places for four patients. The highest bids choose A and B, urgency chooses B and C.', const [['high', 'high', 'low', 'low'], ['low', 'high', 'high', 'low']],
    over: 'patient', columns: const ['A', 'B', 'C', 'D'], rows: const ['Bid', 'Urgency'], names: 62, row: 34, marked: const {(0, 0), (0, 1), (1, 1), (1, 2)}),
  '4.1:example0': grid('Each choice stands once in every column, so each has the rank sum 1 + 2 + 3 = 6. Ranks alone give no winner.', const [['park', 'school', 'transport'], ['school', 'transport', 'park'], ['transport', 'park', 'school']],
    columns: const ['Rank 1', 'Rank 2', 'Rank 3'], rows: const ['Resident 1', 'Resident 2', 'Resident 3'], names: 76, row: 32, marked: const {(0, 0), (1, 2), (2, 1)}),
  '4.4:example0': Figure('With 60 % yes the bridge is approved by a simple majority, but not with a two-thirds rule.', 96, const [
    Box(10, 36, 330, 30, tint: Tint.soft, fill: .06), Box(10, 36, 198, 30, tint: Tint.blue, fill: .8, line: false), Note('60 % yes', 109, 51, bold: true), Note('no', 290, 51),
    Stroke([(175, 24), (175, 72)], tint: Tint.teal, width: 2.4), Stroke([(230, 24), (230, 72)], tint: Tint.orange, width: 2.4), Note('more than half', 172, 14, side: Side.left, size: 12, gap: 0), Note('two thirds', 226, 14, side: Side.right, size: 12, gap: 0),
    Note('0 %', 10, 70, side: Side.belowRight, size: 12, gap: 2), Note('100 %', 340, 70, side: Side.belowLeft, size: 12, gap: 2),
  ]),
  '5.4:example0': Figure('Without a rule too many take the fast road. A toll there moves some drivers to the other one.', 134, [
    ...graphMarks(const {'h': Node('Home', 36, 67, look: Look.box, width: 64, tint: Tint.blue, fill: .14), 'w': Node('Work', 314, 67, look: Look.box, width: 64, tint: Tint.blue, fill: .14)}, const []),
    const Stroke([(66, 49), (110, 27), (240, 27), (282, 48)], tint: Tint.orange, width: 3.4, arrow: true), const Stroke([(66, 85), (110, 107), (240, 107), (282, 86)], tint: Tint.teal, width: 1.8, arrow: true),
    const Note('fast road: full', 175, 23, side: Side.above, size: 12), const Note('slow road: free', 175, 111, side: Side.below, size: 12), const Box(150, 37, 50, 22, tint: Tint.orange, fill: .22), const Note('toll', 175, 48, size: 12, bold: true),
  ]),
  '8.1:p1': chain('Input measures the effort, output measures what comes out of it. One does not guarantee the other.', const [('Input', 'R&D money,\nresearch staff'), ('Research', 'success is\nuncertain'), ('Output', 'products, patents,\nlower costs')], tints: const [Tint.blue, Tint.soft, Tint.teal]),
  '10.3:example0': columns('If all three pay, each keeps €20. If one does not pay, there is no project and nobody gains.', [
    column('Benefit', 90, '€90'), column('Payment', 20, '−€70', from: 90, tint: Tint.orange), column('Left', 20, '€20', tint: Tint.teal)], steps: true, height: 170),
};

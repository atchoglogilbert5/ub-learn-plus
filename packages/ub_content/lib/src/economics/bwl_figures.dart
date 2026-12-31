import 'dart:math' as math;
import '../figure.dart';
import '../figure_kinds.dart';

/// The drawings of Business Administration, by the block behind which they stand.
final Map<String, Figure> bwlFigures = {
  '1.1:p0': chain('A firm turns scarce inputs into something of value.', const [
    ('Inputs', 'labour, capital,\nmaterials'), ('Firm', 'combines\nand decides'), ('Value', 'goods and\nservices')], tints: [Tint.soft, Tint.blue, Tint.teal]),
  '1.1:p2': Figure('Management combines the three production factors. Together they give the product.', 200, graphMarks(const {
    'm': Node('Management', 175, 18, look: Look.box, width: 110, tint: Tint.orange, fill: .16, bold: true),
    'a': Node('Arbeit\n(bakers)', 58, 98, look: Look.box, width: 108, tint: Tint.blue, fill: .14),
    'b': Node('Betriebsmittel\n(oven, shop)', 175, 98, look: Look.box, width: 108, tint: Tint.blue, fill: .14),
    'w': Node('Werkstoffe\n(flour, water)', 292, 98, look: Look.box, width: 108, tint: Tint.blue, fill: .14),
    'p': Node('Bread', 175, 180, look: Look.box, width: 80, tint: Tint.teal, fill: .16, bold: true),
  }, const [Link('m', 'a'), Link('m', 'b'), Link('m', 'w'), Link('a', 'p'), Link('b', 'p'), Link('w', 'p')])),
  '1.1:p3': Figure('A small decision model: the goal is the highest profit, so the second oven is chosen.', 122, [
    for (final (i, (name, profit, best)) in const [('second oven', '€900', true), ('extra shift', '€600', false), ('higher price', '€400', false)].indexed) ...[
      Stroke([(64, 61), (128, 20.0 + i * 41)], arrow: true), Box(132, 4.0 + i * 41, 116, 32, tint: best ? Tint.teal : Tint.soft, fill: best ? .2 : .06),
      Note(name, 190, 20.0 + i * 41, bold: best), Note(profit, 256, 20.0 + i * 41, side: Side.right, bold: best)],
    const Box(2, 45, 60, 32, tint: Tint.blue, fill: .14), const Note('Decision', 32, 61, size: 12),
  ]),
  '1.1:p4': cycle('The firm controls itself: it compares, corrects and starts again.', const ['Target', 'Bake', 'Result', 'Compare'], height: 160, rx: 110,
    tints: const [Tint.orange, Tint.blue, Tint.blue, Tint.teal], middle: 'feedback'),
  '1.1:p5': Figure('A contract sets the rules for the exchange between two sides.', 116, [
    ...graphMarks(const {
      'b': Node('Bakery', 50, 57, look: Look.box, width: 88, tint: Tint.blue, fill: .14), 's': Node('Flour supplier', 294, 57, look: Look.box, width: 104, tint: Tint.blue, fill: .14),
    }, const [Link('b', 's', label: 'money', bend: -22, side: Side.above), Link('s', 'b', label: 'flour', bend: -22, side: Side.below)]),
    const Box(136, 45, 64, 24, tint: Tint.orange, fill: .2), const Note('contract', 168, 57, size: 12, bold: true),
  ]),
  '1.1:example1': ladder('Four approaches, four questions about the same bakery.', const [
    ('Production factors', 'Enough bakers, ovens and flour?'), ('Decisions', 'Which alternative is best?'), ('Systems', 'What does feedback tell us?'), ('Institutions', 'Which contract is the right one?')],
    box: 128, step: 40, arrows: false),
  '1.2:example0': Figure('One sale, two records: revenue now, cash later. The revenue is counted once.', 116, [
    ...chainMarks(const [('Sale on credit', 'receivable goes up,\nrevenue is recorded'), ('Payment arrives', 'cash goes up,\nreceivable goes down')], tints: [Tint.blue, Tint.teal]),
    const Stroke([(0, 96), (349, 96)], tint: Tint.soft, arrow: true, width: 1.2), const Note('Time', 349, 96, side: Side.belowLeft, size: 11.5, gap: 4),
  ]),
  '1.3:p0': chain('Three views of what an entrepreneur does.', const [
    ('Schumpeter', 'creates new\ncombinations'), ('Kirzner', 'sees gaps that\nothers miss'), ('Knight', 'bears\nuncertainty')], arrows: false),
  '1.4:example0': columns('The firm earns a profit and still cannot pay its bills.', [
    column('Profit', 4000, '+€4,000', tint: Tint.teal), column('Cash', -5000, '−€5,000', tint: Tint.orange)], height: 170),
  '2.1:example0': Figure('Years can pass between the idea, the first product and its spread.', 96, const [
    Stroke([(6, 34), (344, 34)], tint: Tint.soft, arrow: true),
    Oval(40, 34, 6, 6, tint: Tint.blue, fill: 1, line: false), Oval(138, 34, 6, 6, tint: Tint.orange, fill: 1, line: false), Oval(318, 34, 6, 6, tint: Tint.teal, fill: 1, line: false),
    Note('2020', 40, 24, side: Side.above, bold: true), Note('2025', 138, 24, side: Side.above, bold: true), Note('2035', 318, 24, side: Side.above, bold: true),
    Note('Invention\nit works', 40, 42, side: Side.below, size: 12), Note('Innovation\nit is sold', 138, 42, side: Side.below, size: 12), Note('Diffusion\nmany use it', 312, 42, side: Side.below, size: 12),
  ]),
  '2.2:p1': ladder('Each revolution had its own technology. The years are approximate.', const [
    ('1st: about 1780', 'water and steam power, factories'), ('2nd: about 1870', 'electricity, assembly lines'), ('3rd: about 1970', 'electronics, computers')], tints: [Tint.soft, Tint.orange, Tint.blue]),
  '2.3:p0': cycle('Connected production reacts to its own data.', ['Sensors measure', 'Data is analysed', 'Plan is adjusted', 'Machines run'], height: 170, rx: 112),
  '2.4:p0': ladder('Each step goes further than the one before.', const [
    ('Digitisation', 'paper becomes data'), ('Digitalisation', 'processes become better'), ('Transformation', 'the business itself changes')], tints: [Tint.soft, Tint.blue, Tint.teal]),
  '3.1:p1': Figure('Who is liable? The owners themselves, or only the company with its own assets.', 186, [
    ...graphMarks(const {
      'l': Node('Legal forms', 175, 18, look: Look.box, bold: true),
      's': Node('Sole\nproprietorship', 52, 84, look: Look.box, width: 102, tint: Tint.orange, fill: .13), 'p': Node('Partnerships', 175, 84, look: Look.box, width: 102, height: 44, tint: Tint.orange, fill: .13),
      'c': Node('Corporations', 298, 84, look: Look.box, width: 102, height: 44, tint: Tint.blue, fill: .13),
    }, const [Link('l', 's', arrow: false), Link('l', 'p', arrow: false), Link('l', 'c', arrow: false)]),
    const Note('one owner', 52, 108, side: Side.below, size: 12), const Note('GbR, OHG, KG', 175, 108, side: Side.below, size: 12), const Note('GmbH, UG, AG', 298, 108, side: Side.below, size: 12),
    const Stroke([(2, 146), (226, 146)], tint: Tint.orange, width: 2), const Note('personal liability*', 114, 146, side: Side.below, size: 12),
    const Stroke([(247, 146), (349, 146)], tint: Tint.blue, width: 2), const Note('limited liability', 298, 146, side: Side.below, size: 12),
    const Note('* in a KG not for the limited partners', 2, 176, side: Side.right, size: 11, gap: 0),
  ]),
  '3.2:p0': Figure('Do you get something for your money? That separates the three public charges.', 122, graphMarks(const {
    'c': Node('Public charges', 175, 18, look: Look.box, bold: true),
    't': Node('Taxes', 54, 74, look: Look.box, width: 100, tint: Tint.orange, fill: .13, note: 'no direct\nservice in return', side: Side.below),
    'f': Node('Fees', 175, 74, look: Look.box, width: 100, tint: Tint.blue, fill: .13, note: 'for a service\nyou use', side: Side.below),
    'b': Node('Contributions', 296, 74, look: Look.box, width: 100, tint: Tint.teal, fill: .13, note: 'for one you\ncould use', side: Side.below),
  }, const [Link('c', 't', arrow: false), Link('c', 'f', arrow: false), Link('c', 'b', arrow: false)])),
  '3.3:example0': plot('The first €10,000 are free. After that each euro costs 20 cents, on average only 13.33%.', [
    path([(0, 0), (10, 0), (36, 5.2)]), path([(0, 0), (30, 4)], tint: Tint.orange, width: 1.5, dashed: true),
    guide(30, 4, onX: '30,000', onY: '4,000'), dot(30, 4), words('10,000', 10, 0, side: Side.below, size: 12),
    words('average 13.33%', .6, 3.3, side: Side.right, size: 12), words('20% per\nextra euro', 24.5, 1.5, side: Side.center, size: 12),
  ], maxX: 48, maxY: 5.6, x: 'Income', y: 'Tax', left: 48, height: 200),
  '4.1:p0': cycle('Controlling keeps this circle going.', ['Set objectives', 'Plan', 'Act', 'Compare with plan'], height: 165, rx: 105),
  '4.1:example0': Figure('ROI has two levers: earn more per sale, or sell more with the same capital.', 142, [
    ...graphMarks(const {
      'r': Node('ROI 20%', 175, 20, look: Look.box, bold: true, tint: Tint.teal, fill: .15),
      'm': Node('Margin 10%', 85, 78, look: Look.box, width: 130, tint: Tint.blue, fill: .13, note: 'profit 20,000\n÷ sales 200,000', side: Side.below),
      't': Node('Turnover 2', 265, 78, look: Look.box, width: 130, tint: Tint.blue, fill: .13, note: 'sales 200,000\n÷ capital 100,000', side: Side.below),
    }, const [Link('m', 'r'), Link('t', 'r')]),
    const Note(r'$\times$', 175, 78, size: 16),
  ]),
  '4.2:example0': Figure('Left: what the money was used for. Right: where it came from. Both sides are €60,000.', 174, const [
    Note('Assets', 86, 18, side: Side.above, bold: true, gap: 2), Note('Equity and liabilities', 264, 18, side: Side.above, bold: true, gap: 2),
    Box(1, 22, 172, 82, tint: Tint.blue, fill: .16), Note('Equipment\n€35,000', 87, 63), Box(1, 107, 172, 58, tint: Tint.teal, fill: .16), Note('Cash\n€25,000', 87, 136),
    Box(177, 22, 172, 118, tint: Tint.blue, fill: .16), Note('Equity\n€50,000', 263, 81), Box(177, 143, 172, 22, tint: Tint.orange, fill: .2), Note('Loan €10,000', 263, 154),
  ]),
  '4.3:example0': columns('The machine costs €12,000, but only one of its four years counts here.', [
    column('Revenue', 15, '15,000'), column('Expenses', 7, '−8,000', from: 15, tint: Tint.orange), column('Depre-\nciation', 4, '−3,000', from: 7, tint: Tint.orange), column('Profit', 4, '4,000', tint: Tint.teal)], steps: true),
  '4.4:example0': columns('How €10,000 in cash becomes €15,000.', [
    column('Opening\ncash', 10, '10,000'), column('Operating', 17, '+7,000', from: 10, tint: Tint.teal), column('Investing', 11, '−6,000', from: 17, tint: Tint.orange),
    column('Financing', 15, '+4,000', from: 11, tint: Tint.teal), column('Closing\ncash', 15, '15,000')], steps: true),
  '5.1:p1': chain('Three questions about every cost.', const [('What?', 'cost type,\ne.g. wages'), ('Where?', 'cost centre,\ne.g. bakery'), ('For what?', 'cost object,\ne.g. one loaf')]),
  '5.1:example0': plot('The rent stays the same. Only the flour grows with every loaf.', [
    area([(0, 0), (0, 1000), (4000, 1000), (4000, 0)], tint: Tint.soft, fill: .2), area([(0, 1000), (4000, 3000), (4000, 1000)], tint: Tint.orange, fill: .25),
    path([(0, 1000), (4000, 1000)], tint: Tint.soft), path([(0, 1000), (4000, 3000)], label: 'total cost', side: Side.aboveLeft),
    guide(2000, 2000, onX: '2,000', onY: '2,000'), dot(2000, 2000), words('1,000', 0, 1000, side: Side.left, size: 12),
    words('rent (fixed)', 1000, 520, size: 12), words('flour (variable)', 3080, 1480, size: 12),
  ], maxX: 4300, maxY: 3300, x: 'Loaves', y: 'Euro', left: 48, height: 210),
  '5.2:example0': columns('Half of the direct labour is added as overhead.', [
    column('Material', 120, '€120'), column('Direct\nlabour', 200, '€80', from: 120), column('Overhead\n50%', 240, '€40', from: 200, tint: Tint.orange), column('Manufac-\nturing cost', 240, '€240', tint: Tint.teal)], steps: true),
  '5.4:example0': plot('From 200 sales on, each further sale earns €15.', [
    area([(200, 5000), (300, 7500), (300, 6000)], tint: Tint.teal, fill: .3), area([(0, 0), (0, 3000), (200, 5000)], tint: Tint.orange, fill: .22),
    path([(0, 3000), (300, 6000)], tint: Tint.orange, label: 'cost', side: Side.right), path([(0, 0), (300, 7500)], label: 'revenue', side: Side.right),
    guide(200, 5000, onX: '200', onY: '5,000'), dot(200, 5000), words('3,000', 0, 3000, side: Side.left, size: 12), words('loss', 42, 2150, size: 12), words('profit', 276, 6180, size: 11.5),
  ], maxX: 352, maxY: 8000, x: 'Sales', y: 'Euro', left: 48, height: 230),
  '5.5:example0': bars('Buying wins only if the €1,500 really disappear.', const [
    ('Buy', 7000, '€7,000'), ('Make', 7500, '€7,500'), ('Make, €1,500\nremain anyway', 6000, '€6,000')], tints: [Tint.orange, Tint.blue, Tint.blue], names: 104, row: 36),
  '6.1:p0': Figure('Where the money for an investment comes from.', 160, graphMarks(const {
    'f': Node('Financing', 175, 18, look: Look.box, bold: true),
    'e': Node('External', 87, 72, look: Look.box, width: 110, tint: Tint.orange, fill: .13), 'i': Node('Internal', 263, 72, look: Look.box, width: 110, tint: Tint.blue, fill: .13),
    'a': Node('Equity from\ninvestors', 43, 134, look: Look.box, width: 82, size: 12), 'b': Node('Loans', 131, 134, look: Look.box, width: 82, height: 43, size: 12),
    'c': Node('Retained\nprofits', 219, 134, look: Look.box, width: 82, size: 12), 'd': Node('Sale of\nassets', 307, 134, look: Look.box, width: 82, size: 12),
  }, const [Link('f', 'e', arrow: false), Link('f', 'i', arrow: false), Link('e', 'a', arrow: false), Link('e', 'b', arrow: false), Link('i', 'c', arrow: false), Link('i', 'd', arrow: false)])),
  '6.2:example0': plot('After four years the €40,000 are back. What follows is a gain that payback does not count.', [
    area([(0, 0), (0, -40), (4, 0)], tint: Tint.orange, fill: .22), area([(4, 0), (6, 20), (6, 0)], tint: Tint.teal, fill: .3),
    path([(0, -40), (6, 20)]), dot(4, 0, label: 'payback', side: Side.aboveLeft), dot(6, 20, label: '+20,000', side: Side.aboveLeft),
    words('−40,000', 0, -40, side: Side.left, size: 12), words('4', 4, 0, side: Side.belowRight, size: 12), words('6', 6, 0, side: Side.below, size: 12),
  ], maxX: 7.4, minY: -44, maxY: 26, x: 'Years', y: 'Euro', left: 58, height: 210, under: 12),
  '6.3:example0': Figure('Money that comes later is worth less today. The sum is the net present value: €41.32.', 158, const [
    Stroke([(20, 40), (338, 40)], tint: Tint.soft, arrow: true),
    Oval(56, 40, 5, 5, tint: Tint.orange, fill: 1, line: false), Oval(178, 40, 5, 5, tint: Tint.teal, fill: 1, line: false), Oval(300, 40, 5, 5, tint: Tint.teal, fill: 1, line: false),
    Note('today', 56, 32, side: Side.above, size: 12), Note('year 1', 178, 32, side: Side.above, size: 12), Note('year 2', 300, 32, side: Side.above, size: 12),
    Note('−€1,000', 56, 48, side: Side.below, bold: true, gap: 4), Note('+€600', 178, 48, side: Side.belowRight, bold: true, gap: 4), Note('+€600', 300, 48, side: Side.belowRight, bold: true, gap: 4),
    Stroke([(178, 50), (178, 98), (104, 98)], tint: Tint.blue, arrow: true), Stroke([(300, 50), (300, 128), (104, 128)], tint: Tint.blue, arrow: true),
    Note('+€545.45', 98, 98, side: Side.left, bold: true, gap: 0), Note('+€495.87', 98, 128, side: Side.left, bold: true, gap: 0),
    Note(r'$\div$ 1.10', 142, 98, side: Side.above, size: 12, gap: 3), Note(r'$\div$ 1.21', 236, 128, side: Side.above, size: 12, gap: 3),
  ]),
  '6.4:example0': columns('With 20% less income the plan turns from a small surplus into a gap.', [
    column('Base case', 1000, '+€1,000', tint: Tint.teal), column('Stress case', -1400, '−€1,400', tint: Tint.orange)], height: 170),
  '7.1:example0': Figure('One choice from each row makes one idea. There are 3 × 2 = 6 of them.', 96, [
    const Note('Delivery', 60, 22, side: Side.left, size: 12, bold: true), const Note('Order by', 60, 74, side: Side.left, size: 12, bold: true),
    ...graphMarks(const {
      'b': Node('bicycle', 112, 22, look: Look.box, width: 90, tint: Tint.blue, fill: .25), 'w': Node('walking', 208, 22, look: Look.box, width: 90, tint: Tint.soft, fill: .08), 'v': Node('van', 304, 22, look: Look.box, width: 90, tint: Tint.soft, fill: .08),
      'a': Node('app', 136, 74, look: Look.box, width: 138, tint: Tint.soft, fill: .08), 'n': Node('website', 280, 74, look: Look.box, width: 138, tint: Tint.blue, fill: .25),
    }, const [Link('b', 'n', tint: Tint.blue, arrow: false, width: 2)]),
  ]),
  '7.2:p0': cycle('The arrows form a circle, because a test often sends the team back.', ['Understand', 'Observe', 'Define needs', 'Find ideas', 'Prototype', 'Test'], height: 200, rx: 120),
  '7.3:p0': Figure('Right: the customers. Left: how the firm works. Below: money out and money in.', 206, [
    for (final (left, top, width, height, name, tint) in const [
      (1.0, 1.0, 67.0, 140.0, 'Key\npartners', Tint.blue), (71.0, 1.0, 67.0, 68.0, 'Key\nactivities', Tint.blue), (71.0, 72.0, 67.0, 69.0, 'Key\nresources', Tint.blue),
      (141.0, 1.0, 67.0, 140.0, 'Value\npropo-\nsition', Tint.orange), (211.0, 1.0, 67.0, 68.0, 'Customer\nrelations', Tint.teal), (211.0, 72.0, 67.0, 69.0, 'Channels', Tint.teal),
      (281.0, 1.0, 68.0, 140.0, 'Customer\nsegments', Tint.teal), (1.0, 144.0, 172.0, 60.0, 'Cost structure', Tint.soft), (176.0, 144.0, 173.0, 60.0, 'Revenue streams', Tint.soft)]) ...[
      Box(left, top, width, height, tint: tint, fill: .14, radius: 4), Note(name, left + width / 2, top + height / 2, size: 12, bold: true),
    ],
  ]),
  '7.4:example0': grid('Inside the firm above, outside below.', [
    ['Strength\nexperienced developers', 'Weakness\nno tutors yet'], ['Opportunity\ndemand is growing', 'Threat\nestablished platforms']],
    columns: ['helpful', 'harmful'], rows: ['inside', 'outside'], names: 56, row: 50, size: 12, marked: {(0, 0), (1, 0)}),
  '8.2:p0': plot('The old technology is near its limit. The new one starts lower but gets further.', [
    curve((x) => 5.5 / (1 + math.exp(-1.5 * (x - 3))), 0, 8.6, tint: Tint.orange, label: 'old', side: Side.right), curve((x) => .3 + 9 / (1 + math.exp(-1.35 * (x - 6.2))), 2.6, 9.2, label: 'new', side: Side.right),
  ], maxX: 10, maxY: 10, x: 'Effort', y: 'Performance', left: 20, height: 200),
  '8.2:p1': plot('Expectations first rise too high, then fall too low, and settle in between.', [
    path([for (var i = 0; i <= 100; i++) if (i / 10 case final x) (x, 2 + 7.6 * math.exp(-math.pow((x - 2.4) / 1.05, 2)) + 3.8 / (1 + math.exp(-1.6 * (x - 6.4))))]),
    words('hype', 2.4, 9.7, side: Side.above, size: 12), words('disappointment', 4.9, 2, side: Side.below, size: 12), words('productive use', 8.6, 5.9, side: Side.above, size: 12),
  ], maxX: 10.6, maxY: 11, x: 'Time', y: 'Expectations', left: 20, height: 200),
  '8.3:example0': Figure('Testing early and cheaply leaves the money for the idea that works.', 176, [
    for (final (i, (half, count, name)) in const [(150.0, '10', 'ideas'), (106.0, '4', 'fit the market'), (70.0, '2', 'prototypes'), (44.0, '1', 'launched')].indexed) ...[
      Area([(175 - half, 2 + i * 44), (175 + half, 2 + i * 44), (175 + const [106.0, 70.0, 44.0, 36.0][i], 42 + i * 44), (175 - const [106.0, 70.0, 44.0, 36.0][i], 42 + i * 44)], tint: i == 3 ? Tint.teal : Tint.blue, fill: .2 + i * .12),
      Note('$count\n$name', 175, 22 + i * 44, size: 12, bold: true),
    ],
  ]),
  '8.4:p1': Figure('First find out why people resist. The two reasons need different help.', 112, graphMarks(const {
    'k': Node('They cannot', 66, 24, look: Look.box, width: 120, tint: Tint.orange, fill: .13), 'w': Node('They do not want to', 66, 84, look: Look.box, width: 130, tint: Tint.orange, fill: .13),
    't': Node('Training, pilot project', 268, 24, look: Look.box, width: 160, tint: Tint.teal, fill: .13), 'i': Node('Involve them, explain,\nset incentives', 268, 84, look: Look.box, width: 160, tint: Tint.teal, fill: .13),
  }, const [Link('k', 't'), Link('w', 'i')])),
  '9.1:example0': bars('One item makes up 93.5% of the value, so it gets most of the attention.', const [
    ('A  Motors', 50000, '€50,000'), ('B  Cables', 2500, '€2,500'), ('C  Screws', 1000, '€1,000')], tints: [Tint.orange, Tint.blue, Tint.soft], names: 72),
  '9.2:example0': plot('Order at 130 units. During the five days of delivery the stock falls to the safety stock of 30.', [
    area([(0, 0), (0, 30), (26, 30), (26, 0)], tint: Tint.orange, fill: .25),
    path([(0, 230), (10, 30), (10, 230), (20, 30), (20, 230), (25, 130)]),
    path([(0, 130), (26, 130)], tint: Tint.soft, width: 1.4, dashed: true), words('130', 0, 130, side: Side.left, size: 12), words('30', 0, 30, side: Side.left, size: 12),
    dot(5, 130, label: 'order', side: Side.aboveRight), dot(10, 30, tint: Tint.blue), words('safety stock', 14, 15, size: 11.5), guide(5, 130, onX: '5'), words('10', 10, 0, side: Side.below, size: 12),
  ], maxX: 28, maxY: 245, x: 'Days', y: 'Stock', height: 220),
  '9.3:example0': Figure('The slowest station decides: 45 units per hour for the whole line.', 96, [
    ...chainMarks(const [('60 / hour', 'Station 1'), ('45 / hour', 'Station 2'), ('50 / hour', 'Station 3')], tints: [Tint.blue, Tint.orange, Tint.blue]),
    const Note('bottleneck', 175, 64, side: Side.below, size: 12, bold: true, gap: 5),
  ]),
  '9.4:example0': columns('What is in stock or on its way does not have to be ordered again.', [
    column('Needed', 600, '600'), column('In stock', 500, '−100', from: 600, tint: Tint.teal), column('On order', 420, '−80', from: 500, tint: Tint.teal), column('To order', 420, '420', tint: Tint.orange)], steps: true),
  '3.4:p0': Figure('Who pays what depends on the legal form. The rules decide the exact amounts.', 136, graphMarks(const {
    'c': Node('Corporation', 78, 22, look: Look.box, width: 120, tint: Tint.blue, fill: .14, bold: true, note: 'corporation tax, trade tax', side: Side.below), 'o': Node('Owners', 280, 22, look: Look.box, width: 100, tint: Tint.teal, fill: .16, note: 'tax on distributions', side: Side.below),
    'p': Node('Partnership', 78, 96, look: Look.box, width: 120, tint: Tint.blue, fill: .14, bold: true, note: 'trade tax', side: Side.below), 'q': Node('Partners', 280, 96, look: Look.box, width: 100, tint: Tint.teal, fill: .16, note: 'income tax', side: Side.below),
  }, const [Link('c', 'o', label: 'distribution'), Link('p', 'q', label: 'profit')])),
  '5.3:example0': Figure('Each block is one equivalent unit for €12,000 : 400 = €30. A deluxe unit needs two of them.', 86, [
    for (final (i, (name, blocks, sum)) in const [('Basic', ['€30'], '= €30'), ('Deluxe', ['€30', '€30'], '= €60')].indexed) ...[
      Note(name, 88, 21 + i * 44, side: Side.left, bold: true), ...cellMarks(blocks, 96, 4 + i * 44, width: 74, height: 34, tint: i == 0 ? Tint.blue : Tint.teal, fill: .2), Note(sum, 256, 21 + i * 44, side: Side.right, bold: true)],
  ]),
  '8.1:p0': chain('An idea becomes an innovation only when it is really used.', const [('Invention', 'technical\nsolution'), ('Innovation', 'put into\npractice'), ('Imitation', 'taken over\nby others')], tints: const [Tint.blue, Tint.orange, Tint.teal]),
};

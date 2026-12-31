import '../figure.dart';
import '../figure_kinds.dart';

// Drawings for the pages of BWL and VWL that had none. `4.7:d` stands at the end of page 4.7.

const _b = Look.box;

Figure _tree(String caption, String top, List<String> parts, {double size = 12}) => tree(caption, Branch(top, [for (final part in parts) Branch(part, const [], Tint.blue, .12)], Tint.orange, .18), look: _b, size: size);

/// Two groups of short lines next to each other.
Figure _groups(String caption, List<(String, List<String>, Tint)> groups, {double gap = 14}) {
  final width = (346 - gap * (groups.length - 1)) / groups.length, most = groups.map((one) => one.$2.length).reduce((a, b) => a > b ? a : b);
  return Figure(caption, 44.0 + most * 21, [
    for (final (i, (name, lines, tint)) in groups.indexed) if (2 + i * (width + gap) case final x) ...[
      Box(x, 2, width, 38.0 + most * 21, tint: tint, fill: .1), Note(name, x + width / 2, 18, bold: true, size: 13),
      for (final (n, line) in lines.indexed) Note(line, x + width / 2, 42 + n * 21, size: 12),
    ],
  ]);
}

final Map<String, Figure> extraBwlFigures = {
  '1.16:d': tree('The five start-ups come from two countries.', const Branch('worldwide', [
    Branch('USA', [Branch('Snapchat'), Branch('Pinterest'), Branch('DoorDash')], Tint.blue, .14), Branch('China', [Branch('Xiaomi'), Branch('ByteDance')], Tint.teal, .16)], Tint.orange, .18), look: _b, size: 11),
  '1.17:d': _groups('The slides sort the examples by place.', const [('worldwide', ['Snapchat', 'Pinterest', 'DoorDash'], Tint.blue), ('region', ['Semalytix', 'Limoment', 'priority'], Tint.orange)]),
  '1.18:d': _groups('What the firms do and who owns them are two different questions.', const [('What?', ['manufacturing', 'information technology', 'mix of industries'], Tint.blue), ('Who?', ['family firms', 'run by the owner', 'world market leaders'], Tint.orange)]),
  '1.32:d': _groups('Left: what helps. Right: what is missing when a start-up fails.', const [('success', ['willing to perform', 'contacts', 'creative talent', 'organisation', 'takes risks'], Tint.teal), ('failure: lack of', ['motivation', 'focus on goals', 'expert knowledge', 'entrepreneurial thinking'], Tint.orange)]),
  '2.4:d': chain('New technology starts the change in the economy and in society.', const [('technology', 'progress'), ('change', 'can be disruptive'), ('growth', 'of the economy')], tints: const [Tint.orange, Tint.blue, Tint.teal]),
  '3.4:d': chain('The choice is made at the start. It can be changed later.', const [('founding', 'first choice'), ('new conditions', 'inside or outside'), ('conversion', 'other legal form')], tints: const [Tint.orange, Tint.soft, Tint.blue], size: 12),
  '3.8:d': grid('The three short names and what they mean.', const [['registered cooperative'], ['mutual insurance association'], ['example of a foreign legal form']], rows: const ['eG', 'VVaG', 'Ltd.'], names: 56, row: 32),
  '3.10:d': grid('The eight criteria, sorted by three questions.', const [['management, co-determination'], ['liability, duties to publish'], ['profit, financing, taxes, costs']], rows: const ['Who decides?', 'What duties?', 'What about money?'], names: 122, row: 34, size: 12),
  '3.13:d': chain('Each step of the calculation can differ with the legal form.', const [('income', ''), ('− allowance', ''), ('· tax rate', ''), ('= tax', '')], size: 11.5, tints: const [Tint.soft, Tint.blue, Tint.blue, Tint.orange]),
  '3.15:d': _groups('One word, two meanings.', const [('narrow sense', ['describes', 'the taxes that exist'], Tint.blue), ('wide sense', ['demands', 'that all taxes fit'], Tint.orange)]),
  '3.19:d': Figure('Taxes flow to the state, and the state pays for tasks that serve everybody.', 112, graphMarks(const {
    't': Node('taxes', 40, 54, look: _b, width: 64), 's': Node('state', 140, 54, look: _b, width: 64, height: 36, tint: Tint.orange, fill: .18), 'a': Node('education, research', 278, 16, look: _b, width: 136, tint: Tint.blue, fill: .12),
    'b': Node('health, security', 278, 54, look: _b, width: 136, tint: Tint.blue, fill: .12), 'c': Node('traffic, housing', 278, 92, look: _b, width: 136, tint: Tint.blue, fill: .12),
  }, const [Link('t', 's'), Link('s', 'a'), Link('s', 'b'), Link('s', 'c')])),
  '3.20:d': _groups('Some money pays for services, some for duties from the past.', const [('services', ['protection by law', 'municipalities', 'foreign affairs'], Tint.blue), ('payments', ['pension insurance', 'repaying debts', 'interest'], Tint.orange)]),
  '3.21:d': tree('The question is what you get for the money.', const Branch('public charges', [Branch('fees', [Branch('a single service')], Tint.blue, .14), Branch('contributions', [Branch('a lasting advantage')], Tint.teal, .16), Branch('taxes', [Branch('nothing direct')], Tint.orange, .16)], Tint.soft, .14), look: _b, size: 10.5),
  '4.6:d': cycle('Control is a circle: a deviation leads to an adjustment, and then the comparison starts again.', const ['plan', 'compare', 'analyse', 'adjust']),
  '4.9:d': chain('The planned activity and the cost of one hour give the budget.', const [('100 h', 'planned activity'), ('· €8', 'cost per hour'), ('= €800', 'budget')], tints: const [Tint.blue, Tint.blue, Tint.orange]),
  '4.29:d': bars('Of 100 chairs 80 are sold. The other 20 are an increase of the stock.', const [('made', 100, '100'), ('sold', 80, '80'), ('in stock', 20, '20')], names: 66, tints: const [Tint.soft, Tint.blue, Tint.teal]),
  '4.33:d': grid('Look at both sides of the balance sheet.', const [['grows', 'grows'], ['shrinks', 'shrinks'], ['stays', 'stays']], columns: const ['assets', 'capital'], rows: const ['extension', 'reduction', 'exchange'], names: 78, row: 30),
  '5.4:d': _tree('Internal accounting gives its numbers only to people inside the company.', 'internal accounting', const ['supervisors', 'board', 'managers', 'employees'], size: 11.5),
  '5.5:d': _groups('Costs are what is used up. Output is what is created.', const [('costs', ['wood', 'wages', 'electricity'], Tint.orange), ('output', ['chairs sold', 'chairs in stock'], Tint.teal)]),
  '5.13:d': tree('Interest is counted for both kinds of capital.', const Branch('capital needed', [Branch('debt', [Branch('interest is paid')], Tint.blue, .14), Branch('equity', [Branch('interest is assumed')], Tint.orange, .16)], Tint.soft, .14), look: _b),
  '5.24:d': bars('Sales per year in million euros.', const [('Melitta', 2300, '2,300'), ('Cofresco', 285, '285')], names: 66, tints: const [Tint.blue, Tint.orange]),
  '5.25:d': grid('Invented numbers: each row splits one kind of cost between the cost centres.', const [['area', '60', '30', '10'], ['staff', '20', '50', '30']], columns: const ['key', 'plant', 'sales', 'office'], rows: const ['rent 100', 'canteen 100'], names: 82, row: 32),
  '5.27:d': Figure('Both products need the same assembly. Only the separate steps show the difference in support.', 82, const [
    Note('A', 14, 19, bold: true), Note('B', 14, 57, bold: true), Box(30, 4, 120, 30, tint: Tint.blue, fill: .16), Note('assembly', 90, 19, size: 12), Box(153, 4, 58, 30, tint: Tint.orange, fill: .2), Note('support', 182, 19, size: 12),
    Box(30, 42, 120, 30, tint: Tint.blue, fill: .16), Note('assembly', 90, 57, size: 12), Box(153, 42, 180, 30, tint: Tint.orange, fill: .2), Note('support', 243, 57, size: 12),
  ]),
  '5.34:d': grid('The rent is the same in both places, so it does not count. Invented numbers.', const [['500', '500', 'no'], ['200', '350', 'yes']], columns: const ['place A', 'place B', 'relevant'], rows: const ['rent', 'transport'], names: 74, row: 32, marked: const {(1, 2)}),
  '1.10:d': timeline('From the first farms to the first taxes.', const [(.12, '8000 BC', 'farming,\nclay tokens'), (.55, '5000 BC', 'farming in\nthe north'), (.88, '4000 BC', 'cities\nand taxes')], tints: const [Tint.orange, Tint.blue, Tint.teal]),
  '1.11:d': timeline('From writing to a book about the household.', const [(.1, '3500 BC', 'cuneiform\nwriting'), (.42, '700 BC', 'money\nof gold'), (.68, '450 BC', 'Roman\nlaw'), (.92, '380 BC', 'Xenophon')]),
  '1.12:d': timeline('Double-entry bookkeeping is older than the first textbook about it.', const [(.12, '1340', 'Genoa: first\nevidence'), (.72, '1494', 'Pacioli:\ntextbook')], tints: const [Tint.orange, Tint.blue]),
  '1.21:d': _tree('A cross-cutting topic belongs to both subjects.', 'Entrepreneurship', const ['economics (VWL)', 'business (BWL)']),
  '1.22:d': grid('One word, two meanings.', const [['founding with an innovation'], ['founding and running any business']], rows: const ['narrow', 'broad'], names: 56, row: 32, marked: const {(0, 0)}),
  '1.28:d': tree('All five kinds are new combinations of factors.', const Branch('new', [Branch('products', [], Tint.blue, .12), Branch('methods', [], Tint.blue, .12), Branch('markets', [], Tint.blue, .12), Branch('organisation', [], Tint.blue, .12), Branch('procurement', [], Tint.blue, .12)], Tint.orange, .18), look: _b, size: 10.5),
  '1.29:d': cycle('The process never stops. Each new structure becomes the old one.', const ['old structure', 'innovation', 'new structure'], height: 160, rx: 110),
  '1.31:d': _tree('Three marks of successful entrepreneurs.', 'personality', const ['wants to succeed', '“I drive it”', 'calculated risk']),
  '1.34:d': _tree('Three groups of questions before founding.', 'before founding', const ['profit and growth', 'sustainable?', 'resources']),
  '2.3:d': bars('Years from the idea to the finished product.', const [('Radio', 35, '35'), ('X-rays', 18, '18'), ('Vacuum tube', 33, '33'), ('Electric motor', 65, '65'), ('Polystyrene', 96, '96')], names: 88, row: 28),
  '2.5:d': chain('What counts is that many people use the new thing.', const [('invention', 'one moment'), ('adoption', 'many people'), ('big change', 'far-reaching')], size: 11, tints: const [Tint.soft, Tint.orange, Tint.teal]),
  '3.6:d': grid('Who is liable, and with what?', const [['owners', 'also private assets'], ['the legal person', 'only company assets']], rows: const ['partnership', 'corporation'], columns: const ['liable', 'with'], names: 78, row: 34, size: 11.5, marked: const {(0, 1)}),
  '3.16:d': _groups('Two questions about every tax system.', const [('fairness', ['Who carries', 'the burden?'], Tint.blue), ('efficiency', ['What happens to', 'the economy?'], Tint.orange)]),
  '3.25:d': tree('Four kinds of taxes by the receiver.', const Branch('taxes', [Branch('joint', [], Tint.blue, .12), Branch('federal', [], Tint.blue, .12), Branch('states', [], Tint.blue, .12), Branch('municipal', [], Tint.blue, .12)], Tint.orange, .18), look: _b, size: 11.5),
  '3.29:d': plot('The marginal rate is the slope at one point: the tax on one more euro.', [curve((x) => .06 * x * x, 0, 10), path(const [(4.4, .6), (9.6, 5.6)], tint: Tint.orange), dot(7, 2.94)], maxX: 11, maxY: 6.6, height: 150, x: 'tax base', y: 'tax'),
  '3.30:d': plot('With an allowance the tax begins at zero. With an exemption limit it jumps.', [path(const [(0, 0), (4, 0), (10, 2.4)], tint: Tint.teal), path(const [(4, 1.6), (10, 4)], tint: Tint.orange), path(const [(4, 0), (4, 1.6)], tint: Tint.orange, dashed: true), words('exemption limit', 5.4, 3.6), words('allowance', 9, .6)], maxX: 11, maxY: 4.8, height: 150, x: 'tax base', y: 'tax'),
  '3.33:d': chain('Three factors are multiplied. A municipal rate of 480% gives 16.8%.', const [('trade earnings', ''), ('× 3.5%', ''), ('× 480%', '')], size: 11.5, arrows: false, tints: const [Tint.soft, Tint.blue, Tint.orange]),
  '3.34:d': columns('The rate of the corporation tax falls by one point a year.', const [(label: '2027', from: 0, to: 15, text: '15%', tint: Tint.blue), (label: '2028', from: 0, to: 14, text: '14%', tint: Tint.blue), (label: '2029', from: 0, to: 13, text: '13%', tint: Tint.blue), (label: '2030', from: 0, to: 12, text: '12%', tint: Tint.blue), (label: '2031', from: 0, to: 11, text: '11%', tint: Tint.blue), (label: '2032', from: 0, to: 10, text: '10%', tint: Tint.orange)], height: 150),
  '6.12:d': grid('Who typically uses each form?', const [['small and medium-sized companies'], ['large companies']], rows: const ['loan', 'bond'], names: 40, row: 32),
  '6.19:d': _groups('Two different questions about time.', const [('How long?', ['short-term', 'medium-term', 'long-term'], Tint.blue), ('When?', ['at founding', 'ongoing'], Tint.orange)]),
  '6.25:d': columns('Income minus expenses in thousands of euros for each year.', const [(label: 'year 1', from: 0, to: 15, text: '15', tint: Tint.teal), (label: 'year 2', from: 0, to: 16.5, text: '16.5', tint: Tint.teal), (label: 'year 3', from: 0, to: 18, text: '18', tint: Tint.teal), (label: 'year 4', from: 0, to: 19.5, text: '19.5', tint: Tint.teal)], height: 140),
  '7.5:d': _groups('What is allowed during the session?', const [('yes', ['wild ideas', 'many ideas', 'build on others'], Tint.teal), ('no', ['criticism', 'evaluation'], Tint.orange)]),
  '7.12:d': chain('The many combinations are reduced step by step.', const [('all', 'combinations'), ('knockout rules', 'fewer'), ('weights', 'the best')], size: 11.5, tints: const [Tint.soft, Tint.blue, Tint.orange]),
  '7.16:d': tree('People from different disciplines work on one question of the user.', const Branch('user', [Branch('technology', [], Tint.blue, .12), Branch('business', [], Tint.blue, .12), Branch('design', [], Tint.blue, .12)], Tint.orange, .18), look: _b),
  '7.19:d': _tree('The same idea is told in three ways.', 'business idea', const ['investors', 'employees', 'friends, family']),
  '8.4:d': _groups('The seven reasons, sorted by who has them.', const [('company', ['survival', 'differentiation', 'profitability'], Tint.blue), ('surroundings', ['technology', 'scarce resources', 'economy', 'society'], Tint.orange)]),
  '8.13:d': _groups('An innovation has two sides.', const [('positive', ['higher GDP', 'more products', 'better medicine'], Tint.teal), ('negative', ['not for everyone', 'pollution', 'resistant germs'], Tint.orange)]),
  '8.26:d': _tree('Three reasons for not wanting.', 'not wanting', const ['world view', 'facts', 'power politics']),
  '8.29:d': chain('Being early helps, and a barrier keeps the others out.', const [('segment', 'the market'), ('enter early', 'with arguments'), ('barrier', 'for others')], tints: const [Tint.blue, Tint.orange, Tint.teal]),
  '8.31:d': _groups('Two internal causes of failure.', const [('organisation', ['many levels', 'too specialised', 'no cooperation'], Tint.blue), ('staff', ['no awareness', 'cannot take part'], Tint.orange)]),
  '8.32:d': _groups('Two more causes of failure.', const [('planning', ['no clear strategy', 'wrong time', 'little controlling'], Tint.blue), ('environment', ['poor analysis', 'law not known'], Tint.orange)]),
  '9.4:d': Figure('The two kinds of goals pull in different directions.', 58, graphMarks(const {'a': Node('low costs', 80, 28, look: _b, width: 100, tint: Tint.blue, fill: .14), 'b': Node('good quality', 270, 28, look: _b, width: 104, tint: Tint.orange, fill: .16)}, const [Link('a', 'b', arrow: false, dashed: true)])),
  '9.10:d': _groups('What do we get, and under which conditions?', const [('products', ['range', 'quality', 'service', 'R&D skills'], Tint.blue), ('conditions', ['price level', 'payment', 'guarantee'], Tint.orange)]),
  '9.11:d': _groups('Look at the production and at the whole company.', const [('production', ['capacity', 'flexibility', 'quality', 'deadlines'], Tint.blue), ('company', ['reliability', 'location', 'market position', 'finances'], Tint.orange)]),
  '9.13:d': _groups('Three kinds of goals of logistics.', const [('cost', ['logistics costs', 'tied-up capital'], Tint.blue), ('time', ['lead times', 'right dates'], Tint.orange), ('result', ['right place', 'right condition'], Tint.teal)]),
  '9.17:d': chain('Large parts travel by road and river to the final assembly.', const [('part', 'lorry'), ('part', 'river ship'), ('aircraft', 'runway')], tints: const [Tint.blue, Tint.blue, Tint.orange]),
};

final Map<String, Figure> extraVwlFigures = {
  '2.5:d': chain('Three things are needed before goods can be divided.', const [('needs', 'who wants it?'), ('property', 'who owns it?'), ('rules', 'who decides?')], tints: const [Tint.blue, Tint.teal, Tint.orange]),
  '2.6:d': _tree('The rights on the slide, in four groups.', 'rights', const ['property', 'participation', 'equality', 'security'], size: 11.5),
  '2.11:d': chain('The rule of the past is simply carried on.', const [('past', 'rule'), ('present', 'same rule'), ('future', 'same rule')], tints: const [Tint.orange, Tint.orange, Tint.orange]),
  '2.12:d': Figure('Before the draw all have the same chance. After it only one has the good.', 60, [
    ...dotMarks(24, 20, 5, step: 24), const Stroke([(146, 20), (204, 20)], arrow: true), ...dotMarks(230, 20, 5, step: 24, tint: Tint.soft, marked: const {3}), const Note('equal chances', 72, 36, side: Side.below, size: 12), const Note('unequal result', 278, 36, side: Side.below, size: 12),
  ]),
  '2.14:d': _groups('Two ways to decide who gets the good.', const [('force', ['the stronger one wins', 'the weak get nothing'], Tint.orange), ('market', ['the price clears it', 'everyone decides freely'], Tint.teal)]),
  '2.17:d': grid('The five features and what they mean.', const [['nobody has market power'], ['everyone seeks the best result'], ['everyone knows all prices'], ['everyone may join'], ['all goods are the same']], rows: const ['many participants', 'rational', 'full information', 'free entry', 'homogeneous'], names: 116, row: 30, size: 12),
  '2.19:d': _groups('Kant: what has a price can be replaced. What has a dignity cannot.', const [('price', ['can be replaced', 'by something equal'], Tint.blue), ('dignity', ['cannot be replaced', 'has no price'], Tint.orange)]),
  '5.4:d': grid('It is best when both bring different things.', const [['no snacks', 'good evening'], ['good evening', 'no drinks']], columns: const ['drinks', 'snacks'], rows: const ['drinks', 'snacks'], names: 60, row: 34, marked: const {(0, 1), (1, 0)}),
  '5.33:d': grid('Both drivers must choose the same side. The rule fixes which one.', const [['crash', 'safe'], ['safe', 'crash']].reversed.toList(), columns: const ['left', 'right'], rows: const ['left', 'right'], names: 50, row: 34, marked: const {(0, 0), (1, 1)}),
  '5.34:d': plot('Less oil means a higher price. The OPEC keeps the quantity small.', [path(const [(0, 5), (6, .5)]), words('demand', 3.4, 3.4), guide(2, 3.5, onX: 'agreed', onY: 'high'), guide(4.7, 1.475, onX: 'without', onY: 'low'), dot(2, 3.5, tint: Tint.teal), dot(4.7, 1.475, tint: Tint.orange)], maxX: 7, maxY: 5.4, height: 170, x: 'quantity', y: 'price'),
  '5.35:d': Figure('One total amount is divided between the countries. Invented shares.', 62, const [
    Box(20, 4, 130, 30, tint: Tint.blue, fill: .18, radius: 2), Box(152, 4, 96, 30, tint: Tint.teal, fill: .18, radius: 2), Box(250, 4, 80, 30, tint: Tint.orange, fill: .2, radius: 2), Note('country A', 85, 19, size: 12), Note('country B', 200, 19, size: 12), Note('country C', 290, 19, size: 12), Note('total quota', 175, 38, side: Side.below, size: 12),
  ]),
  '6.23:d': cycle('Each step influences the next one.', const ['premium', 'who joins', 'damage', 'costs']),
  '7.2:d': _groups('Keep both apart when you look at a picture about distribution.', const [('figures', ['what is', 'can be checked'], Tint.blue), ('feeling', ['what is fair', 'differs by person'], Tint.orange)]),
};

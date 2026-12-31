import '../figure.dart';
import '../figure_kinds.dart';

/// A small table: its name, its columns and its rows. [marked] are orange cells, [gone] are rows that disappear.
List<Mark> _table(String name, List<String> columns, List<List<String>> rows, double left, double top, {double width = 56, Set<(int, int)> marked = const {}, Set<int> gone = const {}}) => [
  Note(name, left, top + 7, side: Side.right, bold: true, gap: 0),
  for (final (c, text) in columns.indexed) Note(text, left + c * (width + 3) + width / 2, top + 25, size: 11.5),
  for (final (r, cells) in rows.indexed) ...cellMarks(cells, left, top + 36 + r * 27, width: width, height: 24, tint: gone.contains(r) ? Tint.soft : Tint.blue, fill: gone.contains(r) ? 0 : .12,
    marked: {for (final (row, c) in marked) if (row == r) c}, size: 12),
];

/// Further drawings of Databases, in the order of the lessons.
final Map<String, Figure> moreDatabaseFigures = {
  '1.1:atomic': Figure('If the computer stops between the two operations, the DBMS goes back to the start. Half a transfer never remains.', 116, graphMarks(const {
    's': Node('A 100\nB 20', 40, 34, look: Look.box, width: 74, height: 48, tint: Tint.blue, fill: .14), 'm': Node('A 50\nB 20', 175, 34, look: Look.box, width: 74, height: 48, tint: Tint.orange, fill: .18), 'e': Node('A 50\nB 70', 310, 34, look: Look.box, width: 74, height: 48, tint: Tint.blue, fill: .14),
  }, const [Link('s', 'm', label: '−50'), Link('m', 'e', label: '+50')]) + const [Stroke([(175, 60), (175, 92), (40, 92), (40, 62)], tint: Tint.orange, arrow: true, dashed: true), Note('error: undo', 107, 94, side: Side.below, size: 12)]),
  '1.2:broken': Figure('Team 2 is deleted. Now the value 2 in Player points to nothing, so the DBMS refuses this.', 104, [
    ..._table('Player', const ['name', 'team'], const [['Ada', '1'], ['Ben', '2']], 10, 2, marked: const {(1, 1)}), ..._table('Team', const ['team', 'city'], const [['1', 'Kiel'], ['2', 'Jena']], 222, 2, gone: const {1}),
    const Stroke([(130, 50), (218, 50)], arrow: true), const Stroke([(130, 77), (218, 77)], tint: Tint.orange, arrow: true, dashed: true),
  ]),
  '1.3:pairs': Figure('Each arrow is one relationship between two entities. All arrows together are the relationship set.', 126, mappingMarks(const ['Ada', 'Ben', 'Cem'], const ['Maths', 'Art', 'Music'], const [(0, 0), (0, 1), (1, 1), (2, 2)],
    left: 60, width: 230, top: 20, height: 104, fromName: 'students', toName: 'courses', rx: 36, reach: 26)),
  '1.4:decide': Figure('One question decides about the symbol of a noun.', 120, [
    const Box(75, 2, 200, 34, tint: Tint.soft, fill: .08), const Note('Does it have own properties?', 175, 19), const Stroke([(130, 38), (90, 76)], arrow: true), const Stroke([(220, 38), (260, 76)], arrow: true),
    const Note('yes', 100, 54, side: Side.left, size: 12), const Note('no', 250, 54, side: Side.right, size: 12), const Box(25, 80, 120, 36, tint: Tint.blue, fill: .14), const Note('entity set', 85, 98), const Oval(265, 98, 62, 19, tint: Tint.orange, fill: .16), const Note('attribute', 265, 98),
  ]),
  '2.1:allowed': Figure('The range `[1..3]`: every student has at least one and at most three partners.', 122, [
    for (final (r, (n, text)) in const [(0, 'too few'), (2, 'allowed'), (4, 'too many')].indexed) if (20.0 + r * 42 case final y) ...[
      Box(4, y - 15, 76, 30, tint: r == 1 ? Tint.blue : Tint.orange, fill: .14), Note('student', 42, y), if (n > 0) Stroke([(84, y), (112, y)], arrow: true), ...dotMarks(126, y, n, step: 24, tint: r == 1 ? Tint.blue : Tint.orange), Note(text, 250, y, side: Side.right, gap: 0, bold: r == 1),
    ],
  ]),
  '2.1:steps': tree('Two animals with three persons each: at most 2 · 3 = 6 persons. If the persons are shared, there are fewer.', const Branch('zoo', [
    Branch('cat', [Branch('1', [], Tint.blue), Branch('2', [], Tint.blue), Branch('3', [], Tint.blue)], Tint.orange, .16), Branch('dog', [Branch('4', [], Tint.blue), Branch('5', [], Tint.blue), Branch('6', [], Tint.blue)], Tint.orange, .16)])),
  '2.2:seats': Figure('Seat 2 exists in both halls. Only hall and number together name one seat.', 92, [
    for (final (i, name) in const ['Hall Red', 'Hall Blue'].indexed) ...[Box(6 + i * 176.0, 2, 162, 86, tint: Tint.soft, fill: .06), Note(name, 87 + i * 176.0, 20, bold: true), ...cellMarks(const ['1', '2', '3'], 24 + i * 176.0, 44, width: 40, marked: const {1})],
  ]),
  '2.3:repeated': Figure('One common relation: the floor of the hall Red is stored once for each seat.', 126, _table('HallSeat', const ['name', 'number', 'floor', 'row'], const [['Red', '1', '2', 'A'], ['Red', '2', '2', 'A'], ['Red', '3', '2', 'B']], 22, 2, width: 73, marked: const {(0, 2), (1, 2), (2, 2)})),
  '3.1:product': Figure(r'Each row on the left meets each row on the right: $2\cdot 3=6$ rows.', 118, mappingMarks(const ['row 1', 'row 2'], const ['row A', 'row B', 'row C'], const [(0, 0), (0, 1), (0, 2), (1, 0), (1, 1), (1, 2)], left: 60, width: 230, top: 18, height: 98, fromName: 'Person', toName: 'Film', rx: 38, reach: 27)),
  '3.1:sets': Figure('The coloured part is the result.', 86, [
    ...pairMarks(58, 34, r'$R\cup S$', left: true, middle: true, right: true, a: 'R', b: 'S', scale: .85), ...pairMarks(175, 34, r'$R\cap S$', middle: true, a: 'R', b: 'S', scale: .85), ...pairMarks(292, 34, r'$R-S$', left: true, a: 'R', b: 'S', scale: .85),
  ]),
  '3.1:inside': Figure(r'The expression $\pi_{\text{title}}(\sigma_{\text{minutes}\ge 90}(\text{Film}))$ is read from the inside, here from the bottom to the top.', 144, const [
    Box(60, 2, 90, 34, tint: Tint.orange, fill: .16), Note(r'$\pi$', 105, 19, size: 16), Note('only the titles', 166, 19, side: Side.right, gap: 0), Box(60, 54, 90, 34, tint: Tint.blue, fill: .14), Note(r'$\sigma$', 105, 71, size: 16), Note('from 90 minutes on', 166, 71, side: Side.right, gap: 0),
    Box(60, 106, 90, 34, tint: Tint.soft, fill: .1), Note('Film', 105, 123), Note('all films', 166, 123, side: Side.right, gap: 0), Stroke([(105, 104), (105, 91)], arrow: true), Stroke([(105, 52), (105, 39)], arrow: true),
  ]),
  '3.2:names': Figure('Two different persons have the name Ada. Without the key only one row of them is left.', 128, [
    ..._table('Person', const ['personID', 'name'], const [['1', 'Ada'], ['2', 'Ben'], ['3', 'Ada']], 14, 2, marked: const {(0, 1), (2, 1)}), ..._table('only name', const ['name'], const [['Ada'], ['Ben']], 250, 2, marked: const {(0, 0)}), const Stroke([(142, 77), (240, 77)], arrow: true), const Note('projection', 191, 74, side: Side.above, size: 12),
  ]),
  '3.2:twoSteps': ladder('Each step works only with the rows that the step before has left.', const [('all films', '90, 75 and 120 minutes'), ('shortest film', '75 minutes'), ('its ratings', '3, 5 and 4'), ('best rating', '5')], step: 46, tints: const [Tint.soft, Tint.blue, Tint.blue, Tint.orange]),
  '3.3:phones': Figure('Ada has two phone numbers. In the separate relation each number gets its own row.', 104, [
    ..._table('Student', const ['matrNr', 'name'], const [['7', 'Ada'], ['8', 'Ben']], 10, 2), ..._table('Phone', const ['matrNr', 'phone'], const [['7', '555-1'], ['7', '555-2']], 222, 2, marked: const {(0, 0), (1, 0)}),
    const Stroke([(218, 50), (132, 50)], arrow: true), const Stroke([(218, 77), (132, 53)], arrow: true),
  ]),
  '3.4:clauses': ladder('The DBMS works in this order. So `WHERE` cannot know a group yet.', const [('FROM', 'take and connect the tables'), ('WHERE', 'remove single rows'), ('GROUP BY', 'form groups'), ('HAVING', 'remove whole groups'), ('SELECT', 'show the columns')], box: 100, step: 44, tints: const [Tint.soft, Tint.blue, Tint.teal, Tint.blue, Tint.orange]),
  '4.1:combined': Figure('The key is ship and minute together. IDA may occur twice and 5 may occur twice, but not the same pair.', 154, [
    ..._table('Departure', const ['ship', 'minute'], const [['IDA', '5'], ['IDA', '9'], ['LEO', '5'], ['IDA', '5']], 40, 2, width: 70, marked: const {(3, 0), (3, 1)}), for (var r = 0; r < 4; r++) Note(r < 3 ? 'accepted' : 'refused', 200, 50 + r * 27.0, side: Side.right, gap: 0, bold: r == 3),
  ]),
  '4.1:both': Figure('Codes with X or with Y are allowed. Only the middle, X and Y together, is forbidden.', 104, const [
    Overlap([Oval(140, 50, 80, 46), Oval(210, 50, 80, 46)], tint: Tint.orange, fill: .3), Oval(140, 50, 80, 46, tint: Tint.blue), Oval(210, 50, 80, 46, tint: Tint.blue), Note('with X', 92, 50), Note('with Y', 258, 50), Note('refused', 175, 50, bold: true),
  ]),
  '4.2:brackets': Figure('Left without brackets: `AND` comes first. Right with brackets around the alternatives.', 168, [
    ...treeMarks(const Branch('OR', [Branch('a', [], Tint.blue), Branch('AND', [Branch('b', [], Tint.blue), Branch('c', [], Tint.blue)])]), left: 0, right: 165, top: 22, level: 48), ...treeMarks(const Branch('AND', [Branch('OR', [Branch('a', [], Tint.blue), Branch('b', [], Tint.blue)]), Branch('c', [], Tint.blue)]), left: 185, right: 350, top: 22, level: 48),
    const Note('a OR b AND c', 82, 146, side: Side.below, size: 12, gap: 0), const Note('(a OR b) AND c', 268, 146, side: Side.below, size: 12, gap: 0),
  ]),
  '4.3:deleted': Figure('`DELETE` with the condition line = 3: only the orange rows are removed.', 154, [
    ..._table('Ship', const ['ship', 'line'], const [['IDA', '1'], ['LEO', '3'], ['MIA', '2'], ['TOM', '3']], 10, 2, marked: const {(1, 0), (1, 1), (3, 0), (3, 1)}), ..._table('Ship', const ['ship', 'line'], const [['IDA', '1'], ['MIA', '2']], 222, 2), const Stroke([(138, 77), (212, 77)], arrow: true), const Note('DELETE', 175, 74, side: Side.above, size: 12),
  ]),
  '4.4:meetings': logicTable('Rows of a in the lines, rows of b in the columns. Only one of the nine pairs is a trip on the same ship.', const ['a / b', 'IDA 5', 'IDA 9', 'LEO 7'], const ['IDA 5 itself trip other ship', 'IDA 9 too early itself other ship', 'LEO 7 other ship other ship itself'], tints: const {(0, 2): Tint.orange}),
  '4.4:times': Figure('The traveller may be ready in the minute of the departure. The arrival must be later.', 84, const [
    Stroke([(10, 40), (340, 40)], tint: Tint.soft, arrow: true), Oval(80, 40, 5, 5, tint: Tint.soft, fill: 1, line: false), Oval(170, 40, 5, 5, tint: Tint.blue, fill: 1, line: false), Oval(280, 40, 5, 5, tint: Tint.orange, fill: 1, line: false),
    Note('ready', 80, 32, side: Side.above), Note('departure', 170, 32, side: Side.above), Note('arrival', 280, 32, side: Side.above), Note('minute 5', 80, 48, side: Side.below, size: 12), Note('minute 8', 170, 48, side: Side.below, size: 12), Note('minute 20', 280, 48, side: Side.below, size: 12),
  ]),
};

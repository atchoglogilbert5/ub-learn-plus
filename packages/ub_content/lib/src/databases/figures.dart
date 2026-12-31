import '../figure.dart';
import '../figure_kinds.dart';

/// A small table: its name, the column names in the first row, and the coloured cells by row and column.
List<Mark> _table(double left, double top, String name, List<double> widths, List<List<String>> rows, {Set<(int, int)> good = const {}, Set<(int, int)> bad = const {}}) {
  double at(int column) => left + widths.take(column).fold(0.0, (sum, width) => sum + width + 2);
  return [
    if (name.isNotEmpty) Note(name, left, top + 8, side: Side.right, size: 12, gap: 0, bold: true),
    for (final (r, cells) in rows.indexed) for (final (c, text) in cells.indexed) if (top + (name.isEmpty ? 0 : 20) + r * 24.0 case final y) ...[
      Box(at(c), y, widths[c], 22, tint: good.contains((r, c)) ? Tint.teal : bad.contains((r, c)) ? Tint.orange : Tint.soft, fill: good.contains((r, c)) || bad.contains((r, c)) ? .22 : r == 0 ? .2 : .04, radius: 3),
      Note(text, at(c) + widths[c] / 2, y + 11, size: 12, bold: r == 0),
    ],
  ];
}

Set<(int, int)> _cells(Iterable<int> rows, Iterable<int> columns) => {for (final r in rows) for (final c in columns) (r, c)};

const _films = [['title', 'minutes'], ['Dust', '95'], ['Rain', '50'], ['Fog', '140'], ['Ice', '28'], ['Storm', '140'], ['Snow', '80']];

/// The trips of some ships on one time axis: name, start and end.
List<Mark> _trips(List<(String, double, double)> trips, {double? latest}) {
  double at(double minute) => 74 + minute * 4.3;
  final bottom = 8 + trips.length * 30.0;
  return [
    ...scaleMarks(at, bottom, const [0, 10, 20, 30, 40, 50], left: 70, right: 320), Note('min', 322, bottom, side: Side.right, size: 12, gap: 3),
    if (latest != null) Stroke([(at(latest), 2), (at(latest), bottom)], tint: Tint.orange, dashed: true),
    for (final (i, (ship, from, to)) in trips.indexed) if (18 + i * 30.0 case final y) ...[
      Note(ship, 66, y, side: Side.left, size: 12, gap: 0), Stroke([(at(from) + 6, y), (at(to) - 6, y)], tint: Tint.blue, width: 2.4, arrow: true),
      Oval(at(from), y, 4.5, 4.5, tint: Tint.blue, fill: 1, line: false), Oval(at(to), y, 4.5, 4.5, tint: Tint.teal, fill: 1, line: false),
    ],
  ];
}

/// The drawings of Database and Information Systems, by the block behind which they stand.
final Map<String, Figure> databasesFigures = {
  '1.1:t2': chain(r'Access rights.', [(r'User', ''), (r'Permission', ''), (r'Allowed rows', '')], size: 11),
  '1.1:t3': chain(r'Heterogeneity.', [(r'Two date formats', ''), (r'One format', '')], size: 11),
  '1.1:t6': chain(r'Schema.', [(r'Age', ''), (r'Integer', ''), (r'0 or above', '')], size: 11),
  '1.1:t7': chain(r'Instance.', [(r'Same columns', ''), (r'New rows', '')], size: 11),
  '1.1:t8': chain(r'Data definition language.', [(r'CREATE', ''), (r'Table structure', '')], size: 11),
  '1.1:t10': chain(r'Design phases.', [(r'Requirements', ''), (r'Concepts', ''), (r'Tables', '')], size: 11),
  '1.1:t12': chain(r'ACID.', [(r'Begin', ''), (r'All changes', ''), (r'Commit', '')], size: 11),
  '1.2:t0': chain(r'Query language.', [(r'Table', ''), (r'SELECT', ''), (r'Result', '')], size: 11),
  '1.3:t0': chain(r'Entity.', [(r'Customer 17', ''), (r'One object', '')], size: 11),
  '1.3:t2': chain(r'Attribute.', [(r'Customer', ''), (r'Name', '')], size: 11),
  '1.3:t3': chain(r'Relationship set.', [(r'Customer', ''), (r'Buys', ''), (r'Article', '')], size: 11),
  '1.3:t4': chain(r'Key.', [(r'Same name', ''), (r'Different IDs', '')], size: 11),
  '1.4:t0': chain(r'Requirements analysis.', [(r'User statement', ''), (r'Required facts', '')], size: 11),
  '1.4:t1': chain(r'Conceptual modelling.', [(r'Nouns', ''), (r'Entity sets', '')], size: 11),
  '2.1:t0': chain(r'Cardinality.', [(r'[0..1]', ''), (r'Optional', ''), (r'At most one', '')], size: 11),
  '2.1:t1': chain(r'Specialisation.', [(r'Duck', ''), (r'Animal', '')], size: 11),
  '2.1:t2': chain(r'Group bounds.', [(r'2 visitors', ''), (r'Same zoo', ''), (r'1 distinct zoo', '')], size: 11),
  '2.2:t0': chain(r'Composite attribute.', [(r'Address', ''), (r'Street and town', '')], size: 11),
  '2.2:t1': chain(r'Multivalued attribute.', [(r'One person', ''), (r'Several addresses', '')], size: 11),
  '2.2:t3': chain(r'Discriminator.', [(r'Clinic ID', ''), (r'Department no.', ''), (r'Full key', '')], size: 11),
  '2.2:t4': chain(r'Overlapping subtypes.', [(r'One person', ''), (r'Patient and doctor', '')], size: 11),
  '2.3:t0': chain(r'Owner reference.', [(r'Artist ID', ''), (r'Work no.', ''), (r'Unique pair', '')], size: 11),
  '2.3:t1': chain(r'Minimum participation.', [(r'Child to owner', ''), (r'Owner exists', '')], size: 11),
  '3.1:t1': chain(r'Selection.', [(r'12 rows', ''), (r'Age above 18', ''), (r'Matching rows', '')], size: 11),
  '3.1:t2': chain(r'Projection.', [(r'Name and ID', ''), (r'Name only', '')], size: 11),
  '3.1:t3': chain(r'Cartesian product.', [(r'2 rows × 3 rows', ''), (r'6 pairs', '')], size: 11),
  '3.1:t4': chain(r'Natural join.', [(r'Book ID 7', ''), (r'Review ID 7', ''), (r'Matched row', '')], size: 11),
  '3.1:t5': chain(r'Union.', [(r'{1,2} and {2,3}', ''), (r'{1,2,3}', '')], size: 11),
  '3.1:t6': chain(r'Intersection.', [(r'{1,2} and {2,3}', ''), (r'{2}', '')], size: 11),
  '3.1:t7': chain(r'Difference.', [(r'{1,2} minus {2}', ''), (r'{1}', '')], size: 11),
  '3.1:t9': chain(r'Aggregation.', [(r'2,4,9', ''), (r'Sum 15', '')], size: 11),
  '3.3:t0': chain(r'Relationship relation.', [(r'Person ID', ''), (r'Link table', ''), (r'Project ID', '')], size: 11),
  '3.3:t1': chain(r'Key selection.', [(r'One row per ID', ''), (r'ID is enough', '')], size: 11),
  '3.4:t0': chain(r'SQL query.', [(r'FROM', ''), (r'WHERE', ''), (r'SELECT', '')], size: 11),
  '4.1:t0': chain(r'Table definition.', [(r'Station', ''), (r'Timetable', '')], size: 11),
  '4.1:t2': chain(r'Check constraint.', [(r'Value −1', ''), (r'Check ≥ 0', ''), (r'Reject', '')], size: 11),
  '4.1:t3': chain(r'Text pattern.', [(r'FN-12-34', ''), (r'FN-__-__', ''), (r'Match', '')], size: 11),
  '4.2:t1': chain(r'Distinct count.', [(r'A,A,B', ''), (r'Distinct', ''), (r'A,B', '')], size: 11),
  '4.2:t2': chain(r'Universal query.', [(r'Required lines', ''), (r'Missing none', ''), (r'Keep station', '')], size: 11),
  '4.3:t1': chain(r'Update.', [(r'Old count 2', ''), (r'Add 2', ''), (r'New count 4', '')], size: 11),

  '1.1:t0': Figure('Programs never touch the stored data themselves. They always ask the DBMS.', 128, graphMarks(const {
    'a': Node('program 1', 52, 18, look: Look.box, width: 92, tint: Tint.blue, fill: .12), 'b': Node('program 2', 52, 64, look: Look.box, width: 92, tint: Tint.blue, fill: .12), 'c': Node('program 3', 52, 110, look: Look.box, width: 92, tint: Tint.blue, fill: .12),
    'm': Node('DBMS', 190, 64, look: Look.box, width: 76, height: 56, tint: Tint.orange, fill: .2, bold: true), 'd': Node('database', 306, 64, look: Look.box, width: 84, tint: Tint.teal, fill: .18)},
    const [Link('a', 'm'), Link('b', 'm'), Link('c', 'm'), Link('m', 'd')])),
  '1.1:t5': Figure('The first row belongs to the schema and stays. The other rows are the instance and change all the time.', 98, [
    ..._table(60, 0, 'Room', const [70, 70], const [['number', 'seats'], ['101', '30'], ['102', '80']], bad: _cells(const [0], const [0, 1]), good: _cells(const [1, 2], const [0, 1])),
    const Note('schema', 212, 31, side: Side.right, size: 12), const Stroke([(208, 46), (214, 46), (214, 88), (208, 88)], tint: Tint.soft), const Note('instance', 218, 67, side: Side.right, size: 12),
  ]),
  '1.1:t9': chain('Each phase takes the result of the phase before.', const [('Initial', 'plain\nlanguage'), ('Conceptual', 'E-R\ndiagram'), ('Logical', 'tables'), ('Physical', 'storage,\nindexes')], size: 11.5),
  '1.2:t1': chain('First the DDL builds the empty table. Then the DML works with the rows.', const [('`CREATE`', 'DDL\nempty table'), ('`INSERT`', 'DML\nnew rows'), ('`SELECT`', 'DML\nread rows')], tints: const [Tint.orange, Tint.blue, Tint.blue]),
  '1.2:es0': Figure('Algebra finds its room. Room 205 does not exist, so the DBMS refuses Biology.', 96, [
    ..._table(10, 0, 'Course', const [74, 56], const [['name', 'room'], ['Algebra', '101'], ['Biology', '205']], good: const {(1, 1)}, bad: const {(2, 1)}),
    ..._table(222, 0, 'Room', const [64, 50], const [['number', 'seats'], ['101', '30'], ['102', '80']], good: const {(1, 0)}),
    const Stroke([(146, 55), (218, 55)], tint: Tint.teal, arrow: true), const Stroke([(146, 79), (186, 79)], tint: Tint.orange, dashed: true), const Note('?', 192, 79, side: Side.right, size: 14, gap: 0, bold: true),
  ]),
  '3.1:t8': Figure(r'$\sigma$ keeps the rows from 90 minutes on. $\pi$ keeps only the column title.', 192, [
    ..._table(4, 0, 'Film', const [60, 66], _films, good: _cells(const [1, 3, 5], const [0, 1])), ..._table(258, 48, 'Result', const [70], const [['title'], ['Dust'], ['Fog'], ['Storm']], good: _cells(const [1, 2, 3], const [0])),
    const Stroke([(142, 104), (248, 104)], arrow: true), const Note(r'$\sigma$, then $\pi$', 195, 100, side: Side.above),
  ]),
  '3.1:t10': Figure('Only rows with the same filmID find each other. Rain has no rating and disappears.', 122, [
    ..._table(4, 0, 'Film', const [54, 50], const [['filmID', 'title'], ['10', 'Dust'], ['11', 'Rain'], ['12', 'Fog']], good: const {(1, 0), (3, 0)}, bad: const {(2, 0), (2, 1)}),
    ..._table(210, 0, 'Rating', const [54, 70], const [['filmID', 'text'], ['12', 'Long'], ['10', 'Great'], ['12', 'Slow']], good: _cells(const [1, 2, 3], const [0])),
    for (final (a, b) in const [(1, 2), (3, 1), (3, 3)]) Stroke([(112, 31 + a * 24), (207, 31 + b * 24)], tint: Tint.teal),
  ]),
  '3.1:t0': Figure('Coloured: the films without a rating. Films 10, 12 and 13 have ratings and are taken away.', 108, const [
    Overlap([Oval(160, 50, 128, 46)], outside: [Oval(212, 56, 66, 28)]), Oval(160, 50, 128, 46, tint: Tint.blue), Oval(212, 56, 66, 28, tint: Tint.orange),
    Note('11', 66, 40), Note('14', 92, 68), Note('15', 120, 38), Note('10', 176, 56), Note('12', 212, 62), Note('13', 248, 56), Note('Film', 46, 10, size: 12, bold: true), Note('Rating', 212, 40, size: 12, bold: true),
  ]),
  '3.2:t3': Figure('The smallest age is 24. It is put next to every person, and only equal ages are kept.', 142, _table(55, 0, r'Person $\times$ smallest age', const [70, 60, 96],
    const [['name', 'age', 'min(age)'], ['Ada', '31', '24'], ['Ben', '24', '24'], ['Cem', '24', '24'], ['Dana', '45', '24']], good: _cells(const [2, 3], const [0, 1, 2]))),
  '3.2:t0': bars('First count, then look for the largest count: director 1 with three films.', const [('director 1', 3, '3'), ('director 4', 2, '2'), ('director 2', 1, '1')], tints: const [Tint.teal]),
  '3.4:t2': Figure('`WHERE` removes single rows (orange). `HAVING` removes whole groups at the end.', 176, [
    ...cellMarks(const ['10', '11', '12', '13', '14', '15'], 128, 2, marked: const {1, 3}), const Note('films', 118, 16, side: Side.left, size: 12), const Stroke([(231, 33), (231, 51)], arrow: true), const Note('`WHERE`, then `GROUP BY`', 118, 42, side: Side.left, size: 11),
    for (final (left, width) in const [(128.0, 79.0), (217.0, 44.0), (271.0, 44.0)]) Box(left, 56, width, 40, tint: Tint.soft, fill: .08),
    ...cellMarks(const ['10', '15'], 134, 62), ...cellMarks(const ['12'], 223, 62), ...cellMarks(const ['14'], 277, 62), const Note('groups', 118, 76, side: Side.left, size: 12),
    const Stroke([(167, 99), (167, 121)], arrow: true), const Note('`HAVING`', 118, 110, side: Side.left, size: 11), const Box(128, 126, 79, 40, tint: Tint.teal, fill: .12), ...cellMarks(const ['10', '15'], 134, 132, tint: Tint.teal, fill: .2),
    const Note('result', 118, 146, side: Side.left, size: 12), const Note('director 1', 214, 146, side: Side.right, size: 12),
  ]),
  '4.1:t4': Figure('Hall A is deleted. `CASCADE` deletes its seats too, `SET NULL` keeps them without a hall.', 122, [
    ..._table(4, 0, 'Seat before', const [46, 50], const [['hall', 'price'], ['A', '20'], ['A', '30'], ['B', '20']], bad: const {(1, 0), (2, 0)}),
    ..._table(128, 0, '`CASCADE`', const [46, 50], const [['hall', 'price'], ['B', '20']]), ..._table(252, 0, '`SET NULL`', const [46, 50], const [['hall', 'price'], ['NULL', '20'], ['NULL', '30'], ['B', '20']], bad: const {(1, 0), (2, 0)}),
  ]),
  '4.2:t3': Figure('The way from a harbour to a ferry leads through Timetable and Ship. Each arrow is a foreign key.', 116, graphMarks(const {
    't': Node('Timetable', 48, 92, look: Look.box, width: 86, tint: Tint.blue, fill: .14), 's': Node('Ship', 186, 92, look: Look.box, width: 64, tint: Tint.blue, fill: .14), 'f': Node('Ferry', 310, 92, look: Look.box, width: 70, tint: Tint.blue, fill: .14), 'h': Node('Harbour', 48, 20, look: Look.box, width: 86, tint: Tint.blue, fill: .14),
  }, const [Link('t', 's', label: 'ship'), Link('s', 'f', label: 'line'), Link('t', 'h')]) + const [Note('harbour, direction', 56, 56, side: Side.right, size: 11.5, gap: 0)]),
  '4.3:t3': grid('Each harbour is a question of its own. Only MS-IDA and MS-LEO have two times yes.', const [['yes', 'no'], ['yes', 'yes'], ['yes', 'no'], ['yes', 'yes']],
    columns: const ['Altona', 'Blankenese'], rows: const ['MS-ADA', 'MS-IDA', 'MS-KIM', 'MS-LEO'], names: 70, row: 28, marked: const {(1, 0), (1, 1), (3, 0), (3, 1)}),
  '4.3:t0': Figure('`DELETE` leaves an empty table behind. After `DROP TABLE` nothing is left of it.', 96, [
    ..._table(4, 0, 'Ship', const [64, 38], const [['ship', 'line'], ['MS-ADA', '1'], ['MS-IDA', '2']]), ..._table(128, 0, '`DELETE`', const [64, 38], const [['ship', 'line']]),
    const Note('`DROP TABLE`', 252, 8, side: Side.right, size: 12, gap: 0), const Stroke([(252, 20), (346, 20), (346, 66), (252, 66), (252, 20)], tint: Tint.soft, dashed: true),
  ]),
  '4.4:t1': Figure('Two trips from Altona (blue) to Blankenese (green). Each arrow is made of two rows of the timetable.', 96, _trips(const [('MS-IDA', 10, 34), ('MS-LEO', 15, 35)])),

  // The practice tasks.
  '1.2:ws6': Figure('Loans 10 and 11 lead to a book. Loan 12 has the number 7, and there is no book 7.', 112, [
    const Oval(114, 87.5, 15, 10, tint: Tint.orange, fill: .25), ...mappingMarks(const ['10', '11', '12'], const ['1', '2'], const [(0, 1), (1, 0)], left: 85, width: 180, top: 20, height: 90, fromName: 'Loan', toName: 'Book')]),
  '3.1:ws8': Figure('Persons 2 and 3 have given very low or very high ratings and are taken away.', 64, [
    ...cellMarks(const ['1', '2', '3', '4'], 56, 16, marked: const {1, 2}), const Stroke([(204, 30), (244, 30)], arrow: true), ...cellMarks(const ['1', '4'], 254, 16, tint: Tint.teal, fill: .2)]),
  '3.1:ws11': grid('The stars of all ratings. Only film 13 has a rating from every person.', const [['', '10', '2', ''], ['6', '5', '', '4'], ['7', '9', '4', '8']],
    over: 'person', columns: const ['1', '2', '3', '4'], rows: const ['film 10', 'film 12', 'film 13'], names: 60, row: 30, marked: const {(2, 0), (2, 1), (2, 2), (2, 3)}),
  '3.2:ws7': bars('The lengths in minutes: Ice is the shortest film. Fog and Storm are both the longest.', const [('Dust', 95, '95'), ('Rain', 50, '50'), ('Fog', 140, '140'), ('Ice', 28, '28'), ('Storm', 140, '140'), ('Snow', 80, '80')],
    names: 56, row: 27, tints: const [Tint.blue, Tint.blue, Tint.teal, Tint.orange, Tint.teal, Tint.blue]),
  '3.2:ws15': Figure('Three films are left. Director 1 has two of them, so the average is (50 + 80) : 2 = 65.', 114, [
    ...cellMarks(const ['10', '11', '12', '13', '14', '15'], 88, 2, marked: const {0, 2, 3}), const Note('films', 80, 16, side: Side.left, size: 12), const Stroke([(191, 34), (191, 52)], arrow: true),
    for (final (left, width, name) in const [(98.0, 79.0, 'director 1'), (207.0, 44.0, 'director 2')]) ...[Box(left, 56, width, 40, tint: Tint.soft, fill: .08), Note(name, left + width / 2, 96, side: Side.below, size: 12, gap: 3)],
    ...cellMarks(const ['11', '15'], 104, 62, tint: Tint.teal, fill: .2), ...cellMarks(const ['14'], 213, 62, tint: Tint.teal, fill: .2),
  ]),
  '3.4:ws6': columns('Ratings per film. Exactly three: only film 12. None: films 11, 14 and 15.', [
    column('10', 2, '2'), column('11', 0, '0'), column('12', 3, '3', tint: Tint.teal), column('13', 4, '4'), column('14', 0, '0'), column('15', 0, '0')], height: 140),
  '4.1:ws8': Figure('Each arrow is a foreign key. A table can only be created when the tables it points to exist.', 122, graphMarks(const {
    't': Node('Timetable', 104, 98, look: Look.box, width: 90, tint: Tint.orange, fill: .2), 's': Node('Ship', 215, 98, look: Look.box, width: 60, tint: Tint.blue, fill: .14), 'f': Node('Ferry', 314, 98, look: Look.box, width: 60, tint: Tint.teal, fill: .18), 'h': Node('Harbour', 104, 20, look: Look.box, width: 90, tint: Tint.teal, fill: .18),
  }, const [Link('t', 's', label: 'ship'), Link('s', 'f', label: 'line')]) + const [Stroke([(84, 78), (84, 41)], arrow: true), Stroke([(124, 78), (124, 41)], arrow: true), Note('direction', 78, 60, side: Side.left, size: 11.5, gap: 0), Note('harbour', 130, 60, side: Side.right, size: 11.5, gap: 0)]),
  '4.2:ws12': grid('Only the row of line 2 has no gap, so only line 2 calls at all harbours.', const [['yes', '', 'yes', ''], ['yes', 'yes', 'yes', 'yes'], ['yes', 'yes', '', '']],
    columns: const ['Altona', 'Blankenese', 'Finkenw.', 'Wedel'], rows: const ['line 1', 'line 2', 'line 3'], names: 48, row: 30, marked: const {(1, 0), (1, 1), (1, 2), (1, 3)}, size: 12),
  '4.2:ws18': bars('Calls per hour. Blankenese and Wedel end before the average line.', const [('Altona', 5, '5'), ('Blankenese', 2, '2'), ('Finkenwerder', 3, '3'), ('Wedel', 1, '1')],
    line: (2.75, 'average 2.75'), tints: const [Tint.blue, Tint.teal, Tint.blue, Tint.teal]),
  '4.3:ws2': grid('Lines 1 and 2 have yes in both columns and are deleted. Line 3 stays.', const [['yes', 'yes'], ['yes', 'yes'], ['yes', 'no']], columns: const ['Altona', 'Finkenwerder'], rows: const ['line 1', 'line 2', 'line 3'], names: 60, row: 28, marked: const {(0, 0), (0, 1), (1, 0), (1, 1)}),
  '4.4:ws5': Figure('The three trips from Altona (blue) to Finkenwerder (green). All arrive before the orange line at 45.', 126, _trips(const [('MS-KIM', 30, 42), ('MS-IDA', 10, 22), ('MS-ADA', 5, 20)], latest: 45)),
};

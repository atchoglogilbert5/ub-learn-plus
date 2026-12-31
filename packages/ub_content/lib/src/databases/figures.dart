import '../extra_figures.dart';
import '../figure.dart';
import '../figure_kinds.dart';
import 'more_figures.dart';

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
  ...moreDatabaseFigures,
  ...extraDatabaseFigures,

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

  // The general theory.
  '1.1:files': Figure('Two files store the address of Ada. Only one was changed, so the files disagree.', 98, [
    ..._table(20, 0, 'File of the library', const [60, 74], const [['name', 'city'], ['Ada', 'Kiel']], bad: const {(1, 1)}), ..._table(194, 0, 'File of the canteen', const [60, 74], const [['name', 'city'], ['Ada', 'Bonn']], bad: const {(1, 1)}),
    const Note('redundant and inconsistent', 175, 84, size: 12)]),
  '1.2:reference': Figure('The foreign key team points to the primary key of Team. Cem has no team, which is allowed.', 124, [
    ..._table(6, 0, 'Player', const [58, 58], const [['name', 'team'], ['Ada', 'red'], ['Ben', 'red'], ['Cem', 'NULL']], good: const {(1, 1), (2, 1)}),
    ..._table(222, 0, 'Team', const [58, 58], const [['team', 'city'], ['red', 'Kiel'], ['blue', 'Bonn']], good: const {(1, 0)}),
    const Stroke([(128, 55), (218, 55)], tint: Tint.teal, arrow: true), const Stroke([(128, 79), (218, 58)], tint: Tint.teal, arrow: true), const Note('foreign key', 173, 48, side: Side.above, size: 11.5, gap: 2)]),
  '1.3:twins': Figure('On the left nobody can tell the two students apart. The key on the right makes them different.', 72 + 24, [
    ..._table(10, 0, 'Without a key', const [60, 60], const [['name', 'city'], ['Ada', 'Kiel'], ['Ada', 'Kiel']], bad: _cells(const [1, 2], const [0, 1])),
    ..._table(158, 0, 'With a key', const [62, 60, 60], const [['matrNr', 'name', 'city'], ['501', 'Ada', 'Kiel'], ['502', 'Ada', 'Kiel']], good: _cells(const [1, 2], const [0]))]),
  '1.4:phases': ladder('The initial phase ends with a text, the conceptual phase with a diagram.', const [('Users', 'say what they need'), ('Requirements', 'plain sentences\nresult of the initial phase'), ('E-R diagram', 'symbols, still no tables\nresult of the conceptual phase')], tints: const [Tint.soft, Tint.orange, Tint.blue], box: 120),
  '2.1:isa': Figure('Each dot is a pet. A dot in both ovals belongs to both kinds, an orange dot to no kind.', 186, [
    for (final (i, (name, overlap, partial)) in const [('disjoint, total', false, false), ('disjoint, partial', false, true), ('overlapping, total', true, false), ('overlapping, partial', true, true)].indexed)
      if ((i.isEven ? 4.0 : 182.0, i < 2 ? 0.0 : 96.0) case (final x, final y)) ...[
        Box(x, y, 164, 68, tint: Tint.soft), Oval(x + (overlap ? 56 : 42), y + 30, 34, 23, tint: Tint.blue, fill: .12), Oval(x + (overlap ? 100 : 116), y + 30, 34, 23, tint: Tint.teal, fill: .12),
        for (final dx in [if (overlap) ...const [38.0, 78.0, 118.0] else ...const [32.0, 52.0, 116.0]]) Oval(x + dx, y + 30, 3.5, 3.5, fill: 1, line: false),
        if (partial) Oval(x + 150, y + 58, 3.5, 3.5, tint: Tint.orange, fill: 1, line: false), Note(name, x + 82, y + 68, side: Side.below, size: 12, gap: 3)]]),
  '2.1:share': Figure('Three students attend one seminar each. Without sharing they need three seminars, with sharing only one.', 140, [
    ...mappingMarks(const ['S1', 'S2', 'S3'], const ['A', 'B', 'C'], const [(0, 0), (1, 1), (2, 2)], left: 4, width: 156, top: 20, height: 100), ...mappingMarks(const ['S1', 'S2', 'S3'], const ['A', 'B', 'C'], const [(0, 1), (1, 1), (2, 1)], left: 190, width: 156, top: 20, height: 100, missed: const {0, 2}),
    const Note('maximum: 3', 82, 8, size: 12, bold: true), const Note('minimum: 1', 268, 8, size: 12, bold: true)]),
  '2.2:keys': Figure('Each weak entity set takes over the whole key of its owner (blue) and adds its discriminator (orange).', 106, [
    for (final (i, (name, parts)) in const [('Theatre', ['theatreID']), ('Hall', ['theatreID', 'hall']), ('Seat', ['theatreID', 'hall', 'number'])].indexed) ...[
      Note(name, 62, 16 + i * 36, side: Side.left, size: 12.5, bold: true), ...cellMarks(parts, 72, 2 + i * 36, width: 84, marked: i == 0 ? const {} : {i}, size: 12)]]),
  '2.3:weak': Figure('Seat 1 exists twice. Only together with the name of the hall does it become a key.', 122, [
    ..._table(4, 0, 'Hall', const [56, 46], const [['name', 'floor'], ['Blue', '1'], ['Red', '2']], good: _cells(const [1, 2], const [0])),
    ..._table(176, 0, 'Seat', const [56, 60, 46], const [['name', 'number', 'row'], ['Blue', '1', 'A'], ['Blue', '2', 'A'], ['Red', '1', 'C']], good: _cells(const [1, 2, 3], const [0, 1])),
    const Stroke([(172, 55), (112, 55)], tint: Tint.teal, arrow: true), const Stroke([(172, 79), (112, 58)], tint: Tint.teal, arrow: true), const Stroke([(172, 103), (112, 82)], tint: Tint.teal, arrow: true)]),
  '2.3:bounds': Figure('Every seat points to its hall. Nothing notices that the hall Green has no seat at all.', 130,
    mappingMarks(const ['B1', 'B2', 'R1'], const ['Blue', 'Red', 'Green'], const [(0, 0), (1, 0), (2, 1)], left: 60, width: 230, top: 18, height: 110, rx: 36, reach: 22, fromName: 'Seat', toName: 'Hall', missed: const {2})),
  '3.1:divide': Figure('Ada and Cem occur together with both films. Ben has only film A and is not in the result.', 170, [
    ..._table(4, 0, 'R', const [56, 44], const [['name', 'film'], ['Ada', 'A'], ['Ada', 'B'], ['Ben', 'A'], ['Cem', 'A'], ['Cem', 'B']], good: _cells(const [1, 2, 4, 5], const [0, 1])),
    ..._table(158, 0, 'S', const [44], const [['film'], ['A'], ['B']]), ..._table(264, 0, r'$R \div S$', const [56], const [['name'], ['Ada'], ['Cem']], good: _cells(const [1, 2], const [0])),
    const Note(r'$\div$', 132, 56, size: 15), const Note(r'$=$', 233, 56, size: 15)]),
  '3.1:groups': Figure('The films of the same director form one group. Each group gives one row with its number of films.', 116, [
    for (final (left, films, name, count) in const [(6.0, ['10', '11', '15'], 'director 1', '3'), (142.0, ['14'], 'director 2', '1'), (236.0, ['12', '13'], 'director 4', '2')]) if (films.length * 35.0 + 9 case final width) ...[
      Box(left, 20, width, 40, tint: Tint.soft, fill: .08), ...cellMarks(films, left + 6, 26), Note(name, left + width / 2, 20, side: Side.above, size: 11.5, gap: 3),
      Stroke([(left + width / 2, 63), (left + width / 2, 83)], arrow: true), Box(left + width / 2 - 16, 86, 32, 26, tint: Tint.teal, fill: .2, radius: 4), Note(count, left + width / 2, 99, bold: true)]]),
  '3.2:path': Figure('The keys lead from one table to the next. personID and director have different names.', 78, graphMarks(const {
    'p': Node('Person', 38, 40, look: Look.box, width: 72, tint: Tint.blue, fill: .14), 'f': Node('Film', 192, 40, look: Look.box, width: 60, tint: Tint.blue, fill: .14), 'r': Node('Rating', 312, 40, look: Look.box, width: 70, tint: Tint.blue, fill: .14)},
    const [Link('f', 'p'), Link('r', 'f')]) + const [Note('director', 118, 34, side: Side.above, size: 11.5, gap: 3), Note('personID', 118, 46, side: Side.below, size: 11.5, gap: 3), Note('filmID', 250, 34, side: Side.above, size: 11.5, gap: 3)]),
  '3.2:losers': Figure('An arrow means "is shorter than". Only the longest film has no arrow that starts at it.', 96, graphMarks(const {
    'a': Node('Snow 80', 50, 66, look: Look.box, tint: Tint.soft, fill: .08), 'b': Node('Dust 95', 175, 66, look: Look.box, tint: Tint.soft, fill: .08), 'c': Node('Fog 140', 300, 66, look: Look.box, tint: Tint.teal, fill: .22)},
    const [Link('a', 'b', tint: Tint.orange), Link('b', 'c', tint: Tint.orange), Link('a', 'c', tint: Tint.orange, bend: -46)])),
  '3.2:order': chain('First remove the rated films, then add the minutes of the rest.', const [('all films', '6 films'), ('no rating', 'only 11, 14, 15'), ('sum', 'one value for\neach director')], tints: const [Tint.soft, Tint.orange, Tint.teal]),
  '3.3:kinds': Figure('Many-to-many needs a relation of its own. In the other two cases a foreign key is enough.', 136, [
    for (final (i, (name, arrows)) in const [('many-to-many', [(0, 0), (0, 1), (1, 1), (2, 1), (2, 2)]), ('one-to-many', [(0, 0), (1, 0), (2, 2)]), ('one-to-one', [(0, 0), (1, 1), (2, 2)])].indexed) ...[
      ...mappingMarks(const ['1', '2', '3'], const ['a', 'b', 'c'], arrows, left: 2 + i * 119.0, width: 108, top: 22, height: 110, rx: 20), Note(name, 56 + i * 119.0, 9, size: 12, bold: true)]]),
  '3.3:isa': Figure('Every row of Cat refers to a row of Pet. The name stands only in Pet.', 122, [
    ..._table(10, 0, 'Cat', const [56, 50], const [['petID', 'lives'], ['1', '9'], ['3', '7']], good: _cells(const [1, 2], const [0])), ..._table(214, 0, 'Pet', const [56, 60], const [['petID', 'name'], ['1', 'Mia'], ['2', 'Rex'], ['3', 'Tom']], good: const {(1, 0), (3, 0)}),
    const Stroke([(122, 55), (210, 55)], tint: Tint.teal, arrow: true), const Stroke([(122, 79), (210, 103)], tint: Tint.teal, arrow: true)]),
  '3.4:notin': Figure('The subquery gives the inner set. `NOT IN` keeps only what lies outside: person 3.', 110, const [
    Overlap([Oval(175, 58, 130, 48)], outside: [Oval(216, 62, 72, 30)]), Oval(175, 58, 130, 48, tint: Tint.blue), Oval(216, 62, 72, 30, tint: Tint.orange),
    Note('3', 98, 62), Note('1', 180, 70), Note('2', 216, 70), Note('4', 252, 70), Note('Person', 60, 10, size: 12, bold: true), Note('director', 216, 46, size: 12, bold: true)]),
  '4.1:check': grid('Only a false condition is refused. An unknown result is accepted.', const [['TRUE', 'accepted'], ['FALSE', 'refused'], ['unknown', 'accepted']],
    columns: const ['kiosks <= 20', 'row'], rows: const ['5', '30', 'NULL'], names: 60, row: 30, marked: const {(1, 0), (1, 1)}),
  '4.1:pattern': Figure('Each sign of the pattern stands for one character. Every `_` takes exactly one.', 84, [
    const Note('pattern', 82, 18, side: Side.left, size: 12), ...cellMarks(const ['T', '-', '_', '_', '_'], 92, 4, marked: const {2, 3, 4}), const Note('text', 82, 62, side: Side.left, size: 12), ...cellMarks(const ['T', '-', '4', 'X', '7'], 92, 48, tint: Tint.teal, fill: .18),
    const Note('fits', 274, 62, side: Side.right, size: 12.5, bold: true)]),
  '4.2:distinct': Figure('The ships of line 2 make six calls, but at only four different harbours.', 88, [
    const Note('6 calls', 46, 16, side: Side.left, size: 12, bold: true), ...cellMarks(const ['Alt', 'Fin', 'Bla', 'Wed', 'Alt', 'Fin'], 54, 2, width: 45, marked: const {4, 5}),
    const Note('4 different', 74, 68, side: Side.left, size: 12, bold: true), ...cellMarks(const ['Alt', 'Fin', 'Bla', 'Wed'], 82, 54, width: 45, tint: Tint.teal, fill: .2), const Stroke([(195, 33), (195, 51)], arrow: true)]),
  '4.2:all': grid('Ben has a gap: task 2 is missing. Ada has no gap, so Ada has solved all.', const [['yes', 'yes', 'yes'], ['yes', 'missing', 'yes']],
    columns: const ['task 1', 'task 2', 'task 3'], rows: const ['Ada', 'Ben'], names: 46, row: 32, marked: const {(0, 0), (0, 1), (0, 2)}),
  '4.2:average': columns('The counts 5, 3 and 1 have the average 3. Only group A lies above it.', [column('A', 5, '5', tint: Tint.teal), column('B', 3, '3'), column('C', 1, '1')], height: 150, line: (3, 'average 3')),
  '4.3:update': Figure('Only the accessible harbours get one more kiosk. The other rows stay the same.', 122, [
    ..._table(2, 0, 'Before', const [80, 48], const [['name', 'kiosks'], ['Altona', '3'], ['Blankenese', '1'], ['Finkenw.', '1']], bad: const {(1, 1), (3, 1)}),
    ..._table(214, 0, 'After', const [80, 48], const [['name', 'kiosks'], ['Altona', '4'], ['Blankenese', '1'], ['Finkenw.', '2']], good: const {(1, 1), (3, 1)}), const Stroke([(142, 68), (206, 68)], arrow: true), const Note('+ 1', 174, 62, side: Side.above, size: 12)]),
  '4.3:alter': Figure('`ALTER TABLE` adds the column captain. The old rows have no value there yet.', 98, [
    ..._table(2, 0, 'Before', const [68, 38], const [['ship', 'line'], ['MS-ADA', '1'], ['MS-LEO', '3']]), ..._table(168, 0, 'After', const [68, 38, 66], const [['ship', 'line', 'captain'], ['MS-ADA', '1', 'NULL'], ['MS-LEO', '3', 'NULL']], good: const {(0, 2), (1, 2), (2, 2)}), const Stroke([(118, 56), (160, 56)], arrow: true)]),
  '4.4:roles': Figure('One table in two roles: a gives the departure and b the arrival of the same ship.', 98, [
    ..._table(2, 0, 'a: start', const [64, 34], const [['ship', 'min'], ['MS-IDA', '10'], ['MS-IDA', '34']], good: _cells(const [1], const [0, 1])), ..._table(242, 0, 'b: destination', const [64, 34], const [['ship', 'min'], ['MS-IDA', '10'], ['MS-IDA', '34']], good: _cells(const [2], const [0, 1])),
    const Stroke([(108, 55), (236, 79)], tint: Tint.teal, arrow: true), const Note('same ship, later', 172, 58, side: Side.above, size: 11.5, gap: 3)]),
  '4.4:tables': Figure('Both copies are joined by ship and direction. Ship adds the line.', 112, graphMarks(const {
    'a': Node('Timetable a', 60, 22, look: Look.box, width: 100, tint: Tint.blue, fill: .14), 'b': Node('Timetable b', 290, 22, look: Look.box, width: 100, tint: Tint.teal, fill: .18), 's': Node('Ship', 60, 92, look: Look.box, width: 70, tint: Tint.orange, fill: .18)},
    const [Link('a', 'b', arrow: false), Link('a', 's', arrow: false)]) + const [Note('ship, direction', 175, 18, side: Side.above, size: 11.5, gap: 2), Note('ship', 66, 57, side: Side.right, size: 11.5, gap: 3)]),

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

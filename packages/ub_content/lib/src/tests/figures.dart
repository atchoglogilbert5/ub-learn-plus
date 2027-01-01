import '../figure.dart';
import '../figure_kinds.dart';

/// The drawings of test questions, by the name behind `@` in the question.
/// They show only what the question says, never its answer.
final Map<String, Figure> questionFigures = {
  // Mathematics I
  'cards': _cards('The four cards on the table.', const ['A', 'G', '7', '4']),
  'maps_surjective': Figure('The two maps one after the other.', 130, twoMapsMarks(const [['1'], ['1', '2', '3'], ['5']], const [(0, 1)], const [(0, 0), (1, 0), (2, 0)],
    names: const ['', '', ''], maps: const ['f', 'g'])),
  'relation_r1': _relation(4, const [Link('1', '1', side: Side.left), Link('2', '2', side: Side.right), Link('3', '3', side: Side.right), Link('4', '4', side: Side.left),
    Link('1', '2', bend: 9), Link('2', '1', bend: 9)]),
  'relation_r2': _relation(4, const [Link('1', '2'), Link('2', '3'), Link('1', '3')]),
  'relation_r3': _relation(4, const [Link('1', '2', bend: 9), Link('2', '1', bend: 9), Link('3', '4')]),
  'integers': grid('How the list begins.', const [['0', '1', '−1', '2', '−2', '…']], columns: const ['1', '2', '3', '4', '5', ''], rows: const ['Number'], over: 'position', names: 62, row: 36),
  'seats_3': _seats(3, 2),
  'complex_z': plot('The number as a point of the plane.', [
    path(const [(0, 0), (1, 1)], arrow: true), guide(1, 1, onX: '1', onY: '1'), dot(1, 1, label: r'$1+i$', side: Side.right),
  ], maxX: 2.4, maxY: 1.6, x: 'real', y: 'imaginary', height: 170),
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
  'four_trees': Figure('The dots say that the tree goes on like this forever.', 176, [
    ..._comb(r'$T_{1}$', 34, 49), ..._comb(r'$T_{2}$', 212, 49, three: true), ..._comb(r'$T_{3}$', 34, 130, left: true), ..._comb(r'$T_{4}$', 212, 130, below: true),
  ]),
  'worlds_odd': _worlds(_later, const ['0', '1', '2', '3', '4', '5'], const ['', 'A', '', 'A', '', 'A']),
  'worlds_below': _worlds(_later, const ['0', '1', '2', '3', '4', '5'], const ['B', 'B', 'B', 'B', '', '']),
  'worlds_ab': _worlds(_later, const ['0', '1', '2', '3', '4', '5'], const ['B', 'A, B', 'B', 'A, B', '', 'A']),
  'worlds_transitive': _worlds('The only edges of the frame.', const ['w', 'u', 'v'], const ['', '', '']),
  // Functional Programming
  'tree_sheet': _tree(const {'': '4', 'l': '2', 'r': '7', 'll': '1', 'lr': '3'}),
  // Databases
  'books': _books, 'tram_plan': _tramPlan,
  'tram_rename': Figure('Part of the two tables before a station gets a new name.', 118, [
    const Note('Bahnstation', 40, 12, side: Side.right, bold: true, gap: 0), const Note('Fahrplan', 180, 12, side: Side.right, bold: true, gap: 0),
    for (final (i, row) in const [['Name'], ['Milse'], ['Sieker']].indexed) ...cellMarks(row, 40, 24.0 + i * 30, width: 80, height: 27, tint: Tint.soft, fill: i == 0 ? .25 : .06),
    for (final (i, row) in const [['Minute', 'Richtung'], ['12', 'Milse'], ['17', 'Sieker']].indexed) ...cellMarks(row, 180, 24.0 + i * 30, width: 80, height: 27, tint: Tint.soft, fill: i == 0 ? .25 : .06),
  ]),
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

const _later = 'Each world sees all larger ones. Only the arrows to the next world are drawn.';

/// An infinite tree: a line of vertices with a leaf on each. [three] starts it with a vertex that has three leaves, [left] lets
/// it go on to the left as well, and [below] adds a second leaf to every vertex.
List<Mark> _comb(String name, double x, double y, {bool three = false, bool left = false, bool below = false}) {
  const step = 24.0;
  final from = left ? x - 14 : x, to = x + 4 * step + 14;
  Oval dot(double x, double y) => Oval(x, y, 4, 4, tint: Tint.blue, fill: 1, line: false);
  return [
    Note(name, x + 2 * step, y - 40, size: 14),
    Stroke([(from, y), (to, y)], width: 1.4), Note('…', to + 9, y, size: 15), if (left) Note('…', from - 9, y, size: 15),
    if (three) Stroke([(x + step, y), (x + 5, y - 18)], width: 1.4),
    for (var i = three ? 1 : 0; i < 5; i++) Stroke([(x + i * step, y - 25), (x + i * step, y + (below ? 25 : 0))], width: 1.4),
    if (three) dot(x + 5, y - 18),
    for (var i = 0; i < 5; i++) ...[dot(x + i * step, y), if (!three || i > 0) dot(x + i * step, y - 25), if (below) dot(x + i * step, y + 25)],
  ];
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

final _books = Figure('Each arrow is a foreign key.', 142, graphMarks(const {
  'p': Node('Person', 70, 22, look: Look.box, width: 90, tint: Tint.blue, fill: .14), 'b': Node('Buch', 280, 22, look: Look.box, width: 90, tint: Tint.blue, fill: .14),
  'r': Node('Review', 175, 116, look: Look.box, width: 90, tint: Tint.orange, fill: .16),
}, const [Link('b', 'p', label: 'Autor'), Link('r', 'p', label: 'PersonID', side: Side.belowLeft), Link('r', 'b', label: 'ISBN', side: Side.belowRight)]));

final _tramPlan = Figure('Each arrow is a foreign key.', 122, graphMarks(const {
  'p': Node('Fahrplan', 40, 100, look: Look.box, width: 72, tint: Tint.orange, fill: .16), 'v': Node('Fahrzeug', 180, 100, look: Look.box, width: 72, tint: Tint.blue, fill: .14),
  'l': Node('Straßenbahn', 304, 100, look: Look.box, width: 90, tint: Tint.blue, fill: .14), 's': Node('Bahnstation', 52, 20, look: Look.box, width: 96, tint: Tint.blue, fill: .14),
}, const [Link('p', 'v', label: 'Fahrzeug'), Link('v', 'l', label: 'Linie'), Link('p', 's', label: 'Station, Richtung', side: Side.right)]));

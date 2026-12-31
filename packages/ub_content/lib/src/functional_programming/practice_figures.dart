import '../figure.dart';
import '../figure_kinds.dart';

Branch _n(String value, [List<Branch> children = const [], Tint tint = Tint.blue]) => Branch(value, children, tint, tint == Tint.orange ? .25 : .14);

/// A name in front of a row of cells.
List<Mark> _row(String name, List<String> cells, double top, {double left = 96, double width = 34, Tint tint = Tint.blue, double fill = .1, Set<int> marked = const {}}) =>
  [Note(name, left - 8, top + 15, side: Side.left, size: 12), ...cellMarks(cells, left, top, width: width, tint: tint, fill: fill, marked: marked)];

/// The drawings in the practice tasks of Functional Programming, by the block behind which they stand.
final Map<String, Figure> haskellPracticeFigures = {
  '1.1:wsb7': Figure('Both short steps have distance 1. The long one has distance 2, so (1, 3) is not in the relation.', 78, graphMarks(const {
    'a': Node('1', 75, 26, tint: Tint.blue, fill: .14), 'b': Node('2', 175, 26, tint: Tint.blue, fill: .14), 'c': Node('3', 275, 26, tint: Tint.blue, fill: .14)},
    const [Link('a', 'b', arrow: false, label: '1'), Link('b', 'c', arrow: false, label: '1'), Link('a', 'c', arrow: false, dashed: true, tint: Tint.orange, bend: 24, label: '2', side: Side.below)])),
  '1.4:wsb3': Figure('`productList` makes one number out of the list. `tripleAll` gives a list of the same length.', 116, [
    ...cellMarks(const ['1', '2', '3'], 20, 26), ...cellMarks(const ['1', '2', '3'], 222, 26), ...cellMarks(const ['6'], 57, 84, tint: Tint.teal, fill: .2), ...cellMarks(const ['3', '6', '9'], 222, 84, tint: Tint.teal, fill: .2),
    for (var i = 0; i < 3; i++) ...[Stroke([(37 + i * 37, 57), (62 + i * 12, 81)], arrow: true), Stroke([(239 + i * 37, 57), (239 + i * 37, 81)], arrow: true)],
    const Note('`productList`', 74, 20, side: Side.above, gap: 3), const Note('`tripleAll`', 276, 20, side: Side.above, gap: 3),
  ]),
  '1.5:ws0': grid('The four cases of the pair (x, y). Every pair belongs to exactly one field.', const [['double six', 'first six'], ['second six', 'no six']],
    columns: const ['y is 6', 'y is not 6'], rows: const ['x is 6', 'x is not 6'], names: 74, row: 36, marked: const {(0, 0)}),
  '1.6:ws5': grid('Upper row: the result is the same as b. Lower row: always True.', const [['True', 'False'], ['True', 'True']],
    columns: const ['b = True', 'b = False'], rows: const ['a = True', 'a = False'], names: 74, row: 36, marked: const {(0, 0), (1, 0), (1, 1)}),
  '2.1:ws7': tree('After three applications: 4, 3 and 2 are already there, only s(1) is still a call.',
    _n('+', [_n('4', const [], Tint.teal), _n('+', [_n('3', const [], Tint.teal), _n('+', [_n('2', const [], Tint.teal), _n('s(1)', const [], Tint.orange)])])]), level: 46, loose: 1.6),
  '2.2:ws6': Figure('Always the larger one of the two that stand below each other. The 9 has no partner and falls out.', 128, [
    ..._row('first list', const ['1', '8'], 2, left: 130), ..._row('second list', const ['5', '2', '9'], 36, left: 130, marked: const {2}), ..._row('result', const ['5', '8'], 96, left: 130, tint: Tint.teal, fill: .2),
    for (var i = 0; i < 2; i++) Stroke([(147 + i * 37, 69), (147 + i * 37, 92)], arrow: true),
  ]),
  '2.3:ws4': chain('1 and 3 are smaller than 5, so the function goes on. At the empty list no equation fits.', const [('`1`', '1 < 5'), ('`3`', '3 < 5'), ('`[]`', 'no equation')], tints: const [Tint.teal, Tint.teal, Tint.orange]),
  '2.4:wsb8': Figure('`foldr` begins at the right with 1, `foldl` at the left. For `*` both give 24.', 200, [
    ...treeMarks(_n('*', [_n('2'), _n('*', [_n('3'), _n('*', [_n('4'), _n('1', const [], Tint.orange)])])]), left: 0, right: 165, top: 42, level: 46),
    ...treeMarks(_n('*', [_n('*', [_n('*', [_n('1', const [], Tint.orange), _n('2')]), _n('3')]), _n('4')]), left: 185, right: 350, top: 42, level: 46),
    const Note('`foldr`', 82, 2, side: Side.below, gap: 0), const Note('`foldl`', 268, 2, side: Side.below, gap: 0),
  ]),
  '3.1:ws3': tree('Both constructors store three values. Only the last one is different.', const Branch('`Item`', [
    Branch('`Drink`', [Branch('id'), Branch('name'), Branch('ml', [], Tint.teal, .18)], Tint.blue, .14), Branch('`Snack`', [Branch('id'), Branch('name'), Branch('brand', [], Tint.teal, .18)], Tint.blue, .14)]), look: Look.box),
  '3.2:ws2': Figure('From left to right: 11, 9, 6, 4, 2, 1. The numbers only fall, so 9 is on the wrong side for a search tree.', 128, graphMarks(const {
    '6': Node('6', 151, 18, tint: Tint.blue, fill: .14), '9': Node('9', 95, 64, tint: Tint.orange, fill: .25), '2': Node('2', 263, 64, tint: Tint.blue, fill: .14),
    '11': Node('11', 39, 110, tint: Tint.blue, fill: .14), '4': Node('4', 207, 110, tint: Tint.blue, fill: .14), '1': Node('1', 319, 110, tint: Tint.blue, fill: .14),
  }, const [Link('6', '9', arrow: false), Link('6', '2', arrow: false), Link('9', '11', arrow: false), Link('2', '4', arrow: false), Link('2', '1', arrow: false)])),
  '3.3:ws3': grid('First expression: row by row. With exchanged generators: column by column.', const [['11', '12', '13'], ['21', '22', '23']],
    columns: const ['y = 1', 'y = 2', 'y = 3'], rows: const ['x = 1', 'x = 2'], names: 50, row: 32),
  '3.3:ws8': grid('The pairs form a triangle: y always ends just before x.', const [['(2,1)', '', ''], ['(3,1)', '(3,2)', ''], ['(4,1)', '(4,2)', '(4,3)']],
    columns: const ['y = 1', 'y = 2', 'y = 3'], rows: const ['x = 2', 'x = 3', 'x = 4'], names: 50, row: 30, marked: const {(0, 0), (1, 0), (1, 1), (2, 0), (2, 1), (2, 2)}),
  '3.4:ws9': Figure('The text `"a bc d"` with its positions. The spaces stand at 1 and 4.', 72, [
    ..._row('position', const ['0', '1', '2', '3', '4', '5'], 2, left: 90, tint: Tint.soft, fill: .06), ..._row('character', const ['a', '', 'b', 'c', '', 'd'], 38, left: 90, marked: const {1, 4}),
  ]),
  '4.2:wsb1': Figure('The new number is orange. Everything larger moves one place to the right.', 176, [
    for (final (i, (numbers, at)) in const [(['3'], 0), (['3', '6'], 1), (['1', '3', '6'], 0), (['1', '3', '5', '6'], 2), (['1', '2', '3', '5', '6'], 1)].indexed)
      ..._row('insert ${const [3, 6, 1, 5, 2][i]}', numbers, 2 + i * 35, left: 110, marked: {at}),
  ]),
  '4.2:wsb7': tree('Each node is a pivot or a list with one number. Read from left to right, everything is sorted.', _n('3', [_n('1', [_n('`[]`', const [], Tint.soft), _n('2')], Tint.orange), _n('5', [_n('4'), _n('6')], Tint.orange)], Tint.orange), loose: 1.6),
  '4.2:wsb9': bars('Comparisons with insertion sort: the rising list needs the fewest, the falling list the most.', const [('`[1,2,3,4]`', 3, '3'), ('`[4,3,2,1]`', 6, '6'), ('`[2,4,1,3]`', 5, '5')]),
  '4.3:ws5': chain('Descending: the large part comes first, then the pivot, then the small part.', const [('`x >= p`', 'sorted'), ('`p`', 'pivot'), ('`x < p`', 'sorted')], arrows: false, tints: const [Tint.blue, Tint.orange, Tint.blue]),
  '4.3:ws7': Figure('The list `[4,2,5,1,3]` is cut before the middle. The first element of the second part is the pivot.', 62, [
    ...cellMarks(const ['4', '2'], 72, 2), ...cellMarks(const ['5'], 158, 2, tint: Tint.orange, fill: .25), ...cellMarks(const ['1', '3'], 207, 2),
    const Note('`ls`', 107, 36, side: Side.below), const Note('`p`', 175, 36, side: Side.below), const Note('`rs`', 242, 36, side: Side.below),
  ]),
  '4.4:wsb8': Figure('The tree for `[4,2,5,1,3,2]`. Large values are on the left, so left to right gives 5, 4, 3, 2, 2, 1.', 170, graphMarks({
    for (final (i, (value, depth)) in const [('5', 2), ('4', 3), ('3', 1), ('2', 2), ('2', 0), ('1', 1)].indexed) '$i': Node(value, 35 + i * 56, 18 + depth * 44, tint: depth == 0 ? Tint.orange : Tint.blue, fill: depth == 0 ? .25 : .14),
  }, const [Link('4', '2', arrow: false), Link('4', '5', arrow: false), Link('2', '0', arrow: false), Link('2', '3', arrow: false), Link('0', '1', arrow: false)])),
  '5.1:ws4': Figure('Every character is tested on its own. The secret ones, 1 and 5, become a star.', 96, [
    ..._row('text', const ['0', '5', '2', '1', '-', '1', '0', '6'], 2, left: 52, marked: const {1, 3, 5}), ..._row('result', const ['0', '*', '2', '*', '-', '*', '0', '6'], 62, left: 52, tint: Tint.teal, fill: .2),
    for (var i = 0; i < 8; i++) Stroke([(69 + i * 37, 35), (69 + i * 37, 58)], arrow: true),
  ]),
  '5.2:ws7': Figure('The second test: egg is found in the kitchen, but salt is not. So the result is `False`.', 116, [
    const Oval(110, 78, 22, 11, tint: Tint.orange, fill: .25), ...mappingMarks(const ['egg', 'salt'], const ['milk', 'egg'], const [(0, 1)], left: 75, width: 200, top: 20, height: 94, fromName: 'recipe', toName: 'kitchen'),
  ]),
  '5.3:ws4': Figure('One round of the game. The two tests come before the next guess is read.', 176, graphMarks(const {
    's': Node('show the guesses', 82, 20, look: Look.box, width: 140, tint: Tint.blue, fill: .14), 'w': Node('secret found?', 82, 88, look: Look.box, width: 140, tint: Tint.orange, fill: .18), 'l': Node('no attempts left?', 82, 156, look: Look.box, width: 140, tint: Tint.orange, fill: .18),
    'v': Node('won', 218, 88, look: Look.box, width: 60, tint: Tint.teal, fill: .18), 'd': Node('lost', 218, 156, look: Look.box, width: 60, tint: Tint.teal, fill: .18), 'r': Node('read a guess', 292, 20, look: Look.box, width: 104, tint: Tint.blue, fill: .14),
  }, const [Link('s', 'w'), Link('w', 'v', label: 'yes'), Link('w', 'l', label: 'no', side: Side.right), Link('l', 'd', label: 'yes'), Link('r', 's', label: 'again')]) + const [
    Stroke([(82, 174), (82, 175), (300, 175), (300, 40)], arrow: true), Note('no', 306, 106, side: Side.right, size: 11.5, gap: 0)]),
  '5.4:ws6': Figure('The screen shows capital letters. The result keeps the letters as they were typed.', 104, [
    ..._row('typed', 'haskell'.split(''), 2, left: 70), ..._row('screen', 'HASKELL'.split(''), 37, left: 70, tint: Tint.orange, fill: .2), ..._row('result', 'haskell'.split(''), 72, left: 70, tint: Tint.teal, fill: .2),
  ]),
  '5.5:ws4': chain('The four lines of the block, in this order.', const [('`getNat`', 'secret'), ('`getNat`', 'limit'), ('`putStrLn`', 'message'), ('`play`', 'the loop')], tints: const [Tint.blue, Tint.blue, Tint.orange, Tint.teal]),
  '5.6:ws4': Figure('The secret set is 2, 5, 9. The attempt with 1 does not count at all.', 100, [
    for (final (left, width, bad) in const [(56.0, 84.0, false), (146.0, 84.0, true), (236.0, 48.0, false)]) Box(left, 2, width, 40, tint: bad ? Tint.orange : Tint.soft, fill: .1),
    ...cellMarks(const ['2', '5'], 63, 7, width: 33.5), ...cellMarks(const ['9', '1'], 153, 7, width: 33.5, marked: const {1}), ...cellMarks(const ['9'], 243, 7, width: 33.5),
    const Stroke([(98, 46), (140, 64)], arrow: true), const Stroke([(260, 46), (218, 64)], arrow: true), ...cellMarks(const ['2', '5', '9'], 125, 68, width: 33.5, tint: Tint.teal, fill: .2),
  ]),
};

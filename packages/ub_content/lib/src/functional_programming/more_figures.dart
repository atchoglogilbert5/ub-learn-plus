import '../figure.dart';
import '../figure_kinds.dart';

/// Further drawings of Functional Programming, in the order of the lessons.
final Map<String, Figure> moreHaskellFigures = {
  '1.1:rule': Figure('Above: a condition keeps some of the numbers. Below: a form makes new ones.', 122, [
    ...cellMarks(const ['1', '2', '3', '4', '5', '6'], 2, 4, marked: const {1, 3, 5}), const Note('keep the even ones', 222, 18, side: Side.right, gap: 0, size: 12),
    ...cellMarks(const ['1', '2', '3'], 2, 90), const Stroke([(114, 104), (170, 104)], arrow: true), const Note(r'$2n$', 142, 102, side: Side.above),
    ...cellMarks(const ['2', '4', '6'], 180, 90, tint: Tint.orange, fill: .25),
  ]),
  '1.2:roles': Figure(r'The $x$ in the body belongs to $\lambda x$. The $a$ has no lambda, so its value comes from outside.', 108, [
    ...cellMarks(const [r'$\lambda x$', r'$\to$', r'$x$', '+', r'$a$'], 70, 44, width: 38, marked: const {4}, size: 15),
    const Stroke([(170, 42), (170, 28), (90, 28), (90, 42)], tint: Tint.blue, arrow: true), const Note('bound', 130, 25, side: Side.above, size: 12),
    const Stroke([(300, 58), (276, 58)], tint: Tint.orange, arrow: true), const Note('outside', 303, 58, side: Side.right, size: 12, gap: 0), const Note('free', 253, 74, side: Side.below, size: 12),
  ]),
  '1.3:left': Figure(r'$f$ takes $x$ first. The result of this takes $y$.', 74, const [
    Box(80, 2, 190, 70, tint: Tint.soft, fill: .06), Box(92, 14, 108, 46, tint: Tint.blue, fill: .16), Note(r'$f$', 122, 37, size: 17), Note(r'$x$', 168, 37, size: 17), Note(r'$y$', 236, 37, size: 17),
  ]),
  '1.3:lines': ladder('Each line removes one lambda. The arithmetic comes last.', const [
    ('start', r'$(\lambda x\to(\lambda y\to x\cdot y))\,3\,4$'), (r'$x$ becomes 3', r'$(\lambda y\to 3\cdot y)\,4$'), (r'$y$ becomes 4', r'$3\cdot 4$'), ('calculate', r'$12$'),
  ], box: 112, step: 46, tints: const [Tint.soft, Tint.blue, Tint.blue, Tint.orange]),
  '1.4:letters': logicTable('The letters `a` and `b` may stand for any types. But `b` in the result is the same type as in the pair.', const ['pair', 'a', 'b', 'result'],
    const ['(3,True) Int Bool Bool', "('x',7) Char Int Int", '(2.5,4) Double Int Int'], tints: tintColumns(3, const {2: Tint.orange, 3: Tint.orange}), weights: const [1.2, 1, 1, 1]),
  '2.1:endless': chain('Without a base case the number becomes smaller for ever. The calculation never ends.', const [('2', ''), ('1', ''), ('0', ''), ('−1', ''), ('−2', ''), ('…', '')], tints: const [Tint.blue, Tint.blue, Tint.blue, Tint.orange, Tint.orange, Tint.orange]),
  '2.2:hits': Figure('Counting the zeros: each hit adds 1, everything else adds 0. The empty list at the end gives 0.', 98, [
    ...cellMarks(const ['0', '4', '0', '7', '[]'], 40, 4, width: 50, marked: const {0, 2}), for (final (i, n) in const ['1', '0', '1', '0', '0'].indexed) Note(n, 65 + i * 53, 52, bold: n == '1'),
    for (var i = 0; i < 4; i++) Note('+', 91.5 + i * 53, 52), const Note('= 2', 171, 84, bold: true, size: 15),
  ]),
  '2.3:keep': Figure('The condition is tested for each element. Only 5 and 4 pass, in the same order.', 122, [
    ...cellMarks(const ['5', '1', '4', '2'], 100, 4, marked: const {0, 2}), const Note('list', 90, 18, side: Side.left, gap: 0), const Note('> 3 ?', 90, 48, side: Side.left, gap: 0),
    for (final (i, yes) in const [true, false, true, false].indexed) ...[Note(yes ? 'yes' : 'no', 116 + i * 35, 48, size: 12, bold: yes)],
    const Stroke([(116, 60), (116, 86)], arrow: true), const Stroke([(182, 60), (156, 86)], arrow: true), ...cellMarks(const ['5', '4'], 100, 90, tint: Tint.orange, fill: .25), const Note('result', 90, 104, side: Side.left, gap: 0),
  ]),
  '2.4:divide': Figure('The same numbers with other brackets. Left `foldr`, right `foldl`, both with the start value 1.', 142, [
    ...treeMarks(const Branch('4', [Branch('8', [], Tint.blue), Branch('2', [Branch('2', [], Tint.blue), Branch('1', [], Tint.orange, .2)])]), left: 0, right: 165, top: 22, level: 48),
    ...treeMarks(const Branch('0.0625', [Branch('0.125', [Branch('1', [], Tint.orange, .2), Branch('8', [], Tint.blue)]), Branch('2', [], Tint.blue)]), left: 185, right: 350, top: 22, level: 48),
  ]),
  '3.1:apart': grid('The pattern lies on top of the value. `b` gets the brand, and the underscore ignores the gears.', const [['Bike', '"Volt"', '7'], ['Bike', 'b', '_']], rows: const ['value', 'pattern'], columns: const ['constructor', 'field 1', 'field 2'], names: 64, row: 34, marked: const {(0, 1), (1, 1)}),
  '3.2:empty': tree('The leaf 8 as Haskell sees it: a node with two empty subtrees.', const Branch('8', [Branch('Empty', [], Tint.soft), Branch('Empty', [], Tint.soft)], Tint.orange, .2)),
  '3.2:neighbours': Figure('Each comparison shares one number with the next one. So no gap remains between the pairs.', 78, [
    ...cellMarks(const ['1', '4', '6', '9'], 71, 4, width: 50), for (var i = 0; i < 3; i++) ...[Stroke([(98 + i * 53, 38 + (i % 2) * 6), (98 + i * 53, 44 + (i % 2) * 6), (147 + i * 53, 44 + (i % 2) * 6), (147 + i * 53, 38 + (i % 2) * 6)], tint: i % 2 == 0 ? Tint.blue : Tint.orange), Note(const ['1 < 4', '4 < 6', '6 < 9'][i], 122.5 + i * 53, 54, side: Side.below, size: 11.5)],
  ]),
  '3.3:parts': Figure('Read it from the right: take each `n` from the list and calculate the output.', 126, [
    const Box(20, 26, 90, 36, tint: Tint.orange, fill: .18), const Note('2 * n', 65, 44, size: 15), const Note('|', 126, 44, size: 18), const Box(142, 26, 180, 36, tint: Tint.blue, fill: .14), const Note('n <- [1, 2, 3]', 232, 44, size: 15),
    const Note('output', 65, 22, side: Side.above, size: 12), const Note('generator', 232, 22, side: Side.above, size: 12),
    for (var i = 1; i <= 3; i++) ...[Note('$i', 44.0 + (i - 1) * 100, 104), Stroke([(56.0 + (i - 1) * 100, 104), (84.0 + (i - 1) * 100, 104)], arrow: true), Note('${2 * i}', 98.0 + (i - 1) * 100, 104, bold: true)],
  ]),
  '3.4:before': logicTable('For `[x + 1 | x <- xs, even x]` the guard looks at the old value. So 2 and 4 pass and become 3 and 5.', const ['x', 'even x', 'x + 1', 'result'],
    const ['1 no 2 –', '2 yes 3 3', '3 no 4 –', '4 yes 5 5'], tints: const {(1, 0): Tint.blue, (1, 1): Tint.blue, (1, 3): Tint.orange, (3, 0): Tint.blue, (3, 1): Tint.blue, (3, 3): Tint.orange}),
  '3.4:smaller': logicTable('Only the pairs above the diagonal have x < y. Each combination appears once.', const ['x', 'y = 1', 'y = 2', 'y = 3', 'y = 4'],
    const ['1 – (1,2) (1,3) (1,4)', '2 – – (2,3) (2,4)', '3 – – – (3,4)'], tints: const {(0, 2): Tint.blue, (0, 3): Tint.blue, (0, 4): Tint.blue, (1, 3): Tint.blue, (1, 4): Tint.blue, (2, 4): Tint.blue}),
  '3.4:index': logicTable('The guard tests the element, but the output is its index. The result is `[1,3]`.', const ['index i', 'element x', 'x > 9', 'output'],
    const ['0 4 no –', '1 12 yes 1', '2 9 no –', '3 30 yes 3'], tints: const {(1, 1): Tint.blue, (1, 2): Tint.blue, (1, 3): Tint.orange, (3, 1): Tint.blue, (3, 2): Tint.blue, (3, 3): Tint.orange}),
  '4.1:allowed': logicTable('Only operations with a positive whole result are allowed.', const ['operation', 'value', 'allowed?'], const [r'$5-3$ 2 yes', r'$3-5$ −2 no', r'$6:3$ 2 yes', r'$6:4$ 1.5 no'],
    tints: const {(0, 2): Tint.blue, (1, 2): Tint.orange, (2, 2): Tint.blue, (3, 2): Tint.orange}),
  '4.1:cuts': Figure('Three numbers can be cut at two places. No part may be empty.', 72, [
    ...cellMarks(const ['1'], 20, 4, tint: Tint.blue), ...cellMarks(const ['2', '3'], 76, 4, tint: Tint.orange, fill: .2), ...cellMarks(const ['1', '2'], 200, 4, tint: Tint.blue), ...cellMarks(const ['3'], 291, 4, tint: Tint.orange, fill: .2),
    const Note('[1] and [2,3]', 83, 42, side: Side.below), const Note('[1,2] and [3]', 262, 42, side: Side.below),
  ]),
  '4.2:passes': columns('A list in the wrong order: each new element passes all earlier ones. Together 0 + 1 + 2 + 3 = 6 comparisons.', [
    for (final (i, n) in const ['first', 'second', 'third', 'fourth'].indexed) column(n, i.toDouble(), '$i', tint: i == 3 ? Tint.orange : Tint.blue),
  ], height: 150),
  '4.2:levels': tree('Quicksort of `[5,2,8,1,9]` with the first element as pivot. Each node is one pivot. Read from left to right: 1, 2, 5, 8, 9.', const Branch('5', [Branch('2', [Branch('1', [], Tint.blue), Branch('[]', [], Tint.soft)], Tint.blue), Branch('8', [Branch('[]', [], Tint.soft), Branch('9', [], Tint.blue)], Tint.blue)], Tint.orange, .2)),
  '4.3:sides': Figure('Every element goes into exactly one part. An element equal to the pivot goes to the right.', 86, [
    ...cellMarks(const ['2', '1'], 24, 26), ...cellMarks(const ['5'], 134, 26, marked: const {0}), ...cellMarks(const ['8', '5', '9'], 212, 26, tint: Tint.teal),
    const Note('x < 5', 57, 20, side: Side.above), const Note('pivot', 150, 20, side: Side.above), const Note('x >= 5', 264, 20, side: Side.above), const Note('++', 112, 40, bold: true), const Note('++', 189, 40, bold: true),
    const Note('sort again', 57, 60, side: Side.below, size: 12), const Note('finished', 150, 60, side: Side.below, size: 12), const Note('sort again', 264, 60, side: Side.below, size: 12),
  ]),
  '4.4:reading': Figure('Left, root, right: the traversal meets the values from the smallest to the largest.', 190, [
    ...treeMarks(const Branch('5', [Branch('2', [Branch('1', [], Tint.blue), Branch('3', [], Tint.blue)], Tint.blue), Branch('8', [Branch('7', [], Tint.blue), Branch('9', [], Tint.blue)], Tint.blue)], Tint.orange, .2)),
    ...cellMarks(const ['1', '2', '3', '5', '7', '8', '9'], 54, 158, marked: const {3}),
  ]),
  '4.4:fold': Figure('Building the tree from `[2,5,3]`. The last element 3 comes first and becomes the root.', 116, [
    ...treeMarks(const Branch('3', [], Tint.orange, .2), left: 0, right: 80, top: 22), ...treeMarks(const Branch('3', [Branch('[]', [], Tint.soft), Branch('5', [], Tint.blue)]), left: 90, right: 200, top: 22),
    ...treeMarks(const Branch('3', [Branch('2', [], Tint.orange, .2), Branch('5', [], Tint.blue)]), left: 225, right: 345, top: 22),
    const Note('insert 3', 40, 94, side: Side.below, size: 12), const Note('insert 5', 145, 94, side: Side.below, size: 12), const Note('insert 2', 285, 94, side: Side.below, size: 12),
  ]),
  '5.1:replace': Figure('In the output the `if` replaces a character. As a guard the same test would remove it.', 122, [
    for (final (r, (name, text)) in const [('text', 'Room 12'), ('if', 'Room ##'), ('guard', 'Room ')].indexed) ...[
      Note(name, 58, 18 + r * 42.0, side: Side.left, gap: 0, bold: r > 0), ...cellMarks(text.split(''), 72, 4 + r * 42.0, tint: r == 0 ? Tint.soft : Tint.blue, marked: r == 1 ? const {5, 6} : const {}),
    ],
  ]),
  '5.2:sections': logicTable('The open side decides. The same argument 3 gives different results.', const ['section', 'means', 'with 3'], const [r'(2 ^) $2^{x}$ 8', r'(^ 2) $x^{2}$ 9', r'(> 5) $x>5$ False', r'(5 >) $5>x$ True'],
    tints: tintColumns(4, const {2: Tint.blue})),
  '5.3:rounds': ladder('Nothing is changed. Every round calls the loop again with a longer list.', const [('loop []', 'input 4'), ('loop [4]', 'input 7'), ('loop [7,4]', 'input 9'), ('loop [9,7,4]', 'three inputs: end')], step: 46, tints: const [Tint.blue, Tint.blue, Tint.blue, Tint.orange]),
};

import '../figure.dart';
import '../figure_kinds.dart';

Branch _n(int value, [List<Branch> children = const [], bool marked = false]) => Branch('$value', children, marked ? Tint.orange : Tint.blue, marked ? .28 : .14);

/// Two lists with an arrow between elements that belong together.
List<Mark> _step(String code, List<String> from, List<(int, int)> arrows, List<String> to, double left, {Set<int> dropped = const {}}) => [
  ...cellMarks(from, left, 26, width: 34, marked: dropped), ...cellMarks(to, left, 88, width: 34, tint: Tint.teal, fill: .2),
  for (final (a, b) in arrows) Stroke([(left + 17 + a * 37, 57), (left + 17 + b * 37, 84)], arrow: true),
  Note(code, left + from.length * 18.5 - 1, 20, side: Side.above, gap: 3),
];

/// The drawings of Functional Programming, by the block behind which they stand.
final Map<String, Figure> haskellFigures = {
  '1.1:t0': chain(r'Set.', [(r'1,2,2', ''), (r'{1,2}', '')], size: 11),
  '1.2:t0': chain(r'Lambda expression.', [(r'Input 4', ''), (r'Add 1', ''), (r'5', '')], size: 11),
  '1.2:t2': chain(r'Free variable.', [(r'x plus y', ''), (r'Bind x', ''), (r'y stays free', '')], size: 11),
  '1.3:t0': chain(r'Function application.', [(r'f and x', ''), (r'f x', ''), (r'Apply to y', '')], size: 11),
  '1.4:t1': chain(r'List type.', [(r'[2,5]', ''), (r'[Int]', '')], size: 11),
  '1.4:t2': chain(r'Tuple type.', [(r'(3, True)', ''), (r'(Int, Bool)', '')], size: 11),
  '1.5:t0': chain(r'Conditional expression.', [(r'Condition', ''), (r'True or false', ''), (r'One result', '')], size: 11),
  '1.5:t1': chain(r'Pattern matching.', [(r'(3,0)', ''), (r'(_,0)', ''), (r'Match', '')], size: 11),
  '1.6:t0': chain(r'Exclusive or.', [(r'True, False', ''), (r'Different', ''), (r'True', '')], size: 11),
  '2.1:t1': chain(r'Base case.', [(r'0!', ''), (r'1', '')], size: 11),
  '2.2:t1': chain(r'Element removal.', [(r'[2,1,2]', ''), (r'Skip each 2', ''), (r'[1]', '')], size: 11),
  '2.2:t2': chain(r'Position comparison.', [(r'[a,b] and [a]', ''), (r'One pair', ''), (r'Stop', '')], size: 11),
  '2.3:t1': chain(r'Predicate.', [(r'[1,2,3]', ''), (r'Even', ''), (r'[2]', '')], size: 11),
  '3.1:t0': chain(r'Type alias.', [(r'BookId', ''), (r'Int', '')], size: 11),
  '3.3:t1': chain(r'Generator.', [(r'x fixed', ''), (r'All y', ''), (r'Next x', '')], size: 11),
  '4.1:t1': chain(r'Permutation.', [(r'[2,3]', ''), (r'[2,3] or [3,2]', '')], size: 11),
  '4.2:t8': chain(r'Comparison cost.', [(r'5 items', ''), (r'4 remain', ''), (r'3 remain', '')], size: 11),
  '4.3:t0': chain(r'Descending order.', [(r'2,5,1', ''), (r'5,2,1', '')], size: 11),
  '4.3:t1': chain(r'Last pivot.', [(r'[4,1,3]', ''), (r'Pivot 3', ''), (r'Rest [4,1]', '')], size: 11),
  '5.1:t1': chain(r'Membership test.', [(r'letter t', ''), (r'In guesses?', ''), (r't or dash', '')], size: 11),
  '5.3:t0': chain(r'IO action.', [(r'Read character', ''), (r'IO Char', '')], size: 11),
  '5.3:t2': chain(r'Do block.', [(r'Print', ''), (r'Read', ''), (r'Update', '')], size: 11),
  '5.4:t0': chain(r'Hidden input.', [(r'Key press', ''), (r'getCh', ''), (r'Hidden letter', '')], size: 11),
  '5.4:t1': chain(r'Line ending.', [(r'Enter', ''), (r'Stop', '')], size: 11),
  '5.6:t0': chain(r'Batch input.', [(r'Guess abc', ''), (r'One fails', ''), (r'Reveal none', '')], size: 11),

  '1.1:t2': grid(r'$\{1,2,3\}\times\{a,b\}$: every number with every letter gives $3\cdot 2=6$ pairs.', const [
    [r'$(1,a)$', r'$(2,a)$', r'$(3,a)$'], [r'$(1,b)$', r'$(2,b)$', r'$(3,b)$']], columns: ['1', '2', '3'], rows: ['a', 'b'], names: 30, row: 36),
  '1.1:t3': Figure('Left: one arrow from each input, a function. Right: the input 2 has two results, no function.', 132, [
    ...mappingMarks(const ['1', '2', '3'], const ['a', 'b'], const [(0, 0), (1, 1), (2, 1)], left: 5, width: 150, top: 2, height: 128),
    ...mappingMarks(const ['1', '2', '3'], const ['a', 'b'], const [(0, 0), (1, 0), (1, 1), (2, 1)], left: 195, width: 150, top: 2, height: 128),
  ]),
  '1.2:t3': ladder('Each argument removes one lambda. What is left is again a function, until the result appears.', const [
    (r'`\x -> \y -> x+y`', 'waits for x, gets 3'), (r'`\y -> 3+y`', 'waits for y, gets 5'), ('`8`', 'the result')], box: 160, tints: [Tint.blue, Tint.blue, Tint.teal]),
  '1.4:t3': chain('The types from left to right: what goes in, and at the end what comes out.', const [('`String`', '1st parameter\ntext'), ('`Int`', '2nd parameter\nn'), ('`Bool`', 'result')], tints: [Tint.blue, Tint.blue, Tint.teal]),
  '1.5:t2': Figure('The questions are asked from top to bottom. The first yes decides.', 144, graphMarks(const {
    'a': Node('`n < 0` ?', 80, 20, look: Look.box, width: 120, tint: Tint.blue, fill: .14), 'b': Node('`n == 0` ?', 80, 72, look: Look.box, width: 120, tint: Tint.blue, fill: .14), 'c': Node('`otherwise`', 80, 124, look: Look.box, width: 120, tint: Tint.blue, fill: .14),
    'x': Node('`"minus"`', 285, 20, look: Look.box, width: 90, tint: Tint.teal, fill: .16), 'y': Node('`"zero"`', 285, 72, look: Look.box, width: 90, tint: Tint.teal, fill: .16), 'z': Node('`"plus"`', 285, 124, look: Look.box, width: 90, tint: Tint.teal, fill: .16),
  }, const [Link('a', 'x', label: 'yes'), Link('b', 'y', label: 'yes'), Link('c', 'z', label: 'always'), Link('a', 'b', label: 'no', side: Side.right), Link('b', 'c', label: 'no', side: Side.right)])),
  '2.1:t2': Figure('Down to the base case, then back up with the results.', 176, [
    for (final (i, (call, result)) in const [('`power2 3`', '8'), ('`power2 2`', '4'), ('`power2 1`', '2'), ('`power2 0`', '1')].indexed) if (i * 46.0 + 1 case final top) ...[
      Box(70, top, 110, 32, tint: i == 3 ? Tint.orange : Tint.blue, fill: .16), Note(call, 125, top + 16), Box(220, top, 60, 32, tint: Tint.teal, fill: .16), Note(result, 250, top + 16, bold: true),
      if (i < 3) ...[Stroke([(125, top + 34), (125, top + 44)], arrow: true), Stroke([(250, top + 44), (250, top + 34)], arrow: true), Note(r'$\cdot 2$', 256, top + 39, side: Side.right, size: 12)],
    ],
    const Stroke([(184, 155), (216, 155)], arrow: true), const Note('calls', 60, 72, side: Side.left, size: 12), const Note('results', 296, 72, side: Side.right, size: 12), const Note('base case', 64, 155, side: Side.left, size: 12, gap: 3),
  ]),
  '2.2:t0': Figure('The list `[1,2,3]` is really `1:(2:(3:[]))`. Each box knows only the rest behind it.', 90, [
    for (final (i, value) in const ['1', '2', '3'].indexed) if (4.0 + i * 98 case final x) ...[
      Box(x, 26, 66, 32, tint: Tint.blue, fill: .14), Stroke([(x + 34, 26), (x + 34, 58)], tint: Tint.blue), Note(value, x + 17, 42, bold: true), Oval(x + 50, 42, 3.5, 3.5, fill: 1, line: false), Stroke([(x + 50, 42), (x + 94, 42)], arrow: true),
    ],
    const Note('`[]`', 318, 42, size: 14), const Note('`x`', 21, 26, side: Side.above, gap: 3), const Stroke([(102, 66), (102, 72), (334, 72), (334, 66)], tint: Tint.soft), const Note('`xs`', 218, 72, side: Side.below, gap: 1),
  ]),
  '2.3:t0': Figure('Left every input has a result: total. Right the input 0 has none: partial.', 132, [
    ...mappingMarks(const ['0', '1', '2'], const ['a', 'b'], const [(0, 0), (1, 1), (2, 1)], left: 5, width: 150, top: 2, height: 128),
    const Oval(224, 34, 11, 9, tint: Tint.orange, fill: .25), ...mappingMarks(const ['0', '1', '2'], const ['a', 'b'], const [(1, 0), (2, 1)], left: 195, width: 150, top: 2, height: 128),
  ]),
  '2.4:t1': Figure('`map` changes every element and keeps the length. `filter` changes nothing but leaves some out.', 120, [
    ..._step('`map (+1)`', const ['1', '2', '3'], const [(0, 0), (1, 1), (2, 2)], const ['2', '3', '4'], 24), ..._step('`filter odd`', const ['1', '2', '3'], const [(0, 0), (2, 1)], const ['1', '3'], 216, dropped: const {1}),
  ]),
  '2.4:t2': Figure('`foldr` starts at the right end with v, `foldl` at the left end.', 200, [
    ...treeMarks(const Branch(r'$\oplus$', [Branch('a', [], Tint.blue, .14), Branch(r'$\oplus$', [Branch('b', [], Tint.blue, .14), Branch(r'$\oplus$', [Branch('c', [], Tint.blue, .14), Branch('v', [], Tint.orange, .25)])])]), left: 0, right: 165, top: 42, level: 46),
    ...treeMarks(const Branch(r'$\oplus$', [Branch(r'$\oplus$', [Branch(r'$\oplus$', [Branch('v', [], Tint.orange, .25), Branch('a', [], Tint.blue, .14)]), Branch('b', [], Tint.blue, .14)]), Branch('c', [], Tint.blue, .14)]), left: 185, right: 350, top: 42, level: 46),
    const Note('`foldr`', 82, 2, side: Side.below, gap: 0), const Note('`foldl`', 268, 2, side: Side.below, gap: 0),
  ]),
  '3.1:t3': tree('A shape is either a circle or a rectangle. Below each constructor stand its stored values.',
    const Branch('`Shape`', [Branch('`Circle`', [Branch('`Double`')], Tint.blue, .14), Branch('`Rectangle`', [Branch('`Double`'), Branch('`Double`')], Tint.blue, .14)], Tint.text), look: Look.box),
  '3.2:t2': tree('A `Tree Int`: 5 (orange) is the root, 1, 4 and 8 are leaves.', _n(5, [_n(3, [_n(1), _n(4)]), _n(8)], true), loose: 1.9),
  '3.2:t3': tree('Searching 6: larger than 5, so right. Smaller than 8, so left. Found after two steps.',
    _n(5, [_n(3, [_n(1), _n(4)]), _n(8, [_n(6, const [], true), _n(9)], true)], true), loose: 2),
  '3.3:t2': Figure('The guard lets 8, 9 and 10 pass. All other values fall out.', 70, [
    ...cellMarks(const ['1', '2', '3', '4', '5', '6', '7', '8', '9', '10'], 1, 1, width: 31.8, height: 26, tint: Tint.soft), 
    for (final i in const [7, 8, 9]) ...[Stroke([(17 + i * 34.8, 29), (17 + i * 34.8, 41)], arrow: true), ...cellMarks(['${i + 1}'], 1 + i * 34.8, 43, width: 31.8, height: 26, tint: Tint.teal, fill: .2)],
    const Note('`x > 7`', 236, 56, side: Side.left),
  ]),
  '3.4:t1': Figure('Like a zip fastener: always one from the top and one from the bottom.', 128, [
    ...cellMarks(const ['0', '1', '2', '3', '…'], 14, 2, width: 62), ...cellMarks(const ["`'a'`", "`'b'`", "`'c'`"], 14, 36, width: 62, tint: Tint.orange),
    for (var i = 0; i < 3; i++) Stroke([(45 + i * 65, 68), (45 + i * 65, 90)], arrow: true),
    ...cellMarks(const ["`(0,'a')`", "`(1,'b')`", "`(2,'c')`"], 14, 96, width: 62, tint: Tint.teal, fill: .2, size: 11.5),
  ]),
  '4.1:t3': tree(r'The expression $(2+3)\cdot 4$. The numbers are leaves, the operations are nodes.', const Branch('`Mul`', [Branch('`Add`', [Branch('2', [], Tint.teal, .18), Branch('3', [], Tint.teal, .18)], Tint.blue, .14), Branch('4', [], Tint.teal, .18)], Tint.blue, .14), loose: 1.9),
  '4.2:t4': Figure('Each step moves one number from the unsorted part (grey) into the sorted part (blue).', 166, [
    for (final (i, row) in const [['4', '7', '1', '9'], ['4', '7', '1', '9'], ['4', '7', '1', '9'], ['1', '4', '7', '9'], ['1', '4', '7', '9']].indexed) for (final (j, value) in row.indexed) ...[
      Box(110 + j * 40, 1 + i * 33, 36, 27, tint: j < i ? Tint.blue : Tint.soft, fill: j < i ? .22 : .07, radius: 4), Note(value, 128 + j * 40, 14.5 + i * 33),
    ],
    for (var i = 0; i < 5; i++) Note(i == 0 ? 'start' : 'step $i', 102, 14.5 + i * 33, side: Side.left, size: 12, gap: 2),
  ]),
  '4.2:es2': Figure('The pivots are orange. Read from left to right, the result is sorted: 1, 4, 7, 9.', 142, [
    ...cellMarks(const ['4', '7', '1', '9'], 103, 2, marked: const {0}), ...cellMarks(const ['1'], 70, 58, tint: Tint.teal, fill: .2), ...cellMarks(const ['4'], 142, 58, tint: Tint.orange, fill: .25), ...cellMarks(const ['7', '9'], 212, 58, marked: const {0}),
    ...cellMarks(const ['7'], 194, 112, tint: Tint.orange, fill: .25), ...cellMarks(const ['9'], 266, 112, tint: Tint.teal, fill: .2),
    const Stroke([(150, 33), (92, 54)], arrow: true), const Stroke([(164, 33), (160, 54)], arrow: true), const Stroke([(188, 33), (240, 54)], arrow: true), const Stroke([(238, 89), (214, 108)], arrow: true), const Stroke([(256, 89), (278, 108)], arrow: true),
  ]),
  '4.4:t0': Figure('The same four numbers. Left mixed order, right already sorted: the tree becomes a list.', 186, [
    ...graphMarks(const {'5': Node('5', 85, 42, tint: Tint.blue, fill: .14), '2': Node('2', 48, 88, tint: Tint.blue, fill: .14), '8': Node('8', 122, 88, tint: Tint.blue, fill: .14), '6': Node('6', 98, 134, tint: Tint.blue, fill: .14)},
      const [Link('5', '2', arrow: false), Link('5', '8', arrow: false), Link('8', '6', arrow: false)]),
    ...graphMarks({for (final (i, value) in const ['2', '5', '6', '8'].indexed) value: Node(value, 212 + i * 34, 42 + i * 42, tint: Tint.orange, fill: .2)}, const [Link('2', '5', arrow: false), Link('5', '6', arrow: false), Link('6', '8', arrow: false)]),
    const Note('5, 2, 8, 6', 85, 2, side: Side.below, size: 12, gap: 0, bold: true), const Note('2, 5, 6, 8', 262, 2, side: Side.below, size: 12, gap: 0, bold: true),
  ]),
  '5.1:t0': chain('The calculating part in the middle never touches the keyboard or the screen.', const [('Read', 'interactive'), ('Calculate', 'pure'), ('Print', 'interactive')], tints: [Tint.orange, Tint.blue, Tint.orange]),
  '5.3:es1': Figure('The action calls itself with a larger number until the line is empty.', 128, graphMarks(const {
    'r': Node('read a line', 80, 22, look: Look.box, width: 110, tint: Tint.blue, fill: .14), 'q': Node('empty?', 80, 106, look: Look.box, width: 110, tint: Tint.orange, fill: .18),
    'n': Node('`n + 1`', 270, 22, look: Look.box, width: 90, tint: Tint.blue, fill: .14), 'p': Node('print n', 270, 106, look: Look.box, width: 90, tint: Tint.teal, fill: .18),
  }, const [Link('r', 'q'), Link('q', 'p', label: 'yes', side: Side.below), Link('q', 'n', label: 'no', side: Side.aboveLeft), Link('n', 'r', label: 'again')])),
  '5.6:t1': Figure('`concat` removes the inner borders, and the characters stay in their order.', 98, [
    for (final (left, width) in const [(76.0, 84.0), (166.0, 42.0), (214.0, 84.0)]) Box(left, 2, width, 40, tint: Tint.soft, fill: .1),
    ...cellMarks(const ['a', 'b'], 83, 8, width: 33.5), ...cellMarks(const ['c'], 170, 8, width: 34), ...cellMarks(const ['d', 'e'], 221, 8, width: 33.5), const Stroke([(187, 46), (187, 62)], arrow: true),
    ...cellMarks(const ['a', 'b', 'c', 'd', 'e'], 96, 66, width: 34, tint: Tint.teal, fill: .2),
  ]),
  '1.3:t2': Figure('The argument 4 takes the place of x, and the lambda disappears.', 112, [
    ...cellMarks(const [r'$\lambda x\to$', r'$2\cdot$', r'$x$', r'$+1$'], 40, 24, width: 52, marked: const {2}), ...cellMarks(const ['4'], 276, 24, width: 40, tint: Tint.orange, fill: .25),
    const Stroke([(296, 21), (290, 8), (262, 3), (208, 3), (182, 8), (176, 20)], tint: Tint.orange, arrow: true), const Stroke([(176, 57), (176, 75)], arrow: true),
    ...cellMarks(const [r'$2\cdot$', '4', r'$+1$'], 95, 79, width: 52, tint: Tint.teal, fill: .16),
  ]),
  '1.3:t3': Figure('Each argument leads one step further. With only one argument the result is still a function.', 74, graphMarks(const {
    'a': Node('`add`', 40, 26, look: Look.box, width: 74, tint: Tint.blue, fill: .14, note: 'waits for two', side: Side.below), 'b': Node('`addTen`', 180, 26, look: Look.box, width: 84, tint: Tint.blue, fill: .14, note: 'waits for one', side: Side.below),
    'c': Node('15', 312, 26, look: Look.box, width: 60, tint: Tint.teal, fill: .2, note: 'a number', side: Side.below)}, const [Link('a', 'b', label: '10'), Link('b', 'c', label: '5')])),
  '1.6:es0': grid('Only one field is False. So one equation is enough for it, and one for all the others.', const [['True', 'True'], ['True', 'False']],
    columns: const ['b = True', 'b = False'], rows: const ['a = True', 'a = False'], names: 74, row: 36, marked: const {(0, 0), (0, 1), (1, 0)}),
  '4.3:es0': Figure('The 3 moves to the right until the next number is not smaller.', 104, [
    for (final (i, (row, at, why)) in const [(['3', '1', '2', '4'], 0, '1 is smaller: go on'), (['1', '3', '2', '4'], 1, '2 is smaller: go on'), (['1', '2', '3', '4'], 2, '4 is not: stop')].indexed) ...[
      ...cellMarks(row, 40, 2 + i * 35, marked: {at}), Note(why, 200, 17 + i * 35, side: Side.right, size: 12)],
  ]),
  '5.2:t1': Figure('First the predicate is applied to every element. Then `all` needs every True, `any` needs one.', 132, [
    for (final (left, name, numbers, truth, result) in const [(14.0, '`all even`', ['2', '4', '6'], 'True', 'True'), (194.0, '`any even`', ['1', '3', '5'], 'False', 'False')]) ...[
      Note(name, left + 70, 18, side: Side.above, gap: 2), ...cellMarks(numbers, left, 24, width: 44), for (var i = 0; i < 3; i++) Note(truth, left + 22 + i * 47, 68, size: 12),
      Stroke([(left + 70, 80), (left + 70, 96)], arrow: true), ...cellMarks([result], left + 40, 100, width: 60, tint: result == 'True' ? Tint.teal : Tint.orange, fill: .2)],
  ]),
  '5.4:es1': Figure('Every call reads one character. On the way back the text grows from right to left.', 132, [
    for (final (i, (call, result)) in const [("reads `'a'`", '`"ab"`'), ("reads `'b'`", '`"b"`'), ('reads Enter', '`""`')].indexed) if (i * 48.0 + 1 case final top) ...[
      Box(60, top, 120, 32, tint: i == 2 ? Tint.orange : Tint.blue, fill: .16), Note(call, 120, top + 16), Box(220, top, 70, 32, tint: Tint.teal, fill: .16), Note(result, 255, top + 16),
      if (i < 2) ...[Stroke([(120, top + 34), (120, top + 46)], arrow: true), Stroke([(255, top + 46), (255, top + 34)], arrow: true)]],
    const Stroke([(184, 113), (216, 113)], arrow: true), const Note('calls', 50, 65, side: Side.left, size: 12), const Note('results', 296, 65, side: Side.right, size: 12),
  ]),
  '5.5:t0': Figure('Only a text of digits leads out of the loop. Everything else is asked again.', 122, graphMarks(const {
    'r': Node('read a line', 75, 20, look: Look.box, width: 110, tint: Tint.blue, fill: .14), 'q': Node('only digits?', 75, 100, look: Look.box, width: 110, tint: Tint.orange, fill: .18),
    'm': Node('message', 275, 20, look: Look.box, width: 96, tint: Tint.blue, fill: .14), 'n': Node('the number', 275, 100, look: Look.box, width: 96, tint: Tint.teal, fill: .18),
  }, const [Link('r', 'q'), Link('q', 'n', label: 'yes', side: Side.below), Link('q', 'm', label: 'no', side: Side.aboveLeft), Link('m', 'r', label: 'again')])),
};

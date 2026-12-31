import '../figure.dart';
import '../figure_kinds.dart';

const _start = Tint.blue, _end = Tint.orange;

/// Clauses with lines down to the clauses that follow from them, and the empty clause at the bottom.
Figure _resolution(String caption, List<(String, double)> clauses, List<(String, double, int, int)> results) => Figure(caption, 146, graphMarks({
  for (final (i, (text, x)) in clauses.indexed) '$i': Node(text, x, 18, look: Look.box, width: clauses.length > 3 ? 80 : 90, tint: _start, fill: .12),
  for (final (i, (text, x, _, _)) in results.indexed)
    '${clauses.length + i}': Node(text, x, i == results.length - 1 ? 128 : 74, look: Look.box, width: 60, tint: i == results.length - 1 ? _end : Tint.text, fill: i == results.length - 1 ? .25 : 0),
}, [for (final (i, (_, _, a, b)) in results.indexed) ...[Link('$a', '${clauses.length + i}', arrow: false), Link('$b', '${clauses.length + i}', arrow: false)]]));

/// Dots in a row, joined by lines.
List<Mark> _line(double left, double y, int count, {Set<int> leaves = const {}, Tint tint = Tint.text}) => graphMarks({
  for (var i = 0; i < count; i++) '$i': Node('', left + i * 26, y, look: Look.dot, tint: tint),
  for (final i in leaves) 'l$i': Node('', left + i * 26, y - 22, look: Look.dot, tint: Tint.orange),
}, [for (var i = 1; i < count; i++) Link('${i - 1}', '$i', arrow: false), for (final i in leaves) Link('$i', 'l$i', arrow: false)]);

/// The drawings in the practice tasks of Formal Logic, by the block behind which they stand.
final Map<String, Figure> logicPracticeFigures = {
  '1.4:ms2': tree(r'$A\lor B$ with NAND only: each letter meets itself, then the two results meet.',
    const Branch(r'$\mid$', [Branch(r'$\mid$', [Branch(r'$A$', [], Tint.blue, .14), Branch(r'$A$', [], Tint.blue, .14)]), Branch(r'$\mid$', [Branch(r'$B$', [], Tint.blue, .14), Branch(r'$B$', [], Tint.blue, .14)])])),
  '2.4:ms2': Figure('Neighbours must differ. The third corner touches a 0 and a 1, so no value is left for it.', 122, graphMarks(const {
    'a': Node(r'$A=1$', 95, 98, tint: Tint.blue, fill: .2, width: 60), 'b': Node(r'$B=0$', 255, 98, tint: Tint.teal, fill: .2, width: 60), 'c': Node(r'$C=\,?$', 175, 20, tint: Tint.orange, fill: .25, width: 60),
  }, const [Link('a', 'b', arrow: false, label: r'$F_1$'), Link('b', 'c', arrow: false), Link('a', 'c', arrow: false)]) + const [Note(r'$F_2$', 232, 56), Note(r'$F_3$', 118, 56)]),
  '3.2:ms0': Figure(r'The marks reach both B and C. But $\neg B\lor\neg C$ does not allow both.', 92, graphMarks(const {
    'a': Node(r'$A$', 40, 30, tint: Tint.teal, fill: .3, note: 'fact', side: Side.below), 'b': Node(r'$B$', 130, 30, tint: Tint.teal, fill: .3), 'd': Node(r'$D$', 220, 30, tint: Tint.teal, fill: .3), 'c': Node(r'$C$', 310, 30, tint: Tint.teal, fill: .3),
  }, const [Link('a', 'b'), Link('b', 'd'), Link('d', 'c'), Link('b', 'c', arrow: false, dashed: true, tint: Tint.orange, bend: 28, label: 'not both', side: Side.below)])),
  '4.2:ms2': Figure('Infinitely many children, but every path ends after one step down.', 98, [
    ...graphMarks({'r': const Node('', 175, 14, look: Look.dot, tint: Tint.orange), for (var i = 0; i < 6; i++) '$i': Node('${i + 1}', 40 + i * 46, 74, look: Look.circle, tint: Tint.blue, fill: .14)}, [for (var i = 0; i < 6; i++) Link('r', '$i', arrow: false)]),
    const Note('…', 316, 72, size: 15),
  ]),
  '4.3:ms0': Figure('Each row is one valuation. Once a 1 appears, only 1 can follow.', 176, [
    for (final (r, first) in const [9, 3, 2, 1, 0].indexed) ...[
      for (var i = 0; i < 6; i++) ...cellMarks([i < first ? '0' : '1'], 78 + i * 37, 24 + r * 30, width: 34, height: 26, tint: i < first ? Tint.soft : Tint.blue, fill: i < first ? .06 : .25), Note('…', 312, 36 + r * 30),
      Note(first == 9 ? 'all 0' : 'k = ${first + 1}', 68, 37 + r * 30, side: Side.left, size: 12)],
    for (var i = 0; i < 6; i++) Note('\$A_${i + 1}\$', 95 + i * 37, 20, side: Side.above, size: 12, gap: 2),
  ]),
  '4.4:mp1': Figure('The beginning of the four trees. The dots mean that they go on forever.', 142, [
    ..._line(60, 18, 9), ..._line(60, 48, 9), ..._line(60, 92, 9, leaves: const {1}), ..._line(60, 134, 9, leaves: const {0, 1, 2, 3, 4, 5, 6, 7, 8}),
    for (final (i, y) in const [18.0, 48.0, 92.0, 134.0].indexed) ...[Note('\$T_${i + 1}\$', 14, y, size: 13), Note('…', 292, y - 2, size: 15)], const Note('…', 40, 46, size: 15),
  ]),
  '5.1:ms5': _resolution('From three clauses of G the empty clause follows. So G is unsatisfiable.', const [(r'$\{\neg A,C\}$', 60), (r'$\{A\}$', 175), (r'$\{\neg A,\neg C\}$', 290)], const [(r'$\{C\}$', 116, 0, 1), (r'$\{\neg C\}$', 234, 1, 2), (r'$\{\}$', 175, 3, 4)]),
  '5.2:ms1': _resolution(r'All four clauses of $\neg F$ are needed to reach the empty clause.', const [(r'$\{\neg A,B\}$', 42), (r'$\{A,B\}$', 130), (r'$\{\neg B,\neg C\}$', 220), (r'$\{\neg B,C\}$', 308)], const [(r'$\{B\}$', 86, 0, 1), (r'$\{\neg B\}$', 262, 2, 3), (r'$\{\}$', 175, 4, 5)]),
  '6.2:ms2': tree(r'Every branch meets its opposite, so $\neg F$ has no model.', const Branch(r'$A\lor B$, $A\Rightarrow B$, $\neg B$', [
    Branch(r'$A$', [Branch(r'$\neg A$', [], Tint.orange, .25, r'closed by $A$'), Branch(r'$B$', [], Tint.orange, .25, r'closed by $\neg B$')]), Branch(r'$B$', [], Tint.orange, .25, r'closed by $\neg B$')]), look: Look.box, height: 160, loose: 2.2),
  '6.3:mp0': Figure('Circular: after two arrows the third one leads back to the start.', 106, graphMarks(const {
    'x': Node(r'$x$', 115, 86, tint: Tint.blue, fill: .14), 'y': Node(r'$y$', 175, 18, tint: Tint.blue, fill: .14), 'z': Node(r'$z$', 235, 86, tint: Tint.blue, fill: .14)}, const [Link('x', 'y'), Link('y', 'z'), Link('z', 'x', dashed: true, tint: Tint.orange)])),
  '6.4:ms3': Figure('0 is related to both, but −1 and 1 are not related to each other.', 72, graphMarks(const {
    'a': Node('−1', 85, 26, tint: Tint.blue, fill: .14), 'b': Node('0', 175, 26, tint: Tint.blue, fill: .14), 'c': Node('1', 265, 26, tint: Tint.blue, fill: .14)},
    const [Link('a', 'b', arrow: false), Link('b', 'c', arrow: false), Link('a', 'c', arrow: false, dashed: true, tint: Tint.orange, bend: 20, label: 'missing', side: Side.below)])),
  '7.2:ms1': Figure('Some of the pairs with m < n. Every number has an arrow away from it, but no arrow leads to 0.', 84, [
    ...graphMarks({for (var i = 0; i < 5; i++) '$i': Node('$i', 40 + i * 62, 60, tint: i == 0 ? Tint.orange : Tint.blue, fill: i == 0 ? .28 : .14)}, [for (var i = 0; i < 4; i++) Link('$i', '${i + 1}'), const Link('0', '2', bend: -34), const Link('2', '4', bend: -34)]), const Note('…', 326, 58, size: 15)]),
  '7.3:ms0': Figure('Every x has an arrow, but no arrow reaches y = 2.', 112, mappingMarks(const ['1', '2'], const ['1', '2'], const [(0, 0), (1, 0)], left: 85, width: 180, top: 20, height: 90, fromName: 'x', toName: 'y', missed: const {1})),
  '7.4:ms3': grid('Two predicates give four kinds. Every kind needs an element of its own.', const [['1', '2'], ['3', '4']], columns: const [r'$Q$', r'$\neg Q$'], rows: const [r'$P$', r'$\neg P$'], names: 50, row: 36, size: 15, marked: const {(0, 0), (0, 1), (1, 0), (1, 1)}),
  '10.3:ms0': Figure('Each world has arrows to all later ones; only some are drawn. World 6 has none.', 126, [
    ...graphMarks({for (var i = 1; i < 7; i++) '$i': Node('$i', i * 52 - 6, 56, tint: i == 1 || i == 4 ? Tint.orange : Tint.blue, fill: i == 1 || i == 4 ? .28 : .14)}, [for (var i = 1; i < 6; i++) Link('$i', '${i + 1}'), const Link('4', '6', bend: -32), const Link('1', '3', bend: -32)]),
    for (var i = 1; i < 7; i++) ...[if (i.isEven) Note(r'$A$', i * 52 - 6, 84, size: 13), if (i > 2) Note(r'$B$', i * 52 - 6, 106, size: 13)],
  ]),
  '10.4:ms3': Figure(r'$w$ reaches $v$ only in two steps, because no edge leads there directly.', 74, graphMarks(const {
    'w': Node(r'$w$', 75, 24, tint: Tint.blue, fill: .14), 'u': Node(r'$u$', 175, 24, tint: Tint.blue, fill: .14, note: r'$F$ false', side: Side.below), 'v': Node(r'$v$', 275, 24, tint: Tint.teal, fill: .3, note: r'$F$ true', side: Side.below)}, const [Link('w', 'u'), Link('u', 'v')])),
  '11.2:ms2': Figure(r'The model from the open branch. The $\Box$ at $w$ only counts in $u$.', 80, graphMarks(const {
    'w': Node(r'$w$', 75, 24, tint: Tint.blue, fill: .14), 'u': Node(r'$u$', 175, 24, tint: Tint.teal, fill: .3, note: r'$B$, $\neg A$', side: Side.below), 'v': Node(r'$v$', 275, 24, tint: Tint.blue, fill: .14, note: r'$\neg B$', side: Side.below)}, const [Link('w', 'u'), Link('u', 'v')])),
};

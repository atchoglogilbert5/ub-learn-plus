import 'dart:math' as math;
import 'figure.dart';

// The kinds of drawings from which the figures of the courses are put together.
// Functions that end in Marks give a part that can stand next to others.

/// About as wide as the text is drawn. The app's test checks that every text really fits.
double widthOf(String text, [double size = 12.5]) {
  double line(String line) {
    var width = 0.0;
    for (final (i, part) in line.split('`').indexed) {
      if (i.isOdd) width += part.length * size * .61;
      if (i.isEven) for (final (j, words) in part.split(r'$').indexed) {
        final signs = words.replaceAll(RegExp(r'\\[A-Za-z]+ ?'), 'm').replaceAll(RegExp(r'[{}_^\\]'), '');
        // Signs between two formulas stand apart from them.
        width += size * (j.isEven ? signs.length * .54 : signs.length * .7 + RegExp(r'\\(land|lor)').allMatches(words).length * .5);
      }
    }
    return width;
  }
  return text.split('\n').map(line).reduce(math.max);
}

int _lines(String text) => '\n'.allMatches(text).length + 1;

// ---- Graphs: named nodes and the links between them.

enum Look { circle, box, plain, dot }

class Node {
  final String label;
  final double x, y, size;
  final Look look;
  final Tint tint;
  final double fill;
  final bool bold;
  final double? width, height;
  // A text next to the node, and the side for the label of a dot.
  final String note;
  final Side side;
  const Node(this.label, this.x, this.y, {this.look = Look.circle, this.tint = Tint.text, this.fill = 0, this.bold = false,
    this.width, this.height, this.size = 12.5, this.note = '', this.side = Side.above});
  double get halfWidth => switch (look) {
    Look.circle => (width ?? math.max(28, widthOf(label, size) + 14)) / 2,
    Look.box => (width ?? math.max(30, widthOf(label, size) + 18)) / 2,
    Look.plain => (width ?? widthOf(label, size) + 6) / 2,
    Look.dot => 4,
  };
  double get halfHeight => switch (look) {
    Look.circle => (height ?? math.min(halfWidth * 2, 34)) / 2,
    Look.box => (height ?? _lines(label) * size * 1.28 + 12) / 2,
    Look.plain => (height ?? _lines(label) * size * 1.3) / 2,
    Look.dot => 4,
  };
  bool contains(Point at, double border) {
    final dx = (at.$1 - x).abs() / (halfWidth + border), dy = (at.$2 - y).abs() / (halfHeight + border);
    return look == Look.circle || look == Look.dot ? dx * dx + dy * dy <= 1 : dx <= 1 && dy <= 1;
  }
  List<Mark> get marks => [
    switch (look) {
      Look.circle => Oval(x, y, halfWidth, halfHeight, tint: tint, fill: fill),
      Look.box => Box(x - halfWidth, y - halfHeight, halfWidth * 2, halfHeight * 2, tint: tint, fill: fill),
      Look.plain => const Stroke([]),
      Look.dot => Oval(x, y, 4, 4, tint: tint, fill: 1, line: false),
    },
    if (label.isNotEmpty) if (look == Look.dot) Note(label, x, y, side: side, size: size, gap: 7, bold: bold) else Note(label, x, y, size: size, bold: bold),
    if (note.isNotEmpty) Note(note, x + side.dx * halfWidth, y + side.dy * halfHeight, side: side, size: 11.5, gap: 5),
  ];
}

class Link {
  final String from, to, label;
  final Tint tint;
  final bool arrow, dashed;
  // How far the middle of the link is pushed to the right, seen in its direction.
  final double bend, width;
  // Where the label stands, and where the loop of a node with itself lies.
  final Side side;
  const Link(this.from, this.to, {this.label = '', this.tint = Tint.text, this.arrow = true, this.dashed = false,
    this.bend = 0, this.width = 1.4, this.side = Side.above});
}

List<Mark> graphMarks(Map<String, Node> nodes, List<Link> links) => [
  for (final link in links) ..._linkMarks(nodes[link.from]!, nodes[link.to]!, link),
  for (final node in nodes.values) ...node.marks,
];

List<Mark> _linkMarks(Node a, Node b, Link link) {
  final List<Point> way;
  if (identical(a, b)) {
    final turn = math.atan2(link.side.dy.toDouble(), link.side.dx.toDouble()), r = 9.0;
    final cx = a.x + math.cos(turn) * (a.halfWidth + 6), cy = a.y + math.sin(turn) * (a.halfHeight + 6);
    way = [for (var i = 0; i <= 60; i++) (cx + r * math.cos(turn + math.pi + i * math.pi / 30), cy + r * math.sin(turn + math.pi + i * math.pi / 30))];
  } else {
    final dx = b.x - a.x, dy = b.y - a.y, length = math.sqrt(dx * dx + dy * dy);
    final cx = (a.x + b.x) / 2 - dy / length * link.bend * 2, cy = (a.y + b.y) / 2 + dx / length * link.bend * 2;
    way = [for (var i = 0; i <= 120; i++) if (i / 120 case final t)
      ((1 - t) * (1 - t) * a.x + 2 * t * (1 - t) * cx + t * t * b.x, (1 - t) * (1 - t) * a.y + 2 * t * (1 - t) * cy + t * t * b.y)];
  }
  final free = [for (final at in way) if (!a.contains(at, 1.5) && !b.contains(at, link.arrow ? 3 : 1.5)) at];
  if (free.length < 2) return const [];
  final middle = free[free.length ~/ 2];
  return [
    Stroke(link.bend == 0 && !identical(a, b) ? [free.first, free.last] : free, tint: link.tint, width: link.width, arrow: link.arrow, dashed: link.dashed),
    if (link.label.isNotEmpty) Note(link.label, middle.$1, middle.$2, side: link.side, size: 11.5, gap: 4),
  ];
}

/// Boxes in a circle, each with an arrow to the next one.
Figure cycle(String caption, List<String> labels, {double height = 190, double rx = 118, List<Tint> tints = const [], String middle = ''}) {
  double up(int i) => math.cos(2 * math.pi * i / labels.length);
  final lowest = [for (var i = 0; i < labels.length; i++) up(i)].reduce(math.min);
  Point at(int i) => (175 + rx * math.sin(2 * math.pi * i / labels.length), 20 + (height - 40) * (1 - up(i)) / (1 - lowest));
  return Figure(caption, height, [
    ...graphMarks({
      for (final (i, label) in labels.indexed) if (at(i) case (final x, final y))
        '$i': Node(label, x, y, look: Look.box, tint: tints.elementAtOrNull(i) ?? Tint.blue, fill: .12),
    }, [for (var i = 0; i < labels.length; i++) Link('$i', '${(i + 1) % labels.length}', bend: -9)]),
    if (middle.isNotEmpty) Note(middle, 175, height / 2),
  ]);
}

// ---- Trees.

class Branch {
  final String label;
  final List<Branch> children;
  final Tint tint;
  final double fill;
  // Shown below a leaf.
  final String note;
  const Branch(this.label, [this.children = const [], this.tint = Tint.text, this.fill = 0, this.note = '']);
}

/// A tree between the lines [left] and [right], with its root at the height [top].
List<Mark> treeMarks(Branch root, {double left = 0, double right = Figure.width, double top = 20, double level = 50, Look? look,
    double size = 12.5, bool arrows = false, double loose = 1.7}) {
  Look lookOf(Branch one) => look ?? (one.label.contains('\n') || widthOf(one.label, size) > 26 ? Look.box : Look.circle);
  double own(Branch one) => Node(one.label, 0, 0, look: lookOf(one), size: size).halfWidth * 2 + 10;
  double need(Branch one) => math.max(own(one), one.children.fold(0, (sum, child) => sum + need(child)));
  final stretch = math.min(loose, (right - left) / need(root));
  final nodes = <String, Node>{}, links = <Link>[];
  double place(Branch one, String name, double from, int depth) {
    var x = from + need(one) * stretch / 2, start = from;
    // Children that need less room than their parent stand in the middle below it.
    start += (need(one) - one.children.fold(0.0, (sum, child) => sum + need(child))) * stretch / 2;
    final below = <double>[];
    for (final (i, child) in one.children.indexed) {
      below.add(place(child, '$name.$i', start, depth + 1));
      start += need(child) * stretch;
      links.add(Link(name, '$name.$i', arrow: arrows));
    }
    if (below.isNotEmpty) x = (below.first + below.last) / 2;
    nodes[name] = Node(one.label, x, top + depth * level, look: lookOf(one), tint: one.tint, fill: one.fill, size: size, note: one.note, side: Side.below);
    return x;
  }
  place(root, 'root', left + (right - left - need(root) * stretch) / 2, 0);
  return graphMarks(nodes, links);
}

int _depth(Branch one) => one.children.isEmpty ? 0 : 1 + one.children.map(_depth).reduce(math.max);

Figure tree(String caption, Branch root, {double level = 50, Look? look, double size = 12.5, double? height, bool arrows = false, double loose = 1.7}) =>
  Figure(caption, height ?? _depth(root) * level + 40, treeMarks(root, level: level, look: look, size: size, arrows: arrows, loose: loose));

// ---- Charts with two axes.

/// A part of a chart; [at] turns its numbers into a place in the drawing.
typedef Item = List<Mark> Function(Point Function(double x, double y) at);

List<Mark> plotMarks(List<Item> items, {double minX = 0, required double maxX, double minY = 0, required double maxY,
    String x = '', String y = '', double left = 42, double right = 330, double top = 26, double bottom = 178, bool axes = true}) {
  Point at(double x, double y) => (left + (x - minX) / (maxX - minX) * (right - left), bottom - (y - minY) / (maxY - minY) * (bottom - top));
  final (ox, oy) = at(math.max(minX, 0), math.max(minY, 0));
  return [
    if (axes) ...[
      Stroke([(left, oy), (right + 10, oy)], tint: Tint.soft, width: 1.2, arrow: true),
      Stroke([(ox, bottom), (ox, top - 10)], tint: Tint.soft, width: 1.2, arrow: true),
    ],
    for (final item in items) ...item(at),
    if (x.isNotEmpty) Note(x, right + 14, oy, side: Side.belowLeft, size: 12, gap: 5),
    if (y.isNotEmpty) Note(y, ox, top - 12, side: Side.right, size: 12, gap: 7),
  ];
}

Figure plot(String caption, List<Item> items, {double minX = 0, required double maxX, double minY = 0, required double maxY,
    String x = '', String y = '', double left = 42, double right = 330, double height = 208, double under = 30, bool axes = true}) =>
  Figure(caption, height, plotMarks(items, minX: minX, maxX: maxX, minY: minY, maxY: maxY, x: x, y: y, left: left, right: right, top: 24, bottom: height - under, axes: axes));

/// The line through all points.
Item path(List<Point> points, {Tint tint = Tint.blue, double width = 2, bool dashed = false, bool arrow = false, String label = '', Side side = Side.right}) => (at) => [
  Stroke([for (final (x, y) in points) at(x, y)], tint: tint, width: width, dashed: dashed, arrow: arrow),
  if (label.isNotEmpty) if (at(points.last.$1, points.last.$2) case (final x, final y)) Note(label, x, y, side: side, gap: 5),
];

/// The graph of a function.
Item curve(double Function(double x) f, double from, double to, {Tint tint = Tint.blue, bool dashed = false, String label = '', Side side = Side.right}) =>
  // The points lie closer at both ends, where a root is steep.
  path([for (var i = 0; i <= 120; i++) if (from + (to - from) * (1 - math.cos(math.pi * i / 120)) / 2 case final x) (x, f(x))], tint: tint, dashed: dashed, label: label, side: side);

Item dot(double x, double y, {String label = '', Side side = Side.aboveRight, Tint tint = Tint.text, double? gap}) => (at) {
  final (px, py) = at(x, y);
  return [Oval(px, py, 4, 4, tint: tint, fill: 1, line: false), if (label.isNotEmpty) Note(label, px, py, side: side, gap: gap ?? (side.dx != 0 && side.dy != 0 ? 4 : 7))];
};

/// Thin lines from a point to the axes, with its two numbers.
Item guide(double x, double y, {String onX = '', String onY = '', double fromX = 0, double fromY = 0, Side xSide = Side.below}) => (at) => [
  if (onX.isNotEmpty) ...[Stroke([at(x, y), at(x, fromY)], tint: Tint.soft, width: 1, dashed: true), Note(onX, at(x, fromY).$1, at(x, fromY).$2, side: xSide, size: 12, gap: xSide == Side.below ? 5 : 2)],
  if (onY.isNotEmpty) ...[Stroke([at(x, y), at(fromX, y)], tint: Tint.soft, width: 1, dashed: true), Note(onY, at(fromX, y).$1, at(fromX, y).$2, side: Side.left, size: 12, gap: 5)],
];

Item area(List<Point> points, {Tint tint = Tint.blue, double fill = .2}) => (at) => [Area([for (final (x, y) in points) at(x, y)], tint: tint, fill: fill)];
Item words(String text, double x, double y, {Side side = Side.center, bool bold = false, double size = 12.5}) => (at) =>
  [Note(text, at(x, y).$1, at(x, y).$2, side: side, bold: bold, size: size)];

// ---- Bars.

/// A bar that stands between two values, with the number at its end.
typedef Column = ({String label, double from, double to, String text, Tint tint});
Column column(String label, double to, String text, {double from = 0, Tint tint = Tint.blue}) => (label: label, from: from, to: to, text: text, tint: tint);

/// Upright bars. With [steps] each bar starts where the one before ended.
Figure columns(String caption, List<Column> bars, {double height = 190, bool steps = false, (double, String)? line, Side lineSide = Side.aboveLeft, double under = 34}) {
  final high = [0.0, for (final bar in bars) ...[bar.from, bar.to], if (line != null) line.$1].reduce(math.max);
  final low = [0.0, for (final bar in bars) ...[bar.from, bar.to]].reduce(math.min);
  final top = 22.0, bottom = height - under - (low < 0 ? 18 : 0);
  double y(double value) => bottom - (value - low) / (high - low) * (bottom - top);
  final step = Figure.width / bars.length;
  double x(int i) => step * (i + .5);
  return Figure(caption, height, [
    for (final (i, bar) in bars.indexed) ...[
      Box(x(i) - 13, math.min(y(bar.from), y(bar.to)), 26, math.max((y(bar.from) - y(bar.to)).abs(), 1.5), tint: bar.tint, fill: .85, line: false, radius: 3),
      if (steps && i + 1 < bars.length) Stroke([(x(i) + 13, y(bar.to)), (x(i + 1) - 13, y(bar.to))], tint: Tint.soft, width: 1, dashed: true),
      if (bar.text.isNotEmpty) Note(bar.text, x(i), bar.to < math.min(bar.from, 0) ? y(bar.to) : math.min(y(bar.from), y(bar.to)),
        side: bar.to < math.min(bar.from, 0) ? Side.below : Side.above, size: 12, gap: 4, bold: true),
      Note(bar.label, x(i), height - under + 4, side: Side.below, size: 12, gap: 2),
    ],
    Stroke([(0, y(0)), (Figure.width, y(0))], tint: Tint.soft, width: 1.2),
    if (line case (final value, final name)?) ...[
      Stroke([(0, y(value)), (Figure.width, y(value))], tint: Tint.soft, width: 1.4, dashed: true),
      Note(name, lineSide == Side.aboveLeft ? Figure.width : 0, y(value), side: lineSide, size: 12, gap: 3),
    ],
  ]);
}

/// Lying bars with a name on the left and a number at the end.
Figure bars(String caption, List<(String, double, String)> rows, {double names = 96, List<Tint> tints = const [], double row = 32, (double, String)? line}) {
  final most = [for (final one in rows) one.$2, if (line != null) line.$1].reduce(math.max);
  final room = 350 - names - 10 - rows.map((one) => widthOf(one.$3, 12)).reduce(math.max) - 14, top = line == null ? 4.0 : 24.0;
  return Figure(caption, top + rows.length * row + 4, [
    if (line != null) ...[
      Stroke([(names + room * line.$1 / most, top), (names + room * line.$1 / most, top + rows.length * row)], tint: Tint.soft, width: 1.4, dashed: true),
      Note(line.$2, names + room * line.$1 / most, top, side: Side.above, size: 12, gap: 3),
    ],
    for (final (i, (name, value, text)) in rows.indexed) ...[
      Note(name, names - 2, top + (i + .5) * row, side: Side.left, size: 12),
      Box(names, top + (i + .5) * row - 9, math.max(room * value / most, 2), 18, tint: tints.elementAtOrNull(i) ?? Tint.blue, fill: .85, line: false, radius: 3),
      Note(text, names + room * value / most, top + (i + .5) * row, side: Side.right, size: 12, bold: true),
    ],
  ]);
}

// ---- Boxes.

/// Boxes in a row, each with a name and a text below it.
List<Mark> chainMarks(List<(String, String)> items, {double top = 6, double boxHeight = 38, bool arrows = true, List<Tint> tints = const [], double size = 12.5, double left = 1, double right = 349}) {
  final gap = arrows ? 24.0 : 8.0, width = (right - left - gap * (items.length - 1)) / items.length;
  return [
    for (final (i, (name, text)) in items.indexed) if (left + i * (width + gap) case final x) ...[
      Box(x, top, width, boxHeight, tint: tints.elementAtOrNull(i) ?? Tint.blue, fill: .12),
      Note(name, x + width / 2, top + boxHeight / 2, bold: true, size: size),
      if (text.isNotEmpty) Note(text, x + width / 2, top + boxHeight, side: Side.below, size: 11.5),
      if (arrows && i + 1 < items.length) Stroke([(x + width + 3, top + boxHeight / 2), (x + width + gap - 3, top + boxHeight / 2)], arrow: true),
    ],
  ];
}

Figure chain(String caption, List<(String, String)> items, {double boxHeight = 38, bool arrows = true, List<Tint> tints = const [], double size = 12.5}) =>
  Figure(caption, 12 + boxHeight + items.map((one) => one.$2.isEmpty ? 0 : _lines(one.$2)).reduce(math.max) * 15 + 8,
    chainMarks(items, boxHeight: boxHeight, arrows: arrows, tints: tints, size: size));

/// Events on a line of time: the place from 0 to 1, the year above and a text below.
Figure timeline(String caption, List<(double, String, String)> events, {double height = 92, List<Tint> tints = const []}) => Figure(caption, height, [
  const Stroke([(4, 34), (346, 34)], tint: Tint.soft, arrow: true),
  for (final (i, (at, year, text)) in events.indexed) ...[
    Oval(4 + at * 330, 34, 5, 5, tint: tints.elementAtOrNull(i) ?? Tint.blue, fill: 1, line: false),
    Note(year, 4 + at * 330, 26, side: Side.above, bold: true, size: 12), Note(text, 4 + at * 330, 42, side: Side.below, size: 11.5)],
]);

/// Boxes below each other, each with a text on its right.
Figure ladder(String caption, List<(String, String)> items, {double box = 130, double step = 50, bool arrows = true, List<Tint> tints = const []}) =>
  Figure(caption, items.length * step - (step - 32) + 4, [
    for (final (i, (name, text)) in items.indexed) if (2 + i * step case final top) ...[
      Box(1, top, box, 32, tint: tints.elementAtOrNull(i) ?? Tint.blue, fill: .12),
      Note(name, 1 + box / 2, top + 16, bold: true),
      Note(text, box + 6, top + 16, side: Side.right, size: 12),
      if (arrows && i + 1 < items.length) Stroke([(1 + box / 2, top + 34), (1 + box / 2, top + step - 2)], arrow: true),
    ],
  ]);

/// A table of boxes with names for its columns and rows. The cells in [marked] are coloured.
Figure grid(String caption, List<List<String>> cells, {List<String> columns = const [], List<String> rows = const [], double names = 84,
    double row = 44, Set<(int, int)> marked = const {}, String over = '', double size = 12.5, bool bold = false}) {
  final left = rows.isEmpty ? 0.0 : names, top = (over.isEmpty ? 0.0 : 18.0) + (columns.isEmpty ? 1.0 : 22.0);
  final width = (350 - left) / cells.first.length;
  return Figure(caption, top + row * cells.length + 1, [
    if (over.isNotEmpty) Note(over, left + (350 - left) / 2, 0, side: Side.below, size: 12, gap: 1, bold: true),
    for (final (c, name) in columns.indexed) Note(name, left + (c + .5) * width, top, side: Side.above, size: 12, gap: 4, bold: true),
    for (final (r, name) in rows.indexed) Note(name, left - 2, top + (r + .5) * row, side: Side.left, size: 12, bold: true),
    for (final (r, line) in cells.indexed) for (final (c, text) in line.indexed) ...[
      Box(left + c * width + 2, top + r * row + 2, width - 4, row - 4, tint: marked.contains((r, c)) ? Tint.blue : Tint.soft, fill: marked.contains((r, c)) ? .22 : .08),
      Note(text, left + (c + .5) * width, top + (r + .5) * row, size: size, bold: bold),
    ],
  ]);
}

/// Small boxes in a row without gaps, such as the elements of a list.
List<Mark> cellMarks(List<String> labels, double left, double top, {double width = 32, double height = 28, Tint tint = Tint.blue, double fill = .12, Set<int> marked = const {}, double size = 12.5}) => [
  for (final (i, label) in labels.indexed) ...[
    Box(left + i * (width + 3), top, width, height, tint: marked.contains(i) ? Tint.orange : tint, fill: marked.contains(i) ? .25 : fill, radius: 4),
    Note(label, left + i * (width + 3) + width / 2, top + height / 2, size: size),
  ],
];

/// A matrix or vector of small boxes between brackets. The cells in [marked] are coloured; [middle] is its height in the drawing.
List<Mark> matrixMarks(List<List<String>> rows, double left, double middle, {double width = 30, Set<(int, int)> marked = const {}, Tint tint = Tint.blue}) {
  final top = middle - rows.length * 12.0, right = left + rows.first.length * width + 8, bottom = middle + rows.length * 12.0;
  return [
    Stroke([(left + 5, top - 2), (left, top - 2), (left, bottom + 2), (left + 5, bottom + 2)], width: 1.3),
    Stroke([(right - 5, top - 2), (right, top - 2), (right, bottom + 2), (right - 5, bottom + 2)], width: 1.3),
    for (final (r, row) in rows.indexed) for (final (c, text) in row.indexed) ...[
      if (marked.contains((r, c))) Box(left + 4 + c * width + 1, top + r * 24 + 1, width - 2, 22, tint: tint, fill: .25, line: false, radius: 4),
      Note(text, left + 4 + (c + .5) * width, top + (r + .5) * 24),
    ],
  ];
}

/// A line with numbers at the given places.
List<Mark> scaleMarks(double Function(double value) at, double y, Iterable<int> numbers, {double left = 6, double right = 344}) => [
  Stroke([(left, y), (right, y)], tint: Tint.soft, width: 1.2, arrow: true),
  for (final n in numbers) ...[Stroke([(at(n * 1.0), y - 4), (at(n * 1.0), y + 4)], tint: Tint.soft, width: 1.2), Note(n < 0 ? '−${-n}' : '$n', at(n * 1.0), y + 4, side: Side.below, size: 12, gap: 3)],
];

// ---- Sets.

/// Two overlapping sets in a frame with a name below it. Coloured are the parts that are asked for.
List<Mark> pairMarks(double x, double y, String name, {bool left = false, bool middle = false, bool right = false, bool rest = false,
    String a = 'A', String b = 'B', double scale = 1}) {
  final one = Oval(x - 20 * scale, y, 34 * scale, 26 * scale), two = Oval(x + 20 * scale, y, 34 * scale, 26 * scale);
  final frame = Box(x - 66 * scale, y - 32 * scale, 132 * scale, 64 * scale, tint: Tint.soft);
  return [
    if (rest) Overlap(const [], frame: frame, outside: [one, two]),
    if (left) Overlap([one], outside: [two]), if (middle) Overlap([one, two]), if (right) Overlap([two], outside: [one]),
    frame, one, two, Note(a, x - 38 * scale, y, size: 12), Note(b, x + 38 * scale, y, size: 12), Note(name, x, y + 32 * scale, side: Side.below, size: 13, gap: 4),
  ];
}

/// Two maps one after the other: three ovals with the same number of lines between them.
List<Mark> twoMapsMarks(List<List<String>> sets, List<(int, int)> first, List<(int, int)> second, {List<String> names = const [], List<String> maps = const [],
    double top = 22, double height = 104, Set<int> missed = const {}}) => [
  ...mappingMarks(sets[0], sets[1], first, left: 10, width: 194, top: top, height: height, fromName: names[0], toName: names[1], missed: missed),
  // The names in the middle are there already.
  ...mappingMarks([for (final _ in sets[1]) ''], sets[2], second, left: 146, width: 194, top: top, height: height, toName: names[2]),
  for (final (i, map) in maps.indexed) Note(map, 107 + i * 136, top - 6, side: Side.above, size: 12.5, gap: 0),
];

/// Two ovals with points and the arrows of a function between them.
List<Mark> mappingMarks(List<String> from, List<String> to, List<(int, int)> arrows, {double left = 0, double width = 160, double top = 20,
    double height = 110, String fromName = '', String toName = '', double rx = 28, double reach = 13, Set<int> missed = const {}}) {
  final x1 = left + rx + 1, x2 = left + width - rx - 1;
  double y(int i, int count) => top + height * (i + 1) / (count + 1);
  return [
    Oval(x1, top + height / 2, rx, height / 2, tint: Tint.soft), Oval(x2, top + height / 2, rx, height / 2, tint: Tint.soft),
    if (fromName.isNotEmpty) Note(fromName, x1, top, side: Side.above, size: 12, gap: 2, bold: true),
    if (toName.isNotEmpty) Note(toName, x2, top, side: Side.above, size: 12, gap: 2, bold: true),
    for (final (a, b) in arrows) Stroke([(x1 + 13, y(a, from.length)), (x2 - reach, y(b, to.length))], tint: Tint.blue, arrow: true),
    for (final (i, name) in from.indexed) if (name.isNotEmpty) Note(name, x1, y(i, from.length), size: 12),
    for (final (i, name) in to.indexed) ...[
      if (missed.contains(i)) Oval(x2, y(i, to.length), reach - 2, 9, tint: Tint.orange, fill: .25),
      Note(name, x2, y(i, to.length), size: 12),
    ],
  ];
}

/// "For each one there is one" on the left, "there is one for all" on the right.
Figure quantifierOrder(String caption, String each, String all, {required String from, required String to}) => Figure(caption, 158, [
  Note(each, 80, 2, side: Side.below, gap: 0, size: 13), Note(all, 270, 2, side: Side.below, gap: 0, size: 13),
  for (final (i, arrows) in const [[(0, 1), (1, 0), (2, 2)], [(0, 1), (1, 1), (2, 1)]].indexed)
    ...mappingMarks(['${from}1', '${from}2', '${from}3'].map(_index).toList(), ['${to}1', '${to}2', '${to}3'].map(_index).toList(), arrows,
      left: i * 190.0, width: 160, top: 28, height: 128, missed: i == 1 ? {1} : {}),
]);

String _index(String name) => '\$${name[0]}_${name[1]}\$';

// ---- Tables of truth values and rows of dots.

/// A table whose cells can have different colours, with remarks below groups of its columns.
Figure logicTable(String caption, List<String> columns, List<String> rows, {Map<(int, int), Tint> tints = const {}, List<(int, int, String, Tint)> under = const [],
    double row = 25, List<double> weights = const []}) {
  final cells = [for (final one in rows) one.split(' ')], count = columns.length;
  final parts = weights.isEmpty ? List.filled(count, 1.0) : weights, unit = 350 / parts.reduce((a, b) => a + b);
  double x(int c) => parts.take(c).fold(0.0, (sum, one) => sum + one) * unit;
  final bottom = 24 + row * rows.length;
  return Figure(caption, bottom + (under.isEmpty ? 2 : 12 + 15.0 * under.map((one) => _lines(one.$3)).reduce(math.max)), [
    for (final (c, name) in columns.indexed) Note(name, x(c) + parts[c] * unit / 2, 11, size: 12.5, bold: true),
    for (final (r, line) in cells.indexed) for (final (c, text) in line.indexed) ...[
      Box(x(c) + 2, 24 + r * row + 1.5, parts[c] * unit - 4, row - 3, tint: tints[(r, c)] ?? Tint.soft, fill: tints[(r, c)] == null ? .07 : .25, line: false, radius: 4),
      Note(text, x(c) + parts[c] * unit / 2, 24 + (r + .5) * row, bold: tints[(r, c)] != null),
    ],
    for (final (from, to, text, tint) in under) ...[
      Stroke([(x(from) + 4, bottom + 2), (x(from) + 4, bottom + 6), (x(to + 1) - 4, bottom + 6), (x(to + 1) - 4, bottom + 2)], tint: tint),
      Note(text, (x(from) + x(to + 1)) / 2, bottom + 6, side: Side.below, size: 12, gap: 3),
    ],
  ]);
}

/// The same colour for whole columns of a table.
Map<(int, int), Tint> tintColumns(int rows, Map<int, Tint> columns) => {for (var r = 0; r < rows; r++) for (final MapEntry(:key, :value) in columns.entries) (r, key): value};

/// Dots in a row from left to right.
List<Mark> dotMarks(double x, double y, int count, {double step = 18, double r = 6, Tint tint = Tint.blue, Set<int> marked = const {}, Tint mark = Tint.orange}) =>
  [for (var i = 0; i < count; i++) Oval(x + i * step, y, r, r, tint: marked.contains(i) ? mark : tint, fill: .85, line: false)];

/// Lines of text below each other, each with a formula in a box and a remark on its right.
Figure steps(String caption, List<(String, String)> items, {double box = 190, List<Tint> tints = const [], double step = 44}) => ladder(caption, items, box: box, step: step, tints: tints);

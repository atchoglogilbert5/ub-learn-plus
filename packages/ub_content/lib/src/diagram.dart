/// The shapes of an E-R diagram, with the word that stands for each in a text.
enum Shape {
  entity('entity set'), weak('weak entity set'), relation('relationship set'), identifying('identifying relationship set'),
  attribute('attribute'), key('key attribute'), partial('discriminator'), multi('multivalued attribute'),
  isa('specialization'), disjoint('disjoint specialization');
  final String description;
  const Shape(this.description);
}

typedef DiagramNode = ({String label, Shape shape, double x, double y});
/// A line; [range] belongs to the end [from] and is drawn next to it.
typedef DiagramLine = ({DiagramNode from, DiagramNode to, String range, bool doubled});

/// An E-R diagram, written as plain text:
///
///     entity Customer 0 0          shape, name, column and row
///     key customerID 0 1           # and _ in a name: text behind # is not shown, _ is a space
///     relation buys 1 0
///     Customer -- customerID
///     Customer [1..9] -- buys      the range is drawn next to Customer
///     Animal == ISA                a double line
class Diagram {
  final List<DiagramNode> nodes;
  final List<DiagramLine> lines;
  const Diagram._(this.nodes, this.lines);

  factory Diagram.parse(String source) {
    final nodes = <String, DiagramNode>{}, lines = <DiagramLine>[];
    for (final line in source.trim().split('\n').map((line) => line.trim()).where((line) => line.isNotEmpty)) {
      final words = line.split(RegExp(r'\s+'));
      final link = words.indexWhere((word) => word == '--' || word == '==');
      if (link > 0) {
        final from = nodes[words.first], to = nodes[words.last];
        if (from == null || to == null || link > 2 || words.length != link + 2) throw FormatException('Unknown line in a diagram', line);
        lines.add((from: from, to: to, range: link == 2 ? words[1] : '', doubled: words[link] == '=='));
      } else {
        final shape = Shape.values.asNameMap()[words.first];
        if (shape == null || words.length != 4 || nodes.containsKey(words[1])) throw FormatException('Unknown shape in a diagram', line);
        nodes[words[1]] = (label: words[1].split('#').first.replaceAll('_', ' '), shape: shape,
          x: double.parse(words[2]), y: double.parse(words[3]));
      }
    }
    if (nodes.isEmpty) throw FormatException('Empty diagram', source);
    return Diagram._([...nodes.values], lines);
  }

  /// The diagram in words, for screen readers.
  String get description => [
    'E-R diagram.',
    for (final node in nodes) '${node.shape.description} ${node.label},',
    for (final line in lines) '${line.from.label} ${line.range} to ${line.to.label},',
  ].join(' ');
}

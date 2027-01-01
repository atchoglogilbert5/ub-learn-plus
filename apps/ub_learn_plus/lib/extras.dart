import 'package:ub_content/ub_content.dart';

/// What can be added below a concept that is to check.
enum ExtraKind {
  example('+ Example', 'Example'), diagram('+ Diagram', 'Diagram'), theory('+ Theory', 'Theory'), question('Ask AI', 'Answer');
  final String button, title;
  const ExtraKind(this.button, this.title);
}

/// An added text that stays below a concept. [place] is the id of the concept and [by] what wrote it. Without a [text] it was
/// deleted; that is kept, so that it is also deleted on the other devices.
typedef Extra = ({String place, ExtraKind kind, String question, String text, String by, int updated});

Map<String, dynamic> extrasToJson(Map<String, Extra> all) => {
  for (final key in all.keys.toList()..sort()) if (all[key]! case final one) key: {'place': one.place, 'kind': one.kind.name, 'question': one.question, 'text': one.text, 'by': one.by, 'updatedAt': one.updated}};
/// Throws a [FormatException] for damaged data. A kind of a newer version is left out.
Map<String, Extra> extrasFromJson(Object? json) => {
  for (final MapEntry(:key, :value) in (json is Map<String, dynamic> ? json : throw const FormatException('Invalid extras')).entries)
    if (value case {'place': final String place, 'kind': final String name, 'question': final String question, 'text': final String text, 'by': final String by, 'updatedAt': final int updated}) ...{
      if (ExtraKind.values.asNameMap()[name] case final kind?) key: (place: place, kind: kind, question: question, text: text, by: by, updated: updated),
    } else ...throw const FormatException('Invalid extra'),
};

/// Reads the simple text that the AI writes: paragraphs, lists, formulas between `$$` and code between fences.
List<Block> blocksOf(String text, String id) {
  final result = <Block>[], paragraph = <String>[];
  String next() => '$id:${result.length}';
  void flush() {
    if (paragraph.isNotEmpty) result.add(TextBlock(next(), paragraph.join(' ')));
    paragraph.clear();
  }
  // Other ways to write formulas, and marks for bold text that the reader does not have.
  // A provider may wrap an entire Markdown response in a fence. It is prose,
  // not a code block, and must not become an oversized placeholder.
  final trimmed = text.trim();
  final fenced = RegExp(r'^\x60\x60\x60(?:markdown|md|text)\s*\n([\s\S]*?)\n\x60\x60\x60$', caseSensitive: false).firstMatch(trimmed);
  final source = fenced?[1] ?? text;
  final lines = source.replaceAll('\r', '').replaceAllMapped(RegExp(r'\\\[(.+?)\\\]', dotAll: true), (one) => '\n\$\$${one[1]!}\$\$\n')
    .replaceAllMapped(RegExp(r'\\\((.+?)\\\)'), (one) => '\$${one[1]!.trim()}\$').split('\n');
  for (var i = 0; i < lines.length; i++) {
    final line = lines[i].trim();
    if (line.startsWith('```')) {
      flush();
      final code = <String>[];
      while (++i < lines.length && !lines[i].trim().startsWith('```')) { code.add(lines[i]); }
      result.add(CodeBlock(next(), code.join('\n')));
    } else if (line.startsWith(r'$$')) {
      flush();
      var tex = line.substring(2);
      while (!tex.contains(r'$$') && ++i < lines.length) { tex += '\n${lines[i]}'; }
      final end = tex.indexOf(r'$$'), rest = end < 0 ? '' : tex.substring(end + 2).trim();
      result.add(MathBlock(next(), (end < 0 ? tex : tex.substring(0, end)).trim()));
      if (rest.length > 1) paragraph.add(rest);
    } else if (line.isEmpty) {
      flush();
    } else {
      final plain = line.replaceAll('**', '').replaceFirst(RegExp(r'^#+\s*'), '');
      if (RegExp(r'^(?:[-*•]|(\d+[.)]))\s+(.+)$').firstMatch(plain) case final point?) {
        flush();
        result.add(PointBlock(next(), point[2]!, number: point[1] == null ? '' : point[1]!.replaceAll(')', '.')));
      } else {
        paragraph.add(plain);
        if (line.startsWith('#')) flush();
      }
    }
  }
  flush();
  return result;
}

/// Boxes and arrows, written as `box a: Text` and `a -> b: label`. The [rows] follow the arrows from the top to the bottom.
class FlowChart {
  final Map<String, String> boxes;
  final List<({String from, String to, String label})> arrows;
  const FlowChart(this.boxes, this.arrows);
  static FlowChart? parse(String text) {
    final boxes = <String, String>{}, arrows = <({String from, String to, String label})>[];
    for (final line in text.split('\n').map((one) => one.trim())) {
      if (RegExp(r'^box\s+(\w+)\s*:\s*(.+)$').firstMatch(line) case final box?) {
        boxes[box[1]!] = box[2]!.trim();
      } else if (RegExp(r'^(\w+)\s*->\s*(\w+)\s*(?::\s*(.*))?$').firstMatch(line) case final arrow?) {
        arrows.add((from: arrow[1]!, to: arrow[2]!, label: (arrow[3] ?? '').trim()));
      }
    }
    arrows.removeWhere((one) => one.from == one.to || !boxes.containsKey(one.from) || !boxes.containsKey(one.to));
    return boxes.length < 2 || boxes.length > 12 || arrows.isEmpty ? null : FlowChart(boxes, arrows);
  }
  /// The line below the drawing.
  static String captionOf(String text) => [for (final line in text.split('\n')) if (line.trim().toLowerCase().startsWith('caption:')) line.trim().substring(8).trim()].join(' ');
  List<List<String>> get rows {
    final rank = {for (final id in boxes.keys) id: 0};
    // Arrows in a circle end after as many rounds as there are boxes.
    for (var round = 1; round < boxes.length; round++) {
      for (final one in arrows) {
        if (rank[one.to]! <= rank[one.from]! && rank[one.from]! + 1 < boxes.length) rank[one.to] = rank[one.from]! + 1;
      }
    }
    // A box without an arrow to it stands directly above the first one that it leads to, so that its arrow crosses nothing.
    for (final id in boxes.keys) {
      if (arrows.any((one) => one.to == id)) continue;
      final next = [for (final one in arrows) if (one.from == id) rank[one.to]!];
      if (next.isNotEmpty) rank[id] = (next.reduce((a, b) => a < b ? a : b) - 1).clamp(0, boxes.length);
    }
    return [for (final row in {...rank.values}.toList()..sort()) [for (final id in boxes.keys) if (rank[id] == row) id]];
  }
}

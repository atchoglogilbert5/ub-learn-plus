import 'models.dart';

// What a course looks like in the reader. All courses share this structure;
// each course folder builds its own script.

sealed class Block {
  // Highlights are stored under this id, so keep it when a text is corrected.
  final String id;
  const Block(this.id);
}

/// A paragraph, with maths between dollar signs and code between backticks.
class TextBlock extends Block {
  final String text;
  const TextBlock(super.id, this.text);
}

class MathBlock extends Block {
  final String tex;
  const MathBlock(super.id, this.tex);
}

class CodeBlock extends Block {
  final String code;
  // False for diagrams and other plain monospaced text.
  final bool highlighted;
  const CodeBlock(super.id, this.code, {this.highlighted = true});
}

class TableBlock extends Block {
  final List<List<String>> rows;
  const TableBlock(super.id, this.rows);
}

/// A drawing that the reader app knows by name.
class FigureBlock extends Block {
  final String name;
  const FigureBlock(super.id, this.name);
}

class Example {
  final List<Block> problem, solution;
  const Example(this.problem, this.solution);
}

class Lesson {
  final String number, title, worksheetLabel;
  final List<Block> general, targeted, worksheet;
  // Examples below the general theory, each with its heading.
  final List<(String, Example)> examples;
  final Example? worked;
  // Targeted theory, worked example and worksheet are left out where a course has none.
  const Lesson({
    required this.number, required this.title, required this.general, required this.examples,
    this.targeted = const [], this.worked, this.worksheetLabel = '', this.worksheet = const [],
  });
  Iterable<Block> get theory => [
    ...general,
    for (final (_, example) in examples) ...[...example.problem, ...example.solution],
    ...targeted, ...?worked?.problem, ...?worked?.solution,
  ];
  Iterable<Block> get blocks => [...theory, ...worksheet];
}

class ScriptSheet {
  final String title;
  final List<Lesson> lessons;
  // Set where a course does not count its sheets 1, 2, 3, …
  final int? number;
  const ScriptSheet(this.title, this.lessons, {this.number});
}

class Script {
  final Course course;
  final List<ScriptSheet> sheets;
  final Map<String, String> glossary;
  // What one sheet is called in menus and in its heading.
  final String label, heading;
  // Finds each glossary term in a text, also in the plural.
  late final Map<String, RegExp> matchers = {
    for (final term in glossary.keys)
      term: RegExp(r'\b' + RegExp.escape(term) + r'(?:s|es)?\b', caseSensitive: false),
  };
  Script(this.course, this.sheets, this.glossary, {this.label = 'Blatt', this.heading = 'Übungsblatt'});
  int numberOf(int sheet) => sheets[sheet].number ?? sheet + 1;
}

/// Reads the plain format in which lessons are written: paragraphs separated by
/// blank lines, `$$ formula $$` on its own line, tables with `|` (a bar inside
/// a cell is written `\|`) and code between ``` lines. The word after ``` says how tool/check_haskell.py tests it.
List<Block> parseBlocks(String id, String source) {
  final blocks = <Block>[];
  String next() => '$id${blocks.length}';
  final lines = source.trim().split('\n');
  for (var i = 0; i < lines.length; i++) {
    final line = lines[i].trim();
    if (line.isEmpty) continue;
    if (line.startsWith('```')) {
      final end = lines.indexWhere((l) => l.trim() == '```', i + 1);
      if (end < 0) throw FormatException('Unclosed code block in $id', source);
      blocks.add(CodeBlock(next(), lines.sublist(i + 1, end).join('\n'), highlighted: line != '```text'));
      i = end;
    } else if (line.startsWith(r'$$')) {
      if (line.length < 5 || !line.endsWith(r'$$')) throw FormatException('Formula must be one line in $id', line);
      blocks.add(MathBlock(next(), line.substring(2, line.length - 2).trim()));
    } else if (line.startsWith('|')) {
      final rows = <List<String>>[];
      while (i < lines.length && lines[i].trim().startsWith('|')) {
        final row = lines[i].trim();
        rows.add([for (final cell in row.substring(1, row.length - 1).split(RegExp(r'(?<!\\)\|'))) cell.trim().replaceAll(r'\|', '|')]);
        i++;
      }
      i--;
      if (rows.any((row) => row.length != rows.first.length)) throw FormatException('Uneven table in $id', line);
      blocks.add(TableBlock(next(), rows));
    } else {
      final text = <String>[];
      while (i < lines.length && lines[i].trim().isNotEmpty && !lines[i].trim().startsWith('```')) {
        text.add(lines[i].trim());
        i++;
      }
      i--;
      blocks.add(TextBlock(next(), text.join(' ')));
    }
  }
  return blocks;
}

/// Builds a lesson from texts in that format.
Lesson lesson(String number, String title, {
  required String general, required (String, String) example, required (String, String) exception,
  required String targeted, required (String, String) worked, required (String, String) worksheet,
}) => Lesson(
  number: number, title: title,
  general: parseBlocks('$number:g', general),
  examples: [
    ('Example', Example(parseBlocks('$number:ep', example.$1), parseBlocks('$number:es', example.$2))),
    ('Exception / counterexample', Example(parseBlocks('$number:xp', exception.$1), parseBlocks('$number:xs', exception.$2))),
  ],
  targeted: parseBlocks('$number:t', targeted),
  worked: Example(parseBlocks('$number:wp', worked.$1), parseBlocks('$number:ws', worked.$2)),
  worksheetLabel: worksheet.$1, worksheet: parseBlocks('$number:o', worksheet.$2),
);

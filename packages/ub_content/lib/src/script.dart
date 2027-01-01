import 'diagram.dart';
import 'example_places.dart';
import 'figure.dart';
import 'models.dart';
import 'relational.dart';
import 'term_places.dart';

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

/// A point of a list, or with a [number] a step of a method.
class PointBlock extends TextBlock {
  final String number;
  const PointBlock(super.id, super.text, {this.number = ''});
}

class MathBlock extends Block {
  final String tex;
  final bool important;
  const MathBlock(super.id, this.tex, {this.important = false});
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

/// A title inside the general theory. The first one of lesson 3.1 is shown as 3.1.1, and the
/// second title below it as 3.1.1.2. The German name can stand in brackets at the end.
class HeadingBlock extends Block {
  /// The number inside the lesson, for example '1' or '1.2'.
  final String position;
  final String title;
  const HeadingBlock(super.id, this.position, this.title);
  int get level => '.'.allMatches(position).length + 1;
}

/// Puts a numbered title in front of each group of blocks.
List<Block> titled(String number, List<(String, List<Block>)> parts) => [
  for (final (i, (title, blocks)) in parts.indexed) ...[HeadingBlock('$number:h${i + 1}', '${i + 1}', title), ...blocks],
];

/// A drawing with a line of text below it.
class FigureBlock extends Block {
  final Figure figure;
  const FigureBlock(super.id, this.figure);
}

/// The place of a drawing in a text. The [Script] puts the drawing with this key there.
class FigurePlace extends FigureBlock {
  final String key;
  const FigurePlace(String id, this.key) : super(id, const Figure('', 0, []));
}

/// An E-R diagram.
class DiagramBlock extends Block {
  final Diagram diagram;
  const DiagramBlock(super.id, this.diagram);
}

class Example {
  final List<Block> problem, solution;
  const Example(this.problem, this.solution);
}

class Lesson {
  final String number, title, worksheetLabel;
  // Where a course follows a lecture: the page in its PDF, and what this page says.
  final String? page;
  final List<Block> slide;
  // The place of this page in the order of the lecture, for example '5.2.1', and the topic that begins with it.
  final String? place;
  final (String number, String title)? topic;
  // The points that stand below another point.
  final Set<String> below;
  /// The number that readers see.
  String get shown => place ?? number;
  final List<Block> general;
  // The original task, and the same task in English, which is shown first.
  final List<Block> worksheet, worksheetEnglish;
  // Examples below the general theory, each with its heading.
  final List<(String, Example)> examples;
  // The title of the theory at whose end each example stands, see examplePlaces. Without places they stand at the end.
  final List<String> places;
  // The official sheet with the original task, where the app does not contain its text.
  final String? worksheetUrl;
  // The practice task: the original one with other values, part by part.
  final Example? worked;
  // Practice and worksheet are left out where a course has none.
  Lesson({
    required this.number, required this.title, required this.general, required this.examples,
    this.worked, this.worksheetLabel = '', this.worksheet = const [], this.worksheetEnglish = const [],
    this.worksheetUrl, this.page, this.slide = const [], this.places = const [], this.place, this.topic, this.below = const {},
  });
  Lesson _with(Map<String, Figure> figures, List<String> places) {
    // The drawings have ids of their own, so that highlights in the texts keep their place.
    List<Block> add(List<Block> blocks) => [
      for (final block in blocks)
        if (block is FigurePlace) FigureBlock(block.id, figures[block.key] ?? (throw FormatException('No drawing ${block.key}')))
        else ...[block, if (figures[block.id] case final figure?) FigureBlock('${block.id}:figure', figure)],
    ];
    Example both(Example example) => Example(add(example.problem), add(example.solution));
    return Lesson(
      number: number, title: title, general: add(general), examples: [for (final (i, (label, example)) in examples.indexed) if (places.isEmpty || places[i] != '') (label, both(example))],
      places: [for (final place in places) if (place != '') place],
      worked: worked == null ? null : both(worked!), worksheetLabel: worksheetLabel, worksheet: worksheet,
      worksheetEnglish: worksheetEnglish, worksheetUrl: worksheetUrl, page: page, slide: add(slide), place: place, topic: topic, below: below,
    );
  }
  /// The general theory in the order of the page: its blocks, and each example behind the text it belongs to.
  late final List<({Block? block, (String, Example)? example})> explained = () {
    final result = <({Block? block, (String, Example)? example})>[];
    var title = '';
    void close() {
      for (final (i, example) in examples.indexed) { if (places.isNotEmpty && places[i] == title) result.add((block: null, example: example)); }
    }
    for (final block in general) {
      if (block is HeadingBlock) {
        close();
        title = block.position;
      }
      result.add((block: block, example: null));
    }
    close();
    return [...result, if (places.isEmpty) for (final example in examples) (block: null, example: example)];
  }();
  /// The titles that can be marked: those without other titles below them. Their text stands directly below them.
  late final List<HeadingBlock> concepts = () {
    final titles = general.whereType<HeadingBlock>().toList();
    return [for (final (i, title) in titles.indexed) if (i + 1 == titles.length || titles[i + 1].level <= title.level) title];
  }();
  /// The title with the first text below a [title] that has other titles.
  HeadingBlock conceptOf(HeadingBlock title) => general.whereType<HeadingBlock>().skipWhile((one) => one != title).firstWhere(concepts.contains);
  Iterable<Block> get _general => [
    ...slide,
    for (final (:block, :example) in explained) ...[?block, ...?example?.$2.problem, ...?example?.$2.solution],
  ];
  Iterable<Block> get _practice => [...?worked?.problem, ...?worked?.solution];
  Iterable<Block> get theory => [..._general, ..._practice];
  // In the order of the page.
  Iterable<Block> get blocks => [..._general, ...worksheetEnglish, ...worksheet, ..._practice];
}

class ScriptSheet {
  final String title;
  final List<Lesson> lessons;
  // Set where a course does not count its sheets 1, 2, 3, …
  final int? number;
  const ScriptSheet(this.title, this.lessons, {this.number});
}

/// A title of the general theory with everything below it, up to the next title.
class TheoryPart {
  final Lesson lesson;
  final HeadingBlock heading;
  final List<Block> blocks;
  TheoryPart(this.lesson, this.heading, this.blocks);
  late final String _text = _textOf(blocks);
  late final String _plainTitle = _plain(heading.title);
}
String _plain(String text) => searchable(text).replaceAll('’', "'").replaceAll(RegExp(r' \(.*\)$'), '').trim();
String _textOf(Iterable<Block> blocks) => searchable([for (final block in blocks) switch (block) {
  TextBlock(:final text) => text,
  TableBlock(:final rows) => rows.expand((row) => row).join(' '),
  CodeBlock(:final code) => code,
  _ => '',
}].join('\n'));

/// A concept that the search suggests: a title of the script or a technical word, with the place it leads to.
class Concept {
  final String name;
  /// The number of its place, such as 1.1.2.1.
  final String number;
  final Lesson lesson;
  /// The title or the text it leads to. Null for the beginning of the lesson.
  final String? block;
  /// Its German names.
  final Set<String> german;
  final Iterable<Block> _blocks;
  Concept(this.name, this.number, this.lesson, {this.block, this.german = const {}, Iterable<Block> blocks = const []}) : _blocks = blocks;
  late final String _name = searchable(name);
  late final Map<String, String> _german = {for (final one in german) one: searchable(one)};
  late final String _text = _textOf(_blocks);
}
typedef Suggestion = ({Concept concept, String? german});

// The German names stand in brackets behind the English ones. Formulas and remarks in brackets are no names.
final _german = RegExp(r'\((?!for |see |that |then |also |or |and |a |an |the |with |without |if |in |not |here |so |as |only )([A-Za-zÄÖÜäöüß][A-Za-zÄÖÜäöüß ,’\-]{2,})\)');
Set<String> _germanIn(Iterable<String> texts) => {for (final text in texts) for (final match in _german.allMatches(text)) for (final name in match[1]!.split(', ')) if (name.length > 2) name.trim()};
Iterable<String> _wordsOf(Iterable<Block> blocks) => blocks.expand((block) => switch (block) {
  TextBlock(:final text) => [text], TableBlock(:final rows) => rows.expand((row) => row), _ => const <String>[] });

/// Capital letters, umlauts and hyphens make no difference in a search.
String searchable(String text) => text.toLowerCase().replaceAll('ä', 'a').replaceAll('ö', 'o').replaceAll('ü', 'u').replaceAll('ß', 'ss').replaceAll(RegExp('[-–]'), ' ');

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
  /// Each of the [figures] stands behind the block whose id is its key.
  Script(this.course, List<ScriptSheet> sheets, this.glossary, {this.label = 'Blatt', this.heading = 'Übungsblatt', Map<String, Figure> figures = const {}}) :
    sheets = [
      for (final sheet in sheets) ScriptSheet(sheet.title, [for (final lesson in sheet.lessons) lesson._with(figures, examplePlaces[course.id]?[lesson.number] ?? const [])], number: sheet.number),
    ];
  late final List<TheoryPart> theoryParts = [
    for (final sheet in sheets) for (final lesson in sheet.lessons)
      for (final (i, block) in lesson.general.indexed) if (block is HeadingBlock)
        // A title with other titles stands for the first text below it.
        TheoryPart(lesson, block, lesson.general.skip(i + 1).skipWhile((next) => next is HeadingBlock).takeWhile((next) => next is! HeadingBlock).toList()),
  ];
  /// Everything the search can suggest. A technical word that is a title too stands here only once.
  late final List<Concept> concepts = () {
    final titles = [
      for (final lesson in sheets.expand((sheet) => sheet.lessons)) ...[
        if (lesson.topic case (final number, final title)?) Concept(title, number, lesson),
        Concept(lesson.title, lesson.shown, lesson, blocks: theoryParts.isEmpty ? lesson.blocks : const []),
      ],
      for (final part in theoryParts) Concept(part.heading.title, '${part.lesson.number}.${part.heading.position}', part.lesson,
        block: part.heading.id, german: _germanIn(_wordsOf(part.blocks)), blocks: part.blocks),
    ];
    final known = {for (final title in titles) title._name};
    final texts = [for (final lesson in sheets.expand((sheet) => sheet.lessons)) for (final block in lesson.general) if (block is TextBlock) (lesson, block, block.text.replaceAll(RegExp(r'\$[^$]*\$'), ' ').toLowerCase())];
    return [
      for (final MapEntry(key: term, value: definition) in glossary.entries)
        if (!known.contains(searchable(term)) && !known.contains('${searchable(term)}s'))
          if (partFor(term) case final part?) _word(term, definition, part.lesson, part)
          else if (texts.where((one) => one.$3.contains(term.toLowerCase()) && matchers[term]!.hasMatch(one.$3)).firstOrNull case (final lesson, final block, _)?)
            _word(term, definition, lesson, partOf(block), block),
      ...titles,
    ];
  }();
  Concept _word(String term, String definition, Lesson lesson, TheoryPart? part, [Block? block]) => Concept(
    term[0].toUpperCase() + term.substring(1), part == null ? lesson.number : '${lesson.number}.${part.heading.position}', lesson,
    block: block?.id ?? part?.heading.id,
    german: _germanIn([definition, for (final text in _wordsOf(part?.blocks ?? const []))
      for (final match in RegExp('${matchers[term]!.pattern} (\\([^()]+\\))', caseSensitive: false).allMatches(text)) match[1]!]));

  /// The concepts for the first letters of an English or a German word, the best ones first.
  /// Another ending of the word is found too: Reflexivität leads to reflexiv. A word that is in no name leads to the titles that use it.
  List<Suggestion> suggest(String typed) {
    final whole = searchable(typed).trim();
    for (var length = whole.length; length > 0 && (length == whole.length || length >= 5 && length * 5 > whole.length * 2); length--) {
      final query = whole.substring(0, length).trim(), word = RegExp(r'(?<![a-z])' + RegExp.escape(query));
      final found = <(int, int, Suggestion)>[];
      for (final concept in concepts) {
        String? german(bool Function(String) fits) => concept._german.entries.where((one) => fits(one.value)).firstOrNull?.key;
        void add(int rank, [String? name]) => found.add((rank, concept.name.length, (concept: concept, german: name)));
        if (concept._name.startsWith(query)) { add(0); }
        else if (german((name) => name.startsWith(query)) case final name?) { add(1, name); }
        else if (word.hasMatch(concept._name)) { add(2); }
        else if (german(word.hasMatch) case final name?) { add(3, name); }
        else if (query.length > 2 && concept._name.contains(query)) { add(4); }
        else if (query.length > 2) { if (german((name) => name.contains(query)) case final name?) add(5, name); }
      }
      if (found.isEmpty && query.length > 2) {
        for (final concept in concepts) { if (concept._text.contains(query)) found.add((6, 0, (concept: concept, german: null))); }
      }
      if (found.isEmpty) continue;
      // The same German name leads to one place only.
      final names = <String>{}, order = [for (final (i, one) in found.indexed) (one.$1, one.$2, i, one.$3)]
        ..sort((a, b) => a.$1 != b.$1 ? a.$1 - b.$1 : a.$2 != b.$2 && a.$1 != 1 ? a.$2 - b.$2 : a.$3 - b.$3);
      return [for (final (_, _, _, one) in order) if (one.german == null || names.add(one.german!)) one];
    }
    return const [];
  }
  final Map<String, TheoryPart?> _parts = {};
  /// The part of the theory that explains a [term] of the glossary, or null if none does: the part with this title,
  /// else the first one that names the term together with its German name, else one with the term in its title.
  TheoryPart? partFor(String term) => _parts.putIfAbsent(term, () {
    if (termPlaces[course.id]?[term] case final place?) return theoryParts.where((part) => '${part.lesson.number}:${part.heading.position}' == place).firstOrNull;
    final word = _plain(term), forms = {word, '${word}s', '${word}es', if (word.endsWith('s')) word.substring(0, word.length - 1),
      if (word.endsWith('y')) '${word.substring(0, word.length - 1)}ies', if (word.endsWith('ies')) '${word.substring(0, word.length - 3)}y'};
    // A quick look for the letters that all forms have in common comes before the slow patterns.
    final core = word.replaceAll(RegExp(r'(ies|es|s|y)$'), '');
    final some = '(?:${[for (final form in forms) RegExp.escape(form)].join('|')})';
    final named = RegExp('(?<![a-z])$some \\((?!for |see |that |then |also |or |and |a |the )[a-z][^()]*\\)'), within = RegExp('(?<![a-z])$some(?![a-z])');
    return theoryParts.where((part) => forms.contains(part._plainTitle)).firstOrNull
      ?? theoryParts.where((part) => part._text.contains(core) && named.hasMatch(part._text)).firstOrNull
      ?? theoryParts.where((part) => part._plainTitle.contains(core) && within.hasMatch(part._plainTitle)).firstOrNull;
  });
  late final Map<String, TheoryPart> _partOf = {for (final part in theoryParts) for (final block in part.blocks) block.id: part};
  /// The part of the theory in which a block stands.
  TheoryPart? partOf(Block block) => _partOf[block.id];
  int numberOf(int sheet) => sheets[sheet].number ?? sheet + 1;
}

/// Reads the plain format in which lessons are written: paragraphs separated by
/// blank lines, `## Title` on its own line with `###` and `####` for the titles below it, `@ name` for the drawing
/// 'lesson:name', points of a list with `- ` and steps of a method with `#1. ` on one line each, `$$ formula $$` on its own line, tables with `|` (a bar inside
/// a cell is written `\|`) and code between ``` lines. The word after ``` says how the course's check in tool/ tests it;
/// ```er starts an E-R diagram, see Diagram. Relational algebra is written between ⟦ and ⟧, see relational.
/// Where a text was taken out, `~12` on its own line gives the next block the number 12, and `{h7}` behind a title is its id.
/// So all others keep their ids, and with them the marks of the readers.
final _step = RegExp(r'^#(\d+\.) +'), _title = RegExp(r'^(#{2,4}) +(.+?)(?: \{(h(\d+)i*)\})?$'), _number = RegExp(r'^~(\d+)$');
List<Block> parseBlocks(String id, String source) {
  final blocks = <Block>[], numbers = <int>[];
  var titles = 0, drawings = 0, skipped = 0;
  // Titles and drawings do not count, so that highlights keep their place when one is added.
  int count() => blocks.length - blocks.whereType<HeadingBlock>().length - drawings;
  String next() => '$id${count() + skipped}';
  final lines = relational(source).trim().split('\n');
  for (var i = 0; i < lines.length; i++) {
    final line = lines[i].trim();
    if (line.isEmpty) continue;
    if (_title.firstMatch(line) case final match?) {
      final level = match[1]!.length - 1;
      if (level > numbers.length + 1) throw FormatException('A title without the one above it in $id', line);
      final last = level > numbers.length ? 0 : numbers[level - 1];
      numbers..length = level - 1 ..add(last + 1);
      // The first title directly below another one takes its id from that one. So the ids of the others, and with them
      // the marks of the readers, stay the same when a text gets a title of its own.
      if (match[3] case final own?) {
        titles = int.parse(match[4]!);
        blocks.add(HeadingBlock('$id$own', numbers.join('.'), match[2]!));
      } else if (blocks.lastOrNull case final HeadingBlock above) {
        blocks.add(HeadingBlock('${above.id}i', numbers.join('.'), match[2]!));
      } else {
        blocks.add(HeadingBlock('${id}h${++titles}', numbers.join('.'), match[2]!));
      }
    } else if (_number.firstMatch(line) case final match?) {
      skipped = int.parse(match[1]!) - count();
    } else if (line.startsWith('@ ')) {
      drawings++;
      blocks.add(FigurePlace('$id@${line.substring(2)}', '${id.split(':').first}:${line.substring(2)}'));
    } else if (line.startsWith('- ')) {
      blocks.add(PointBlock(next(), line.substring(2).trim()));
    } else if (_step.firstMatch(line) case final match?) {
      blocks.add(PointBlock(next(), line.substring(match.end), number: match[1]!));
    } else if (line.startsWith('```')) {
      final end = lines.indexWhere((l) => l.trim() == '```', i + 1);
      if (end < 0) throw FormatException('Unclosed code block in $id', source);
      final code = lines.sublist(i + 1, end).join('\n');
      blocks.add(line == '```er' ? DiagramBlock(next(), Diagram.parse(code)) : CodeBlock(next(), code, highlighted: line != '```text'));
      i = end;
    } else if (line.startsWith(r'$$')) {
      if (line.length < 5 || !line.endsWith(r'$$')) throw FormatException('Formula must be one line in $id', line);
      // $$! marks a defining formula or key result without changing its TeX.
      final important = line.startsWith(r'$$! ');
      blocks.add(MathBlock(next(), line.substring(important ? 4 : 2, line.length - 2).trim(), important: important));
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
      while (i < lines.length && lines[i].trim().isNotEmpty && !lines[i].trim().startsWith(RegExp(r'```|\$\$|\||- |@ |#\d+\. |##'))) {
        text.add(lines[i].trim());
        i++;
      }
      i--;
      blocks.add(TextBlock(next(), text.join(' ')));
    }
  }
  return blocks;
}

/// Builds a lecture from its pages. Each page begins with a line
///
///     = 9 | English title | German title on the slide
///
/// The number is the page in the PDF, so page 9 of lecture 1 is section 1.9. `= 24-25` stands for pages with the
/// same content, `= 9 (10)` for a page on which another number is printed. Below stands first what the slide says,
/// mostly as points, and after a line `---` the explanation. `--- example` or `--- exam` (a task from an old exam)
/// and `--- solution` begin a worked example. Tests may only ask what the slides say.
ScriptSheet lecture(int number, String title, String source) => ScriptSheet(title, number: number, [
  for (final page in source.trim().split(RegExp(r'^(?== \d)', multiLine: true))) _page(number, page),
]);

Lesson _page(int lecture, String source) {
  final lines = source.trim().split('\n'), head = [for (final part in lines.first.substring(2).split(' | ')) part.trim()];
  final place = RegExp(r'^(\d+)(?:-(\d+))?(?: \((\d+)(?:-(\d+))?\))?$').firstMatch(head.first);
  if (place == null || head.length != 3) throw FormatException('Unknown page in lecture $lecture', lines.first);
  final number = '$lecture.${place[1]}', slide = StringBuffer(), general = StringBuffer(), examples = <(String, StringBuffer, StringBuffer)>[];
  var part = slide;
  for (final line in lines.skip(1)) {
    switch (line.trim()) {
      case '---': part = general;
      case '--- example' || '--- exam':
        examples.add((line.trim() == '--- exam' ? 'Old exam task' : 'Example', StringBuffer(), StringBuffer()));
        part = examples.last.$2;
      case '--- solution': part = examples.last.$3;
      default: part.writeln(line);
    }
  }
  final pages = place[2] == null ? 'Page ${place[1]}' : 'Pages ${place[1]}–${place[2]}';
  final printed = switch ((place[3], place[4])) {
    (null, _) => '', (final one?, null) => ' (number $one on the slide)', (final one?, final last?) => ' (numbers $one–$last on the slides)'};
  return Lesson(
    number: number, title: head[1],
    page: '$pages$printed · ${head[2]}',
    slide: parseBlocks('$number:s', '$slide'), general: parseBlocks('$number:x', '$general'),
    examples: [
      for (final (i, (label, problem, solution)) in examples.indexed)
        (label, Example(parseBlocks('$number:e${i}p', '$problem'), parseBlocks('$number:e${i}s', '$solution'))),
    ],
  );
}

/// Builds a lesson from texts in that format.
Lesson lesson(String number, String title, {
  required String general, required (String, String) example,
  required (String, String) worked, required String english, required (String, String) worksheet,
  // Set when a worked example is replaced, so that highlights in the old one do not appear in the new one.
  String workedVersion = '',
}) => Lesson(
  number: number, title: title,
  general: parseBlocks('$number:g', general),
  examples: [
    ('Example', Example(parseBlocks('$number:ep', example.$1), parseBlocks('$number:es', example.$2))),
  ],
  worked: Example(parseBlocks('$number:wp$workedVersion', worked.$1), parseBlocks('$number:ws$workedVersion', worked.$2)),
  worksheetLabel: worksheet.$1, worksheet: parseBlocks('$number:o', worksheet.$2),
  worksheetEnglish: parseBlocks('$number:oe', english),
);

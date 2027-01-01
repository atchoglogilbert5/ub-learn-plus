import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ub_content/ub_content.dart';
import 'package:ub_learn_plus/progress.dart';
import 'package:ub_learn_plus/unclear.dart';

void main() {
  // The real fonts of the formulas. The square signs of the test font are too low for large brackets.
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    var loaded = 0;
    for (final font in jsonDecode(await rootBundle.loadString('FontManifest.json')) as List) {
      final family = font['family'] as String;
      if (!family.contains('KaTeX')) continue;
      final loader = FontLoader(family);
      for (final one in font['fonts'] as List) { loader.addFont(rootBundle.load(one['asset'] as String)); }
      await loader.load();
      loaded++;
    }
    expect(loaded, greaterThan(10));
  });
  test('titles of former versions keep their marks, and every course its percentage', () {
    for (final id in ['mathematik_1', 'functional_programming', 'formal_logic', 'databases']) {
      final script = scripts[id]!, concepts = conceptsOf(script).toSet();
      // Before version 2.10.1 every title had a mark of its own, also those with others below them.
      final lessons = script.sheets.expand((sheet) => sheet.lessons);
      final before = {for (final lesson in lessons) ...[for (final title in lesson.concepts) title.id.replaceFirst(RegExp(r'i+$'), ''), if (lesson.worked != null) workedId(lesson)]};
      expect(before.length, concepts.length, reason: id);
      Set<String> marked(Map<String, Unclear> marks, Clarity clarity) => {for (final MapEntry(:key, :value) in marksOf(marks).entries) if (concepts.contains(key) && clarityOf(value) == clarity) key};
      const mark = (ranges: [[0, 1]], text: '', updated: 5);
      expect(marked(withConcepts(script, {for (final id in before) clearId(id): mark}), Clarity.clear), concepts, reason: id);
      expect(marked(withConcepts(script, {for (final id in before) id: mark}), Clarity.unclear), concepts, reason: id);
      // The mark of a text that was taken out does not go over to the next one.
      final empty = [for (final lesson in lessons) for (final title in lesson.general.whereType<HeadingBlock>()) if (!concepts.contains(title.id) && !before.contains(title.id)) title.id];
      expect(empty, isNotEmpty);
      expect(marked(withConcepts(script, {for (final id in empty) clearId(id): mark}), Clarity.clear), isEmpty, reason: id);
    }
    // The old mark stays for devices with a former version, and the newer one of the two counts.
    final script = scripts['mathematik_1']!, lesson = script.sheets[0].lessons[3];
    final old = clearId(lesson.general.first.id), now = clearId(lesson.concepts.first.id);
    Unclear mark(int updated, [bool marked = true]) => (ranges: marked ? [[0, 1]] : [], text: '', updated: updated);
    final first = withConcepts(script, {old: mark(5)});
    expect((first[old]!.ranges.length, first[now]!.text, first[now]!.updated), (1, 'Hidden part of a case', 5));
    expect(withConcepts(script, first), first);
    expect(withConcepts(script, {old: mark(5), now: mark(9, false)})[now]!.ranges, isEmpty);
    expect(withConcepts(script, {old: mark(9, false), now: mark(5)})[now]!.ranges, isEmpty);
    // In the list of what is not clear it stands once.
    expect(unclearEntries(script, withConcepts(script, {lesson.general.first.id: mark(5)})).map((one) => (one.number, one.text)), [('1.4.1.1', 'Hidden part of a case')]);
  });
  test('red and green never lie on the same words, and former versions can read both', () {
    expect(cutRanges([[0, 5], [8, 12], [20, 30]], [3, 9]), [[0, 3], [9, 12], [20, 30]]);
    expect(cutRanges([[0, 30]], [10, 20]), [[0, 10], [20, 30]]);
    expect(cutRanges([[10, 20]], [5, 25]), isEmpty);
    expect(clearNow((red: [[4, 6]], green: [[0, 4], [9, 10]])), isA<Marks>().having((marks) => marks.red, 'red', isEmpty).having((marks) => marks.green, 'green', [[0, 6], [9, 10]]));
    final stored = {'1.1:g0': (ranges: [[0, 3]], text: 'abc', updated: 1), clearId('1.1:g0'): (ranges: [[4, 6]], text: 'de', updated: 2), clearId('1.2:g0'): (ranges: [[0, 1]], text: 'x', updated: 2), '1.3:g0': (ranges: <List<int>>[], text: '', updated: 3)};
    final marks = marksOf(unclearFromJson(jsonDecode(jsonEncode(unclearToJson(stored)))));
    expect(marks.map((id, one) => MapEntry(id, clarityOf(one))), {'1.1:g0': Clarity.unclear, '1.2:g0': Clarity.clear});
    // Only what is not clear stands in the list.
    expect(unclearEntries(scripts['mathematik_1']!, stored).map((entry) => entry.id), ['1.1:g0']);
  });
  testWidgets('every marked formula and title is drawn in the list', (tester) async {
    for (final script in scripts.values) {
      final blocks = [for (final lesson in script.sheets.expand((sheet) => sheet.lessons)) for (final block in lesson.blocks) if (block is MathBlock || block is HeadingBlock) block.id];
      final entries = unclearEntries(script, {for (final id in blocks) id: (ranges: [[0, 1]], text: '', updated: 1)});
      expect(entries, isNotEmpty);
      for (var i = 0; i < entries.length; i += 40) {
        late BuildContext page;
        await tester.pumpWidget(MaterialApp(key: UniqueKey(), home: Builder(builder: (context) { page = context; return const Scaffold(); })));
        tester.view.physicalSize = const Size(1080, 30000);
        addTearDown(tester.view.reset);
        unawaited(showUnclear(page, entries: entries.skip(i).take(40).toList(), clarity: (_) => Clarity.unclear, clear: () => 0, onChanged: (_, _) {}, onOpen: (_) {}));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        expect(tester.takeException(), isNull, reason: '${script.course.id} from ${entries[i].id}');
        expect(find.byType(ErrorWidget), findsNothing);
      }
    }
  });
}

import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ub_content/ub_content.dart';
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
        unawaited(showUnclear(page, entries: entries.skip(i).take(40).toList(), clarity: (_) => Clarity.unclear, clear: () => 0, onSwitch: (_) {}, onUndo: (_) {}, onOpen: (_) {}));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        expect(tester.takeException(), isNull, reason: '${script.course.id} from ${entries[i].id}');
        expect(find.byType(ErrorWidget), findsNothing);
      }
    }
  });
}

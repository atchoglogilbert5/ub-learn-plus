import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ub_learn_plus/main.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  test('all worksheet topics have three examples, a real task and glossary coverage', () {
    var count = 0;
    for (var i = 0; i < sheets.length; i++) {
      for (var j = 0; j < sheets[i].topics.length; j++) {
        final id = '${i+1}.${j+1}';
        expect(workedExamples[id], hasLength(4));
        expect(actualExercises[id], isNotEmpty);
        count++;
      }
    }
    expect(count, 63);
    expect(glossary.length, greaterThanOrEqualTo(200));
    expect(glossary['cardinality'], contains('size'));
    expect(theoryColor(false, true), const Color(0xff86efac));
    expect(theoryColor(true, true), const Color(0xffffdf7e));
  });
  testWidgets('ring floats at center-right, updates and saves as content scrolls', (tester) async {
    tester.binding.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.binding.platformDispatcher.clearPlatformBrightnessTestValue);
    await tester.pumpWidget(const MathsReader());
    await tester.pumpAndSettle();
    final ring = find.byType(CircularProgressIndicator);
    final originalPosition = tester.getTopLeft(ring);
    expect(tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor, Colors.black);
    expect(find.text('UB LEARN PLUS'), findsNothing);
    expect(tester.widget<CircularProgressIndicator>(ring).value, 0);
    final glossaryChip = find.textContaining('All definitions (').first;
    await tester.ensureVisible(glossaryChip);
    await tester.tap(glossaryChip);
    await tester.pumpAndSettle();
    expect(find.text('Technical definitions'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'cardinality');
    await tester.pumpAndSettle();
    expect(find.text('cardinality'), findsWidgets);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(originalPosition.dx, greaterThan(tester.view.physicalSize.width / tester.view.devicePixelRatio / 2));
    final scroll = tester.widget<SingleChildScrollView>(find.byType(SingleChildScrollView).first).controller!;
    scroll.jumpTo(scroll.position.maxScrollExtent / 2);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(tester.widget<CircularProgressIndicator>(ring).value, closeTo(0.5, 0.01));
    expect(tester.getTopLeft(ring), originalPosition);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getDouble('reader.progress.v2'), closeTo(0.5, 0.01));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(const MathsReader());
    await tester.pumpAndSettle();
    expect(tester.widget<CircularProgressIndicator>(ring).value, closeTo(0.5, 0.01));
    final restored = tester.widget<SingleChildScrollView>(find.byType(SingleChildScrollView).first).controller!;
    restored.jumpTo(restored.position.maxScrollExtent);
    await tester.pumpAndSettle();
    expect(tester.widget<CircularProgressIndicator>(ring).value, 1);
    expect(find.text('00:00'), findsNothing);
    expect(find.text('est. left'), findsNothing);
    expect(find.text('Amazing!'), findsNothing);
    expect(find.text('Keep going!'), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}

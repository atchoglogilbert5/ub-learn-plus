import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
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
        expect(generalProblems[id], hasLength(2));
        expect(detailedSolutions[id]!.problem, isNotEmpty);
        expect(detailedSolutions[id]!.steps.length, greaterThanOrEqualTo(5));
        count++;
      }
    }
    expect(count, 63);
    expect(glossary.length, greaterThanOrEqualTo(200));
    expect(glossary['cardinality'], contains('size'));
    expect(theoryColor(false, true), const Color(0xff86efac));
    expect(theoryColor(true, true), const Color(0xffff8989));
  });
  testWidgets('top progress circle stays fixed, inline definition opens and reading position saves', (tester) async {
    tester.binding.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.binding.platformDispatcher.clearPlatformBrightnessTestValue);
    await tester.pumpWidget(const MathsReader());
    await tester.pumpAndSettle();
    final bar = find.byType(CircularProgressIndicator);
    expect(find.text('ÜBUNGSBLATT 1'), findsOneWidget);
    expect(find.text('ÜBUNGSBLATT 10'), findsNothing); // Distant sheets are not built.
    final originalPosition = tester.getTopLeft(bar);
    expect(tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor, Colors.black);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(find.text('0.00%'), findsOneWidget);
    expect(find.text('UB LEARN PLUS'), findsNothing);
    expect(tester.widget<CircularProgressIndicator>(bar).value, 0);
    final theory = find.byKey(const ValueKey('1.1:p0'));
    await tester.ensureVisible(theory);
    final paragraph = find.descendant(of: theory, matching: find.byType(RichText)).first;
    final renderer = tester.renderObject<RenderParagraph>(paragraph);
    final text = renderer.text.toPlainText();
    final offset = text.indexOf('statement');
    expect(offset, greaterThanOrEqualTo(0));
    final boxes = renderer.getBoxesForSelection(TextSelection(baseOffset: offset, extentOffset: offset+9));
    await tester.tapAt(renderer.localToGlobal(boxes.first.toRect().center));
    await tester.pumpAndSettle();
    expect(find.text('statement'), findsWidgets);
    expect(find.text('All definitions'), findsOneWidget);
    await tester.tap(find.text('All definitions'));
    await tester.pumpAndSettle();
    expect(find.text('Technical definitions'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'cardinality');
    await tester.pumpAndSettle();
    expect(find.text('cardinality'), findsWidgets);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    final viewportWidth = tester.view.physicalSize.width / tester.view.devicePixelRatio;
    expect(tester.getSize(bar), const Size(64, 64));
    expect(tester.getCenter(bar).dx, closeTo(viewportWidth / 2, 1));
    expect(tester.getTopLeft(bar).dy, lessThan(20));
    double value() => tester.widget<CircularProgressIndicator>(bar).value!;
    ScrollController controller() => tester.widget<CustomScrollView>(find.byType(CustomScrollView)).controller!;
    controller().jumpTo(controller().position.maxScrollExtent / 2);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 400));
    final middle = value();
    expect(middle, inInclusiveRange(0.2, 0.8));
    expect(tester.getTopLeft(bar), originalPosition);
    expect(find.text('${((middle * 10000).floor() / 100).toStringAsFixed(2)}%'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getDouble('reader.progress.v2'), closeTo(middle, 0.000001));
    // Reopening returns to exactly the same place.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(const MathsReader());
    await tester.pumpAndSettle();
    expect(value(), closeTo(middle, 0.0001));
    // Scrolling back from a restored position lowers the progress.
    controller().jumpTo(controller().offset - 3000);
    await tester.pumpAndSettle();
    expect(value(), lessThan(middle));
    // The sheet menu lands exactly on the heading, forwards and backwards.
    for (final sheet in [10, 3]) {
      await tester.tap(find.byType(PopupMenuButton<int>));
      await tester.pumpAndSettle();
      final entry = find.byWidgetPredicate((w) => w is PopupMenuItem<int> && w.value == sheet - 1);
      await tester.ensureVisible(entry);
      await tester.pumpAndSettle();
      await tester.tap(entry);
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('ÜBUNGSBLATT $sheet')).dy,
        inInclusiveRange(tester.getBottomLeft(bar).dy, tester.getBottomLeft(bar).dy + 46));
    }
    // The real end reads 100 percent, and stays there after reopening.
    for (var i = 0; i < 40 && value() < 1; i++) {
      controller().jumpTo(controller().position.maxScrollExtent);
      await tester.pumpAndSettle();
    }
    expect(value(), 1);
    expect(find.text('100.00%'), findsOneWidget);
    expect(find.text('Reading complete'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(const MathsReader());
    await tester.pumpAndSettle();
    expect(value(), 1);
    // The beginning reads zero again.
    for (var i = 0; i < 80 && value() > 0; i++) {
      controller().jumpTo(controller().position.minScrollExtent);
      await tester.pumpAndSettle();
    }
    expect(value(), 0);
    expect(find.text('00:00'), findsNothing);
    expect(find.text('est. left'), findsNothing);
    expect(find.text('Amazing!'), findsNothing);
    expect(find.text('Keep going!'), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}

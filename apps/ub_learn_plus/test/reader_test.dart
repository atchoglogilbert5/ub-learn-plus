import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ub_content/ub_content.dart';
import 'package:ub_learn_plus/main.dart';
import 'package:ub_learn_plus/reader.dart';

Future<void> openMaths(WidgetTester tester) async {
  await tester.pumpWidget(const MathsReader());
  await tester.pumpAndSettle();
  final card = find.byKey(const ValueKey('course-mathematik_1'));
  await tester.ensureVisible(card);
  await tester.pumpAndSettle();
  await tester.tap(card);
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  test('theory colours', () {
    expect(theoryColor(false, true), const Color(0xff86efac));
    expect(theoryColor(true, true), const Color(0xffff8989));
  });
  testWidgets('top progress circle stays fixed, inline definition opens and reading position saves', (tester) async {
    tester.binding.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.binding.platformDispatcher.clearPlatformBrightnessTestValue);
    await openMaths(tester);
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
    await openMaths(tester);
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
    await openMaths(tester);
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
  testWidgets('home lists started and other courses and follows the reading progress', (tester) async {
    await tester.pumpWidget(const MathsReader());
    await tester.pumpAndSettle();
    expect(find.text('Hey Kossivi,'), findsOneWidget);
    // Formal Logic is ready, while Maths remains completed.
    expect(find.text('Active courses'), findsOneWidget);
    expect(find.text('Formal Logic'), findsOneWidget);
    final done = tester.getTopLeft(find.text('Completed courses')).dy;
    final maths = tester.getTopLeft(find.byKey(const ValueKey('course-mathematik_1'))).dy;
    final more = tester.getTopLeft(find.text('Future courses')).dy;
    final pdp = tester.getTopLeft(find.textContaining('Functional Programming')).dy;
    expect(done < maths && maths < more && more < pdp, isTrue);
    for (final course in courses) {
      expect(find.textContaining(course.title), findsWidgets);
    }
    expect(find.text('Completed'), findsOneWidget);
    final heights = {for (final card in find.ancestor(of: find.byType(LinearProgressIndicator), matching: find.byType(InkWell)).evaluate()) card.size!.height.round()};
    expect(heights, hasLength(1), reason: 'all cards have the same height');
    // A future course opens its blank script.
    await tester.ensureVisible(find.textContaining('Functional Programming'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Functional Programming'));
    await tester.pumpAndSettle();
    expect(find.byType(ReadingScreen), findsNothing);
    expect(find.byType(BlankScriptScreen), findsOneWidget);
    expect(find.textContaining('Functional Programming'), findsOneWidget);
    expect(find.text('0.00%'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    // The button opens the maths course; going back shows the new progress.
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.byType(ReadingScreen), findsOneWidget);
    final scroll = tester.widget<CustomScrollView>(find.byType(CustomScrollView)).controller!;
    scroll.jumpTo(3000);
    await tester.pumpAndSettle();
    final progress = tester.widget<CircularProgressIndicator>(find.byType(CircularProgressIndicator)).value!;
    expect(progress, greaterThan(0));
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    final saved = await SharedPreferences.getInstance();
    expect(saved.getDouble('reader.progress.v2'), closeTo(progress, 0.000001));
    expect(find.text('Continue'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('a course that reached the end stays completed', (tester) async {
    SharedPreferences.setMockInitialValues({'reader.progress.v2': 0.995});
    await openMaths(tester);
    final circle = find.byType(CircularProgressIndicator);
    double value() => tester.widget<CircularProgressIndicator>(circle).value!;
    ScrollController controller() => tester.widget<CustomScrollView>(find.byType(CustomScrollView)).controller!;
    for (var i = 0; i < 40 && value() < 1; i++) {
      controller().jumpTo(controller().position.maxScrollExtent);
      await tester.pumpAndSettle();
    }
    expect(value(), 1);
    // Scroll back, leave and restart the app: it is still completed.
    controller().jumpTo(controller().offset - 4000);
    await tester.pumpAndSettle();
    expect(value(), lessThan(1));
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Completed'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(const MathsReader());
    await tester.pumpAndSettle();
    expect(find.text('Completed'), findsOneWidget);
    expect(tester.widgetList<LinearProgressIndicator>(find.byType(LinearProgressIndicator)).map((w) => w.value), contains(1.0));
    expect((await SharedPreferences.getInstance()).getBool('course.completed.mathematik_1'), isTrue);
    // The reading position itself is kept, not forced to the end.
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getDouble('reader.progress.v2'), lessThan(1));
  });
  testWidgets('a course that was already at 100 percent counts as completed', (tester) async {
    SharedPreferences.setMockInitialValues({'reader.progress.v2': 1.0});
    await tester.pumpWidget(const MathsReader());
    await tester.pumpAndSettle();
    expect(find.text('Completed'), findsOneWidget);
  });
  testWidgets('BWL and VWL open independent general-theory readers', (tester) async {
    await tester.pumpWidget(const MathsReader());
    await tester.pumpAndSettle();
    for (final (course, heading) in [(bwl, 'EINHEIT 1'), (vwl, 'TERMIN 1')]) {
      final card = find.byKey(ValueKey('course-${course.id}'));
      await tester.ensureVisible(card);
      await tester.pumpAndSettle();
      await tester.tap(card);
      await tester.pumpAndSettle();
      expect(find.byType(ReadingScreen), findsOneWidget);
      expect(find.text(heading), findsOneWidget);
      expect(find.text('General theory'), findsWidgets);
      expect(find.text('Targeted theory'), findsNothing);
      expect(find.textContaining('Original worksheet'), findsNothing);
      expect(tester.widget<CircularProgressIndicator>(find.byType(CircularProgressIndicator)).value, 0);
      await tester.tap(find.byType(PopupMenuButton<int>));
      await tester.pumpAndSettle();
      final last = find.byWidgetPredicate((w) => w is PopupMenuItem<int> && w.value == 8);
      await tester.ensureVisible(last);
      await tester.pumpAndSettle();
      await tester.tap(last);
      await tester.pumpAndSettle();
      expect(find.text(course.id == 'bwl' ? 'EINHEIT 9' : 'TERMIN 10'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getDouble(progressKeyFor(course)), greaterThan(0));
      expect(prefs.getDouble(readerProgressKey), isNull);
    }
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getDouble(progressKeyFor(bwl)), greaterThan(0));
    expect(prefs.getDouble(progressKeyFor(vwl)), greaterThan(0));
    expect(tester.takeException(), isNull);
  });
  testWidgets('highlighting a word next to formulas marks exactly that word', (tester) async {
    await openMaths(tester);
    Future<void> mark(String id, String word) async {
      final theory = find.byKey(ValueKey(id));
      await tester.ensureVisible(theory);
      await tester.pumpAndSettle();
      final renderer = tester.renderObject<RenderParagraph>(find.descendant(of: theory, matching: find.byType(RichText)).first);
      final at = renderer.text.toPlainText().indexOf(word);
      expect(at, greaterThanOrEqualTo(0));
      final box = renderer.getBoxesForSelection(TextSelection(baseOffset: at, extentOffset: at + word.length)).first;
      await tester.longPressAt(renderer.localToGlobal(box.toRect().center));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mark unclear'));
      await tester.pumpAndSettle();
      final stored = (await SharedPreferences.getInstance()).getString('reader.unclear.v3')!;
      final range = (jsonDecode(stored)[id] as List).single as List;
      expect(renderer.text.toPlainText(includePlaceholders: false).substring(range[0] as int, range[1] as int), word);
    }
    await mark('1.1:p0', 'quantified');
    await mark('1.1:p1', 'variables');
    await tester.tap(find.byType(PopupMenuButton<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.byWidgetPredicate((w) => w is PopupMenuItem<int> && w.value == 1));
    await tester.pumpAndSettle();
    await mark('2.1:p1', 'distribute');
    await mark('2.1:p0', 'inclusions');
  });
  testWidgets('Formal Logic opens all eleven sheets and stores independent progress', (tester) async {
    SharedPreferences.setMockInitialValues({readerProgressKey: .25});
    await tester.pumpWidget(const MathsReader());
    await tester.pumpAndSettle();
    final logicCard = find.byKey(const ValueKey('course-formal_logic'));
    await tester.ensureVisible(logicCard);
    await tester.pumpAndSettle();
    await tester.tap(logicCard);
    await tester.pumpAndSettle();
    expect(tester.widget<ReadingScreen>(find.byType(ReadingScreen)).course.id, formalLogic.id);
    expect(find.text('ÜBUNGSBLATT 1'), findsOneWidget);
    expect(find.text('Formula structure and truth values'), findsOneWidget);
    await tester.tap(find.byType(PopupMenuButton<int>));
    await tester.pumpAndSettle();
    final last = find.byWidgetPredicate((w) => w is PopupMenuItem<int> && w.value == 10);
    await tester.ensureVisible(last);
    await tester.pumpAndSettle();
    await tester.tap(last);
    await tester.pumpAndSettle();
    expect(find.text('ÜBUNGSBLATT 11'), findsOneWidget);
    expect(find.text('Modal rank and tableau calculus'), findsOneWidget);
    final position = tester.widget<CircularProgressIndicator>(find.byType(CircularProgressIndicator)).value!;
    expect(position, greaterThan(.8));
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getDouble(readerProgressKey), .25);
    expect(prefs.getDouble(progressKeyFor(formalLogic)), closeTo(position, .000001));
    expect(prefs.getString('reader.lastCourse'), formalLogic.id);
    expect(tester.takeException(), isNull);
  });
}


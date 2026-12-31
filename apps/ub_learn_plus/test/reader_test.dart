import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ub_content/ub_content.dart';
import 'package:ub_learn_plus/diagram_view.dart';
import 'package:ub_learn_plus/figure_view.dart';
import 'package:ub_learn_plus/main.dart';
import 'package:ub_learn_plus/progress_circle.dart';
import 'package:ub_learn_plus/progress_store.dart';
import 'package:ub_learn_plus/reader.dart';
import 'package:ub_learn_plus/status.dart';
import 'package:ub_learn_plus/tests.dart';
import 'package:ub_learn_plus/unclear.dart';
import 'package:ub_ui/ub_ui.dart';

Future<void> openMaths(WidgetTester tester) async {
  await tester.pumpWidget(const MathsReader());
  await tester.pumpAndSettle();
  final card = find.byKey(const ValueKey('course-mathematik_1'));
  await tester.ensureVisible(card);
  await tester.pumpAndSettle();
  await tester.tap(card);
  await tester.pumpAndSettle();
}

Future<void> startReading(WidgetTester tester) async {
  await tester.tap(find.text('Start reading'));
  await tester.pumpAndSettle();
  expect(find.text('Start reading'), findsNothing);
}

// Goes to a sheet or test through the menu, which a tap on the progress circle opens.
Future<void> openMenu(WidgetTester tester, String entry) async {
  await tester.tap(find.byType(ProgressCircle));
  await tester.pumpAndSettle();
  final target = find.byKey(ValueKey('menu-$entry'));
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

// Only what is near the screen is built, so a high screen shows a whole lesson.
void useHighScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 5000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

// "Start reading" was pressed for Mathematics I.
final mathsStarted = <String, Object>{startedKeyFor(mathematik1): true};

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(mathsStarted);
    ProgressStore.useMemory();
  });
  testWidgets('top progress circle stays fixed, a blue word opens its theory and reading position saves', (tester) async {
    tester.binding.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.binding.platformDispatcher.clearPlatformBrightnessTestValue);
    await openMaths(tester);
    final bar = find.byType(ProgressCircle);
    expect(find.text('ÜBUNGSBLATT 1'), findsOneWidget);
    // Distant sheets are not built, and not even the rest of the lesson.
    expect(find.text('ÜBUNGSBLATT 10'), findsNothing);
    expect(find.byKey(const ValueKey('1.1:g0')), findsOneWidget);
    expect(find.byKey(const ValueKey('1.1:ms5')), findsNothing);
    final originalPosition = tester.getTopLeft(bar);
    expect(tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor, Colors.black);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(find.text('0.0%'), findsOneWidget);
    expect(find.text('UB LEARN PLUS'), findsNothing);
    expect(tester.widget<ProgressCircle>(bar).progress, 0);
    final theory = find.byKey(const ValueKey('1.1:g0'));
    await tester.ensureVisible(theory);
    final paragraph = find.descendant(of: theory, matching: find.byType(RichText)).first;
    final renderer = tester.renderObject<RenderParagraph>(paragraph);
    final text = renderer.text.toPlainText();
    final offset = text.indexOf('truth value');
    expect(offset, greaterThanOrEqualTo(0));
    final boxes = renderer.getBoxesForSelection(TextSelection(baseOffset: offset, extentOffset: offset + 'truth value'.length));
    await tester.tapAt(renderer.localToGlobal(boxes.first.toRect().center));
    await tester.pumpAndSettle();
    // The theory explains this word, so the tap leads there and not to a popup.
    expect(find.byType(AlertDialog), findsNothing);
    expect(tester.widget<ReadingScreen>(find.byType(ReadingScreen).last).reviewBlock, scripts['mathematik_1']!.partFor('truth value')!.heading.id);
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('search-theory')));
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
    double value() => tester.widget<ProgressCircle>(bar).progress;
    ScrollController controller() => tester.widget<CustomScrollView>(find.byType(CustomScrollView)).controller!;
    controller().jumpTo(controller().position.maxScrollExtent / 2);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 400));
    final middle = value();
    expect(middle, inInclusiveRange(0.2, 0.8));
    expect(tester.getTopLeft(bar), originalPosition);
    expect(find.text('${((middle * 1000).floor() / 10).toStringAsFixed(1)}%'), findsOneWidget);
    final store = await ProgressStore.open();
    expect(store.position(mathematik1), closeTo(middle, 0.000001));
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
      await openMenu(tester, '${sheet - 1}');
      expect(tester.getTopLeft(find.text('ÜBUNGSBLATT $sheet')).dy,
        inInclusiveRange(tester.getBottomLeft(bar).dy, tester.getBottomLeft(bar).dy + 46));
    }
    // The real end reads 100 percent, and stays there after reopening.
    for (var i = 0; i < 40 && value() < 1; i++) {
      controller().jumpTo(controller().position.maxScrollExtent);
      await tester.pumpAndSettle();
    }
    expect(value(), 1);
    expect(find.text('100.0%'), findsOneWidget);
    expect(find.text('Reading complete'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await openMaths(tester);
    expect(value(), 1);
    // The beginning reads zero again.
    for (var i = 0; i < 80 && value() > 1e-9; i++) {
      controller().jumpTo(controller().position.minScrollExtent);
      await tester.pumpAndSettle();
    }
    expect(value(), closeTo(0, 1e-9));
    expect(find.text('0.0%'), findsOneWidget);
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
    final active = tester.getTopLeft(find.text('Active')).dy;
    final fp = tester.getTopLeft(find.textContaining('Functional Programming').first).dy;
    final maths = tester.getTopLeft(find.textContaining('Mathematics I').first).dy;
    final more = tester.getTopLeft(find.text('Upcoming')).dy;
    final oop = tester.getTopLeft(find.textContaining('Object-Oriented Programming')).dy;
    final ready = tester.getTopLeft(find.text('Available')).dy;
    expect(active < maths && maths < ready && ready < fp && fp < more && more < oop, isTrue);
    for (final course in courses) {
      expect(find.textContaining(course.title), findsWidgets);
    }
    // Mathematics I has been read, but its tests are still open.
    expect(find.text('Completed'), findsNothing);
    expect(find.text('100%'), findsOneWidget);
    // Only the started course lists its parts; only the open final test is muted.
    for (final part in ['Reading', 'Section tests', 'Final test']) {
      expect(find.text(part), findsOneWidget);
    }
    expect(find.byWidgetPredicate((w) => w is Opacity && w.opacity == .50), findsOneWidget);
    // Only the started course has a bar, green at 100 percent. Upcoming courses show only picture and title.
    final bar = tester.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator));
    expect(bar.valueColor!.value, const Color(0xff15803d));
    expect(find.byIcon(Icons.menu_book_outlined), findsNWidgets(courses.where((c) => c.hasContent).length - 1));
    expect(find.text('Not started'), findsNWidgets(courses.where((c) => c.hasContent).length - 1));
    for (final course in courses) {
      final card = find.byKey(ValueKey('course-${course.id}'));
      expect(find.ancestor(of: card, matching: find.byWidgetPredicate(
        (w) => w is Opacity && w.opacity < 1.0)), findsNothing);
    }
    final heights = {for (final course in courses) tester.getSize(find.byKey(ValueKey('course-${course.id}'))).height.round()};
    expect(heights, hasLength(1), reason: 'all cards have the same height');
    final covers = {for (final course in courses) tester.getSize(find.descendant(
      of: find.byKey(ValueKey('course-${course.id}')), matching: find.byType(Image))).height.round()};
    expect(covers, hasLength(1), reason: 'all pictures have the same height');
    // A future course opens its blank script.
    await tester.ensureVisible(find.textContaining('Object-Oriented Programming'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Object-Oriented Programming'));
    await tester.pumpAndSettle();
    expect(find.byType(ReadingScreen), findsNothing);
    expect(find.byType(BlankScriptScreen), findsOneWidget);
    expect(find.textContaining('Object-Oriented Programming'), findsOneWidget);
    expect(find.text('0.0%'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    // Looking into a course does not start it and stores no position.
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    tester.widget<CustomScrollView>(find.byType(CustomScrollView)).controller!.jumpTo(3000);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    final store = await ProgressStore.open();
    expect(store.position(functionalProgramming), isNull);
    expect(statusOf(functionalProgramming, store), CourseStatus.ready);
    // "Start reading" does; going back shows its own progress.
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    await startReading(tester);
    expect(find.byType(ReadingScreen), findsOneWidget);
    expect(find.text('Sets, lambdas and first functions'), findsOneWidget);
    final scroll = tester.widget<CustomScrollView>(find.byType(CustomScrollView)).controller!;
    scroll.jumpTo(3000);
    await tester.pumpAndSettle();
    final progress = tester.widget<ProgressCircle>(find.byType(ProgressCircle)).progress;
    expect(progress, greaterThan(0));
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(store.position(functionalProgramming), closeTo(progress, 0.000001));
    expect(store.position(mathematik1), isNull);
    expect(find.text('Continue'), findsOneWidget);
    expect(find.text('${(progress * 100).floor()}%'), findsOneWidget);
    // Afterwards the button follows the course that was opened last.
    await tester.ensureVisible(find.textContaining('Mathematics I').first);
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Mathematics I').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Open'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('a course that was read to the end stays read', (tester) async {
    SharedPreferences.setMockInitialValues({...mathsStarted, 'reader.progress.v2': 0.995});
    await openMaths(tester);
    final circle = find.byType(ProgressCircle);
    double value() => tester.widget<ProgressCircle>(circle).progress;
    ScrollController controller() => tester.widget<CustomScrollView>(find.byType(CustomScrollView)).controller!;
    for (var i = 0; i < 40 && value() < 1; i++) {
      controller().jumpTo(controller().position.maxScrollExtent);
      await tester.pumpAndSettle();
    }
    expect(value(), 1);
    // Scroll back, leave and restart the app: reading is still done.
    controller().jumpTo(controller().offset - 4000);
    await tester.pumpAndSettle();
    expect(value(), lessThan(1));
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('100%'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(const MathsReader());
    await tester.pumpAndSettle();
    expect(find.text('100%'), findsOneWidget);
    expect(find.text('Completed'), findsNothing);
    expect(tester.widgetList<LinearProgressIndicator>(find.byType(LinearProgressIndicator)).where((bar) => bar.value == 1), hasLength(1));
    final store = await ProgressStore.open();
    expect(store.read(mathematik1), isTrue);
    // The reading position itself is kept, not forced to the end.
    expect(store.position(mathematik1), lessThan(1));
  });
  testWidgets('a started course has a box for each section test, blue until all are passed', (tester) async {
    Future<Finder> card(int passed) async {
      SharedPreferences.setMockInitialValues({startedKeyFor(vwl): true, progressKeyFor(vwl): .42,
        for (final number in [1, 2, 3, 4, 5, 6, 7, 8, 10].take(passed)) bestKeyFor(vwl, number): 6});
      ProgressStore.useMemory();
      await tester.pumpWidget(MathsReader(key: UniqueKey()));
      await tester.pumpAndSettle();
      return find.byKey(const ValueKey('course-vwl'));
    }
    Finder check(Finder card) => find.descendant(of: card, matching: find.byIcon(Icons.check));
    Color? colour(Finder check) => (tester.widget<Container>(find.ancestor(of: check, matching: find.byType(Container)).first)
      .decoration! as BoxDecoration).color;
    Finder shown(Finder card, String text) => find.descendant(of: card, matching: find.byWidgetPredicate(
      (w) => w is Text && w.textSpan?.toPlainText(includeSemanticsLabels: false) == text));
    var vwlCard = await card(7);
    expect(find.descendant(of: vwlCard, matching: find.text('42%')), findsOneWidget);
    expect(check(vwlCard), findsNWidgets(7));
    expect(shown(vwlCard, '7/9'), findsOneWidget);
    expect(colour(check(vwlCard).first), const Color(0xff0369a1));
    // The open tests keep the numbers of their lectures; there is no lecture 9.
    for (final (text, count) in [('7', 0), ('8', 1), ('9', 0), ('10', 1)]) {
      expect(find.descendant(of: vwlCard, matching: find.text(text)), findsNWidgets(count), reason: text);
    }
    vwlCard = await card(9);
    expect(check(vwlCard), findsNWidgets(9));
    expect(shown(vwlCard, '9/9'), findsOneWidget);
    expect(colour(check(vwlCard).first), const Color(0xff15803d));
    expect(tester.takeException(), isNull);
  });
  testWidgets('cards keep one height on a small phone with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    SharedPreferences.setMockInitialValues({for (final script in scripts.values) startedKeyFor(script.course): true});
    await tester.pumpWidget(const MathsReader());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Active'), findsOneWidget);
    expect({for (final course in courses) tester.getSize(find.byKey(ValueKey('course-${course.id}')))}, hasLength(1));
    // No title breaks in the middle of a word.
    for (final course in courses) {
      final title = tester.renderObject<RenderParagraph>(find.descendant(
        of: find.byKey(ValueKey('course-${course.id}')), matching: find.text(course.title, findRichText: true)).first);
      expect(title.getMinIntrinsicWidth(double.infinity), lessThanOrEqualTo(title.constraints.maxWidth), reason: course.title);
    }
  });
  testWidgets('a course at 100 percent whose tests are passed is completed', (tester) async {
    SharedPreferences.setMockInitialValues({startedKeyFor(bwl): true, progressKeyFor(bwl): 1.0,
      for (var i = 1; i <= 9; i++) bestKeyFor(bwl, i): 6, bestKeyFor(bwl, null): 14});
    await tester.pumpWidget(const MathsReader());
    await tester.pumpAndSettle();
    // The name of the group, and the note on the card.
    expect(find.text('Completed'), findsNWidgets(2));
    expect(tester.getTopLeft(find.text('Available')).dy, lessThan(tester.getTopLeft(find.text('Completed').first).dy));
    expect(tester.getTopLeft(find.text('Completed').first).dy, lessThan(tester.getTopLeft(find.text('Upcoming')).dy));
    final card = find.byKey(const ValueKey('course-bwl'));
    expect(find.descendant(of: card, matching: find.byIcon(Icons.radio_button_unchecked)), findsNothing);
    expect(find.descendant(of: card, matching: find.byIcon(Icons.check_circle)), findsOneWidget);
    expect(find.descendant(of: card, matching: find.byType(LinearProgressIndicator)), findsNothing);
    expect(find.text('Reading'), findsNothing);
    expect(tester.getSize(card), tester.getSize(find.byKey(const ValueKey('course-vwl'))));
    expect(tester.getSize(card), tester.getSize(find.byKey(const ValueKey('course-robotics'))));
    expect(find.ancestor(of: card, matching: find.byWidgetPredicate(
      (w) => w is Opacity && w.opacity < 1.0)), findsNothing);
  });
  testWidgets('every Functional Programming lesson is drawn', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MathsReader());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    await startReading(tester);
    final circle = find.byType(ProgressCircle);
    double value() => tester.widget<ProgressCircle>(circle).progress;
    final controller = tester.widget<CustomScrollView>(find.byType(CustomScrollView)).controller!;
    // Tapping code marks it as unclear.
    final code = find.byKey(const ValueKey('1.2:es1'));
    await tester.scrollUntilVisible(code, 400, scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(code);
    await tester.pumpAndSettle();
    await tester.tap(code);
    await tester.pumpAndSettle();
    final prefs = await SharedPreferences.getInstance();
    expect((jsonDecode(prefs.getString('reader.unclear.v3.functional_programming')!) as Map)['1.2:es1']['ranges'], [[0, 1]]);
    for (var i = 0; i < 1000 && value() < 1; i++) {
      controller.jumpTo(math.min(controller.offset + 600, controller.position.maxScrollExtent));
      await tester.pump();
      await tester.pump();
      expect(tester.takeException(), isNull);
    }
    await tester.pumpAndSettle();
    expect(value(), 1);
    // Read, but the tests are still open.
    final store = await ProgressStore.open();
    expect(statusOf(functionalProgramming, store), CourseStatus.active);
    expect(store.read(functionalProgramming), isTrue);
    expect(store.read(mathematik1), isFalse);
    await tester.pumpWidget(const SizedBox.shrink());
  });
  testWidgets('every Databases lesson and its diagrams fit on a small phone with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 16000);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    var diagrams = 0;
    for (final lesson in scripts['databases']!.sheets.expand((sheet) => sheet.lessons)) {
      await tester.pumpWidget(MaterialApp(home: ReadingScreen(scripts['databases']!, key: UniqueKey(), review: lesson.number)));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: lesson.number);
      diagrams += find.byType(DiagramView).evaluate().length;
    }
    expect(diagrams, greaterThan(10));
    await tester.pumpWidget(const SizedBox.shrink());
  });
  testWidgets('drawings fit on a small phone with large text, and a tap opens them larger in the centre', (tester) async {
    tester.view.physicalSize = const Size(320, 6000);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    for (final (course, number) in [('mathematik_1', '3.4'), ('formal_logic', '6.1'), ('functional_programming', '2.4'), ('bwl', '3.27'), ('vwl', '3.11')]) {
      await tester.pumpWidget(MaterialApp(home: ReadingScreen(scripts[course]!, key: UniqueKey(), review: number)));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: course);
      expect(find.byType(FigureView), findsWidgets, reason: course);
      expect(tester.getSize(find.byType(FigureView).first).width, lessThanOrEqualTo(320), reason: course);
    }
    tester.view.physicalSize = const Size(320, 640);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byType(FigureView), 200, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FigureView).first);
    await tester.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsOneWidget);
    expect((tester.getCenter(find.byType(InteractiveViewer)).dy - 320).abs(), lessThan(60));
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
  testWidgets('highlighting a word next to formulas marks exactly that word', (tester) async {
    useHighScreen(tester);
    await openMaths(tester);
    Future<void> mark(String id, String word) async {
      final theory = find.byKey(ValueKey(id));
      await tester.scrollUntilVisible(theory, 1000, scrollable: find.byType(Scrollable).first);
      await tester.ensureVisible(theory);
      await tester.pumpAndSettle();
      final renderer = tester.renderObject<RenderParagraph>(find.descendant(of: theory, matching: find.byType(RichText)).first);
      final at = renderer.text.toPlainText().indexOf(word);
      expect(at, greaterThanOrEqualTo(0));
      final box = renderer.getBoxesForSelection(TextSelection(baseOffset: at, extentOffset: at + word.length)).first;
      await tester.longPressAt(renderer.localToGlobal(box.toRect().center));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Not clear'));
      await tester.pumpAndSettle();
      final stored = (await SharedPreferences.getInstance()).getString('reader.unclear.v3')!;
      final range = (jsonDecode(stored)[id]['ranges'] as List).single as List;
      expect(renderer.text.toPlainText(includePlaceholders: false).substring(range[0] as int, range[1] as int), word);
    }
    await mark('1.1:g0', 'sentence');
    await mark('1.1:g2', 'reverses');
    await openMenu(tester, '1');
    await mark('2.1:g0', 'collection');
    await mark('2.1:ms0', 'exactly');
  });
  testWidgets('titles and text are marked as not clear, shown whenever the course opens, and undone', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await openMaths(tester);
    // Nothing is marked, so nothing opens.
    expect(find.byKey(const ValueKey('unclear-title')), findsNothing);
    final store = await ProgressStore.open();
    final title = find.byKey(const ValueKey('switch-1.1:title'));
    await tester.tap(title);
    await tester.pumpAndSettle();
    expect(find.descendant(of: title, matching: find.text('? Not clear')), findsOneWidget);
    expect(store.unclear(mathematik1)['1.1:title']!.text, scripts['mathematik_1']!.sheets.first.lessons.first.title);
    // The same switch undoes it.
    await tester.tap(title);
    await tester.pumpAndSettle();
    expect(store.unclear(mathematik1)['1.1:title']!.ranges, isEmpty);
    await tester.tap(title);
    final text = find.byKey(const ValueKey('1.1:g0'));
    await tester.scrollUntilVisible(text, 100, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    Future<void> hold() async {
      final renderer = tester.renderObject<RenderParagraph>(find.descendant(of: text, matching: find.byType(RichText)).first);
      final at = renderer.text.toPlainText().indexOf('sentence');
      final box = renderer.getBoxesForSelection(TextSelection(baseOffset: at, extentOffset: at + 8)).first;
      await tester.longPressAt(renderer.localToGlobal(box.toRect().center));
      await tester.pumpAndSettle();
    }
    await hold();
    await tester.tap(find.text('Not clear'));
    await tester.pumpAndSettle();
    expect(store.unclear(mathematik1)['1.1:g0']!.text, 'sentence');
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(store.unclear(mathematik1)['1.1:g0']!.ranges, isEmpty);
    await hold();
    await tester.tap(find.text('Not clear'));
    await tester.pumpAndSettle();
    // Every time the course opens, the list shows both.
    await tester.pumpWidget(const SizedBox.shrink());
    await openMaths(tester);
    expect(find.text('Not clear yet: 2'), findsOneWidget);
    expect(find.text('“sentence”'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('unclear-switch-1.1:title')));
    await tester.pumpAndSettle();
    expect(find.text('Not clear yet: 1'), findsOneWidget);
    // A line leads to its place.
    await tester.tap(find.byKey(const ValueKey('unclear-1.1:g0')));
    await tester.pumpAndSettle();
    expect(text.hitTestable(), findsOneWidget);
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();
    await openMenu(tester, 'unclear');
    expect(find.text('Not clear yet: 1'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('a mark follows its words when a new version moves them', (tester) async {
    final lesson = scripts['mathematik_1']!.sheets.first.lessons.first;
    final word = lesson.theory.whereType<TextBlock>().firstWhere((block) => block.text.contains('sentence'));
    final marks = {'1.1:zz9': (ranges: [[0, 8]], text: 'sentence', updated: 5), '1.1:zz8': (ranges: [[0, 4]], text: 'qqqq', updated: 5)};
    final moved = movedMarks(scripts['mathematik_1']!, marks).single;
    expect((moved.from, moved.to), ('1.1:zz9', word.id));
    // Words that are gone still lead to their lesson.
    expect(unclearEntries(scripts['mathematik_1']!, marks).map((entry) => entry.number), everyElement('1.1'));
  });
  testWidgets('the titles have the right sizes, and a blue word without theory opens its definition', (tester) async {
    useHighScreen(tester);
    await openMaths(tester);
    final lesson = scripts['mathematik_1']!.sheets.first.lessons.first;
    for (final (size, title) in [(23.0, lesson.title), (20.0, 'General theory')]) {
      expect(tester.widget<Text>(find.text(title).first).style!.fontSize, size);
    }
    // Every blue word on the screen leads to the theory or has a definition.
    final script = scripts['mathematik_1']!;
    TapGestureRecognizer? link;
    for (final sheet in ['0', '1', '2', '4']) {
      if (sheet != '0') await openMenu(tester, sheet);
      for (final rich in tester.widgetList<RichText>(find.byType(RichText))) {
        rich.text.visitChildren((span) {
          if (span is TextSpan && span.recognizer is TapGestureRecognizer) {
            final term = script.glossary.keys.where((term) => term.toLowerCase() == span.text!.toLowerCase()).firstOrNull;
            if (term != null && script.partFor(term) == null) link ??= span.recognizer! as TapGestureRecognizer;
          }
          return link == null;
        });
      }
      if (link != null) break;
    }
    expect(link, isNotNull);
    link!.onTap!();
    await tester.pumpAndSettle();
    expect(find.text('All definitions'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });
  testWidgets('the search button finds words, German names and methods in the theory', (tester) async {
    await openMaths(tester);
    await tester.tap(find.byKey(const ValueKey('search-theory')));
    await tester.pumpAndSettle();
    final dialog = find.byType(AlertDialog);
    Future<void> search(String word) async {
      await tester.enterText(find.descendant(of: dialog, matching: find.byType(TextField)), word);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
    await search('Reflexivität');
    expect(find.descendant(of: dialog, matching: find.textContaining('eflexiv', findRichText: true)), findsWidgets);
    await search('Restverfahren');
    expect(find.descendant(of: dialog, matching: find.textContaining('6.6.', findRichText: true)), findsWidgets);
    await search('qqqq');
    expect(find.text('No matching term'), findsOneWidget);
  });
  testWidgets('a course opened before the Start reading button existed is not active but keeps its place', (tester) async {
    final key = progressKeyFor(functionalProgramming);
    SharedPreferences.setMockInitialValues({...mathsStarted, key: .095, 'reader.lastCourse': functionalProgramming.id});
    final store = await ProgressStore.open();
    expect(statusOf(functionalProgramming, store), CourseStatus.ready);
    await tester.pumpWidget(const MathsReader());
    await tester.pumpAndSettle();
    expect(find.text('9%'), findsNothing);
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    expect(find.text('9.5%'), findsNothing);
    await startReading(tester);
    expect(find.text('9.5%'), findsOneWidget);
    expect(statusOf(functionalProgramming, store), CourseStatus.active);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('9%'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
  });
  testWidgets('holding the progress circle changes its look, and the look is kept', (tester) async {
    addTearDown(tester.view.reset);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    await openMaths(tester);
    final circle = find.byType(ProgressCircle);
    expect(progressLook.value, ProgressLook.blocks);
    for (final look in ProgressLook.values) {
      await tester.longPress(circle);
      await tester.pumpAndSettle();
      // The popup opens, not the menu.
      expect(find.text('Progress look'), findsOneWidget);
      expect(find.byKey(const ValueKey('menu-0')), findsNothing);
      final option = find.byKey(ValueKey('look-${look.name}'));
      await tester.ensureVisible(option);
      await tester.pumpAndSettle();
      await tester.tap(option);
      await tester.pumpAndSettle();
      expect(find.text('Progress look'), findsNothing);
      expect(progressLook.value, look);
      expect(find.descendant(of: circle, matching: find.textContaining(RegExp(r'^\d+\.\d%$'))), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
    // After a restart it is read from the phone.
    await tester.pumpWidget(const SizedBox.shrink());
    progressLook.value = ProgressLook.water;
    await openMaths(tester);
    expect(progressLook.value, ProgressLook.values.last);
  });
  testWidgets('every look can be drawn at any progress', (tester) async {
    for (final brightness in Brightness.values) {
      for (final progress in [0.0, .001, .0999, .1, .3, .5506, .95, .9999, 1.0]) {
        await tester.pumpWidget(MaterialApp(theme: ThemeData(brightness: brightness), home: Wrap(children: [
          for (final look in ProgressLook.values) ProgressCircle(progress, look: look),
        ])));
        expect(tester.takeException(), isNull);
      }
    }
  });
  testWidgets('a lesson shows titles, then the task in English and German, then the practice', (tester) async {
    useHighScreen(tester);
    tester.view.physicalSize = const Size(800, 16000);
    await tester.pumpWidget(const MathsReader());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    final parts = [
      find.text('General theory'), find.byKey(const ValueKey('1.1:gh1')), find.byKey(const ValueKey('1.1:g0')),
      find.byKey(const ValueKey('1.1:gh2')), find.text('Original worksheet · Aufgabe 1'), find.text('English'),
      find.byKey(const ValueKey('1.1:oe0')), find.text('German'), find.byKey(const ValueKey('1.1:o0')),
      find.text('Practice'), find.byKey(const ValueKey('1.1:wpb0')),
    ];
    for (final text in ['Targeted theory', 'Approach']) { expect(find.text(text), findsNothing); }
    for (final title in tester.widgetList<Text>(find.byType(Text))) { expect(title.style?.decoration, isNot(TextDecoration.underline)); }
    final tops = [for (final part in parts) tester.getTopLeft(part.first).dy];
    expect(tops, [...tops]..sort());
    expect(find.descendant(of: parts[1], matching: find.textContaining('1.1.1  Set', findRichText: true)), findsWidgets);
    expect(find.textContaining('counterexample', findRichText: true).evaluate().where((e) => e.widget is Text && (e.widget as Text).data != null), isEmpty);
    expect(tester.takeException(), isNull);
  });
  testWidgets('scrolling an unstarted course to its end does not complete it', (tester) async {
    await tester.pumpWidget(const MathsReader());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    double value() => tester.widget<ProgressCircle>(find.byType(ProgressCircle)).progress;
    final controller = tester.widget<CustomScrollView>(find.byType(CustomScrollView)).controller!;
    for (var i = 0; i < 40; i++) {
      controller.jumpTo(controller.position.maxScrollExtent);
      await tester.pumpAndSettle();
      if (find.text('Reading complete').evaluate().isNotEmpty && controller.offset == controller.position.maxScrollExtent) break;
    }
    expect(find.text('Reading complete'), findsOneWidget);
    // The text ends before the last sheet test.
    final ends = [for (final text in ['Reading complete', 'Sheet 5 test', 'Final test']) tester.getTopLeft(find.text(text)).dy];
    expect(ends, [...ends]..sort());
    expect(value(), 0);
    final store = await ProgressStore.open();
    expect(store.position(functionalProgramming), isNull);
    expect(store.read(functionalProgramming), isFalse);
    expect(statusOf(functionalProgramming, store), CourseStatus.ready);
    // Starting there begins at the first page.
    await startReading(tester);
    expect(value(), 0);
    expect(statusOf(functionalProgramming, store), CourseStatus.active);
    await tester.pumpWidget(const SizedBox.shrink());
  });
  testWidgets('only Start reading makes a course active, even one that was read before', (tester) async {
    SharedPreferences.setMockInitialValues({readerProgressKey: 1.0, progressKeyFor(vwl): .4});
    final store = await ProgressStore.open();
    await tester.pumpWidget(const MathsReader());
    await tester.pumpAndSettle();
    expect(find.text('Active'), findsNothing);
    expect(find.text('Not started'), findsNWidgets(courses.where((c) => c.hasContent).length));
    expect(find.byIcon(Icons.check_circle), findsNothing);
    await tester.tap(find.byKey(const ValueKey('course-mathematik_1')));
    await tester.pumpAndSettle();
    await startReading(tester);
    // It counts as read, so it does not begin again.
    expect(store.position(mathematik1), 1);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Active'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);
    expect(statusOf(vwl, store), CourseStatus.ready);
  });
  testWidgets('the menu leads to every test without moving the reading position', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MathsReader());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    await startReading(tester);
    final store = await ProgressStore.open();
    await tester.tap(find.byType(ProgressCircle));
    await tester.pumpAndSettle();
    final entries = tester.widgetList<PopupMenuItem<dynamic>>(find.byWidgetPredicate((w) => w is PopupMenuItem)).map((w) => (w.child! as Text).data!).toList();
    expect(entries, hasLength(11));
    expect(entries.take(3), ['Blatt 1 · Sets, lambdas and first functions', 'Test 1', 'Blatt 2 · Recursion and folds']);
    expect(entries.last, 'Final test');
    final menu = tester.getRect(find.ancestor(of: find.byKey(const ValueKey('menu-0')), matching: find.byType(SingleChildScrollView)).first);
    expect(menu.top, greaterThanOrEqualTo(tester.getBottomLeft(find.byType(ProgressCircle)).dy));
    expect(menu.center.dx, closeTo(180, 1));
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    for (final (entry, title) in [('test-2', 'Sheet 3 test'), ('final', 'Final test'), ('test-0', 'Sheet 1 test')]) {
      await openMenu(tester, entry);
      final panel = find.ancestor(of: find.text(title), matching: find.byType(TestPanel));
      expect(panel, findsOneWidget, reason: title);
      final top = tester.getTopLeft(panel).dy;
      // The script ends below the final test, so that one cannot move up as far.
      expect(top, inInclusiveRange(64, entry == 'final' ? 360 : 220), reason: title);
      expect(find.text('Minimum to pass'), findsWidgets, reason: title);
      expect(tester.widget<ProgressCircle>(find.byType(ProgressCircle)).progress, 0, reason: title);
    }
    expect(store.position(functionalProgramming), 0);
    expect(store.read(functionalProgramming), isFalse);
    // A sheet does move it.
    await openMenu(tester, '1');
    expect(store.position(functionalProgramming), greaterThan(0));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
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
      await startReading(tester);
      expect(find.text(heading), findsOneWidget);
      // A lecture begins with its topics, and each one leads to its first page.
      final first = scripts[course.id]!.sheets.first.lessons.first;
      await tester.tap(find.byKey(const ValueKey('topic-1.1')));
      await tester.pumpAndSettle();
      expect(find.text(first.page!).hitTestable(), findsOneWidget);
      await tester.tap(find.byType(BackButton).last);
      await tester.pumpAndSettle();
      expect(find.text('General theory'), findsNothing);
      expect(find.text('Practice'), findsNothing);
      expect(find.textContaining('Original worksheet'), findsNothing);
      expect(tester.widget<ProgressCircle>(find.byType(ProgressCircle)).progress, 0);
      await openMenu(tester, '8');
      expect(find.text(course.id == 'bwl' ? 'EINHEIT 9' : 'TERMIN 10'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      final store = await ProgressStore.open();
      expect(store.position(course), greaterThan(0));
      expect(store.position(mathematik1), isNull);
    }
    final store = await ProgressStore.open();
    expect(store.position(bwl), greaterThan(0));
    expect(store.position(vwl), greaterThan(0));
    expect(tester.takeException(), isNull);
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
    expect(tester.widget<ReadingScreen>(find.byType(ReadingScreen)).script.course.id, formalLogic.id);
    await startReading(tester);
    expect(find.text('ÜBUNGSBLATT 1'), findsOneWidget);
    expect(find.text('Formula structure and truth values'), findsOneWidget);
    await openMenu(tester, '10');
    expect(find.text('ÜBUNGSBLATT 11'), findsOneWidget);
    expect(find.text('Modal rank and tableau calculus'), findsOneWidget);
    final position = tester.widget<ProgressCircle>(find.byType(ProgressCircle)).progress;
    expect(position, greaterThan(.8));
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    final store = await ProgressStore.open();
    expect(store.position(mathematik1), .25);
    expect(store.position(formalLogic), closeTo(position, .000001));
    expect((await SharedPreferences.getInstance()).getString('reader.lastCourse'), formalLogic.id);
    expect(tester.takeException(), isNull);
  });
  testWidgets('only clickable definitions are blue and ordinary text is never red', (tester) async {
    useHighScreen(tester);
    tester.binding.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.binding.platformDispatcher.clearPlatformBrightnessTestValue);
    await openMaths(tester);
    Map<Color, String> colours(String id) {
      final text = tester.renderObject<RenderParagraph>(
        find.descendant(of: find.byKey(ValueKey(id)), matching: find.byType(RichText)).first).text;
      final found = <Color, String>{};
      text.visitChildren((span) {
        if (span is TextSpan && span.text != null) found.update(span.style!.color!, (t) => t + span.text!, ifAbsent: () => span.text!);
        return true;
      });
      return found;
    }
    final plain = colours('1.1:g0');
    expect(plain.keys, unorderedEquals([const Color(0xffeeeeee), definitionColor(true)]));
    expect(plain[definitionColor(true)], contains('truth value'));
    // Definitions remain tappable, blue, and unadorned.
    final links = <String, Color?>{};
    tester.renderObject<RenderParagraph>(
      find.descendant(of: find.byKey(const ValueKey('1.1:g0')), matching: find.byType(RichText)).first).text.visitChildren((span) {
        if (span is TextSpan && span.recognizer != null) {
          expect(span.style!.color, definitionColor(true));
          expect(span.style!.decoration, anyOf(isNull, TextDecoration.none));
          expect(span.style!.fontStyle, anyOf(isNull, FontStyle.normal));
          links[span.text!] = span.style!.color;
        }
        return true;
      });
    expect(links['truth value'], const Color(0xff38bdf8));
    final general = tester.widget<Text>(find.text('General theory').first);
    expect(general.style!.color, const Color(0xffeeeeee));
    expect(general.style!.decoration, isNull);
    final sheet = tester.widget<Text>(find.text(scripts[mathematik1.id]!.sheets.first.title).first);
    expect(sheet.style!.decoration, isNull);
    final id = scripts[mathematik1.id]!.sheets.first.lessons.first.general
      .firstWhere((block) => block is TextBlock && block.text.contains('A statement (Aussage)')).id;
    final sentence = colours(id);
    expect(sentence.keys, everyElement(isIn([const Color(0xffeeeeee), definitionColor(true)])));
    expect(sentence[const Color(0xffeeeeee)], contains(' is a sentence '));
    await tester.pumpWidget(const SizedBox.shrink());
  });
}

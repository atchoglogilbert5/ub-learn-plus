import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ub_content/ub_content.dart';
import 'package:ub_learn_plus/auto_scroll.dart';
import 'package:ub_learn_plus/github_progress.dart';
import 'package:ub_learn_plus/diagram_view.dart';
import 'package:ub_learn_plus/figure_view.dart';
import 'package:ub_learn_plus/look.dart';
import 'package:ub_learn_plus/main.dart';
import 'package:ub_learn_plus/bottom_nav.dart';
import 'package:ub_learn_plus/progress.dart';
import 'package:ub_learn_plus/progress_circle.dart';
import 'package:ub_learn_plus/progress_store.dart';
import 'package:ub_learn_plus/code_screen.dart';
import 'package:ub_learn_plus/highlight.dart';
import 'package:ub_learn_plus/contents.dart';
import 'package:ub_learn_plus/reader.dart';
import 'package:ub_learn_plus/search.dart';
import 'package:ub_learn_plus/status.dart';
import 'package:ub_learn_plus/tests.dart';
import 'package:ub_learn_plus/unclear.dart';
import 'package:ub_ui/ub_ui.dart';

/// The list of a page. The main pages lie in a list that goes sideways.
final vertical = find.byWidgetPredicate((widget) => widget is Scrollable && widget.axis == Axis.vertical).first;
Future<void> openMaths(WidgetTester tester, [String id = 'mathematik_1']) async {
  await tester.pumpWidget(const MathsReader());
  await tester.pumpAndSettle();
  await openCard(tester, id);
}
Future<void> openCard(WidgetTester tester, String id) async {
  // After the first book the app begins in the last one.
  await tester.tap(find.byKey(const ValueKey('nav-courses')));
  await tester.pumpAndSettle();
  final card = find.byKey(ValueKey('course-$id'));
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

// The search stands behind a button.
Future<void> tapMore(WidgetTester tester, String key) async {
  expect(find.byKey(ValueKey(key)), findsNothing);
  await tester.tap(find.byKey(const ValueKey('more')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(ValueKey(key)));
}
// A tap on the progress circle opens the contents, and they lead to a sheet or a test.
Future<void> openMenu(WidgetTester tester, String entry) async {
  await tester.tap(find.byKey(const ValueKey('contents')));
  await tester.pumpAndSettle();
  final target = find.byKey(ValueKey('menu-$entry'));
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

// Waits until the place in the text is stored.
Future<void> settle(WidgetTester tester) async {
  await tester.pumpAndSettle();
  await tester.pump(const Duration(milliseconds: 400));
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
    SharedPreferences.setMockInitialValues({...mathsStarted, 'reader.autoRed': true});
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
    expect(tester.widget<Scaffold>(find.byType(Scaffold).last).backgroundColor, Colors.black);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(find.text('0.0%'), findsOneWidget);
    expect(find.text('UB LEARN PLUS'), findsNothing);
    expect(tester.widget<ProgressCircle>(find.byType(ProgressCircle)).progress, 0);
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
    await tapMore(tester, 'search-theory');
    await tester.pumpAndSettle();
    expect(find.byType(SearchPage), findsOneWidget);
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();
    final viewportWidth = tester.view.physicalSize.width / tester.view.devicePixelRatio;
    expect(tester.getSize(bar), const Size(64, 64));
    expect(tester.getCenter(bar).dx, closeTo(viewportWidth / 2, 1));
    // The tests stand between the circle and the button.
    final tests = tester.getRect(find.byType(TestStatus));
    expect((tests.left > tester.getTopRight(bar).dx, tests.right <= tester.getTopLeft(find.byKey(const ValueKey('more'))).dx), (true, true));
    expect(tester.getTopLeft(bar).dy, lessThan(20));
    // The number in the circle counts the marks. What is scrolled past becomes not clear, and that counts too.
    double number() => tester.widget<ProgressCircle>(bar).progress;
    final store = await ProgressStore.open();
    double value() => store.position(mathematik1) ?? 0;
    ScrollController controller() => tester.widget<CustomScrollView>(find.byType(CustomScrollView)).controller!;
    controller().jumpTo(controller().position.maxScrollExtent / 2);
    await settle(tester);
    final middle = value();
    expect(middle, inInclusiveRange(0.2, 0.8));
    expect(tester.getTopLeft(bar), originalPosition);
    final marked = number();
    expect(marked, inInclusiveRange(.2, .8));
    // Reopening returns to exactly the same place.
    await tester.pumpWidget(const SizedBox.shrink());
    await openMaths(tester);
    expect(value(), closeTo(middle, 0.0001));
    // Scrolling back from a restored position lowers the progress.
    controller().jumpTo(controller().offset - 3000);
    await settle(tester);
    expect(value(), lessThan(middle));
    expect(number(), marked, reason: 'going up marks nothing');
    // The sheet menu lands exactly on the heading, forwards and backwards.
    for (final sheet in [10, 3]) {
      await openMenu(tester, '${sheet - 1}');
      expect(tester.getTopLeft(find.text('ÜBUNGSBLATT $sheet')).dy,
        inInclusiveRange(tester.getBottomLeft(bar).dy, tester.getBottomLeft(bar).dy + 46));
    }
    // The real end reads 100 percent, and stays there after reopening.
    for (var i = 0; i < 40 && value() < 1; i++) {
      controller().jumpTo(controller().position.maxScrollExtent);
      await settle(tester);
    }
    expect(value(), 1);
    expect(find.text('0 of ${conceptsOf(scripts['mathematik_1']!).length} clear'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await openMaths(tester);
    expect(value(), 1);
    // The beginning reads zero again.
    for (var i = 0; i < 80 && value() > 1e-9; i++) {
      controller().jumpTo(controller().position.minScrollExtent);
      await settle(tester);
    }
    expect(value(), closeTo(0, 1e-9));
    expect(number(), greaterThan(marked));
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
    expect(find.text('Completed'), findsNothing);
    expect(find.text('0%'), findsOneWidget);
    // Only the started course lists its parts; only the open final test is muted.
    for (final part in ['Concepts', 'Section tests', 'Final test']) {
      expect(find.text(part), findsOneWidget);
    }
    expect(find.byWidgetPredicate((w) => w is Opacity && w.opacity == .50), findsOneWidget);
    // Only the started course has a bar. Upcoming courses show only picture and title.
    final bar = tester.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator));
    expect((bar.value, bar.valueColor!.value), (0, const Color(0xff0369a1)));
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
    // A tap on an upcoming course does nothing.
    await tester.ensureVisible(find.textContaining('Object-Oriented Programming'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Object-Oriented Programming'));
    await tester.pumpAndSettle();
    expect(find.byType(ReadingScreen), findsNothing);
    expect(find.byType(BackButton), findsNothing);
    expect(find.text('Hey Kossivi,', skipOffstage: false), findsOneWidget);
    // Looking into a course does not start it and stores no position.
    await openCard(tester, 'functional_programming');
    await tester.pumpAndSettle();
    tester.widget<CustomScrollView>(find.byType(CustomScrollView)).controller!.jumpTo(3000);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('nav-courses')));
    await tester.pumpAndSettle();
    final store = await ProgressStore.open();
    expect(store.position(functionalProgramming), isNull);
    expect(statusOf(functionalProgramming, store), CourseStatus.ready);
    // "Start reading" does; going back shows its own progress.
    await openCard(tester, 'functional_programming');
    await tester.pumpAndSettle();
    await startReading(tester);
    expect(find.byType(ReadingScreen), findsOneWidget);
    // It is still open where it was left.
    final scroll = tester.widget<CustomScrollView>(find.byType(CustomScrollView)).controller!;
    expect(scroll.offset, 3000);
    scroll.jumpTo(3100);
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('nav-courses')));
    await tester.pumpAndSettle();
    expect(store.position(functionalProgramming), greaterThan(0));
    expect(store.position(mathematik1), isNull);
    Future<void> read(String course) async {
      await tester.tap(find.byKey(const ValueKey('nav-read')));
      await tester.pumpAndSettle();
      expect(tester.widget<ReadingScreen>(find.byType(ReadingScreen)).script.course.id, course);
      // The book is a main page like the courses, with the same bar and without an arrow.
      expect(tester.widget<BottomNav>(find.byType(BottomNav)).page, NavPage.read);
      expect(find.byType(BackButton), findsNothing);
      await tester.tap(find.byKey(const ValueKey('nav-courses')));
      await tester.pumpAndSettle();
    }
    await read('functional_programming');
    // Afterwards Read follows the course that was opened last.
    await tester.ensureVisible(find.textContaining('Mathematics I').first);
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Mathematics I').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('nav-courses')));
    await tester.pumpAndSettle();
    await read('mathematik_1');
    expect(tester.takeException(), isNull);
  });
  testWidgets('a course that was read to the end stays read', (tester) async {
    SharedPreferences.setMockInitialValues({startedKeyFor(bwl): true, progressKeyFor(bwl): 0.995});
    await openMaths(tester, 'bwl');
    double value() => tester.widget<ProgressCircle>(find.byType(ProgressCircle)).progress;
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
    await tester.tap(find.byKey(const ValueKey('nav-courses')));
    await tester.pumpAndSettle();
    expect(find.text('100%'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(const MathsReader());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('nav-courses')));
    await tester.pumpAndSettle();
    expect(find.text('100%'), findsOneWidget);
    expect(find.text('Completed'), findsNothing);
    expect(tester.widgetList<LinearProgressIndicator>(find.byType(LinearProgressIndicator)).where((bar) => bar.value == 1), hasLength(1));
    final store = await ProgressStore.open();
    expect(store.read(bwl), isTrue);
    // The reading position itself is kept, not forced to the end.
    expect(store.position(bwl), lessThan(1));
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
    await openCard(tester, 'functional_programming');
    await tester.pumpAndSettle();
    await startReading(tester);
    final end = find.text('0 of ${conceptsOf(scripts['functional_programming']!).length} clear');
    final controller = tester.widget<CustomScrollView>(find.byType(CustomScrollView)).controller!;
    // Tapping code marks it as unclear.
    final code = find.byKey(const ValueKey('1.2:es1'));
    await tester.scrollUntilVisible(code, 400, scrollable: vertical);
    await tester.ensureVisible(code);
    await tester.pumpAndSettle();
    await tester.tap(code);
    await tester.pumpAndSettle();
    final prefs = await SharedPreferences.getInstance();
    expect((jsonDecode(prefs.getString('reader.unclear.v3.functional_programming')!) as Map)['1.2:es1']['ranges'], [[0, 1]]);
    for (var i = 0; i < 1000 && (end.evaluate().isEmpty || controller.offset < controller.position.maxScrollExtent); i++) {
      controller.jumpTo(math.min(controller.offset + 600, controller.position.maxScrollExtent));
      await tester.pump();
      await tester.pump();
      expect(tester.takeException(), isNull);
    }
    await settle(tester);
    final store = await ProgressStore.open();
    expect(statusOf(functionalProgramming, store), CourseStatus.active);
    // The end of the text completes nothing. Only the checks do.
    expect((store.position(functionalProgramming), store.read(functionalProgramming)), (1, false));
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
    // The diagrams of the original sheets stand only in the tests.
    expect(diagrams, greaterThan(8));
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
    await tester.scrollUntilVisible(find.byType(FigureView), 200, scrollable: vertical);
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
      await tester.scrollUntilVisible(theory, 1000, scrollable: vertical);
      await tester.ensureVisible(theory);
      await tester.pumpAndSettle();
      final renderer = tester.renderObject<RenderParagraph>(find.descendant(of: theory, matching: find.byType(RichText)).first);
      final at = renderer.text.toPlainText().indexOf(word);
      expect(at, greaterThanOrEqualTo(0));
      final box = renderer.getBoxesForSelection(TextSelection(baseOffset: at, extentOffset: at + word.length)).first;
      await tester.longPressAt(renderer.localToGlobal(box.toRect().center));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(find.text('Done'), findsNothing);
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
  testWidgets('titles and text are marked as not clear, listed in the menu, and undone', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await openMaths(tester);
    // Nothing is marked, so nothing opens.
    expect(find.byKey(const ValueKey('unclear-title')), findsNothing);
    final store = await ProgressStore.open();
    // The first concept. The title of the lesson above it has no mark.
    final lesson = scripts['mathematik_1']!.sheets.first.lessons.first, concept = lesson.general.whereType<HeadingBlock>().firstWhere(lesson.concepts.contains);
    final title = find.byKey(ValueKey('dot-${concept.id}'));
    expect(find.byKey(const ValueKey('dot-1.1:title')), findsNothing);
    Color titleColor() => tester.widget<MathText>(find.descendant(of: find.byKey(ValueKey(concept.id)), matching: find.byType(MathText)).first).style.color!;
    final look = Look(tester.element(title)), open = titleColor();
    (Color, Clarity) shown() => (titleColor(), clarityOf(marksOf(store.unclear(mathematik1))[concept.id]));
    // Every tap changes the mark: not clear, clear, and nothing again.
    for (final state in [(look.danger, Clarity.unclear), (look.done, Clarity.clear), (open, Clarity.open), (look.danger, Clarity.unclear)]) {
      await tester.tap(title);
      await tester.pumpAndSettle();
      expect(shown(), state);
    }
    expect(store.unclear(mathematik1)[concept.id]!.text, concept.title);
    // Holding the dot shows the three to choose from. A tap beside them changes nothing.
    for (final (name, state) in [('Clear', (look.done, Clarity.clear)), ('Not marked', (open, Clarity.open)), (null, (open, Clarity.open)), ('Not clear', (look.danger, Clarity.unclear))]) {
      await tester.longPress(title);
      await tester.pumpAndSettle();
      expect([for (final one in ['Not marked', 'Not clear', 'Clear']) find.text(one).hitTestable().evaluate().length], [1, 1, 1]);
      name == null ? await tester.tapAt(const Offset(5, 795)) : await tester.tap(find.text(name));
      await tester.pumpAndSettle();
      expect(shown(), state);
    }
    final text = find.byKey(const ValueKey('1.1:g0'));
    await tester.scrollUntilVisible(text, 100, scrollable: vertical);
    await tester.pumpAndSettle();
    Future<void> hold() async {
      final renderer = tester.renderObject<RenderParagraph>(find.descendant(of: text, matching: find.byType(RichText)).first);
      final at = renderer.text.toPlainText().indexOf('sentence');
      final box = renderer.getBoxesForSelection(TextSelection(baseOffset: at, extentOffset: at + 8)).first;
      await tester.longPressAt(renderer.localToGlobal(box.toRect().center));
      await tester.pumpAndSettle();
    }
    // Holding a word is enough. "Delete" undoes it.
    await hold();
    expect(store.unclear(mathematik1)['1.1:g0']!.text, 'sentence');
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(store.unclear(mathematik1)['1.1:g0']!.ranges, isEmpty);
    expect(find.text('Done'), findsNothing);
    await hold();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    // No window opens with the course. The marks stand in the text, and the menu has the list.
    await tester.pumpWidget(const SizedBox.shrink());
    await openMaths(tester);
    expect(find.byKey(const ValueKey('unclear-title')), findsNothing);
    expect(find.textContaining('Not clear yet'), findsNothing);
    await openMenu(tester, 'unclear');
    expect(find.text('Not clear yet: 2'), findsOneWidget);
    expect(find.text('“sentence”'), findsOneWidget);
    // In the list the dot does the same.
    final row = find.byKey(ValueKey('unclear-dot-${concept.id}'));
    for (final (open, clear) in [(1, 1), (1, 0), (2, 0), (1, 1)]) {
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(find.text('Not clear yet: $open'), findsOneWidget);
      expect(find.text('Clear now: $clear'), clear == 0 ? findsNothing : findsOneWidget);
    }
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
  testWidgets('the marked titles make the 100 percent of an exercise course', (tester) async {
    final script = scripts['mathematik_1']!, all = conceptsOf(script), store = await ProgressStore.open();
    // Every dot of the text counts, and a lecture has none that counts.
    expect(all, hasLength(all.toSet().length));
    expect(all.length, greaterThan(500));
    expect([for (final one in scripts.values) if (conceptsOf(one).isEmpty) one.course.id], ['bwl', 'vwl']);
    for (var i = 1; i <= 10; i++) { await store.saveBest(mathematik1, i, 8); }
    await store.saveBest(mathematik1, null, 20);
    await openMaths(tester);
    double value() => courseShare(store, script);
    final dot = find.byKey(ValueKey('dot-${all.first}'));
    expect(value(), 0);
    for (final color in ['red', 'green']) {
      await tester.tap(dot);
      await tester.pumpAndSettle();
      expect(value(), 1 / all.length, reason: color);
    }
    // Every second one is not clear. It counts like the others.
    for (final (i, id) in all.indexed.skip(2)) { await store.saveUnclear(mathematik1, i.isEven ? id : clearId(id), const [[0, 1]], ''); }
    await tester.pumpAndSettle();
    expect(value(), (all.length - 1) / all.length);
    expect(statusOf(mathematik1, store), CourseStatus.active);
    // The last one completes the course, and undoing it opens the course again.
    await store.saveUnclear(mathematik1, clearId(all[1]), const [[0, 1]], '');
    await tester.pumpAndSettle();
    expect(value(), 1);
    expect(statusOf(mathematik1, store), CourseStatus.completed);
    await tester.tap(dot);
    await tester.pumpAndSettle();
    expect(statusOf(mathematik1, store), CourseStatus.active);
    await tester.tap(find.byKey(const ValueKey('nav-courses')));
    await tester.pumpAndSettle();
    final card = find.byKey(const ValueKey('course-mathematik_1'));
    expect([for (final text in ['Concepts', '99%']) find.descendant(of: card, matching: find.text(text)).evaluate().length], [1, 1]);
    expect(tester.takeException(), isNull);
  });
  testWidgets('a concept that is scrolled past without a mark becomes not clear', (tester) async {
    final script = scripts['mathematik_1']!, all = conceptsIn(script, 1), store = await ProgressStore.open();
    await store.saveUnclear(mathematik1, clearId(all[1]), const [[0, 1]], '');
    await openMaths(tester);
    Clarity of(String id) => clarityOf(marksOf(store.unclear(mathematik1))[id]);
    List<Clarity> first() => [for (final id in all.take(3)) of(id)];
    expect(first(), [Clarity.open, Clarity.clear, Clarity.open]);
    // Its title is above the screen, but not all of its text.
    double top(String id) => tester.getTopLeft(find.byKey(ValueKey('dot-$id'), skipOffstage: false)).dy;
    final list = tester.widget<CustomScrollView>(find.byType(CustomScrollView)).controller!;
    final begin = tester.getTopLeft(find.byType(CustomScrollView)).dy;
    Future<void> scroll(double by) async { list.jumpTo(list.offset + by); await tester.pumpAndSettle(); }
    await scroll(top(all[0]) + 60 - begin);
    expect(first(), [Clarity.open, Clarity.clear, Clarity.open]);
    await scroll(top(all[1]) + 1 - begin);
    expect(first(), [Clarity.unclear, Clarity.clear, Clarity.open]);
    // What is green stays green.
    await scroll(top(all[2]) + 1 - begin);
    expect(first(), [Clarity.unclear, Clarity.clear, Clarity.open]);
    // Removing the mark on the way back is possible, and going up marks nothing.
    await scroll(-list.offset);
    await store.saveUnclear(mathematik1, all[0], const [], '');
    await tester.pumpAndSettle();
    expect(first(), [Clarity.open, Clarity.clear, Clarity.open]);
    // The contents lead past everything without a mark.
    await openMenu(tester, '4');
    await scroll(30);
    expect([for (final id in conceptsOf(script)) if (of(id) != Clarity.open) id], [all[1]]);
    // From there on it goes on, also with a worked example.
    final later = conceptsIn(script, 5), worked = later.indexWhere(isWorkedId);
    for (var i = 0; i < 200 && of(later[worked]) == Clarity.open; i++) { await scroll(300); }
    expect({for (final id in later.take(worked + 1)) of(id)}, {Clarity.unclear});
    expect(of(later[worked + 2]), Clarity.open);
    expect(tester.takeException(), isNull);
  });
  testWidgets('without auto red, scrolling marks nothing, and the menu turns it on', (tester) async {
    SharedPreferences.setMockInitialValues(mathsStarted);
    await openMaths(tester);
    final store = await ProgressStore.open();
    final list = tester.widget<CustomScrollView>(find.byType(CustomScrollView)).controller!;
    Future<void> down() async { for (var i = 0; i < 6; i++) { list.jumpTo(list.offset + 300); await tester.pumpAndSettle(); } }
    await down();
    expect(store.unclear(mathematik1), isEmpty);
    await tester.tap(find.byKey(const ValueKey('more')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('auto-red')));
    await tester.pumpAndSettle();
    await down();
    expect(store.unclear(mathematik1), isNotEmpty);
    expect((await SharedPreferences.getInstance()).getBool('reader.autoRed'), isTrue);
  });
  testWidgets('before Start reading nothing becomes red by scrolling', (tester) async {
    await openMaths(tester, 'functional_programming');
    final list = tester.widget<CustomScrollView>(find.byType(CustomScrollView)).controller!;
    list.jumpTo(3000);
    await tester.pumpAndSettle();
    expect((await ProgressStore.open()).unclear(functionalProgramming), isEmpty);
  });
  testWidgets('the circle goes to the furthest marked concept, the percentage counts what is marked, and the tests stand beside it', (tester) async {
    final script = scripts['mathematik_1']!, store = await ProgressStore.open();
    final sheets = [for (var i = 1; i <= 10; i++) conceptsIn(script, i)];
    // Only the concepts count, no tests.
    final steps = conceptsOf(script).length;
    double number() => tester.widget<ProgressCircle>(find.byType(ProgressCircle)).progress;
    await openMaths(tester);
    ProgressCircle circle() => tester.widget<ProgressCircle>(find.byType(ProgressCircle));
    expect((number(), circle().covered), (0, 0));
    expect(circle().pieces, isEmpty);
    final dot = find.byKey(ValueKey('dot-${sheets[0].first}'));
    for (final good in [false, true]) {
      await tester.tap(dot);
      await tester.pumpAndSettle();
      expect(circle().covered, 1 / steps, reason: 'the ring goes to what is not clear like to what is clear');
      expect(number(), 1 / steps, reason: 'the number grows with every mark');
      expect(circle().pieces, [(from: 0.0, to: 1 / steps, good: good)]);
    }
    // What was skipped has no colour.
    await store.saveUnclear(mathematik1, sheets[1][9], const [[0, 1]], '');
    await tester.pumpAndSettle();
    final red = sheets[0].length + 10;
    expect((circle().covered, number()), (red / steps, 2 / steps));
    expect(circle().pieces, [(from: 0.0, to: 1 / steps, good: true), (from: (red - 1) / steps, to: red / steps, good: false)]);
    // The dot stands at the place on the screen, while the furthest place stays.
    expect(circle().here, lessThan(2 / steps));
    await openMenu(tester, '1');
    expect(circle().here, closeTo(sheets[0].length / steps, 1.01 / steps));
    final before = circle().here!;
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
    await tester.pump();
    await tester.pump();
    expect(circle().here, greaterThan(before), reason: 'it moves while the text moves');
    await openMenu(tester, 'test-4');
    expect(circle().here, sheets.take(5).fold(0, (sum, one) => sum + one.length) / steps);
    expect(circle().covered, red / steps);
    // Passed tests are counted beside the circle.
    TestStatus tests() => tester.widget<TestStatus>(find.byType(TestStatus));
    expect((tests().done, tests().count, tests().last), (0, 10, false));
    await store.saveBest(mathematik1, 2, 8);
    await store.saveBest(mathematik1, 3, 1);
    await store.saveBest(mathematik1, null, 20);
    await tester.tap(find.byType(TestStatus));
    await tester.pumpAndSettle();
    expect(find.byType(ContentsPage), findsOneWidget);
    await tester.tap(find.byType(BackButton).last);
    // As after a test or a synchronization.
    GithubProgressSync.instance.revision.value++;
    await tester.pumpAndSettle();
    expect((tests().done, tests().count, tests().last), (1, 10, true));
    expect((number(), circle().covered), (2 / steps, red / steps));
    expect(tester.takeException(), isNull);
  });
  testWidgets('a held word turns red, and its two ends can be dragged', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await openMaths(tester);
    final store = await ProgressStore.open();
    final text = find.byKey(const ValueKey('1.1:g0'));
    await tester.scrollUntilVisible(text, 100, scrollable: vertical);
    await tester.pumpAndSettle();
    RenderParagraph paragraph() => tester.renderObject<RenderParagraph>(find.descendant(of: text, matching: find.byType(RichText)).first);
    final plain = paragraph().text.toPlainText(), words = RegExp(r'\w+').allMatches(plain).toList();
    Offset middle(int word) => paragraph().localToGlobal(paragraph().getBoxesForSelection(
      TextSelection(baseOffset: words[word].start, extentOffset: words[word].end)).first.toRect().center);
    String marked() => store.unclear(mathematik1)['1.1:g0']!.text;
    Color? colorOf(int word) {
      Color? color;
      var at = 0;
      paragraph().text.visitChildren((span) {
        final length = span.toPlainText().length;
        if (at <= words[word].start && words[word].start < at + length) color = span.style?.backgroundColor;
        at += length;
        return true;
      });
      return color;
    }
    Future<void> drag(String handle, int word) async {
      final from = tester.getCenter(find.byKey(ValueKey(handle)));
      final edge = paragraph().localToGlobal(Offset.zero);
      expect(edge, isNotNull);
      final gesture = await tester.startGesture(from);
      // The finger is below the line, as far as where it took the handle.
      await gesture.moveBy(const Offset(0, 1));
      final boxes = paragraph().getBoxesForSelection(TextSelection(baseOffset: words[word].start, extentOffset: words[word].end));
      final start = handle == 'mark-start';
      final goal = paragraph().localToGlobal(Offset(start ? boxes.first.left + 2 : boxes.last.right - 2, boxes.first.bottom)) + Offset(start ? -11 : 11, 11);
      await gesture.moveTo(goal);
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();
    }
    await tester.longPressAt(middle(4));
    await tester.pumpAndSettle();
    expect(marked(), words[4][0]);
    expect(colorOf(4), heldColor(false));
    expect(find.text('Copy'), findsNothing);
    await drag('mark-end', 7);
    expect(marked(), plain.substring(words[4].start, words[7].end));
    await drag('mark-start', 2);
    expect(marked(), plain.substring(words[2].start, words[7].end));
    await drag('mark-end', 5);
    expect(marked(), plain.substring(words[2].start, words[5].end));
    // The ends never pass each other.
    await drag('mark-start', 7);
    expect(marked(), plain.substring(words[2].start, words[5].end));
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('mark-end')), findsNothing);
    expect((colorOf(3), colorOf(6)), (unclearColor(false), null));
    // A tap on the red words opens them again, and a tap elsewhere ends it.
    await tester.tapAt(middle(3));
    await tester.pumpAndSettle();
    expect(find.text('Delete'), findsOneWidget);
    await tester.tapAt(const Offset(4, 400));
    await tester.pumpAndSettle();
    expect(find.text('Delete'), findsNothing);
    // Marked words can be clear now, in green, and not clear again.
    Future<void> turn(String to) async {
      await tester.tapAt(middle(3));
      await tester.pumpAndSettle();
      await tester.tap(find.descendant(of: find.byKey(const ValueKey('mark-turn')), matching: find.text(to)));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('mark-bar')), findsNothing);
    }
    await turn('Clear now');
    expect((colorOf(3), colorOf(6)), (clearColor(false), null));
    expect(store.unclear(mathematik1)['1.1:g0']!.ranges, isEmpty);
    expect(store.unclear(mathematik1)[clearId('1.1:g0')]!.text, plain.substring(words[2].start, words[5].end));
    await turn('! Not clear');
    expect(colorOf(3), unclearColor(false));
    expect(store.unclear(mathematik1)[clearId('1.1:g0')]!.ranges, isEmpty);
    // Holding a green word makes it red again, and "Delete" takes any colour away.
    await turn('Clear now');
    await tester.longPressAt(middle(4));
    await tester.pumpAndSettle();
    expect((colorOf(3), marked()), (heldColor(false), plain.substring(words[2].start, words[5].end)));
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    await turn('Clear now');
    await tester.tapAt(middle(3));
    await tester.pumpAndSettle();
    expect(colorOf(3), heldClearColor(false));
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(colorOf(3), null);
    expect(marksOf(store.unclear(mathematik1)), isEmpty);
    await tester.longPressAt(middle(2));
    await tester.pumpAndSettle();
    await drag('mark-end', 5);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    // Holding and moving at once takes all words on the way, and a second mark stays apart.
    final gesture = await tester.startGesture(middle(7));
    await tester.pump(const Duration(milliseconds: 600));
    await gesture.moveTo(middle(8));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();
    expect(store.unclear(mathematik1)['1.1:g0']!.ranges, hasLength(2));
    expect(marked(), '${plain.substring(words[2].start, words[5].end)}\n${plain.substring(words[7].start, words[8].end)}');
    // Scrolling leaves it open.
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -40));
    await tester.pumpAndSettle();
    expect(find.text('Delete'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(store.unclear(mathematik1)['1.1:g0']!.ranges, hasLength(1));
    expect(tester.takeException(), isNull);
  });
  testWidgets('every text of every course can be marked by holding it', (tester) async {
    for (final script in scripts.values) {
      final blocks = [for (final lesson in script.sheets.expand((sheet) => sheet.lessons)) for (final block in lesson.blocks)
        if (block is TextBlock && parseInline(block.text).any((piece) => piece is TexPiece)) block].take(120);
      for (final block in blocks) {
        Marks? marks;
        await tester.pumpWidget(MaterialApp(home: Scaffold(body: Align(alignment: Alignment.topLeft, child: Highlighter(
          key: ValueKey(block.id), marks: noMarks, onMarks: (all) => marks = all, strut: const StrutStyle(fontSize: 16, height: 1.65),
          text: (_, _, _) => TextSpan(style: const TextStyle(fontSize: 16, height: 1.65), children: [
            for (final piece in parseInline(block.text)) switch (piece) {
              TextPiece(:final text) => TextSpan(text: text), TexPiece(:final tex) => texSpan(tex, size: 16, color: Colors.black),
            },
          ]))))));
        final size = tester.getSize(find.byType(Highlighter));
        for (final place in [const Offset(3, 14), Offset(size.width / 2, size.height / 2), Offset(size.width - 3, size.height - 14)]) {
          marks = null;
          await tester.longPressAt(place);
          await tester.pump();
          expect(tester.takeException(), isNull, reason: block.id);
          expect(marks, isNotNull, reason: block.id);
          expect(marks!.green, isEmpty);
          expect(marks!.red.single[0], lessThan(marks!.red.single[1]), reason: block.id);
          expect(unclearText(script.sheets.first.lessons.first, block, marks!.red).trim(), isNotEmpty, reason: '${block.id} $marks');
          await tester.tap(find.text('Done'));
          await tester.pump();
        }
      }
    }
  });
  testWidgets('a program of the script opens in the editor and keeps its code', (tester) async {
    final script = scripts['functional_programming']!;
    final all = [for (final question in practicePrograms['functional_programming']!) question.lesson];
    expect(all.length, 28);
    final lesson = all.firstWhere((one) => all.where((other) => other == one).length == 1);
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: ReadingScreen(script, review: lesson)));
    await tester.pumpAndSettle();
    final button = find.byKey(ValueKey('program-$lesson'));
    await tester.scrollUntilVisible(button, 500, scrollable: vertical, maxScrolls: 200);
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    for (final text in [null, '-- mine']) {
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(find.byType(CodeScreen), findsOneWidget);
      if (text == null) { await tester.enterText(find.byType(TextField).first, '-- mine'); await tester.pumpAndSettle(const Duration(seconds: 1)); }
      else { expect(tester.widget<TextField>(find.byType(TextField).first).controller!.text, text); }
      await tester.tap(find.byType(BackButton).last);
      await tester.pumpAndSettle();
    }
    expect(tester.takeException(), isNull);
  });
  testWidgets('the reading progress stands still while a diagram scrolls by', (tester) async {
    for (final id in ['vwl', 'bwl']) {
      SharedPreferences.setMockInitialValues({startedKeyFor(scripts[id]!.course): true});
      ProgressStore.useMemory();
      await tester.pumpWidget(MaterialApp(key: UniqueKey(), home: ReadingScreen(scripts[id]!)));
      await tester.pumpAndSettle();
      final list = find.byType(CustomScrollView), top = tester.getTopLeft(list).dy;
      double value() => tester.widget<ProgressCircle>(find.byType(ProgressCircle)).progress;
      // The drawing that lies across the upper edge of the page, and is longer than one step.
      Object? drawing() => [for (final one in find.byWidgetPredicate((w) => w is FigureView || w is DiagramView).evaluate())
        if (one.renderObject case final RenderBox box) if (box.localToGlobal(Offset.zero).dy <= top && box.localToGlobal(Offset(0, box.size.height)).dy > top) one].firstOrNull;
      var still = 0, moved = 0;
      for (var i = 0; i < 260; i++) {
        final before = drawing(), progress = value();
        final controller = tester.widget<CustomScrollView>(list).controller!;
        controller.jumpTo(controller.offset + 30);
        await tester.pump();
        await tester.pump();
        if (before != null && identical(before, drawing())) { expect(value(), closeTo(progress, 1e-9)); still++; }
        else { expect(value(), greaterThanOrEqualTo(progress - 1e-9)); if (value() > progress) moved++; }
      }
      expect(still, greaterThan(8), reason: id);
      expect(moved, greaterThan(40), reason: id);
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });
  testWidgets('the reading progress stands still while a test scrolls by', (tester) async {
    SharedPreferences.setMockInitialValues({startedKeyFor(bwl): true});
    await openMaths(tester, 'bwl');
    final list = find.byType(CustomScrollView), panel = find.byType(TestPanel);
    double value() => tester.widget<ProgressCircle>(find.byType(ProgressCircle)).progress;
    await openMenu(tester, 'test-0');
    double top() => tester.getTopLeft(list).dy;
    final controller = tester.widget<CustomScrollView>(list).controller!;
    // From above the test to below it, while it is open.
    controller.jumpTo(controller.offset - 900);
    await tester.pumpAndSettle();
    var still = 0;
    double? before;
    for (var i = 0; i < 200; i++) {
      controller.jumpTo(controller.offset + 20);
      await tester.pump();
      await tester.pump();
      if (panel.evaluate().isEmpty) continue;
      final box = tester.getRect(panel.first);
      if (box.top > top()) continue;
      if (box.bottom <= top()) break;
      before ??= value();
      expect(value(), closeTo(before, 1e-9));
      still++;
    }
    expect(still, greaterThan(4));
    expect(before, inInclusiveRange(.03, .3));
    await tester.pumpWidget(const SizedBox.shrink());
  });
  testWidgets('a mark follows its words when a new version moves them', (tester) async {
    final lesson = scripts['mathematik_1']!.sheets.first.lessons.first;
    final word = lesson.theory.whereType<TextBlock>().firstWhere((block) => block.text.contains('sentence'));
    final marks = {'1.1:zz9': (ranges: [[0, 8]], text: 'sentence', updated: 5), '1.1:zz8': (ranges: [[0, 4]], text: 'qqqq', updated: 5)};
    final moved = movedMarks(scripts['mathematik_1']!, marks).single;
    expect((moved.from, moved.to), ('1.1:zz9', word.id));
    final green = movedMarks(scripts['mathematik_1']!, {clearId('1.1:zz9'): marks['1.1:zz9']!}).single;
    expect((green.from, green.to), (clearId('1.1:zz9'), clearId(word.id)));
    // Words that are gone still lead to their lesson.
    expect(unclearEntries(scripts['mathematik_1']!, marks).map((entry) => entry.number), everyElement('1.1'));
  });
  testWidgets('the titles have the right sizes, and a blue word without theory opens its definition', (tester) async {
    useHighScreen(tester);
    await openMaths(tester);
    final lesson = scripts['mathematik_1']!.sheets.first.lessons.first;
    for (final (size, title) in [(23.0, lesson.title)]) {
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
    expect(find.descendant(of: find.byType(AlertDialog), matching: find.text('Search')), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });
  testWidgets('the search suggests names while typing, and a tap opens the place', (tester) async {
    await openMaths(tester);
    final script = scripts['mathematik_1']!, store = await ProgressStore.open(), place = store.position(mathematik1);
    await tapMore(tester, 'search-theory');
    await tester.pumpAndSettle();
    // Before the first letter stand the concepts of the lesson on the screen.
    expect(find.text('In 1.1'), findsOneWidget);
    expect(find.text('1.1.1'), findsOneWidget);
    Finder name(String text) => find.descendant(of: find.byType(SearchPage), matching: find.text(text, findRichText: true));
    Future<void> type(String word) async {
      await tester.enterText(find.byType(TextField), word);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
    await type('Reflexivität');
    expect(name('Reflexivity'), findsOneWidget);
    await type('qqqq');
    expect(find.text('No concept found'), findsOneWidget);
    await type('Potenzm');
    expect([name('Power set').evaluate().length, name('Potenzmenge').evaluate().length], [1, 1]);
    // Only names, no definitions.
    expect(find.textContaining(script.glossary['power set']!.substring(0, 20), findRichText: true), findsNothing);
    final concept = script.suggest('Potenzm').first.concept;
    await tester.tap(name('Power set'));
    await tester.pumpAndSettle();
    expect(find.byType(SearchPage), findsNothing);
    final opened = tester.widget<ReadingScreen>(find.byType(ReadingScreen).last);
    expect((opened.review, opened.reviewBlock), (concept.lesson.number, concept.block));
    expect(tester.getTopLeft(find.byKey(ValueKey(concept.block!))).dy, inInclusiveRange(60, 300));
    // Back leads to the text that was read before.
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();
    expect(tester.widget<ReadingScreen>(find.byType(ReadingScreen)).review, isNull);
    expect(store.position(mathematik1), place);
  });
  testWidgets('a lecture can be searched too', (tester) async {
    SharedPreferences.setMockInitialValues({startedKeyFor(vwl): true});
    await tester.pumpWidget(MaterialApp(home: ReadingScreen(scripts['vwl']!)));
    await tester.pumpAndSettle();
    await tapMore(tester, 'search-theory');
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'price el');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(find.text('Price elasticity of demand'), findsWidgets);
    expect(tester.widget<ReadingScreen>(find.byType(ReadingScreen).last).review, scripts['vwl']!.suggest('price el').first.concept.lesson.number);
    expect(tester.takeException(), isNull);
  });
  testWidgets('a course opened before the Start reading button existed is not active but keeps its place', (tester) async {
    final key = progressKeyFor(vwl);
    SharedPreferences.setMockInitialValues({startedKeyFor(bwl): true, key: .095, 'reader.lastCourse': vwl.id});
    final store = await ProgressStore.open();
    expect(statusOf(vwl, store), CourseStatus.ready);
    await tester.pumpWidget(const MathsReader());
    await tester.pumpAndSettle();
    expect(find.text('9%'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('nav-read')));
    await tester.pumpAndSettle();
    expect(find.text('9.5%'), findsNothing);
    await startReading(tester);
    expect(find.text('9.5%'), findsOneWidget);
    expect(statusOf(vwl, store), CourseStatus.active);
    await tester.tap(find.byKey(const ValueKey('nav-courses')));
    await tester.pumpAndSettle();
    expect(find.text('9%'), findsOneWidget);
  });
  testWidgets('the button at the top opens its menu downwards', (tester) async {
    addTearDown(tester.view.reset);
    tester.view.devicePixelRatio = 1;
    for (final width in [320.0, 360.0, 411.0]) {
      tester.view.physicalSize = Size(width, 800);
      await tester.pumpWidget(const SizedBox.shrink());
      await openMaths(tester);
      final more = find.byKey(const ValueKey('more')), search = find.byKey(const ValueKey('search-theory')), auto = find.byKey(const ValueKey('auto-scroll'));
      expect((search.evaluate().length, auto.evaluate().length), (0, 0));
      expect(find.byIcon(Icons.more_vert_rounded), findsOneWidget);
      final place = tester.getRect(more);
      await tester.tap(more);
      await tester.pumpAndSettle();
      // One below the other, below the button and inside the screen.
      expect(tester.getTopLeft(search).dy, greaterThanOrEqualTo(place.bottom));
      expect(tester.getTopLeft(auto).dy, greaterThanOrEqualTo(tester.getBottomLeft(search).dy));
      expect((tester.getTopRight(search).dx <= width, tester.getTopLeft(search).dx > 0), (true, true));
      // A tap on the page closes it.
      await tester.tapAt(Offset(width / 4, 700));
      await tester.pumpAndSettle();
      expect(search, findsNothing);
      expect(tester.takeException(), isNull);
    }
  });
  testWidgets('the text scrolls by itself, waits for a finger, and keeps the screen on', (tester) async {
    final awake = <bool>[], keepAwake = AutoScroll.keepAwake;
    AutoScroll.keepAwake = awake.add;
    addTearDown(() => AutoScroll.keepAwake = keepAwake);
    addTearDown(tester.view.reset);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 800);
    await openMaths(tester);
    ScrollController list() => tester.widget<CustomScrollView>(find.byType(CustomScrollView)).controller!;
    Finder key(String key) => find.byKey(ValueKey(key));
    // How far the text goes by itself in some seconds.
    Future<double> way(int seconds) async {
      final from = list().offset;
      for (var i = 0; i < seconds * 20; i++) { await tester.pump(const Duration(milliseconds: 50)); }
      return list().offset - from;
    }
    Future<void> tap(String name) async { await tester.tap(key(name)); await tester.pump(); }
    Future<void> menu() async { await tapMore(tester, 'auto-scroll'); await tester.pump(const Duration(milliseconds: 400)); await tester.pump(const Duration(milliseconds: 400)); }
    expect((await way(1), key('auto-bar').evaluate().length), (0, 0));
    await menu();
    expect((key('auto-bar').evaluate().length, find.text('1×').evaluate().length), (1, 1));
    expect(await way(5), closeTo(5 * AutoScroll.pixels, 2));
    await tap('auto-faster');
    await tap('auto-faster');
    expect(find.text('1.5×'), findsOneWidget);
    expect(await way(4), closeTo(6 * AutoScroll.pixels, 2));
    // A finger holds the text. After a short touch it goes on, and after a long one it pauses, because the word is marked.
    final touch = await tester.startGesture(const Offset(350, 300));
    await tester.pump(const Duration(milliseconds: 60));
    expect(await way(0), 0);
    final held = list().offset;
    await tester.pump(const Duration(milliseconds: 100));
    expect(list().offset, held);
    await touch.up(timeStamp: const Duration(milliseconds: 160));
    expect(await way(2), greaterThan(20));
    final long = await tester.startGesture(const Offset(350, 300));
    await tester.pump(const Duration(seconds: 1));
    await long.up(timeStamp: const Duration(seconds: 1));
    expect((await way(2), find.byIcon(Icons.play_arrow_rounded).evaluate().length), (0, 1));
    await tap('auto-play');
    expect(await way(2), greaterThan(20));
    // A page above it stops the text, and Back lets it go on.
    await tester.tap(key('contents'));
    for (var i = 0; i < 4; i++) { await tester.pump(const Duration(milliseconds: 400)); }
    expect(find.byType(ContentsPage), findsOneWidget);
    final before = tester.widget<CustomScrollView>(find.byType(CustomScrollView, skipOffstage: false)).controller!.offset;
    await tester.pump(const Duration(seconds: 2));
    expect(tester.widget<CustomScrollView>(find.byType(CustomScrollView, skipOffstage: false)).controller!.offset, before);
    await tester.tap(find.byType(BackButton).last);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    // It works like scrolling by hand: what passes without a mark is not clear.
    final store = await ProgressStore.open();
    for (var i = 0; i < 6; i++) { await tap('auto-faster'); }
    expect(find.text('4×'), findsOneWidget);
    await way(40);
    expect(store.unclear(mathematik1), isNotEmpty);
    // Another main page ends it, and the speed is kept.
    await tap('nav-statistics');
    await tester.pump(const Duration(milliseconds: 500));
    expect(awake, [true, false, true, false]);
    await tester.pumpAndSettle();
    await tap('nav-read');
    await tester.pumpAndSettle();
    await tap('auto-close');
    await tester.pumpAndSettle();
    expect(key('auto-bar'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    await openMaths(tester);
    await menu();
    expect((find.text('4×').evaluate().length, awake.last), (1, true));
    await tester.pumpWidget(const SizedBox.shrink());
    expect(awake.last, isFalse);
    expect(tester.takeException(), isNull);
  });
  testWidgets('scrolling by itself pauses at an open test', (tester) async {
    addTearDown(tester.view.reset);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 800);
    await openMaths(tester);
    await tester.tap(find.byKey(const ValueKey('contents')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('menu-test-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('menu-test-1')));
    await tester.pumpAndSettle();
    await tapMore(tester, 'auto-scroll');
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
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
  testWidgets('a lesson shows its concepts, then the worked example, and not the original sheet', (tester) async {
    useHighScreen(tester);
    tester.view.physicalSize = const Size(800, 16000);
    await tester.pumpWidget(const MathsReader());
    await tester.pumpAndSettle();
    await openCard(tester, 'functional_programming');
    await tester.pumpAndSettle();
    final parts = [
      find.byKey(const ValueKey('1.1:gh1')), find.byKey(const ValueKey('1.1:g0')),
      find.byKey(const ValueKey('1.1:gh2')), find.text('Worked example'), find.byKey(const ValueKey('1.1:wpb0')),
    ];
    for (final text in ['Targeted theory', 'Approach', 'English', 'German']) { expect(find.text(text), findsNothing); }
    expect(find.textContaining('Original worksheet'), findsNothing);
    for (final id in ['1.1:oe0', '1.1:o0']) { expect(find.byKey(ValueKey(id)), findsNothing); }
    for (final title in tester.widgetList<Text>(find.byType(Text))) { expect(title.style?.decoration, isNot(TextDecoration.underline)); }
    final tops = [for (final part in parts) tester.getTopLeft(part.first).dy];
    expect(tops, [...tops]..sort());
    expect(find.text('General theory'), findsNothing);
    expect(find.descendant(of: parts[0], matching: find.textContaining('1.1.1  Set', findRichText: true)), findsWidgets);
    expect(find.textContaining('counterexample', findRichText: true).evaluate().where((e) => e.widget is Text && (e.widget as Text).data != null), isEmpty);
    expect(tester.takeException(), isNull);
  });
  testWidgets('scrolling an unstarted course to its end does not complete it', (tester) async {
    await tester.pumpWidget(const MathsReader());
    await tester.pumpAndSettle();
    await openCard(tester, 'functional_programming');
    await tester.pumpAndSettle();
    final end = '0 of ${conceptsOf(scripts['functional_programming']!).length} clear';
    double value() => tester.widget<ProgressCircle>(find.byType(ProgressCircle)).progress;
    final controller = tester.widget<CustomScrollView>(find.byType(CustomScrollView)).controller!;
    for (var i = 0; i < 40; i++) {
      controller.jumpTo(controller.position.maxScrollExtent);
      await tester.pumpAndSettle();
      if (find.text(end).evaluate().isNotEmpty && controller.offset == controller.position.maxScrollExtent) break;
    }
    expect(find.text(end), findsOneWidget);
    // The text ends before the last sheet test.
    final ends = [for (final text in [end, 'Sheet 5 test', 'Final test']) tester.getTopLeft(find.text(text)).dy];
    expect(ends, [...ends]..sort());
    expect(value(), 0);
    final store = await ProgressStore.open();
    expect(store.position(functionalProgramming), isNull);
    expect(store.read(functionalProgramming), isFalse);
    expect(statusOf(functionalProgramming, store), CourseStatus.ready);
    // Starting there begins at the first page.
    await startReading(tester);
    expect((value(), store.position(functionalProgramming)), (0, 0));
    expect(statusOf(functionalProgramming, store), CourseStatus.active);
    await tester.pumpWidget(const SizedBox.shrink());
  });
  testWidgets('only Start reading makes a course active, even one that was read before', (tester) async {
    SharedPreferences.setMockInitialValues({progressKeyFor(bwl): 1.0, progressKeyFor(vwl): .4});
    final store = await ProgressStore.open();
    await tester.pumpWidget(const MathsReader());
    await tester.pumpAndSettle();
    expect(find.text('Active'), findsNothing);
    expect(find.text('Not started'), findsNWidgets(courses.where((c) => c.hasContent).length));
    expect(find.byIcon(Icons.check_circle), findsNothing);
    await tester.ensureVisible(find.byKey(const ValueKey('course-bwl')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('course-bwl')));
    await tester.pumpAndSettle();
    await startReading(tester);
    // It counts as read, so it does not begin again.
    expect(store.position(bwl), 1);
    await tester.tap(find.byKey(const ValueKey('nav-courses')));
    await tester.pumpAndSettle();
    expect(find.text('Active'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);
    expect(statusOf(vwl, store), CourseStatus.ready);
  });
  testWidgets('the contents lead to every lesson and test without moving the reading position', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MathsReader());
    await tester.pumpAndSettle();
    await openCard(tester, 'functional_programming');
    await tester.pumpAndSettle();
    await startReading(tester);
    final store = await ProgressStore.open();
    await tester.tap(find.byType(ProgressCircle));
    await tester.pumpAndSettle();
    expect(find.byType(ContentsPage), findsOneWidget);
    // The text stands on the background, without boxes and lines.
    final page = find.byType(ContentsPage);
    expect(find.descendant(of: page, matching: find.byType(Divider)), findsNothing);
    expect(find.descendant(of: page, matching: find.byType(Card)), findsNothing);
    // Every sheet and its test, and the lessons of the sheet on the screen.
    final script = scripts['functional_programming']!;
    for (final (i, sheet) in script.sheets.indexed) {
      expect(find.text(sheet.title), findsOneWidget);
      expect(find.text('Sheet ${i + 1} test'), findsOneWidget);
    }
    expect(find.text('Final test'), findsOneWidget);
    // How much is left to check, for the sheet and for each lesson.
    expect(find.text('${conceptsIn(script, 1).length} to check'), findsOneWidget);
    expect(find.descendant(of: find.byKey(const ValueKey('menu-lesson-1.2')), matching: find.text('${conceptsOfLesson(script, script.sheets[0].lessons[1]).length} to check')), findsOneWidget);
    expect(find.byKey(const ValueKey('menu-lesson-1.2')), findsOneWidget);
    expect(find.byKey(const ValueKey('menu-lesson-3.2')), findsNothing);
    final more = find.byKey(const ValueKey('menu-more-2'));
    await tester.ensureVisible(more);
    await tester.tap(more);
    await tester.pumpAndSettle();
    final lesson = find.byKey(const ValueKey('menu-lesson-3.2'));
    await tester.ensureVisible(lesson);
    await tester.tap(lesson);
    await tester.pumpAndSettle();
    expect(find.byType(ContentsPage), findsNothing);
    expect(tester.getTopLeft(find.text(script.sheets[2].lessons[1].title).first).dy, inInclusiveRange(60, 300));
    expect(tester.takeException(), isNull);
    // The first sheet begins at the start again.
    await openMenu(tester, '0');
    for (final (entry, title) in [('test-2', 'Sheet 3 test'), ('final', 'Final test'), ('test-0', 'Sheet 1 test')]) {
      await openMenu(tester, entry);
      final panel = find.ancestor(of: find.text(title), matching: find.byType(TestPanel));
      expect(panel, findsOneWidget, reason: title);
      final top = tester.getTopLeft(panel).dy;
      // The script ends below the final test, so that one cannot move up as far.
      expect(top, inInclusiveRange(64, entry == 'final' ? 360 : 220), reason: title);
      expect(find.textContaining(' questions'), findsWidgets, reason: title);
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
  testWidgets('the contents show what is checked and lead to every concept, worked example and test', (tester) async {
    SharedPreferences.setMockInitialValues({startedKeyFor(mathematik1): true});
    final script = scripts['mathematik_1']!, first = script.sheets[0].lessons[0], lesson = script.sheets[0].lessons[3];
    final parent = lesson.general.first as HeadingBlock, clear = lesson.concepts[0], unclear = lesson.concepts[1], open = lesson.concepts[2];
    await tester.pumpWidget(const MathsReader());
    await tester.pumpAndSettle();
    final store = await ProgressStore.open();
    await store.saveUnclear(mathematik1, clearId(clear.id), const [[0, 1]], clear.title);
    await store.saveUnclear(mathematik1, unclear.id, const [[0, 1]], unclear.title);
    await store.saveUnclear(mathematik1, clearId(workedId(lesson)), const [[0, 1]], '');
    for (final id in conceptsOfLesson(script, first)) { await store.saveUnclear(mathematik1, clearId(id), const [[0, 1]], ''); }
    await store.saveBest(mathematik1, 2, 7);
    await store.saveBest(mathematik1, 3, 2);
    await tester.tap(find.byKey(const ValueKey('course-mathematik_1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('contents')));
    await tester.pumpAndSettle();
    Finder within(String key, Finder one) => find.descendant(of: find.byKey(ValueKey('menu-$key')), matching: one);
    final all = conceptsOfLesson(script, lesson).length;
    expect(within('lesson-1.1', find.byIcon(Icons.check_circle)), findsOneWidget);
    expect(within('lesson-1.4', find.text('${all - 2} to check')), findsOneWidget);
    expect(within('0', find.text('${conceptsIn(script, 1).length - conceptsOfLesson(script, first).length - 2} to check')), findsOneWidget);
    for (final (test, state) in [('test-0', 'Locked'), ('test-1', 'Passed'), ('test-2', 'Not passed'), ('final', 'Locked')]) {
      expect(within(test, find.text(state)), findsOneWidget, reason: test);
    }
    // The concepts of the lesson on the screen are open, those of others after a tap.
    expect(find.byKey(ValueKey('menu-mark-${first.concepts.first.id}')), findsOneWidget);
    expect(find.byKey(ValueKey('menu-mark-${clear.id}')), findsNothing);
    await tester.ensureVisible(find.byKey(const ValueKey('menu-more-1.4')));
    await tester.tap(find.byKey(const ValueKey('menu-more-1.4')));
    await tester.pumpAndSettle();
    for (final (id, icon) in [(clear.id, Icons.check_circle), (unclear.id, Icons.error), (open.id, Icons.radio_button_unchecked), (workedId(lesson), Icons.check_circle)]) {
      expect(within('mark-$id', find.byIcon(icon)), findsOneWidget, reason: id);
    }
    // A title with others below it has no state.
    expect(within('mark-${parent.id}', find.byType(Icon)), findsNothing);
    expect(tester.takeException(), isNull);
    for (final (i, id) in [parent.id, open.id, workedId(lesson)].indexed) {
      if (i > 0) await tester.tap(find.byKey(const ValueKey('contents')));
      await tester.pumpAndSettle();
      final line = find.byKey(ValueKey('menu-mark-$id'));
      await tester.ensureVisible(line);
      await tester.pumpAndSettle();
      await tester.tap(line);
      await tester.pumpAndSettle();
      expect(find.byType(ContentsPage), findsNothing);
      final place = isWorkedId(id) ? find.byKey(ValueKey('dot-$id')) : find.byKey(ValueKey(id));
      expect(tester.getTopLeft(place).dy, inInclusiveRange(60, 200), reason: id);
      expect(find.byKey(ValueKey('dot-$id')), id == parent.id ? findsNothing : findsOneWidget, reason: id);
    }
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
      expect(find.text('Worked example'), findsNothing);
      expect(find.textContaining('Original worksheet'), findsNothing);
      expect(tester.widget<ProgressCircle>(find.byType(ProgressCircle)).progress, 0);
      await openMenu(tester, '8');
      expect(find.text(course.id == 'bwl' ? 'EINHEIT 9' : 'TERMIN 10'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('nav-courses')));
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
    await tester.tap(find.byKey(const ValueKey('nav-courses')));
    await tester.pumpAndSettle();
    final store = await ProgressStore.open();
    expect(store.position(mathematik1), .25);
    expect(store.position(formalLogic), greaterThan(.8));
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
    final general = tester.widget<Text>(find.text(scripts[mathematik1.id]!.sheets.first.lessons.first.title).first);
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

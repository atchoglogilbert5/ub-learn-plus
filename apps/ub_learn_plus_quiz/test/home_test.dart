import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ub_content/ub_content.dart';
import 'package:ub_learn_plus_quiz/main.dart';
import 'package:ub_learn_plus_quiz/questions.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('Mathematics I has one question per theory topic and other courses none', () {
    expect(questionsFor(mathematik1), hasLength(63));
    expect(questionsFor(mathematik1).first.id, '1.1');
    for (final course in courses.where((c) => c.id != mathematik1.id)) {
      expect(questionsFor(course), isEmpty, reason: course.id);
    }
  });

  testWidgets('home lists the shared courses in the same sections as the reader', (tester) async {
    tester.view.physicalSize = const Size(1200, 4000);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(const QuizApp());
    await tester.pumpAndSettle();
    expect(find.text('Not started courses'), findsOneWidget);
    for (final course in courses) {
      // The bottom bar repeats the Mathematics I title, so check the first match.
      await tester.scrollUntilVisible(find.text(course.title).first, 100);
      expect(find.text(course.title), findsWidgets);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('quiz page has no progress bar and shows the first question', (tester) async {
    tester.view.physicalSize = const Size(1200, 4000);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(const QuizApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(find.text('Question 1 of 63'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:ub_content/ub_content.dart';
import 'package:ub_learn_plus_quiz/main.dart';

void main() {
  testWidgets('home lists the shared courses', (tester) async {
    await tester.pumpWidget(const QuizApp());
    await tester.pumpAndSettle();
    for (final course in courses) {
      await tester.scrollUntilVisible(find.text(course.title), 100);
      expect(find.text(course.title), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });
}

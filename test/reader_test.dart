import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ub_learn_plus/main.dart';

void main() {
  testWidgets('reading ring stays in place and updates as content scrolls', (tester) async {
    await tester.pumpWidget(const MathsReader());
    await tester.pumpAndSettle();
    final ring = find.byType(CircularProgressIndicator);
    final header = find.text('Mathematik I');
    final originalPosition = tester.getTopLeft(ring);
    expect(tester.widget<CircularProgressIndicator>(ring).value, 0);
    final scroll = tester.widget<SingleChildScrollView>(
      find.byType(SingleChildScrollView).first,
    ).controller!;
    scroll.jumpTo(scroll.position.maxScrollExtent / 2);
    await tester.pumpAndSettle();
    expect(tester.widget<CircularProgressIndicator>(ring).value, closeTo(0.5, 0.01));
    expect(tester.getTopLeft(ring), originalPosition);
    expect(header, findsOneWidget);
    scroll.jumpTo(scroll.position.maxScrollExtent);
    await tester.pumpAndSettle();
    expect(tester.widget<CircularProgressIndicator>(ring).value, 1);
    expect(tester.getTopLeft(ring), originalPosition);
    expect(tester.takeException(), isNull);
  });
}

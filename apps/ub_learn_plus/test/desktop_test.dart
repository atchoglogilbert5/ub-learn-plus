import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ub_learn_plus/desktop.dart';
import 'package:ub_learn_plus/progress_store.dart';

void main() {
  testWidgets('Desktop opens a course and can hide its outline', (tester) async {
    SharedPreferences.setMockInitialValues({});
    ProgressStore.useMemory();
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(theme: ThemeData.dark(), home: const DesktopHome()));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('desktop-nav-courses')), findsOneWidget);
    final timer = find.byKey(const ValueKey('desktop-today-timer'));
    expect(timer, findsOneWidget);
    expect(tester.getTopLeft(timer).dy, lessThan(44));
    await tester.tap(find.byKey(const ValueKey('desktop-course-mathematik_1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('desktop-tab-mathematik_1')), findsOneWidget);
    expect(find.text('Contents'), findsOneWidget);
    await tester.tap(find.byTooltip('Toggle contents'));
    await tester.pumpAndSettle();
    expect(find.text('Contents'), findsNothing);
    await tester.tap(find.byTooltip('Close Mathematics I'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('desktop-tab-mathematik_1')), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
}

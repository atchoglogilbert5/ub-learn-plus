import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ub_learn_plus/github_progress.dart';
import 'package:ub_learn_plus/github_ui.dart';
import 'package:ub_learn_plus/home.dart';
import 'package:ub_learn_plus/main.dart';
import 'package:ub_learn_plus/progress_store.dart';

void main() {
  final state = GithubProgressSync.instance.state;
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    ProgressStore.useMemory();
    state.value = SyncState.signedOut;
  });
  tearDown(() => state.value = SyncState.signedOut);

  Future<void> show(WidgetTester tester, SyncState state, {bool connected = true, bool configured = true,
    VoidCallback? onSync, VoidCallback? onSignIn}) => tester.pumpWidget(MaterialApp(home: SyncPopupView(
      state: state, message: 'GitHub read failed (500).', connected: connected, configured: configured,
      onSync: onSync ?? () {}, onSignIn: onSignIn ?? () {})));

  testWidgets('home page names both tools once, below all courses', (tester) async {
    await tester.pumpWidget(const MathsReader());
    await tester.pumpAndSettle();
    expect(find.byType(MadeWith), findsOneWidget);
    expect(find.text('ChatGPT (Codex)'), findsOneWidget);
    // The version stands above the credit and is the one the app is built with.
    expect(File('pubspec.yaml').readAsStringSync(), contains('version: $appVersion+'));
    expect(tester.getTopLeft(find.text('VERSION $appVersion')).dy, lessThan(tester.getTopLeft(find.text('Made with')).dy));
    expect(find.text('Claude (Code)'), findsOneWidget);
    expect(tester.getTopLeft(find.byType(MadeWith)).dy,
      greaterThanOrEqualTo(tester.getBottomLeft(find.byKey(const ValueKey('course-artificial_intelligence'))).dy));
  });

  for (final brightness in Brightness.values) {
    testWidgets('popup opens in the centre of a small phone, ${brightness.name}', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      await tester.pumpWidget(const MathsReader());
      await tester.pumpAndSettle();
      await tester.tap(find.byType(GithubButton));
      await tester.pumpAndSettle();
      expect(find.text('Save your progress'), findsOneWidget);
      final card = find.descendant(of: find.byType(Dialog), matching: find.byType(Material)).first;
      expect(tester.getCenter(card).dx, closeTo(160, 1));
      expect(tester.getCenter(card).dy, closeTo(284, 1));
      await tester.ensureVisible(find.text('Not now'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);
    });
  }

  testWidgets('button tells the sync state', (tester) async {
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: GithubButton(onPressed: () {}))));
    for (final (value, label) in [(SyncState.signedOut, 'not signed in'), (SyncState.syncing, 'syncing'),
      (SyncState.synced, 'synced'), (SyncState.problem, 'not synced')]) {
      state.value = value;
      await tester.pump();
      expect(find.byTooltip('GitHub progress: $label'), findsOneWidget);
    }
  });

  testWidgets('each state offers the fitting action', (tester) async {
    var syncs = 0, signIns = 0;
    await show(tester, SyncState.signedOut, connected: false, onSignIn: () => signIns++);
    await tester.tap(find.text('Sign in with GitHub'));
    expect(signIns, 1);
    await show(tester, SyncState.syncing);
    expect(find.text('Sync now'), findsNothing);
    await show(tester, SyncState.synced, onSync: () => syncs++);
    await tester.tap(find.text('Sync now'));
    expect(syncs, 1);
    await show(tester, SyncState.problem, onSync: () => syncs++, onSignIn: () => signIns++);
    expect(find.text('GitHub read failed (500).'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    await tester.tap(find.text('Sign in again'));
    expect((syncs, signIns), (2, 2));
    await show(tester, SyncState.problem, connected: false);
    expect(find.text('Try again'), findsNothing);
    expect(find.text('Sign in with GitHub'), findsOneWidget);
    await show(tester, SyncState.signedOut, connected: false, configured: false);
    expect(find.text('Sign in with GitHub'), findsNothing);
  });
  testWidgets('the ring beside the logo turns while syncing and then becomes the result', (tester) async {
    Widget badge(bool turning) => MaterialApp(home: SyncBadge(turning: turning, color: Colors.blue, child: const Icon(Icons.check_circle)));
    await tester.pumpWidget(badge(true));
    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.hasRunningAnimations, isTrue);
    expect(find.byIcon(Icons.check_circle), findsNothing);
    // A quick sync still shows its whole turn.
    await tester.pumpWidget(badge(false));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byIcon(Icons.check_circle), findsNothing);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse);
  });
}

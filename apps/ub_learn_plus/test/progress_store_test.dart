import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ub_content/ub_content.dart';
import 'package:ub_learn_plus/progress_store.dart';
import 'package:ub_learn_plus/github_progress.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    ProgressStore.useMemory();
  });

  test('progress is held only in the session until it is restored from GitHub', () async {
    final store = await ProgressStore.open();
    await store.markStarted(bwl);
    await store.savePosition(bwl, .5);
    await store.saveBest(bwl, 1, 7);
    await store.saveBest(bwl, null, 15);
    await store.saveRunning(vwl, 3, 'open attempt');
    final cloud = progressSnapshot(store);
    ProgressStore.useMemory();
    final again = await ProgressStore.open();
    expect(again.started(bwl), isFalse);
    expect(again.position(bwl), isNull);
    expect(again.best(bwl, 1), isNull);
    await mergeProgress(again, cloud);
    expect((again.started(bwl), again.read(bwl), again.position(bwl)), (true, false, .5));
    expect((again.best(bwl, 1), again.best(bwl, null)), (7, 15));
    expect(again.running(vwl, 3), 'open attempt');
  });

  test('legacy progress is read without making any new persistent writes', () async {
    SharedPreferences.setMockInitialValues({readerProgressKey: .75, startedKeyFor(formalLogic): true,
      completedKeyFor(formalLogic): true, bestKeyFor(formalLogic, 11): 8, runningKeyFor(formalLogic, null): 'attempt'});
    final store = await ProgressStore.open();
    expect((store.position(mathematik1), store.started(mathematik1)), (.75, false));
    expect((store.started(formalLogic), store.read(formalLogic)), (true, true));
    expect((store.best(formalLogic, 11), store.running(formalLogic, null)), (8, 'attempt'));
    await store.savePosition(mathematik1, .8);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getDouble(readerProgressKey), .75);
  });
}

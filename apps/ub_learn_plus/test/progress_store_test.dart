import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:ub_content/ub_content.dart';
import 'package:ub_learn_plus/progress_store.dart';

void main() {
  late Directory folder;
  Future<ProgressStore> open() => ProgressStore.openAt('${folder.path}/progress.db');
  setUp(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    folder = Directory.systemTemp.createTempSync('ub_read');
  });
  tearDown(() => folder.deleteSync(recursive: true));

  test('reading, sheet tests and the final test are still there after a restart', () async {
    SharedPreferences.setMockInitialValues({});
    final store = await open();
    await store.markStarted(bwl);
    await store.savePosition(bwl, .25);
    await store.savePosition(bwl, .5);
    await store.saveBest(bwl, 1, 7);
    await store.saveRunning(bwl, 1, 'attempt');
    await store.saveRunning(bwl, 1, null);
    await store.saveBest(bwl, null, 15);
    await store.saveRunning(vwl, 3, 'open attempt');
    await store.close();
    final again = await open();
    expect((again.started(bwl), again.read(bwl), again.position(bwl)), (true, false, .5));
    expect((again.best(bwl, 1), again.running(bwl, 1), again.best(bwl, null)), (7, null, 15));
    expect((again.best(vwl, 3), again.running(vwl, 3)), (null, 'open attempt'));
    expect(again.position(vwl), isNull);
    await again.close();
  });
  test('a new database takes over the progress stored before', () async {
    SharedPreferences.setMockInitialValues({readerProgressKey: .75, startedKeyFor(formalLogic): true,
      completedKeyFor(formalLogic): true, bestKeyFor(formalLogic, 11): 8, runningKeyFor(formalLogic, null): 'attempt'});
    final store = await open();
    expect((store.position(mathematik1), store.started(mathematik1)), (.75, false));
    expect((store.started(formalLogic), store.read(formalLogic)), (true, true));
    expect((store.best(formalLogic, 11), store.running(formalLogic, null)), (8, 'attempt'));
    await store.savePosition(mathematik1, .8);
    await store.close();
    // Only once: the old values do not come back.
    final again = await open();
    expect(again.position(mathematik1), .8);
    await again.close();
  });
}

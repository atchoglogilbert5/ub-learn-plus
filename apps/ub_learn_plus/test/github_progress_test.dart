import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ub_content/ub_content.dart';
import 'package:ub_learn_plus/github_progress.dart';
import 'package:ub_learn_plus/progress.dart';
import 'package:ub_learn_plus/progress_store.dart';
import 'package:ub_learn_plus/unclear.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    ProgressStore.useMemory();
  });

  test('GitHub snapshots contain progress, best scores and the four-state status', () async {
    final store = await ProgressStore.open();
    await store.markStarted(bwl);
    await store.savePosition(bwl, .25);
    await store.saveBest(bwl, 1, 7);
    await store.saveBest(bwl, null, 15);
    final snapshot = progressSnapshot(store);
    final rows = snapshot['courses'] as Json;
    expect(rows[bwl.id]['status'], 'active');
    expect(rows[bwl.id]['reading']['position'], .25);
    expect(rows[bwl.id]['tests']['1'], 7);
    expect(rows[bwl.id]['finalTest'], 15);
    expect(rows[vwl.id]['status'], 'can_do');
    expect(rows.values.any((row) => row['status'] == 'upcoming'), isTrue);
    ProgressStore.useMemory();
    final restored = await ProgressStore.open();
    await mergeProgress(restored, snapshot);
    expect(restored.started(bwl), isTrue);
    expect(restored.position(bwl), .25);
    expect(restored.best(bwl, 1), 7);
    expect(restored.best(bwl, null), 15);
    await restored.saveBest(bwl, 1, 8);
    await mergeProgress(restored, snapshot);
    expect(restored.best(bwl, 1), 8);
    expect(restored.started(vwl), isFalse);
  });

  test('reading from before the reset is ignored, and everything else is kept', () async {
    final store = await ProgressStore.open();
    await store.markStarted(bwl);
    await store.savePosition(bwl, .25);
    await store.markRead(bwl);
    await store.saveBest(bwl, 1, 7);
    await store.saveUnclear(bwl, '1.1:title', const [[0, 1]], 'Title');
    await store.savePoints(points: 5, total: 9, days: {'2026-12-31': 5});
    await store.addUse(DateTime(2026, 12, 31, 10), DateTime(2026, 12, 31, 10, 20), 'bwl');
    final now = jsonDecode(jsonEncode(progressSnapshot(store))) as Json, old = jsonDecode(jsonEncode(now)) as Json;
    (old['courses'][bwl.id]['reading'] as Json).remove('reset');
    for (final (file, position, read) in [(old, null, false), (now, .25, true)]) {
      SharedPreferences.setMockInitialValues({});
      ProgressStore.useMemory();
      final phone = await ProgressStore.open();
      await mergeProgress(phone, file);
      expect((phone.position(bwl), phone.read(bwl)), (position, read));
      expect((phone.started(bwl), phone.best(bwl, 1), phone.unclear(bwl).length, phone.points.value.points, phone.usage.value.length), (true, 7, 1, 5, 1));
      // What the phone writes counts from now on.
      expect(progressSnapshot(phone, previous: file)['courses'][bwl.id]['reading']['reset'], readingReset);
    }
  });

  test('what is not clear is synchronized, and so is undoing it', () async {
    final phone = await ProgressStore.open();
    await phone.saveUnclear(mathematik1, '1.1:title', const [[0, 1]], 'Title');
    await phone.saveUnclear(mathematik1, '1.1:g0', const [[2, 5]], 'abc');
    final first = jsonDecode(jsonEncode(progressSnapshot(phone))) as Json;
    SharedPreferences.setMockInitialValues({});
    ProgressStore.useMemory();
    final tablet = await ProgressStore.open();
    expect(tablet.unclear(mathematik1), isEmpty);
    await mergeProgress(tablet, first);
    expect(tablet.unclear(mathematik1)['1.1:g0']!.ranges, [[2, 5]]);
    expect(jsonEncode(progressSnapshot(tablet)), jsonEncode(first));
    // A clear concept comes back too, and with it the progress.
    await tablet.saveUnclear(mathematik1, clearId('1.2:gh1'), const [[0, 1]], 'Implication');
    await mergeProgress(phone, jsonDecode(jsonEncode(progressSnapshot(tablet, previous: first))) as Json);
    expect(courseShare(phone, scripts['mathematik_1']!), 1 / conceptsOf(scripts['mathematik_1']!).length);
    await tablet.saveUnclear(mathematik1, '1.1:g0', const [], 'abc');
    await mergeProgress(phone, jsonDecode(jsonEncode(progressSnapshot(tablet, previous: first))) as Json);
    expect(phone.unclear(mathematik1)['1.1:g0']!.ranges, isEmpty);
    // The older file does not bring the mark back.
    await mergeProgress(phone, first);
    expect(phone.unclear(mathematik1)['1.1:g0']!.ranges, isEmpty);
    expect(phone.unclear(mathematik1)['1.1:title']!.ranges, [[0, 1]]);
    // It is also kept without GitHub.
    ProgressStore.useMemory();
    expect((await ProgressStore.open()).unclear(mathematik1)['1.1:title']!.text, 'Title');
    final broken = jsonDecode(jsonEncode(first)) as Json;
    broken['courses'][mathematik1.id]['unclear'] = {'1.1:g0': {'ranges': [[5, 2]], 'text': '', 'updatedAt': 1}};
    await expectLater(mergeProgress(phone, broken), throwsFormatException);
  });

  test('marks of a former version are kept', () async {
    SharedPreferences.setMockInitialValues({'reader.unclear.v3': '{"1.1:g0":[[2,5]]}'});
    ProgressStore.useMemory();
    expect((await ProgressStore.open()).unclear(mathematik1)['1.1:g0']!.ranges, [[2, 5]]);
  });

  test('GitHub refuses to publish to a public repository', () async {
    final store = await ProgressStore.open();
    var count = 0;
    final client = MockClient((req) async {
      count++;
      expect(req.method, 'GET');
      return http.Response('{"private":false}', 200);
    });
    await expectLater(GithubProgressApi('fake', client).sync(store), throwsStateError);
    expect(count, 1);
  });

  test('GitHub sync writes a private JSON file and skips unchanged data', () async {
    final store = await ProgressStore.open();
    await store.markStarted(bwl);
    await store.savePosition(bwl, .2);
    String? content;
    var writes = 0;
    final client = MockClient((req) async {
      if (!req.url.path.contains('/contents/')) return http.Response('{"private":true}', 200);
      expect(req.url.path, endsWith('/$progressFile'));
      if (req.method == 'GET') {
        return content == null ? http.Response('{}', 404) :
          http.Response(jsonEncode({'content': content, 'sha': 'abc'}), 200);
      }
      final body = jsonDecode(req.body) as Json;
      content = body['content'] as String;
      writes++;
      return http.Response('{}', 201);
    });
    final api = GithubProgressApi('fake', client);
    await api.sync(store);
    final cloud = jsonDecode(utf8.decode(base64Decode(content!))) as Json;
    expect(cloud['courses'][bwl.id]['reading']['position'], .2);
    final steps = <double>[];
    await api.sync(store, onProgress: steps.add);
    expect(writes, 1);
    // The cover shows how far it is.
    expect(steps, [.4, .7]);
  });
}

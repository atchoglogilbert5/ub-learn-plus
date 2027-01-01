import 'github_browser.dart';
import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:ub_content/ub_content.dart';
import 'extras.dart';
import 'github_oauth.dart';
import 'performance.dart';
import 'points.dart';
import 'progress.dart';
import 'progress_store.dart';
import 'status.dart';
import 'unclear.dart';
import 'usage.dart';

typedef Json = Map<String, dynamic>;

/// The private data repository is separate from the public application source.
const progressRepository = 'atchoglogilbert5/ub-learn-plus-progress';
const progressFile = 'learn-plus-progress.json';
/// Raising this sets the reading of all courses back to the beginning: what was stored under a smaller number is ignored.
const readingReset = 1;

String _cloudStatus(CourseStatus status) => switch (status) {
  CourseStatus.active => 'active',
  CourseStatus.ready => 'can_do',
  CourseStatus.completed => 'completed',
  CourseStatus.notReady => 'upcoming',
};

Json progressSnapshot(ProgressStore store, {Json? previous}) {
  final entries = <String, dynamic>{...(previous?['courses'] as Json? ?? {})};
  for (final course in courses) {
    final script = scripts[course.id];
    final old = entries[course.id] as Json?;
    entries[course.id] = {
      ...?old,
      'status': _cloudStatus(statusOf(course, store)),
      'started': store.started(course),
      'reading': {
        'position': store.position(course),
        'updatedAt': store.positionUpdated(course),
        'completed': store.read(course),
        'reset': readingReset,
      },
      'tests': {
        ...(old?['tests'] as Json? ?? {}),
        if (script != null)
          for (var i = 0; i < script.sheets.length; i++)
            '${script.numberOf(i)}': store.best(course, script.numberOf(i)),
      },
      'finalTest': store.best(course, null),
      'attempts': {
        ...(old?['attempts'] as Json? ?? {}),
        if (script != null)
          for (var i = 0; i < script.sheets.length; i++)
            '${script.numberOf(i)}': {
              'data': store.running(course, script.numberOf(i)),
              'updatedAt': store.runningUpdated(course, script.numberOf(i)),
            },
        'final': {'data': store.running(course, null), 'updatedAt': store.runningUpdated(course, null)},
      },
      'results': {
        ...(old?['results'] as Json? ?? {}),
        for (final section in [if (script != null) for (var i = 0; i < script.sheets.length; i++) script.numberOf(i), null])
          '${section ?? 'final'}': {'data': store.result(course, section), 'updatedAt': store.resultUpdated(course, section)},
      },
      if (store.unclear(course) case final marks when marks.isNotEmpty) 'unclear': unclearToJson(marks),
      if (store.extras(course) case final extras when extras.isNotEmpty) 'extras': extrasToJson(extras),
    };
  }
  return {'version': 1, 'courses': entries, 'points': pointsToJson(store.points.value),
    if (store.usage.value.isNotEmpty) 'usage': usageToJson(store.usage.value),
    if (store.performance.value case final own when own.since > 0 || own.answers.isNotEmpty || own.doing.isNotEmpty) 'performance': performanceToJson(own)};
}

/// Only well-formed data is applied. A malformed remote file is never overwritten.
Future<void> mergeProgress(ProgressStore store, Json cloud) async {
  if (cloud['version'] != 1 || cloud['courses'] is! Json) {
    throw const FormatException('Unsupported progress data');
  }
  final rows = cloud['courses'] as Json;
  // A file from before the points has none.
  final points = cloud['points'] == null ? null : pointsFromJson(cloud['points']);
  final usage = cloud['usage'] == null ? null : usageFromJson(cloud['usage']);
  final performance = cloud['performance'] == null ? null : performanceFromJson(cloud['performance']);
  for (final course in courses) {
    final row = rows[course.id];
    if (row == null) continue;
    if (row is! Json || row['started'] is! bool || row['reading'] is! Json ||
        row['tests'] is! Json) throw const FormatException('Invalid course data');
    final read = row['reading'] as Json;
    final position = read['position'];
    if ((position != null && (position is! num || !position.isFinite || position < 0 || position > 1)) ||
        read['updatedAt'] is! int || read['completed'] is! bool) {
      throw const FormatException('Invalid reading data');
    }
    for (final value in (row['tests'] as Json).values) {
      if (value != null && (value is! int || value < 0 || value > storedSection)) {
        throw const FormatException('Invalid sheet score');
      }
    }
    for (final tests in [row['attempts'], row['results']]) {
      if (tests == null) continue;
      if (tests is! Json) throw const FormatException('Invalid attempts');
      for (final test in tests.values) {
        if (test is! Json || (test['data'] != null && test['data'] is! String) || test['updatedAt'] is! int) {
          throw const FormatException('Invalid running test or result');
        }
      }
    }
    if (row['unclear'] case final marks?) {
      if (marks is! Json) throw const FormatException('Invalid marks');
      unclearFromJson(marks);
    }
    if (row['extras'] case final extras?) extrasFromJson(extras);
    final score = row['finalTest'];
    if (score != null && (score is! int || score < 0 || score > storedFinal)) {
      throw const FormatException('Invalid final score');
    }
  }
  if (points != null) await store.mergePoints(points);
  if (usage != null) await store.mergeUse(usage);
  if (performance != null) await store.mergePerformance(performance);
  for (final course in courses) {
    final row = rows[course.id] as Json?;
    if (row == null) continue;
    final read = row['reading'] as Json;
    final counts = read['reset'] == readingReset;
    await store.mergeReading(course, position: counts ? (read['position'] as num?)?.toDouble() : null,
      updated: read['updatedAt'] as int, started: row['started'] as bool,
      read: counts && read['completed'] as bool);
    if (row['unclear'] case final marks?) await store.mergeUnclear(course, unclearFromJson(marks));
    if (row['extras'] case final extras?) await store.mergeExtras(course, extrasFromJson(extras));
    final script = scripts[course.id];
    if (script != null) {
      for (var i = 0; i < script.sheets.length; i++) {
        final section = script.numberOf(i);
        final score = (row['tests'] as Json)['$section'] as int?;
        if (score != null) await store.mergeBest(course, section, score);
      }
    }
    if (row['finalTest'] case final int score) await store.mergeBest(course, null, score);
    for (final (tests, merge) in [(row['attempts'], store.mergeRunning), (row['results'], store.mergeResult)]) {
      for (final MapEntry(:key, :value) in (tests as Json? ?? {}).entries) {
        final section = key == 'final' ? null : int.tryParse(key);
        if (key != 'final' && (section == null || script == null ||
            !List.generate(script.sheets.length, script.numberOf).contains(section))) continue;
        await merge(course, section, (value as Json)['data'] as String?, value['updatedAt'] as int);
      }
    }
  }
}

class GithubProgressApi {
  GithubProgressApi(this.token, this.client);
  final String token;
  final http.Client client;
  static const _repoPath = '/repos/$progressRepository';
  static const _filePath = '$_repoPath/contents/$progressFile';

  Future<http.Response> _request(String path, {Json? body}) async {
    final request = http.Request(body == null ? 'GET' : 'PUT', Uri.https('api.github.com', path))
      ..followRedirects = false
      ..headers.addAll({
        'Authorization': 'Bearer $token',
        'Accept': 'application/vnd.github+json',
        'X-GitHub-Api-Version': '2022-11-28',
        'Content-Type': 'application/json',
        'User-Agent': 'UB-Learn-Plus',
      });
    if (body != null) request.body = jsonEncode(body);
    return http.Response.fromStream(await client.send(request).timeout(const Duration(seconds: 20)))
      .timeout(const Duration(seconds: 20));
  }

  Json _decode(http.Response response) => jsonDecode(utf8.decode(response.bodyBytes)) as Json;

  /// Every answer of GitHub is a step. [onProgress] gets how much is done then, from 0 to 1.
  Future<void> sync(ProgressStore store, {void Function(double done)? onProgress}) async {
    final repo = await _request(_repoPath);
    if (repo.statusCode != 200 || _decode(repo)['private'] != true) {
      throw StateError('Private Learn Plus progress repository unavailable. Check the GitHub App installation and repository privacy.');
    }
    onProgress?.call(.4);
    for (var attempt = 0; attempt < 4; attempt++) {
      final result = await _request(_filePath);
      final exists = result.statusCode == 200;
      if (!exists && result.statusCode != 404) throw StateError('GitHub read failed (${result.statusCode}).');
      onProgress?.call(.7);
      final file = exists ? _decode(result) : null;
      final cloud = file == null ? null : jsonDecode(utf8.decode(base64Decode(
        (file['content'] as String).replaceAll(RegExp(r'\s'), '')))) as Json;
      if (cloud != null) await mergeProgress(store, cloud);
      final desired = progressSnapshot(store, previous: cloud);
      if (cloud != null && jsonEncode(cloud) == jsonEncode(desired)) return;
      final write = await _request(_filePath, body: {
        'message': 'Sync Copilot progress',
        'content': base64Encode(utf8.encode('${const JsonEncoder.withIndent("  ").convert(desired)}\n')),
        if (file != null) 'sha': file['sha'],
      });
      if (write.statusCode == 200 || write.statusCode == 201) return;
      if (write.statusCode != 409 && write.statusCode != 422) {
        throw StateError('GitHub write failed (${write.statusCode}).');
      }
      await Future<void>.delayed(Duration(milliseconds: 300 * (attempt + 1)));
    }
    throw StateError('GitHub progress changed elsewhere. Retrying shortly.');
  }
}

/// What the GitHub button and popup show.
enum SyncState { signedOut, syncing, synced, problem }

/// Whether the cover behind the page still fills up. Until then the GitHub button does not show the result, so both end together.
final coverFilling = ValueNotifier<bool>(false);

/// Remote-only persistence; the session remains readable while offline.
class GithubProgressSync {
  GithubProgressSync._();
  // Tests put their own synchronization here.
  static GithubProgressSync instance = GithubProgressSync._();
  static const _storage = FlutterSecureStorage();
  static const _sessionKey = 'learn_plus_github_oauth_session';
  final status = ValueNotifier<String>('Not connected');
  final state = ValueNotifier<SyncState>(SyncState.signedOut);
  final revision = ValueNotifier<int>(0);
  ProgressStore? _store;
  GithubOAuthSession? _session;
  Timer? _timer;
  bool _pending = false;
  /// Whether the running synchronization belongs to the start of the app.
  bool starting = false;
  /// How much of the running synchronization is done, from 0 to 1.
  double progress = 0;
  Future<void>? _initialization;
  Future<bool>? _running;
  bool get connected => _session != null;
  bool get configured => buildGithubClientId.isNotEmpty;

  Future<void> initialize(ProgressStore store) => !store.live ? Future<void>.value() : (_initialization ??= _initialize(store));

  Future<void> _initialize(ProgressStore store) async {
    _store = store;
    store.onChanged = schedule;
    try {
      final saved = await _storage.read(key: _sessionKey);
      if (saved != null && configured) {
        final session = GithubOAuthSession.fromJson(jsonDecode(saved) as Json);
        if (session.clientId == buildGithubClientId) {
          _session = session;
          starting = true;
          await syncNow();
        }
      }
      if (!configured) status.value = 'GitHub sign-in is not configured in this build';
    } catch (_) {
      _fail('GitHub connection unavailable');
    }
    Timer.periodic(const Duration(minutes: 2), (_) => unawaited(syncNow()));
  }

  void _fail(String message) {
    status.value = message;
    state.value = SyncState.problem;
  }

  void schedule() {
    if (!connected) return;
    _pending = true;
    _timer ??= Timer(const Duration(seconds: 8), () {
      _timer = null;
      unawaited(syncNow());
    });
  }

  Future<bool> connect(GithubOAuthSession session) async {
    if (_running != null || _store == null || !configured ||
        session.clientId != buildGithubClientId) return false;
    final previous = _session;
    _session = session;
    final success = await syncNow();
    if (success) {
      try {
        await _storage.write(key: _sessionKey, value: jsonEncode(_session!.toJson()));
      } catch (_) {
        _session = previous;
        _fail('Could not save your GitHub session securely');
        return false;
      }
    } else {
      _session = previous;
    }
    return success;
  }

  Future<bool> syncNow() {
    if (_running case final running?) return running;
    final session = _session, store = _store;
    if (session == null || store == null) return Future.value(false);
    return _running = _performSync(session, store);
  }

  Future<bool> _performSync(GithubOAuthSession session, ProgressStore store) async {
    _pending = false;
    progress = 0;
    status.value = 'Syncing…';
    state.value = SyncState.syncing;
    final client = http.Client();
    try {
      if (session.needsRefresh) {
        session = session.browser ? await BrowserAuth(client).refresh(session) : await GithubDeviceAuth(client).refresh(session);
        await _storage.write(key: _sessionKey, value: jsonEncode(session.toJson()));
        _session = session;
        progress = .2;
      }
      await GithubProgressApi(session.accessToken, client).sync(store, onProgress: (done) => progress = done);
      await store.finishLegacyMigration();
      progress = 1;
      status.value = 'Synced with GitHub';
      state.value = SyncState.synced;
      revision.value++;
      return true;
    } on GithubAuthException catch (error) {
      _fail(error.message);
      return false;
    } on StateError catch (error) {
      _fail(error.message);
      return false;
    } catch (_) {
      _fail('GitHub could not be reached.');
      return false;
    } finally {
      client.close();
      _running = null;
      starting = false;
      if (_pending) schedule();
    }
  }
}

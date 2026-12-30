import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:ub_content/ub_content.dart';
import 'progress.dart';
import 'progress_store.dart';
import 'status.dart';

typedef Json = Map<String, dynamic>;

/// The private data repository is separate from the public application source.
const progressRepository = 'atchoglogilbert5/ub-sololearn-progress';
const progressFile = 'learn-plus-progress.json';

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
      },
      'tests': {
        ...(old?['tests'] as Json? ?? {}),
        if (script != null)
          for (var i = 0; i < script.sheets.length; i++)
            '${script.numberOf(i)}': store.best(course, script.numberOf(i)),
      },
      'finalTest': store.best(course, null),
    };
  }
  return {'version': 1, 'courses': entries};
}

/// Only well-formed data is applied. A malformed remote file is never overwritten.
Future<void> mergeProgress(ProgressStore store, Json cloud) async {
  if (cloud['version'] != 1 || cloud['courses'] is! Json) {
    throw const FormatException('Unsupported progress data');
  }
  final rows = cloud['courses'] as Json;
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
      if (value != null && (value is! int || value < 0 || value > TestRules.sheet.count)) {
        throw const FormatException('Invalid sheet score');
      }
    }
    final score = row['finalTest'];
    if (score != null && (score is! int || score < 0 || score > TestRules.last.count)) {
      throw const FormatException('Invalid final score');
    }
  }
  for (final course in courses) {
    final row = rows[course.id] as Json?;
    if (row == null) continue;
    final read = row['reading'] as Json;
    await store.mergeReading(course, position: (read['position'] as num?)?.toDouble(),
      updated: read['updatedAt'] as int, started: row['started'] as bool,
      read: read['completed'] as bool);
    final script = scripts[course.id];
    if (script != null) {
      for (var i = 0; i < script.sheets.length; i++) {
        final section = script.numberOf(i);
        final score = (row['tests'] as Json)['$section'] as int?;
        if (score != null) await store.mergeBest(course, section, score);
      }
    }
    if (row['finalTest'] case final int score) await store.mergeBest(course, null, score);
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

  Future<void> sync(ProgressStore store) async {
    final repo = await _request(_repoPath);
    if (repo.statusCode != 200 || _decode(repo)['private'] != true) {
      throw StateError('Private progress repository unavailable. Check your token and repository privacy.');
    }
    for (var attempt = 0; attempt < 4; attempt++) {
      final result = await _request(_filePath);
      final exists = result.statusCode == 200;
      if (!exists && result.statusCode != 404) throw StateError('GitHub read failed (${result.statusCode}).');
      final file = exists ? _decode(result) : null;
      final cloud = file == null ? null : jsonDecode(utf8.decode(base64Decode(
        (file['content'] as String).replaceAll(RegExp(r'\s'), '')))) as Json;
      if (cloud != null) await mergeProgress(store, cloud);
      final desired = progressSnapshot(store, previous: cloud);
      if (cloud != null && jsonEncode(cloud) == jsonEncode(desired)) return;
      final write = await _request(_filePath, body: {
        'message': 'Sync UB Learn Plus progress',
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

/// Offline-first: the SQLite database remains usable without the internet.
class GithubProgressSync {
  GithubProgressSync._();
  static final instance = GithubProgressSync._();
  static const _storage = FlutterSecureStorage();
  static const _tokenKey = 'learn_plus_progress_token';
  final status = ValueNotifier<String>('Not connected');
  final revision = ValueNotifier<int>(0);
  ProgressStore? _store;
  String? _token;
  Timer? _timer;
  bool _busy = false, _pending = false, _initialized = false;
  bool get connected => _token != null;

  Future<void> initialize(ProgressStore store) async {
    if (!store.persistent || _initialized) return;
    _initialized = true;
    _store = store;
    store.onChanged = schedule;
    try {
      _token = await _storage.read(key: _tokenKey);
      if (connected) await syncNow();
    } catch (_) {
      status.value = 'GitHub connection unavailable';
    }
    Timer.periodic(const Duration(minutes: 2), (_) => unawaited(syncNow()));
  }

  void schedule() {
    if (!connected) return;
    _pending = true;
    _timer ??= Timer(const Duration(seconds: 8), () {
      _timer = null;
      unawaited(syncNow());
    });
  }

  Future<bool> connect(String token) async {
    if (_busy || _store == null || token.trim().isEmpty) return false;
    final previous = _token;
    _token = token.trim();
    final success = await syncNow();
    if (success) {
      try {
        await _storage.write(key: _tokenKey, value: _token);
      } catch (_) {
        _token = previous;
        status.value = 'Could not save credentials securely';
        return false;
      }
    } else {
      _token = previous;
    }
    return success;
  }

  Future<bool> syncNow() async {
    final token = _token, store = _store;
    if (token == null || store == null) return false;
    if (_busy) { _pending = true; return false; }
    _busy = true;
    _pending = false;
    status.value = 'Syncing…';
    final client = http.Client();
    try {
      await GithubProgressApi(token, client).sync(store);
      status.value = 'Synced with GitHub';
      revision.value++;
      return true;
    } catch (_) {
      status.value = 'Sync pending — check internet or GitHub token';
      return false;
    } finally {
      client.close();
      _busy = false;
      if (_pending) schedule();
    }
  }
}

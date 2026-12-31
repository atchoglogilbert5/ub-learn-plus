import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:ub_content/ub_content.dart';
import 'points.dart';
import 'unclear.dart';
import 'usage.dart';

typedef _Reading = ({double? position, bool started, bool read, int positionUpdated});
// A running test, or the result of the last one, and when it was changed.
typedef _Dated = ({String? data, int updated});
typedef _Test = ({int? best, _Dated running, _Dated result});
const _Dated _never = (data: null, updated: 0);

/// A session-only view of the GitHub data. No new progress is written to SQLite
/// or preferences, only the points and the marks of what is not clear. The former local database is read once for a safe migration.
class ProgressStore {
  ProgressStore._(this.live);
  final bool live;
  final _reading = <String, _Reading>{};
  final _tests = <(String, int), _Test>{};
  // What is not clear, by course and block. A copy on the phone also keeps it without a connection to GitHub.
  final _unclear = <String, Map<String, Unclear>>{};
  final unclearRevision = ValueNotifier<int>(0);
  final _points = ValueNotifier<Points>(noPoints);
  ValueListenable<Points> get points => _points;
  // How long the app was used, by day and device.
  final _usage = ValueNotifier<Usage>(const {});
  ValueListenable<Usage> get usage => _usage;
  late final String _device;
  String? _legacyPath;
  bool _migrationFinished = false;
  void Function()? onChanged;

  static Future<ProgressStore>? _opened;
  static bool _inMemory = false;
  static Future<ProgressStore> open() => _opened ??= _open();
  static void useMemory() {
    _inMemory = true;
    _opened = null;
  }

  static Future<ProgressStore> _open() async {
    final store = ProgressStore._(!_inMemory);
    final old = await _fromPreferences();
    store._load(old.reading, old.tests);
    final prefs = await SharedPreferences.getInstance();
    for (final script in scripts.values) {
      try {
        store._unclear[script.course.id] = withConcepts(script, unclearFromJson(jsonDecode(prefs.getString(marksKeyFor(script.course)) ?? '{}')));
      } catch (_) { /* A damaged copy is no reason to stay closed. */ }
    }
    try {
      if (prefs.getString(pointsKey) case final saved?) store._points.value = pointsFromJson(jsonDecode(saved));
    } catch (_) { /* The same holds for the points. */ }
    try {
      if (prefs.getString(usageKey) case final saved?) store._usage.value = usageFromJson(jsonDecode(saved));
    } catch (_) { /* And for the time. */ }
    var device = prefs.getString(deviceKey);
    if (device == null) await prefs.setString(deviceKey, device = math.Random().nextInt(1 << 32).toRadixString(36));
    store._device = device;
    if (!_inMemory) {
      final path = '${await getDatabasesPath()}/progress.db';
      if (await databaseExists(path)) {
        final db = await openDatabase(path, readOnly: true);
        try {
          store._load(await db.query('reading'), await db.query('tests'));
          store._legacyPath = path;
        } finally {
          await db.close();
        }
      }
    }
    return store;
  }

  void _load(List<Map<String, Object?>> reading, List<Map<String, Object?>> tests) {
    for (final row in reading) {
      _reading[row['course']! as String] = (position: (row['position'] as num?)?.toDouble(),
        started: row['started'] == 1, read: row['read'] == 1, positionUpdated: row['position_updated'] as int? ?? 0);
    }
    for (final row in tests) {
      _tests[(row['course']! as String, row['section']! as int)] =
        (best: row['best'] as int?, running: (data: row['running'] as String?, updated: 0), result: _never);
    }
  }

  /// Called only after the actual GitHub write/read has succeeded.
  Future<void> finishLegacyMigration() async {
    if (!live || _migrationFinished) return;
    if (_legacyPath case final path?) await deleteDatabase(path);
    _legacyPath = null;
    final prefs = await SharedPreferences.getInstance();
    for (final script in scripts.values) {
      final course = script.course;
      await prefs.remove(progressKeyFor(course));
      await prefs.remove(startedKeyFor(course));
      await prefs.remove(completedKeyFor(course));
      for (final section in [for (var i = 0; i < script.sheets.length; i++) script.numberOf(i), null]) {
        await prefs.remove(bestKeyFor(course, section));
        await prefs.remove(runningKeyFor(course, section));
      }
    }
    _migrationFinished = true;
  }

  double? position(Course course) => _reading[course.id]?.position;
  bool started(Course course) => _reading[course.id]?.started ?? false;
  bool read(Course course) => _reading[course.id]?.read ?? false;
  _Test _test(Course course, int? section) => _tests[(course.id, section ?? 0)] ?? (best: null, running: _never, result: _never);
  int? best(Course course, int? section) => _test(course, section).best;
  String? running(Course course, int? section) => _test(course, section).running.data;
  int runningUpdated(Course course, int? section) => _test(course, section).running.updated;
  /// How each exercise went in the last test that ended.
  String? result(Course course, int? section) => _test(course, section).result.data;
  int resultUpdated(Course course, int? section) => _test(course, section).result.updated;
  int positionUpdated(Course course) => _reading[course.id]?.positionUpdated ?? 0;
  int _nextTime(int previous) {
    final now = DateTime.now().millisecondsSinceEpoch;
    return now > previous ? now : previous + 1;
  }

  Future<void> savePosition(Course course, double position) => _saveReading(course, position: position);
  Future<void> markStarted(Course course) => _saveReading(course, started: true);
  Future<void> markRead(Course course) => _saveReading(course, read: true);
  Future<void> _saveReading(Course course, {double? position, bool? started, bool? read, int? positionUpdated, bool notify = true}) async {
    final old = _reading[course.id];
    final row = (position: position ?? this.position(course), started: started ?? this.started(course),
      read: read ?? this.read(course), positionUpdated: positionUpdated ??
        (position != null && position != old?.position ? _nextTime(old?.positionUpdated ?? 0) : old?.positionUpdated ?? 0));
    if (old == row) return;
    _reading[course.id] = row;
    if (notify) onChanged?.call();
  }
  _Dated _changed(_Dated old, String? data) => data == old.data ? old : (data: data, updated: _nextTime(old.updated));
  Future<void> saveBest(Course course, int? section, int score) {
    final (best: _, :running, :result) = _test(course, section);
    return _saveTest(course, section, (best: score, running: running, result: result));
  }
  Future<void> saveRunning(Course course, int? section, String? attempt) {
    final (:best, :running, :result) = _test(course, section);
    return _saveTest(course, section, (best: best, running: _changed(running, attempt), result: result));
  }
  Future<void> saveResult(Course course, int? section, String data) {
    final (:best, :running, :result) = _test(course, section);
    return _saveTest(course, section, (best: best, running: running, result: _changed(result, data)));
  }
  Future<void> _saveTest(Course course, int? section, _Test row, {bool notify = true}) async {
    if (_tests[(course.id, section ?? 0)] == row) return;
    _tests[(course.id, section ?? 0)] = row;
    if (notify) onChanged?.call();
  }

  Map<String, Unclear> unclear(Course course) => _unclear[course.id] ?? const {};
  /// Empty [ranges] undo the mark.
  Future<void> saveUnclear(Course course, String id, List<List<int>> ranges, String text) async {
    final old = unclear(course)[id];
    if ('${old?.ranges ?? const []}' == '$ranges') return;
    await _setUnclear(course, {id: (ranges: ranges, text: text, updated: _nextTime(old?.updated ?? 0))});
    onChanged?.call();
  }
  Future<void> mergeUnclear(Course course, Map<String, Unclear> marks) => _setUnclear(course, {
    for (final MapEntry(:key, :value) in marks.entries) if (value.updated > (unclear(course)[key]?.updated ?? 0)) key: value,
  });
  Future<void> _setUnclear(Course course, Map<String, Unclear> changed) async {
    if (changed.isEmpty) return;
    final marks = _unclear[course.id] = withConcepts(scripts[course.id]!, {...unclear(course), ...changed});
    unclearRevision.value++;
    await (await SharedPreferences.getInstance()).setString(marksKeyFor(course), jsonEncode(unclearToJson(marks)));
  }

  Future<void> savePoints({required int points, required int total, required Map<String, int> days}) async {
    await _setPoints((points: points, total: total, days: {...days}, updated: _nextTime(_points.value.updated)));
    onChanged?.call();
  }
  /// The newer state wins as a whole.
  Future<void> mergePoints(Points remote) async {
    if (remote.updated > _points.value.updated) await _setPoints(remote);
  }
  Future<void> _setPoints(Points value) async {
    _points.value = value;
    await (await SharedPreferences.getInstance()).setString(pointsKey, jsonEncode(pointsToJson(value)));
  }

  /// The time goes to GitHub together with the next change.
  Future<void> addUse(DateTime from, DateTime to, String? course) => _setUsage(withUse(_usage.value, _device, from, to, course));
  Future<void> mergeUse(Usage remote) => _setUsage(mergeUsage(_usage.value, remote));
  Future<void> _setUsage(Usage value) async {
    _usage.value = value;
    await (await SharedPreferences.getInstance()).setString(usageKey, jsonEncode(usageToJson(value)));
  }

  Future<void> mergeReading(Course course, {required double? position,
    required int updated, required bool started, required bool read}) async {
    final useRemote = position != null &&
      (this.position(course) == null || updated > positionUpdated(course));
    await _saveReading(course, position: useRemote ? position : null,
      positionUpdated: useRemote ? updated : null,
      started: this.started(course) || started, read: this.read(course) || read, notify: false);
  }
  Future<void> mergeBest(Course course, int? section, int score) async {
    final (:best, :running, :result) = _test(course, section);
    if (score > (best ?? -1)) await _saveTest(course, section, (best: score, running: running, result: result), notify: false);
  }
  Future<void> mergeRunning(Course course, int? section, String? data, int updated) async {
    final (:best, :running, :result) = _test(course, section);
    if (updated > running.updated || (updated == 0 && data != null && running.data == null)) {
      await _saveTest(course, section, (best: best, running: (data: data, updated: updated), result: result), notify: false);
    }
  }
  Future<void> mergeResult(Course course, int? section, String? data, int updated) async {
    final (:best, :running, :result) = _test(course, section);
    if (updated > result.updated) await _saveTest(course, section, (best: best, running: running, result: (data: data, updated: updated)), notify: false);
  }
}

// The copy of the points on the phone.
const pointsKey = 'points.v1';
// The copy of the time, and a random name of this phone.
const usageKey = 'usage.v1', deviceKey = 'usage.device';
// Legacy progress keys are read only for migration to GitHub.
const readerProgressKey = 'reader.progress.v2';
// Mathematics I keeps the key from the time when it was the only course.
String progressKeyFor(Course course) => course.id == mathematik1.id ? readerProgressKey : '$readerProgressKey.${course.id}';
String marksKeyFor(Course course) => course.id == mathematik1.id ? 'reader.unclear.v3' : 'reader.unclear.v3.${course.id}';
String completedKeyFor(Course course) => 'course.completed.${course.id}';
String startedKeyFor(Course course) => 'course.started.${course.id}';
String bestKeyFor(Course course, int? section) => 'test.best.${course.id}.${section ?? 'final'}';
String runningKeyFor(Course course, int? section) => 'test.running.${course.id}.${section ?? 'final'}';

Future<({List<Map<String, Object?>> reading, List<Map<String, Object?>> tests})> _fromPreferences() async {
  final prefs = await SharedPreferences.getInstance();
  final reading = <Map<String, Object?>>[], tests = <Map<String, Object?>>[];
  for (final script in scripts.values) {
    final course = script.course;
    final position = prefs.getDouble(progressKeyFor(course));
    final started = prefs.getBool(startedKeyFor(course)) ?? false, read = prefs.getBool(completedKeyFor(course)) ?? false;
    if (position != null || started || read) {
      reading.add({'course': course.id, 'position': position, 'started': started ? 1 : 0, 'read': read ? 1 : 0});
    }
    for (final section in [for (var i = 0; i < script.sheets.length; i++) script.numberOf(i), null]) {
      final best = prefs.getInt(bestKeyFor(course, section)), running = prefs.getString(runningKeyFor(course, section));
      if (best != null || running != null) {
        tests.add({'course': course.id, 'section': section ?? 0, 'best': best, 'running': running});
      }
    }
  }
  return (reading: reading, tests: tests);
}

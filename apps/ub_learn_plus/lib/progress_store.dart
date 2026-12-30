import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:ub_content/ub_content.dart';

typedef _Reading = ({double? position, bool started, bool read, int positionUpdated});
typedef _Test = ({int? best, String? running});

/// The progress of reading, sheet tests and final tests, in an SQLite database on
/// the phone. Everything is loaded once, so reading it needs no waiting; every
/// change is written at once.
class ProgressStore {
  ProgressStore._(this._db);
  // Null in widget tests, which keep everything in memory.
  final Database? _db;
  final _reading = <String, _Reading>{};
  final _tests = <(String, int), _Test>{};
  bool get persistent => _db != null;
  void Function()? onChanged;

  static Future<ProgressStore>? _opened;
  static bool _inMemory = false;
  static Future<ProgressStore> open() => _opened ??= _inMemory ? _filled(null) : _open();
  /// For widget tests: a new store without a database.
  static void useMemory() {
    _inMemory = true;
    _opened = null;
  }

  static Future<ProgressStore> _open() async {
    try {
      return await openAt('${await getDatabasesPath()}/progress.db');
    } catch (_) {
      _opened = null; // The next call tries again.
      rethrow;
    }
  }
  static Future<ProgressStore> openAt(String path) async => _filled(await openDatabase(path, version: 2,
    onUpgrade: (db, from, to) async {
      if (from < 2) await db.execute('ALTER TABLE reading ADD COLUMN position_updated INTEGER NOT NULL DEFAULT 0');
    },
    onCreate: (db, _) async {
      await db.execute('CREATE TABLE reading (course TEXT PRIMARY KEY, position REAL, '
        'started INTEGER NOT NULL, read INTEGER NOT NULL, position_updated INTEGER NOT NULL DEFAULT 0)');
      // Section is the number of a sheet, unit or lecture, and 0 for the final test.
      await db.execute('CREATE TABLE tests (course TEXT NOT NULL, section INTEGER NOT NULL, '
        'best INTEGER, running TEXT, PRIMARY KEY (course, section))');
      final old = await _fromPreferences();
      for (final row in old.reading) { await db.insert('reading', row); }
      for (final row in old.tests) { await db.insert('tests', row); }
    }));
  static Future<ProgressStore> _filled(Database? db) async {
    final store = ProgressStore._(db);
    // Without a database, start like a new one does.
    final rows = db == null ? await _fromPreferences()
      : (reading: await db.query('reading'), tests: await db.query('tests'));
    for (final row in rows.reading) {
      store._reading[row['course']! as String] = (position: (row['position'] as num?)?.toDouble(),
        started: row['started'] == 1, read: row['read'] == 1, positionUpdated: row['position_updated'] as int? ?? 0);
    }
    for (final row in rows.tests) {
      store._tests[(row['course']! as String, row['section']! as int)] =
        (best: row['best'] as int?, running: row['running'] as String?);
    }
    return store;
  }
  Future<void> close() async => _db?.close();

  double? position(Course course) => _reading[course.id]?.position;
  bool started(Course course) => _reading[course.id]?.started ?? false;
  bool read(Course course) => _reading[course.id]?.read ?? false;
  int? best(Course course, int? section) => _tests[(course.id, section ?? 0)]?.best;
  String? running(Course course, int? section) => _tests[(course.id, section ?? 0)]?.running;

  Future<void> savePosition(Course course, double position) => _saveReading(course, position: position);
  Future<void> markStarted(Course course) => _saveReading(course, started: true);
  Future<void> markRead(Course course) => _saveReading(course, read: true);
  Future<void> _saveReading(Course course, {double? position, bool? started, bool? read, int? positionUpdated, bool notify = true}) async {
    final old = _reading[course.id];
    final row = (position: position ?? this.position(course), started: started ?? this.started(course),
      read: read ?? this.read(course), positionUpdated: positionUpdated ??
        (position != null && position != old?.position ? DateTime.now().millisecondsSinceEpoch : old?.positionUpdated ?? 0));
    if (_reading[course.id] == row) return;
    _reading[course.id] = row;
    await _db?.insert('reading', {'course': course.id, 'position': row.position,
      'started': row.started ? 1 : 0, 'read': row.read ? 1 : 0, 'position_updated': row.positionUpdated}, conflictAlgorithm: ConflictAlgorithm.replace);
    if (notify) onChanged?.call();
  }
  Future<void> saveBest(Course course, int? section, int score) =>
    _saveTest(course, section, (best: score, running: running(course, section)));
  /// Null when no attempt is running any more.
  Future<void> saveRunning(Course course, int? section, String? attempt) =>
    _saveTest(course, section, (best: best(course, section), running: attempt));
  Future<void> _saveTest(Course course, int? section, _Test row, {bool notify = true}) async {
    final old = _tests[(course.id, section ?? 0)];
    if (old == row) return;
    _tests[(course.id, section ?? 0)] = row;
    await _db?.insert('tests', {'course': course.id, 'section': section ?? 0, 'best': row.best, 'running': row.running},
      conflictAlgorithm: ConflictAlgorithm.replace);
    if (notify && old?.best != row.best) onChanged?.call();
  }

  /// Last reading position is selected by timestamp. Completion and best scores
  /// are monotonic, so offline devices cannot undo another device's achievements.
  int positionUpdated(Course course) => _reading[course.id]?.positionUpdated ?? 0;

  Future<void> mergeReading(Course course, {required double? position,
    required int updated, required bool started, required bool read}) async {
    final useRemote = position != null &&
      (this.position(course) == null || updated > positionUpdated(course));
    await _saveReading(course, position: useRemote ? position : null,
      positionUpdated: useRemote ? updated : null,
      started: this.started(course) || started, read: this.read(course) || read, notify: false);
  }

  Future<void> mergeBest(Course course, int? section, int score) async {
    if (score > (best(course, section) ?? -1)) {
      await _saveTest(course, section, (best: score, running: running(course, section)), notify: false);
    }
  }
}

// Before there was a database, progress was stored in the preferences under these
// keys. They are only read once, when the database is created.
const readerProgressKey = 'reader.progress.v2';
// Mathematics I keeps the key from the time when it was the only course.
String progressKeyFor(Course course) => course.id == mathematik1.id ? readerProgressKey : '$readerProgressKey.${course.id}';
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

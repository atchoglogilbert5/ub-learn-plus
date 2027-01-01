import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

/// How much of a limit is used, in percent.
typedef Limit = ({int percent, DateTime? resets});
/// The limits of the 5-hour window and of the week, as they were [at] this time. Null where they are not known any more.
typedef PlanUse = ({Limit? hours, Limit? week, DateTime at});
typedef AiLimits = ({PlanUse? openai, PlanUse? claude});

/// Estimate on the same quota window, only if a fresh sample was observed.
class RequestUsage {
  final int? hours, week;
  final bool local;
  const RequestUsage({this.hours, this.week, this.local = false});
  String get label => hours == null ? (week == null ? 'N/A' : '≈${week}%/wk') : '≈${hours}%';
  String get description => local ? 'Local model: no cloud quota used'
    : 'Estimated quota change (percentage points), 5h: ${hours ?? 'N/A'}, week: ${week ?? 'N/A'}. Rounded provider readings; concurrent requests may contribute.';
}
RequestUsage requestUsage(PlanUse? before, PlanUse? after) {
  if (before == null || after == null || !after.at.isAfter(before.at)) return const RequestUsage();
  int? delta(Limit? a, Limit? b) {
    if (a == null || b == null || a.resets == null || a.resets != b.resets || b.percent < a.percent) return null;
    return b.percent - a.percent;
  }
  return RequestUsage(hours: delta(before.hours, after.hours), week: delta(before.week, after.week));
}

/// Reads the limits from what Codex and the Claude app already store on this computer. No tokens are read, and nothing is sent.
/// Neither file is an official interface, so anything unknown is shown as not known and never guessed.
class AiUsage {
  static Future<AiLimits> Function() read = _read;
  /// When Codex last said that its limit is reached. That is newer than its logs, and it counts for an hour.
  static DateTime? reached;
  static Future<AiLimits> _read() async {
    final (:openai, :claude) = await _stored();
    final at = reached;
    if (at == null || DateTime.now().difference(at).inMinutes >= 60 || (openai?.at.isAfter(at) ?? false)) return (openai: openai, claude: claude);
    return (openai: (hours: (percent: 100, resets: null), week: openai?.week, at: at), claude: claude);
  }
  static Future<AiLimits> _stored() async {
    if (!Platform.isWindows) return (openai: null, claude: null);
    final env = Map.of(Platform.environment), now = DateTime.now();
    try { return await Isolate.run(() => (openai: _codex(env, now), claude: _claude(env, now))); } catch (_) { return (openai: null, claude: null); }
  }

  static PlanUse? _codex(Map<String, String> env, DateTime now) {
    try {
      final folder = Directory('${env['CODEX_HOME'] ?? '${env['USERPROFILE']}\\.codex'}\\sessions');
      final files = [for (final one in folder.listSync(recursive: true)) if (one is File && one.path.endsWith('.jsonl')) (one, one.lastModifiedSync())]..sort((a, b) => b.$2.compareTo(a.$2));
      PlanUse? newest;
      for (final (file, _) in files.take(8)) {
        // The newest numbers stand at the end of a file, which can be very long.
        final open = file.openSync();
        try {
          final length = open.lengthSync(), from = length > 2000000 ? length - 2000000 : 0;
          open.setPositionSync(from);
          final found = codexUse(utf8.decode(open.readSync(length - from), allowMalformed: true), now);
          if (found != null && (newest == null || found.at.isAfter(newest.at))) newest = found;
        } finally { open.closeSync(); }
      }
      return newest;
    } catch (_) { return null; }
  }

  /// The last limits in the log of a Codex session. After a reset nobody knows what was used since, so it is left out.
  static PlanUse? codexUse(String log, DateTime now) {
    for (final line in log.split('\n').reversed) {
      if (!line.contains('"rate_limits"')) continue;
      try {
        if (jsonDecode(line) case {'timestamp': final String time, 'payload': {'rate_limits': {'primary': final first, 'secondary': final second}}}) {
          final all = <int, Limit>{for (final one in [first, second])
            if (one case {'used_percent': final num used, 'window_minutes': final int minutes, 'resets_at': final int resets})
              if (DateTime.fromMillisecondsSinceEpoch(resets * 1000) case final at) if (at.isAfter(now)) minutes: (percent: used.round(), resets: at)};
          return (hours: all[300], week: all[10080], at: DateTime.parse(time).toLocal());
        }
      } catch (_) { /* The first line can be cut. */ }
    }
    return null;
  }

  static PlanUse? _claude(Map<String, String> env, DateTime now) {
    PlanUse? newest;
    for (final root in ['${env['LOCALAPPDATA']}\\Claude-Data', '${env['APPDATA']}\\Claude']) {
      try {
        final folder = Directory(root);
        for (final path in [root, for (final one in folder.listSync()) if (one is Directory) one.path]) {
          final file = File('$path\\plan-usage-history.json');
          if (!file.existsSync()) continue;
          final found = claudeUse(file.readAsStringSync(), now);
          if (found != null && (newest == null || found.at.isAfter(newest.at))) newest = found;
        }
      } catch (_) { /* This folder is not there. */ }
    }
    return newest;
  }

  /// The last sample of the Claude app. It has no reset times, so an old number is not known any more.
  static PlanUse? claudeUse(String json, DateTime now) {
    try {
      if (jsonDecode(json) case {'samples': final List samples} when samples.isNotEmpty) {
        if (samples.last case {'t': final int time, 'u': final Map<String, dynamic> used}) {
          final at = DateTime.fromMillisecondsSinceEpoch(time), age = now.difference(at);
          Limit? limit(String key, Duration window) => used[key] is num && age < window ? (percent: (used[key] as num).round(), resets: null) : null;
          return (hours: limit('fh', const Duration(hours: 5)), week: limit('sd', const Duration(days: 7)), at: at);
        }
      }
    } catch (_) { /* Another version of the app can store it differently. */ }
    return null;
  }
}

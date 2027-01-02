import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ub_content/ub_content.dart';
import 'effort.dart';
import 'performance.dart';
import 'points.dart' show pointsClock;
import 'progress.dart';
import 'progress_store.dart';
import 'study_metrics.dart';
import 'unclear.dart';

/// Fixed-point weighted concepts per hour. Old labels are accepted on import only.
@immutable
class StudyPace {
  final int tenths;
  const StudyPace(this.tenths) : assert(tenths >= 10 && tenths <= 600);
  static const normal = StudyPace(100), maximum = StudyPace(600);
  static const legacy = {
    'relaxed': StudyPace(63),
    'slow': StudyPace(80),
    'normal': normal,
    'fast': StudyPace(128),
    'intensive': StudyPace(167),
  };
  double get rate => tenths / 10;
  double get timeMultiplier => 10 / rate;
  String get label => '${rate.toStringAsFixed(1)} c/h';
  StudyPace? get faster => tenths < 600 ? StudyPace(tenths + 1) : null;
  StudyPace? get slower => tenths > 10 ? StudyPace(tenths - 1) : null;
  StudyPace get reduction => StudyPace((tenths * .8).round().clamp(10, 600));
  StudyPace get increase => StudyPace((tenths * 1.1).round().clamp(10, 600));
  @override
  bool operator ==(Object other) =>
      other is StudyPace && other.tenths == tenths;
  @override
  int get hashCode => tenths.hashCode;
}

class PaceConfig {
  /// Default minutes for an average concept (effort 1.0, difficulty 1.0) at Normal pace.
  static const double baseConceptMinutes = 6.0;

  /// Fallback baseline speed (weighted concepts per active hour) before V3 history stabilizes.
  static const double fallbackBaselineRate = 60.0 / baseConceptMinutes;

  /// Bounds for an individual concept/worked-example time limit.
  static const int minConceptSeconds = 60;
  static const int maxConceptSeconds = 60 * 60;

  /// Active seconds required in an elapsed hour for it to count as a pace evaluation window.
  static const int minActiveSecondsPerWindow = 20 * 60;

  /// Minimum eligible V3 hours required before adaptive suggestions or forced reductions activate.
  static const int minBaselineHours = StudyMetrics.efficiencyHours;

  /// Rolling performance ratio (`actualSpeed / targetSpeed`) thresholds.
  static const double increaseRatio = 1.15;
  static const int increaseStreakRequired = 3;

  static const double decreaseRatio = 0.75;
  static const int decreaseStreakRequired = 3;

  /// Trust-based locking: sustained reliable performance restores manual increases.
  static const double unlockMinRatio = 0.95;
  static const double unlockResetRatio = 0.85;
  static const int unlockStreakRequired = 4;

  /// Maximum number of concept elapsed entries retained locally.
  static const int maxTrackedConcepts = 2000;
}

/// Notice displayed when a forced pace reduction occurs.
typedef ForcedPaceNotice = ({
  StudyPace from,
  StudyPace to,
  double ratioPercent,
  int streak,
});

/// Immutable snapshot of adaptive pace state, persisted locally in SharedPreferences.
class PaceState {
  final StudyPace selected;
  final StudyPace unlockedMax;
  final int fastStreak;
  final int slowStreak;
  final int reliableStreak;

  /// The most recent elapsed hour key (`YYYY-MM-DDTHH`) already folded into streaks.
  final String lastEvaluatedHour;
  final StudyPace? suggestedIncrease;
  final String dismissedSuggestionHour;
  final ForcedPaceNotice? forcedNotice;

  /// Active study seconds spent on each concept (`courseId/markId`).
  final Map<String, int> elapsedSeconds;

  const PaceState({
    this.selected = StudyPace.normal,
    this.unlockedMax = StudyPace.maximum,
    this.fastStreak = 0,
    this.slowStreak = 0,
    this.reliableStreak = 0,
    this.lastEvaluatedHour = '',
    this.suggestedIncrease,
    this.dismissedSuggestionHour = '',
    this.forcedNotice,
    this.elapsedSeconds = const {},
  });

  bool isLocked(StudyPace pace) => pace.tenths > unlockedMax.tenths;

  PaceState copyWith({
    StudyPace? selected,
    StudyPace? unlockedMax,
    int? fastStreak,
    int? slowStreak,
    int? reliableStreak,
    String? lastEvaluatedHour,
    StudyPace? suggestedIncrease,
    bool clearSuggestion = false,
    String? dismissedSuggestionHour,
    ForcedPaceNotice? forcedNotice,
    bool clearForcedNotice = false,
    Map<String, int>? elapsedSeconds,
  }) => PaceState(
    selected: selected ?? this.selected,
    unlockedMax: unlockedMax ?? this.unlockedMax,
    fastStreak: fastStreak ?? this.fastStreak,
    slowStreak: slowStreak ?? this.slowStreak,
    reliableStreak: reliableStreak ?? this.reliableStreak,
    lastEvaluatedHour: lastEvaluatedHour ?? this.lastEvaluatedHour,
    suggestedIncrease: clearSuggestion
        ? null
        : (suggestedIncrease ?? this.suggestedIncrease),
    dismissedSuggestionHour:
        dismissedSuggestionHour ?? this.dismissedSuggestionHour,
    forcedNotice: clearForcedNotice
        ? null
        : (forcedNotice ?? this.forcedNotice),
    elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
  );

  Map<String, dynamic> toJson() => {
    'selected': selected.tenths,
    'unlockedMax': unlockedMax.tenths,
    'fastStreak': fastStreak,
    'slowStreak': slowStreak,
    'reliableStreak': reliableStreak,
    'lastEvaluatedHour': lastEvaluatedHour,
    if (suggestedIncrease != null)
      'suggestedIncrease': suggestedIncrease!.tenths,
    'dismissedSuggestionHour': dismissedSuggestionHour,
    if (forcedNotice != null)
      'forcedNotice': {
        'from': forcedNotice!.from.tenths,
        'to': forcedNotice!.to.tenths,
        'ratioPercent': forcedNotice!.ratioPercent,
        'streak': forcedNotice!.streak,
      },
    'elapsedSeconds': elapsedSeconds,
  };

  factory PaceState.fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return const PaceState();
    StudyPace paceOf(Object? raw, StudyPace fallback) => raw is int
        ? StudyPace(raw.clamp(10, 600))
        : StudyPace.legacy[raw] ?? fallback;
    final selected = paceOf(json['selected'], StudyPace.normal);
    final unlockedMax = json['unlockedMax'] == 'intensive'
        ? StudyPace.maximum
        : paceOf(json['unlockedMax'], StudyPace.maximum);
    final effectiveUnlocked = unlockedMax.tenths < selected.tenths
        ? selected
        : unlockedMax;
    ForcedPaceNotice? notice;
    if (json['forcedNotice'] case final Map<String, dynamic> n) {
      final from = paceOf(n['from'], selected);
      final to = paceOf(n['to'], selected);
      notice = (
        from: from,
        to: to,
        ratioPercent: (n['ratioPercent'] as num?)?.toDouble() ?? 0,
        streak:
            (n['streak'] as num?)?.toInt() ?? PaceConfig.decreaseStreakRequired,
      );
    }
    final rawElapsed = json['elapsedSeconds'];
    final elapsed = <String, int>{};
    if (rawElapsed is Map<String, dynamic>) {
      for (final entry in rawElapsed.entries) {
        if (entry.value is int && (entry.value as int) >= 0) {
          elapsed[entry.key] = entry.value as int;
        }
      }
    }
    return PaceState(
      selected: selected,
      unlockedMax: effectiveUnlocked,
      fastStreak: (json['fastStreak'] as int? ?? 0).clamp(0, 100),
      slowStreak: (json['slowStreak'] as int? ?? 0).clamp(0, 100),
      reliableStreak: (json['reliableStreak'] as int? ?? 0).clamp(0, 100),
      lastEvaluatedHour: json['lastEvaluatedHour'] as String? ?? '',
      suggestedIncrease: json['suggestedIncrease'] == null
          ? null
          : paceOf(json['suggestedIncrease'], selected),
      dismissedSuggestionHour: json['dismissedSuggestionHour'] as String? ?? '',
      forcedNotice: notice,
      elapsedSeconds: elapsed,
    );
  }
}

/// Live comparison between actual V3 learning speed and the selected pace target.
class PaceEvaluation {
  /// Current weighted concepts per active hour, falling back to the last eligible hour.
  final double? actualRate;

  /// User's V3 baseline rate (median efficiency of prior eligible hours), or null if insufficient history.
  final double? baselineRate;

  /// Absolute target in weighted concepts per active hour.
  final double targetRate;

  /// `actualRate / targetRate`, or null if not yet measurable.
  final double? ratio;

  /// Number of eligible V3 active hours available for baseline comparison.
  final int samples;

  /// Whether enough V3 history exists to trigger adaptive suggestions or forced reductions.
  final bool ready;

  const PaceEvaluation({
    required this.actualRate,
    required this.baselineRate,
    required this.targetRate,
    required this.ratio,
    required this.samples,
    required this.ready,
  });

  int get needed => PaceConfig.minBaselineHours;
  int? get ratioPercent => ratio == null ? null : (ratio! * 100).round();
}

final _hardKeywords = RegExp(
  r'\b(proof|prove|theorem|lemma|corollary|induction|beweis|satz|induktion|bijection|injective|surjective|isomorph|recursion|eigenvalue|matrix|quantifier|contradiction|algorithm|complexity|normal form|bcnf|3nf|relational algebra|monad|functor)\b',
  caseSensitive: false,
);

/// Extracts the blocks belonging to a single concept or worked example.
List<Block> _blocksForMark(Script script, String id) {
  for (final lesson in script.sheets.expand((sheet) => sheet.lessons)) {
    if (isWorkedId(id) &&
        lesson.number == lessonOfMark(id) &&
        lesson.worked != null) {
      return [...lesson.worked!.problem, ...lesson.worked!.solution];
    }
    if (conceptsOf(script).isEmpty && titleId(lesson) == id) {
      return lesson.blocks.toList();
    }
    for (final heading in lesson.concepts) {
      if (heading.id == id) {
        return [
          heading,
          ...lesson.general
              .skipWhile((one) => one != heading)
              .skip(1)
              .takeWhile((one) => one is! HeadingBlock),
        ];
      }
    }
  }
  return const [];
}

/// Estimates concept difficulty from its content structure (math density, code, diagrams, proofs, worked examples).
///
/// Returns a multiplier in `[0.80, 1.85]`: simple definitions stay tight/fast,
/// proofs, math-heavy theory, code, and worked examples receive more time.
final _difficulty = <(String, String), double>{};
double conceptDifficulty(Script script, String id) =>
    _difficulty[(script.course.id, id)] ??= _difficultyOf(script, id);
double _difficultyOf(Script script, String id) {
  final blocks = _blocksForMark(script, id);
  if (blocks.isEmpty) return isWorkedId(id) ? 1.25 : 1.0;

  var mathBlocks = 0;
  var inlineMath = 0;
  var codeBlocks = 0;
  var visualBlocks = 0;
  var keywordHit = false;

  for (final block in blocks) {
    switch (block) {
      case MathBlock():
        mathBlocks++;
      case CodeBlock():
        codeBlocks++;
      case FigureBlock() || DiagramBlock():
        visualBlocks++;
      case HeadingBlock(:final title):
        if (_hardKeywords.hasMatch(title)) keywordHit = true;
      case TextBlock(:final text):
        inlineMath += '\$'.allMatches(text).length ~/ 2;
        if (!keywordHit && _hardKeywords.hasMatch(text)) keywordHit = true;
      case TableBlock():
        break;
    }
  }

  var factor = 0.85;
  factor += math.min(0.32, mathBlocks * 0.08);
  factor += math.min(0.18, inlineMath * 0.025);
  factor += math.min(0.36, codeBlocks * 0.18);
  factor += math.min(0.15, visualBlocks * 0.075);
  if (keywordHit) factor += 0.22;
  if (isWorkedId(id)) factor = math.max(factor + 0.15, 1.25);
  return factor.clamp(0.80, 1.85).toDouble();
}

/// Individual time limit for one concept or worked example given difficulty, workload ([effortOf]), and selected [pace].
Duration conceptDeadline(Script script, String id, StudyPace pace) {
  final workload = effortOf(script, id);
  final difficulty = conceptDifficulty(script, id);
  final rawSeconds =
      (PaceConfig.baseConceptMinutes *
              60 *
              workload *
              difficulty *
              pace.timeMultiplier)
          .round();
  final clamped = rawSeconds.clamp(
    PaceConfig.minConceptSeconds,
    PaceConfig.maxConceptSeconds,
  );
  return Duration(seconds: clamped);
}

/// Sum of deadlines for unchecked concepts in [ids].
Duration remainingDeadlineSum(
  Script script,
  Iterable<String> ids,
  StudyPace pace,
  Map<String, Marks> marks,
  Map<String, int> elapsed, {
  bool useCoursePrefix = true,
}) {
  var total = 0;
  for (final id in ids) {
    if (clarityOf(marks[id]) == Clarity.clear) continue;
    final limit = conceptDeadline(script, id, pace).inSeconds;
    final key = useCoursePrefix ? '${script.course.id}/$id' : id;
    total += math.max(0, limit - (elapsed[key] ?? 0));
  }
  return Duration(seconds: total);
}

/// Compact static deadline label, e.g. `4m`, `4m30`, `1h 12m`.
String formatDeadline(Duration d) {
  final total = d.inSeconds.abs();
  final hours = total ~/ 3600;
  final minutes = (total % 3600) ~/ 60;
  final seconds = total % 60;
  if (hours > 0) return minutes == 0 ? '${hours}h' : '${hours}h ${minutes}m';
  if (seconds == 0) return '${minutes}m';
  return '${minutes}m${seconds.toString().padLeft(2, '0')}';
}

/// Live countdown label for the currently studied concept, e.g. `04:32` or `-00:18`.
String formatCountdown(int remainingSeconds) {
  final negative = remainingSeconds < 0;
  final abs = remainingSeconds.abs();
  final hours = abs ~/ 3600;
  final minutes = (abs % 3600) ~/ 60;
  final seconds = abs % 60;
  final core = hours > 0
      ? '$hours:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}'
      : '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  return negative ? '-$core' : core;
}

/// Pure evaluation function reading directly from V3 [Insight] / [StudyMetrics]
/// without duplicating any tracking stores.
({PaceState state, PaceEvaluation evaluation}) evaluatePace(
  PaceState current,
  Insight insight,
) {
  final latest = StudyMetrics.latest(insight);
  final baseline = latest.efficiency.baseline;
  final samples = latest.efficiency.samples;
  final ready =
      baseline != null &&
      baseline > 0 &&
      samples >= PaceConfig.minBaselineHours;

  // Find eligible completed hours covered by V3 tracking.
  final currentHour = hourOf(insight.now);
  final eligible = insight.hours
      .where(
        (h) =>
            h.start.isBefore(currentHour) &&
            StudyMetrics.covered(insight, h) &&
            h.active >= PaceConfig.minActiveSecondsPerWindow,
      )
      .toList();

  // The live rate is informational. Only completed hours affect trust.
  final live = insight.hours.lastOrNull;
  final reading =
      live != null &&
          live.start == currentHour &&
          live.active > 0 &&
          StudyMetrics.covered(insight, live)
      ? live
      : eligible.lastOrNull;
  final actualRate = reading == null
      ? null
      : StudyMetrics.learningEfficiency(reading);

  var next = current;

  if (ready) {
    // Evaluate each new eligible completed hour strictly in chronological order, once each.
    final unseen = eligible
        .where((h) => hourKey(h.start).compareTo(current.lastEvaluatedHour) > 0)
        .toList();
    for (final hour in unseen) {
      final key = hourKey(hour.start);
      final rate = StudyMetrics.learningEfficiency(hour);
      if (rate == null) continue;
      final hourTarget = next.selected.rate;
      if (hourTarget <= 0) continue;
      final r = rate / hourTarget;

      var fast = next.fastStreak;
      var slow = next.slowStreak;
      var reliable = next.reliableStreak;
      var selected = next.selected;
      var unlocked = next.unlockedMax;
      StudyPace? suggestion = next.suggestedIncrease;
      String dismissedHour = next.dismissedSuggestionHour;
      ForcedPaceNotice? notice = next.forcedNotice;

      // Trust-based unlocking streak when faster levels are locked.
      if (unlocked.tenths < StudyPace.maximum.tenths) {
        if (r >= PaceConfig.unlockMinRatio) {
          reliable++;
          if (reliable >= PaceConfig.unlockStreakRequired) {
            unlocked = StudyPace.maximum;
            reliable = 0;
          }
        } else if (r < PaceConfig.unlockResetRatio) {
          reliable = 0;
        }
      } else {
        reliable = 0;
      }

      // Sustained fast performance -> voluntary suggestion (never auto-increases).
      if (r >= PaceConfig.increaseRatio) {
        fast++;
        slow = 0;
        final candidate = selected.faster == null ? null : selected.increase;
        final canSuggest =
            candidate != null && candidate.tenths <= unlocked.tenths;
        if (canSuggest &&
            fast >= PaceConfig.increaseStreakRequired &&
            dismissedHour != key) {
          suggestion = candidate;
        }
      } else if (r <= PaceConfig.decreaseRatio) {
        // Sustained slow performance -> forced reduction & trust-based lock.
        slow++;
        fast = 0;
        suggestion = null;
        final slower = selected.slower == null ? null : selected.reduction;
        if (slower != null && slow >= PaceConfig.decreaseStreakRequired) {
          notice = (
            from: selected,
            to: slower,
            ratioPercent: r * 100,
            streak: slow,
          );
          selected = slower;
          // Lock the reduced-from level and everything faster.
          unlocked = slower;
          slow = 0;
          reliable = 0;
          dismissedHour = '';
        }
      } else {
        suggestion = null;
        fast = 0;
        slow = 0;
      }

      next = next.copyWith(
        selected: selected,
        unlockedMax: unlocked,
        fastStreak: fast,
        slowStreak: slow,
        reliableStreak: reliable,
        lastEvaluatedHour: key,
        suggestedIncrease: suggestion,
        clearSuggestion: suggestion == null,
        dismissedSuggestionHour: dismissedHour,
        forcedNotice: notice,
      );
    }
  }

  final finalTarget = next.selected.rate;
  final finalRatio = actualRate == null || finalTarget <= 0
      ? null
      : actualRate / finalTarget;
  return (
    state: next,
    evaluation: PaceEvaluation(
      actualRate: actualRate,
      baselineRate: ready ? baseline : null,
      targetRate: finalTarget,
      ratio: finalRatio,
      samples: samples,
      ready: ready,
    ),
  );
}

/// Manages Copilot V5 adaptive pace state, concept countdowns, and integration
/// with the existing V3 [ProgressStore] (`usage` and `performance`).
class PaceController extends ChangeNotifier {
  static const storageKey = 'pace.v5';
  static PaceController instance = PaceController._();

  PaceController._();
  @visibleForTesting
  PaceController.fresh();

  PaceState _state = const PaceState();
  PaceEvaluation _evaluation = const PaceEvaluation(
    actualRate: null,
    baselineRate: null,
    targetRate: PaceConfig.fallbackBaselineRate,
    ratio: null,
    samples: 0,
    ready: false,
  );
  ProgressStore? _store;
  String? _activeConceptKey;
  bool _loaded = false;
  int _unsavedTicks = 0;

  PaceState get state => _state;
  StudyPace get selected => _state.selected;
  StudyPace get unlockedMax => _state.unlockedMax;
  PaceEvaluation get evaluation => _evaluation;
  String? get activeConceptKey => _activeConceptKey;

  bool isLocked(StudyPace pace) => _state.isLocked(pace);

  String lockReason(StudyPace pace) {
    if (!isLocked(pace))
      return '${pace.label} (${(pace.timeMultiplier * 100).round()}% time)';
    final remaining = math.max(
      0,
      PaceConfig.unlockStreakRequired - _state.reliableStreak,
    );
    return '${pace.label} locked after forced reduction · ${_state.reliableStreak}/${PaceConfig.unlockStreakRequired} reliable hours to unlock increases ($remaining left)';
  }

  Future<void> load() async {
    if (_loaded) return;
    final prefs = await SharedPreferences.getInstance();
    if (_loaded) return;
    _loaded = true;
    final raw = prefs.getString(storageKey);
    if (raw != null) {
      try {
        _state = PaceState.fromJson(jsonDecode(raw));
      } catch (_) {
        _state = const PaceState();
      }
    }
    if (_store != null) evaluateNow();
    notifyListeners();
  }

  void attachStore(ProgressStore store) {
    if (_store == store) return;
    _store?.usage.removeListener(_onStoreChanged);
    _store?.performance.removeListener(_onStoreChanged);
    _store = store;
    store.usage.addListener(_onStoreChanged);
    store.performance.addListener(_onStoreChanged);
    if (_loaded) {
      evaluateNow();
    } else {
      unawaited(load());
    }
  }

  void detachStore() {
    _store?.usage.removeListener(_onStoreChanged);
    _store?.performance.removeListener(_onStoreChanged);
    _store = null;
  }

  void _onStoreChanged() => evaluateNow();

  /// Re-evaluates pace against V3 [Insight] data.
  void evaluateNow([Insight? override]) {
    final insight =
        override ??
        (_store == null ? null : Insight.of(_store!, pointsClock()));
    if (insight == null) return;
    final prev = _state;
    final result = evaluatePace(_state, insight);
    _state = result.state;
    _evaluation = result.evaluation;
    if (prev.selected != _state.selected ||
        prev.unlockedMax != _state.unlockedMax ||
        prev.fastStreak != _state.fastStreak ||
        prev.slowStreak != _state.slowStreak ||
        prev.reliableStreak != _state.reliableStreak ||
        prev.lastEvaluatedHour != _state.lastEvaluatedHour ||
        prev.suggestedIncrease != _state.suggestedIncrease ||
        prev.forcedNotice != _state.forcedNotice) {
      unawaited(_persist());
    }
    notifyListeners();
  }

  /// Changes pace immediately if unlocked and recalculates all concept deadlines.
  bool selectPace(StudyPace pace) {
    if (isLocked(pace)) return false;
    if (_state.selected == pace && _state.suggestedIncrease == null)
      return true;
    _state = _state.copyWith(
      selected: pace,
      reliableStreak: 0,
      fastStreak: 0,
      slowStreak: 0,
      clearSuggestion: true,
    );
    // Changing the target needs no history rescan, including during key repeat.
    final actual = _evaluation.actualRate;
    _evaluation = PaceEvaluation(
      actualRate: actual,
      baselineRate: _evaluation.baselineRate,
      targetRate: pace.rate,
      ratio: actual == null ? null : actual / pace.rate,
      samples: _evaluation.samples,
      ready: _evaluation.ready,
    );
    unawaited(_persist());
    notifyListeners();
    return true;
  }

  void acceptSuggestion() {
    final target = _state.suggestedIncrease;
    if (target == null || isLocked(target)) return;
    selectPace(target);
  }

  void dismissSuggestion() {
    if (_state.suggestedIncrease == null) return;
    _state = _state.copyWith(
      clearSuggestion: true,
      fastStreak: 0,
      dismissedSuggestionHour: _state.lastEvaluatedHour,
    );
    unawaited(_persist());
    notifyListeners();
  }

  void dismissForcedNotice() {
    if (_state.forcedNotice == null) return;
    _state = _state.copyWith(clearForcedNotice: true);
    unawaited(_persist());
    notifyListeners();
  }

  void flush() {
    if (_unsavedTicks == 0) return;
    _unsavedTicks = 0;
    unawaited(_persist());
  }

  void setActiveConcept(String? key) {
    if (_activeConceptKey == key) return;
    _activeConceptKey = key;
    notifyListeners();
  }

  /// Advances the active concept countdown by 1 active study second.
  /// Callers must only invoke this when the study timer is running and not paused for inactivity.
  void tickActiveSecond() {
    final key = _activeConceptKey;
    if (key == null) return;
    final next = {..._state.elapsedSeconds};
    next[key] = (next[key] ?? 0) + 1;
    if (next.length > PaceConfig.maxTrackedConcepts) {
      next.remove(next.keys.first);
    }
    _state = _state.copyWith(elapsedSeconds: next);
    _unsavedTicks++;
    if (_unsavedTicks >= 15) {
      _unsavedTicks = 0;
      unawaited(_persist());
    }
    notifyListeners();
  }

  int elapsedFor(Script script, String id) =>
      _state.elapsedSeconds['${script.course.id}/$id'] ?? 0;

  Duration deadlineFor(Script script, String id) =>
      conceptDeadline(script, id, _state.selected);

  /// Remaining seconds for an individual concept or worked example under the current pace.
  int remainingSeconds(Script script, String id) =>
      deadlineFor(script, id).inSeconds - elapsedFor(script, id);

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(storageKey, jsonEncode(_state.toJson()));
  }

  @visibleForTesting
  void setStateForTest(PaceState state, {PaceEvaluation? evaluation}) {
    _state = state;
    if (evaluation != null) _evaluation = evaluation;
    notifyListeners();
  }

  @visibleForTesting
  static void resetInstance() {
    instance.detachStore();
    instance = PaceController._();
  }
}

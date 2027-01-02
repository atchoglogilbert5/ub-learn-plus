import 'dart:async';
import 'package:flutter/services.dart';
import 'study_timeline.dart';
import 'points.dart' show pointsClock;
import 'package:flutter/material.dart';
import 'package:ub_content/ub_content.dart';
import 'package:ub_ui/ub_ui.dart';
import 'look.dart';
import 'pace.dart';
import 'progress.dart';
import 'progress_store.dart';
import 'status.dart';
import 'unclear.dart';
import 'usage.dart';

/// Persistent blocking overlay shown when desktop inactivity or focus loss
/// freezes the active study session. Incidental mouse movement, focus changes,
/// or keyboard input cannot dismiss it — only clicking 'Resume studying'.
class InactivityPauseOverlay extends StatelessWidget {
  const InactivityPauseOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    final look = Look(context);
    return ValueListenableBuilder<bool>(
      valueListenable: UseCounter.pausedForInactivity,
      builder: (context, paused, _) {
        if (!paused) return const SizedBox.shrink();
        return Positioned.fill(
          key: const ValueKey('inactivity-overlay'),
          child: Stack(
            children: [
              ModalBarrier(
                dismissible: false,
                color: Colors.black.withValues(alpha: look.dark ? 0.80 : 0.55),
              ),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Material(
                    color: look.dark ? const Color(0xff0d1117) : Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: look.accent, width: 1.5),
                    ),
                    elevation: 16,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(26, 24, 26, 22),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.pause_circle_outline,
                                size: 28,
                                color: look.accent,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Study session paused — Inactivity detected.',
                                  style: TextStyle(
                                    color: look.ink,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    height: 1.3,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Your study timer and concept countdowns are frozen so idle and background time are excluded from your statistics.',
                            style: TextStyle(
                              color: look.muted,
                              fontSize: 13,
                              height: 1.45,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Align(
                            alignment: Alignment.centerRight,
                            child: FilledButton.icon(
                              key: const ValueKey('inactivity-resume'),
                              onPressed: UseCounter.confirmResume,
                              icon: const Icon(
                                Icons.play_arrow_rounded,
                                size: 20,
                              ),
                              label: const Text('Resume studying'),
                              style: FilledButton.styleFrom(
                                backgroundColor: look.accent,
                                foregroundColor: look.dark
                                    ? Colors.black
                                    : Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PaceStep extends StatefulWidget {
  const _PaceStep({required this.controller, required this.up});
  final PaceController controller;
  final bool up;
  @override
  State<_PaceStep> createState() => _PaceStepState();
}

class _PaceStepState extends State<_PaceStep> with WidgetsBindingObserver {
  Timer? _repeat;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  void _stop() {
    _repeat?.cancel();
    _repeat = null;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _stop();
  }

  @override
  void dispose() {
    _stop();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _adjust() {
    final pace = widget.controller;
    final step = HardwareKeyboard.instance.isShiftPressed ? 1 : 10;
    final next = (pace.selected.tenths + (widget.up ? step : -step)).clamp(
      10,
      pace.unlockedMax.tenths,
    );
    if (next == pace.selected.tenths) {
      _stop();
      return;
    }
    pace.selectPace(StudyPace(next));
  }

  void _hold(LongPressStartDetails details) {
    _stop();
    _adjust();
    _repeat = Timer.periodic(const Duration(milliseconds: 200), (timer) {
      _adjust();
      if (timer.tick == 5 && timer.isActive) {
        timer.cancel();
        _repeat = Timer.periodic(
          const Duration(milliseconds: 100),
          (_) => _adjust(),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final pace = widget.controller, up = widget.up;
    final next = up ? pace.selected.faster : pace.selected.slower;
    final locked = next != null && pace.isLocked(next);
    final enabled = next != null && !locked;
    return Tooltip(
      message: locked
          ? pace.lockReason(next)
          : '${up ? "Increase" : "Decrease"} by 1 c/h · Hold to accelerate · Shift for 0.1',
      child: GestureDetector(
        onLongPressStart: enabled ? _hold : null,
        onLongPressEnd: (_) => _stop(),
        onLongPressCancel: _stop,
        child: IconButton(
          key: ValueKey(up ? 'pace-plus' : 'pace-minus'),
          constraints: const BoxConstraints.tightFor(width: 30, height: 30),
          padding: EdgeInsets.zero,
          icon: Icon(
            locked
                ? Icons.lock_outline
                : up
                ? Icons.add_circle_outline
                : Icons.remove_circle_outline,
            size: 19,
          ),
          onPressed: enabled ? _adjust : null,
        ),
      ),
    );
  }
}

/// Compact pace selector, live speed readout, voluntary upgrade suggestion,
/// and forced reduction notice.
class PaceControlBar extends StatelessWidget {
  const PaceControlBar({super.key, this.controller, this.compact = true});
  final PaceController? controller;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final pace = controller ?? PaceController.instance;
    final look = Look(context);
    return ListenableBuilder(
      listenable: pace,
      builder: (context, _) {
        final state = pace.state, rate = pace.selected;
        final eval = pace.evaluation;
        final actual = eval.actualRate;
        final delta = actual == null ? null : actual - rate.rate;
        final status = delta == null
            ? 'Awaiting study data'
            : delta.abs() < .05
            ? 'On schedule'
            : delta > 0
            ? 'Ahead'
            : 'Behind';
        Widget step(bool up) => _PaceStep(controller: pace, up: up);

        return Padding(
          padding: const EdgeInsets.fromLTRB(10, 4, 8, 6),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Tooltip(
                      message: 'Target weighted concepts per active study hour',
                      child: Text(
                        'Pace',
                        style: TextStyle(color: look.ink, fontSize: 13),
                      ),
                    ),
                  ),
                  step(false),
                  Text(
                    rate.label,
                    key: const ValueKey('pace-control-bar'),
                    style: TextStyle(
                      color: look.accent,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  step(true),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      actual == null
                          ? 'Calibrating · ${eval.samples}/${eval.needed} h'
                          : 'Actual ${actual.toStringAsFixed(1)} c/h',
                      key: const ValueKey('pace-monitor-text'),
                      style: TextStyle(fontSize: 11, color: look.muted),
                    ),
                  ),
                  Text(
                    status,
                    style: TextStyle(
                      fontSize: 11,
                      color: delta == null
                          ? look.muted
                          : delta < -.05
                          ? look.danger
                          : look.done,
                    ),
                  ),
                ],
              ),
              if (state.unlockedMax != StudyPace.maximum)
                Text(
                  'Limit ${state.unlockedMax.label} · ${state.reliableStreak}/4 reliable hours',
                  style: TextStyle(fontSize: 11, color: look.wrong),
                ),
              if (state.suggestedIncrease case final next?)
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'Increase to ${next.label}?',
                      style: TextStyle(color: look.done, fontSize: 12),
                    ),
                    TextButton(
                      onPressed: pace.acceptSuggestion,
                      child: const Text('Accept'),
                    ),
                    TextButton(
                      onPressed: pace.dismissSuggestion,
                      child: const Text('Later'),
                    ),
                  ],
                ),
              if (state.forcedNotice case final n?)
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Sustained low pace. Target reduced from ${n.from.label} to ${n.to.label}.',
                        style: TextStyle(color: look.wrong, fontSize: 12),
                      ),
                    ),
                    TextButton(
                      onPressed: pace.dismissForcedNotice,
                      child: const Text('OK'),
                    ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}

class MergedOutlinePanel extends StatefulWidget {
  const MergedOutlinePanel({
    super.key,
    required this.store,
    this.activeCourseId,
    this.activeSheetIndex,
    this.activeLessonNumber,
    this.activeMarkId,
    this.onOpenCourse,
    this.onOpenSheet,
    this.onOpenLesson,
    this.onOpenMark,
    this.onOpenTest,
    this.onHide,
    this.onOpenContents,
    this.paceController,
  });

  final ProgressStore store;
  final String? activeCourseId;
  final int? activeSheetIndex;
  final String? activeLessonNumber;
  final String? activeMarkId;
  final void Function(Course course)? onOpenCourse;
  final void Function(Course course, int sheetIndex)? onOpenSheet;
  final void Function(Course course, int sheetIndex, String lessonNumber)?
  onOpenLesson;
  final void Function(Course course, int sheetIndex, String markId)? onOpenMark;
  final void Function(Course course, int? section)? onOpenTest;
  final VoidCallback? onHide;
  final VoidCallback? onOpenContents;
  final PaceController? paceController;

  @override
  State<MergedOutlinePanel> createState() => _MergedOutlinePanelState();
}

class _MergedOutlinePanelState extends State<MergedOutlinePanel> {
  /// Explicitly toggled expand/collapse state for every course, sheet, lesson, and heading node.
  final Map<String, bool> _expanded = {};
  final Set<String> _seeded = {};

  PaceController get _pace => widget.paceController ?? PaceController.instance;

  @override
  void initState() {
    super.initState();
    _seedActivePath();
  }

  @override
  void didUpdateWidget(covariant MergedOutlinePanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.activeCourseId != widget.activeCourseId ||
        oldWidget.activeSheetIndex != widget.activeSheetIndex ||
        oldWidget.activeLessonNumber != widget.activeLessonNumber) {
      _seedActivePath();
    }
  }

  void _seedActivePath() {
    final c = widget.activeCourseId;
    if (c != null && _seeded.add('course:$c')) {
      _expanded.putIfAbsent('course:$c', () => true);
    }
    final s = widget.activeSheetIndex;
    if (c != null && s != null && _seeded.add('sheet:$c:$s')) {
      _expanded.putIfAbsent('sheet:$c:$s', () => true);
    }
    final l = widget.activeLessonNumber;
    if (c != null && l != null && _seeded.add('lesson:$c:$l')) {
      _expanded.putIfAbsent('lesson:$c:$l', () => true);
    }
  }

  bool _isOpen(String key, {bool fallback = false}) =>
      _expanded[key] ?? fallback;

  void _toggle(String key, bool current) {
    setState(() => _expanded[key] = !current);
  }

  final _targets = <String, ({BuildContext context, StudySlot slot})>{};
  final _viewport = GlobalKey();
  final _scroll = ScrollController();
  int? _drag;
  double? _dragY;
  Timer? _edgeTimer;
  int _shift = 0;
  @override
  void dispose() {
    _endDrag();
    _scroll.dispose();
    super.dispose();
  }

  void _endDrag() {
    _drag = null;
    _dragY = null;
    _edgeTimer?.cancel();
    _edgeTimer = null;
  }

  void _startDrag(PointerDownEvent e) {
    if (UseCounter.pausedForInactivity.value || e.buttons != 1) return;
    _drag = e.pointer;
    _edgeTimer ??= Timer.periodic(const Duration(milliseconds: 50), (_) {
      final box = _viewport.currentContext?.findRenderObject() as RenderBox?;
      final y = _dragY;
      if (box == null || y == null || !_scroll.hasClients) return;
      final dy = y - box.localToGlobal(Offset.zero).dy;
      final step = dy < 20
          ? -12
          : dy > box.size.height - 20
          ? 12
          : 0;
      if (step != 0) {
        _scroll.jumpTo(
          (_scroll.offset + step).clamp(0.0, _scroll.position.maxScrollExtent),
        );
        _moveTo(y);
      }
    });
  }

  void _moveTo(double y) {
    if (UseCounter.pausedForInactivity.value) {
      _endDrag();
      return;
    }
    _dragY = y;
    var distance = double.infinity;
    int? tick;
    for (final target in _targets.values) {
      if (!target.context.mounted) continue;
      final box = target.context.findRenderObject() as RenderBox?;
      if (box == null || !box.attached || !box.hasSize) continue;
      final top = box.localToGlobal(Offset.zero).dy;
      final fraction = ((y - top) / box.size.height).clamp(0.0, 1.0);
      final gap = (y - top - fraction * box.size.height).abs();
      if (gap >= distance) continue;
      distance = gap;
      final slot = target.slot;
      tick =
          slot.start +
          ((slot.end - slot.start) * fraction).floor().clamp(
            0,
            slot.end - slot.start - 1,
          );
    }
    if (tick != null && tick != _ticks) {
      final offset = tick - _plan.ticks(_pace.state);
      setState(() => _shift = offset);
    }
  }

  StudyTimeline? _cached;
  Object? _signature;
  late StudyTimeline _plan;
  late DateTime _now;
  late int _ticks;
  bool _cursorPlaced = false;
  DateTime? _pausedAt;

  void _schedule() {
    final store = widget.store;
    final statuses = {for (final c in courses) c: _status(c)};
    final signature = (
      _pace.selected,
      store.unclearRevision.value,
      Object.hashAll(
        statuses.entries.map(
          (e) => Object.hash(e.key.id, e.value, _revision(e.key)),
        ),
      ),
    );
    if (_signature != signature) {
      _signature = signature;
      _shift = 0;
      _cached = StudyTimeline(store, _pace.state, statuses);
    }
    _plan = _cached!;
    if (UseCounter.pausedForInactivity.value) {
      _now = _pausedAt ??= pointsClock();
    } else {
      _pausedAt = null;
      _now = pointsClock();
    }
    if (UseCounter.pausedForInactivity.value) _endDrag();
    _ticks = (_plan.ticks(_pace.state) + _shift).clamp(0, _plan.activeSeconds);
    _targets.clear();
    _cursorPlaced = false;
  }

  DateTime _finish(int seconds) =>
      _now.add(Duration(seconds: seconds - _ticks));
  Widget _footer(Look look) {
    final remaining = (_plan.activeSeconds - _ticks).clamp(
      0,
      _plan.fullSeconds,
    );
    final finish = _finish(_plan.activeSeconds);
    final share = _plan.fullSeconds == 0
        ? 0.0
        : 1 - remaining / _plan.fullSeconds;
    return Container(
      key: const ValueKey('active-forecast'),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: look.line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Active courses · Estimated finish',
                  style: TextStyle(color: look.muted, fontSize: 11),
                ),
              ),
              if (_plan.hasActive)
                Text(
                  '${(100 * share).round()}%',
                  style: TextStyle(color: look.ink, fontSize: 11),
                ),
            ],
          ),
          const SizedBox(height: 4),
          if (!_plan.hasActive)
            Text(
              'Start a course to see its forecast',
              style: TextStyle(color: look.muted, fontSize: 12),
            )
          else ...[
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                children: [
                  Text(
                    '${dayLabel(finish)} ${finish.year} · ${clockLabel(finish)}',
                    style: TextStyle(
                      color: look.accent,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '${formatDeadline(Duration(seconds: remaining))} left',
                    style: TextStyle(color: look.ink, fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 7),
            LinearProgressIndicator(
              value: share,
              minHeight: 3,
              color: look.accent,
              backgroundColor: look.line,
            ),
          ],
        ],
      ),
    );
  }

  Widget _legend(Look look) => Padding(
    padding: const EdgeInsets.fromLTRB(6, 7, 6, 6),
    child: Row(
      children: [
        SizedBox(
          width: 66,
          child: Text(
            'Timeline',
            style: TextStyle(color: look.muted, fontSize: 11),
          ),
        ),
        Expanded(
          child: Text(
            'Courses & concepts',
            style: TextStyle(color: look.muted, fontSize: 11),
          ),
        ),
        for (final wrong in [false, true])
          SizedBox(
            width: 34,
            child: Tooltip(
              message: wrong ? 'Incorrect' : 'Not checked',
              child: Icon(
                wrong ? Icons.error_outline : Icons.radio_button_unchecked,
                color: wrong ? look.danger : look.muted,
                size: 13,
              ),
            ),
          ),
      ],
    ),
  );

  int _revision(Course c) {
    final script = scripts[c.id];
    if (script == null) return 0;
    return Object.hash(
      widget.store.best(c, null),
      conceptsOf(script).isEmpty ? widget.store.position(c) : null,
      Object.hashAll([
        for (var i = 0; i < script.sheets.length; i++)
          widget.store.best(c, script.numberOf(i)),
      ]),
    );
  }

  CourseStatus _status(Course c) => statusOf(c, widget.store);
  String _groupLabel(CourseStatus s) =>
      s == CourseStatus.ready ? 'Can do' : s.label;

  @override
  Widget build(BuildContext context) {
    final look = Look(context);
    return ListenableBuilder(
      listenable: Listenable.merge([
        widget.store.unclearRevision,
        widget.store.testRevision,
        widget.store.performance,
        _pace,
        UseCounter.running,
        UseCounter.pausedForInactivity,
      ]),
      builder: (context, _) {
        _schedule();
        return Column(
          key: const ValueKey('desktop-merged-panel'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header bar (no separate Courses / Contents tabs).
            Container(
              height: 36,
              padding: const EdgeInsets.only(left: 12, right: 4),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: look.line)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Courses & Contents',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: look.ink,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (_shift != 0)
                    IconButton(
                      key: const ValueKey('reset-cursor'),
                      tooltip: 'Reset cursor',
                      icon: const Icon(Icons.restore, size: 16),
                      onPressed: () => setState(() => _shift = 0),
                    ),
                  if (widget.onOpenContents != null)
                    IconButton(
                      tooltip: 'All contents and review',
                      icon: Icon(Icons.list, size: 17, color: look.muted),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints.tightFor(
                        width: 28,
                        height: 28,
                      ),
                      onPressed: widget.onOpenContents,
                    ),
                  if (widget.onHide != null)
                    IconButton(
                      tooltip: 'Hide panel',
                      icon: Icon(
                        Icons.chevron_right,
                        size: 17,
                        color: look.ink,
                      ),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints.tightFor(
                        width: 28,
                        height: 28,
                      ),
                      onPressed: widget.onHide,
                    ),
                ],
              ),
            ),
            PaceControlBar(controller: _pace, compact: true),
            Divider(height: 1, color: look.line),
            _legend(look),
            Expanded(
              child: Listener(
                key: _viewport,
                onPointerMove: (e) {
                  if (_drag == e.pointer) _moveTo(e.position.dy);
                },
                onPointerUp: (e) {
                  if (_drag == e.pointer) _endDrag();
                },
                onPointerCancel: (e) {
                  if (_drag == e.pointer) _endDrag();
                },
                child: ListView(
                  controller: _scroll,
                  key: const ValueKey('desktop-outline'),
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  children: [
                    for (final status in CourseStatus.values)
                      if (courses.any((c) => _status(c) == status)) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(12, 8, 8, 4),
                          child: Text(
                            _groupLabel(status),
                            style: TextStyle(
                              fontSize: 11,
                              color: look.muted,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        for (final course in courses.where(
                          (c) => _status(c) == status,
                        ))
                          ..._connect(look, _courseNodes(look, course)),
                      ],
                  ],
                ),
              ),
            ),
            _footer(look),
          ],
        );
      },
    );
  }

  // The next sibling at each depth determines which guides continue
  // through a subtree. Recompute from the visible rows after every toggle.
  Iterable<Widget> _connect(Look look, List<_TreeEntry> entries) {
    var mask = 0;
    final result = <Widget>[];
    for (var i = entries.length - 1; i >= 0; i--) {
      final entry = entries[i], depth = entry.depth;
      final children = i + 1 < entries.length && entries[i + 1].depth > depth;
      mask &= (1 << (depth + 1)) - 1;
      result.add(
        CustomPaint(
          painter: _BranchPainter(
            depth,
            mask,
            children,
            look.muted.withValues(alpha: .5),
          ),
          child: entry.row,
        ),
      );
      mask |= 1 << depth;
    }
    return result.reversed;
  }

  ({Widget cell, Clarity status}) _testBadge(
    Look look,
    Script script,
    int? section,
  ) {
    final store = widget.store, course = script.course;
    final score = store.best(course, section);
    final passed = testPassed(store, course, section);
    final running = store.running(course, section) != null;
    final status = passed
        ? Clarity.clear
        : score != null
        ? Clarity.unclear
        : Clarity.open;
    final text = running
        ? 'In progress'
        : passed
        ? 'Passed'
        : score == null
        ? 'Not taken'
        : 'Failed';
    final color = running
        ? look.accent
        : passed
        ? look.done
        : score == null
        ? look.muted
        : look.danger;
    final detail = score == null
        ? text
        : '$text · Best $score/${TestRules.of(script, section).count}';
    return (
      status: status,
      cell: Tooltip(
        message: detail,
        child: SizedBox(
          width: 78,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(
              text,
              key: ValueKey('test-status-${course.id}-${section ?? "final"}'),
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<_TreeEntry> _courseNodes(Look look, Course course) {
    final script = scripts[course.id];
    final hasScript = course.hasContent && script != null;
    final courseKey = 'course:${course.id}';
    final open =
        hasScript &&
        _isOpen(courseKey, fallback: widget.activeCourseId == course.id);
    final selected = widget.activeCourseId == course.id;
    final marks = hasScript
        ? marksOf(widget.store.unclear(course))
        : const <String, Marks>{};
    final allConcepts = hasScript ? conceptsOf(script) : const <String>[];
    final out = <_TreeEntry>[
      _treeRow(
        look,
        key: ValueKey('desktop-course-${course.id}'),
        title: course.title,
        active: selected,
        enabled: hasScript,
        indent: 0,
        leadingIcon: hasScript ? null : Icons.lock_outline,
        branchKey: hasScript ? courseKey : null,
        toggleKey: hasScript
            ? ValueKey('outline-toggle-course:${course.id}')
            : null,
        expanded: open,
        bold: true,
        onTap: hasScript ? () => widget.onOpenCourse?.call(course) : null,
        slotKey: courseKey,
        trailing: allConcepts.isEmpty
            ? null
            : _counts(look, marks, allConcepts, courseKey),
      ),
    ];

    if (!open) return out;

    for (var i = 0; i < script.sheets.length; i++) {
      out.addAll(_sheetNodes(look, course, script, i, marks));
    }

    if (course.hasContent) {
      out.add(
        _treeRow(
          look,
          key: ValueKey('outline-final:${course.id}'),
          slotKey: 'final:${course.id}',
          title: 'Final test',
          trailing: _testBadge(look, script, null),
          active: false,
          indent: 1,
          leadingIcon: Icons.assignment_outlined,
          onTap: () => widget.onOpenTest?.call(course, null),
        ),
      );
    }
    return out;
  }

  List<_TreeEntry> _sheetNodes(
    Look look,
    Course course,
    Script script,
    int index,
    Map<String, Marks> marks,
  ) {
    final sheet = script.sheets[index];
    final number = script.numberOf(index);
    final isCurrentCourse = widget.activeCourseId == course.id;
    final isCurrentSheet = isCurrentCourse && widget.activeSheetIndex == index;
    final sheetKey = 'sheet:${course.id}:$index';
    final open = _isOpen(sheetKey, fallback: isCurrentSheet);
    final sheetConcepts = conceptsIn(script, number);

    final out = <_TreeEntry>[
      _treeRow(
        look,
        key: ValueKey('desktop-sheet-${course.id}-$index'),
        title: '${script.heading} $number  ${sheet.title}',
        active: isCurrentSheet,
        indent: 1,
        branchKey: sheetKey,
        toggleKey: ValueKey('outline-toggle-sheet:${course.id}:$index'),
        expanded: open,
        onTap: () => widget.onOpenSheet?.call(course, index),
        slotKey: sheetKey,
        trailing: sheetConcepts.isNotEmpty
            ? _counts(look, marks, sheetConcepts, 'sheet:${course.id}:$index')
            : null,
      ),
    ];

    if (!open) return out;

    for (final lesson in sheet.lessons) {
      out.addAll(_lessonNodes(look, course, script, index, lesson, marks));
    }
    out.add(
      _treeRow(
        look,
        key: ValueKey('outline-test:${course.id}:$index'),
        slotKey: 'test:${course.id}:$index',
        title: 'Section test',
        trailing: _testBadge(look, script, number),
        active: false,
        indent: 2,
        leadingIcon: Icons.quiz_outlined,
        onTap: () => widget.onOpenTest?.call(course, number),
      ),
    );
    return out;
  }

  List<_TreeEntry> _lessonNodes(
    Look look,
    Course course,
    Script script,
    int sheetIndex,
    Lesson lesson,
    Map<String, Marks> marks,
  ) {
    final headings = lesson.general.whereType<HeadingBlock>().toList();
    final isCurrentCourse = widget.activeCourseId == course.id;
    final isCurrentLesson =
        isCurrentCourse && widget.activeLessonNumber == lesson.number;
    final lessonKey = 'lesson:${course.id}:${lesson.number}';
    final hasChildren = headings.isNotEmpty || lesson.worked != null;
    final open = hasChildren && _isOpen(lessonKey, fallback: isCurrentLesson);
    final members = conceptsOfLesson(script, lesson);

    final out = <_TreeEntry>[
      _treeRow(
        look,
        key: ValueKey('outline-lesson-${course.id}:${lesson.number}'),
        title: '${lesson.shown}  ${lesson.title}',
        active: isCurrentLesson,
        indent: 2,
        branchKey: hasChildren ? lessonKey : null,
        toggleKey: hasChildren
            ? ValueKey(
                isCurrentCourse
                    ? 'outline-toggle-lesson:${lesson.number}'
                    : 'outline-toggle-lesson:${course.id}:${lesson.number}',
              )
            : null,
        expanded: open,
        onTap: () =>
            widget.onOpenLesson?.call(course, sheetIndex, lesson.number),
        slotKey: lessonKey,
        trailing: members.isNotEmpty
            ? _counts(
                look,
                marks,
                members,
                isCurrentCourse
                    ? 'lesson:${lesson.number}'
                    : 'lesson:${course.id}:${lesson.number}',
              )
            : null,
      ),
    ];

    if (!open) return out;

    final ancestors = <({int level, bool open})>[];
    for (var i = 0; i < headings.length; i++) {
      final block = headings[i];
      while (ancestors.isNotEmpty && ancestors.last.level >= block.level) {
        ancestors.removeLast();
      }
      final nested =
          i + 1 < headings.length && headings[i + 1].level > block.level;
      final headingKey = 'heading:${course.id}:${block.id}';
      final headingOpen = _isOpen(headingKey, fallback: true);
      final isConcept = lesson.concepts.contains(block);
      final activeMark = isCurrentCourse && widget.activeMarkId == block.id;

      if (ancestors.every((p) => p.open)) {
        final subMembers = lesson.concepts
            .where(
              (c) =>
                  c.position == block.position ||
                  c.position.startsWith('${block.position}.'),
            )
            .map((c) => c.id);
        out.add(
          _treeRow(
            look,
            key: ValueKey('outline-mark-${course.id}:${block.id}'),
            title: '${lesson.shown}.${block.position}  ${block.title}',
            active: activeMark,
            indent: 2 + block.level,
            branchKey: nested ? headingKey : null,
            toggleKey: nested
                ? ValueKey('outline-toggle-heading:${block.id}')
                : null,
            expanded: nested && headingOpen,
            onTap: () => widget.onOpenMark?.call(course, sheetIndex, block.id),
            slotKey: '${course.id}/${block.id}',
            group: isConcept ? null : _groupSlot(course, subMembers),
            trailing: isConcept
                ? _counts(
                    look,
                    marks,
                    [block.id],
                    '${course.id}/${block.id}',
                    leaf: true,
                  )
                : subMembers.isNotEmpty
                ? _counts(look, marks, subMembers, 'heading:${block.id}')
                : null,
          ),
        );
      }
      if (nested) ancestors.add((level: block.level, open: headingOpen));
    }

    if (lesson.worked != null) {
      final id = workedId(lesson);
      out.add(
        _treeRow(
          look,
          key: ValueKey('outline-worked-${course.id}:${lesson.number}'),
          title: workedTitle,
          active: isCurrentCourse && widget.activeMarkId == id,
          indent: 3,
          onTap: () => widget.onOpenMark?.call(course, sheetIndex, id),
          slotKey: '${course.id}/$id',
          trailing: _counts(look, marks, [id], '${course.id}/$id', leaf: true),
        ),
      );
    }

    return out;
  }

  ({Widget cell, Clarity status}) _counts(
    Look look,
    Map<String, Marks> marks,
    Iterable<String> ids,
    String key, {
    bool leaf = false,
  }) {
    var open = 0, bad = 0;
    for (final id in ids) {
      final c = clarityOf(marks[id]);
      if (c == Clarity.open) open++;
      if (c == Clarity.unclear) bad++;
    }
    Widget cell(int n, bool wrong) => SizedBox(
      width: 34,
      child: n == 0
          ? null
          : Tooltip(
              message: wrong ? 'Incorrect' : 'Not checked',
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    wrong ? Icons.error_outline : Icons.radio_button_unchecked,
                    key: leaf
                        ? ValueKey('status-${wrong ? "unclear" : "open"}-$key')
                        : null,
                    size: 11,
                    color: wrong ? look.danger : look.muted,
                  ),
                  if (!leaf)
                    Flexible(
                      child: FittedBox(
                        child: Text(
                          '$n',
                          style: TextStyle(
                            color: wrong ? look.danger : look.muted,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
    );
    return (
      status: bad > 0
          ? Clarity.unclear
          : open > 0
          ? Clarity.open
          : Clarity.clear,
      cell: SizedBox(
        width: 68,
        key: ValueKey('outline-count-$key'),
        child: open + bad == 0
            ? Align(
                alignment: Alignment.centerRight,
                child: Icon(Icons.check_circle, size: 14, color: look.done),
              )
            : Row(children: [cell(open, false), cell(bad, true)]),
      ),
    );
  }

  StudySlot? _groupSlot(Course course, Iterable<String> ids) {
    final slots = ids.map((id) => _plan.slots['${course.id}/$id']).nonNulls;
    return slots.isEmpty ? null : StudySlot(slots.first.start, slots.last.end);
  }

  _TreeEntry _treeRow(
    Look look, {
    required String title,
    required bool active,
    required int indent,
    required String slotKey,
    StudySlot? group,
    Key? key,
    Key? toggleKey,
    String? branchKey,
    bool expanded = false,
    bool enabled = true,
    bool bold = false,
    IconData? leadingIcon,
    VoidCallback? onTap,
    ({Widget cell, Clarity status})? trailing,
  }) {
    final fg = active
        ? look.accent
        : enabled
        ? look.ink
        : look.muted;
    final slot = group ?? _plan.slots[slotKey];
    final cursor =
        !_cursorPlaced &&
        !expanded &&
        slot != null &&
        slot.contains(_ticks) &&
        _plan.hasActive &&
        _ticks < _plan.activeSeconds;
    // A zero-duration completed item at the same timestamp may lie on
    // either side of the cursor. Resolve ties in visible tree order.
    final traveled =
        expanded || slot == null || _cursorPlaced || !_plan.hasActive
        ? 0.0
        : slot.end <= _ticks
        ? 1.0
        : cursor
        ? slot.fraction(_ticks)
        : 0.0;
    final color = switch (trailing?.status) {
      Clarity.clear => look.done,
      Clarity.unclear => look.danger,
      _ => null,
    };
    if (cursor) _cursorPlaced = true;
    final date = slot == null || slot.start == slot.end
        ? null
        : _finish(slot.end);
    return (
      depth: indent,
      row: Builder(
        builder: (context) {
          if (!expanded &&
              slot != null &&
              slot.end > slot.start &&
              slot.start < _plan.activeSeconds) {
            _targets[slotKey] = (context: context, slot: slot);
          }
          return KeyedSubtree(
            key: ValueKey(slotKey),
            child: InkWell(
              key: key,
              onTap: onTap,
              child: Stack(
                children: [
                  Positioned(
                    top: 0,
                    bottom: 0,
                    left: 59,
                    child: ColoredBox(
                      color: look.line,
                      child: const SizedBox(width: 1),
                    ),
                  ),
                  if (color != null && traveled > 0)
                    Positioned(
                      top: 0,
                      bottom: 0,
                      left: 58,
                      width: 3,
                      child: IgnorePointer(
                        child: FractionallySizedBox(
                          key: ValueKey('trail-$slotKey'),
                          alignment: Alignment.topCenter,
                          heightFactor: traveled,
                          child: ColoredBox(color: color),
                        ),
                      ),
                    ),

                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: cursor ? 46 : 32),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 53,
                            child: date == null
                                ? null
                                : Tooltip(
                                    key: ValueKey('deadline-$slotKey'),
                                    message:
                                        '${dayLabel(date)} ${date.year} · ${clockLabel(date)}',
                                    child: Transform.translate(
                                      offset: Offset(
                                        0,
                                        cursor
                                            ? (slot.fraction(_ticks) < .5
                                                  ? 13
                                                  : -13)
                                            : 0,
                                      ),
                                      child: Text(
                                        timelineLabel(date, _now),
                                        textAlign: TextAlign.right,
                                        style: TextStyle(
                                          color: date.isBefore(_now)
                                              ? look.danger
                                              : active
                                              ? look.accent
                                              : look.muted,
                                          fontSize: 10.5,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                          ),
                          SizedBox(
                            width: 13,
                            child: Center(
                              child: Container(
                                width: bold ? 9 : 6,
                                height: bold ? 9 : 6,
                                decoration: BoxDecoration(
                                  color: active ? look.accent : look.background,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: active ? look.accent : look.muted,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: indent * 11.0),
                          if (branchKey != null)
                            SizedBox(
                              width: 19,
                              height: 28,
                              child: IconButton(
                                key: toggleKey,
                                tooltip: expanded
                                    ? 'Collapse $title'
                                    : 'Expand $title',
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                onPressed: () => _toggle(branchKey, expanded),
                                icon: Icon(
                                  expanded
                                      ? Icons.expand_more
                                      : Icons.chevron_right,
                                  size: 15,
                                  color: fg,
                                ),
                              ),
                            )
                          else
                            SizedBox(
                              width: 19,
                              child: leadingIcon == null
                                  ? null
                                  : Icon(leadingIcon, size: 13, color: fg),
                            ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: MathText(
                                title,
                                style: TextStyle(
                                  color: fg,
                                  fontSize: bold ? 13 : 12,
                                  fontWeight: bold || active
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                  height: 1.3,
                                ),
                              ),
                            ),
                          ),
                          if (trailing != null) trailing.cell,
                        ],
                      ),
                    ),
                  ),
                  if (cursor)
                    Positioned(
                      top: 0,
                      bottom: 0,
                      left: 0,
                      width: 68,
                      child: MouseRegion(
                        cursor: SystemMouseCursors.resizeUpDown,
                        child: Listener(
                          key: const ValueKey('cursor-handle'),
                          behavior: HitTestBehavior.opaque,
                          onPointerDown: _startDrag,
                          child: const SizedBox.expand(),
                        ),
                      ),
                    ),
                  if (cursor)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: CustomPaint(
                          key: const ValueKey('timeline-cursor'),
                          painter: _NowPainter(
                            slot.fraction(_ticks),
                            look.accent,
                            clockLabel(_now),
                            DefaultTextStyle.of(context).style.fontFamily,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

typedef _TreeEntry = ({int depth, Widget row});

class _BranchPainter extends CustomPainter {
  final int depth, mask;
  final bool children;
  final Color color;
  const _BranchPainter(this.depth, this.mask, this.children, this.color);
  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..color = color
      ..strokeWidth = 1;
    final mid = (size.height / 2).floor() + .5;
    double x(int level) => 75.5 + level * 11;
    for (var d = 1; d <= depth; d++) {
      final continues = (mask & (1 << d)) != 0;
      if (d == depth || continues) {
        canvas.drawLine(
          Offset(x(d - 1), 0),
          Offset(x(d - 1), continues ? size.height : mid),
          pen,
        );
      }
    }
    if (depth > 0)
      canvas.drawLine(
        Offset(x(depth - 1), mid),
        Offset(x(depth) - 5, mid),
        pen,
      );
    if (children)
      canvas.drawLine(
        Offset(x(depth), mid + 6),
        Offset(x(depth), size.height),
        pen,
      );
  }

  @override
  bool shouldRepaint(_BranchPainter old) =>
      depth != old.depth ||
      mask != old.mask ||
      children != old.children ||
      color != old.color;
}

class _NowPainter extends CustomPainter {
  final double fraction;
  final Color blue;
  final String label;
  final String? font;
  const _NowPainter(this.fraction, this.blue, this.label, this.font);
  @override
  void paint(Canvas canvas, Size size) {
    final y = fraction * size.height;
    final paint = Paint()
      ..color = blue
      ..strokeWidth = 1;
    canvas.drawCircle(Offset(59.5, y), 4, paint);
    for (double x = 64; x < size.width; x += 7) {
      canvas.drawLine(Offset(x, y), Offset(x + 3, y), paint);
    }
    final cy = y.clamp(8.0, size.height - 8.0);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(7, cy - 7.5, 46, 15),
        const Radius.circular(4),
      ),
      paint,
    );
    final text = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          fontFamily: font,
          color: Colors.black,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    text.paint(canvas, Offset(30 - text.width / 2, cy - text.height / 2));
    text.dispose();
  }

  @override
  bool shouldRepaint(_NowPainter old) =>
      old.fraction != fraction ||
      old.label != label ||
      old.blue != blue ||
      old.font != font;
}

/// Statistics view card showing adaptive pace integrated directly with V3 metrics.
class PaceSummaryCard extends StatelessWidget {
  const PaceSummaryCard({super.key, this.controller});
  final PaceController? controller;

  @override
  Widget build(BuildContext context) {
    final look = Look(context);
    final pace = controller ?? PaceController.instance;
    return ListenableBuilder(
      listenable: pace,
      builder: (context, _) => Container(
        key: const ValueKey('stats-adaptive-pace'),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: look.line),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Adaptive Pace',
              style: TextStyle(
                color: look.muted,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            PaceControlBar(controller: pace, compact: false),
          ],
        ),
      ),
    );
  }
}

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
                          Row(children: [
                            Icon(Icons.pause_circle_outline, size: 28, color: look.accent),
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
                          ]),
                          const SizedBox(height: 12),
                          Text(
                            'Your study timer and concept countdowns are frozen so idle and background time are excluded from your statistics.',
                            style: TextStyle(color: look.muted, fontSize: 13, height: 1.45),
                          ),
                          const SizedBox(height: 20),
                          Align(
                            alignment: Alignment.centerRight,
                            child: FilledButton.icon(
                              key: const ValueKey('inactivity-resume'),
                              onPressed: UseCounter.confirmResume,
                              icon: const Icon(Icons.play_arrow_rounded, size: 20),
                              label: const Text('Resume studying'),
                              style: FilledButton.styleFrom(
                                backgroundColor: look.accent,
                                foregroundColor: look.dark ? Colors.black : Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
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
        final state = pace.state;
        final eval = pace.evaluation;
        final locked = state.unlockedMax.index < StudyPace.intensive.index;
        return Padding(
          key: const ValueKey('pace-control-bar'),
          padding: EdgeInsets.fromLTRB(compact ? 10 : 0, compact ? 8 : 0, compact ? 10 : 0, compact ? 8 : 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(children: [
                Text(
                  'Pace',
                  style: TextStyle(color: look.muted, fontSize: compact ? 11 : 13, fontWeight: FontWeight.w600),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    eval.actualRate != null && eval.ratioPercent != null
                      ? '${eval.actualRate!.toStringAsFixed(1)} / ${eval.targetRate.toStringAsFixed(1)} c/h · ${eval.ratioPercent}%'
                      : 'Target ${eval.targetRate.toStringAsFixed(1)} c/h · Calibrating (${eval.samples}/${eval.needed}h)',
                    key: const ValueKey('pace-monitor-text'),
                    textAlign: TextAlign.right,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: eval.ratio == null
                        ? look.muted
                        : eval.ratio! >= PaceConfig.increaseRatio
                          ? look.done
                          : eval.ratio! <= PaceConfig.decreaseRatio
                            ? look.danger
                            : look.accent,
                      fontSize: compact ? 10.5 : 12,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ]),
              const SizedBox(height: 6),
              Wrap(
                spacing: 4,
                runSpacing: 4,
                children: [
                  for (final level in StudyPace.values)
                    _PaceChip(
                      pace: level,
                      selected: state.selected == level,
                      locked: state.isLocked(level),
                      tooltip: pace.lockReason(level),
                      compact: compact,
                      onTap: state.isLocked(level) ? null : () => pace.selectPace(level),
                    ),
                ],
              ),
              if (locked) ...[
                const SizedBox(height: 5),
                Row(children: [
                  Icon(Icons.lock_outline, size: 12, color: look.wrong),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      'Faster paces locked · ${state.reliableStreak}/${PaceConfig.unlockStreakRequired} reliable hours to unlock next',
                      key: const ValueKey('pace-lock-status'),
                      style: TextStyle(color: look.wrong, fontSize: 10.5),
                    ),
                  ),
                ]),
              ],
              if (state.suggestedIncrease case final suggested?) ...[
                const SizedBox(height: 7),
                Container(
                  key: const ValueKey('pace-suggestion-banner'),
                  padding: const EdgeInsets.fromLTRB(9, 7, 7, 7),
                  decoration: BoxDecoration(
                    color: look.doneBackground,
                    border: Border.all(color: look.done.withValues(alpha: 0.55)),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Ahead of ${state.selected.label} pace${eval.ratioPercent != null ? ' (${eval.ratioPercent}%)' : ''}. Switch to ${suggested.label}?',
                        style: TextStyle(color: look.ink, fontSize: 11.5, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 5),
                      Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                        TextButton(
                          key: const ValueKey('pace-suggestion-dismiss'),
                          onPressed: pace.dismissSuggestion,
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            foregroundColor: look.muted,
                          ),
                          child: const Text('Keep', style: TextStyle(fontSize: 11.5)),
                        ),
                        const SizedBox(width: 4),
                        FilledButton(
                          key: const ValueKey('pace-suggestion-accept'),
                          onPressed: pace.acceptSuggestion,
                          style: FilledButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            backgroundColor: look.done,
                            foregroundColor: look.dark ? Colors.black : Colors.white,
                          ),
                          child: Text('Switch to ${suggested.label}', style: const TextStyle(fontSize: 11.5)),
                        ),
                      ]),
                    ],
                  ),
                ),
              ],
              if (state.forcedNotice case final notice?) ...[
                const SizedBox(height: 7),
                Container(
                  key: const ValueKey('pace-forced-banner'),
                  padding: const EdgeInsets.fromLTRB(9, 7, 7, 7),
                  decoration: BoxDecoration(
                    color: look.danger.withValues(alpha: look.dark ? 0.16 : 0.08),
                    border: Border.all(color: look.danger.withValues(alpha: 0.6)),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Pace reduced: ${notice.from.label} → ${notice.to.label}',
                        style: TextStyle(color: look.danger, fontSize: 11.5, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Sustained slower pace (${notice.ratioPercent.round()}%). Deadlines updated and faster levels locked until performance stabilizes.',
                        style: TextStyle(color: look.ink, fontSize: 11, height: 1.35),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          key: const ValueKey('pace-forced-dismiss'),
                          onPressed: pace.dismissForcedNotice,
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            foregroundColor: look.danger,
                          ),
                          child: const Text('OK', style: TextStyle(fontSize: 11.5)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _PaceChip extends StatelessWidget {
  const _PaceChip({
    required this.pace,
    required this.selected,
    required this.locked,
    required this.tooltip,
    required this.compact,
    required this.onTap,
  });

  final StudyPace pace;
  final bool selected;
  final bool locked;
  final String tooltip;
  final bool compact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final look = Look(context);
    final bg = selected
      ? look.accent
      : locked
        ? look.line.withValues(alpha: look.dark ? 0.35 : 0.5)
        : Colors.transparent;
    final fg = selected
      ? (look.dark ? Colors.black : Colors.white)
      : locked
        ? look.muted
        : look.ink;
    final border = selected ? look.accent : look.line;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        key: ValueKey('pace-option-${pace.name}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(5),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: compact ? 7 : 10, vertical: compact ? 4 : 6),
          decoration: BoxDecoration(
            color: bg,
            border: Border.all(color: border),
            borderRadius: BorderRadius.circular(5),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (locked) ...[
              Icon(Icons.lock_outline, size: compact ? 10 : 12, color: fg),
              const SizedBox(width: 3),
            ],
            Text(
              pace.label,
              style: TextStyle(
                color: fg,
                fontSize: compact ? 10.5 : 12,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Unified hierarchical right-hand panel combining Courses and Contents into
/// one expandable tree with right-aligned difficulty/workload/pace deadlines.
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
  final void Function(Course course, int sheetIndex, String lessonNumber)? onOpenLesson;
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

  bool _isOpen(String key, {bool fallback = false}) => _expanded[key] ?? fallback;

  void _toggle(String key, bool current) {
    setState(() => _expanded[key] = !current);
  }

  CourseStatus _status(Course c) => statusOf(c, widget.store);
  String _groupLabel(CourseStatus s) => s == CourseStatus.ready ? 'Can do' : s.label;

  @override
  Widget build(BuildContext context) {
    final look = Look(context);
    return ListenableBuilder(
      listenable: Listenable.merge([
        widget.store.unclearRevision,
        _pace,
        UseCounter.running,
        UseCounter.pausedForInactivity,
      ]),
      builder: (context, _) {
        final activeScript = widget.activeCourseId == null ? null : scripts[widget.activeCourseId!];
        final activeSheetNum = activeScript != null && widget.activeSheetIndex != null && widget.activeSheetIndex! < activeScript.sheets.length
            ? activeScript.numberOf(widget.activeSheetIndex!)
            : null;
        final activeSheetConcepts = activeScript != null && activeSheetNum != null
            ? conceptsIn(activeScript, activeSheetNum)
            : const <String>[];
        final activeMarks = activeScript == null ? const <String, Marks>{} : marksOf(widget.store.unclear(activeScript.course));
        final clearCount = activeSheetConcepts.where((id) => clarityOf(activeMarks[id]) == Clarity.clear).length;

        return Column(
          key: const ValueKey('desktop-merged-panel'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header bar (no separate Courses / Contents tabs).
            Container(
              height: 36,
              padding: const EdgeInsets.only(left: 12, right: 4),
              decoration: BoxDecoration(border: Border(bottom: BorderSide(color: look.line))),
              child: Row(children: [
                Expanded(
                  child: Text(
                    'Courses & Contents',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: look.ink, fontSize: 12.5, fontWeight: FontWeight.w700),
                  ),
                ),
                if (widget.onOpenContents != null)
                  IconButton(
                    tooltip: 'All contents and review',
                    icon: Icon(Icons.list, size: 17, color: look.muted),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints.tightFor(width: 28, height: 28),
                    onPressed: widget.onOpenContents,
                  ),
                if (widget.onHide != null)
                  IconButton(
                    tooltip: 'Hide panel',
                    icon: Icon(Icons.chevron_right, size: 17, color: look.ink),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints.tightFor(width: 28, height: 28),
                    onPressed: widget.onHide,
                  ),
              ]),
            ),
            PaceControlBar(controller: _pace, compact: true),
            Divider(height: 1, color: look.line),
            Expanded(
              child: ListView(
                key: const ValueKey('desktop-outline'),
                padding: const EdgeInsets.symmetric(vertical: 6),
                children: [
                  for (final status in CourseStatus.values)
                    if (courses.any((c) => _status(c) == status)) ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 8, 8, 4),
                        child: Text(
                          _groupLabel(status),
                          style: TextStyle(fontSize: 11, color: look.muted, fontWeight: FontWeight.w600),
                        ),
                      ),
                      for (final course in courses.where((c) => _status(c) == status))
                        ..._courseNodes(look, course),
                    ],
                ],
              ),
            ),
            if (activeSheetConcepts.isNotEmpty) ...[
              Divider(height: 1, color: look.line),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 9, 12, 11),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Row(children: [
                    Expanded(
                      child: Text(
                        'Section progress  $clearCount / ${activeSheetConcepts.length}',
                        style: TextStyle(color: look.ink, fontSize: 11.5),
                      ),
                    ),
                    Text(
                      formatDeadline(remainingDeadlineSum(
                        activeScript!,
                        activeSheetConcepts,
                        _pace.selected,
                        activeMarks,
                        _pace.state.elapsedSeconds,
                      )),
                      key: const ValueKey('desktop-section-remaining'),
                      style: TextStyle(
                        color: look.accent,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ]),
                  const SizedBox(height: 6),
                  LinearProgressIndicator(
                    value: clearCount / activeSheetConcepts.length,
                    minHeight: 4,
                    backgroundColor: look.line,
                    color: look.accent,
                  ),
                ]),
              ),
            ],
          ],
        );
      },
    );
  }

  List<Widget> _courseNodes(Look look, Course course) {
    final script = scripts[course.id];
    final hasScript = course.hasContent && script != null;
    final courseKey = 'course:${course.id}';
    final open = hasScript && _isOpen(courseKey, fallback: widget.activeCourseId == course.id);
    final selected = widget.activeCourseId == course.id;
    final marks = hasScript ? marksOf(widget.store.unclear(course)) : const <String, Marks>{};
    final allConcepts = hasScript ? conceptsOf(script) : const <String>[];
    final courseRemaining = hasScript && allConcepts.isNotEmpty
        ? remainingDeadlineSum(script, allConcepts, _pace.selected, marks, _pace.state.elapsedSeconds)
        : null;

    final out = <Widget>[
      _treeRow(
        look,
        key: ValueKey('desktop-course-${course.id}'),
        title: course.title,
        active: selected,
        enabled: hasScript,
        indent: 0,
        leadingIcon: hasScript ? null : Icons.lock_outline,
        branchKey: hasScript ? courseKey : null,
        toggleKey: hasScript ? ValueKey('outline-toggle-course:${course.id}') : null,
        expanded: open,
        bold: true,
        onTap: hasScript ? () => widget.onOpenCourse?.call(course) : null,
        trailing: courseRemaining != null && courseRemaining.inSeconds > 0
            ? _deadlineBadge(look, formatDeadline(courseRemaining), muted: true, key: ValueKey('deadline-course:${course.id}'))
            : null,
      ),
    ];

    if (!open) return out;

    for (var i = 0; i < script.sheets.length; i++) {
      out.addAll(_sheetNodes(look, course, script, i, marks));
    }

    if (course.hasContent) {
      out.add(_treeRow(
        look,
        key: ValueKey('outline-final:${course.id}'),
        title: 'Final test',
        active: false,
        indent: 1,
        leadingIcon: Icons.assignment_outlined,
        onTap: () => widget.onOpenTest?.call(course, null),
      ));
    }
    return out;
  }

  List<Widget> _sheetNodes(Look look, Course course, Script script, int index, Map<String, Marks> marks) {
    final sheet = script.sheets[index];
    final number = script.numberOf(index);
    final isCurrentCourse = widget.activeCourseId == course.id;
    final isCurrentSheet = isCurrentCourse && widget.activeSheetIndex == index;
    final sheetKey = 'sheet:${course.id}:$index';
    final open = _isOpen(sheetKey, fallback: isCurrentSheet);
    final sheetConcepts = conceptsIn(script, number);

    final out = <Widget>[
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
        trailing: sheetConcepts.isNotEmpty
            ? _summaryTrailing(look, script, marks, sheetConcepts, 'sheet:${course.id}:$index')
            : null,
      ),
    ];

    if (!open) return out;

    for (final lesson in sheet.lessons) {
      out.addAll(_lessonNodes(look, course, script, index, lesson, marks));
    }
    out.add(_treeRow(
      look,
      key: ValueKey('outline-test:${course.id}:$index'),
      title: 'Section test',
      active: false,
      indent: 2,
      leadingIcon: Icons.quiz_outlined,
      onTap: () => widget.onOpenTest?.call(course, number),
    ));
    return out;
  }

  List<Widget> _lessonNodes(Look look, Course course, Script script, int sheetIndex, Lesson lesson, Map<String, Marks> marks) {
    final headings = lesson.general.whereType<HeadingBlock>().toList();
    final isCurrentCourse = widget.activeCourseId == course.id;
    final isCurrentLesson = isCurrentCourse && widget.activeLessonNumber == lesson.number;
    final lessonKey = 'lesson:${course.id}:${lesson.number}';
    final hasChildren = headings.isNotEmpty || lesson.worked != null;
    final open = hasChildren && _isOpen(lessonKey, fallback: isCurrentLesson);
    final members = conceptsOfLesson(script, lesson);

    final out = <Widget>[
      _treeRow(
        look,
        key: ValueKey('outline-lesson-${course.id}:${lesson.number}'),
        title: '${lesson.shown}  ${lesson.title}',
        active: isCurrentLesson,
        indent: 2,
        branchKey: hasChildren ? lessonKey : null,
        toggleKey: hasChildren
            ? ValueKey(isCurrentCourse ? 'outline-toggle-lesson:${lesson.number}' : 'outline-toggle-lesson:${course.id}:${lesson.number}')
            : null,
        expanded: open,
        onTap: () => widget.onOpenLesson?.call(course, sheetIndex, lesson.number),
        trailing: members.isNotEmpty
            ? _summaryTrailing(look, script, marks, members, isCurrentCourse ? 'lesson:${lesson.number}' : 'lesson:${course.id}:${lesson.number}')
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
      final nested = i + 1 < headings.length && headings[i + 1].level > block.level;
      final headingKey = 'heading:${course.id}:${block.id}';
      final headingOpen = _isOpen(headingKey, fallback: true);
      final isConcept = lesson.concepts.contains(block);
      final activeMark = isCurrentCourse && widget.activeMarkId == block.id;

      if (ancestors.every((p) => p.open)) {
        final subMembers = lesson.concepts
            .where((c) => c.position == block.position || c.position.startsWith('${block.position}.'))
            .map((c) => c.id);
        out.add(_treeRow(
          look,
          key: ValueKey('outline-mark-${course.id}:${block.id}'),
          title: '${lesson.shown}.${block.position}  ${block.title}',
          active: activeMark,
          indent: 2 + block.level,
          branchKey: nested ? headingKey : null,
          toggleKey: nested ? ValueKey('outline-toggle-heading:${block.id}') : null,
          expanded: headingOpen,
          onTap: () => widget.onOpenMark?.call(course, sheetIndex, block.id),
          trailing: isConcept
              ? _conceptDeadline(look, script, block.id, marks, isCurrentCourse)
              : subMembers.isNotEmpty
                  ? _counts(look, marks, subMembers, 'heading:${block.id}')
                  : null,
        ));
      }
      if (nested) ancestors.add((level: block.level, open: headingOpen));
    }

    if (lesson.worked != null) {
      final id = workedId(lesson);
      out.add(_treeRow(
        look,
        key: ValueKey('outline-worked-${course.id}:${lesson.number}'),
        title: workedTitle,
        active: isCurrentCourse && widget.activeMarkId == id,
        indent: 3,
        onTap: () => widget.onOpenMark?.call(course, sheetIndex, id),
        trailing: _conceptDeadline(look, script, id, marks, isCurrentCourse),
      ));
    }

    return out;
  }

  /// Far-right trailing cell for an individual concept or worked example:
  /// status icon (error / not checked) on the left, deadline/countdown to its right.
  Widget _conceptDeadline(Look look, Script script, String id, Map<String, Marks> marks, bool isCurrentCourse) {
    final clarity = clarityOf(marks[id]);
    final conceptKey = '${script.course.id}/$id';
    final isActive = isCurrentCourse && _pace.activeConceptKey == conceptKey;
    final paused = UseCounter.pausedForInactivity.value || !UseCounter.running.value;

    if (clarity == Clarity.clear) {
      return Icon(Icons.check_circle, size: 13, color: look.done, key: ValueKey('deadline-done-$conceptKey'));
    }

    final remaining = _pace.remainingSeconds(script, id);
    final limit = _pace.deadlineFor(script, id);
    final overdue = remaining < 0;
    final text = isActive ? formatCountdown(remaining) : formatDeadline(limit);
    final color = overdue
        ? look.danger
        : isActive
            ? (paused ? look.wrong : look.accent)
            : clarity == Clarity.unclear
                ? look.danger.withValues(alpha: 0.9)
                : look.muted;
    final statusIcon = clarity == Clarity.unclear
        ? Icon(Icons.error_outline, size: 12, color: look.danger, key: ValueKey('status-unclear-$conceptKey'))
        : Icon(Icons.radio_button_unchecked, size: 12, color: look.muted, key: ValueKey('status-open-$conceptKey'));
    final difficulty = conceptDifficulty(script, id);
    final diffLabel = difficulty >= 1.35 ? 'Hard' : difficulty >= 1.1 ? 'Medium' : 'Light';
    return Tooltip(
      message: '$diffLabel · Limit ${formatDeadline(limit)} at ${_pace.selected.label} pace'
          '${isActive ? (paused ? ' (paused)' : ' (running)') : ''}',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          statusIcon,
          const SizedBox(width: 5),
          _deadlineBadge(
            look,
            text,
            color: color,
            highlighted: isActive,
            key: ValueKey('deadline-$conceptKey'),
          ),
        ],
      ),
    );
  }

  /// Combines clarity counts (error / unchecked icons) with remaining deadline to their right.
  Widget? _summaryTrailing(Look look, Script script, Map<String, Marks> marks, Iterable<String> ids, String key) {
    final counts = _counts(look, marks, ids, key);
    if (counts == null) return null;
    final remaining = remainingDeadlineSum(script, ids, _pace.selected, marks, _pace.state.elapsedSeconds);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        counts,
        if (remaining.inSeconds > 0) ...[
          const SizedBox(width: 6),
          _deadlineBadge(look, formatDeadline(remaining), muted: true, key: ValueKey('deadline-sum-$key')),
        ],
      ],
    );
  }

  Widget _deadlineBadge(Look look, String text, {Color? color, bool muted = false, bool highlighted = false, Key? key}) =>
      Container(
        key: key,
        padding: EdgeInsets.symmetric(horizontal: highlighted ? 5 : 2, vertical: highlighted ? 1.5 : 0),
        decoration: highlighted
            ? BoxDecoration(
                color: (color ?? look.accent).withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(4),
              )
            : null,
        child: Text(
          text,
          softWrap: false,
          style: TextStyle(
            color: color ?? (muted ? look.muted : look.accent),
            fontSize: 10.5,
            fontWeight: highlighted ? FontWeight.w700 : FontWeight.w500,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      );

  Widget? _counts(Look look, Map<String, Marks> marks, Iterable<String> ids, String key) {
    final states = ids.map((id) => clarityOf(marks[id])).toList();
    final wrong = states.where((s) => s == Clarity.unclear).length;
    final unchecked = states.where((s) => s == Clarity.open).length;
    if (wrong == 0 && unchecked == 0) return null;
    Widget pair(IconData icon, int count, Color color, String label) => Tooltip(
      message: '$count $label',
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 11, color: color),
        const SizedBox(width: 2),
        Text('$count', style: TextStyle(color: color, fontSize: 10.5, fontFeatures: const [FontFeature.tabularFigures()])),
      ]),
    );
    return Row(
      key: ValueKey('outline-count-$key'),
      mainAxisSize: MainAxisSize.min,
      children: [
        if (wrong > 0) pair(Icons.error_outline, wrong, look.danger, 'unclear'),
        if (wrong > 0 && unchecked > 0) const SizedBox(width: 5),
        if (unchecked > 0) pair(Icons.radio_button_unchecked, unchecked, look.muted, 'unchecked'),
      ],
    );
  }

  Widget _treeRow(
    Look look, {
    required String title,
    required bool active,
    required int indent,
    Key? key,
    Key? toggleKey,
    String? branchKey,
    bool expanded = false,
    bool enabled = true,
    bool bold = false,
    IconData? leadingIcon,
    VoidCallback? onTap,
    Widget? trailing,
  }) {
    final fg = active ? look.accent : enabled ? look.ink : look.muted;
    return InkWell(
      key: key,
      onTap: onTap,
      mouseCursor: onTap == null ? SystemMouseCursors.basic : SystemMouseCursors.click,
      hoverColor: Colors.transparent,
      child: Container(
        decoration: BoxDecoration(
          border: Border(left: BorderSide(color: active ? look.accent : Colors.transparent, width: 2.5)),
        ),
        padding: EdgeInsets.fromLTRB(4 + indent * 10.0, 3, 8, 3),
        constraints: const BoxConstraints(minHeight: 30),
        child: Row(children: [
          if (branchKey != null)
            SizedBox(
              width: 22,
              height: 24,
              child: IconButton(
                key: toggleKey,
                tooltip: expanded ? 'Collapse $title' : 'Expand $title',
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () => _toggle(branchKey, expanded),
                icon: Icon(expanded ? Icons.expand_more : Icons.chevron_right, size: 15, color: look.ink),
              ),
            )
          else if (leadingIcon != null)
            SizedBox(width: 22, child: Icon(leadingIcon, size: 14, color: fg))
          else
            const SizedBox(width: 22),
          Expanded(
            child: MathText(
              title,
              style: TextStyle(
                color: fg,
                fontSize: bold ? 12.5 : 12,
                fontWeight: bold || active ? FontWeight.w600 : FontWeight.w400,
                height: 1.3,
              ),
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 6),
            trailing,
          ],
        ]),
      ),
    );
  }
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
              style: TextStyle(color: look.muted, fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),
            PaceControlBar(controller: pace, compact: false),
          ],
        ),
      ),
    );
  }
}

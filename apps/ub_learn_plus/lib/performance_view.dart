import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'look.dart';
import 'maths.dart';
import 'performance.dart';
import 'performance_model.dart';
import 'performance_watch.dart';
import 'progress_store.dart';
import 'study_metrics.dart';
import 'rates.dart';
import 'rates_view.dart';
import 'stats.dart' show StatsTab, spent;

Color colorOf(Look look, HourState state) => switch (state) {
  HourState.drop => look.danger, HourState.peak => look.done, HourState.normal => look.accent, _ => look.outline };
String _percent(double value) => '${(value * 100).round()} %';
String _hours(num hours) => hours == hours.roundToDouble() ? '${hours.round()} h' : '${hours.toStringAsFixed(1)} h';

/// The performance: now and on one day, over time, and why it dropped. Each of them has its own [tab]. Every part shows itself as soon as there is
/// enough to show; until then one line says how far it is.
class PerformanceView extends StatelessWidget {
  final ProgressStore store;
  final Insight insight;
  final StatsTab tab;
  /// The hours of the chosen day, which the page of the statistics draws.
  final Widget day;
  final String Function(DateTime day) date;
  const PerformanceView(this.store, this.insight, {super.key, required this.tab, required this.day, required this.date});

  @override
  Widget build(BuildContext context) {
    final look = Look(context), one = insight;
    Widget part(Widget child) => Padding(padding: const EdgeInsets.only(bottom: StatsTab.space), child: child);
    final rated = one.rated.length, risk = one.risk, helps = one.causes.helps, counts = one.causes.counts, drops = one.samples.where((one) => one.drop).length;
    final back = [for (final slump in one.slumps) if (slump.back != null) slump];
    final waiting = [
      if (tab == StatsTab.today && one.normal == null) ('Your normal', rated, Normal.least, 'hours'),
      if (tab == StatsTab.times && rated < Insight.leastForTimes) ('Best times', rated, Insight.leastForTimes, 'hours'),
      if (tab == StatsTab.drops) ...[
        if (risk == null) rated < Risk.least ? ('Prediction', rated, Risk.least, 'hours') : ('Prediction', math.min(drops, Risk.drops), Risk.drops, 'drops'),
        if (helps.isEmpty) ('What helps you', 0, 1, 'answer'),
      ],
    ];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      ...switch (tab) {
        StatsTab.today => [
          part(_StudyMetricsView(Rates.of(one))),
          part(_Now(one)),
          part(_Doing(store, one)),
          HelpQuestion(store, one),
          part(day),
          if (rated > 0) part(_peaks(look)),
        ],
        StatsTab.times => [
          if (rated >= Insight.leastForTimes) part(_times(look)),
          if (one.days.length > 1) part(_trend()),
          if (one.after.isNotEmpty) part(_Section('Your performance after', [_Rows([for (final (:what, :ratio, count: _) in one.after) (what.title, ratio, _percent(ratio))])], note: '100 % is normal', key: const ValueKey('performance-after'))),
          if (one.normal != null) part(_normal(one.normal!)),
        ],
        StatsTab.drops => [
          if (risk != null) part(_prediction(look, risk)),
          if (counts.isNotEmpty) part(_Section('Why it dropped', [_Rows([for (final (cause, count) in counts) (cause.title, count.toDouble(), '$count×')])], key: const ValueKey('performance-causes'))),
          if (helps.isNotEmpty) part(_Section('What helps you', [
            _Rows([for (final help in helps) (help.help.title, help.gain, '+${help.gain.round()} % / h')], color: look.done),
          ], note: 'How fast your performance came back', key: const ValueKey('performance-helps'))),
          if (back.isNotEmpty) part(_recovery(back)),
        ],
        _ => const [],
      },
      if (waiting.isNotEmpty) part(Column(key: const ValueKey('performance-waiting'), crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('Still learning about you', style: TextStyle(color: look.ink, fontSize: 16, height: 1.3, fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        _Rows([for (final (name, have, need, unit) in waiting) (name, have / need, '$have / $need $unit')], most: 1),
      ])),
    ]);
  }

  Widget _peaks(Look look) {
    final best = insight.best!, peaks = insight.peaks.values.fold(0, (sum, count) => sum + count);
    Widget fact(String value, String name, [Color? color]) => Expanded(child: Column(children: [
      FittedBox(fit: BoxFit.scaleDown, child: Text(value, softWrap: false, style: TextStyle(color: color ?? look.ink, fontSize: 17, height: 1.3, fontWeight: FontWeight.w700))),
      FittedBox(fit: BoxFit.scaleDown, child: Text(name, softWrap: false, style: TextStyle(color: look.muted, fontSize: 12, height: 1.3))),
    ]));
    return Row(key: const ValueKey('performance-peaks'), children: [
      fact('$peaks', peaks == 1 ? 'peak' : 'peaks', peaks == 0 ? null : look.done),
      fact(paceText(best.work), 'best hour'),
      fact(clockOf(best.start.hour), date(best.start)),
    ]);
  }

  /// The mean of each day, and a line that follows them slowly.
  Widget _trend() {
    final days = [for (final (day, value) in insight.days) if (insight.now.difference(day).inDays < 30) (day, value)];
    if (days.length < 2) return const SizedBox.shrink();
    final first = days.first.$1, length = days.last.$1.difference(first).inHours / 24 + 1, top = days.map((one) => one.$2).reduce(math.max);
    double x(DateTime day) => (day.difference(first).inHours / 24).round() + .5;
    var mean = days.first.$2;
    final change = insight.change;
    return Plot('Performance each day', key: const ValueKey('performance-trend'), right: length, top: math.max(.1, top * 1.12),
      dots: [for (final (day, value) in days) (x(day), value)], curve: [for (final (day, value) in days) (x(day), mean += .35 * (value - mean))],
      high: change == null ? '${paceText(top)} concepts / h' : change.abs() < .01 ? 'Like last week' : '${change < 0 ? '−' : '+'}${_percent(change.abs())} this week', from: date(first), to: date(days.last.$1));
  }

  Widget _times(Look look) {
    final hours = insight.byHour, top = math.max(1.3, hours.nonNulls.reduce(math.max)) * 1.08, good = insight.goodTimes, weak = insight.weakTime;
    final lengths = insight.byLength, longest = lengths.nonNulls.isEmpty ? 1.0 : lengths.nonNulls.reduce(math.max);
    bool best(int hour) => good.any((time) => hour >= time.$1 && hour < time.$2);
    String range(int from, int to) => '${clockOf(from)} – ${clockOf(to)}';
    Widget time(String name, String text, Color color) => Padding(padding: const EdgeInsets.only(top: 6), child: Text.rich(TextSpan(children: [
      TextSpan(text: '$name  ', style: TextStyle(color: look.muted)), TextSpan(text: text, style: TextStyle(color: color, fontWeight: FontWeight.w700))]),
      textAlign: TextAlign.center, style: const TextStyle(fontSize: 15, height: 1.35)));
    return _Section('When to learn', [
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Plot('Performance by time of day', right: 24, top: top, wide: 1, level: 1,
          columns: [for (final (hour, value) in hours.indexed) if (value != null) (hour + .5, value)],
          tints: [for (final (hour, value) in hours.indexed) if (value != null) best(hour) ? look.done : hour == weak ? look.danger : look.accent.withValues(alpha: .6)],
          high: 'Line: normal', from: '0:00', to: '24:00'),
        if (good.isNotEmpty) time('Best', good.map((one) => range(one.$1, one.$2)).join('  ·  '), look.done),
        if (weak != null) time('Weak', range(weak, weak + 1), look.danger),
      ]),
      if (lengths.nonNulls.length > 1) Plot('By hours without a break', right: 4, top: math.max(1, longest) * 1.25, wide: .62,
        columns: [for (final (i, value) in lengths.indexed) (i + .5, value ?? 0)],
        labels: [for (final (i, name) in const ['1st hour', '2nd', '3rd', 'later'].indexed) (lengths[i] == null ? '–' : _percent(lengths[i]!), name)]),
    ], key: const ValueKey('performance-times'));
  }

  Widget _prediction(Look look, Risk risk) {
    final next = [for (var ahead = 1; ahead <= 6; ahead++) hourOf(insight.now, ahead)], chances = [for (final hour in next) insight.riskAt(hour)!];
    final worst = next[chances.indexOf(chances.reduce(math.max))], causes = insight.causes.at(worst).take(3), gain = risk.gain;
    return _Section('Logistic regression', [
      Plot('Risk of a drop in the next hours', right: 6, top: 1, wide: .62, columns: [for (final (i, one) in chances.indexed) (i + .5, one)],
        tints: [for (final one in chances) one >= .5 ? look.danger : look.accent.withValues(alpha: .6)],
        labels: [for (final (i, hour) in next.indexed) (_percent(chances[i]), clockOf(hour.hour))]),
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('Likely cause at ${clockOf(worst.hour)}', style: TextStyle(color: look.muted, fontSize: 14, height: 1.3)),
        _Rows([for (final (cause, share) in causes) (cause.title, share, _percent(share))], most: 1),
      ]),
    ], note: gain == null ? null : gain > 0 ? '${_percent(gain)} better than a guess so far' : 'Not better than a guess yet', key: const ValueKey('performance-risk'));
  }

  Widget _recovery(List<Slump> back) {
    final last = back.skip(math.max(0, back.length - 12)).toList(), most = last.map((one) => one.hours).reduce(math.max);
    return Plot('Time until you were back', key: const ValueKey('performance-recovery'), right: last.length.toDouble(), top: most * 1.08, wide: math.min(1, last.length / 8), columns: [for (final (i, one) in last.indexed) (i + .5, one.hours.toDouble())],
      high: 'Usually ${_hours(insight.recovery!)}', from: date(last.first.from), to: last.length == 1 ? '' : date(last.last.from));
  }

  /// The hours that the normal performance comes from.
  Widget _normal(Normal normal) {
    final all = [for (final one in insight.rated.reversed.take(Normal.most)) one.work], most = math.max(all.reduce(math.max), normal.high) * 1.05;
    const count = 12;
    final columns = List.filled(count, 0), wide = most / count;
    for (final one in all) { columns[math.min(count - 1, one ~/ wide)]++; }
    return _Section('Median and MAD', [
      Plot('Your last ${all.length} hours', right: most, top: columns.reduce(math.max) * 1.08, wide: wide, columns: [for (final (i, one) in columns.indexed) ((i + .5) * wide, one.toDouble())],
        area: (normal.low, normal.high), mark: normal.middle, high: 'Green: normal', from: '0', to: '${paceText(most)} concepts / h'),
    ], key: const ValueKey('performance-normal'));
  }
}

/// Independent indicators for the latest complete hour; no health diagnosis.
class _StudyMetricsView extends StatelessWidget {
  final Rates rates;
  const _StudyMetricsView(this.rates);

  @override
  Widget build(BuildContext context) {
    final look = Look(context);
    final metrics = rates.metrics;
    String percent(double? value) => value == null ? '—' : '${(value * 100).round()}%';
    String efficiency(double? value) => value == null ? '—' : '${value.toStringAsFixed(1)} concepts/h';
    Widget tile(String title, String key, StudyMetric metric, String Function(double?) format, String sampleUnit) {
      final state = metric.state;
      final color = switch (state) {
        StudyMetricState.drop => look.danger,
        StudyMetricState.warning => look.wrong,
        StudyMetricState.normal => look.accent,
        _ => look.muted,
      };
      final description = switch (state) {
        StudyMetricState.insufficient when metric.samples < metric.needed =>
          'Learning baseline: ${metric.samples}/${metric.needed} $sampleUnit',
        StudyMetricState.insufficient when key == 'efficiency' && metrics.activeSeconds < StudyMetrics.minimumActive =>
          'Need 30 min study for comparison',
        StudyMetricState.insufficient => 'No reliable comparison yet',
        StudyMetricState.notExpected => 'No study expected',
        StudyMetricState.normal => 'Within usual range',
        StudyMetricState.warning || StudyMetricState.drop =>
          '${(metric.decrease! * 100).round()}% below usual',
      };
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(border: Border.all(color: look.line), borderRadius: BorderRadius.circular(8)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: TextStyle(fontSize: 13, color: look.muted)),
          const SizedBox(height: 7),
          Text(format(metric.value), key: ValueKey('study-metric-$key'),
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: look.accent)),
          const SizedBox(height: 4),
          if (metric.baseline != null) Text('Usual: ${format(metric.baseline)}',
            style: TextStyle(fontSize: 12, color: look.muted)),
          Text(description, style: TextStyle(fontSize: 12, color: color)),
          const SizedBox(height: 8),
          RateBars([for (final hour in rates.recent) key == 'activity' ? hour.activity : hour.efficiency],
            color: look.accent, normal: metric.baseline, top: key == 'activity' ? 1 : null),
        ]),
      );
    }
    return Column(key: const ValueKey('study-metrics'), crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text('12-hour trend · Last hour ${clockOf(metrics.hour.hour)}–${clockOf(metrics.hour.hour + 1)}',
        style: TextStyle(color: look.muted, fontSize: 12)),
      const SizedBox(height: 8),
      LayoutBuilder(key: const ValueKey('rates'), builder: (_, space) {
        final activity = tile('Study activity', 'activity', metrics.activity, percent, 'days');
        final pace = tile('Learning efficiency', 'efficiency', metrics.efficiency, efficiency, 'hours');
        return space.maxWidth >= 310
          ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: activity), const SizedBox(width: 8), Expanded(child: pace)])
          : Column(children: [activity, const SizedBox(height: 8), pace]);
      }),
    ]);
  }
}

/// The current hour beside the normal one, and what to do if the performance drops.
class _Now extends StatelessWidget {
  final Insight insight;
  const _Now(this.insight);
  @override
  Widget build(BuildContext context) {
    final look = Look(context), current = insight.current, normal = insight.normal, weak = insight.open, last = insight.last;
    final dropped = weak != null && !weak.paused;
    final (state, text, icon) = dropped ? (HourState.drop, 'Drop', Icons.trending_down_rounded)
      : switch (current?.state) { HourState.peak => (HourState.peak, 'Peak', Icons.trending_up_rounded), HourState.normal => (HourState.normal, 'Normal', Icons.trending_flat_rounded),
        _ => switch (last?.state) { HourState.peak => (HourState.peak, 'Peak in the last hour', Icons.trending_up_rounded), HourState.normal => (HourState.normal, 'Normal in the last hour', Icons.trending_flat_rounded), _ => (HourState.none, '', null) } };
    Widget number(String key, String value, String name, Color color) => Expanded(child: FittedBox(fit: BoxFit.scaleDown, child: Row(mainAxisSize: MainAxisSize.min, children: [
      Text(name, softWrap: false, style: TextStyle(color: look.muted, fontSize: 14, height: 1.3)),
      const SizedBox(width: 7),
      Text(value, key: ValueKey(key), softWrap: false, style: TextStyle(color: color, fontSize: 34, height: 1.2, fontWeight: FontWeight.w700, fontFeatures: const [FontFeature.tabularFigures()])),
    ])));
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        number('performance-now', paceText(current?.work ?? 0), 'this hour', state == HourState.none ? look.ink : colorOf(look, state)),
        const SizedBox(width: 12),
        number('performance-normal-now', normal == null ? '–' : paceText(normal.middle), 'normal', look.ink),
      ]),
      const SizedBox(height: 4),
      Text('Overall productivity: weighted concepts per clock hour.', textAlign: TextAlign.center, style: TextStyle(color: look.muted, fontSize: 12, height: 1.35)),
      if (icon != null) Padding(padding: const EdgeInsets.only(top: 12), child: Row(key: const ValueKey('performance-state'), mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, size: 20, color: colorOf(look, state)),
        const SizedBox(width: 7),
        Flexible(child: Text(text, style: TextStyle(color: colorOf(look, state), fontSize: 15, height: 1.3, fontWeight: FontWeight.w700))),
      ])),
      if (dropped) Padding(padding: const EdgeInsets.only(top: 4), child: Text('Check activity and efficiency separately to understand the drop.', key: const ValueKey('performance-advice'),
        textAlign: TextAlign.center, style: TextStyle(color: look.ink, fontSize: 15, height: 1.35))),
    ]);
  }
}

/// Asks what helped, after the performance came back. It stays until the page is left, so several answers are possible.
class HelpQuestion extends StatefulWidget {
  final ProgressStore store;
  final Insight insight;
  const HelpQuestion(this.store, this.insight, {super.key});
  @override
  State<HelpQuestion> createState() => _HelpQuestionState();
}

class _HelpQuestionState extends State<HelpQuestion> {
  late Slump? _slump = widget.insight.unanswered;
  @override
  void didUpdateWidget(HelpQuestion old) {
    super.didUpdateWidget(old);
    _slump = widget.insight.unanswered ?? _slump;
  }
  @override
  Widget build(BuildContext context) {
    final look = Look(context), slump = _slump;
    if (slump == null) return const SizedBox.shrink();
    final helped = widget.store.performance.value.answers[slump.key]?.helped ?? const <Help>[];
    // What was recorded in this time comes first.
    final helps = {...widget.insight.helpIn(slump.from, slump.back!.add(const Duration(hours: 1))), ...Help.values};
    return Padding(key: const ValueKey('performance-question'), padding: const EdgeInsets.only(bottom: 40), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text('Back after ${_hours(slump.hours)}. What helped?', textAlign: TextAlign.center, style: TextStyle(color: look.ink, fontSize: 16, height: 1.3, fontWeight: FontWeight.w700)),
      const SizedBox(height: 12),
      Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 8, children: [for (final help in helps) if (helped.contains(help) case final on) _Choice(key: ValueKey('help-${help.name}'), help.title, on: on, color: look.done, fill: look.doneBackground,
        onTap: () { unawaited(answerSlump(widget.store, slump, help, on: !on)); setState(() {}); })]),
    ]));
  }
}

/// Adds or removes one answer. "Nothing special" and the others exclude each other.
Future<void> answerSlump(ProgressStore store, Slump slump, Help help, {bool on = true}) {
  final old = store.performance.value.answers[slump.key]?.helped ?? const <Help>[];
  return store.saveAnswer(slump.key, (paused: slump.paused, hours: slump.hours, before: slump.before, after: slump.after, updated: 0,
    helped: [for (final one in old) if (one != help && (one == Help.nothing) == (help == Help.nothing)) one, if (on) help]));
}

class _Choice extends StatelessWidget {
  final String text;
  final IconData? icon;
  final bool on;
  final Color color, fill;
  final VoidCallback onTap;
  const _Choice(this.text, {super.key, this.icon, required this.on, required this.color, required this.fill, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final look = Look(context);
    return Semantics(button: true, selected: on, child: Material(
      color: on ? fill : Colors.transparent, shape: StadiumBorder(side: BorderSide(color: on ? color : look.outline)), clipBehavior: Clip.antiAlias,
      child: InkWell(onTap: onTap, child: ConstrainedBox(constraints: const BoxConstraints(minHeight: 44), child: Padding(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8), child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon case final icon?) Padding(padding: const EdgeInsets.only(right: 7), child: Icon(icon, size: 18, color: on ? color : look.muted)),
        Flexible(child: Text(text, style: TextStyle(color: on ? color : look.ink, fontSize: 14, height: 1.3, fontWeight: FontWeight.w600))),
      ])))),
    ));
  }
}

/// What someone is doing right now. A tap begins it, and another one ends it. Several can go on at the same time.
class _Doing extends StatelessWidget {
  final ProgressStore store;
  final Insight insight;
  const _Doing(this.store, this.insight);
  static IconData _icon(Activity what) => switch (what) { Activity.eating => Icons.restaurant_rounded, Activity.working => Icons.work_outline_rounded, Activity.resting => Icons.local_cafe_outlined,
    Activity.moving => Icons.directions_walk_rounded, Activity.sleeping => Icons.bedtime_outlined, Activity.other => Icons.more_horiz_rounded };
  @override
  Widget build(BuildContext context) {
    final look = Look(context), running = {for (final one in insight.doingNow) one.what: one};
    return Column(key: const ValueKey('performance-doing'), crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text('What are you doing now?', textAlign: TextAlign.center, style: TextStyle(color: look.ink, fontSize: 16, height: 1.3, fontWeight: FontWeight.w700)),
      const SizedBox(height: 12),
      Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 8, children: [for (final what in Activity.values) if (running[what] case final one) _Choice(
        one == null ? what.title : '${what.title} · ${spent(insight.now.difference(one.from).inSeconds)}', key: ValueKey('doing-${what.name}'), icon: _icon(what), on: one != null, color: look.accent, fill: look.selected,
        onTap: () => unawaited(store.toggleActivity(what)))]),
    ]);
  }
}

/// The activities of one day with their exact times, below the hours of the same day.
class DayLine extends StatelessWidget {
  final ProgressStore store;
  final Insight insight;
  final DateTime day;
  const DayLine(this.store, this.insight, this.day, {super.key});
  static String _time(DateTime time) => '${time.hour}:${'${time.minute}'.padLeft(2, '0')}';
  @override
  Widget build(BuildContext context) {
    final look = Look(context), start = DateTime(day.year, day.month, day.day), end = DateTime(day.year, day.month, day.day + 1);
    final today = [for (final one in insight.did) if (one.from.isBefore(end) && one.to.isAfter(start)) one];
    double share(DateTime time) => time.isBefore(start) ? 0 : !time.isBefore(end) ? 1 : (time.hour * 60 + time.minute) / 1440;
    Future<void> open(Did one) async {
      final delete = await showDialog<bool>(context: context, builder: (context) => AlertDialog(title: Text(one.what.title), content: Text('${_time(one.from)} – ${one.running ? 'now' : _time(one.to)}'), actions: [
        TextButton(onPressed: () => Navigator.pop(context, true), style: TextButton.styleFrom(foregroundColor: look.danger), child: const Text('Delete')),
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Close')),
      ]));
      if (delete ?? false) await store.removeActivity(one);
    }
    return Column(children: [for (final what in Activity.values) if ([for (final one in today) if (one.what == what) one] case final all when all.isNotEmpty) SizedBox(height: 30, child: Row(key: ValueKey('line-${what.name}'), children: [
      Expanded(child: LayoutBuilder(builder: (context, space) => Stack(children: [
        Positioned(left: 0, right: 0, top: 14.5, height: 1, child: ColoredBox(color: look.line.withValues(alpha: .6))),
        for (final one in all) if ((share(one.from) * space.maxWidth, math.max(4.0, (share(one.to) - share(one.from)) * space.maxWidth)) case (final left, final width))
          // A short one is easy to hit, too.
          Positioned(left: left + width / 2 - math.max(width, 32) / 2, width: math.max(width, 32), top: 0, bottom: 0, child: Semantics(button: true, label: '${what.title}, ${_time(one.from)} – ${one.running ? 'now' : _time(one.to)}', child: GestureDetector(
            key: ValueKey('did-${one.key}'), behavior: HitTestBehavior.opaque, onTap: () => unawaited(open(one)),
            child: Center(child: Container(width: width, height: 10, decoration: BoxDecoration(color: look.accent, borderRadius: BorderRadius.circular(3))))))),
      ]))),
      const SizedBox(width: 6),
      SizedBox(width: 38, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(what == Activity.other ? 'Other' : what.title, softWrap: false, style: TextStyle(color: look.muted, fontSize: 10, height: 1.3, letterSpacing: 0)))),
    ]))]);
  }
}

/// A part with a name and its diagrams.
class _Section extends StatelessWidget {
  final String name;
  final List<Widget> parts;
  final String? note;
  const _Section(this.name, this.parts, {super.key, this.note});
  @override
  Widget build(BuildContext context) {
    final look = Look(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(name, style: TextStyle(color: look.ink, fontSize: 16, height: 1.3, fontWeight: FontWeight.w700)),
      for (final (i, one) in parts.indexed) Padding(padding: EdgeInsets.only(top: i == 0 ? 12 : 26), child: one),
      if (note case final note?) Padding(padding: const EdgeInsets.only(top: 10), child: Text(note, textAlign: TextAlign.center, style: TextStyle(color: look.muted, fontSize: 13, height: 1.35))),
    ]);
  }
}

/// Lines with a name, a bar and a value.
class _Rows extends StatelessWidget {
  final List<(String, double, String)> rows;
  /// The value of a full bar. Null for the largest one.
  final double? most;
  final Color? color;
  const _Rows(this.rows, {this.most, this.color});
  @override
  Widget build(BuildContext context) {
    final look = Look(context), full = math.max(1e-9, most ?? rows.map((one) => one.$2).reduce(math.max));
    return Column(children: [for (final (name, value, text) in rows) Semantics(label: '$name: $text', excludeSemantics: true, child: Padding(padding: const EdgeInsets.only(top: 8), child: Row(children: [
      Expanded(flex: 5, child: Text(name, style: TextStyle(color: look.ink, fontSize: 14, height: 1.3))),
      Expanded(flex: 5, child: Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: ClipRRect(borderRadius: BorderRadius.circular(4), child: SizedBox(height: 8, child: LayoutBuilder(builder: (_, space) => Stack(children: [
        Positioned.fill(child: ColoredBox(color: look.line.withValues(alpha: .5))),
        Container(width: space.maxWidth * (value / full).clamp(0, 1), color: color ?? look.accent),
      ])))))),
      Expanded(flex: 4, child: Align(alignment: Alignment.centerRight, child: FittedBox(fit: BoxFit.scaleDown, child: Text(text, softWrap: false, style: TextStyle(color: look.ink, fontSize: 13, height: 1.3, fontWeight: FontWeight.w600))))),
    ])))]);
  }
}

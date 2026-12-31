import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'github_ui.dart';
import 'look.dart';
import 'usage.dart';

/// The stored points: how many there are, of how many, and how many were earned on each local day (`2026-12-31`).
/// How points are earned is not decided yet. Nothing here calculates them.
typedef Points = ({int points, int total, Map<String, int> days, int updated});
const Points noPoints = (points: 0, total: 0, days: {}, updated: 0);

Map<String, dynamic> pointsToJson(Points value) =>
  {'points': value.points, 'total': value.total, 'days': value.days, 'updatedAt': value.updated};

/// Throws a [FormatException] for damaged data.
Points pointsFromJson(Object? json) {
  int number(Object? value) => value is int && value >= 0 ? value : throw const FormatException('Invalid points');
  if (json is! Map<String, dynamic> || json['days'] is! Map<String, dynamic>) throw const FormatException('Invalid points');
  final days = json['days'] as Map<String, dynamic>;
  if (days.keys.any((day) => !RegExp(r'^\d{4}-\d\d-\d\d$').hasMatch(day))) throw const FormatException('Invalid day');
  return (points: number(json['points']), total: number(json['total']),
    days: {for (final MapEntry(:key, :value) in days.entries) key: number(value)}, updated: number(json['updatedAt']));
}

/// The time of the phone. Only tests put their own clock here.
DateTime Function() pointsClock = DateTime.now;

String dayKey(DateTime day) => '${day.year.toString().padLeft(4, '0')}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
int pointsToday(Points value) => value.days[dayKey(pointsClock())] ?? 0;
/// The last seven days, today at the end.
List<(DateTime, int)> lastWeek(Points value) {
  final now = pointsClock();
  return [for (var ago = 6; ago >= 0; ago--)
    if (DateTime(now.year, now.month, now.day - ago) case final day) (day, value.days[dayKey(day)] ?? 0)];
}
/// How much of the circle is full. Without a total it stays empty.
double pointsShare(Points value) => value.total == 0 ? 0 : math.min(1, value.points / value.total);
/// 1500 becomes 1,500.
String grouped(int number) => '$number'.replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => ',');

/// Builds again when the stored points change and when a new day begins.
class PointsBuilder extends StatefulWidget {
  final ValueListenable<Points> points;
  final Widget Function(BuildContext context, Points points) builder;
  const PointsBuilder(this.points, this.builder, {super.key});
  @override
  State<PointsBuilder> createState() => _PointsBuilderState();
}

class _PointsBuilderState extends State<PointsBuilder> with WidgetsBindingObserver {
  Timer? _midnight;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _wait();
  }
  void _wait() {
    final now = pointsClock();
    _midnight?.cancel();
    _midnight = Timer(DateTime(now.year, now.month, now.day + 1).difference(now) + const Duration(seconds: 1), _newDay);
  }
  void _newDay() {
    setState(() {});
    _wait();
  }
  // A sleeping phone may miss midnight.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _newDay();
  }
  @override
  void dispose() {
    _midnight?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
  @override
  Widget build(BuildContext context) => ValueListenableBuilder(valueListenable: widget.points,
    builder: (context, points, _) => widget.builder(context, points));
}

/// The top of the home page: the greeting on the left; GitHub, today and the circle on the right.
class HomeHeader extends StatelessWidget {
  final ValueListenable<Points> points;
  final VoidCallback onGithub, onStats;
  const HomeHeader({super.key, required this.points, required this.onGithub, required this.onStats});

  static const _gap = 24.0, _between = 10.0;

  @override
  Widget build(BuildContext context) {
    final look = Look(context);
    final greeting = TextSpan(text: 'here is an overview\nof your courses.', style: TextStyle(color: look.muted, fontSize: 15, height: 1.4));
    return PointsBuilder(points, (context, points) => LayoutBuilder(builder: (context, space) {
      double width(TextSpan text) {
        final painter = TextPainter(text: TextSpan(style: DefaultTextStyle.of(context).style, children: [text]),
          textDirection: TextDirection.ltr, textScaler: MediaQuery.textScalerOf(context))..layout();
        final result = painter.width.ceilToDouble();
        painter.dispose();
        return result;
      }
      final button = TodayButton(points: points, onPressed: onStats);
      // On a narrow phone or with large text the button stands below the greeting.
      final beside = width(greeting) + _gap + TodayButton.frame + width(TodayButton.label(points, look)) + _between + PointsCircle.size <= space.maxWidth;
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft,
            child: Text('Hey Kossivi,', style: TextStyle(color: look.ink, fontSize: 28, fontWeight: FontWeight.w500)))),
          const SizedBox(width: _gap),
          SizedBox(width: PointsCircle.size, child: Center(child: GithubButton(onPressed: onGithub))),
        ]),
        const SizedBox(height: 4),
        Row(children: [
          Expanded(child: Text.rich(greeting)),
          const SizedBox(width: _gap),
          // The button, the circle and the space between them open the statistics.
          GestureDetector(behavior: HitTestBehavior.opaque, excludeFromSemantics: true, onTap: onStats, child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (beside) ...[button, const SizedBox(width: _between)],
            Material(type: MaterialType.transparency, child: InkWell(onTap: onStats, customBorder: const CircleBorder(), child: PointsCircle(points))),
          ])),
        ]),
        Padding(padding: const EdgeInsets.only(top: 12), child: Wrap(spacing: _between, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
          LearnClock(after: ' today', onTap: onStats),
          if (!beside) button,
        ])),
      ]);
    }));
  }
}

/// Whether today went badly. The button is red then.
bool poorToday(Points points) => pointsToday(points) == 0;

/// How many points were earned today. It opens the statistics.
class TodayButton extends StatelessWidget {
  final Points points;
  final VoidCallback onPressed;
  const TodayButton({super.key, required this.points, required this.onPressed});

  static const _icon = 18.0, _space = 6.0, _side = 12.0;
  /// The width of everything but the text.
  static const frame = 2 * _side + _icon + _space;
  static TextSpan label(Points points, Look look) => TextSpan(text: '+${grouped(pointsToday(points))} today', style: TextStyle(
    color: poorToday(points) ? look.danger : look.accent, fontSize: 13, letterSpacing: 0, fontWeight: FontWeight.w600));

  @override
  Widget build(BuildContext context) {
    final look = Look(context);
    return Tooltip(message: 'Statistics', child: Material(
      color: poorToday(points) ? look.dangerBackground : look.selected,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(onTap: onPressed, child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 36),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: _side),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.bar_chart_rounded, size: _icon, color: poorToday(points) ? look.danger : look.accent),
            const SizedBox(width: _space),
            Flexible(child: FittedBox(fit: BoxFit.scaleDown, child: Text.rich(label(points, look), softWrap: false))),
          ]),
        ),
      )),
    ));
  }
}

class PointsCircle extends StatelessWidget {
  static const size = 72.0;
  final Points points;
  const PointsCircle(this.points, {super.key});
  @override
  Widget build(BuildContext context) {
    final look = Look(context), share = pointsShare(points);
    Widget line(String text, double size, Color color, [FontWeight? weight]) =>
      Text(text, softWrap: false, style: TextStyle(color: color, fontSize: size, height: 1.15, letterSpacing: 0, fontWeight: weight));
    return Semantics(
      label: '${grouped(points.points)} of ${grouped(points.total)} points',
      excludeSemantics: true,
      child: SizedBox.square(dimension: size, child: CustomPaint(
        painter: PointsRing(share, track: look.line, color: share >= 1 ? look.done : look.accent),
        // Long numbers and large text shrink, so that they stay inside the line.
        child: Center(child: SizedBox(width: 50, height: 46, child: FittedBox(fit: BoxFit.scaleDown, child: Column(mainAxisSize: MainAxisSize.min, children: [
          line(grouped(points.points), 16, look.ink, FontWeight.w700),
          line('/ ${grouped(points.total)}', 12, look.muted),
          line('points', 10, look.muted),
        ])))),
      )),
    );
  }
}

/// One line that begins at the top and runs clockwise.
class PointsRing extends CustomPainter {
  final double share;
  final Color track, color;
  const PointsRing(this.share, {required this.track, required this.color});
  @override
  void paint(Canvas canvas, Size size) {
    final ring = (Offset.zero & size).deflate(2.5), line = Paint()..style = PaintingStyle.stroke..strokeWidth = 5..strokeCap = StrokeCap.round;
    canvas.drawOval(ring, line..color = track);
    if (share > 0) canvas.drawArc(ring, -math.pi / 2, 2 * math.pi * share, false, line..color = color);
  }
  @override
  bool shouldRepaint(PointsRing old) => old.share != share || old.track != track || old.color != color;
}

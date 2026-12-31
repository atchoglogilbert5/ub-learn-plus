import 'package:flutter/material.dart';
import 'look.dart';

enum NavPage {
  courses('Courses'), read('Read'), statistics('Statistics');
  final String title;
  const NavPage(this.title);
}

/// The bar at the bottom of the courses and of the statistics: three icons, and the word only at the page that is open.
class BottomNav extends StatelessWidget {
  final NavPage page;
  final ValueChanged<NavPage> onTap;
  const BottomNav({super.key, required this.page, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final look = Look(context), time = Duration(milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 220);
    // Large text grows only a little, and the word shrinks if it does not fit beside the other icons.
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3);
    Widget item(NavPage one) {
      final selected = one == page, color = selected ? look.accent : look.muted;
      return Semantics(button: true, selected: selected, label: one.title, excludeSemantics: true, onTap: () => onTap(one), child: InkWell(
        key: ValueKey('nav-${one.name}'), borderRadius: BorderRadius.circular(24), onTap: () => onTap(one),
        child: AnimatedContainer(duration: time, height: 48, constraints: const BoxConstraints(minWidth: 64), padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(color: selected ? look.selected : look.selected.withValues(alpha: 0), borderRadius: BorderRadius.circular(24)),
          child: AnimatedSize(duration: time, curve: Curves.easeOutCubic, child: Row(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
            SizedBox.square(dimension: 26, child: one == NavPage.statistics
              // This icon is small inside its square.
              ? OverflowBox(maxWidth: 34, maxHeight: 34, child: Icon(Icons.bar_chart_rounded, size: 34, color: color))
              : CustomPaint(painter: _NavIcon(one, color))),
            if (selected) Flexible(child: Padding(padding: const EdgeInsets.only(left: 8), child: FittedBox(fit: BoxFit.scaleDown, child: Text(one.title, textScaler: scaler, softWrap: false,
              style: TextStyle(color: color, fontSize: 15, height: 1.3, fontWeight: FontWeight.w700))))),
          ])))));
    }
    return Material(color: look.background, child: SafeArea(top: false, child: SizedBox(height: 64,
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [for (final one in NavPage.values) one == page ? Flexible(child: item(one)) : item(one)]))));
  }
}

/// Four tiles for the courses, or an open book. Drawn on a square of 24, as round as the icon of the statistics.
class _NavIcon extends CustomPainter {
  final NavPage page;
  final Color color;
  const _NavIcon(this.page, this.color);
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    final paint = Paint()..color = color;
    if (page == NavPage.courses) {
      for (final tile in const [Rect.fromLTWH(3, 3, 8.2, 10.4), Rect.fromLTWH(3, 15, 8.2, 6), Rect.fromLTWH(12.8, 3, 8.2, 6), Rect.fromLTWH(12.8, 10.6, 8.2, 10.4)]) {
        canvas.drawRRect(RRect.fromRectAndRadius(tile, const Radius.circular(2.2)), paint);
      }
      return;
    }
    paint..style = PaintingStyle.stroke..strokeWidth = 1.9..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round;
    canvas.drawPath(Path()
      ..moveTo(12, 6.9)..quadraticBezierTo(8.4, 4.4, 3, 4.6)..lineTo(3, 17.6)..quadraticBezierTo(8.4, 17.4, 12, 19.9)
      ..quadraticBezierTo(15.6, 17.4, 21, 17.6)..lineTo(21, 4.6)..quadraticBezierTo(15.6, 4.4, 12, 6.9)..lineTo(12, 19.9), paint);
  }
  @override
  bool shouldRepaint(_NavIcon old) => old.color != color || old.page != page;
}

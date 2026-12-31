/// The colours of a drawing. The app has a light and a dark version of each.
enum Tint { text, soft, blue, orange, teal }

/// On which side of its point a text stands.
enum Side {
  center(0, 0), left(-1, 0), right(1, 0), above(0, -1), below(0, 1),
  aboveLeft(-1, -1), aboveRight(1, -1), belowLeft(-1, 1), belowRight(1, 1);
  final int dx, dy;
  const Side(this.dx, this.dy);
}

typedef Point = (double, double);

/// One part of a drawing. All sizes are in pixels of a drawing that is [Figure.width] wide.
sealed class Mark {
  final Tint tint;
  const Mark(this.tint);
}

/// A line through all points, with an arrow head at its end if wanted.
class Stroke extends Mark {
  final List<Point> points;
  final double width;
  final bool dashed, arrow;
  const Stroke(this.points, {Tint tint = Tint.text, this.width = 1.5, this.dashed = false, this.arrow = false}) : super(tint);
}

/// A filled shape without an outline. The fill is transparent, from 0 to 1.
class Area extends Mark {
  final List<Point> points;
  final double fill;
  const Area(this.points, {Tint tint = Tint.blue, this.fill = .2}) : super(tint);
}

class Oval extends Mark {
  final double x, y, rx, ry, fill;
  final bool line;
  const Oval(this.x, this.y, this.rx, this.ry, {Tint tint = Tint.text, this.fill = 0, this.line = true}) : super(tint);
  bool contains(Point at) => (at.$1 - x) * (at.$1 - x) / (rx * rx) + (at.$2 - y) * (at.$2 - y) / (ry * ry) <= 1;
}

class Box extends Mark {
  final double left, top, width, height, radius, fill;
  final bool line;
  const Box(this.left, this.top, this.width, this.height, {Tint tint = Tint.text, this.radius = 6, this.fill = 0, this.line = true}) : super(tint);
}

/// The part that lies in the [frame], in all of the ovals [inside] and in none of the ovals [outside].
class Overlap extends Mark {
  final Box? frame;
  final List<Oval> inside, outside;
  final double fill;
  const Overlap(this.inside, {this.frame, this.outside = const [], Tint tint = Tint.blue, this.fill = .3}) : super(tint);
}

/// A text, with maths between dollar signs and code between backticks.
class Note extends Mark {
  final String text;
  final double x, y, size, gap;
  final Side side;
  final bool bold;
  const Note(this.text, this.x, this.y, {this.side = Side.center, Tint tint = Tint.text, this.size = 12.5, this.gap = 6, this.bold = false}) : super(tint);
}

/// A drawing in a lesson. It grows and shrinks like a photo, so nothing in it can move.
class Figure {
  static const width = 350.0;
  /// Stands below the drawing and is read aloud by screen readers, so it says what can be seen.
  final String caption;
  final double height;
  final List<Mark> marks;
  const Figure(this.caption, this.height, this.marks);
}

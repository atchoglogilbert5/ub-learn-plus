import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'inline_math.dart';

/// STIX Two Text, a book font made for scientific texts.
const stixFont = 'packages/ub_ui/STIX Two Text';

/// JetBrains Mono, for program code.
const codeFont = 'packages/ub_ui/JetBrains Mono';
// Arrows and comparisons stay the characters one has to type.
const codeFeatures = [FontFeature.disable('calt'), FontFeature.disable('liga')];

// The maths fonts look smaller than a sans-serif text font at the same size,
// but almost match STIX.
double _mathScale(String? textFont) => textFont == stixFont ? 1.05 : 1.12;

// Height 1 keeps the line spacing of the surrounding text.
TextStyle? mathStyle(MathFont font, double size, {String? textFont}) => switch (font) {
  MathFont.none => null,
  MathFont.italic => TextStyle(fontFamily: 'KaTeX_Math', package: 'flutter_math_fork',
    fontStyle: FontStyle.italic, fontWeight: FontWeight.normal, height: 1, fontSize: size * _mathScale(textFont)),
  MathFont.main => TextStyle(fontFamily: 'KaTeX_Main', package: 'flutter_math_fork',
    fontWeight: FontWeight.normal, height: 1, fontSize: size * _mathScale(textFont)),
  MathFont.blackboard => TextStyle(fontFamily: 'KaTeX_AMS', package: 'flutter_math_fork',
    fontWeight: FontWeight.normal, height: 1, fontSize: size * _mathScale(textFont)),
  MathFont.code => TextStyle(fontFamily: codeFont, letterSpacing: 0, height: 1, fontSize: size * .86, fontFeatures: codeFeatures),
};

InlineSpan texSpan(String tex, {required double size, required Color color, Color? background, String? textFont}) => WidgetSpan(
  alignment: PlaceholderAlignment.baseline,
  baseline: TextBaseline.alphabetic,
  // The surrounding text already applies the reader's text size setting.
  child: MediaQuery.withNoTextScaling(
    // Its glyphs must not count as selectable text, or highlights would shift.
    child: SelectionContainer.disabled(child: ColoredBox(
      color: background ?? Colors.transparent,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Math.tex(tex,
          mathStyle: MathStyle.text,
          textStyle: TextStyle(fontSize: size * _mathScale(textFont), color: color),
          onErrorFallback: (_) => Text(tex, style: TextStyle(fontSize: size, color: color))),
      ),
    )),
  ),
);

/// Text with maths between dollar signs and code between backticks.
class MathText extends StatelessWidget {
  final String data;
  final TextStyle style;
  final TextAlign textAlign;
  final bool softWrap;
  const MathText(this.data, {super.key, required this.style, this.textAlign = TextAlign.start, this.softWrap = true});
  @override
  Widget build(BuildContext context) {
    final merged = DefaultTextStyle.of(context).style.merge(style);
    final size = merged.fontSize ?? 14;
    final color = merged.color ?? Theme.of(context).colorScheme.onSurface;
    return Text.rich(
      TextSpan(children: [
        for (final piece in parseInline(data))
          switch (piece) {
            TextPiece(:final text, :final font) => TextSpan(text: text, style: mathStyle(font, size, textFont: merged.fontFamily)),
            TexPiece(:final tex) => texSpan(tex, size: size, color: color, textFont: merged.fontFamily),
          },
      ]),
      style: style,
      strutStyle: StrutStyle(fontFamily: merged.fontFamily, fontSize: size, height: merged.height),
      textAlign: textAlign,
      softWrap: softWrap,
    );
  }
}

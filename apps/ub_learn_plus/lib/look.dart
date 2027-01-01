import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:ub_ui/ub_ui.dart';

/// Colours of the tests.
class Look {
  final bool dark;
  Look(BuildContext context) : dark = Theme.of(context).brightness == Brightness.dark;
  Color get background => dark ? Colors.black : Colors.white;
  Color get ink => dark ? const Color(0xffeeeeee) : const Color(0xff152332);
  Color get muted => dark ? const Color(0xffa3adb8) : const Color(0xff5b6875);
  Color get accent => dark ? const Color(0xff38bdf8) : const Color(0xff0369a1);
  Color get onAccent => dark ? Colors.black : Colors.white;
  bool get desktop => defaultTargetPlatform == TargetPlatform.windows;
  Color get line => desktop && dark ? const Color(0xff303030) : dark ? const Color(0xff1c4453) : const Color(0xffc5d5df);
  Color get outline => dark ? const Color(0xff2b5566) : const Color(0xff8ea6b5);
  Color get selected => desktop && dark ? Colors.black : dark ? const Color(0xff06222f) : const Color(0xffe0f2fe);
  Color get done => dark ? const Color(0xff4ade80) : const Color(0xff15803d);
  Color get wrong => dark ? const Color(0xfffdba74) : const Color(0xffb45309);
  Color get danger => dark ? const Color(0xfff87171) : const Color(0xffc81e1e);
  Color get dangerBackground => desktop && dark ? Colors.black : dark ? const Color(0xff2a0a0a) : const Color(0xfffff0f0);
  Color get doneBackground => desktop && dark ? Colors.black : dark ? const Color(0xff06210f) : const Color(0xfff0fdf4);
  Color get wrongBackground => desktop && dark ? Colors.black : dark ? const Color(0xff2a1505) : const Color(0xfffff3e6);
}

class StudyButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool primary;
  // Only an outline in this colour, for example red to end something.
  final Color? color;
  const StudyButton(this.label, this.onPressed, {super.key, this.primary = true, this.color});
  @override
  Widget build(BuildContext context) {
    final look = Look(context);
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(8));
    const size = Size(0, 52);
    final style = Theme.of(context).textTheme.labelLarge?.copyWith(fontSize: 16, fontWeight: FontWeight.w600);
    final child = Text(label, textAlign: TextAlign.center);
    return primary && color == null
      ? FilledButton(onPressed: onPressed, style: FilledButton.styleFrom(backgroundColor: look.accent,
          foregroundColor: look.onAccent, disabledBackgroundColor: look.selected, disabledForegroundColor: look.muted,
          minimumSize: size, shape: shape, textStyle: style), child: child)
      : OutlinedButton(onPressed: onPressed, style: OutlinedButton.styleFrom(foregroundColor: color ?? look.ink,
          side: BorderSide(color: color ?? look.outline), minimumSize: size, shape: shape, textStyle: style), child: child);
  }
}

/// Program code that belongs to a question.
class CodeBox extends StatelessWidget {
  final String code;
  const CodeBox(this.code, {super.key});
  @override
  Widget build(BuildContext context) {
    final look = Look(context);
    return Container(
      decoration: BoxDecoration(border: Border.all(color: look.line), borderRadius: BorderRadius.circular(8)),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.all(14),
        child: Text.rich(TextSpan(children: codeSpans(code, dark: look.dark)), softWrap: false,
          style: TextStyle(color: look.ink, fontFamily: codeFont, fontFeatures: codeFeatures, fontSize: 14, height: 1.6)),
      ),
    );
  }
}

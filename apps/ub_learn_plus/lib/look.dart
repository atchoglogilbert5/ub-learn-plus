import 'package:flutter/material.dart';
import 'package:ub_ui/ub_ui.dart';

/// Colours of the test pages and the course view.
class Look {
  final bool dark;
  Look(BuildContext context) : dark = Theme.of(context).brightness == Brightness.dark;
  Color get background => dark ? Colors.black : Colors.white;
  Color get ink => dark ? const Color(0xffeeeeee) : const Color(0xff152332);
  Color get muted => dark ? const Color(0xffa3adb8) : const Color(0xff5b6875);
  Color get accent => dark ? const Color(0xff38bdf8) : const Color(0xff0369a1);
  Color get onAccent => dark ? Colors.black : Colors.white;
  Color get line => dark ? const Color(0xff1c4453) : const Color(0xffc5d5df);
  Color get outline => dark ? const Color(0xff2b5566) : const Color(0xff8ea6b5);
  Color get selected => dark ? const Color(0xff06222f) : const Color(0xffe0f2fe);
  Color get done => dark ? const Color(0xff4ade80) : const Color(0xff15803d);
  Color get wrong => dark ? const Color(0xfffdba74) : const Color(0xffb45309);
  Color get wrongBackground => dark ? const Color(0xff2a1505) : const Color(0xfffff3e6);
}

/// The frame of these pages: a top row, a scrolling body and buttons at the bottom.
class StudyPage extends StatelessWidget {
  final Widget? top, corner;
  final List<Widget> children, buttons;
  final ScrollController? scroll;
  const StudyPage({super.key, this.top, this.corner, required this.children, this.buttons = const [], this.scroll});
  @override
  Widget build(BuildContext context) {
    final look = Look(context);
    Widget narrow(Widget child) => Center(heightFactor: 1, child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 760), child: child));
    return Scaffold(
      backgroundColor: look.background,
      body: SafeArea(child: Column(children: [
        Stack(alignment: Alignment.center, children: [
          Padding(padding: const EdgeInsets.symmetric(vertical: 6),
            child: Center(heightFactor: 1, child: top ?? const SizedBox(height: 44))),
          Positioned(left: 4, child: BackButton(color: look.ink)),
          if (corner case final corner?) Positioned(right: 16, child: corner),
        ]),
        Expanded(child: SingleChildScrollView(
          controller: scroll,
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
          child: narrow(DefaultTextStyle.merge(
            style: TextStyle(color: look.ink, fontSize: 16, height: 1.5),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
          )),
        )),
        if (buttons.isNotEmpty) Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          child: narrow(Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 12, children: buttons)),
        ),
      ])),
    );
  }
}

/// The ring at the top of a test: '3 / 8'.
class CountRing extends StatelessWidget {
  final int value, of;
  final String meaning;
  const CountRing(this.value, this.of, this.meaning, {super.key});
  @override
  Widget build(BuildContext context) {
    final look = Look(context);
    return Semantics(
      label: '$value of $of $meaning', excludeSemantics: true,
      child: SizedBox.square(dimension: 64, child: Stack(fit: StackFit.expand, children: [
        CircularProgressIndicator(
          value: value / of, strokeWidth: 4, strokeAlign: BorderSide.strokeAlignInside,
          backgroundColor: look.accent.withValues(alpha: .18),
          valueColor: AlwaysStoppedAnimation(look.accent),
        ),
        Padding(padding: const EdgeInsets.all(9), child: FittedBox(fit: BoxFit.scaleDown,
          child: Text('$value / $of', style: TextStyle(color: look.ink, fontSize: 13, fontWeight: FontWeight.w600,
            fontFeatures: const [FontFeature.tabularFigures()])))),
      ])),
    );
  }
}

class StudyButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool primary;
  const StudyButton(this.label, this.onPressed, {super.key, this.primary = true});
  @override
  Widget build(BuildContext context) {
    final look = Look(context);
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(8));
    const size = Size(0, 52);
    final style = Theme.of(context).textTheme.labelLarge?.copyWith(fontSize: 16, fontWeight: FontWeight.w600);
    final child = Text(label, textAlign: TextAlign.center);
    return primary
      ? FilledButton(onPressed: onPressed, style: FilledButton.styleFrom(backgroundColor: look.accent,
          foregroundColor: look.onAccent, disabledBackgroundColor: look.selected, disabledForegroundColor: look.muted,
          minimumSize: size, shape: shape, textStyle: style), child: child)
      : OutlinedButton(onPressed: onPressed, style: OutlinedButton.styleFrom(foregroundColor: look.ink,
          side: BorderSide(color: look.outline), minimumSize: size, shape: shape, textStyle: style), child: child);
  }
}

/// A box whose rows are divided by lines.
class RowBox extends StatelessWidget {
  final List<Widget> rows;
  const RowBox(this.rows, {super.key});
  @override
  Widget build(BuildContext context) {
    final look = Look(context);
    return Material(
      color: look.background,
      shape: RoundedRectangleBorder(side: BorderSide(color: look.line), borderRadius: BorderRadius.circular(8)),
      clipBehavior: Clip.antiAlias,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (final (i, row) in rows.indexed) ...[
          if (i > 0) Divider(height: 1, thickness: 1, color: look.line),
          row,
        ],
      ]),
    );
  }
}

enum StepMark { done, open, locked }

/// A row that leads to a test or to the reading page.
class StepRow extends StatelessWidget {
  final StepMark state;
  final String title, detail;
  final VoidCallback onTap;
  const StepRow(this.state, this.title, this.detail, this.onTap, {super.key});
  @override
  Widget build(BuildContext context) {
    final look = Look(context);
    return Semantics(button: true, child: InkWell(onTap: onTap, child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      child: Row(children: [
        switch (state) {
          StepMark.done => Icon(Icons.check_circle, size: 22, color: look.done, semanticLabel: 'Done'),
          StepMark.open => Icon(Icons.radio_button_unchecked, size: 22, color: look.muted),
          StepMark.locked => Icon(Icons.lock_outline, size: 22, color: look.muted, semanticLabel: 'Locked'),
        },
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: TextStyle(color: look.ink, fontSize: 16, height: 1.35, fontWeight: FontWeight.w500)),
          Text(detail, style: TextStyle(color: look.muted, fontSize: 14, height: 1.35)),
        ])),
        const SizedBox(width: 8),
        Icon(Icons.chevron_right, size: 22, color: look.muted),
      ]),
    )));
  }
}

class PageHeading extends StatelessWidget {
  final String small, title;
  const PageHeading(this.small, this.title, {super.key});
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(small.toUpperCase(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 1)),
    const SizedBox(height: 4),
    Text(title, style: const TextStyle(fontSize: 24, height: 1.3, fontWeight: FontWeight.w700)),
  ]);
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

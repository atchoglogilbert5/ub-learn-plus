import 'package:flutter/material.dart';
import 'package:ub_content/ub_content.dart';
import 'look.dart';
import 'progress.dart';
import 'progress_store.dart';

/// Where to go: to a sheet, to the test of a sheet, or without a sheet to the final test.
typedef ContentsTarget = ({int? sheet, bool test});

/// Opens the contents of a course from the bottom of the screen.
Future<ContentsTarget?> showContents(BuildContext context, Script script, ProgressStore store,
  {required int current, required bool tests}) {
  final look = Look(context);
  return showModalBottomSheet<ContentsTarget>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: look.dark ? const Color(0xff15191e) : Colors.white,
    constraints: const BoxConstraints(maxWidth: 640),
    builder: (_) => _Contents(script, store, current, tests),
  );
}

class _Contents extends StatefulWidget {
  final Script script;
  final ProgressStore store;
  final int current;
  final bool tests;
  const _Contents(this.script, this.store, this.current, this.tests);
  @override
  State<_Contents> createState() => _ContentsState();
}

class _ContentsState extends State<_Contents> {
  final _here = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final here = _here.currentContext;
      if (here != null) Scrollable.ensureVisible(here, alignment: .4);
    });
  }

  Icon _state(Look look, bool passed, {bool locked = false}) => passed
    ? Icon(Icons.check_circle, size: 22, color: look.done, semanticLabel: 'Passed')
    : Icon(locked ? Icons.lock_outline : Icons.radio_button_unchecked, size: 22, color: look.muted);

  Widget _sheet(Look look, int index) {
    final script = widget.script;
    final here = index == widget.current;
    final number = script.numberOf(index);
    return Padding(
      key: here ? _here : null,
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: here ? look.selected : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        clipBehavior: Clip.antiAlias,
        child: Row(children: [
          Expanded(child: InkWell(
            key: ValueKey('contents-$index'),
            onTap: () => Navigator.pop(context, (sheet: index, test: false)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${script.label} $number${here ? ' · You are here' : ''}',
                  style: TextStyle(color: here ? look.accent : look.muted, fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(script.sheets[index].title,
                  style: TextStyle(color: look.ink, fontSize: 16, height: 1.3, fontWeight: here ? FontWeight.w700 : FontWeight.w500)),
              ]),
            ),
          )),
          if (widget.tests) TextButton.icon(
            key: ValueKey('contents-test-$index'),
            onPressed: () => Navigator.pop(context, (sheet: index, test: true)),
            style: TextButton.styleFrom(foregroundColor: look.accent, minimumSize: const Size(88, 56),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
            icon: _state(look, testPassed(widget.store, script.course, number)),
            label: const Text('Test'),
          ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final look = Look(context);
    final script = widget.script;
    final passed = testPassed(widget.store, script.course, null);
    final locked = !passed && !CourseSteps(widget.store, script).tests;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .75),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
          child: Text(script.course.title, style: TextStyle(color: look.ink, fontSize: 20, fontWeight: FontWeight.w700)),
        ),
        Flexible(child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            for (var i = 0; i < script.sheets.length; i++) _sheet(look, i),
          ]),
        )),
        if (widget.tests) ...[
          Divider(height: 1, thickness: 1, color: look.line),
          Material(
            type: MaterialType.transparency,
            child: InkWell(
              key: const ValueKey('contents-final'),
              onTap: () => Navigator.pop(context, (sheet: null, test: true)),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                child: Row(children: [
                  _state(look, passed, locked: locked),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Final test', style: TextStyle(color: look.ink, fontSize: 16, fontWeight: FontWeight.w700)),
                    Text(passed ? 'Passed' : locked ? 'Opens after all ${sectionNoun(script.course)} tests' : 'Ready to start',
                      style: TextStyle(color: look.muted, fontSize: 13)),
                  ])),
                  Icon(Icons.chevron_right, color: look.muted),
                ]),
              ),
            ),
          ),
        ],
        const SizedBox(height: 8),
      ]),
    );
  }
}

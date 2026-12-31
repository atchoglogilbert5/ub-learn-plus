import 'dart:async';
import 'package:flutter/material.dart';
import 'package:ub_content/ub_content.dart';
import 'package:ub_ui/ub_ui.dart';
import 'look.dart';
import 'progress_store.dart';
import 'reader.dart';
import 'unclear.dart';

/// Opens the search of a course. [lesson] is the one on the screen; its concepts are the first suggestions.
void openSearch(BuildContext context, Script script, Lesson lesson) =>
  unawaited(Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => SearchPage(script, lesson))));

/// Suggests the names of concepts while something is typed, in English or German. A tap opens the place of the concept,
/// and Back leads from there to the text that was read before.
class SearchPage extends StatefulWidget {
  final Script script;
  final Lesson lesson;
  const SearchPage(this.script, this.lesson, {super.key});
  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _typed = TextEditingController();
  Map<String, Marks> _marks = const {};
  // The titles of the lesson on the screen.
  late final Map<String, String> _titles = {for (final one in widget.lesson.general.whereType<HeadingBlock>()) one.id: one.title};
  late final List<Concept> _here = [for (final one in widget.script.concepts) if (one.block != null && _titles[one.block] == one.name) one];

  @override
  void initState() {
    super.initState();
    unawaited(ProgressStore.open().then((store) {
      if (mounted) setState(() => _marks = marksOf(store.unclear(widget.script.course)));
    }));
  }
  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  void _open(Concept concept) => unawaited(Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
    builder: (_) => ReadingScreen(widget.script, review: concept.lesson.number, reviewBlock: concept.block))));

  @override
  Widget build(BuildContext context) {
    final look = Look(context), typed = _typed.text.trim(), found = widget.script.suggest(typed);
    OutlineInputBorder border(Color color) => OutlineInputBorder(borderRadius: BorderRadius.circular(26), borderSide: BorderSide(color: color, width: 1.5));
    Widget hint(IconData icon, String text) => Padding(padding: const EdgeInsets.only(top: 56), child: Column(children: [
      Icon(icon, size: 34, color: look.outline),
      const SizedBox(height: 12),
      Text(text, textAlign: TextAlign.center, style: TextStyle(color: look.muted, fontSize: 16)),
    ]));
    return Scaffold(
      backgroundColor: look.background,
      body: SafeArea(child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 760), child: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(4, 10, 16, 10), child: Row(children: [
          BackButton(color: look.ink),
          Expanded(child: TextField(
            controller: _typed,
            autofocus: true, autocorrect: false,
            textInputAction: TextInputAction.search,
            onChanged: (_) => setState(() {}),
            onSubmitted: (typed) { if (widget.script.suggest(typed).firstOrNull case final best?) _open(best.concept); },
            style: TextStyle(color: look.ink, fontSize: 17),
            decoration: InputDecoration(
              filled: true, fillColor: look.selected, isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
              hintText: 'Search a concept', hintStyle: TextStyle(color: look.muted, fontSize: 17),
              prefixIcon: Icon(Icons.search, color: look.accent),
              suffixIcon: _typed.text.isEmpty ? null : IconButton(tooltip: 'Clear', icon: Icon(Icons.close, color: look.muted), onPressed: () => setState(_typed.clear)),
              border: border(look.outline), enabledBorder: border(look.outline), focusedBorder: border(look.accent),
            ),
          )),
        ])),
        Expanded(child: typed.isEmpty
          ? ListView(padding: const EdgeInsets.fromLTRB(16, 6, 16, 24), children: [
              if (_here.isEmpty) hint(Icons.manage_search, 'English or German') else ...[
                Text('In ${widget.lesson.shown}', style: TextStyle(color: look.muted, fontSize: 14, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                for (final one in _here) _row(look, one, null, ''),
              ],
            ])
          : found.isEmpty ? ListView(children: [hint(Icons.search_off, 'No concept found')])
          // A new word starts at its best suggestion.
          : ListView.builder(
              key: ValueKey(typed),
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              itemCount: found.length,
              itemBuilder: (_, i) => _row(look, found[i].concept, found[i].german, typed),
            )),
      ])))),
    );
  }

  // The name and its number, with the colour that the concept has in the script.
  Widget _row(Look look, Concept concept, String? german, String typed) {
    final clarity = concept.block == null && concept.lesson.page == null ? Clarity.open : clarityOf(_marks[concept.block ?? titleId(concept.lesson)]);
    return Semantics(button: true, child: InkWell(
      onTap: () => _open(concept),
      child: Container(
        constraints: const BoxConstraints(minHeight: 54),
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: look.line.withValues(alpha: .6)))),
        child: Row(children: [
          Container(width: 4, height: 24, margin: const EdgeInsets.only(right: 12), decoration: BoxDecoration(borderRadius: BorderRadius.circular(2),
            color: switch (clarity) { Clarity.open => look.line, Clarity.unclear => look.danger, Clarity.clear => look.done })),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _name(concept.name, german == null ? typed : '', TextStyle(color: look.ink, fontSize: 17, height: 1.3, fontWeight: FontWeight.w600), look),
            if (german != null) _name(german, typed, TextStyle(color: look.muted, fontSize: 15, height: 1.3), look),
          ])),
          const SizedBox(width: 12),
          Text(concept.number, style: TextStyle(color: look.muted, fontSize: 14, fontFeatures: const [FontFeature.tabularFigures()])),
        ]),
      ),
    ));
  }

  // The typed letters stand out in the name.
  Widget _name(String name, String typed, TextStyle style, Look look) {
    if (name.contains(RegExp(r'[$`]'))) return MathText(name, style: style);
    // Only letters that keep their place in the search form can be compared.
    final plain = searchable(name), at = typed.isEmpty || plain.length != name.length ? -1 : plain.indexOf(searchable(typed));
    if (at < 0) return Text(name, style: style);
    final end = at + searchable(typed).length;
    return Text.rich(TextSpan(style: style, children: [
      TextSpan(text: name.substring(0, at)),
      TextSpan(text: name.substring(at, end), style: TextStyle(color: look.accent)),
      TextSpan(text: name.substring(end)),
    ]));
  }
}

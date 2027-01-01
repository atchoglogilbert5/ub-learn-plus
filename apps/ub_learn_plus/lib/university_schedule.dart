import 'dart:convert';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'look.dart';

/// Local editable timetable. No unverified date is staged as a confirmed deadline.
typedef UniversityEntry = ({String title, String detail, String date});
class UniversitySchedule {
  static const _key = 'university.schedule.v1';
  static final assignments = ValueNotifier<List<UniversityEntry>>([
    (title: 'Mathematics I · Blatt 11', detail: '', date: ''),
    (title: 'PdP · Artemis', detail: '', date: ''),
    (title: 'Robotik · Python project', detail: '', date: '2027-01-31'),
  ]);
  static final timetable = ValueNotifier<List<UniversityEntry>>([
    (title: 'Formale Logik · Tutorium', detail: '16:00–18:00 · S1-501', date: 'Tuesday'),
    (title: 'Data Science', detail: '10:00–12:00', date: 'Wednesday'),
    (title: 'Computing Devices', detail: '12:30–14:00', date: 'Wednesday'),
    (title: 'KI · ML Methods', detail: '12:00–14:00', date: 'Wednesday'),
    (title: 'Robotik · Übung', detail: '14:15–15:45', date: 'Thursday'),
    (title: 'Rechnerarchitektur', detail: '14:00–16:00', date: 'Thursday'),
    (title: 'PdP', detail: '16:00–18:00', date: 'Friday'),
    (title: 'Datenbanken', detail: '16:00–18:00', date: 'Friday'),
    (title: 'Mathematik I · Tutorium', detail: '16:00–19:00', date: 'Friday'),
  ]);
  static List<UniversityEntry> _decode(Object? value) => (value as List).map((e) {
    final row = e as Map;
    return (title: row['title'] as String, detail: row['detail'] as String, date: row['date'] as String);
  }).toList();
  static List<Map<String,String>> _encode(List<UniversityEntry> values) => [
    for (final e in values) {'title': e.title, 'detail': e.detail, 'date': e.date},
  ];
  static Future<void> load() async {
    final value = (await SharedPreferences.getInstance()).getString(_key);
    if (value == null) return;
    try {
      final data = jsonDecode(value) as Map;
      assignments.value = _decode(data['assignments']);
      timetable.value = _decode(data['timetable']);
    } catch (_) { /* Keep the editable defaults if saved data is malformed. */ }
  }
  static Future<void> save() async {
    await (await SharedPreferences.getInstance()).setString(_key, jsonEncode({
      'assignments': _encode(assignments.value), 'timetable': _encode(timetable.value),
    }));
  }
  static String due(String date) {
    final day = DateTime.tryParse(date);
    return day == null ? 'Date pending' : '${day.day} ${['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'][day.month - 1]}';
  }
}

class AssignmentPanel extends StatefulWidget {
  const AssignmentPanel({super.key});
  @override
  State<AssignmentPanel> createState() => _AssignmentPanelState();
}
class _AssignmentPanelState extends State<AssignmentPanel> {
  @override
  void initState() { super.initState(); unawaited(UniversitySchedule.load()); }
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<List<UniversityEntry>>(
    valueListenable: UniversitySchedule.assignments,
    builder: (context, rows, _) {
      final look = Look(context);
      final sorted = [...rows]..sort((a,b) => (a.date.isEmpty ? '9999' : a.date).compareTo(b.date.isEmpty ? '9999' : b.date));
      return ListView(key: const ValueKey('desktop-assignments'), padding: const EdgeInsets.symmetric(vertical: 5), children: [
        for (final item in sorted) InkWell(onTap: () => showUniversitySchedule(context, assignmentsFirst: true),
          child: Padding(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Row(children: [
              Expanded(child: Text(item.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: look.ink, fontSize: 12))),
              const SizedBox(width: 8),
              Text(UniversitySchedule.due(item.date), style: TextStyle(color: look.muted, fontSize: 11)),
            ]))),
        if (rows.isEmpty) TextButton(onPressed: () => showUniversitySchedule(context, assignmentsFirst: true), child: const Text('Add submission')),
      ]);
    });
}
Future<void> showUniversitySchedule(BuildContext context, {bool assignmentsFirst = false}) async {
  await UniversitySchedule.load();
  if (!context.mounted) return;
  await showDialog<void>(context: context, builder: (_) => _UniversityDialog(assignmentsFirst));
}
class _UniversityDialog extends StatefulWidget {
  final bool assignmentsFirst;
  const _UniversityDialog(this.assignmentsFirst);
  @override
  State<_UniversityDialog> createState() => _UniversityDialogState();
}
class _UniversityDialogState extends State<_UniversityDialog> {
  late bool _assignments = widget.assignmentsFirst;
  bool _week = true;
  static const days = ['Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday'];
  ValueNotifier<List<UniversityEntry>> get _entries => _assignments ? UniversitySchedule.assignments : UniversitySchedule.timetable;
  Future<void> _edit([int? index]) async {
    final source = _entries;
    final old = index == null ? null : source.value[index];
    final title = TextEditingController(text: old?.title ?? '');
    final detail = TextEditingController(text: old?.detail ?? '');
    final date = TextEditingController(text: old?.date ?? (_assignments ? '' : 'Monday'));
    final result = await showDialog<UniversityEntry>(context: context, builder: (context) => AlertDialog(
      title: Text(index == null ? 'Add item' : 'Edit item'),
      content: SizedBox(width: 360, child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: title, decoration: const InputDecoration(labelText: 'Title')),
        TextField(controller: detail, decoration: InputDecoration(labelText: _assignments ? 'Notes' : 'Time / room')),
        TextField(controller: date, decoration: InputDecoration(labelText: _assignments ? 'Due date (YYYY-MM-DD, or empty)' : 'Weekday (English)')),
      ])),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        TextButton(onPressed: () {
          final value = date.text.trim(), name = title.text.trim();
          if (name.isEmpty || (_assignments ? value.isNotEmpty && (DateTime.tryParse(value) == null || value.length != 10) : !days.contains(value))) return;
          Navigator.pop(context, (title: name, detail: detail.text.trim(), date: value));
        }, child: const Text('Save')),
      ],
    ));
    title.dispose(); detail.dispose(); date.dispose();
    if (result == null || !mounted) return;
    final values = [...source.value];
    if (index == null) { values.add(result); } else { values[index] = result; }
    source.value = values; await UniversitySchedule.save();
  }
  Future<void> _delete(int index) async {
    _entries.value = [..._entries.value]..removeAt(index);
    await UniversitySchedule.save();
  }
  @override
  Widget build(BuildContext context) {
    final look = Look(context);
    return AlertDialog(
      title: const Text('University schedule'),
      content: SizedBox(width: 840, height: 480, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          SegmentedButton<bool>(segments: const [ButtonSegment(value: false, label: Text('Timetable')), ButtonSegment(value: true, label: Text('Submissions'))],
            selected: {_assignments}, onSelectionChanged: (v) => setState(() => _assignments = v.single)),
          const Spacer(),
          if (!_assignments) TextButton(onPressed: () => setState(() => _week = !_week), child: Text(_week ? 'List' : 'Week')),
          TextButton.icon(onPressed: () => _edit(), icon: const Icon(Icons.add), label: const Text('Add')),
        ]),
        if (!_assignments) Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Text('WiSe 2026/27 · editable draft; verify times with the university.', style: TextStyle(fontSize: 12, color: look.muted))),
        Expanded(child: ValueListenableBuilder<List<UniversityEntry>>(valueListenable: _entries,
          builder: (_, entries, _) {
            Widget entry(int i) {
              final one = entries[i];
              return ListTile(dense: true, contentPadding: const EdgeInsets.symmetric(horizontal: 5), onTap: () => _edit(i),
                title: Text(one.title, style: const TextStyle(fontSize: 12)),
                subtitle: Text(_assignments ? [UniversitySchedule.due(one.date),one.detail].where((s)=>s.isNotEmpty).join(' · ') : '${one.date} · ${one.detail}', style: TextStyle(fontSize: 11,color: look.muted)),
                trailing: IconButton(tooltip: 'Remove', icon: const Icon(Icons.close, size: 15), onPressed: () => _delete(i)));
            }
            if (_assignments || !_week) return ListView(children: [for (var i=0;i<entries.length;i++) entry(i)]);
            return SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              for (final day in days.where((day) => days.indexOf(day) < 5 || entries.any((e) => e.date == day))) Container(width: 165, decoration: BoxDecoration(border: Border(right: BorderSide(color: look.line))), child: ListView(children: [
                Padding(padding: const EdgeInsets.all(8), child: Text(day, style: TextStyle(color: look.accent))),
                for (var i=0;i<entries.length;i++) if (entries[i].date == day) entry(i),
              ])),
            ]));
          })),
      ])),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
    );
  }
}

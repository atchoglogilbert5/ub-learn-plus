import '../script.dart';
import '../figure.dart';
import 'bwl_1.dart';
import 'bwl_2.dart';
import 'bwl_3.dart';
import 'bwl_4.dart';
import 'bwl_5.dart';
import 'bwl_6.dart';
import 'bwl_7.dart';
import 'bwl_8.dart';
import 'bwl_9.dart';
import 'vwl_1.dart';
import 'vwl_2.dart';
import 'vwl_3.dart';
import 'vwl_4.dart';
import 'vwl_5.dart';
import 'vwl_6.dart';
import 'vwl_7.dart';
import 'vwl_8.dart';
import 'vwl_10.dart';

// Keep the worked examples and explanations in the authoring files for later.
// Neither the reader nor quiz feedback receives those blocks in slide-only mode.
List<ScriptSheet> slidesOnly(List<ScriptSheet> lectures) => [
  for (final unit in lectures)
    ScriptSheet(unit.title, number: unit.number, [
      for (final page in unit.lessons)
        Lesson(number: page.number, title: page.title, page: page.page,
          slide: page.slide, general: const [], examples: const []),
    ]),
];

Map<String, Figure> _slideFigures(Map<String, Figure> figures) => {
  for (final entry in figures.entries)
    if (RegExp(r':s\d+$').hasMatch(entry.key)) entry.key: entry.value,
};

final bwlFigures = _slideFigures({
  ...bwl1Figures,
  ...bwl2Figures,
  ...bwl3Figures,
  ...bwl4Figures,
  ...bwl5Figures,
  ...bwl6Figures,
  ...bwl7Figures,
  ...bwl8Figures,
  ...bwl9Figures,
});
final vwlFigures = _slideFigures({
  ...vwl1Figures,
  ...vwl2Figures,
  ...vwl3Figures,
  ...vwl4Figures,
  ...vwl5Figures,
  ...vwl6Figures,
  ...vwl7Figures,
  ...vwl8Figures,
  ...vwl10Figures,
});

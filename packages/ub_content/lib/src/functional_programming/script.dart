import '../courses.dart';
import '../script.dart';
import 'blatt_1.dart';
import 'blatt_2.dart';
import 'blatt_3.dart';
import 'blatt_4.dart';
import 'blatt_5.dart';
import 'figures.dart';
import 'practice_figures.dart';
import 'glossary.dart';

/// Functional Programming in Haskell, one sheet per Übungszettel. The format of
/// the texts is described at parseBlocks; tool/check_haskell.py runs their code.
final Script functionalProgrammingScript = Script(functionalProgramming, [blatt1, blatt2, blatt3, blatt4, blatt5], haskellGlossary, figures: {...haskellFigures, ...haskellPracticeFigures});

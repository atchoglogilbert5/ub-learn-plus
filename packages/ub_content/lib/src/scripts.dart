import 'courses.dart';
import 'functional_programming/script.dart';
import 'mathematik_1/script.dart';
import 'script.dart';

/// The script of every course with content, by course id.
final Map<String, Script> scripts = {
  mathematik1.id: mathematik1Script,
  functionalProgramming.id: functionalProgrammingScript,
};

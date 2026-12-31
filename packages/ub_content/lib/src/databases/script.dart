import '../courses.dart';
import '../script.dart';
import 'blatt_1.dart';
import 'blatt_2.dart';
import 'blatt_3.dart';
import 'blatt_4.dart';
import 'figures.dart';
import 'glossary.dart';

/// Database and Information Systems, one sheet per Heimübung. The format of the texts is
/// described at parseBlocks; tool/check_databases.py runs their SQL and relational algebra.
final Script databasesScript = Script(databases, [databasesBlatt1, databasesBlatt2, databasesBlatt3, databasesBlatt4],
  databasesGlossary, heading: 'Heimübung', figures: databasesFigures);

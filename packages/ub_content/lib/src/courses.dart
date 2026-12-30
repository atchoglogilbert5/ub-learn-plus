import 'models.dart';
import 'mathematik_1/sheets.dart' as maths;
import 'formal_logic/sheets.dart';
import 'economics/bwl.dart';
import 'economics/vwl.dart';

// Pass this as `package` when loading a course image.
const contentPackage = 'ub_content';

const mathematik1 = Course('mathematik_1', 'Mathematics I', 'assets/courses/mathematik_1.png');
const functionalProgramming = Course('functional_programming', 'Functional Programming', 'assets/courses/functional_programming.png');
const formalLogic = Course('formal_logic', 'Formal Logic', 'assets/courses/formal_logic.png');
const bwl = Course('bwl', 'Business Administration', 'assets/courses/bwl.png', german: 'Betriebswirtschaftslehre');
const vwl = Course('vwl', 'Economics', 'assets/courses/vwl.png', german: 'Volkswirtschaftslehre');
const databases = Course('databases', 'Database and Information Systems', 'assets/courses/databases.png');
// English titles follow the module catalogue of Bielefeld University (ekvv.uni-bielefeld.de).
const List<Course> courses = [
  mathematik1,
  functionalProgramming,
  Course('object_oriented_programming', 'Object-Oriented Programming', 'assets/courses/object_oriented_programming.png',
    hasContent: false),
  formalLogic,
  bwl,
  vwl,
  databases,
  Course('computer_architecture', 'Computer Architecture', 'assets/courses/computer_architecture.png', hasContent: false),
  Course('computing_devices', 'Computing Devices', 'assets/courses/computing_devices.png', hasContent: false),
  Course('robotics', 'Robotics', 'assets/courses/robotics.png', hasContent: false),
  Course('data_science', 'Data Science', 'assets/courses/data_science.png', hasContent: false),
  Course('artificial_intelligence', 'Artificial Intelligence', 'assets/courses/artificial_intelligence.png', hasContent: false),
];

// Courses stored as plain topics. The reader shows every course through its
// Script, see scripts.dart.
List<Sheet> sheetsForCourse(Course course) => switch (course.id) {
  'mathematik_1' => maths.sheets,
  'formal_logic' => formalLogicSheets,
  'bwl' => bwlSheets,
  'vwl' => vwlSheets,
  _ => const [],
};


// WiWi courses follow the numbered units or lecture dates, not exercise sheets.
bool isTheoryOnly(Course course) => course.id == 'bwl' || course.id == 'vwl';
String sectionLabel(Course course) => switch (course.id) {
  'bwl' => 'Einheit',
  'vwl' => 'Termin',
  _ => 'Blatt',
};
int sectionNumber(Sheet sheet, int index) => sheet.number ?? index + 1;

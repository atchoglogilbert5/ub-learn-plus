import 'models.dart';
import 'mathematik_1/sheets.dart' as maths;
import 'formal_logic/sheets.dart';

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
  Course('artificial_intelligence', 'Artificial Intelligence – Part 1', 'assets/courses/artificial_intelligence.png', hasContent: false),
  Course('bwl_1', 'Business Administration I', 'assets/courses/bwl_1.png', german: 'BWL I', hasContent: false),
  Course('start_up_management', 'Start-up Management', 'assets/courses/start_up_management.png', german: 'Gründungsmanagement', hasContent: false),
  Course('mathematik_2', 'Mathematics II', 'assets/courses/mathematik_2.png', hasContent: false),
  Course('mathematik_4', 'Mathematics IV', 'assets/courses/mathematik_4.png', hasContent: false),
  Course('theoretical_computer_science', 'Foundations of Theoretical Computer Science', 'assets/courses/theoretical_computer_science.png', hasContent: false),
  Course('algorithms', 'Algorithms and Data Structures', 'assets/courses/algorithms.png', hasContent: false),
  Course('software_project', 'Software Group Project', 'assets/courses/software_project.png', hasContent: false),
  Course('accounting', 'Accounting', 'assets/courses/accounting.png', german: 'Rechnungswesen', hasContent: false),
  Course('bwl_2', 'Business Administration II', 'assets/courses/bwl_2.png', german: 'BWL II', hasContent: false),
  Course('mathematik_3', 'Mathematics III', 'assets/courses/mathematik_3.png', hasContent: false),
  Course('software_engineering', 'Software Engineering', 'assets/courses/software_engineering.png', hasContent: false),
  Course('visual_computing', 'Visual Computing', 'assets/courses/visual_computing.png', hasContent: false),
  Course('machine_learning', 'Foundations of Machine Learning', 'assets/courses/machine_learning.png', hasContent: false),
  Course('artificial_intelligence_2', 'Artificial Intelligence – Part 2', 'assets/courses/artificial_intelligence_2.png', hasContent: false),
  Course('bachelor_thesis', 'Bachelor’s Thesis', 'assets/courses/bachelor_thesis.png', german: 'Bachelorarbeit', hasContent: false),
  Course('innovation_technology', 'Innovation and Technology Management', 'assets/courses/innovation_technology.png', hasContent: false),
];

// Courses stored as plain topics. The reader shows every course through its
// Script, see scripts.dart.
List<Sheet> sheetsForCourse(Course course) => switch (course.id) {
  'mathematik_1' => maths.sheets,
  'formal_logic' => formalLogicSheets,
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

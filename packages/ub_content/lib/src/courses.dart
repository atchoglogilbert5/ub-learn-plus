import 'models.dart';
import 'mathematik_1/sheets.dart' as maths;
import 'formal_logic/sheets.dart';

// Pass this as `package` when loading a course image.
const contentPackage = 'ub_content';

const mathematik1 = Course('mathematik_1', 'Mathematics I', 'assets/courses/mathematik_1.png');
const formalLogic = Course('formal_logic', 'Formal Logic', 'assets/courses/formal_logic.png');
// English titles follow the module catalogue of Bielefeld University (ekvv.uni-bielefeld.de).
const List<Course> courses = [
  mathematik1,
  Course('functional_programming', 'Functional Programming', 'assets/courses/functional_programming.png',
    hasContent: false),
  Course('object_oriented_programming', 'Object-Oriented Programming', 'assets/courses/object_oriented_programming.png',
    hasContent: false),
  formalLogic,
  Course('databases', 'Database and Information Systems', 'assets/courses/databases.png', hasContent: false),
  Course('computer_architecture', 'Computer Architecture', 'assets/courses/computer_architecture.png', hasContent: false),
  Course('computing_devices', 'Computing Devices', 'assets/courses/computing_devices.png', hasContent: false),
  Course('robotics', 'Robotics', 'assets/courses/robotics.png', hasContent: false),
  Course('data_science', 'Data Science', 'assets/courses/data_science.png', hasContent: false),
  Course('artificial_intelligence', 'Artificial Intelligence', 'assets/courses/artificial_intelligence.png', hasContent: false),
];

// The content registry is shared by the reader and any future course consumers.
List<Sheet> sheetsForCourse(Course course) => switch (course.id) {
  'mathematik_1' => maths.sheets,
  'formal_logic' => formalLogicSheets,
  _ => const [],
};

import 'models.dart';

// Pass this as `package` when loading a course image.
const contentPackage = 'ub_content';

const mathematik1 = Course('mathematik_1', 'Mathematics I', 'assets/courses/mathematik_1.png');
// English titles follow the module catalogue of Bielefeld University (ekvv.uni-bielefeld.de).
const List<Course> courses = [
  mathematik1,
  Course('pdp', 'Principles of Programming', 'assets/courses/pdp.png', hasContent: false),
  Course('formal_logic', 'Formal Logic', 'assets/courses/formal_logic.png', hasContent: false),
  Course('databases', 'Database and Information Systems', 'assets/courses/databases.png', hasContent: false),
  Course('computer_architecture', 'Computer Architecture', 'assets/courses/computer_architecture.png', hasContent: false),
  Course('computing_devices', 'Computing Devices', 'assets/courses/computing_devices.png', hasContent: false),
  Course('robotics', 'Robotics', 'assets/courses/robotics.png', hasContent: false),
  Course('data_science', 'Data Science', 'assets/courses/data_science.png', hasContent: false),
  Course('artificial_intelligence', 'Artificial Intelligence', 'assets/courses/artificial_intelligence.png', hasContent: false),
];

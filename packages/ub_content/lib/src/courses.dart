import 'models.dart';

// Pass this as `package` when loading a course image.
const contentPackage = 'ub_content';

const mathematik1 = Course('mathematik_1', 'Mathematik I', 'assets/courses/mathematik_1.png');
const pdp = Course('pdp', 'Prinzipien der Programmierung', 'assets/courses/pdp.png', hasContent: false);
const List<Course> courses = [mathematik1, pdp];

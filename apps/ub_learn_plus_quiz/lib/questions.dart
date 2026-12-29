import 'package:ub_content/ub_content.dart';

// One quiz card: an exercise from the shared content and its worked solution.
class QuizQuestion {
  final String id, sheet, topic, text;
  final DetailedSolution? solution;
  const QuizQuestion(this.id, this.sheet, this.topic, this.text, this.solution);
}

// Courses without questions yet return an empty list.
List<QuizQuestion> questionsFor(Course course) {
  if (course.id != mathematik1.id) return const [];
  return [
    for (var i = 0; i < sheets.length; i++)
      for (var j = 0; j < sheets[i].topics.length; j++)
        if (actualExercises['${i + 1}.${j + 1}'] case final text?)
          QuizQuestion(
            '${i + 1}.${j + 1}',
            sheets[i].title,
            sheets[i].topics[j].title,
            text,
            detailedSolutions['${i + 1}.${j + 1}'],
          ),
  ];
}

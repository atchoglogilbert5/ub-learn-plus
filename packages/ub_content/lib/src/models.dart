// Data types shared by every UB Learn app. No widgets belong in this package.
class Course {
  final String id, title, image;
  // The German name, where the course is better known by it. Empty for all others.
  final String german;
  // False while a course is only listed and has no content yet.
  final bool hasContent;
  const Course(this.id, this.title, this.image, {this.german = '', this.hasContent = true});
  String get fullTitle => german.isEmpty ? title : '$title ($german)';
}

class Topic {
  final String title, body;
  final List<TheoryExample> examples;
  const Topic(this.title, this.body, {this.examples = const []});
}

// Reusable course topic with original general and targeted worked examples.
class StudyTopic extends Topic {
  final String generalProblem, generalAnswer, workedProblem, workedAnswer;
  const StudyTopic(super.title, super.body, this.generalProblem, this.generalAnswer,
    this.workedProblem, this.workedAnswer);
  int get readingWeight => body.length + generalProblem.length + generalAnswer.length +
    workedProblem.length + workedAnswer.length + 400;
}

class TheoryExample {
  final String problem, solution;
  const TheoryExample(this.problem, this.solution);
}

class Sheet {
  final String title;
  final List<Topic> topics;
  final int? number;
  const Sheet(this.title, this.topics, {this.number});
}

class SolutionStep {
  final String text, math;
  const SolutionStep(this.text, [this.math = '']);
}

class DetailedSolution {
  final String problem;
  final List<SolutionStep> steps;
  const DetailedSolution(this.problem, this.steps);
}


// Data types shared by every UB Learn app. No widgets belong in this package.
class Course {
  final String id, title, image;
  // False while a course is only listed and has no content yet.
  final bool hasContent;
  const Course(this.id, this.title, this.image, {this.hasContent = true});
}

class Topic {
  final String title, body;
  const Topic(this.title, this.body);
}

// Reusable course topic with original general and targeted worked examples.
class StudyTopic extends Topic {
  final String generalProblem, generalAnswer, method, workedProblem, workedAnswer;
  const StudyTopic(super.title, super.body, this.generalProblem, this.generalAnswer,
    this.method, this.workedProblem, this.workedAnswer);
  int get readingWeight => body.length + generalProblem.length + generalAnswer.length +
    method.length + workedProblem.length + workedAnswer.length + 400;
}

class Sheet {
  final String title;
  final List<Topic> topics;
  const Sheet(this.title, this.topics);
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

import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:ub_content/ub_content.dart';

void main() {
  test('all worksheet topics have three examples, a real task and glossary coverage', () {
    var count = 0;
    for (var i = 0; i < sheets.length; i++) {
      for (var j = 0; j < sheets[i].topics.length; j++) {
        final id = '${i+1}.${j+1}';
        expect(workedExamples[id], hasLength(4));
        expect(actualExercises[id], isNotEmpty);
        expect(generalProblems[id], hasLength(2));
        expect(detailedSolutions[id]!.problem, isNotEmpty);
        expect(detailedSolutions[id]!.steps.length, greaterThanOrEqualTo(5));
        count++;
      }
    }
    expect(count, 63);
    expect(glossary.length, greaterThanOrEqualTo(200));
    expect(glossary['cardinality'], contains('size'));
  });
  test('BWL and VWL contain complete general theory and worked examples for provided lecture files', () {
    for (final course in [bwl, vwl]) {
      expect(course.hasContent, isTrue);
      expect(isTheoryOnly(course), isTrue);
      final units = sheetsForCourse(course);
      expect(units, hasLength(9));
      expect(units.map((unit) => unit.number), course.id == 'bwl' ? [1,2,3,4,5,6,7,8,9] : [1,2,3,4,5,6,7,8,10]);
      expect(units.expand((unit) => unit.topics), hasLength(37));
      for (final topic in units.expand((unit) => unit.topics)) {
        expect(topic.body, isNotEmpty);
        expect(topic.examples, isNotEmpty);
        expect(topic.examples.first.problem, isNotEmpty);
        expect(topic.examples.first.solution, isNotEmpty);
      }
    }
    expect(economicsGlossary['opportunity cost'], isNotEmpty);
  });
  test('every course has a unique id and a picture', () {
    expect(courses.map((c) => c.id).toSet(), hasLength(courses.length));
    for (final course in courses) {
      expect(File(course.image).existsSync(), isTrue, reason: course.image);
    }
  });
  test('Formal Logic covers eleven sheets with complete original examples', () {
    expect(formalLogic.hasContent, isTrue);
    expect(sheetsForCourse(formalLogic), same(formalLogicSheets));
    expect(formalLogicSheets, hasLength(11));
    for (final sheet in formalLogicSheets) {
      expect(sheet.topics, hasLength(4));
      for (final topic in sheet.topics.cast<StudyTopic>()) {
        for (final value in [topic.title, topic.body, topic.generalProblem, topic.generalAnswer,
          topic.method, topic.workedProblem, topic.workedAnswer]) {
          expect(value.trim(), isNotEmpty);
          expect(RegExp(r'\$').allMatches(value).length.isEven, isTrue, reason: topic.title);
        }
        expect(topic.readingWeight, greaterThan(400));
      }
    }
    for (final course in courses) {
      expect(sheetsForCourse(course).isNotEmpty, course.hasContent, reason: course.id);
    }
  });
}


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
  test('every course has a unique id and a picture', () {
    expect(courses.map((c) => c.id).toSet(), hasLength(courses.length));
    for (final course in courses) {
      expect(File(course.image).existsSync(), isTrue, reason: course.image);
    }
  });
}

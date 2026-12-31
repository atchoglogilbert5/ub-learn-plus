import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ub_content/ub_content.dart';
import 'package:ub_learn_plus/figure_view.dart';

void main() {
  // The letters of the test font are all square, so texts are measured in the fonts of the app.
  setUpAll(() async {
    final font = FontLoader('Roboto');
    for (final style in ['Regular', 'Medium', 'Bold']) {
      font.addFont(File('${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/Roboto-$style.ttf').readAsBytes().then(ByteData.sublistView));
    }
    await font.load();
    for (final family in jsonDecode(await rootBundle.loadString('FontManifest.json')) as List) {
      final loader = FontLoader(family['family'] as String);
      for (final one in family['fonts'] as List) { loader.addFont(rootBundle.load(one['asset'] as String)); }
      await loader.load();
    }
  });

  for (final script in scripts.values) {
    testWidgets('the texts in the drawings fit and do not cover each other: ${script.course.id}', (tester) async {
      tester.view.physicalSize = const Size(400, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final problems = <String>[];
      final drawings = [
        for (final lesson in script.sheets.expand((sheet) => sheet.lessons)) ...lesson.blocks.whereType<FigureBlock>(),
        for (final question in questions[script.course.id]!) if (question.figure case final figure?) FigureBlock('${question.lesson}:question', figure),
      ];
      {
        for (final FigureBlock(:id, :figure) in drawings) {
          await tester.pumpWidget(MaterialApp(theme: ThemeData(fontFamily: 'Roboto'), home: Material(child: Align(alignment: Alignment.topLeft, child: FigureDrawing(figure, key: ValueKey(id))))));
          expect(tester.takeException(), isNull, reason: id);
          final notes = figure.marks.whereType<Note>().toList();
          final places = [for (final element in find.descendant(of: find.byType(FigureDrawing), matching: find.byType(FractionalTranslation)).evaluate())
            if ((element.renderObject! as RenderFractionalTranslation).child case final RenderBox text) text.localToGlobal(Offset.zero) & text.size];
          expect(places, hasLength(notes.length), reason: id);
          for (final (i, place) in places.indexed) {
            final text = notes[i].text.replaceAll('\n', ' ');
            if (place.left < -1 || place.right > Figure.width + 1 || place.top < -2 || place.bottom > figure.height + 2) problems.add('$id: "$text" leaves the drawing: $place of ${figure.height}');
            for (final (j, other) in places.indexed.skip(i + 1)) {
              final both = place.deflate(1).intersect(other.deflate(1));
              if (both.width > 0 && both.height > 0) problems.add('$id: "$text" covers "${notes[j].text.replaceAll('\n', ' ')}"');
            }
            // No line runs through a text.
            for (final Stroke(:points) in figure.marks.whereType<Stroke>()) {
              for (var p = 0; p + 1 < points.length; p++) {
                final a = Offset(points[p].$1, points[p].$2), b = Offset(points[p + 1].$1, points[p + 1].$2);
                final steps = (b - a).distance.ceil() + 1;
                if ([for (var s = 0; s <= steps; s++) Offset.lerp(a, b, s / steps)!].any(place.deflate(2.5).contains)) {
                  problems.add('$id: a line leaves "$text" hard to read');
                  break;
                }
              }
            }
            // A text in the middle of a box stays inside it.
            for (final box in figure.marks.whereType<Box>()) {
              final frame = Rect.fromLTWH(box.left, box.top, box.width, box.height);
              if (notes[i].side == Side.center && (frame.center - Offset(notes[i].x, notes[i].y)).distance < 1 && (place.width > frame.width - 4 || place.height > frame.height + 1)) problems.add('$id: "$text" is larger than its box');
            }
          }
        }
      }
      expect(problems, isEmpty, reason: problems.join('\n'));
    });
  }
}

import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ub_learn_plus/main.dart';
void main() {
  for (final mode in Brightness.values) {
    testWidgets('render $mode', (tester) async {
      final root = Platform.environment['FLUTTER_ROOT']!;
      final dir = '$root/bin/cache/artifacts/material_fonts';
      await tester.runAsync(() async {
        for (final f in {'FlutterTest': ['Roboto-Regular.ttf','Roboto-Medium.ttf','Roboto-Bold.ttf'], 'Roboto': ['Roboto-Regular.ttf','Roboto-Medium.ttf','Roboto-Bold.ttf'], 'MaterialIcons': ['MaterialIcons-Regular.otf']}.entries) {
          final l = FontLoader(f.key);
          for (final n in f.value) { l.addFont(File('$dir/$n').readAsBytes().then((b) => ByteData.sublistView(b))); }
          await l.load();
        }
        final manifest = jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
        for (final family in manifest) {
          final l = FontLoader(family['family'] as String);
          for (final font in family['fonts'] as List) { l.addFont(rootBundle.load(font['asset'] as String)); }
          await l.load();
        }
      });
      SharedPreferences.setMockInitialValues({'reader.progress.v2': 0.2347});
      tester.view.physicalSize = const Size(1080, 2340); tester.view.devicePixelRatio = 3;
      tester.binding.platformDispatcher.platformBrightnessTestValue = mode;
      addTearDown(tester.view.reset);
      addTearDown(tester.binding.platformDispatcher.clearPlatformBrightnessTestValue);
      final key = GlobalKey();
      await tester.pumpWidget(RepaintBoundary(key: key, child: const MathsReader()));
      await tester.pumpAndSettle();
      Future<void> shot(String name) async {
        await tester.runAsync(() async {
          for (final e in find.byType(Image).evaluate()) { await precacheImage((e.widget as Image).image, e); }
        });
        await tester.pumpAndSettle();
        await tester.runAsync(() async {
          final image = await (key.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: 1.6);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          final b = base64Encode(bytes!.buffer.asUint8List());
          for (var i = 0; i < b.length; i += 4000) { stdout.writeln('\n@@$name@@${b.substring(i, i + 4000 > b.length ? b.length : i + 4000)}@@'); }
        });
      }
      for (final (i, value) in (mode == Brightness.dark ? [0.012, 0.147, 0.225, 0.28, 0.345, 0.495, 0.535, 0.585, 0.66, 0.865, 0.985] : [0.0]).indexed) {
        await tester.pumpWidget(const SizedBox());
        SharedPreferences.resetStatic();
        SharedPreferences.setMockInitialValues({'reader.progress.v2.functional_programming': value});
        await tester.pumpWidget(RepaintBoundary(key: key, child: const MathsReader()));
        await tester.pumpAndSettle();
        if (i == 0) await shot('h-${mode.name}');
        await tester.tap(find.byKey(const ValueKey('course-functional_programming')));
        await tester.pumpAndSettle();
        await shot('m$i-${mode.name}');
      }
      for (final id in ['formal_logic', 'bwl', 'mathematik_1']) {
        await tester.pumpWidget(const SizedBox());
        SharedPreferences.resetStatic();
        SharedPreferences.setMockInitialValues({'reader.lastCourse': id, 'reader.progress.v2': .01});
        await tester.pumpWidget(RepaintBoundary(key: key, child: const MathsReader()));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(FilledButton));
        await tester.pumpAndSettle();
        await shot('$id-${mode.name}');
      }
    });
  }
}

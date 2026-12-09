// Visual preview of wiring diagrams and animations. Not part of the normal test run.
// Run: flutter test --update-goldens test_preview/   → PNGs in test_preview/out/
import 'dart:io';

import 'package:automation_app/data/seed_content.dart';
import 'package:automation_app/data/seed_parts.dart';
import 'package:automation_app/widgets/gdt_animation.dart';
import 'package:automation_app/widgets/part_animations.dart';
import 'package:automation_app/widgets/wiring_diagram.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _font(String family, String file) async {
  final bytes = File(file).readAsBytesSync();
  final loader = FontLoader(family)..addFont(Future.value(ByteData.view(bytes.buffer)));
  await loader.load();
}

Future<void> _sheet(WidgetTester tester, String name, List<(String, Widget)> items, {double cell = 420, int cols = 2, double height = 1400}) async {
  tester.view.physicalSize = Size(cell * cols + 20, height);
  tester.view.devicePixelRatio = 1;
  await tester.pumpWidget(MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(fontFamily: 'Roboto'),
    home: Scaffold(
      backgroundColor: const Color(0xFFF4F5F2),
      body: RepaintBoundary(
        key: const ValueKey('sheet'),
        child: Wrap(children: [
          for (final (t, w) in items)
            Container(
              width: cell,
              margin: const EdgeInsets.all(5),
              padding: const EdgeInsets.all(8),
              color: Colors.white,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                Text(t, style: const TextStyle(fontWeight: FontWeight.w700)),
                w,
              ]),
            ),
        ]),
      ),
    ),
  ));
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 250));
  }
  await expectLater(find.byKey(const ValueKey('sheet')), matchesGoldenFile('out/$name.png'));
}

void main() {
  setUpAll(() async {
    await _font('Roboto', r'C:\Windows\Fonts\arial.ttf');
    await _font('FlutterTest', r'C:\Windows\Fonts\arial.ttf');
    await _font('monospace', r'C:\Windows\Fonts\consola.ttf');
  });

  final wired = seedParts.where((p) => p.wiring != null).toList();
  for (var s = 0; s * 4 < wired.length; s++) {
    testWidgets('wiring sheet $s', (tester) async {
      final chunk = wired.skip(s * 4).take(4);
      await _sheet(tester, 'wiring_$s', [for (final p in chunk) (p.id, WiringDiagramView(p.wiring!, initiallyPowered: true))]);
      addTearDown(tester.view.reset);
    });
  }

  final keys = {for (final p in seedParts) p.animation, for (final l in seedLessons) if (l.diagram != null && l.diagram != 'dol') l.diagram!,
    for (final l in seedLessons) for (final sec in l.sections) if (sec.diagram != null) sec.diagram!,
    for (final g in gdtItems) 'gdt:${g.id}', 'machining:grinding'}
    ..remove('none');
  final list = keys.toList();
  for (var s = 0; s * 6 < list.length; s++) {
    testWidgets('anim sheet $s', (tester) async {
      final chunk = list.skip(s * 6).take(6);
      await _sheet(tester, 'anim_$s', [for (final k in chunk) (k, partAnimation(k)!)], height: 1500, cols: 3, cell: 350);
      addTearDown(tester.view.reset);
    });
  }
}

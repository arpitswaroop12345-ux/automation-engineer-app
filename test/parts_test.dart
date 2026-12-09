import 'package:automation_app/data/study_more_basics.dart';
import 'package:automation_app/data/study_more_elec.dart';
import 'package:automation_app/data/seed_courses.dart';
import 'package:automation_app/data/parts.dart';
import 'package:automation_app/data/part_definitions.dart';
import 'package:automation_app/data/seed_parts.dart';
import 'package:automation_app/screens/learn_screen.dart';
import 'package:automation_app/data/seed_content.dart';
import 'package:automation_app/widgets/gdt_animation.dart';
import 'package:automation_app/widgets/part_animations.dart';
import 'package:automation_app/widgets/part_calcs.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('every part has unique id, models, and a valid wiring diagram', () {
    final ids = <String>{};
    for (final p in seedParts) {
      expect(ids.add(p.id), isTrue, reason: 'duplicate id ${p.id}');
      expect(p.models.length, greaterThanOrEqualTo(2), reason: p.id);
      expect(p.how, isNotEmpty, reason: p.id);
      expect(partDefinitions.containsKey(p.id), isTrue, reason: 'definition for ${p.id}');
      expect(p.choose, isNotEmpty, reason: p.id);
      expect(p.animation == 'none' || partAnimation(p.animation) != null, isTrue, reason: 'animation ${p.animation}');
      final w = p.wiring;
      if (w == null) continue;
      expect(p.wiringSteps, isNotEmpty, reason: p.id);
      final terms = {for (final b in w.blocks) for (final t in b.terms) '${b.id}.${t.id}'};
      for (final wire in w.wires) {
        expect(terms, contains(wire.from), reason: '${p.id}: ${wire.from}');
        expect(terms, contains(wire.to), reason: '${p.id}: ${wire.to}');
      }
      for (final b in w.blocks) {
        expect(b.x >= 0 && b.x + b.w <= w.width && b.y >= 0 && b.y + b.h <= w.height, isTrue, reason: '${p.id}: block ${b.id} outside');
      }
    }
    expect(seedParts.length, greaterThanOrEqualTo(20));
  });

  test('parts survive a round trip through Firestore maps', () {
    for (final p in seedParts) {
      final back = Part.fromMap(p.id, p.toMap());
      expect(back.name, p.name);
      expect(back.models.length, p.models.length);
      expect(back.wiring?.wires.length, p.wiring?.wires.length);
      expect(back.category, p.category);
    }
  });

  testWidgets('every part page builds, animates and reacts to its controls', (tester) async {
    tester.view.physicalSize = const Size(1170, 15000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    for (final p in seedParts) {
      await tester.pumpWidget(MaterialApp(key: ValueKey(p.id), home: PartDetailScreen(p)));
      await tester.pump(const Duration(milliseconds: 300));
      for (final chip in find.byType(ChoiceChip).evaluate().toList()) {
        if (!chip.mounted) continue; // some chips are replaced when another chip is picked
        await tester.tap(find.byWidget(chip.widget), warnIfMissed: false);
        await tester.pump(const Duration(milliseconds: 700));
        await tester.pump(const Duration(milliseconds: 700));
      }
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 400));
      }
      debugPrint("ok ${p.id}");
    }
  });

  test('every calculator gives finite results for its defaults', () {
    for (final p in seedParts) {
      if (p.calc != null) expect(allCalcSpecs.containsKey(p.calc), isTrue, reason: 'calc ${p.calc}');
    }
    for (final spec in allCalcSpecs.values) {
      final out = spec.compute({for (final i in spec.inputs) i.key: i.value});
      expect(out, isNotEmpty, reason: spec.id);
      for (final o in out) {
        expect(o.value.contains('—') || o.value.contains('NaN') || o.value.contains('Infinity'), isFalse, reason: '${spec.id}: ${o.label}');
      }
    }
    String value(String id, String label) {
      final s = calcSpecs[id]!;
      return s.compute({for (final i in s.inputs) i.key: i.value}).firstWhere((o) => o.label == label).value;
    }

    expect(value('gearbox', 'Ratio i'), startsWith('20.0 : 1'));
    expect(value('gearbox', 'Motor torque'), '4.97 N·m');
    expect(value('bearing', 'L10h life'), '32018 h');
    expect(value('cylinder', 'Push force (theory)'), '1178 N');
    expect(value('hydraulic', 'Push force'), '49.9 kN');
    expect(value('ballscrew', 'Linear speed'), '7.5 m/min');
    expect(value('gear', 'Centre distance'), '80.00 mm');
    expect(value('chain', 'Chain length'), startsWith('90 links'));
  });

  testWidgets('every lesson animation builds and reacts to its controls', (tester) async {
    tester.view.physicalSize = const Size(1170, 4000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final keys = {
      for (final l in seedLessons) if (l.diagram != null && l.diagram != 'dol') l.diagram!,
      for (final l in seedLessons) for (final s in l.sections) if (s.diagram != null) s.diagram!,
      for (final l in seedLessons) for (final s in l.sections) for (final p in s.more) if (p.diagram != null) p.diagram!,
    };
    expect(keys.length, greaterThanOrEqualTo(50));
    // All 14 GD&T symbols plus datums and MMC are taught in the two GD&T chapters.
    expect(gdtItems.where((g) => keys.contains('gdt:${g.id}')).length, gdtItems.length);
    for (final k in keys) {
      final w = partAnimation(k);
      expect(w, isNotNull, reason: 'lesson diagram $k');
      await tester.pumpWidget(MaterialApp(key: ValueKey(k), home: Scaffold(body: SingleChildScrollView(child: w!))));
      await tester.pump(const Duration(milliseconds: 300));
      for (final chip in find.byType(ChoiceChip).evaluate().toList()) {
        if (!chip.mounted) continue; // some chips are replaced when another chip is picked
        await tester.tap(find.byWidget(chip.widget), warnIfMissed: false);
        await tester.pump(const Duration(milliseconds: 600));
      }
      for (final b in find.byType(OutlinedButton).evaluate().toList()) {
        await tester.tap(find.byWidget(b.widget), warnIfMissed: false);
        await tester.pump(const Duration(milliseconds: 600));
      }
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 500));
      }
      debugPrint('ok $k');
    }
  });

  test('every lesson belongs to a module and module numbers are unique per course', () {
    final ids = {for (final m in seedModules) m.id};
    for (final l in seedLessons) {
      expect(ids, contains(l.moduleId), reason: l.moduleId);
    }
    final seen = <String>{};
    for (final m in seedModules) {
      expect(seen.add('${m.track}#${m.number}'), isTrue, reason: '${m.track} ${m.number}');
    }
  });

  test('every Study more page belongs to a real lesson section', () {
    final keys = {for (final l in [...elBasicsLessons, ...autoLessons, ...meBasicsLessons, ...meDesignLessons, ...meDesign2Lessons, ...meProdLessons]) for (final s in l.sections) '${l.moduleId}|${s.heading}'};
    for (final k in studyMore.keys) {
      expect(keys, contains(k), reason: k);
      expect(studyMore[k], isNotEmpty, reason: k);
    }
    for (final k in studyMoreElec.keys) {
      expect(studyMoreBasics.containsKey(k), isFalse, reason: 'duplicate key $k');
    }
  });

  test('every electrical section has a Study more page and every lesson 4+ quiz questions', () {
    for (final l in [...elBasicsLessons, ...autoLessons]) {
      expect(l.quiz.length, greaterThanOrEqualTo(4), reason: l.moduleId);
      for (final s in l.sections) {
        expect(studyMore.containsKey('${l.moduleId}|${s.heading}'), isTrue, reason: '${l.moduleId}|${s.heading}');
      }
    }
  });
}

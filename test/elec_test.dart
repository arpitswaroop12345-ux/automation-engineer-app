import 'package:automation_app/data/seed_content.dart';
import 'package:automation_app/widgets/elec_calcs.dart';
import 'package:automation_app/widgets/formula_anims.dart';
import 'package:automation_app/widgets/part_animations.dart';
import 'package:flutter_test/flutter_test.dart';

double _out(String id, String label, [Map<String, double> over = const {}]) {
  final s = elecCalcSpecs[id]!;
  final v = {for (final i in s.inputs) i.key: i.value, ...over};
  final o = s.compute(v).firstWhere((o) => o.label == label);
  return double.parse(RegExp(r'-?[\d.]+').firstMatch(o.value.replaceAll(',', ''))!.group(0)!);
}

void main() {
  test('electrical formulas have animations with sensible defaults', () {
    final cases = <String, double>{
      'V = I × R': 24,
      'I = V ÷ R': 0.05,
      'P = V × I': 1000.5,
      'P = I² × R': 10,
      'R = ρ × L ÷ A': 0.7,
      'E = P × t': 3,
      'R(total) = R₁ + R₂': 200,
      'R(total) = R₁ × R₂ ÷ (R₁ + R₂)': 50,
      'V(peak) = √2 × V(rms)': 325.27,
      'V(line) = √3 × V(phase)': 398.37,
      'n(s) = 120 × f ÷ p': 1500,
      's = (n(s) − n) ÷ n(s)': 4,
      'τ = R × C': 1,
      'I(star) = I(delta) ÷ 3': 20,
      'f = 1 ÷ T': 50,
      'I = 4 + 16 × (PV − min) ÷ (max − min)': 13.6,
    };
    cases.forEach((expr, want) {
      final s = formulaAnimFor(expr);
      expect(s, isNotNull, reason: expr);
      final r = s!.calc([for (final i in s.inputs) i.def]);
      expect(r, closeTo(want, want * 0.01), reason: expr);
      expect(s.work([for (final i in s.inputs) i.def], r), isNotEmpty);
    });
  });

  test('every diagram key in the electrical lessons resolves', () {
    for (final l in seedLessons.where((l) => l.moduleId.startsWith('eb-') || l.moduleId.startsWith('el-'))) {
      for (final d in [l.diagram, for (final s in l.sections) s.diagram, for (final s in l.sections) for (final m in s.more) m.diagram]) {
        if (d == null || d == 'dol') continue;
        expect(partAnimation(d), isNotNull, reason: '${l.moduleId}: $d');
      }
    }
  });

  test('electrical calculators give the worked-example answers', () {
    expect(_out('motor-current', 'Full-load current (FLC)'), closeTo(4.56, 0.02));
    expect(mpcbRangeFor(4.56), (4.5, 6.3));
    expect(_out('star-delta', 'Overload relay setting (in the winding line)'), closeTo(24.2, 0.05));
    expect(_out('transformer', 'Fault current at the terminals'), closeTo(13.9, 0.05));
    expect(_out('ma420', 'Value → current'), closeTo(13.6, 0.01));
    expect(_out('pt100', 'Resistance at that temperature'), closeTo(138.51, 0.05));
    expect(_out('pt100', 'Temperature for that resistance', {'r': 119.4}), closeTo(50, 0.1));
    expect(_out('pf-correction', 'Capacitor bank needed'), closeTo(55.3, 0.2));
    expect(_out('vfd-speed', 'Motor speed'), closeTo(864, 0.5));
    for (final s in elecCalcSpecs.values) {
      final out = s.compute({for (final i in s.inputs) i.key: i.value});
      expect(out, isNotEmpty, reason: s.id);
      for (final o in out) {
        expect(o.value.contains('NaN') || o.value.contains('Infinity'), isFalse, reason: '${s.id} ${o.label}');
      }
    }
  });
}

import 'package:automation_app/widgets/formula_anims.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('hydraulic and pneumatic part formulas have an animation', () {
    for (final f in [
      'v ≈ Q ÷ A',
      'F = p × π × D² ÷ 40',
      'F = p × π × (D² − d²) ÷ 40',
      'v = Q ÷ (6 × A)',
      'P = p × Q ÷ (600 × η)',
    ]) {
      final s = formulaAnimFor(f);
      expect(s, isNotNull, reason: f);
      final v = [for (final i in s!.inputs) i.def];
      expect(s.calc(v).isFinite, isTrue, reason: f);
    }
    // 100 bar on a 50 mm bore: about 19.6 kN.
    expect(formulaAnimFor('F = p × π × D² ÷ 40')!.calc([100, 50]), closeTo(19635, 1));
    expect(formulaAnimFor('P = p × Q ÷ (600 × η)')!.calc([100, 20, 0.85]), closeTo(3.92, 0.01));
  });
}

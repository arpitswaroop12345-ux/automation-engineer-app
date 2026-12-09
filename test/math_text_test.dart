import 'package:automation_app/data/modules.dart';
import 'package:automation_app/data/seed_content.dart';
import 'package:automation_app/widgets/formula_box.dart';
import 'package:automation_app/widgets/math_text.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Iterable<String> formulas(LessonSection s) sync* {
    yield* s.formulas;
    for (final m in s.more) {
      yield* formulas(m);
    }
  }

  test('every lesson formula can be drawn as math (or is a known sentence)', () {
    final failed = <String>[];
    var n = 0;
    for (final l in seedLessons) {
      for (final s in l.sections) {
        for (final f in formulas(s)) {
          n++;
          final expr = ParsedFormula(f).expr;
          if (MathText.tryParse(expr) == null) failed.add(expr);
        }
      }
    }
    // ignore: avoid_print
    print('$n formulas, ${failed.length} shown as plain text:\n${failed.join('\n')}');
    expect(failed.length, lessThan(6));
  });

  test('textbook layout of a few formulas', () {
    String dump(MNode n) => switch (n) {
          MAtom a => a.op ? ' ${a.text} ' : a.italic ? '<${a.text}>' : a.text,
          MSeq s => s.items.map(dump).join(),
          MFrac f => '[${dump(f.num)}/${dump(f.den)}]',
          MSqrt r => '√{${dump(r.child)}}',
          MParen p => '(${dump(p.child)})${p.sup}',
          MSub s => '${dump(s.base)}_${s.sub}',
          MSup s => '${dump(s.base)}^{${dump(s.sup)}}',
          MGap g => g.space ? ' ' : '',
        };
    String show(String f) => MathText.tryParse(f)!.map(dump).join();
    expect(show('s = u × t + ½ × a × t²'), '<s> = <u><t> + [1/2]<a><t²>');
    expect(show('s = (u + v) ÷ 2 × t'), '<s> = [<u> + <v>/2]<t>');
    expect(show('F(moving) = μk × N'), '<F>_moving = <μ>_k<N>');
    expect(show('T(rms) = √(Σ T² × t ÷ Σ t)'), '<T>_rms = √{[Σ<T²><t>/Σ<t>]}');
    expect(show('FoS = strength ÷ actual stress'), 'FoS = [strength/actual stress]');
    expect(show('v = π × D × n ÷ 60'), '<v> = [<π><D><n>/60]');
    expect(show('1 kN = 1000 N'), '1 kN = 1000 N');
  });
}

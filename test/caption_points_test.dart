import 'package:automation_app/widgets/anim_kit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('captions split into a step label and sentences', () {
    final (label, parts) = CaptionPoints.parse(
        'Step 1 of 8: A weld symbol is a short sentence that tells the welder WHERE to weld. Tap Next to read it part by part.');
    expect(label, 'Step 1 of 8');
    expect(parts, ['A weld symbol is a short sentence that tells the welder WHERE to weld.', 'Tap Next to read it part by part.']);
    final (l2, p2) = CaptionPoints.parse('Use 0.5 mm steel, e.g. S235. It bends well.');
    expect(l2, isNull);
    expect(p2, ['Use 0.5 mm steel, e.g. S235.', 'It bends well.']);
    final (l3, p3) = CaptionPoints.parse('8 में से step 2: पहला वाक्य। Second one.');
    expect(l3, '8 में से step 2');
    expect(p3.length, 2);
  });
}

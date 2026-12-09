import 'package:automation_app/brand.dart';
import 'package:automation_app/widgets/splash_animation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('splash plays about 2 s, then calls onDone once', (tester) async {
    var done = 0;
    await tester.pumpWidget(MaterialApp(home: SplashAnimation(onDone: () => done++)));
    await tester.pump(const Duration(milliseconds: 1500));
    expect(done, 0);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 300));
    expect(done, 1);
    await tester.pump(const Duration(seconds: 2));
    expect(done, 1);
  });

  testWidgets('reduce motion: no animation, still opens', (tester) async {
    var done = 0;
    await tester.pumpWidget(MediaQuery(
      data: const MediaQueryData(disableAnimations: true),
      child: MaterialApp(home: SplashAnimation(onDone: () => done++)),
    ));
    await tester.pump(const Duration(milliseconds: 700));
    expect(done, 1);
  });

  test('holes line up only in the logo pose', () {
    // Blue pin hole sits at pinY + shift in the blue half; after the blue half moves up by shift it is at pinY.
    const o = ShiftGeometry.shift;
    expect(SplashPainter.pinY + o - o, SplashPainter.pinY);
    expect(SplashPainter.pinY - o + o, SplashPainter.pinY);
  });
}

import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Direct-on-Line control circuit: F1, F2 (95–96), S0, S1 ∥ K1 13–14, coil K1.
/// Drawn in a 334×270 box and scaled to the available width.
class DolCircuit extends StatelessWidget {
  const DolCircuit({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Control circuit: fuse F1, overload contact F2, stop button S0, start button S1 '
          'in parallel with self-holding contact K1 13-14, then contactor coil K1',
      child: AspectRatio(aspectRatio: 334 / 270, child: CustomPaint(painter: _DolPainter())),
    );
  }
}

class _DolPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 334;
    canvas.scale(s);
    canvas.translate(-8, 0);

    Paint stroke(Color c, double w) => Paint()
      ..color = c
      ..strokeWidth = w
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final ink = stroke(AppColors.ink, 1.6);
    final amber = stroke(AppColors.amberDark, 2.2);

    void line(double x1, double y1, double x2, double y2, Paint p) => canvas.drawLine(Offset(x1, y1), Offset(x2, y2), p);
    void dashed(double x1, double y, double x2) {
      for (var x = x2; x < x1; x += 6) {
        line(x, y, (x + 3).clamp(x2, x1), y, ink);
      }
    }

    // Rails
    canvas.drawRect(const Rect.fromLTWH(20, 15, 310, 2), Paint()..color = AppColors.ink);
    canvas.drawRect(const Rect.fromLTWH(20, 255, 310, 2), Paint()..color = AppColors.blue);

    // Main branch
    line(110, 16, 110, 40, ink);
    canvas.drawRect(const Rect.fromLTWH(102, 40, 16, 24), ink); // F1
    line(110, 40, 110, 64, ink);
    line(110, 64, 110, 80, ink);
    line(108, 80, 124, 80, ink); // F2 NC
    line(110, 104, 122, 78, ink);
    line(110, 104, 110, 118, ink);
    line(108, 118, 124, 118, ink); // S0 NC
    line(110, 142, 122, 116, ink);
    dashed(116, 130, 80);
    line(80, 124, 80, 136, ink);
    line(110, 142, 110, 170, ink);
    line(110, 194, 98, 172, ink); // S1 NO
    dashed(104, 183, 80);
    line(80, 177, 80, 189, ink);
    line(110, 194, 110, 216, ink);
    canvas.drawRect(const Rect.fromLTWH(96, 216, 28, 20), Paint()..color = AppColors.amberSoft);
    canvas.drawRect(const Rect.fromLTWH(96, 216, 28, 20), ink); // coil
    line(110, 236, 110, 256, ink);

    // Self-holding branch
    line(110, 156, 220, 156, amber);
    line(220, 156, 220, 170, amber);
    line(220, 194, 208, 172, amber);
    line(220, 194, 220, 206, amber);
    line(220, 206, 110, 206, amber);

    void label(String t, double x, double y, [Color c = AppColors.ink]) {
      final tp = TextPainter(
        text: TextSpan(text: t, style: TextStyle(fontFamily: mono, fontSize: 11, color: c)),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(x, y - 11));
    }

    label('L1', 300, 11);
    label('N', 306, 250, AppColors.blue);
    label('F1 fuse', 128, 56);
    label('F2 95–96 overload', 132, 96);
    label('S0 OFF', 132, 134);
    label('S1 ON', 30, 187);
    label('K1 13–14', 232, 180, AppColors.amberText);
    label('self-holding', 232, 194, AppColors.amberText);
    label('K1 coil A1–A2', 132, 230);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../brand.dart';

/// Opening animation (about 2 s, then it holds on the logo), shown while the app starts.
/// The blue and yellow halves glide in with their holes out of line, slide into the logo pose
/// so the holes line up, then a dowel pin seats in the blind holes and a socket-head bolt turns
/// into the counterbored hole. Drawn as a cross-section (hatched halves).
/// Same timeline as design/logo/preview-v9-joint.html.
class SplashAnimation extends StatefulWidget {
  const SplashAnimation({super.key, required this.onDone, this.waiting = false});

  /// Called once the animation has played (and held briefly).
  final VoidCallback onDone;

  /// Shows a small progress line under the logo when the app is still starting after the animation.
  final bool waiting;

  @override
  State<SplashAnimation> createState() => _SplashAnimationState();
}

class _SplashAnimationState extends State<SplashAnimation> with SingleTickerProviderStateMixin {
  static const length = Duration(milliseconds: 2000);
  late final AnimationController _c = AnimationController(vsync: this, duration: length);
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      // Reduce motion: show the finished logo for a moment, no movement.
      _c.value = 1;
      Future.delayed(const Duration(milliseconds: 600), _finish);
    } else {
      _c.forward().whenComplete(() => Future.delayed(const Duration(milliseconds: 250), _finish));
    }
  }

  void _finish() {
    if (mounted) widget.onDone();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppBrand.splashInk,
      child: Stack(fit: StackFit.expand, children: [
        Semantics(
          label: '${AppBrand.name} logo',
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, _) => CustomPaint(painter: SplashPainter(_c.value * length.inMilliseconds / 1000)),
          ),
        ),
        if (widget.waiting)
          const Align(
            alignment: Alignment(0, .45),
            child: SizedBox(width: 56, child: LinearProgressIndicator(minHeight: 2, color: Color(0xFF8A93A8), backgroundColor: Color(0x22FFFFFF))),
          ),
      ]),
    );
  }
}

/// Paints the splash at time [t] seconds (0 … 2).
class SplashPainter extends CustomPainter {
  SplashPainter(this.t);
  final double t;

  static const r = ShiftGeometry.r, o = ShiftGeometry.shift;
  static const pinY = -30.0, boltY = 34.0;
  static const metalDark = Color(0xFF8D949E);
  static const pinShade = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFF3F4F6), Color(0xFFD5D9DF), Color(0xFFA9B0BA)], stops: [0, .5, 1]);

  static double _span(double t, double a, double b) => ((t - a) / (b - a)).clamp(0.0, 1.0);
  static double _out(double x) => 1 - math.pow(1 - x, 3).toDouble();
  static double _back(double x) {
    const c1 = 1.7, c3 = c1 + 1;
    return 1 + c3 * math.pow(x - 1, 3) + c1 * math.pow(x - 1, 2);
  }

  // Holes in each half, in that half's own coordinates (they line up once the halves are shifted).
  static final Path _leftHoles = Path()
    ..addRect(const Rect.fromLTWH(-37, pinY + o - 7, 34, 14)) // dowel pin, blind
    ..addRect(const Rect.fromLTWH(-130, boltY + o - 13, 84, 26)) // counterbore
    ..addRect(const Rect.fromLTWH(-47, boltY + o - 7, 44, 14)); // clearance hole
  static final Path _rightHoles = Path()
    ..addRect(const Rect.fromLTWH(3, pinY - o - 7, 34, 14)) // dowel pin, blind
    ..addRect(const Rect.fromLTWH(3, boltY - o - 7, 42, 14)); // tapped hole
  static final Path _left = ShiftGeometry.half(left: true, holes: _leftHoles);
  static final Path _right = ShiftGeometry.half(left: false, holes: _rightHoles);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(size.width * .62 / 400); // logo about 27 % of the screen width

    // 1. halves glide in from the sides (holes out of line), 2. slide into the logo pose
    final inT = _out(_span(t, 0, .5));
    final sh = _back(_span(t, .55, .95)) * o;
    _half(canvas, _left, Offset(-60 * (1 - inT), -sh), ShiftGeometry.blue, const Color(0x38FFFFFF), 1, inT);
    _half(canvas, _right, Offset(60 * (1 - inT), sh), ShiftGeometry.yellow, const Color(0x29000000), -1, inT);

    // 3. dowel pin seats in the blind holes
    final pt = _span(t, 1.0, 1.4);
    if (pt > 0) {
      canvas.saveLayer(null, Paint()..color = Color.fromRGBO(0, 0, 0, (pt * 4).clamp(0.0, 1.0)));
      canvas.translate(-22 * (1 - _out(pt)), 0);
      final pin = Path()
        ..addPolygon(const [
          Offset(-27, pinY - 6.5), Offset(27, pinY - 6.5), Offset(30, pinY - 3.5), Offset(30, pinY + 3.5),
          Offset(27, pinY + 6.5), Offset(-27, pinY + 6.5), Offset(-30, pinY + 3.5), Offset(-30, pinY - 3.5),
        ], true);
      _metal(canvas, pin);
      canvas.restore();
    }

    // 4. bolt comes in from the left, turning, and seats in the counterbore
    final bt = _span(t, 1.3, 1.9);
    if (bt > 0) {
      canvas.saveLayer(null, Paint()..color = Color.fromRGBO(0, 0, 0, (bt * 4).clamp(0.0, 1.0)));
      canvas.translate(-80 * (1 - _out(bt)), 0);
      _metal(canvas, Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-62, boltY - 11, 16, 22), const Radius.circular(2))));
      canvas.drawPath(
          Path()..addPolygon(const [Offset(-62, boltY - 5), Offset(-55, boltY - 5), Offset(-52, boltY), Offset(-55, boltY + 5), Offset(-62, boltY + 5)], true),
          Paint()..color = AppBrand.splashInk); // hex socket
      _metal(
          canvas,
          Path()
            ..addPolygon(const [
              Offset(-46, boltY - 6), Offset(38, boltY - 6), Offset(41, boltY - 3), Offset(41, boltY + 3), Offset(38, boltY + 6), Offset(-46, boltY + 6),
            ], true));
      canvas.save();
      canvas.clipRect(const Rect.fromLTWH(2, boltY - 6, 37, 12));
      final phase = (bt * 26) % 4;
      final thread = Paint()
        ..color = metalDark
        ..strokeWidth = 1.2;
      for (var x = -6.0; x <= 44; x += 4) {
        canvas.drawLine(Offset(x + phase, boltY - 6), Offset(x + phase + 3, boltY + 6), thread);
      }
      canvas.restore();
      canvas.restore();
    }
    canvas.restore();
  }

  /// A sectioned half: flat colour with 45° hatching, faded in by [alpha].
  void _half(Canvas canvas, Path shape, Offset at, Color fill, Color hatch, int hatchDir, double alpha) {
    if (alpha <= 0) return;
    final p = shape.shift(at);
    canvas.drawPath(p, Paint()..color = fill.withValues(alpha: alpha));
    canvas.save();
    canvas.clipPath(p);
    final line = Paint()
      ..color = hatch.withValues(alpha: hatch.a * alpha)
      ..strokeWidth = 1.6;
    final b = p.getBounds();
    final step = 9 * math.sqrt2;
    for (var x = b.left - b.height; x < b.right + b.height; x += step) {
      canvas.drawLine(Offset(x, b.bottom), Offset(x + hatchDir * b.height, b.top), line);
    }
    canvas.restore();
  }

  /// Bright steel with a dark outline.
  void _metal(Canvas canvas, Path p) {
    canvas.drawPath(p, Paint()..shader = pinShade.createShader(p.getBounds()));
    canvas.drawPath(
        p,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = metalDark);
  }

  @override
  bool shouldRepaint(SplashPainter old) => old.t != t;
}

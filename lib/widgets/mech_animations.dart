import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'anim_kit.dart';

/// Animations for mechanical BOPs: gears, chains, belts, bearings, linear motion, fluid power.

const cSteel = Color(0xFFB8BEC6);
const cSteelDark = Color(0xFF6E7781);
const cAir = Color(0xFF6CB4EE);
const cOil = Color(0xFFB8741A);

/// A spur gear outline with [teeth] teeth of half-height [h], rotated by [angle].
void gear(
  Canvas c,
  Offset ctr,
  double r,
  int teeth,
  double angle,
  Color fill, {
  double h = 3.2,
}) {
  final p = Path();
  final pitch = 2 * math.pi / teeth;
  Offset at(double a, double rr) => ctr + Offset(math.cos(a), math.sin(a)) * rr;
  for (var k = 0; k < teeth; k++) {
    final a = angle + k * pitch;
    final pts = [
      at(a, r - h),
      at(a + .18 * pitch, r + h),
      at(a + .42 * pitch, r + h),
      at(a + .6 * pitch, r - h),
    ];
    if (k == 0) {
      p.moveTo(pts[0].dx, pts[0].dy);
    } else {
      p.lineTo(pts[0].dx, pts[0].dy);
    }
    for (final q in pts.skip(1)) {
      p.lineTo(q.dx, q.dy);
    }
  }
  p.close();
  c.drawPath(p, Paint()..color = fill);
  c.drawPath(
    p,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..color = AppColors.ink,
  );
  c.drawCircle(ctr, math.max(4, r * .22), Paint()..color = Colors.white);
  c.drawCircle(
    ctr,
    math.max(4, r * .22),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..color = AppColors.ink,
  );
  line(
    c,
    ctr + Offset(math.cos(angle), math.sin(angle)) * r * .3,
    ctr + Offset(math.cos(angle), math.sin(angle)) * (r - h - 2),
    AppColors.ink,
    width: 2,
  );
}

/// Loop around two pulleys (top run from left to right = clockwise).
Path loopPath(Offset c1, double r1, Offset c2, double r2) => Path()
  ..moveTo(c1.dx, c1.dy - r1)
  ..lineTo(c2.dx, c2.dy - r2)
  ..arcTo(Rect.fromCircle(center: c2, radius: r2), -math.pi / 2, math.pi, false)
  ..lineTo(c1.dx, c1.dy + r1)
  ..arcTo(Rect.fromCircle(center: c1, radius: r1), math.pi / 2, math.pi, false)
  ..close();

void arrow(Canvas c, Offset a, Offset b, Color color, {double width = 2.5}) {
  line(c, a, b, color, width: width);
  final d = (b - a) / (b - a).distance;
  final n = Offset(-d.dy, d.dx);
  final head = Path()
    ..moveTo(b.dx, b.dy)
    ..lineTo((b - d * 8 + n * 4.5).dx, (b - d * 8 + n * 4.5).dy)
    ..lineTo((b - d * 8 - n * 4.5).dx, (b - d * 8 - n * 4.5).dy)
    ..close();
  c.drawPath(head, Paint()..color = color);
}

// ===========================================================================
// Gearbox: small pinion drives a big gear; the output lifts a load.
// ===========================================================================

class GearboxAnim extends StatefulWidget {
  const GearboxAnim({super.key});
  @override
  State<GearboxAnim> createState() => _GearboxAnimState();
}

class _GearboxAnimState extends AnimState<GearboxAnim> {
  int z2 = 36;
  int kwIndex = 2;
  static const z1 = 12, m = 2.4;
  static const kws = [
    0.37,
    0.55,
    0.75,
    1.1,
    1.5,
    2.2,
  ]; // standard IEC motor sizes
  static const n1 = 1440.0; // 4-pole motor on 50 Hz
  static const eta = 0.97; // one spur stage
  static const drumR = 0.05; // m
  double a1 = 0, lift = 0;

  double get ratio => z2 / z1;
  double get kw => kws[kwIndex];
  double get t1 => 9550 * kw / n1; // N·m
  double get n2 => n1 / ratio;
  double get t2 => t1 * ratio * eta;
  double get pOut => kw * eta;

  static String _f(double v) => v >= 100
      ? v.toStringAsFixed(0)
      : (v >= 10 ? v.toStringAsFixed(1) : v.toStringAsFixed(2));

  @override
  void tick(double dt) {
    a1 += dt * 4;
    lift = (lift + dt * 4 / ratio * 3) % 60;
  }

  @override
  Widget build(BuildContext context) {
    final i = ratio.toStringAsFixed(0);
    return AnimFrame(
      label: 'Gearbox animation',
      painter: _paint,
      caption:
          'Power goes in, power comes out (minus ~3 % heat). P = T × ω, so if speed drops $i×, torque rises about $i×.\n'
          'Motor: T₁ = 9550 × P ÷ n = 9550 × $kw ÷ ${n1.toStringAsFixed(0)} = ${_f(t1)} N·m.\n'
          'Output: n₂ = n₁ ÷ i = ${n2.toStringAsFixed(0)} rpm;  T₂ = T₁ × i × η = ${_f(t1)} × $i × 0.97 = ${_f(t2)} N·m.\n'
          'On a Ø100 mm drum that is a rope pull of T₂ ÷ r = ${_f(t2 / drumR)} N (≈ ${(t2 / drumR / 9.81).toStringAsFixed(0)} kg).',
      controls: [
        choice('2 : 1', z2 == 24, () => setState(() => z2 = 24)),
        choice('3 : 1', z2 == 36, () => setState(() => z2 = 36)),
        choice('4 : 1', z2 == 48, () => setState(() => z2 = 48)),
        sliderRow(
          'Motor',
          kwIndex.toDouble(),
          0,
          kws.length - 1.0,
          (v) => setState(() => kwIndex = v.round()),
          '$kw kW',
        ),
      ],
    );
  }

  void _paint(Canvas c) {
    const r1 = z1 * m / 2;
    final r2 = z2 * m / 2;
    const p1 = Offset(70, 100);
    final p2 = Offset(p1.dx + r1 + r2, 100);
    // Motor
    box(
      c,
      Rect.fromLTWH(8, 78, 40, 44),
      fill: AppColors.blueSoft,
      stroke: AppColors.blue,
    );
    txt(
      c,
      'Motor',
      const Offset(28, 100),
      size: 9,
      bold: true,
      color: AppColors.blueText,
    );
    line(c, const Offset(48, 100), p1, cSteelDark, width: 5);
    gear(c, p1, r1, z1, a1, AppColors.amber);
    gear(c, p2, r2, z2, -a1 / ratio + math.pi / z2, cSteel);
    // Output shaft to a drum on the right; the rope winds up and lifts the load.
    final drum = Offset(p2.dx + r2 + 34, 100);
    line(c, p2, drum, cSteelDark, width: 4);
    c.drawCircle(drum, 12, Paint()..color = AppColors.inkSoft);
    c.drawCircle(
      drum,
      12,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = AppColors.ink,
    );
    final ropeLen = 22 + (60 - lift) / 2;
    line(
      c,
      drum + const Offset(12, 0),
      drum + Offset(12, ropeLen),
      AppColors.ink,
      width: 1.5,
    );
    box(
      c,
      Rect.fromCenter(
        center: drum + Offset(12, ropeLen + 9),
        width: 26,
        height: 18,
      ),
      fill: AppColors.ink,
    );
    txt(
      c,
      'Load',
      drum + Offset(12, ropeLen + 9),
      size: 7,
      color: Colors.white,
    );
    // Live numbers: input on the left, output on the right.
    txt(
      c,
      'INPUT · fast, weak',
      const Offset(46, 12),
      size: 8,
      color: AppColors.amberDark,
      bold: true,
    );
    txt(c, 'P = $kw kW', const Offset(46, 25), size: 8.5);
    txt(
      c,
      'n₁ = ${n1.toStringAsFixed(0)} rpm',
      const Offset(46, 37),
      size: 8.5,
    );
    txt(
      c,
      'T₁ = ${_f(t1)} N·m',
      const Offset(46, 50),
      size: 9,
      bold: true,
      color: AppColors.amberDark,
    );
    txt(
      c,
      'OUTPUT · slow, strong',
      const Offset(272, 12),
      size: 8,
      color: AppColors.blueText,
      bold: true,
    );
    txt(c, 'P₂ = ${_f(pOut)} kW', const Offset(272, 25), size: 8.5);
    txt(
      c,
      'n₂ = ${n2.toStringAsFixed(0)} rpm',
      const Offset(272, 37),
      size: 8.5,
    );
    txt(
      c,
      'T₂ = ${_f(t2)} N·m',
      const Offset(272, 50),
      size: 9,
      bold: true,
      color: AppColors.blueText,
    );
    txt(
      c,
      'i = $z2 ÷ $z1 = ${ratio.toStringAsFixed(0)}',
      p2 + Offset(0, r2 + 12),
      size: 8.5,
      bold: true,
    );
  }
}

// ===========================================================================
// Gears: direction of rotation, with and without an idler.
// ===========================================================================

class GearsAnim extends StatefulWidget {
  const GearsAnim({super.key});
  @override
  State<GearsAnim> createState() => _GearsAnimState();
}

class _GearsAnimState extends AnimState<GearsAnim> {
  bool idler = false;
  double a = 0;

  @override
  void tick(double dt) => a += dt * 1.6;

  @override
  Widget build(BuildContext context) => AnimFrame(
    label: 'Spur gears animation',
    painter: _paint,
    caption: idler
        ? 'With an idler gear in the middle, the last gear turns the SAME way as the first. The idler does not change the ratio.'
        : 'Two gears in mesh turn in OPPOSITE directions. 20 teeth driving 40: i = z₂ ÷ z₁ = 2. '
              'With 1440 rpm and 5 N·m in: n₂ = 1440 ÷ 2 = 720 rpm, T₂ = 5 × 2 × 0.98 = 9.8 N·m. Speed halves, torque doubles.',
    controls: [
      choice('Two gears', !idler, () => setState(() => idler = false)),
      choice('Add an idler', idler, () => setState(() => idler = true)),
    ],
  );

  void _paint(Canvas c) {
    const m = 2.2;
    const z1 = 20, zi = 14, z2 = 40;
    const r1 = z1 * m / 2, ri = zi * m / 2, r2 = z2 * m / 2;
    const p1 = Offset(60, 95);
    gear(c, p1, r1, z1, a, AppColors.amber);
    _dir(c, p1, r1, true);
    if (!idler) {
      const p2 = Offset(60 + r1 + r2, 95);
      gear(c, p2, r2, z2, -a * z1 / z2 + math.pi / z2, cSteel);
      _dir(c, p2, r2, false);
    } else {
      const pi = Offset(60 + r1 + ri, 95);
      const p2 = Offset(60 + r1 + 2 * ri + r2, 95);
      gear(c, pi, ri, zi, -a * z1 / zi + math.pi / zi, AppColors.blueSoft);
      gear(c, p2, r2, z2, a * z1 / z2, cSteel);
      _dir(c, p2, r2, true);
      txt(
        c,
        'idler',
        pi + const Offset(0, ri + 14),
        size: 9,
        color: AppColors.blueText,
        bold: true,
      );
    }
    txt(
      c,
      'driver',
      p1 + const Offset(0, r1 + 14),
      size: 9,
      color: AppColors.amberDark,
      bold: true,
    );
  }

  void _dir(Canvas c, Offset ctr, double r, bool cw) {
    final rect = Rect.fromCircle(center: ctr, radius: r + 10);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = AppColors.green;
    c.drawArc(rect, -math.pi * .8, math.pi * .5, false, paint);
    final endA = cw ? -math.pi * .3 : -math.pi * .8;
    final tip = ctr + Offset(math.cos(endA), math.sin(endA)) * (r + 10);
    final tan = Offset(-math.sin(endA), math.cos(endA)) * (cw ? 1 : -1);
    arrow(c, tip - tan * 2, tip + tan * 4, AppColors.green, width: 2);
  }
}

// ===========================================================================
// Chain and belt drives
// ===========================================================================

class LoopDriveAnim extends StatefulWidget {
  const LoopDriveAnim({super.key, this.belt = false});
  final bool belt;
  @override
  State<LoopDriveAnim> createState() => _LoopDriveAnimState();
}

class _LoopDriveAnimState extends AnimState<LoopDriveAnim> {
  int z2 = 34;
  bool slack = false;
  double s = 0;

  @override
  void tick(double dt) => s += dt * 40;

  @override
  Widget build(BuildContext context) {
    final belt = widget.belt;
    return AnimFrame(
      label: belt ? 'Timing belt animation' : 'Chain drive animation',
      painter: _paint,
      caption: belt
          ? 'The belt teeth lock into the pulley grooves, so it never slips. 20 teeth driving ${z2 == 34 ? 40 : 20} teeth → ratio ${z2 == 34 ? 2 : 1} : 1. '
                '5 mm pitch at 1440 rpm: belt speed v = z × p × n = 20 × 5 × 1440 ÷ 60 000 = 2.4 m/s; output ${z2 == 34 ? 720 : 1440} rpm, torque ×${z2 == 34 ? 2 : 1} (η ≈ 98 %).'
          : (slack
                ? 'Too slack: the chain can jump teeth. Tension until the slack side sags about 2 % of the centre distance.'
                : 'Sprocket teeth catch the rollers. 17 teeth driving ${z2 == 34 ? 34 : 17} → the big sprocket turns ${z2 == 34 ? 'half' : 'the same'} speed. '
                      '½" chain at 300 rpm: v = 17 × 12.7 × 300 ÷ 60 000 = 1.1 m/s. With 20 N·m in, the output gives ${z2 == 34 ? '≈ 39' : '≈ 19.4'} N·m (η ≈ 97 %).'),
      controls: [
        choice('2 : 1', z2 == 34, () => setState(() => z2 = 34)),
        choice('1 : 1', z2 == 17, () => setState(() => z2 = 17)),
        if (!belt)
          choice('Too slack', slack, () => setState(() => slack = !slack)),
      ],
    );
  }

  void _paint(Canvas c) {
    final belt = widget.belt;
    const r1 = 26.0;
    final r2 = z2 == 34 ? 50.0 : 26.0;
    const c1 = Offset(70, 92);
    final c2 = Offset(220, 92 - (r2 - r1) * 0);
    final a1 = s / r1, a2 = s / r2;
    if (belt) {
      _pulley(c, c1, r1, a1, AppColors.amber);
      _pulley(c, c2, r2, a2, cSteel);
    } else {
      gear(c, c1, r1, 17, a1, AppColors.amber, h: 4);
      gear(c, c2, r2, z2, a2, cSteel, h: 4);
    }
    var path = loopPath(c1, r1 + 4, c2, r2 + 4);
    if (slack && !belt) {
      // Sagging bottom run. The chain must leave the driven sprocket and reach the driver along a
      // tangent, so the sag starts a little before the bottom of each sprocket and both ends of the
      // curve point the same way as the chain on the sprocket (no kink where it "sticks").
      final ra = r1 + 4, rb = r2 + 4;
      final beta = math.asin(
        (rb - ra) / (c2.dx - c1.dx),
      ); // tilt of the straight top run
      final top =
          -math.pi / 2 -
          beta; // angle of the top tangent point on both sprockets
      const delta = 0.5; // how early the chain leaves the sprocket (rad)
      final leave = math.pi / 2 + beta - delta; // on the driven sprocket
      final reach = math.pi / 2 + beta + delta; // on the driver
      Offset on(Offset ctr, double r, double a) =>
          ctr + Offset(math.cos(a), math.sin(a)) * r;
      Offset dir(double a) =>
          Offset(-math.sin(a), math.cos(a)); // direction of travel at angle a
      final p0 = on(c2, rb, leave), p3 = on(c1, ra, reach);
      final hnd = (p0 - p3).distance * 0.42;
      path = Path()
        ..moveTo(on(c1, ra, top).dx, on(c1, ra, top).dy)
        ..lineTo(on(c2, rb, top).dx, on(c2, rb, top).dy)
        ..arcTo(
          Rect.fromCircle(center: c2, radius: rb),
          top,
          leave - top,
          false,
        )
        ..cubicTo(
          (p0 + dir(leave) * hnd).dx,
          (p0 + dir(leave) * hnd).dy,
          (p3 - dir(reach) * hnd).dx,
          (p3 - dir(reach) * hnd).dy,
          p3.dx,
          p3.dy,
        )
        ..arcTo(
          Rect.fromCircle(center: c1, radius: ra),
          reach,
          top + 2 * math.pi - reach,
          false,
        )
        ..close();
    }
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = belt ? 7 : 5
      ..color = belt ? const Color(0xFF2B2F33) : cSteelDark;
    c.drawPath(path, stroke);
    for (final m in path.computeMetrics()) {
      const gap = 8.0;
      for (var d = s % gap; d < m.length; d += gap) {
        final t = m.getTangentForOffset(d);
        if (t == null) continue;
        if (belt) {
          final n = Offset(-t.vector.dy, t.vector.dx);
          line(
            c,
            t.position + n * 3,
            t.position + n * 5,
            const Color(0xFF555B61),
            width: 2,
          );
        } else {
          c.drawCircle(t.position, 2.6, Paint()..color = Colors.white);
          c.drawCircle(
            t.position,
            2.6,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1
              ..color = AppColors.ink,
          );
        }
      }
    }
    txt(
      c,
      belt ? 'driver pulley' : 'driver',
      Offset(c1.dx - 34, c1.dy + 56),
      size: 9,
      color: AppColors.amberDark,
      bold: true,
    );
    // Live numbers: speed goes down by the ratio, torque goes up by the same ratio (power stays almost the same).
    final i = z2 == 34 ? 2.0 : 1.0;
    final n1 = belt ? 1440.0 : 300.0, t1 = belt ? 9550 * 1.5 / 1440 : 20.0, eta = belt ? .98 : .97;
    String f1(double v) => v.toStringAsFixed(1);
    txt(c, belt ? 'INPUT · motor 1.5 kW' : 'INPUT', const Offset(70, 10), size: 8, bold: true, color: AppColors.amberDark);
    txt(c, 'n₁ = ${n1.toStringAsFixed(0)} rpm · T₁ = ${f1(t1)} N·m', const Offset(70, 23), size: 8.5);
    txt(c, i > 1 ? 'OUTPUT · slower, stronger' : 'OUTPUT · same speed', const Offset(232, 10), size: 8, bold: true, color: AppColors.blueText);
    txt(c, 'n₂ = ${(n1 / i).toStringAsFixed(0)} rpm · T₂ = ${f1(t1 * i * eta)} N·m', const Offset(232, 23), size: 8.5, bold: true);
  }

  void _pulley(Canvas c, Offset ctr, double r, double a, Color fill) {
    gear(c, ctr, r, (r * 0.8).round(), a, fill, h: 1.8);
    c.drawCircle(
      ctr,
      r + 6,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = AppColors.muted,
    );
  }
}

// ===========================================================================
// Ball bearing vs plain hole
// ===========================================================================

class BearingAnim extends StatefulWidget {
  const BearingAnim({super.key});
  @override
  State<BearingAnim> createState() => _BearingAnimState();
}

class _BearingAnimState extends AnimState<BearingAnim> {
  bool balls = true;
  double a = 0, heat = 0;

  @override
  void tick(double dt) {
    a += dt * (balls ? 3 : 1.2);
    heat = approach(heat, balls ? 0 : 1, .35, dt);
  }

  @override
  Widget build(BuildContext context) => AnimFrame(
    label: 'Ball bearing animation',
    painter: _paint,
    caption: balls
        ? 'The inner ring turns with the shaft. The balls roll between the rings (the cage goes round at about 40 % of shaft speed), so friction is tiny: μ ≈ 0.0015. '
              'Life L10 = (C ÷ P)³ million turns: halve the load P and the bearing lasts 8× longer.'
        : 'Without balls the shaft rubs on the hole (μ ≈ 0.1–0.2, about 100× more): friction makes it slow and hot, and it wears out quickly.',
    controls: [
      choice('Ball bearing', balls, () => setState(() => balls = true)),
      choice(
        'No bearing (rubbing)',
        !balls,
        () => setState(() => balls = false),
      ),
    ],
  );

  void _paint(Canvas c) {
    const ctr = Offset(105, 90);
    if (heat > .02)
      c.drawCircle(
        ctr,
        82,
        Paint()..color = cHot.withValues(alpha: .25 * heat),
      );
    c.drawCircle(ctr, 74, Paint()..color = cSteel);
    c.drawCircle(
      ctr,
      74,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = AppColors.ink,
    );
    if (balls) {
      c.drawCircle(ctr, 58, Paint()..color = Colors.white);
      c.drawCircle(
        ctr,
        58,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = AppColors.ink,
      );
      // Cage ring
      c.drawCircle(
        ctr,
        44,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = AppColors.amberLine,
      );
      for (var k = 0; k < 9; k++) {
        final ang = a * .4 + k * 2 * math.pi / 9;
        final b = ctr + Offset(math.cos(ang), math.sin(ang)) * 44;
        c.drawCircle(b, 12, Paint()..color = const Color(0xFFDDE1E6));
        c.drawCircle(
          b,
          12,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2
            ..color = AppColors.ink,
        );
        final spin = -a * 1.4 + k;
        c.drawCircle(
          b + Offset(math.cos(spin), math.sin(spin)) * 7,
          2,
          Paint()..color = cSteelDark,
        );
      }
      c.drawCircle(ctr, 30, Paint()..color = const Color(0xFFCDD2D8));
    }
    c.drawCircle(
      ctr,
      balls ? 30 : 58,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = AppColors.ink,
    );
    // Shaft
    final shaftR = balls ? 18.0 : 55.0;
    c.drawCircle(ctr, shaftR, Paint()..color = AppColors.amber);
    line(
      c,
      ctr,
      ctr + Offset(math.cos(a), math.sin(a)) * shaftR,
      AppColors.ink,
      width: 2.5,
    );
    if (!balls) {
      for (var k = 0; k < 6; k++) {
        final ang = a * 2 + k;
        c.drawCircle(
          ctr + Offset(math.cos(ang), math.sin(ang)) * 57,
          2,
          Paint()..color = cHot.withValues(alpha: heat),
        );
      }
    }
    // Labels
    txt(
      c,
      balls ? 'outer ring' : 'housing',
      const Offset(250, 30),
      size: 10,
      bold: true,
    );
    txt(
      c,
      balls ? 'balls + cage' : 'rubbing surface',
      const Offset(250, 60),
      size: 10,
      bold: true,
      color: balls ? AppColors.grey : cHot,
    );
    txt(
      c,
      balls ? 'inner ring + shaft' : 'shaft',
      const Offset(250, 90),
      size: 10,
      bold: true,
      color: AppColors.amberDark,
    );
    txt(
      c,
      balls ? 'friction μ ≈ 0.0015' : 'friction μ ≈ 0.1–0.3',
      const Offset(250, 130),
      size: 10,
      fixed: true,
    );
    txt(
      c,
      balls ? 'cool, smooth' : 'HOT ${(20 + heat * 70).round()} °C',
      const Offset(250, 150),
      size: 10,
      color: balls ? AppColors.green : cHot,
      bold: true,
    );
  }
}

// ===========================================================================
// Linear guide: block runs on a rail on recirculating balls
// ===========================================================================

class LinearGuideAnim extends StatefulWidget {
  const LinearGuideAnim({super.key});
  @override
  State<LinearGuideAnim> createState() => _LinearGuideAnimState();
}

class _LinearGuideAnimState extends AnimState<LinearGuideAnim> {
  @override
  Widget build(BuildContext context) => AnimFrame(
    label: 'Linear guide animation',
    painter: _paint,
    caption:
        'The balls under the block roll on the rail, then go back through a tunnel inside the block and come round again. '
        'They move at half the block\'s speed — like a caterpillar track. '
        'Rolling friction μ ≈ 0.003: pushing a 1000 N load needs only about 3 N, against 100–200 N on a plain sliding guide.',
  );

  void _paint(Canvas c) {
    final x = 40 + 140 * (.5 - .5 * math.cos(time * .9));
    // Base and rail
    box(
      c,
      const Rect.fromLTWH(0, 150, kW, 20),
      fill: AppColors.inkSoft,
      radius: 0,
    );
    box(
      c,
      const Rect.fromLTWH(10, 130, 300, 20),
      fill: cSteel,
      stroke: AppColors.ink,
      radius: 2,
    );
    for (var bx = 30.0; bx < 300; bx += 60) {
      c.drawCircle(Offset(bx, 140), 4, Paint()..color = cSteelDark);
    }
    // Load table and block
    box(
      c,
      Rect.fromLTWH(x - 14, 54, 128, 12),
      fill: AppColors.blueSoft,
      stroke: AppColors.blue,
      radius: 2,
    );
    box(c, Rect.fromLTWH(x + 25, 28, 50, 26), fill: AppColors.ink, radius: 3);
    txt(
      c,
      'load',
      Offset(x + 50, 41),
      size: 9,
      color: Colors.white,
      bold: true,
    );
    final block = Rect.fromLTWH(x, 66, 100, 64);
    box(c, block, fill: AppColors.amber, stroke: AppColors.ink, radius: 4);
    // Recirculation loop (balls move at half speed relative to ground → backwards in the block)
    final loop = RRect.fromRectAndRadius(
      Rect.fromLTWH(x + 8, 92, 84, 34),
      const Radius.circular(17),
    );
    final path = Path()..addRRect(loop);
    c.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..color = AppColors.amberSoft,
    );
    for (final m in path.computeMetrics()) {
      const gap = 9.6;
      for (var d = (-x * .5) % gap; d < m.length; d += gap) {
        final t = m.getTangentForOffset(d);
        if (t != null) {
          c.drawCircle(
            t.position,
            3.8,
            Paint()..color = const Color(0xFFE3E6EA),
          );
          c.drawCircle(
            t.position,
            3.8,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = .8
              ..color = AppColors.ink,
          );
        }
      }
    }
    txt(c, 'block', Offset(x + 50, 77), size: 8, bold: true);
    txt(
      c,
      'rail',
      const Offset(290, 118),
      size: 9,
      bold: true,
      color: AppColors.grey,
    );
  }
}

// ===========================================================================
// Ball screw: rotation → straight line
// ===========================================================================

class BallScrewAnim extends StatefulWidget {
  const BallScrewAnim({super.key});
  @override
  State<BallScrewAnim> createState() => _BallScrewAnimState();
}

class _BallScrewAnimState extends AnimState<BallScrewAnim> {
  int lead = 10;

  @override
  Widget build(BuildContext context) => AnimFrame(
    label: 'Ball screw animation',
    painter: _paint,
    caption:
        'Every turn of the screw moves the nut by one lead ($lead mm). At 1500 rpm that is ${(lead * 1.5).toStringAsFixed(1)} m/min. '
        'Thrust from 1 N·m of motor torque: F = 2π × η × T ÷ L = 2π × 0.9 × 1 ÷ ${lead / 1000} m ≈ ${(2 * math.pi * 0.9 / (lead / 1000)).round()} N. '
        'Small lead = slow, precise and strong. Big lead = fast but weak.',
    controls: [
      for (final l in const [5, 10, 20])
        choice('Lead $l mm', lead == l, () => setState(() => lead = l)),
    ],
  );

  void _paint(Canvas c) {
    final pitchPx = lead * 1.2;
    // The table (80 wide) travels only between the two end supports, never over the motor.
    final x = 177 + 72 * math.sin(time * .8);
    // Motor and supports
    box(
      c,
      const Rect.fromLTWH(4, 76, 36, 36),
      fill: AppColors.blueSoft,
      stroke: AppColors.blue,
    );
    txt(
      c,
      'M',
      const Offset(22, 94),
      size: 12,
      bold: true,
      color: AppColors.blueText,
    );
    box(
      c,
      const Rect.fromLTWH(44, 80, 14, 28),
      fill: AppColors.inkSoft,
      stroke: AppColors.ink,
      radius: 2,
    );
    box(
      c,
      const Rect.fromLTWH(296, 80, 14, 28),
      fill: AppColors.inkSoft,
      stroke: AppColors.ink,
      radius: 2,
    );
    // Screw with helix lines that travel with the nut
    box(c, const Rect.fromLTWH(58, 86, 238, 16), fill: cSteel, radius: 3);
    for (var hx = 58 + (x % pitchPx); hx < 296; hx += pitchPx) {
      line(
        c,
        Offset(hx, 86),
        Offset(math.min(hx + pitchPx * .5, 296), 102),
        cSteelDark,
        width: 1.4,
      );
    }
    // Nut and table
    box(
      c,
      Rect.fromLTWH(x - 22, 74, 44, 40),
      fill: AppColors.amber,
      stroke: AppColors.ink,
      radius: 4,
    );
    box(
      c,
      Rect.fromLTWH(x - 40, 48, 80, 26),
      fill: AppColors.blueSoft,
      stroke: AppColors.blue,
      radius: 3,
    );
    txt(
      c,
      'table',
      Offset(x, 61),
      size: 9,
      bold: true,
      color: AppColors.blueText,
    );
    txt(c, 'nut', Offset(x, 94), size: 9, bold: true);
    // Lead marker
    line(
      c,
      Offset(x, 130),
      Offset(x + pitchPx, 130),
      AppColors.green,
      width: 2,
    );
    line(c, Offset(x, 125), Offset(x, 135), AppColors.green, width: 2);
    line(
      c,
      Offset(x + pitchPx, 125),
      Offset(x + pitchPx, 135),
      AppColors.green,
      width: 2,
    );
    txt(
      c,
      '1 turn = $lead mm',
      Offset(x + pitchPx / 2, 148),
      size: 9,
      color: AppColors.green,
      bold: true,
    );
  }
}

// ===========================================================================
// Pneumatics: 5/2 valve + double-acting cylinder
// ===========================================================================

class PneumaticAnim extends StatefulWidget {
  const PneumaticAnim({super.key, this.valveFocus = false});
  final bool valveFocus;
  @override
  State<PneumaticAnim> createState() => _PneumaticAnimState();
}

class _PneumaticAnimState extends AnimState<PneumaticAnim> {
  bool coil = false;
  double pos = 0;

  @override
  void tick(double dt) => pos = approach(pos, coil ? 1 : 0, .9, dt);

  @override
  Widget build(BuildContext context) {
    final caption = widget.valveFocus
        ? (coil
              ? 'Coil ON: the spool shifts. Air goes 1 → 4 to the back of the cylinder; the front exhausts 2 → 3. The rod goes OUT.'
              : 'Coil OFF: the spring pushes the spool back. Air goes 1 → 2 to the front; the back exhausts 4 → 5. The rod comes IN.')
        : (coil
              ? 'Air pushes on the big side of the piston: the rod goes out with force F = p × A. The other side breathes out through the valve.'
              : 'Air on the rod side pulls the piston back. Pull force is a bit smaller because the rod covers part of the piston.');
    return AnimFrame(
      label: widget.valveFocus
          ? '5/2 valve animation'
          : 'Pneumatic cylinder animation',
      painter: _paint,
      caption: caption,
      controls: [
        choice('Coil Y1 OFF', !coil, () => setState(() => coil = false)),
        choice('Coil Y1 ON', coil, () => setState(() => coil = true)),
      ],
    );
  }

  void _paint(Canvas c) {
    // Cylinder on top: Ø32 bore, Ø12 rod, 6 bar. The rod always passes through the
    // front (rod-end) cap; only its length outside the barrel changes with the stroke.
    const cyl = Rect.fromLTWH(20, 12, 150, 42);
    const stroke = 104.0;
    final px = cyl.left + 10 + pos * stroke;
    box(
      c,
      Rect.fromLTWH(
        cyl.left + 6,
        cyl.top + 3,
        px - cyl.left - 6,
        cyl.height - 6,
      ),
      fill: cAir.withValues(alpha: coil ? .55 : .2),
      radius: 2,
    );
    box(
      c,
      Rect.fromLTWH(
        px + 8,
        cyl.top + 3,
        cyl.right - 6 - px - 8,
        cyl.height - 6,
      ),
      fill: cAir.withValues(alpha: coil ? .2 : .55),
      radius: 2,
    );
    // Barrel walls and the two end caps.
    box(c, cyl, stroke: AppColors.ink, radius: 3);
    box(
      c,
      Rect.fromLTWH(cyl.left, cyl.top, 6, cyl.height),
      fill: AppColors.inkSoft,
      stroke: AppColors.ink,
      radius: 1,
    );
    box(
      c,
      Rect.fromLTWH(cyl.right - 6, cyl.top, 6, cyl.height),
      fill: AppColors.inkSoft,
      stroke: AppColors.ink,
      radius: 1,
    );
    // Piston, then the rod running through the front cap and out of the cylinder.
    box(
      c,
      Rect.fromLTWH(px, cyl.top + 2, 8, cyl.height - 4),
      fill: AppColors.ink,
      radius: 1,
    );
    final tip = cyl.right + 12 + pos * stroke;
    box(
      c,
      Rect.fromLTWH(px + 8, cyl.center.dy - 4, tip - px - 8, 8),
      fill: cSteel,
      stroke: cSteelDark,
      radius: 2,
    );
    box(
      c,
      Rect.fromLTWH(tip, cyl.center.dy - 11, 10, 22),
      fill: AppColors.ink,
      radius: 2,
    );
    txt(
      c,
      'cap end',
      Offset(cyl.left + 50, cyl.bottom + 7),
      size: 7,
      color: AppColors.grey,
    );
    txt(
      c,
      'rod end',
      Offset(cyl.right - 40, cyl.bottom + 7),
      size: 7,
      color: AppColors.grey,
    );
    // Engineering numbers: F = p × A, with 6 bar = 0.6 N/mm².
    // Push uses the full bore (804 mm²); pull loses the rod area (804 − 113 = 691 mm²).
    txt(
      c,
      coil ? 'rod OUT' : 'rod IN',
      const Offset(284, 74),
      size: 11,
      bold: true,
      color: AppColors.amberDark,
    );
    txt(
      c,
      'Ø32 bore, 6 bar',
      const Offset(284, 90),
      size: 7.5,
      color: AppColors.grey,
    );
    txt(
      c,
      coil ? 'push = p × A' : 'pull = p × (A − a)',
      const Offset(284, 104),
      size: 7.5,
      color: AppColors.ink,
    );
    txt(
      c,
      coil ? '0.6 × 804 mm²' : '0.6 × 691 mm²',
      const Offset(284, 117),
      size: 7.5,
      color: AppColors.ink,
    );
    txt(
      c,
      coil ? '≈ 480 N' : '≈ 415 N',
      const Offset(284, 132),
      size: 11,
      bold: true,
      color: AppColors.blueText,
    );

    // 5/2 valve symbol below: the fixed ports sit under the frame vx..vx+sq,
    // the solenoid slides the left square under them, the spring pushes the right one back.
    const vx = 120.0, vy = 98.0, sq = 50.0;
    final left = coil ? vx : vx - sq;
    final arrowPaint = AppColors.ink;
    void blocked(Offset at) {
      line(c, at, at + const Offset(0, -7), AppColors.ink, width: 1.4);
      line(
        c,
        at + const Offset(-4, -7),
        at + const Offset(4, -7),
        AppColors.ink,
        width: 1.4,
      );
    }

    for (var k = 0; k < 2; k++) {
      final r = Rect.fromLTWH(left + k * sq, vy, sq, sq);
      final active = (k == 0) == coil;
      box(
        c,
        r,
        fill: active ? AppColors.amberSoft : Colors.white,
        stroke: AppColors.ink,
        radius: 0,
        width: 1.4,
      );
      Offset top(double x) => Offset(r.left + x, r.top + 3);
      Offset bot(double x) => Offset(r.left + x, r.bottom - 3);
      if (k == 0) {
        arrow(c, bot(25), top(15), arrowPaint, width: 1.4); // 1 → 4
        arrow(c, top(35), bot(42), arrowPaint, width: 1.4); // 2 → 3
        blocked(Offset(r.left + 8, r.bottom));
      } else {
        arrow(c, bot(25), top(35), arrowPaint, width: 1.4); // 1 → 2
        arrow(c, top(15), bot(8), arrowPaint, width: 1.4); // 4 → 5
        blocked(Offset(r.left + 42, r.bottom));
      }
    }
    // Solenoid and spring.
    box(
      c,
      Rect.fromLTWH(left - 22, vy + 13, 22, 24),
      fill: coil ? AppColors.amber : AppColors.inkSoft,
      stroke: AppColors.ink,
      radius: 0,
      width: 1.4,
    );
    line(
      c,
      Offset(left - 17, vy + 33),
      Offset(left - 5, vy + 17),
      AppColors.ink,
      width: 1.2,
    );
    txt(c, 'Y1', Offset(left - 11, vy + 46), size: 8, bold: true);
    spring(
      c,
      Offset(left + 2 * sq, vy + 25),
      Offset(left + 2 * sq + 24, vy + 25),
      coils: 4,
      amp: 6,
      color: AppColors.ink,
    );

    // Exhaust triangles under ports 5 and 3.
    for (final x in const [vx + 8, vx + 42]) {
      final t = Path()
        ..moveTo(x - 5, vy + sq + 14)
        ..lineTo(x + 5, vy + sq + 14)
        ..lineTo(x, vy + sq + 6)
        ..close();
      c.drawPath(
        t,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = AppColors.ink,
      );
      line(
        c,
        Offset(x, vy + sq),
        Offset(x, vy + sq + 6),
        AppColors.ink,
        width: 1.2,
      );
    }
    txt(c, '4', const Offset(vx + 8, vy - 8), size: 8, fixed: true, bold: true);
    txt(
      c,
      '2',
      const Offset(vx + 42, vy - 8),
      size: 8,
      fixed: true,
      bold: true,
    );
    txt(
      c,
      '5',
      const Offset(vx - 3, vy + sq + 11),
      size: 8,
      fixed: true,
      bold: true,
    );
    txt(
      c,
      '1',
      const Offset(vx + 19, vy + sq + 9),
      size: 8,
      fixed: true,
      bold: true,
    );
    txt(
      c,
      '3',
      const Offset(vx + 53, vy + sq + 11),
      size: 8,
      fixed: true,
      bold: true,
    );

    // Tubes: 4 → cap end (left), 2 → rod end (right), supply into 1 from below.
    const pA = [
      Offset(vx + 15, vy),
      Offset(vx + 15, 70),
      Offset(34, 70),
      Offset(34, 54),
    ];
    const pB = [
      Offset(vx + 35, vy),
      Offset(vx + 35, 76),
      Offset(156, 76),
      Offset(156, 54),
    ];
    const sup = [
      Offset(16, 175),
      Offset(vx + 25, 175),
      Offset(vx + 25, vy + sq),
    ];
    poly(c, pA, cAir, width: 3);
    poly(c, pB, cAir, width: 3);
    poly(c, sup, cAir, width: 3);
    txt(
      c,
      'air in 6 bar',
      const Offset(50, 166),
      size: 8,
      bold: true,
      color: AppColors.grey,
    );
    final moving = (pos - (coil ? 1 : 0)).abs() > .01;
    if (moving) {
      flow(c, sup, time, color: AppColors.blue, speed: 40);
      flow(c, coil ? pA : pB, time, color: AppColors.blue, speed: 40);
    }
  }
}

// ===========================================================================
// Hydraulics: Pascal's law — a small push lifts a big load
// ===========================================================================

class HydraulicAnim extends StatefulWidget {
  const HydraulicAnim({super.key});
  @override
  State<HydraulicAnim> createState() => _HydraulicAnimState();
}

class _HydraulicAnimState extends AnimState<HydraulicAnim> {
  bool pushing = false;
  double small = 0, big = 0;
  static const ratio = 16.0; // area ratio (4× diameter)

  @override
  void tick(double dt) {
    final before = small;
    small = approach(small, pushing ? 1 : 0, pushing ? 1.2 : 2, dt);
    if (small > before) big = math.min(1, big + (small - before) / ratio * 4);
  }

  @override
  Widget build(BuildContext context) => AnimFrame(
    label: 'Hydraulic animation',
    painter: _paint,
    caption:
        'Push the Ø10 mm piston (78.5 mm²) with 100 N: p = F ÷ A ≈ 1.27 N/mm² (12.7 bar). The oil passes the same pressure to the Ø40 mm piston, '
        'which has 16× the area (1257 mm²), so it lifts p × A = 1600 N — but moves only 1/16 as far. Work in = work out. Pump again and again, like a car jack.',
    controls: [
      HoldButton(
        label: 'Pump',
        color: cOil,
        onChanged: (v) => setState(() => pushing = v),
      ),
      actionButton(
        'Release',
        Icons.arrow_downward,
        () => setState(() => big = 0),
      ),
    ],
  );

  void _paint(Canvas c) {
    const base = 150.0;
    // Small cylinder (left), big cylinder (right), connecting pipe
    const sx = 50.0, sw = 22.0, bx = 170.0, bw = 88.0;
    final sTop = 60 + small * 50;
    final bTop = 110 - big * 50;
    box(
      c,
      Rect.fromLTWH(sx, sTop, sw, base - sTop),
      fill: cOil.withValues(alpha: .8),
      radius: 0,
    );
    box(
      c,
      Rect.fromLTWH(bx, bTop, bw, base - bTop),
      fill: cOil.withValues(alpha: .8),
      radius: 0,
    );
    box(
      c,
      const Rect.fromLTWH(sx, base, bx + bw - sx, 14),
      fill: cOil.withValues(alpha: .8),
      radius: 0,
    );
    final wall = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = AppColors.ink;
    c.drawPath(
      polyPath(const [
        Offset(sx, 40),
        Offset(sx, base + 14),
        Offset(bx + bw, base + 14),
        Offset(bx + bw, 40),
      ]),
      wall,
    );
    c.drawPath(
      polyPath(const [
        Offset(sx + sw, 40),
        Offset(sx + sw, base),
        Offset(bx, base),
        Offset(bx, 40),
      ]),
      wall,
    );
    // Pistons
    box(
      c,
      Rect.fromLTWH(sx + 1, sTop - 6, sw - 2, 6),
      fill: AppColors.ink,
      radius: 0,
    );
    line(
      c,
      Offset(sx + sw / 2, sTop - 6),
      Offset(sx + sw / 2, sTop - 26),
      AppColors.ink,
      width: 3,
    );
    if (pushing)
      arrow(
        c,
        Offset(sx + sw / 2, sTop - 50),
        Offset(sx + sw / 2, sTop - 30),
        AppColors.red,
      );
    box(
      c,
      Rect.fromLTWH(bx + 1, bTop - 8, bw - 2, 8),
      fill: AppColors.ink,
      radius: 0,
    );
    // Load: a small car
    final car = Rect.fromLTWH(bx + 10, bTop - 38, bw - 20, 22);
    box(c, car, fill: AppColors.blue, radius: 6);
    box(
      c,
      Rect.fromLTWH(car.left + 14, car.top - 12, car.width - 28, 14),
      fill: AppColors.blue,
      radius: 4,
    );
    c.drawCircle(
      Offset(car.left + 12, car.bottom),
      7,
      Paint()..color = AppColors.ink,
    );
    c.drawCircle(
      Offset(car.right - 12, car.bottom),
      7,
      Paint()..color = AppColors.ink,
    );
    txt(
      c,
      '100 N',
      Offset(sx + sw / 2, 22),
      size: 10,
      bold: true,
      color: AppColors.red,
    );
    txt(
      c,
      'area A',
      const Offset(sx + sw / 2, base + 26),
      size: 8,
      color: AppColors.grey,
    );
    txt(
      c,
      'area 16 A → 1600 N',
      const Offset(bx + bw / 2, base + 26),
      size: 8,
      color: AppColors.grey,
      bold: true,
    );
    // Inside the oil pipe, so the white text sits on the oil colour.
    txt(
      c,
      'same pressure everywhere',
      const Offset((sx + sw + bx) / 2 + 20, base + 7),
      size: 8,
      color: Colors.white,
      bold: true,
    );
  }
}

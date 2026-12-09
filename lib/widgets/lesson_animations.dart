import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'anim_kit.dart';
import 'mech_animations.dart' show arrow, cSteel, cSteelDark;

/// Animations used inside lesson subtopics (components, measuring, levers, bending).

// ===========================================================================
// Capacitor: charge and discharge through a resistor
// ===========================================================================

class CapacitorAnim extends StatefulWidget {
  const CapacitorAnim({super.key});
  @override
  State<CapacitorAnim> createState() => _CapacitorAnimState();
}

class _CapacitorAnimState extends AnimState<CapacitorAnim> {
  bool charging = true;
  double v = 0; // 0..1 of the supply
  final trace = <double>[];
  double _acc = 0;

  // τ = R × C = 1 s in the picture.
  @override
  void tick(double dt) {
    final target = charging ? 1.0 : 0.0;
    v += (target - v) * (1 - math.exp(-dt / 1.0));
    _acc += dt;
    if (_acc > .05) {
      _acc = 0;
      trace.add(v);
      if (trace.length > 120) trace.removeAt(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final volts = (v * 24).toStringAsFixed(1);
    return AnimFrame(
      label: 'Capacitor animation',
      painter: _paint,
      caption: charging
          ? 'Charging: $volts V. Current flows in fast at first, then slows as the capacitor fills. After one time constant τ = R × C it is at 63 %, after 5τ it is full.'
          : 'Discharging: $volts V. The stored charge flows back out through the resistor. This is why a VFD or power supply can still bite after it is switched off.',
      controls: [
        choice('Charge', charging, () => setState(() => charging = true)),
        choice('Discharge', !charging, () => setState(() => charging = false)),
      ],
    );
  }

  void _paint(Canvas c) {
    // Circuit: battery → switch → R → C
    box(c, const Rect.fromLTWH(14, 64, 34, 46), fill: AppColors.amberSoft, stroke: AppColors.ink);
    txt(c, '24 V', const Offset(31, 87), size: 8, bold: true);
    final loop = charging
        ? const [Offset(31, 64), Offset(31, 30), Offset(150, 30), Offset(150, 64)]
        : const [Offset(120, 30), Offset(150, 30), Offset(150, 64)];
    poly(c, const [Offset(31, 64), Offset(31, 30), Offset(80, 30)], cBrown, width: 2.5);
    // switch
    line(c, const Offset(80, 30), charging ? const Offset(104, 30) : const Offset(100, 16), AppColors.ink, width: 2.5);
    poly(c, const [Offset(104, 30), Offset(150, 30), Offset(150, 52)], cBrown, width: 2.5);
    box(c, const Rect.fromLTWH(140, 52, 20, 30), fill: const Color(0xFFD9A86C), stroke: AppColors.ink, radius: 2, width: 1);
    txt(c, 'R', const Offset(170, 67), size: 9, bold: true);
    // capacitor plates
    poly(c, const [Offset(150, 82), Offset(150, 100)], cBrown, width: 2.5);
    line(c, const Offset(134, 100), const Offset(166, 100), AppColors.ink, width: 3);
    line(c, const Offset(134, 108), const Offset(166, 108), AppColors.ink, width: 3);
    txt(c, 'C', const Offset(176, 104), size: 9, bold: true);
    // charge on the plates
    final n = (v * 6).round();
    for (var i = 0; i < n; i++) {
      txt(c, '+', Offset(138 + i * 5.0, 94), size: 7, bold: true, color: AppColors.red);
      txt(c, '−', Offset(138 + i * 5.0, 115), size: 7, bold: true, color: AppColors.blue);
    }
    poly(c, const [Offset(150, 108), Offset(150, 140), Offset(31, 140), Offset(31, 110)], cBlueWire, width: 2.5);
    if (!charging) {
      poly(c, const [Offset(150, 140), Offset(100, 140), Offset(100, 16)], cBlueWire, width: 1.5);
    }
    final rate = (charging ? 1 - v : v);
    if (rate > .02) flow(c, charging ? loop : const [Offset(150, 100), Offset(150, 52)], time, speed: 20 + 60 * rate, color: AppColors.amber);
    // Graph
    const g = Rect.fromLTWH(200, 20, 112, 120);
    line(c, Offset(g.left, g.bottom), Offset(g.right, g.bottom), AppColors.ink, width: 1.2);
    line(c, Offset(g.left, g.bottom), Offset(g.left, g.top), AppColors.ink, width: 1.2);
    for (var x = g.left; x < g.right; x += 6) {
      line(c, Offset(x, g.bottom - .63 * g.height), Offset(x + 3, g.bottom - .63 * g.height), AppColors.muted, width: 1);
    }
    txt(c, '63 %', Offset(g.right - 10, g.bottom - .63 * g.height - 7), size: 7.5, color: AppColors.grey);
    txt(c, 'V', Offset(g.left + 8, g.top + 4), size: 8, color: AppColors.grey, bold: true);
    txt(c, 'time →', Offset(g.right - 18, g.bottom + 9), size: 8, color: AppColors.grey);
    if (trace.length > 1) {
      poly(c, [for (final (i, t) in trace.indexed) Offset(g.left + i * g.width / 120, g.bottom - t * g.height)], AppColors.blue, width: 2);
    }
    txt(c, '${(v * 24).toStringAsFixed(1)} V', const Offset(256, 162), size: 11, bold: true, fixed: true);
  }
}

// ===========================================================================
// Diode and rectifier
// ===========================================================================

class DiodeAnim extends StatefulWidget {
  const DiodeAnim({super.key});
  @override
  State<DiodeAnim> createState() => _DiodeAnimState();
}

class _DiodeAnimState extends AnimState<DiodeAnim> {
  int mode = 0; // 0 one diode, 1 bridge, 2 bridge + capacitor

  @override
  Widget build(BuildContext context) => AnimFrame(
        label: 'Diode rectifier animation',
        painter: _paint,
        caption: switch (mode) {
          0 => 'One diode lets only the positive half through (half-wave). The negative half is blocked — like a one-way valve.',
          1 => 'Four diodes in a bridge flip the negative half up, so every half-wave pushes the same way (full-wave). Still very bumpy.',
          _ => 'Add a big capacitor: it fills on each peak and feeds the load in between, giving nearly smooth DC with a small ripple.',
        },
        controls: [
          choice('One diode', mode == 0, () => setState(() => mode = 0)),
          choice('Bridge', mode == 1, () => setState(() => mode = 1)),
          choice('+ Capacitor', mode == 2, () => setState(() => mode = 2)),
        ],
      );

  void _paint(Canvas c) {
    // Input graph
    const gi = Rect.fromLTWH(10, 30, 120, 110);
    const go = Rect.fromLTWH(190, 30, 120, 110);
    for (final g in const [gi, go]) {
      box(c, g, fill: Colors.white, stroke: AppColors.line, radius: 4);
      line(c, Offset(g.left + 4, g.center.dy), Offset(g.right - 4, g.center.dy), AppColors.muted, width: 1);
    }
    txt(c, 'AC in', Offset(gi.center.dx, gi.top - 10), size: 9, bold: true);
    txt(c, 'DC out', Offset(go.center.dx, go.top - 10), size: 9, bold: true);
    final shift = time * 2;
    List<Offset> curve(Rect g, double Function(double) f) => [
          for (var i = 0; i <= 80; i++) Offset(g.left + 4 + i / 80 * (g.width - 8), g.center.dy - f(i / 80 * 3 * 2 * math.pi + shift) * (g.height / 2 - 8)),
        ];
    poly(c, curve(gi, math.sin), AppColors.blue, width: 2);
    double out(double a) {
      final s = math.sin(a);
      if (mode == 0) return math.max(0, s);
      if (mode == 1) return s.abs();
      // capacitor smoothing: decays slowly from each peak
      final ph = (a % math.pi);
      final peak = math.sin(ph);
      final decay = 1 - .12 * (ph < math.pi / 2 ? ph + math.pi / 2 : ph - math.pi / 2) / math.pi;
      return math.max(peak, decay);
    }

    poly(c, curve(go, out), AppColors.green, width: 2);
    // Diode symbol / bridge in the middle
    const m = Offset(160, 85);
    void diode(Offset at, double angle) {
      c.save();
      c.translate(at.dx, at.dy);
      c.rotate(angle);
      final tri = Path()
        ..moveTo(-7, -7)
        ..lineTo(-7, 7)
        ..lineTo(6, 0)
        ..close();
      c.drawPath(tri, Paint()..color = AppColors.ink);
      line(c, const Offset(7, -7), const Offset(7, 7), AppColors.ink, width: 2.5);
      c.restore();
    }

    if (mode == 0) {
      line(c, Offset(gi.right, m.dy), Offset(go.left, m.dy), cBrown, width: 2);
      diode(m, 0);
    } else {
      final pts = [m + const Offset(0, -24), m + const Offset(24, 0), m + const Offset(0, 24), m + const Offset(-24, 0)];
      poly(c, [...pts, pts.first], AppColors.ink, width: 1.4);
      diode(Offset.lerp(pts[3], pts[0], .5)!, -math.pi / 4);
      diode(Offset.lerp(pts[0], pts[1], .5)!, math.pi / 4);
      diode(Offset.lerp(pts[3], pts[2], .5)!, math.pi / 4);
      diode(Offset.lerp(pts[2], pts[1], .5)!, -math.pi / 4);
      line(c, Offset(gi.right, m.dy), pts[3], cBrown, width: 2);
      line(c, pts[1], Offset(go.left, m.dy), cBrown, width: 2);
      if (mode == 2) {
        line(c, const Offset(172, 150), const Offset(188, 150), AppColors.ink, width: 3);
        line(c, const Offset(172, 156), const Offset(188, 156), AppColors.ink, width: 3);
        txt(c, 'C', const Offset(196, 153), size: 9, bold: true);
      }
    }
  }
}

// ===========================================================================
// Transistor as a switch (PLC transistor output driving a relay)
// ===========================================================================

class TransistorAnim extends StatefulWidget {
  const TransistorAnim({super.key});
  @override
  State<TransistorAnim> createState() => _TransistorAnimState();
}

class _TransistorAnimState extends AnimState<TransistorAnim> {
  bool base = false;
  double pull = 0;

  @override
  void tick(double dt) => pull = approach(pull, base ? 1 : 0, 6, dt);

  @override
  Widget build(BuildContext context) => AnimFrame(
        label: 'Transistor switch animation',
        painter: _paint,
        caption: base
            ? 'A tiny base current (about 1 mA) turns the NPN transistor ON. Now 50 mA flows through the relay coil, collector to emitter — a small signal switching a bigger one.'
            : 'No base current: the transistor is OFF like an open switch. The diode across the coil catches the voltage spike when the coil switches off.',
        controls: [
          choice('Base OFF', !base, () => setState(() => base = false)),
          choice('Base ON', base, () => setState(() => base = true)),
        ],
      );

  void _paint(Canvas c) {
    // +24 V rail and 0 V rail
    line(c, const Offset(20, 18), const Offset(300, 18), cBrown, width: 3);
    txt(c, '+24 V', const Offset(30, 8), size: 8, bold: true, color: cBrown);
    line(c, const Offset(20, 166), const Offset(300, 166), cBlueWire, width: 3);
    txt(c, '0 V', const Offset(24, 156), size: 8, bold: true, color: cBlueWire);
    // Relay coil from +24 to collector
    const cx = 200.0;
    line(c, const Offset(cx, 18), const Offset(cx, 36), cBrown, width: 2.5);
    box(c, const Rect.fromLTWH(cx - 18, 36, 36, 30), fill: pull > .5 ? AppColors.amber : AppColors.amberSoft, stroke: AppColors.ink, radius: 2);
    txt(c, 'relay', const Offset(cx, 51), size: 8, bold: true);
    // Freewheel diode beside the coil
    line(c, const Offset(cx + 18, 26), const Offset(cx + 40, 26), AppColors.ink, width: 1.4);
    line(c, const Offset(cx + 40, 26), const Offset(cx + 40, 76), AppColors.ink, width: 1.4);
    line(c, const Offset(cx + 18, 76), const Offset(cx + 40, 76), AppColors.ink, width: 1.4);
    final tri = Path()
      ..moveTo(cx + 33, 58)
      ..lineTo(cx + 47, 58)
      ..lineTo(cx + 40, 46)
      ..close();
    c.drawPath(tri, Paint()..color = AppColors.ink);
    line(c, const Offset(cx + 33, 45), const Offset(cx + 47, 45), AppColors.ink, width: 2);
    txt(c, 'diode', const Offset(cx + 62, 52), size: 7.5, color: AppColors.grey);
    line(c, const Offset(cx, 66), const Offset(cx, 92), cBrown, width: 2.5);
    // Transistor body
    const t = Offset(cx - 10, 110);
    c.drawCircle(t, 22, Paint()..color = Colors.white);
    c.drawCircle(t, 22, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = AppColors.ink);
    line(c, t + const Offset(-6, -12), t + const Offset(-6, 12), AppColors.ink, width: 3);
    line(c, t + const Offset(-6, -5), const Offset(cx, 92), AppColors.ink, width: 1.8);
    arrow(c, t + const Offset(-6, 5), const Offset(cx, 128), AppColors.ink, width: 1.8);
    line(c, const Offset(cx, 128), const Offset(cx, 166), cBlueWire, width: 2.5);
    txt(c, 'C', const Offset(cx + 10, 92), size: 8, bold: true);
    txt(c, 'E', const Offset(cx + 10, 130), size: 8, bold: true);
    txt(c, 'B', t + const Offset(-36, -10), size: 8, bold: true);
    // Base drive from a PLC signal through a resistor
    box(c, const Rect.fromLTWH(20, 92, 52, 36), fill: base ? AppColors.green : AppColors.inkSoft, stroke: AppColors.ink, radius: 4);
    txt(c, base ? 'signal ON' : 'signal OFF', const Offset(46, 110), size: 8, bold: true, color: base ? Colors.white : AppColors.ink);
    line(c, const Offset(72, 110), const Offset(100, 110), AppColors.grey, width: 2);
    box(c, const Rect.fromLTWH(100, 104, 30, 12), fill: const Color(0xFFD9A86C), stroke: AppColors.ink, radius: 1, width: 1);
    txt(c, '22 kΩ', const Offset(115, 96), size: 7.5, color: AppColors.grey);
    line(c, const Offset(130, 110), t + const Offset(-6, 0), AppColors.grey, width: 2);
    if (base) {
      flow(c, const [Offset(72, 110), Offset(184, 110)], time, color: AppColors.green, speed: 20, r: 1.5);
      flow(c, const [Offset(cx, 18), Offset(cx, 166)], time, color: AppColors.amber, speed: 50);
    }
    // Contact the relay switches
    final arm = Offset.lerp(const Offset(286, 70), const Offset(286, 90), pull)!;
    line(c, const Offset(270, 100), arm, AppColors.ink, width: 2.5);
    c.drawCircle(const Offset(270, 100), 2.5, Paint()..color = AppColors.ink);
    c.drawCircle(const Offset(292, 92), 2.5, Paint()..color = AppColors.ink);
    txt(c, pull > .9 ? 'contact closed' : 'contact open', const Offset(280, 116), size: 7.5, bold: true, color: pull > .9 ? AppColors.green : AppColors.grey);
  }
}

// ===========================================================================
// Multimeter: volts, continuity, clamp current
// ===========================================================================

class MultimeterAnim extends StatefulWidget {
  const MultimeterAnim({super.key, this.mode = 0});

  /// 0 volts, 1 continuity, 2 clamp amps.
  final int mode;
  @override
  State<MultimeterAnim> createState() => _MultimeterAnimState();
}

class _MultimeterAnimState extends AnimState<MultimeterAnim> {
  late int mode = widget.mode;
  bool closed = true;

  @override
  Widget build(BuildContext context) => AnimFrame(
        label: 'Multimeter animation',
        painter: _paint,
        caption: switch (mode) {
          0 => 'Volts: probes ACROSS the part (in parallel), circuit live. Reads 24.1 V DC across the supply terminals. Red probe to +, black to COM.',
          1 => closed
              ? 'Continuity: circuit DEAD. The meter sends a tiny current: about 0 Ω and a beep — the contact is closed.'
              : 'Continuity: the contact is open — "OL" (over limit, infinite Ω) and no beep.',
          _ => 'Clamp meter: close the jaws round ONE wire. It senses the magnetic field — no need to open the circuit. Clamping L and N together reads 0 A.',
        },
        controls: [
          choice('Volts', mode == 0, () => setState(() => mode = 0)),
          choice('Continuity', mode == 1, () => setState(() => mode = 1)),
          choice('Clamp amps', mode == 2, () => setState(() => mode = 2)),
          if (mode == 1) actionButton(closed ? 'Open the contact' : 'Close the contact', Icons.swap_horiz, () => setState(() => closed = !closed)),
        ],
      );

  void _paint(Canvas c) {
    // Meter body
    box(c, const Rect.fromLTWH(14, 20, 92, 140), fill: const Color(0xFFF2A900), stroke: AppColors.ink, radius: 12);
    box(c, const Rect.fromLTWH(24, 32, 72, 34), fill: const Color(0xFFCFD8C8), stroke: AppColors.ink, radius: 4, width: 1);
    final reading = switch (mode) {
      0 => '24.1 V',
      1 => closed ? '0.2 Ω' : 'OL',
      _ => '${(4.2 + .05 * math.sin(time * 3)).toStringAsFixed(2)} A',
    };
    txt(c, reading, const Offset(60, 49), size: 13, bold: true, fixed: true);
    c.drawCircle(const Offset(60, 104), 22, Paint()..color = AppColors.ink);
    final knob = [-.9, 0.0, .9][mode];
    line(c, const Offset(60, 104), const Offset(60, 104) + Offset(math.sin(knob), -math.cos(knob)) * 18, Colors.white, width: 3);
    txt(c, const ['V', 'Ω ))', 'A'][mode], const Offset(60, 140), size: 10, bold: true);
    if (mode == 2) {
      // clamp jaws around one wire
      line(c, const Offset(130, 90), const Offset(310, 90), cBrown, width: 4);
      txt(c, 'L (motor 4.2 A)', const Offset(250, 76), size: 8, bold: true, color: cBrown);
      line(c, const Offset(130, 140), const Offset(310, 140), cBlueWire, width: 4);
      txt(c, 'N', const Offset(300, 128), size: 8, bold: true, color: cBlueWire);
      c.drawArc(Rect.fromCircle(center: const Offset(190, 90), radius: 18), 0, 2 * math.pi, false, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..color = AppColors.ink);
      line(c, const Offset(106, 70), const Offset(172, 84), AppColors.ink, width: 2);
      for (var k = 0; k < 3; k++) {
        final r = 24.0 + ((time * 20 + k * 8) % 24);
        c.drawCircle(const Offset(190, 90), r, Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = AppColors.blue.withValues(alpha: 1 - (r - 24) / 24));
      }
      flow(c, const [Offset(130, 90), Offset(310, 90)], time, color: AppColors.amber, speed: 40);
      return;
    }
    // Circuit part under test
    if (mode == 0) {
      box(c, const Rect.fromLTWH(170, 40, 120, 50), fill: AppColors.inkSoft, stroke: AppColors.ink);
      txt(c, '24 V DC supply', const Offset(230, 56), size: 8.5, bold: true);
      c.drawCircle(const Offset(200, 80), 5, Paint()..color = AppColors.red);
      c.drawCircle(const Offset(260, 80), 5, Paint()..color = AppColors.blue);
      txt(c, '+', const Offset(200, 96), size: 9, bold: true);
      txt(c, '−', const Offset(260, 96), size: 9, bold: true);
      poly(c, const [Offset(106, 120), Offset(150, 120), Offset(200, 84)], AppColors.red, width: 2);
      poly(c, const [Offset(106, 132), Offset(260, 132), Offset(260, 84)], AppColors.ink, width: 2);
    } else {
      txt(c, 'circuit OFF — isolated', const Offset(230, 30), size: 8.5, bold: true, color: AppColors.red);
      c.drawCircle(const Offset(190, 90), 4, Paint()..color = AppColors.ink);
      c.drawCircle(const Offset(270, 90), 4, Paint()..color = AppColors.ink);
      line(c, const Offset(190, 90), closed ? const Offset(270, 90) : const Offset(262, 62), AppColors.ink, width: 3);
      txt(c, 'contact', const Offset(230, 110), size: 8, color: AppColors.grey);
      poly(c, const [Offset(106, 120), Offset(160, 120), Offset(190, 94)], AppColors.red, width: 2);
      poly(c, const [Offset(106, 132), Offset(290, 132), Offset(270, 94)], AppColors.ink, width: 2);
      if (closed) {
        for (var k = 0; k < 3; k++) {
          final r = 6.0 + ((time * 16 + k * 6) % 18);
          c.drawArc(Rect.fromCircle(center: const Offset(118, 40), radius: r), -.6, 1.2, false, Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..color = AppColors.green.withValues(alpha: 1 - (r - 6) / 18));
        }
        txt(c, 'beep', const Offset(150, 40), size: 8, bold: true, color: AppColors.green);
      }
    }
  }
}

// ===========================================================================
// Lever: moments balance about a pivot
// ===========================================================================

class LeverAnim extends StatefulWidget {
  const LeverAnim({super.key});
  @override
  State<LeverAnim> createState() => _LeverAnimState();
}

class _LeverAnimState extends AnimState<LeverAnim> {
  double d = 0.6; // m, position of the 20 kg load on the right
  double tilt = 0;

  // Left: 30 kg at 0.4 m → 30 × 9.81 × 0.4 = 117.7 N·m anticlockwise.
  double get left => 30 * 9.81 * .4;
  double get right => 20 * 9.81 * d;

  @override
  void tick(double dt) {
    final diff = (right - left) / 60;
    tilt = approach(tilt, diff.clamp(-1.0, 1.0) * .22, .5, dt);
  }

  @override
  Widget build(BuildContext context) {
    final l = left.toStringAsFixed(0), r = right.toStringAsFixed(0);
    final balanced = (right - left).abs() < 4;
    return AnimFrame(
      label: 'Lever and moments animation',
      painter: _paint,
      caption: 'Left: 30 kg × 9.81 × 0.4 m = $l N·m anticlockwise. Right: 20 kg × 9.81 × ${d.toStringAsFixed(2)} m = $r N·m clockwise. '
          '${balanced ? 'Balanced! Clockwise = anticlockwise moments.' : (right > left ? 'Right side wins — the beam tips clockwise.' : 'Left side wins — the beam tips anticlockwise.')}',
      controls: [sliderRow('Right load at', d, .2, 1.0, (v) => setState(() => d = (v * 20).round() / 20), '${d.toStringAsFixed(2)} m')],
    );
  }

  void _paint(Canvas c) {
    const pivot = Offset(140, 120);
    const scale = 140.0; // px per metre
    final tri = Path()
      ..moveTo(pivot.dx, pivot.dy)
      ..lineTo(pivot.dx - 16, pivot.dy + 30)
      ..lineTo(pivot.dx + 16, pivot.dy + 30)
      ..close();
    c.drawPath(tri, Paint()..color = AppColors.ink);
    box(c, const Rect.fromLTWH(0, 150, kW, 30), fill: AppColors.inkSoft, radius: 0);
    c.save();
    c.translate(pivot.dx, pivot.dy);
    c.rotate(tilt);
    box(c, const Rect.fromLTWH(-80, -6, 240, 8), fill: cSteel, stroke: cSteelDark, radius: 2);
    for (var m = -.5; m <= 1.05; m += .1) {
      line(c, Offset(m * scale, -2), Offset(m * scale, 2), cSteelDark, width: 1);
    }
    // left load 30 kg at 0.4 m
    box(c, Rect.fromCenter(center: const Offset(-.4 * scale, -22), width: 34, height: 30), fill: AppColors.blue, radius: 4);
    txt(c, '30 kg', const Offset(-.4 * scale, -22), size: 8.5, bold: true, color: Colors.white);
    // right load 20 kg at d
    box(c, Rect.fromCenter(center: Offset(d * scale, -18), width: 28, height: 22), fill: AppColors.amber, radius: 4);
    txt(c, '20 kg', Offset(d * scale, -18), size: 8, bold: true);
    c.restore();
    txt(c, '0.4 m', Offset(pivot.dx - .2 * scale, 140), size: 8, color: AppColors.grey);
    txt(c, '${d.toStringAsFixed(2)} m', Offset(pivot.dx + d * scale / 2, 140), size: 8, color: AppColors.grey);
    txt(c, 'pivot', Offset(pivot.dx, 160), size: 8, bold: true, color: AppColors.grey);
  }
}

// ===========================================================================
// Sheet-metal bending on a press brake
// ===========================================================================

class BendingAnim extends StatefulWidget {
  const BendingAnim({super.key});
  @override
  State<BendingAnim> createState() => _BendingAnimState();
}

class _BendingAnimState extends AnimState<BendingAnim> {
  double p = 0;

  @override
  void tick(double dt) => p = (p + dt * .25) % 1.2;

  @override
  Widget build(BuildContext context) => AnimFrame(
        label: 'Press brake bending animation',
        painter: _paint,
        caption: 'The punch pushes the sheet into a V-die (V opening ≈ 6–8 × thickness). The outside stretches, the inside squeezes, '
            'and a line inside the sheet — the neutral axis, at K × t from the inside (K ≈ 0.33–0.45) — keeps its length. '
            'That is the line used to work out the flat pattern.',
      );

  void _paint(Canvas c) {
    final k = math.min(1.0, p); // 0 flat → 1 bent to 90°
    final half = k * math.pi / 4; // each leg rotates up to 45° → 90° bend
    const ctr = Offset(160, 110);
    // Die
    final die = Path()
      ..moveTo(90, 160)
      ..lineTo(90, 112)
      ..lineTo(140, 112)
      ..lineTo(160, 132)
      ..lineTo(180, 112)
      ..lineTo(230, 112)
      ..lineTo(230, 160)
      ..close();
    c.drawPath(die, Paint()..color = cSteelDark);
    txt(c, 'V-die', const Offset(160, 150), size: 9, bold: true, color: Colors.white);
    // Sheet: two legs rotating about the bend line
    final drop = k * 16;
    final b = ctr + Offset(0, drop);
    final lp = b + Offset(-math.cos(half), -math.sin(half)) * 90;
    final rp = b + Offset(math.cos(half), -math.sin(half)) * 90;
    line(c, b, lp, AppColors.amber, width: 6);
    line(c, b, rp, AppColors.amber, width: 6);
    c.drawCircle(b, 3, Paint()..color = AppColors.amber);
    // neutral axis (dashed) on one leg
    for (var s = 0.0; s < 86; s += 8) {
      final u = Offset(math.cos(half), -math.sin(half));
      line(c, b + u * s + const Offset(0, -.5), b + u * math.min(s + 4, 86) + const Offset(0, -.5), AppColors.red, width: 1);
    }
    // Punch
    final punchY = b.dy - 4;
    final punch = Path()
      ..moveTo(150, 10)
      ..lineTo(170, 10)
      ..lineTo(170, punchY - 18)
      ..lineTo(160, punchY)
      ..lineTo(150, punchY - 18)
      ..close();
    c.drawPath(punch, Paint()..color = AppColors.ink);
    arrow(c, const Offset(190, 20), const Offset(190, 50), AppColors.green, width: 2);
    txt(c, 'punch', const Offset(214, 28), size: 9, bold: true);
    txt(c, 'neutral axis', const Offset(270, 70), size: 8, bold: true, color: AppColors.red);
    txt(c, '${(k * 90).round()}°', const Offset(60, 40), size: 12, bold: true, fixed: true);
  }
}

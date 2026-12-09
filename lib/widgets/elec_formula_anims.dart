import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'anim_kit.dart';
import 'formula_anims.dart' show FSpec, FIn, fm;

// =================================================================================================
// "See animation" for the core electrical formulas (Electrical basics and Automation electrical).
// Same idea as the mechanical ones in formula_anims.dart: a moving picture, editable inputs, the
// result and the worked line. Joined into the registry there through [elecRegistry].
// =================================================================================================

double _cl(double x, double a, double b) => x.clamp(a, b).toDouble();

/// A resistor drawn as a zig-zag between two points (horizontal).
void _resistor(Canvas c, Offset a, Offset b, {Color color = AppColors.ink, double glow = 0}) {
  if (glow > 0) {
    c.drawRRect(
      RRect.fromRectAndRadius(Rect.fromPoints(a + const Offset(0, -12), b + const Offset(0, 12)), const Radius.circular(8)),
      Paint()..color = cHot.withValues(alpha: _cl(glow, 0, 1) * .45),
    );
  }
  spring(c, a, b, coils: 5, amp: 7, color: color);
}

/// A battery / DC source between y0 (top, +) and y1 at x.
void _cell(Canvas c, double x, double y0, double y1, String label) {
  final m = (y0 + y1) / 2;
  line(c, Offset(x, y0), Offset(x, m - 6), AppColors.ink, width: 2);
  line(c, Offset(x - 12, m - 6), Offset(x + 12, m - 6), AppColors.ink, width: 2.5);
  line(c, Offset(x - 7, m + 2), Offset(x + 7, m + 2), AppColors.ink, width: 4);
  line(c, Offset(x, m + 2), Offset(x, y1), AppColors.ink, width: 2);
  txt(c, '+', Offset(x + 16, m - 12), size: 10, bold: true, color: AppColors.red);
  txt(c, label, Offset(x - 26, m), size: 10, bold: true, color: AppColors.blue);
}

/// A closed loop: source on the left, [load] drawn on the right side; dots move with [speed].
void _loop(Canvas c, double t, double speed, String vLabel, void Function() load) {
  const tl = Offset(60, 40), tr = Offset(260, 40), br = Offset(260, 140), bl = Offset(60, 140);
  line(c, tl, tr, AppColors.ink, width: 2);
  line(c, br, bl, AppColors.ink, width: 2);
  _cell(c, 60, 40, 140, vLabel);
  load();
  if (speed > 0) {
    flow(c, const [Offset(60, 40), Offset(260, 40), Offset(260, 140), Offset(60, 140)], t, speed: speed, gap: 14, r: 2.6);
  }
}

FSpec _ohm(String formula, String out) {
  // Inputs are always two of V, I, R; the third is the result.
  final ins = switch (out) {
    'V' => const [FIn('I', 'current', 'A', 0.05, 0.001, 10), FIn('R', 'resistance', 'Ω', 480, 1, 10000)],
    'I' => const [FIn('V', 'voltage', 'V', 24, 1, 415), FIn('R', 'resistance', 'Ω', 480, 1, 10000)],
    _ => const [FIn('V', 'voltage', 'V', 24, 1, 415), FIn('I', 'current', 'A', 0.05, 0.001, 10)],
  };
  final unit = switch (out) { 'V' => 'V', 'I' => 'A', _ => 'Ω' };
  return FSpec(
    formula: formula,
    inputs: ins,
    out: out,
    outUnit: unit,
    calc: (v) => switch (out) { 'V' => v[0] * v[1], 'I' => v[0] / v[1], _ => v[0] / v[1] },
    work: (v, r) => switch (out) {
      'V' => 'V = I × R = ${fm(v[0])} × ${fm(v[1])} = ${fm(r)} V',
      'I' => 'I = V ÷ R = ${fm(v[0])} ÷ ${fm(v[1])} = ${fm(r)} A',
      _ => 'R = V ÷ I = ${fm(v[0])} ÷ ${fm(v[1])} = ${fm(r)} Ω',
    },
    paint: (c, v, r, t) {
      final vv = switch (out) { 'V' => r, _ => v[0] };
      final ii = switch (out) { 'V' => v[0], 'I' => r, _ => v[1] };
      final rr = switch (out) { 'V' => v[1], 'I' => v[1], _ => r };
      // Dot speed grows with current (log scale so 1 mA and 10 A both show).
      final sp = 12 + 70 * _cl(math.log(1 + ii * 1000) / math.log(1 + 10000), 0, 1);
      _loop(c, t, sp, '${fm(vv)} V', () {
        line(c, const Offset(260, 40), const Offset(260, 62), AppColors.ink, width: 2);
        line(c, const Offset(260, 118), const Offset(260, 140), AppColors.ink, width: 2);
        spring(c, const Offset(260, 62), const Offset(260, 118), coils: 5, amp: 8, color: AppColors.ink);
        txt(c, '${fm(rr)} Ω', const Offset(296, 90), size: 10, bold: true, color: AppColors.violet);
      });
      txt(c, 'I = ${fm(ii)} A', const Offset(160, 26), size: 12, bold: true, color: AppColors.amberDark);
      txt(c, 'more push or less resistance → faster flow', const Offset(160, 166), size: 8, color: AppColors.grey);
    },
    note: 'The moving dots are the current: raise the voltage or lower the resistance and they speed up.',
  );
}

FSpec _powerVI() => FSpec(
  formula: 'P = V × I',
  inputs: const [FIn('V', 'voltage', 'V', 230, 1, 415), FIn('I', 'current', 'A', 4.35, 0.01, 20)],
  out: 'P',
  outUnit: 'W',
  calc: (v) => v[0] * v[1],
  work: (v, r) => 'P = V × I = ${fm(v[0])} × ${fm(v[1])} = ${fm(r)} W',
  paint: (c, v, r, t) {
    final frac = _cl(r / 5000, 0, 1);
    _loop(c, t, 15 + 60 * _cl(v[1] / 20, 0, 1), '${fm(v[0])} V', () {
      line(c, const Offset(260, 40), const Offset(260, 140), AppColors.ink, width: 2);
    });
    lamp(c, const Offset(200, 90), 14, AppColors.amber, r > 1);
    c.drawCircle(const Offset(200, 90), 14 + 30 * frac, Paint()..color = AppColors.amber.withValues(alpha: .15 + .2 * frac));
    txt(c, 'P = ${fm(r)} W', const Offset(160, 166), size: 12, bold: true, color: AppColors.orange);
  },
  note: 'Watts = volts × amps. More of either gives more light and more heat.',
);

FSpec _powerI2R() => FSpec(
  formula: 'P = I² × R',
  inputs: const [FIn('I', 'current', 'A', 10, 0.1, 50), FIn('R', 'resistance', 'Ω', 0.1, 0.001, 5)],
  out: 'P',
  outUnit: 'W',
  calc: (v) => v[0] * v[0] * v[1],
  work: (v, r) => 'P = I² × R = ${fm(v[0])}² × ${fm(v[1])} = ${fm(r)} W',
  paint: (c, v, r, t) {
    final glow = _cl(math.log(1 + r) / math.log(1 + 2000), 0, 1);
    line(c, const Offset(20, 90), const Offset(100, 90), cBrown, width: 4);
    line(c, const Offset(220, 90), const Offset(300, 90), cBrown, width: 4);
    _resistor(c, const Offset(100, 90), const Offset(220, 90), glow: glow);
    flow(c, const [Offset(20, 90), Offset(300, 90)], t, speed: 10 + 70 * _cl(v[0] / 50, 0, 1), gap: 14, r: 2.6);
    // Heat waves rising.
    for (var k = 0; k < 4; k++) {
      final x = 120.0 + k * 26;
      final y = 70 - ((t * 20 + k * 9) % 40);
      txt(c, '~', Offset(x, y), size: 14, color: cHot.withValues(alpha: glow * (1 - (70 - y) / 40)));
    }
    txt(c, 'heat = ${fm(r)} W', const Offset(160, 130), size: 12, bold: true, color: cHot);
    txt(c, 'double the current → four times the heat', const Offset(160, 160), size: 8.5, color: AppColors.grey);
  },
  note: 'Current is squared: a loose terminal or thin cable heats up fast when the current rises.',
);

FSpec _wireR() => FSpec(
  formula: 'R = ρ × L ÷ A',
  inputs: const [
    FIn('ρ', 'resistivity (copper 0.0175)', 'Ω·mm²/m', 0.0175, 0.01, 0.1),
    FIn('L', 'length of wire', 'm', 100, 1, 500),
    FIn('A', 'cross-section', 'mm²', 2.5, 0.5, 50),
  ],
  out: 'R',
  outUnit: 'Ω',
  calc: (v) => v[0] * v[1] / v[2],
  work: (v, r) => 'R = ρ × L ÷ A = ${fm(v[0])} × ${fm(v[1])} ÷ ${fm(v[2])} = ${fm(r)} Ω',
  paint: (c, v, r, t) {
    final len = 60 + 220 * _cl(v[1] / 500, 0, 1);
    final th = 2 + 16 * _cl(math.sqrt(v[2] / 50), 0, 1);
    final x0 = 160 - len / 2;
    line(c, Offset(x0, 80), Offset(x0 + len, 80), cBrown, width: th);
    flow(c, [Offset(x0, 80), Offset(x0 + len, 80)], t, speed: 40 * _cl(1 / (r + .05), .1, 1), gap: 14, r: 2);
    txt(c, 'L = ${fm(v[1])} m', Offset(160, 80 - th / 2 - 12), size: 9, color: AppColors.grey);
    txt(c, 'A = ${fm(v[2])} mm²', Offset(160, 80 + th / 2 + 12), size: 9, color: AppColors.grey);
    txt(c, 'R = ${fm(r)} Ω', const Offset(160, 140), size: 13, bold: true, color: AppColors.violet);
    txt(c, 'longer → more R · thicker → less R', const Offset(160, 166), size: 8.5, color: AppColors.grey);
  },
  note: 'Each metre adds resistance; a thicker wire gives the current a wider road.',
);

FSpec _energy() => FSpec(
  formula: 'E = P × t',
  inputs: const [FIn('P', 'power', 'kW', 1, 0.05, 20), FIn('t', 'running time', 'h', 3, 0.5, 24)],
  out: 'E',
  outUnit: 'kWh',
  calc: (v) => v[0] * v[1],
  work: (v, r) => 'E = P × t = ${fm(v[0])} × ${fm(v[1])} = ${fm(r)} kWh (units)',
  paint: (c, v, r, t) {
    final prog = (t % 6) / 6;
    box(c, const Rect.fromLTWH(30, 40, 120, 90), fill: AppColors.inkSoft, stroke: AppColors.ink);
    txt(c, 'ENERGY METER', const Offset(90, 54), size: 8, bold: true, color: AppColors.grey);
    box(c, const Rect.fromLTWH(42, 66, 96, 26), fill: AppColors.panel, radius: 3);
    txt(c, (r * prog).toStringAsFixed(2), const Offset(90, 79), size: 14, bold: true, color: AppColors.amber, fixed: true);
    txt(c, 'kWh', const Offset(90, 108), size: 9, color: AppColors.grey);
    // Disc
    final a = t * (1 + v[0]);
    c.drawCircle(const Offset(90, 122), 4, Paint()..color = AppColors.grey);
    line(c, const Offset(90, 122), Offset(90 + 8 * math.cos(a), 122 + 2 * math.sin(a)), AppColors.red, width: 2);
    txt(c, 'time ${(v[1] * prog).toStringAsFixed(1)} h of ${fm(v[1])} h', const Offset(235, 70), size: 9, color: AppColors.grey);
    txt(c, '${fm(r)} units', const Offset(235, 100), size: 14, bold: true, color: AppColors.blue);
    txt(c, '1 unit = 1 kWh', const Offset(235, 124), size: 9, color: AppColors.grey);
  },
  note: 'One unit on the bill is 1 kWh: 1 kW running for 1 hour.',
);

FSpec _series() => FSpec(
  formula: 'R(total) = R₁ + R₂',
  inputs: const [FIn('R₁', 'first resistor', 'Ω', 100, 1, 1000), FIn('R₂', 'second resistor', 'Ω', 100, 1, 1000)],
  out: 'R(total)',
  outUnit: 'Ω',
  calc: (v) => v[0] + v[1],
  work: (v, r) => 'R(total) = R₁ + R₂ = ${fm(v[0])} + ${fm(v[1])} = ${fm(r)} Ω',
  paint: (c, v, r, t) {
    _loop(c, t, 10 + 50 * _cl(200 / r, 0, 1), '24 V', () {
      line(c, const Offset(260, 40), const Offset(260, 140), AppColors.ink, width: 2);
    });
    // Draw the two resistors on the top wire.
    box(c, const Rect.fromLTWH(95, 30, 50, 20), fill: Colors.white);
    box(c, const Rect.fromLTWH(175, 30, 50, 20), fill: Colors.white);
    spring(c, const Offset(95, 40), const Offset(145, 40), coils: 4, amp: 6, color: AppColors.ink);
    spring(c, const Offset(175, 40), const Offset(225, 40), coils: 4, amp: 6, color: AppColors.ink);
    txt(c, 'R₁ ${fm(v[0])} Ω', const Offset(120, 62), size: 9, color: AppColors.violet);
    txt(c, 'R₂ ${fm(v[1])} Ω', const Offset(200, 62), size: 9, color: AppColors.violet);
    txt(c, 'one path: same current through both', const Offset(160, 100), size: 9, color: AppColors.grey);
    txt(c, 'R(total) = ${fm(r)} Ω', const Offset(160, 166), size: 12, bold: true, color: AppColors.violet);
  },
  note: 'In series the current has one road, so every resistor adds to the total.',
);

FSpec _parallel() => FSpec(
  formula: 'R(total) = R₁ × R₂ ÷ (R₁ + R₂)',
  inputs: const [FIn('R₁', 'first resistor', 'Ω', 100, 1, 1000), FIn('R₂', 'second resistor', 'Ω', 100, 1, 1000)],
  out: 'R(total)',
  outUnit: 'Ω',
  calc: (v) => v[0] * v[1] / (v[0] + v[1]),
  work: (v, r) => 'R(total) = ${fm(v[0])} × ${fm(v[1])} ÷ (${fm(v[0])} + ${fm(v[1])}) = ${fm(r)} Ω',
  paint: (c, v, r, t) {
    _cell(c, 40, 40, 140, '24 V');
    line(c, const Offset(40, 40), const Offset(280, 40), AppColors.ink, width: 2);
    line(c, const Offset(40, 140), const Offset(280, 140), AppColors.ink, width: 2);
    for (final (x, rv, lab) in [(150.0, v[0], 'R₁'), (260.0, v[1], 'R₂')]) {
      line(c, Offset(x, 40), Offset(x, 65), AppColors.ink, width: 2);
      line(c, Offset(x, 115), Offset(x, 140), AppColors.ink, width: 2);
      spring(c, Offset(x, 65), Offset(x, 115), coils: 4, amp: 7, color: AppColors.ink);
      txt(c, '$lab ${fm(rv)} Ω', Offset(x - 36, 90), size: 9, color: AppColors.violet);
      flow(c, [Offset(x, 40), Offset(x, 140)], t, speed: 10 + 50 * _cl(100 / rv, 0, 1), gap: 14, r: 2.4);
    }
    txt(c, 'R(total) = ${fm(r)} Ω (smaller than either)', const Offset(160, 166), size: 10, bold: true, color: AppColors.violet);
  },
  note: 'Every extra branch is another road for the current, so the total resistance drops.',
);

FSpec _divider() => FSpec(
  formula: 'V(out) = V(in) × R₂ ÷ (R₁ + R₂)',
  inputs: const [
    FIn('V(in)', 'input voltage', 'V', 24, 1, 48),
    FIn('R₁', 'top resistor', 'Ω', 1000, 10, 10000),
    FIn('R₂', 'bottom resistor', 'Ω', 1000, 10, 10000),
  ],
  out: 'V(out)',
  outUnit: 'V',
  calc: (v) => v[0] * v[2] / (v[1] + v[2]),
  work: (v, r) => 'V(out) = ${fm(v[0])} × ${fm(v[2])} ÷ (${fm(v[1])} + ${fm(v[2])}) = ${fm(r)} V',
  paint: (c, v, r, t) {
    line(c, const Offset(120, 20), const Offset(120, 40), AppColors.ink, width: 2);
    spring(c, const Offset(120, 40), const Offset(120, 80), coils: 4, amp: 7, color: AppColors.ink);
    line(c, const Offset(120, 80), const Offset(120, 100), AppColors.ink, width: 2);
    spring(c, const Offset(120, 100), const Offset(120, 140), coils: 4, amp: 7, color: AppColors.ink);
    line(c, const Offset(120, 140), const Offset(120, 160), AppColors.ink, width: 2);
    flow(c, const [Offset(120, 20), Offset(120, 160)], t, speed: 25, gap: 14, r: 2.4);
    txt(c, '${fm(v[0])} V', const Offset(120, 12), size: 9, bold: true, color: AppColors.red);
    txt(c, '0 V', const Offset(120, 170), size: 9, color: AppColors.grey);
    txt(c, 'R₁', const Offset(96, 60), size: 9, color: AppColors.violet);
    txt(c, 'R₂', const Offset(96, 120), size: 9, color: AppColors.violet);
    line(c, const Offset(120, 90), const Offset(190, 90), AppColors.blue, width: 2);
    // Voltage bar
    final h = 120 * _cl(r / v[0], 0, 1);
    box(c, const Rect.fromLTWH(230, 30, 22, 120), fill: AppColors.inkSoft, radius: 4);
    box(c, Rect.fromLTWH(230, 150 - h, 22, h), fill: AppColors.blue, radius: 4);
    txt(c, 'V(out) = ${fm(r)} V', const Offset(240, 18), size: 10, bold: true, color: AppColors.blue);
  },
  note: 'The voltage splits in the ratio of the resistors: the bigger R₂, the more of it appears at the output.',
);

FSpec _peak() => FSpec(
  formula: 'V(peak) = √2 × V(rms)',
  inputs: const [FIn('V(rms)', 'RMS voltage (meter reading)', 'V', 230, 1, 690)],
  out: 'V(peak)',
  outUnit: 'V',
  calc: (v) => math.sqrt2 * v[0],
  work: (v, r) => 'V(peak) = 1.414 × ${fm(v[0])} = ${fm(r)} V',
  paint: (c, v, r, t) {
    const rect = Rect.fromLTWH(20, 30, 280, 120);
    wave(c, rect, 2, t * 2 * math.pi * .5, AppColors.blue, amp: .9);
    final yPeak = rect.center.dy - 60 * .9;
    final yRms = rect.center.dy - 60 * .9 / math.sqrt2;
    line(c, Offset(rect.left, yPeak), Offset(rect.right, yPeak), AppColors.red, width: 1);
    line(c, Offset(rect.left, yRms), Offset(rect.right, yRms), AppColors.green, width: 1);
    txt(c, 'peak ${fm(r)} V', Offset(260, yPeak - 8), size: 9, bold: true, color: AppColors.red);
    txt(c, 'RMS ${fm(v[0])} V', Offset(260, yRms + 9), size: 9, bold: true, color: AppColors.green);
    txt(c, 'the meter shows RMS; insulation must take the peak', const Offset(160, 168), size: 8.5, color: AppColors.grey);
  },
  note: 'The wave really reaches the peak; the RMS value is the DC that would heat a heater the same.',
);

FSpec _lineV() => FSpec(
  formula: 'V(line) = √3 × V(phase)',
  inputs: const [FIn('V(phase)', 'phase-to-neutral voltage', 'V', 230, 100, 400)],
  out: 'V(line)',
  outUnit: 'V',
  calc: (v) => math.sqrt(3) * v[0],
  work: (v, r) => 'V(line) = 1.732 × ${fm(v[0])} = ${fm(r)} V',
  paint: (c, v, r, t) {
    const o = Offset(110, 95);
    const len = 62.0;
    final rot = t * .6;
    final cols = [cBrown, AppColors.ink, AppColors.grey];
    final tips = <Offset>[];
    for (var k = 0; k < 3; k++) {
      final a = rot - k * 2 * math.pi / 3;
      final tip = o + Offset(math.cos(a), -math.sin(a)) * len;
      tips.add(tip);
      line(c, o, tip, cols[k], width: 3);
      txt(c, 'L${k + 1}', o + Offset(math.cos(a), -math.sin(a)) * (len + 12), size: 9, bold: true, color: cols[k]);
    }
    line(c, tips[0], tips[1], AppColors.red, width: 2);
    c.drawCircle(o, 3, Paint()..color = AppColors.blue);
    txt(c, 'N', o + const Offset(-10, 8), size: 8, color: AppColors.blue);
    txt(c, 'L–N = ${fm(v[0])} V', const Offset(250, 70), size: 11, bold: true, color: AppColors.blue);
    txt(c, 'L–L = ${fm(r)} V', const Offset(250, 100), size: 11, bold: true, color: AppColors.red);
    txt(c, 'red line = between two phases', const Offset(250, 124), size: 8, color: AppColors.grey);
    txt(c, 'phases 120° apart → line = 1.732 × phase', const Offset(160, 170), size: 8.5, color: AppColors.grey);
  },
  note: 'The two phase arrows are 120° apart, so the gap between their tips is √3 times one arrow.',
);

FSpec _p3() => FSpec(
  formula: 'P = √3 × V × I × PF',
  inputs: const [
    FIn('V', 'line voltage', 'V', 415, 200, 690),
    FIn('I', 'line current', 'A', 10, 0.5, 200),
    FIn('PF', 'power factor (cos φ)', '', 0.85, 0.5, 1),
  ],
  out: 'P',
  outUnit: 'kW',
  calc: (v) => math.sqrt(3) * v[0] * v[1] * v[2] / 1000,
  work: (v, r) => 'P = 1.732 × ${fm(v[0])} × ${fm(v[1])} × ${fm(v[2])} = ${fm(r)} kW',
  paint: (c, v, r, t) {
    final cols = [cBrown, AppColors.ink, AppColors.grey];
    for (var k = 0; k < 3; k++) {
      final y = 55.0 + k * 30;
      line(c, Offset(20, y), Offset(200, y), cols[k], width: 3);
      flow(c, [Offset(20, y), Offset(200, y)], t + k * .2, speed: 15 + 60 * _cl(v[1] / 200, 0, 1), gap: 16, r: 2.4);
      txt(c, 'L${k + 1}', Offset(12, y), size: 8, bold: true, color: cols[k]);
    }
    motor(c, const Offset(245, 85), 32, t * 4);
    txt(c, 'P = ${fm(r)} kW', const Offset(160, 160), size: 13, bold: true, color: AppColors.orange);
  },
  note: 'Three wires share the load; PF says how much of the current really does work.',
);

FSpec _motorCurrent() => FSpec(
  formula: 'I = P ÷ (√3 × V × PF × η)',
  inputs: const [
    FIn('P', 'motor rated power', 'kW', 2.2, 0.18, 75),
    FIn('V', 'line voltage', 'V', 415, 200, 690),
    FIn('PF', 'power factor', '', 0.82, 0.5, 1),
    FIn('η', 'efficiency', '', 0.86, 0.5, 0.98),
  ],
  out: 'I',
  outUnit: 'A',
  calc: (v) => v[0] * 1000 / (math.sqrt(3) * v[1] * v[2] * v[3]),
  work: (v, r) => 'I = ${fm(v[0] * 1000)} ÷ (1.732 × ${fm(v[1])} × ${fm(v[2])} × ${fm(v[3])}) = ${fm(r)} A',
  paint: (c, v, r, t) {
    motor(c, const Offset(80, 85), 36, t * 4);
    txt(c, '${fm(v[0])} kW', const Offset(80, 138), size: 10, bold: true, color: AppColors.blue);
    // Clamp meter on a wire
    line(c, const Offset(130, 85), const Offset(300, 85), cBrown, width: 3);
    flow(c, const [Offset(300, 85), Offset(130, 85)], t, speed: 15 + 50 * _cl(r / 100, 0, 1), gap: 14, r: 2.4);
    c.drawCircle(const Offset(215, 85), 18, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..color = AppColors.amber);
    box(c, const Rect.fromLTWH(190, 104, 50, 44), fill: AppColors.amber, radius: 6);
    box(c, const Rect.fromLTWH(196, 110, 38, 16), fill: AppColors.panel, radius: 2);
    txt(c, fm(r), const Offset(215, 118), size: 10, bold: true, color: AppColors.amber, fixed: true);
    txt(c, 'A', const Offset(215, 138), size: 9, bold: true, color: AppColors.ink);
    txt(c, 'set the overload to this current', const Offset(160, 168), size: 8.5, color: AppColors.grey);
  },
  note: 'The kW on the plate is shaft power, so divide by efficiency too to get the current from the supply.',
);

FSpec _syncSpeed() => FSpec(
  formula: 'n(s) = 120 × f ÷ p',
  inputs: const [FIn('f', 'supply frequency', 'Hz', 50, 5, 100), FIn('p', 'number of poles', '', 4, 2, 8)],
  out: 'n(s)',
  outUnit: 'rpm',
  calc: (v) => 120 * v[0] / v[1].roundToDouble(),
  work: (v, r) => 'n(s) = 120 × ${fm(v[0])} ÷ ${fm(v[1].roundToDouble())} = ${fm(r)} rpm',
  paint: (c, v, r, t) {
    const o = Offset(110, 90);
    final poles = v[1].round().clamp(2, 8);
    c.drawCircle(o, 62, Paint()..color = AppColors.inkSoft);
    for (var k = 0; k < poles; k++) {
      final a = k * 2 * math.pi / poles;
      final p = o + Offset(math.cos(a), math.sin(a)) * 54;
      box(c, Rect.fromCenter(center: p, width: 14, height: 14), fill: k.isEven ? AppColors.red : AppColors.blue, radius: 3);
      txt(c, k.isEven ? 'N' : 'S', p, size: 7, bold: true, color: Colors.white);
    }
    final ang = t * 2 * math.pi * r / 60 / 12; // slowed down 12× so it can be seen
    c.drawCircle(o, 34, Paint()..color = AppColors.blueSoft);
    line(c, o, o + Offset(math.cos(ang), math.sin(ang)) * 32, AppColors.orange, width: 4);
    txt(c, 'field', o + const Offset(0, 46), size: 8, color: AppColors.grey);
    txt(c, '${fm(r)} rpm', const Offset(250, 80), size: 14, bold: true, color: AppColors.orange);
    txt(c, '$poles poles at ${fm(v[0])} Hz', const Offset(250, 104), size: 9, color: AppColors.grey);
    txt(c, 'more poles → slower; more Hz → faster', const Offset(160, 170), size: 8.5, color: AppColors.grey);
  },
  note: 'p is the number of poles (2, 4, 6, 8). The rotor runs a little slower than this field: that gap is the slip.',
);

FSpec _slip() => FSpec(
  formula: 's = (n(s) − n) ÷ n(s)',
  inputs: const [FIn('n(s)', 'synchronous speed', 'rpm', 1500, 500, 3000), FIn('n', 'actual rotor speed', 'rpm', 1440, 400, 3000)],
  out: 's',
  outUnit: '%',
  calc: (v) => (v[0] - v[1]) / v[0] * 100,
  work: (v, r) => 's = (${fm(v[0])} − ${fm(v[1])}) ÷ ${fm(v[0])} = ${fm(r)} %',
  paint: (c, v, r, t) {
    const o1 = Offset(90, 85), o2 = Offset(230, 85);
    for (final (o, n, lab, col) in [(o1, v[0], 'field n(s)', AppColors.orange), (o2, v[1], 'rotor n', AppColors.blue)]) {
      c.drawCircle(o, 44, Paint()..color = AppColors.inkSoft);
      final a = t * 2 * math.pi * n / 60 / 25;
      line(c, o, o + Offset(math.cos(a), math.sin(a)) * 40, col, width: 4);
      txt(c, '$lab ${fm(n)} rpm', o + const Offset(0, 58), size: 9, bold: true, color: col);
    }
    txt(c, 'slip = ${fm(r)} %', const Offset(160, 20), size: 12, bold: true, color: AppColors.violet);
    txt(c, 'shown 25× slower', const Offset(160, 170), size: 8, color: AppColors.grey);
  },
  note: 'The rotor always lags the field a little; more load → more slip (typically 2–6 %).',
);

FSpec _tau() => FSpec(
  formula: 'τ = R × C',
  inputs: const [FIn('R', 'resistance', 'kΩ', 10, 0.1, 100), FIn('C', 'capacitance', 'µF', 100, 1, 1000)],
  out: 'τ',
  outUnit: 's',
  calc: (v) => v[0] * 1000 * v[1] / 1e6,
  work: (v, r) => 'τ = R × C = ${fm(v[0] * 1000)} Ω × ${fm(v[1] / 1e6)} F = ${fm(r)} s',
  paint: (c, v, r, t) {
    const rect = Rect.fromLTWH(40, 30, 250, 110);
    line(c, Offset(rect.left, rect.bottom), Offset(rect.right, rect.bottom), AppColors.grey, width: 1.5);
    line(c, Offset(rect.left, rect.top), Offset(rect.left, rect.bottom), AppColors.grey, width: 1.5);
    // Curve over 5 τ; the animation sweeps 5 τ in 4 s.
    final pts = <Offset>[];
    for (var i = 0; i <= 50; i++) {
      final x = i / 50 * 5;
      pts.add(Offset(rect.left + rect.width * i / 50, rect.bottom - rect.height * (1 - math.exp(-x))));
    }
    poly(c, pts, AppColors.blue, width: 2);
    for (var k = 1; k <= 5; k++) {
      final x = rect.left + rect.width * k / 5;
      line(c, Offset(x, rect.bottom), Offset(x, rect.bottom + 4), AppColors.grey, width: 1);
      txt(c, '$kτ', Offset(x, rect.bottom + 12), size: 8, color: AppColors.grey);
    }
    final y63 = rect.bottom - rect.height * .632;
    line(c, Offset(rect.left, y63), Offset(rect.left + rect.width / 5, y63), AppColors.green, width: 1);
    txt(c, '63 %', Offset(rect.left - 16, y63), size: 8, color: AppColors.green);
    final p = (t % 4) / 4 * 5;
    final dot = Offset(rect.left + rect.width * p / 5, rect.bottom - rect.height * (1 - math.exp(-p)));
    c.drawCircle(dot, 5, Paint()..color = AppColors.orange);
    txt(c, 'τ = ${fm(r)} s · full after about 5τ = ${fm(5 * r)} s', const Offset(165, 16), size: 9.5, bold: true, color: AppColors.blue);
  },
  note: 'After one τ the capacitor is 63 % charged; after 5τ it is practically full.',
);

FSpec _starDelta() => FSpec(
  formula: 'I(star) = I(delta) ÷ 3',
  inputs: const [FIn('I(delta)', 'starting current in delta (DOL)', 'A', 60, 5, 1000)],
  out: 'I(star)',
  outUnit: 'A',
  calc: (v) => v[0] / 3,
  work: (v, r) => 'I(star) = ${fm(v[0])} ÷ 3 = ${fm(r)} A',
  paint: (c, v, r, t) {
    final pulse = .85 + .15 * math.sin(t * 4);
    box(c, const Rect.fromLTWH(70, 40, 50, 110), fill: AppColors.inkSoft, radius: 4);
    box(c, Rect.fromLTWH(70, 150 - 110 * pulse, 50, 110 * pulse), fill: AppColors.red, radius: 4);
    box(c, const Rect.fromLTWH(200, 40, 50, 110), fill: AppColors.inkSoft, radius: 4);
    box(c, Rect.fromLTWH(200, 150 - 110 / 3 * pulse, 50, 110 / 3 * pulse), fill: AppColors.green, radius: 4);
    txt(c, 'delta (DOL)', const Offset(95, 162), size: 9, bold: true, color: AppColors.red);
    txt(c, '${fm(v[0])} A', const Offset(95, 30), size: 10, bold: true, color: AppColors.red);
    txt(c, 'star start', const Offset(225, 162), size: 9, bold: true, color: AppColors.green);
    txt(c, '${fm(r)} A', Offset(225, 150 - 110 / 3 - 10), size: 10, bold: true, color: AppColors.green);
    txt(c, 'torque also ÷ 3', const Offset(160, 18), size: 9, color: AppColors.grey);
  },
  note: 'Each winding gets 1/√3 of the voltage in star, so line current and torque both drop to one third.',
);

FSpec _freq() => FSpec(
  formula: 'f = 1 ÷ T',
  inputs: const [FIn('T', 'time of one cycle', 'ms', 20, 1, 100)],
  out: 'f',
  outUnit: 'Hz',
  calc: (v) => 1000 / v[0],
  work: (v, r) => 'f = 1 ÷ T = 1 ÷ ${fm(v[0] / 1000)} s = ${fm(r)} Hz',
  paint: (c, v, r, t) {
    const rect = Rect.fromLTWH(20, 40, 280, 100);
    // Show 100 ms of signal across the width.
    final cycles = 100 / v[0];
    wave(c, rect, cycles, t * 2, AppColors.blue, amp: .8);
    final w1 = rect.width / cycles;
    if (w1 < rect.width) {
      line(c, Offset(rect.left, rect.bottom + 8), Offset(rect.left + w1, rect.bottom + 8), AppColors.orange, width: 2);
      txt(c, 'T = ${fm(v[0])} ms', Offset(rect.left + w1 / 2, rect.bottom + 20), size: 9, bold: true, color: AppColors.orange);
    }
    txt(c, '${fm(r)} cycles every second', const Offset(160, 22), size: 11, bold: true, color: AppColors.blue);
  },
  note: 'India runs at 50 Hz: one cycle takes 20 ms.',
);

FSpec _mA() => FSpec(
  formula: 'I = 4 + 16 × (PV − min) ÷ (max − min)',
  inputs: const [
    FIn('PV', 'measured value', 'bar', 6, 0, 10),
    FIn('min', 'range start', 'bar', 0, 0, 5),
    FIn('max', 'range end', 'bar', 10, 1, 100),
  ],
  out: 'I',
  outUnit: 'mA',
  calc: (v) => 4 + 16 * (v[0] - v[1]) / (v[2] - v[1]),
  work: (v, r) => 'I = 4 + 16 × (${fm(v[0])} − ${fm(v[1])}) ÷ (${fm(v[2])} − ${fm(v[1])}) = ${fm(r)} mA',
  paint: (c, v, r, t) {
    // Gauge
    const o = Offset(90, 100);
    final frac = _cl((v[0] - v[1]) / (v[2] - v[1]), 0, 1);
    c.drawArc(Rect.fromCircle(center: o, radius: 50), math.pi, math.pi, false, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..color = AppColors.inkSoft);
    c.drawArc(Rect.fromCircle(center: o, radius: 50), math.pi, math.pi * frac, false, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..color = AppColors.blue);
    final a = math.pi + math.pi * frac;
    line(c, o, o + Offset(math.cos(a), math.sin(a)) * 42, AppColors.red, width: 2.5);
    txt(c, '${fm(v[0])} bar', o + const Offset(0, 18), size: 10, bold: true, color: AppColors.blue);
    // mA bar
    final h = 110 * _cl((r - 4) / 16, 0, 1);
    box(c, const Rect.fromLTWH(230, 40, 26, 110), fill: AppColors.inkSoft, radius: 4);
    box(c, Rect.fromLTWH(230, 150 - h, 26, h), fill: AppColors.amber, radius: 4);
    txt(c, '20', const Offset(272, 42), size: 8, color: AppColors.grey);
    txt(c, '4', const Offset(270, 148), size: 8, color: AppColors.grey);
    txt(c, '${fm(r)} mA', const Offset(243, 26), size: 11, bold: true, color: AppColors.amberDark);
    flow(c, const [Offset(150, 100), Offset(225, 100)], t, speed: 20, gap: 12, r: 2);
    txt(c, '0 mA = broken wire, not "zero"', const Offset(160, 170), size: 8.5, color: AppColors.grey);
  },
  note: 'The live zero (4 mA) lets the PLC tell a real zero reading from a broken wire.',
);

FSpec _vdrop() => FSpec(
  formula: 'ΔV = √3 × I × ρ × L ÷ A',
  inputs: const [
    FIn('I', 'current', 'A', 20, 1, 200),
    FIn('L', 'cable length (one way)', 'm', 50, 5, 500),
    FIn('A', 'cross-section', 'mm²', 4, 1, 95),
  ],
  out: 'ΔV',
  outUnit: 'V',
  calc: (v) => math.sqrt(3) * v[0] * 0.0225 * v[1] / v[2],
  work: (v, r) => 'ΔV = 1.732 × ${fm(v[0])} × 0.0225 × ${fm(v[1])} ÷ ${fm(v[2])} = ${fm(r)} V (${fm(r / 4.15)} % of 415 V)',
  paint: (c, v, r, t) {
    final pct = r / 4.15;
    final len = 60 + 160 * _cl(v[1] / 500, 0, 1);
    final th = 2 + 10 * _cl(math.sqrt(v[2] / 95), 0, 1);
    txt(c, '415 V', const Offset(30, 70), size: 10, bold: true, color: AppColors.blue);
    line(c, Offset(55, 90), Offset(55 + len, 90), cBrown, width: th);
    flow(c, [Offset(55, 90), Offset(55 + len, 90)], t, speed: 15 + 50 * _cl(v[0] / 200, 0, 1), gap: 14, r: 2);
    motor(c, Offset(80 + len, 90), 22, t * 4);
    txt(c, '${fm(415 - r)} V at the motor', Offset(80 + len, 130), size: 10, bold: true, color: pct > 5 ? AppColors.red : AppColors.green);
    txt(c, 'drop ${fm(pct)} % ${pct > 5 ? "— too much, use a bigger cable" : "— OK (keep under 5 %)"}', const Offset(160, 166), size: 9, bold: true, color: pct > 5 ? AppColors.red : AppColors.green);
  },
  note: 'Copper at working temperature, ρ ≈ 0.0225 Ω·mm²/m. Long runs need thicker cable.',
);

/// Electrical entries for the formula registry (normalised keys, no spaces).
final List<(List<String>, FSpec Function())> elecRegistry = [
  (['V=I×R'], () => _ohm('V = I × R', 'V')),
  (['I=V÷R'], () => _ohm('I = V ÷ R', 'I')),
  (['R=V÷I'], () => _ohm('R = V ÷ I', 'R')),
  (['P=V×I'], _powerVI),
  (['P=I²×R'], _powerI2R),
  (['R=ρ×L÷A'], _wireR),
  (['E=P×t'], _energy),
  (['R(total)=R₁+R₂', 'R=R₁+R₂'], _series),
  (['R(total)=R₁×R₂÷(R₁+R₂)', 'R=R₁×R₂÷(R₁+R₂)', '1÷R(total)=1÷R₁+1÷R₂'], _parallel),
  (['V(out)=V(in)×R₂÷(R₁+R₂)'], _divider),
  (['V(peak)=√2×V(rms)', 'V(peak)=√2×V'], _peak),
  (['V(line)=√3×V(phase)', 'V(L)=√3×V(ph)'], _lineV),
  (['P=√3×V×I×PF', 'P=√3×V(line)×I×PF', 'P=√3×V×I×cosφ'], _p3),
  (['I=P÷(√3×V×PF×η)', 'I=P÷(√3×V×cosφ×η)'], _motorCurrent),
  (['n(s)=120×f÷p'], _syncSpeed),
  (['s=(n(s)−n)÷n(s)'], _slip),
  (['τ=R×C'], _tau),
  (['I(star)=I(delta)÷3'], _starDelta),
  (['f=1÷T'], _freq),
  (['I=4+16×(PV−min)÷(max−min)'], _mA),
  (['ΔV=√3×I×ρ×L÷A'], _vdrop),
];

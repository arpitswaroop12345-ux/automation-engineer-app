import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../l10n/lang.dart';
import '../theme.dart';
import 'anim_kit.dart';
import 'coach_mark.dart';
import 'elec_formula_anims.dart';
import 'math_text.dart';
import 'mech_animations.dart' show arrow, gear, loopPath, cSteel, cSteelDark;

// =================================================================================================
// "See animation" for the core mechanical formulas.
//
// Each formula has a small moving picture, its inputs with default values (editable by slider or by
// typing), the result, and the worked line with the numbers put in. [formulaAnimFor] finds the
// animation for a formula string as it is written in the lessons, e.g. 'F = m × a'.
// =================================================================================================

/// One input of a formula.
class FIn {
  const FIn(this.sym, this.name, this.unit, this.def, this.min, this.max);
  final String sym, name, unit;
  final double def, min, max;
}

/// A formula with its animation.
class FSpec {
  const FSpec({
    required this.formula,
    required this.inputs,
    required this.out,
    required this.outUnit,
    required this.calc,
    required this.work,
    required this.paint,
    this.note = '',
    this.about = '',
  });

  /// As printed, e.g. 'F = m × a'.
  final String formula;
  final List<FIn> inputs;

  /// Symbol and unit of the result.
  final String out, outUnit;
  final double Function(List<double> v) calc;

  /// The worked line with the numbers, e.g. 'F = 10 × 2 = 20 N'.
  final String Function(List<double> v, double r) work;
  final void Function(Canvas c, List<double> v, double r, double t) paint;

  /// One sentence on what to watch in the picture.
  final String note;

  /// What the formula is about, in plain words, shown above the picture (optional).
  final String about;
}

/// Short, readable number: 20, 2.5, 0.476, 1440.
String fm(double x) {
  if (x.isNaN || x.isInfinite) return '–';
  final a = x.abs();
  String s;
  if (a >= 100) {
    s = x.toStringAsFixed(0);
  } else if (a >= 10) {
    s = x.toStringAsFixed(1);
  } else if (a >= 1) {
    s = x.toStringAsFixed(2);
  } else if (a == 0) {
    return '0';
  } else if (a >= 0.0001) {
    s = x.toStringAsPrecision(3);
  } else {
    return x.toStringAsExponential(2);
  }
  if (s.contains('.'))
    s = s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  return s;
}

double _cl(double x, double a, double b) => x.clamp(a, b).toDouble();

/// 0 → 1 → 0, smoothly, with the given period in seconds.
double _wave(double t, double period) =>
    0.5 - 0.5 * math.cos(2 * math.pi * t / period);

void _ground(Canvas c, double y, {double x0 = 0, double x1 = kW}) {
  line(c, Offset(x0, y), Offset(x1, y), AppColors.grey, width: 1.5);
  for (var x = x0 + 4; x < x1; x += 10) {
    line(c, Offset(x, y + 1), Offset(x - 6, y + 7), AppColors.muted, width: 1);
  }
}

void _wall(Canvas c, double x, double y0, double y1) {
  line(c, Offset(x, y0), Offset(x, y1), AppColors.grey, width: 2);
  for (var y = y0 + 4; y < y1; y += 9) {
    line(c, Offset(x, y), Offset(x - 7, y + 6), AppColors.muted, width: 1);
  }
}

/// Fraction of a bar for an energy in J on a log scale (1 J to 10 kJ), so 20 J and 5000 J both show.
double _logFrac(double j) =>
    j <= 0 ? 0 : _cl(math.log(1 + j) / math.log(1 + 10000), 0, 1);

void _bar(Canvas c, Offset at, double w, double frac, Color col, String label) {
  box(c, Rect.fromLTWH(at.dx, at.dy, w, 9), fill: AppColors.inkSoft, radius: 4);
  box(
    c,
    Rect.fromLTWH(at.dx, at.dy, w * _cl(frac, 0, 1), 9),
    fill: col,
    radius: 4,
  );
  txt(
    c,
    label,
    Offset(at.dx + w / 2, at.dy - 8),
    size: 8.5,
    bold: true,
    color: col,
  );
}

/// A curved arrow around [ctr] (for torque and rotation), from angle a0 to a1.
void _turnArrow(
  Canvas c,
  Offset ctr,
  double r,
  double a0,
  double a1,
  Color col, {
  double width = 2.5,
}) {
  final pts = [
    for (var k = 0; k <= 20; k++)
      ctr +
          Offset(
                math.cos(a0 + (a1 - a0) * k / 20),
                math.sin(a0 + (a1 - a0) * k / 20),
              ) *
              r,
  ];
  // The head grows with the line width, so a thick torque arc still shows a clear arrowhead.
  final headLen = math.max(10.0, width * 3.2);
  final headHalf = math.max(5.5, width * 2.0);
  final sweep = (a1 - a0).abs() * r;
  final stop = sweep <= headLen ? 0.0 : (sweep - headLen * 0.7) / sweep;
  final aStop = a0 + (a1 - a0) * stop;
  final body = [
    for (var k = 0; k <= 20; k++)
      ctr + Offset(math.cos(a0 + (aStop - a0) * k / 20), math.sin(a0 + (aStop - a0) * k / 20)) * r,
  ];
  poly(c, body, col, width: width);
  final tip = pts.last;
  final sgn = a1 >= a0 ? 1.0 : -1.0;
  final d = Offset(-math.sin(a1), math.cos(a1)) * sgn; // tangent in the direction of travel
  final n = Offset(-d.dy, d.dx);
  final base = tip - d * headLen;
  c.drawPath(
    Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo((base + n * headHalf).dx, (base + n * headHalf).dy)
      ..lineTo((base - n * headHalf).dx, (base - n * headHalf).dy)
      ..close(),
    Paint()..color = col,
  );
}

void _disc(Canvas c, Offset ctr, double r, double angle, Color fill) {
  c.drawCircle(ctr, r, Paint()..color = fill);
  c.drawCircle(
    ctr,
    r,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = AppColors.ink,
  );
  for (var k = 0; k < 3; k++) {
    final a = angle + k * 2 * math.pi / 3;
    line(
      c,
      ctr,
      ctr + Offset(math.cos(a), math.sin(a)) * (r - 3),
      AppColors.ink,
      width: 1.5,
    );
  }
  c.drawCircle(
    ctr + Offset(math.cos(angle), math.sin(angle)) * (r - 6),
    3.2,
    Paint()..color = AppColors.red,
  );
  c.drawCircle(ctr, 4, Paint()..color = AppColors.ink);
}

Color _heat(double f) {
  f = _cl(f, 0, 1);
  return f < .5
      ? Color.lerp(AppColors.green, AppColors.amber, f * 2)!
      : Color.lerp(AppColors.amber, AppColors.red, (f - .5) * 2)!;
}

// ------------------------------------------------------------------------------------------ painters

void _pNewton(Canvas c, List<double> v, double f, double t) {
  final m = v[0], a = v[1];
  _ground(c, 150);
  const k = 7.0; // px per metre
  final tMax = math.sqrt(2 * 210 / (a * k));
  final tau = t % (tMax + 0.6);
  final tt = math.min(tau, tMax);
  final double w = 26 + m * 0.9, h = math.min(w * 0.8, 58);
  final double x = 40 + 0.5 * a * tt * tt * k;
  box(
    c,
    Rect.fromLTWH(x, 150 - h, w, h),
    fill: AppColors.amber,
    stroke: AppColors.ink,
  );
  txt(c, '${fm(m)} kg', Offset(x + w / 2, 150 - h / 2), size: 9, bold: true);
  final len = 14 + 70 * _cl(f / 500, 0, 1);
  arrow(
    c,
    Offset(x - len - 3, 150 - h / 2),
    Offset(x - 3, 150 - h / 2),
    AppColors.red,
    width: 3,
  );
  txt(
    c,
    'F = ${fm(f)} N',
    Offset(x - len / 2 - 3, 150 - h / 2 - 12),
    size: 9,
    bold: true,
    color: AppColors.red,
  );
  arrow(
    c,
    Offset(x + w / 2 - 14, 150 - h - 12),
    Offset(x + w / 2 + 16, 150 - h - 12),
    AppColors.blue,
    width: 2,
  );
  txt(
    c,
    'a = ${fm(a)} m/s²',
    Offset(x + w / 2, 150 - h - 24),
    size: 9,
    bold: true,
    color: AppColors.blue,
  );
  txt(
    c,
    'after ${tt.toStringAsFixed(1)} s:  speed v = a × t = ${fm(a * tt)} m/s',
    const Offset(160, 168),
    size: 9,
    color: AppColors.grey,
  );
}


/// A load hanging on a spring balance: the reading is its weight.
void _pWeight(Canvas c, List<double> v, double wt, double t) {
  final m = v[0], g = v[1];
  // ceiling
  line(c, const Offset(40, 14), const Offset(200, 14), AppColors.grey, width: 1.5);
  for (var x = 44.0; x < 200; x += 10) {
    line(c, Offset(x, 13), Offset(x - 6, 7), AppColors.muted, width: 1);
  }
  const top = Offset(120, 14);
  // the balance body
  box(c, Rect.fromCenter(center: top + const Offset(0, 26), width: 26, height: 40), fill: Colors.white, stroke: AppColors.ink, radius: 5);
  txt(c, 'N', top + const Offset(0, 14), size: 8, color: AppColors.grey);
  final stretch = 8 + 52 * _cl(wt / 600, 0, 1) + 1.5 * math.sin(t * 3); // spring stretches with the weight
  spring(c, top + const Offset(0, 46), top + Offset(0, 46 + stretch), coils: 7, amp: 6, color: AppColors.ink);
  final double s = 24 + math.min(m, 60) * 0.55;
  final hook = top + Offset(0, 46 + stretch);
  final r = Rect.fromLTWH(hook.dx - s / 2, hook.dy + 4, s, s * .8);
  line(c, hook, Offset(hook.dx, r.top), AppColors.ink, width: 1.5);
  box(c, r, fill: AppColors.amber, stroke: AppColors.ink);
  txt(c, '${fm(m)} kg', r.center, size: 9, bold: true);
  // weight arrow
  final len = 14 + 50 * _cl(wt / 600, 0, 1);
  arrow(c, Offset(r.right + 14, r.center.dy - len / 2), Offset(r.right + 14, r.center.dy + len / 2), AppColors.red, width: 3);
  txt(c, 'W', Offset(r.right + 26, r.center.dy), size: 10, bold: true, color: AppColors.red);
  // reading
  txt(c, 'W = ${fm(wt)} N', const Offset(258, 40), size: 13, bold: true, color: AppColors.red);
  final place = g < 2.5 ? 'like on the Moon' : g < 5 ? 'like on Mars' : g < 11 ? 'on Earth' : 'like on Jupiter';
  txt(c, 'g = ${fm(g)} m/s² ($place)', const Offset(258, 62), size: 8.5, color: AppColors.blue);
  txt(c, 'mass stays ${fm(m)} kg', const Offset(258, 80), size: 8.5, color: AppColors.grey);
  txt(c, 'only the pull of gravity changes', const Offset(258, 94), size: 8, color: AppColors.grey);
}

/// A hoist lifting a load: the rope must hold the weight and add m × a to speed it up.
void _pLift(Canvas c, List<double> v, double f, double t) {
  final m = v[0], a = v[1];
  final w = m * 9.81;
  // drum
  const drum = Offset(110, 22);
  c.drawCircle(drum, 13, Paint()..color = cSteel);
  c.drawCircle(drum, 13, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.5..color = AppColors.ink);
  line(c, drum + Offset(math.cos(t * 4) * 12, math.sin(t * 4) * 12), drum - Offset(math.cos(t * 4) * 12, math.sin(t * 4) * 12), AppColors.ink, width: 1.5);
  _ground(c, 168, x0: 30, x1: 200);
  // rising box: speeds up from rest, loops
  const k = 3.0; // px per metre
  final tMax = math.sqrt(2 * 70 / (a * k));
  final tau = t % (tMax + 0.8);
  final tt = math.min(tau, tMax);
  final rise = 0.5 * a * k * tt * tt;
  final double s = 26 + math.min(m, 100) * 0.25;
  final r = Rect.fromLTWH(drum.dx + 13 - s / 2, 168 - s * .8 - rise, s, s * .8);
  line(c, drum + const Offset(13, 0), Offset(drum.dx + 13, r.top), AppColors.ink, width: 2);
  box(c, r, fill: AppColors.amber, stroke: AppColors.ink);
  txt(c, '${fm(m)} kg', r.center, size: 8.5, bold: true);
  // forces
  final scale = 60 / math.max(f, 1);
  final up = f * scale, dn = w * scale;
  arrow(c, Offset(r.left - 14, r.center.dy), Offset(r.left - 14, r.center.dy - up), AppColors.green, width: 3);
  txt(c, 'F', Offset(r.left - 24, r.center.dy - up + 6), size: 10, bold: true, color: AppColors.green);
  arrow(c, Offset(r.right + 12, r.center.dy), Offset(r.right + 12, r.center.dy + dn), AppColors.red, width: 3);
  txt(c, 'W', Offset(r.right + 22, r.center.dy + dn - 6), size: 10, bold: true, color: AppColors.red);
  // the split of F
  const bx = 222.0, by = 60.0, bw = 86.0;
  txt(c, 'F = ${fm(f)} N', const Offset(bx + bw / 2, 30), size: 12, bold: true, color: AppColors.green);
  box(c, Rect.fromLTWH(bx, by, bw * w / f, 12), fill: AppColors.red, radius: 3);
  box(c, Rect.fromLTWH(bx + bw * w / f, by, bw * (f - w) / f, 12), fill: AppColors.blue, radius: 3);
  txt(c, 'hold: m × g = ${fm(w)} N', const Offset(bx + bw / 2, by + 24), size: 8.5, color: AppColors.red);
  txt(c, 'speed up: m × a = ${fm(m * a)} N', const Offset(bx + bw / 2, by + 38), size: 8.5, color: AppColors.blue);
  txt(c, 'after ${tt.toStringAsFixed(1)} s: v = ${fm(a * tt)} m/s', const Offset(bx + bw / 2, by + 62), size: 8.5, color: AppColors.grey);
}

void Function(Canvas, List<double>, double, double) _pTurn({
  required String outSym,
  required String armSym,
  bool forceFirst = true,
}) => (c, v, out, t) {
  final force = forceFirst ? v[0] : v[1], arm = forceFirst ? v[1] : v[0];
  const o = Offset(120, 92);
  final lpx = 22 + _cl(arm, 0, 1) * 64;
  final ang = t * (0.25 + _cl(out, 0, 200) / 160);
  final dir = Offset(math.cos(ang), math.sin(ang));
  final tip = o + dir * lpx;
  line(c, o, tip, cSteel, width: 11);
  line(c, o, tip, cSteelDark, width: 1);
  c.drawCircle(tip, 6, Paint()..color = cSteel);
  final hex = Path();
  for (var k = 0; k < 6; k++) {
    final p =
        o + Offset(math.cos(k * math.pi / 3), math.sin(k * math.pi / 3)) * 11;
    k == 0 ? hex.moveTo(p.dx, p.dy) : hex.lineTo(p.dx, p.dy);
  }
  c.drawPath(hex..close(), Paint()..color = cSteelDark);
  final n = Offset(-dir.dy, dir.dx);
  final flen = 12 + 46 * _cl(force / 200, 0, 1);
  arrow(c, tip, tip + n * flen, AppColors.red, width: 3);
  txt(c, 'F', tip + n * (flen + 9), size: 10, bold: true, color: AppColors.red);
  txt(
    c,
    armSym,
    o + dir * (lpx / 2) - n * 12,
    size: 10,
    bold: true,
    color: AppColors.ink,
  );
  _turnArrow(
    c,
    o,
    25,
    ang - 2.2,
    ang - 0.6,
    AppColors.blue,
    width: 2 + _cl(out / 60, 0, 3),
  );
  txt(
    c,
    '$outSym = ${fm(out)} N·m',
    const Offset(262, 26),
    size: 12,
    bold: true,
    color: AppColors.blue,
  );
  txt(
    c,
    'F = ${fm(force)} N',
    const Offset(262, 46),
    size: 9,
    color: AppColors.red,
  );
  txt(c, '$armSym = ${fm(arm)} m', const Offset(262, 60), size: 9);
  txt(
    c,
    'longer arm = more turning effect',
    const Offset(262, 160),
    size: 8,
    color: AppColors.grey,
  );
};

void _pWork(Canvas c, List<double> v, double w, double t) {
  final f = v[0], s = v[1];
  _ground(c, 132);
  const x0 = 40.0, k = 44.0;
  final prog = _cl((t % 3.6) / 3, 0, 1);
  final x = x0 + prog * s * k;
  box(
    c,
    Rect.fromLTWH(x, 102, 30, 30),
    fill: AppColors.amber,
    stroke: AppColors.ink,
  );
  final len = 12 + 40 * _cl(f / 500, 0, 1);
  arrow(
    c,
    Offset(x - len - 2, 117),
    Offset(x - 2, 117),
    AppColors.red,
    width: 3,
  );
  txt(
    c,
    'F',
    Offset(x - len / 2 - 2, 106),
    size: 10,
    bold: true,
    color: AppColors.red,
  );
  final end = x0 + s * k;
  line(c, const Offset(x0, 152), Offset(end, 152), AppColors.ink, width: 1);
  line(
    c,
    const Offset(x0, 146),
    const Offset(x0, 158),
    AppColors.ink,
    width: 1,
  );
  line(c, Offset(end, 146), Offset(end, 158), AppColors.ink, width: 1);
  txt(c, 's = ${fm(s)} m', Offset((x0 + end) / 2, 164), size: 9, bold: true);
  _bar(
    c,
    const Offset(20, 40),
    280,
    _logFrac(f * s * prog),
    AppColors.violet,
    'work done so far = F × distance = ${fm(f * s * prog)} J',
  );
}

void _pPower(Canvas c, List<double> v, double p, double t) {
  final w = v[0], secs = v[1];
  final period = secs + 1.2;
  final prog = _cl((t % period) / secs, 0, 1);
  line(c, const Offset(60, 160), const Offset(60, 22), cSteelDark, width: 6);
  line(c, const Offset(56, 24), const Offset(200, 24), cSteelDark, width: 5);
  final y = 136 - prog * 96;
  line(c, Offset(180, 26), Offset(180, y), AppColors.ink, width: 1.5);
  box(
    c,
    Rect.fromLTWH(165, y, 30, 22),
    fill: AppColors.amber,
    stroke: AppColors.ink,
  );
  _ground(c, 160);
  _bar(
    c,
    const Offset(220, 70),
    90,
    prog,
    AppColors.violet,
    'work ${fm(w * prog)} J',
  );
  txt(
    c,
    'time ${(prog * secs).toStringAsFixed(1)} s of ${fm(secs)} s',
    const Offset(265, 100),
    size: 8.5,
    color: AppColors.grey,
  );
  txt(
    c,
    'P = ${fm(p)} W',
    const Offset(265, 126),
    size: 13,
    bold: true,
    color: AppColors.blue,
  );
  txt(
    c,
    'same work in less time = more power',
    const Offset(160, 172),
    size: 8,
    color: AppColors.grey,
  );
}

/// Motor turning a disc: torque T, speed n, power P.
void _rotary(Canvas c, double tq, double n, double pkw, double t) {
  box(
    c,
    const Rect.fromLTWH(18, 62, 86, 58),
    fill: AppColors.blueSoft,
    stroke: AppColors.blue,
  );
  txt(
    c,
    'motor',
    const Offset(61, 91),
    size: 10,
    bold: true,
    color: AppColors.blueText,
  );
  line(c, const Offset(104, 91), const Offset(180, 91), cSteelDark, width: 8);
  final ang = t * _cl(n, 0, 3000) / 1440 * 5;
  _disc(c, const Offset(214, 91), 38, ang, cSteel);
  _turnArrow(
    c,
    const Offset(214, 91),
    50,
    -2.6,
    -1.0,
    AppColors.red,
    width: 2 + _cl(tq / 25, 0, 4),
  );
  txt(
    c,
    'T = ${fm(tq)} N·m',
    const Offset(214, 26),
    size: 10,
    bold: true,
    color: AppColors.red,
  );
  txt(
    c,
    'n = ${fm(n)} rpm  (ω = ${fm(2 * math.pi * n / 60)} rad/s)',
    const Offset(160, 152),
    size: 9,
    color: AppColors.ink,
  );
  txt(
    c,
    'P = ${fm(pkw)} kW',
    const Offset(61, 140),
    size: 12,
    bold: true,
    color: AppColors.blue,
  );
  txt(
    c,
    'red dot: one point of the disc',
    const Offset(214, 170),
    size: 7.5,
    color: AppColors.grey,
  );
}

void _pStress(Canvas c, List<double> v, double s, double t) {
  final f = v[0], a = v[1];
  final h = 8 + math.sqrt(a) / math.sqrt(500) * 40;
  final col = _heat(s / 250);
  box(
    c,
    Rect.fromLTWH(80, 82 - h / 2, 150, h),
    fill: col.withValues(alpha: .85),
    stroke: AppColors.ink,
    radius: 2,
  );
  final len = 18 + 28 * _cl(f / 50000, 0, 1) + 3 * math.sin(t * 4);
  arrow(c, Offset(78, 82), Offset(78 - len, 82), AppColors.red, width: 3);
  arrow(c, Offset(232, 82), Offset(232 + len, 82), AppColors.red, width: 3);
  txt(
    c,
    'F',
    Offset(78 - len - 8, 82),
    size: 10,
    bold: true,
    color: AppColors.red,
  );
  txt(
    c,
    'F',
    Offset(232 + len + 8, 82),
    size: 10,
    bold: true,
    color: AppColors.red,
  );
  txt(c, 'A = ${fm(a)} mm²', Offset(155, 82 - h / 2 - 10), size: 9, bold: true);
  txt(
    c,
    'σ = ${fm(s)} N/mm² (MPa)',
    const Offset(160, 136),
    size: 12,
    bold: true,
    color: col,
  );
  txt(
    c,
    s < 160
        ? 'Mild steel is safe here (yield ≈ 250 MPa)'
        : s < 250
        ? 'Close to mild steel yield (≈ 250 MPa): too high'
        : 'Above mild steel yield: it would bend for ever',
    const Offset(160, 156),
    size: 9,
    color: AppColors.grey,
  );
  txt(
    c,
    'thicker bar = same force spread over more area',
    const Offset(160, 172),
    size: 8,
    color: AppColors.grey,
  );
}

void _pStrain(Canvas c, List<double> v, double e, double t) {
  final dl = v[0], l = v[1];
  final lpx = 60 + _cl(l / 2000, 0, 1) * 170;
  final ext = _cl(dl * 12, 2, 50) * _wave(t, 3);
  _wall(c, 30, 56, 106);
  box(
    c,
    Rect.fromLTWH(30, 70, lpx + ext, 22),
    fill: cSteel,
    stroke: AppColors.ink,
    radius: 2,
  );
  arrow(
    c,
    Offset(32 + lpx + ext, 81),
    Offset(58 + lpx + ext, 81),
    AppColors.red,
    width: 3,
  );
  line(
    c,
    const Offset(30, 116),
    Offset(30 + lpx, 116),
    AppColors.ink,
    width: 1,
  );
  line(
    c,
    Offset(30 + lpx, 110),
    Offset(30 + lpx, 122),
    AppColors.ink,
    width: 1,
  );
  txt(c, 'L = ${fm(l)} mm', Offset(30 + lpx / 2, 128), size: 9, bold: true);
  line(
    c,
    Offset(30 + lpx, 62),
    Offset(30 + lpx, 100),
    AppColors.blue,
    width: 1,
  );
  txt(
    c,
    'ΔL',
    Offset(30 + lpx + 14, 56),
    size: 9,
    bold: true,
    color: AppColors.blue,
  );
  txt(
    c,
    'ε = ${fm(e)}  (= ${fm(e * 100)} %)',
    const Offset(160, 152),
    size: 12,
    bold: true,
    color: AppColors.blue,
  );
  txt(
    c,
    'stretch drawn much bigger than real',
    const Offset(160, 170),
    size: 8,
    color: AppColors.grey,
  );
}

/// Stress–strain straight line: slope = E (GPa), strain in thousandths.
void _elastic(Canvas c, double eGpa, double eps, double t) {
  const o = Offset(40, 150), gw = 150.0, gh = 120.0;
  line(c, o, o + const Offset(gw, 0), AppColors.ink, width: 1.2);
  line(c, o, o - const Offset(0, gh), AppColors.ink, width: 1.2);
  txt(
    c,
    'strain ε (×10⁻³)',
    o + const Offset(gw / 2, 12),
    size: 8,
    color: AppColors.grey,
  );
  txt(
    c,
    'stress σ',
    o + const Offset(22, -gh - 6),
    size: 8,
    color: AppColors.grey,
  );
  Offset pt(double ex, double sig) =>
      o + Offset(ex / 2 * gw, -_cl(sig / 450, 0, 1) * gh);
  for (final (ee, name) in [(210.0, 'steel'), (70.0, 'aluminium')]) {
    line(c, o, pt(2, ee * 2), AppColors.muted, width: 1);
    txt(
      c,
      name,
      pt(2, ee * 2) + const Offset(-14, -6),
      size: 7,
      color: AppColors.grey,
    );
  }
  line(c, o, pt(2, eGpa * 2), AppColors.blue, width: 2.5);
  final now = _cl(eps, 0, 2) * _wave(t, 3);
  c.drawCircle(pt(now, eGpa * now), 5, Paint()..color = AppColors.red);
  // A bar that stretches with the dot.
  _wall(c, 214, 70, 110);
  box(
    c,
    Rect.fromLTWH(214, 82, 60 + now * 14, 16),
    fill: cSteel,
    stroke: AppColors.ink,
    radius: 2,
  );
  txt(
    c,
    'σ = ${fm(eGpa * now)} MPa',
    const Offset(262, 130),
    size: 10,
    bold: true,
    color: AppColors.red,
  );
  txt(
    c,
    'E = ${fm(eGpa)} GPa',
    const Offset(262, 50),
    size: 10,
    bold: true,
    color: AppColors.blue,
  );
}

void _pPressure(Canvas c, List<double> v, double pBar, double t) {
  final f = v[0], a = v[1];
  final w = 24 + math.sqrt(a) / 10 * 70;
  final x0 = 110 - w / 2;
  final py = 66 + 6 * math.sin(t * 2);
  box(
    c,
    Rect.fromLTWH(x0, py, w, 150 - py),
    fill: AppColors.blueSoft,
    radius: 0,
  );
  line(c, Offset(x0, 40), Offset(x0, 150), AppColors.ink, width: 2);
  line(c, Offset(x0 + w, 40), Offset(x0 + w, 150), AppColors.ink, width: 2);
  line(c, Offset(x0, 150), Offset(x0 + w, 150), AppColors.ink, width: 2);
  box(
    c,
    Rect.fromLTWH(x0 + 1, py - 10, w - 2, 10),
    fill: cSteelDark,
    radius: 1,
  );
  final len = 10 + 30 * _cl(f / 10000, 0, 1);
  arrow(
    c,
    Offset(110, py - 12 - len),
    Offset(110, py - 12),
    AppColors.red,
    width: 3,
  );
  txt(
    c,
    'F = ${fm(f)} N',
    Offset(110 + w / 2 + 34, py - 18),
    size: 9,
    bold: true,
    color: AppColors.red,
  );
  final rnd = math.Random(3);
  final dots = (10 + _cl(pBar, 0, 100) * 0.7).round();
  for (var k = 0; k < dots; k++) {
    final dx = rnd.nextDouble(), dy = rnd.nextDouble();
    c.drawCircle(
      Offset(
        x0 + 4 + dx * (w - 8) + math.sin(t * 6 + k) * 1.5,
        py + 4 + dy * (142 - py),
      ),
      1.6,
      Paint()..color = AppColors.blue,
    );
  }
  // Gauge.
  const g = Offset(262, 84);
  final full = pBar <= 10
      ? 10.0
      : pBar <= 100
      ? 100.0
      : 1000.0;
  c.drawCircle(g, 30, Paint()..color = Colors.white);
  c.drawCircle(
    g,
    30,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = AppColors.ink,
  );
  final na = math.pi * .75 + _cl(pBar / full, 0, 1) * math.pi * 1.5;
  line(
    c,
    g,
    g + Offset(math.cos(na), math.sin(na)) * 24,
    AppColors.red,
    width: 2,
  );
  txt(
    c,
    '0',
    g + Offset(math.cos(math.pi * .75), math.sin(math.pi * .75)) * 20,
    size: 7,
  );
  txt(
    c,
    fm(full),
    g + Offset(math.cos(math.pi * .25), math.sin(math.pi * .25)) * 18,
    size: 7,
  );
  txt(
    c,
    'p = ${fm(pBar)} bar',
    const Offset(262, 132),
    size: 12,
    bold: true,
    color: AppColors.blue,
  );
  txt(c, 'A = ${fm(a)} cm²', Offset(110, 162), size: 9, bold: true);
}

void _pCylinder(Canvas c, List<double> v, double f, double t, {String fluid = 'air', double fScale = 5000, String? areaText}) {
  final p = v[0], d = v[1];
  final h = 22 + _cl(d / 100, 0, 1) * 46;
  const x0 = 20.0, len = 130.0;
  final y0 = 90 - h / 2;
  final pos = _wave(t, 3.2);
  box(
    c,
    Rect.fromLTWH(x0, y0, len, h),
    fill: AppColors.inkSoft,
    stroke: AppColors.ink,
    radius: 3,
  );
  final px = x0 + 8 + pos * (len - 30);
  box(
    c,
    Rect.fromLTWH(x0 + 2, y0 + 2, px - x0 - 2, h - 4),
    fill: AppColors.blueSoft,
    radius: 2,
  );
  final rnd = math.Random(5);
  for (var k = 0; k < 18; k++) {
    c.drawCircle(
      Offset(
        x0 + 4 + rnd.nextDouble() * (px - x0 - 6),
        y0 + 4 + rnd.nextDouble() * (h - 8),
      ),
      1.5,
      Paint()..color = AppColors.blue,
    );
  }
  box(c, Rect.fromLTWH(px, y0 + 2, 10, h - 4), fill: cSteelDark, radius: 1);
  final tip = px + 10 + 120;
  line(c, Offset(px + 10, 90), Offset(tip, 90), cSteel, width: 8);
  box(
    c,
    Rect.fromLTWH(tip, 74, 26, 32),
    fill: AppColors.amber,
    stroke: AppColors.ink,
  );
  final al = 10 + 40 * _cl(f / fScale, 0, 1);
  arrow(
    c,
    Offset(tip + 28, 90),
    Offset(tip + 28 + al, 90),
    AppColors.red,
    width: 3,
  );
  txt(c, 'Ø${fm(d)}', Offset(x0 + len / 2, y0 - 10), size: 9, bold: true);
  txt(
    c,
    '$fluid ${fm(p)} bar',
    Offset(x0 + 34, y0 + h + 12),
    size: 9,
    bold: true,
    color: AppColors.blue,
  );
  txt(
    c,
    'F = ${fm(f)} N  (≈ ${fm(f / 9.81)} kg)',
    const Offset(220, 150),
    size: 11,
    bold: true,
    color: AppColors.red,
  );
  txt(
    c,
    areaText ?? 'area A = π × D² ÷ 4 = ${fm(math.pi * d * d / 4)} mm²',
    const Offset(220, 168),
    size: 8.5,
    color: AppColors.grey,
  );
}

/// A cylinder filled by a flow: the piston speed is flow ÷ area. [speed] is only for the picture (0–1).
void _pFlow(Canvas c, {required double area, required double speed, required String flowText, required String speedText, required double t, String fluid = 'oil'}) {
  final h = 22 + _cl(area / 80, 0, 1) * 50;
  const x0 = 20.0, len = 150.0;
  final y0 = 84 - h / 2;
  final pos = (t * (0.08 + 0.6 * _cl(speed, 0, 1))) % 1;
  box(c, Rect.fromLTWH(x0, y0, len, h), fill: AppColors.inkSoft, stroke: AppColors.ink, radius: 3);
  final px = x0 + 6 + pos * (len - 22);
  box(c, Rect.fromLTWH(x0 + 2, y0 + 2, px - x0 - 2, h - 4), fill: fluid == 'oil' ? AppColors.amberSoft : AppColors.blueSoft, radius: 2);
  box(c, Rect.fromLTWH(px, y0 + 2, 10, h - 4), fill: cSteelDark, radius: 1);
  line(c, Offset(px + 10, 84), Offset(px + 130, 84), cSteel, width: 7);
  // Flow coming in at the left: dots move faster for more flow.
  final col = fluid == 'oil' ? AppColors.amberDark : AppColors.blue;
  line(c, Offset(x0 - 14, y0 + h - 8), Offset(x0, y0 + h - 8), col, width: 4);
  for (var k = 0; k < 4; k++) {
    final f = (t * 1.5 + k / 4) % 1;
    c.drawCircle(Offset(x0 - 14 + f * 14, y0 + h - 8), 1.8, Paint()..color = col);
  }
  arrow(c, Offset(px + 134, 70), Offset(px + 134 + 12 + 24 * _cl(speed, 0, 1), 70), AppColors.red, width: 2.5);
  txt(c, 'A', Offset(x0 + len / 2, y0 - 9), size: 9, bold: true);
  txt(c, flowText, Offset(x0 + 40, y0 + h + 12), size: 9, bold: true, color: col);
  txt(c, speedText, const Offset(220, 150), size: 11, bold: true, color: AppColors.red);
}

/// Motor driving a pump: pressure on the gauge, flow in the pipe, power on the motor.
void _pPump(Canvas c, List<double> v, double kw, double t) {
  final p = v[0], q = v[1];
  // Motor and pump.
  box(c, const Rect.fromLTWH(20, 70, 60, 40), fill: cSteel, stroke: AppColors.ink, radius: 4);
  txt(c, 'M', const Offset(50, 90), size: 12, bold: true);
  line(c, const Offset(80, 90), const Offset(96, 90), cSteelDark, width: 5);
  c.drawCircle(const Offset(114, 90), 18, Paint()..color = AppColors.amberSoft);
  c.drawCircle(const Offset(114, 90), 18, Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.5
    ..color = AppColors.ink);
  final a = t * (1 + q / 40) * 4;
  for (var k = 0; k < 3; k++) {
    final ang = a + k * 2 * math.pi / 3;
    line(c, const Offset(114, 90), Offset(114 + 14 * math.cos(ang), 90 + 14 * math.sin(ang)), AppColors.ink, width: 2);
  }
  txt(c, 'pump', const Offset(114, 120), size: 8, color: AppColors.grey);
  // Pipe with flow.
  line(c, const Offset(132, 90), const Offset(290, 90), AppColors.amberDark, width: 6);
  for (var k = 0; k < 8; k++) {
    final f = (t * (0.2 + q / 120) + k / 8) % 1;
    c.drawCircle(Offset(134 + f * 154, 90), 2, Paint()..color = AppColors.ink);
  }
  // Pressure gauge.
  line(c, const Offset(220, 90), const Offset(220, 62), AppColors.ink, width: 2);
  c.drawCircle(const Offset(220, 46), 16, Paint()..color = Colors.white);
  c.drawCircle(const Offset(220, 46), 16, Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.5
    ..color = AppColors.ink);
  final na = math.pi * (0.75 + 1.5 * _cl(p / 250, 0, 1));
  line(c, const Offset(220, 46), Offset(220 + 12 * math.cos(na), 46 + 12 * math.sin(na)), AppColors.red, width: 2);
  txt(c, '${fm(p)} bar', const Offset(262, 46), size: 9, bold: true);
  txt(c, 'Q = ${fm(q)} L/min', const Offset(220, 108), size: 9, bold: true, color: AppColors.amberText);
  txt(c, 'P = ${fm(kw)} kW', const Offset(50, 56), size: 11, bold: true, color: AppColors.red);
}

void _pFriction(Canvas c, List<double> v, double fr, double t) {
  final mu = v[0], n = v[1];
  _ground(c, 136);
  const period = 5.0;
  final tau = t % period;
  final push = fr * 1.4 * _cl(tau / 3, 0, 1);
  final slide = tau > 3 * fr / (fr * 1.4) ? tau - 3 / 1.4 : 0.0;
  final double x = 90 + math.min(120.0, 0.5 * 25 * slide * slide);
  box(
    c,
    Rect.fromLTWH(x, 100, 54, 36),
    fill: AppColors.amber,
    stroke: AppColors.ink,
  );
  final pl = 8 + 50 * _cl(push / (fr * 1.4 + 1), 0, 1);
  arrow(
    c,
    Offset(x - pl - 3, 118),
    Offset(x - 3, 118),
    AppColors.blue,
    width: 3,
  );
  txt(
    c,
    'push ${fm(push)} N',
    Offset(x - pl / 2 - 3, 106),
    size: 8.5,
    bold: true,
    color: AppColors.blue,
  );
  final fNow = math.min(push, fr);
  final fl = 8 + 50 * _cl(fNow / (fr * 1.4 + 1), 0, 1);
  arrow(
    c,
    Offset(x + 54, 140),
    Offset(x + 54 - fl, 140),
    AppColors.red,
    width: 3,
  );
  txt(
    c,
    'friction ${fm(fNow)} N',
    Offset(x + 54 + 4, 152),
    size: 8.5,
    bold: true,
    color: AppColors.red,
  );
  arrow(c, Offset(x + 27, 74), Offset(x + 27, 98), AppColors.grey, width: 2);
  txt(
    c,
    'N = ${fm(n)} N',
    Offset(x + 27, 66),
    size: 8.5,
    bold: true,
    color: AppColors.grey,
  );
  txt(
    c,
    push <= fr
        ? 'Push ≤ ${fm(fr)} N: friction holds it'
        : 'Push > ${fm(fr)} N: it slides',
    const Offset(160, 20),
    size: 10,
    bold: true,
  );
  txt(
    c,
    'μ = ${fm(mu)}',
    const Offset(160, 36),
    size: 9,
    color: AppColors.grey,
  );
}

void _pKinetic(Canvas c, List<double> v, double e, double t) {
  final m = v[0], sp = v[1];
  _ground(c, 140);
  final w = 34 + _cl(m / 100, 0, 1) * 40;
  final x = (t * sp * 22) % (kW + w + 20) - w - 10;
  box(
    c,
    Rect.fromLTWH(x, 112, w, 22),
    fill: AppColors.amber,
    stroke: AppColors.ink,
    radius: 4,
  );
  for (final wx in [x + 9, x + w - 9]) {
    c.drawCircle(Offset(wx, 136), 5, Paint()..color = AppColors.ink);
  }
  txt(c, '${fm(m)} kg', Offset(x + w / 2, 123), size: 8.5, bold: true);
  for (var k = 0; k < (_cl(sp, 0, 10) / 2).ceil(); k++) {
    line(
      c,
      Offset(x - 8 - k * 7, 116 + k * 5),
      Offset(x - 22 - k * 7, 116 + k * 5),
      AppColors.muted,
      width: 1.5,
    );
  }
  _bar(
    c,
    const Offset(20, 40),
    280,
    _logFrac(e),
    AppColors.violet,
    'kinetic energy = ${fm(e)} J',
  );
  txt(
    c,
    'v = ${fm(sp)} m/s',
    const Offset(160, 70),
    size: 10,
    bold: true,
    color: AppColors.blue,
  );
  txt(
    c,
    'twice the speed = four times the energy',
    const Offset(160, 166),
    size: 8.5,
    color: AppColors.grey,
  );
}

void _pPotential(Canvas c, List<double> v, double e, double t) {
  final m = v[0], h = v[1];
  const yg = 160.0, k = 12.0;
  _ground(c, yg);
  final hpx = _cl(h, 0, 10) * k;
  final tau = t % 4.2;
  final frac = tau < 2
      ? tau / 2
      : tau < 3
      ? 1.0
      : math.max(0.0, 1 - math.pow((tau - 3) / 0.5, 2).toDouble());
  final s = 16 + _cl(m / 50, 0, 1) * 18;
  final y = yg - s - hpx * frac;
  box(
    c,
    Rect.fromLTWH(110 - s / 2, y, s, s),
    fill: AppColors.amber,
    stroke: AppColors.ink,
  );
  line(c, Offset(70, yg), Offset(70, yg - hpx), AppColors.ink, width: 1);
  line(c, Offset(64, yg - hpx), Offset(76, yg - hpx), AppColors.ink, width: 1);
  txt(c, 'h = ${fm(h)} m', Offset(44, yg - hpx / 2), size: 9, bold: true);
  _bar(
    c,
    const Offset(170, 60),
    130,
    _logFrac(e * frac),
    AppColors.violet,
    'stored ${fm(e * frac)} J',
  );
  txt(c, '${fm(m)} kg', Offset(110, y - 8), size: 8.5, bold: true);
  txt(
    c,
    'lift it: energy is stored; let go: it turns into speed',
    const Offset(160, 174),
    size: 8,
    color: AppColors.grey,
  );
}

void _pInertia(Canvas c, List<double> v, double j, double t) {
  final m = v[0], r = v[1];
  const o = Offset(110, 90);
  const torque = 1.0;
  final alpha = torque / math.max(j, 1e-6);
  // Spins up from rest with the same torque, then keeps turning at the speed it reached
  // (capped so it stays easy to watch). It keeps running until Pause.
  const wMax = 6.0;
  final t1 = math.min(3.0, wMax / alpha);
  final ang = t < t1 ? 0.5 * alpha * t * t : 0.5 * alpha * t1 * t1 + alpha * t1 * (t - t1);
  c.drawCircle(o, 72, Paint()..color = AppColors.inkSoft);
  final rpx = _cl(r / 0.5, 0.05, 1) * 64;
  final dir = Offset(math.cos(ang), math.sin(ang));
  line(c, o - dir * 68, o + dir * 68, cSteelDark, width: 4);
  // The two yellow weights are the mass m (half on each side): bigger mass, bigger weight.
  final ms = 4 + math.sqrt(_cl(m / 10, 0, 1)) * 13;
  for (final s in [1.0, -1.0]) {
    c.drawCircle(o + dir * rpx * s, ms, Paint()..color = AppColors.amber);
    c.drawCircle(
      o + dir * rpx * s,
      ms,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = AppColors.ink,
    );
  }
  c.drawCircle(o, 5, Paint()..color = AppColors.ink);
  // Labels that stay upright: the mass on the weight, and r from the centre to the weight.
  final w = o + dir * rpx;
  txt(c, '${fm(m / 2)} kg', w + Offset(0, -ms - 7), size: 8, bold: true, color: AppColors.amberText);
  final mid = o + dir * (rpx / 2) + Offset(-dir.dy, dir.dx) * 9;
  txt(c, 'r', mid, size: 9, bold: true, color: AppColors.blue);
  txt(c, 'yellow weights = mass m (half on each side)', const Offset(110, 172), size: 7.5, color: AppColors.grey, maxWidth: 200);
  txt(
    c,
    'J = ${fm(j)} kg·m²',
    const Offset(255, 40),
    size: 11,
    bold: true,
    color: AppColors.blue,
  );
  txt(
    c,
    'same torque 1 N·m',
    const Offset(255, 70),
    size: 8.5,
    color: AppColors.grey,
  );
  txt(
    c,
    'α = T ÷ J = ${fm(alpha)} rad/s²',
    const Offset(255, 86),
    size: 9,
    bold: true,
  );
  txt(
    c,
    'mass further out = slower to spin up',
    const Offset(255, 150),
    size: 8,
    color: AppColors.grey,
    maxWidth: 120,
  );
}

void _pGears(Canvas c, List<double> v, double i, double t) {
  final z1 = v[0].round().clamp(8, 120), z2 = v[1].round().clamp(8, 160);
  final mod = math.min(250 / (z1 + z2), 116 / math.max(z1, z2));
  final r1 = mod * z1 / 2, r2 = mod * z2 / 2;
  final c1 = Offset(160 - (r1 + r2) / 2, 88),
      c2 = Offset(160 + (r1 + r2) / 2, 88);
  final a1 = t * 1.2;
  final a2 = -a1 * z1 / z2 + math.pi / z2;
  gear(c, c1, r1, z1, a1, AppColors.amber, h: mod * 0.9);
  gear(c, c2, r2, z2, a2, cSteel, h: mod * 0.9);
  c.drawCircle(
    c1 + Offset(math.cos(a1), math.sin(a1)) * r1 * .55,
    3,
    Paint()..color = AppColors.red,
  );
  c.drawCircle(
    c2 + Offset(math.cos(a2), math.sin(a2)) * r2 * .55,
    3,
    Paint()..color = AppColors.red,
  );
  txt(
    c,
    'driver z₁ = $z1, 1440 rpm',
    Offset(c1.dx, 158),
    size: 8.5,
    bold: true,
    color: AppColors.amberDark,
  );
  txt(
    c,
    'driven z₂ = $z2, ${fm(1440 / i)} rpm',
    Offset(c2.dx, 172),
    size: 8.5,
    bold: true,
  );
  txt(
    c,
    'i = ${fm(i)}: output ${i >= 1 ? '${fm(i)}× slower, ${fm(i)}× more torque' : 'faster, less torque'}',
    const Offset(160, 12),
    size: 9,
    bold: true,
    color: AppColors.blue,
  );
}

void _pBeltSpeed(
  Canvas c,
  List<double> v,
  double sp,
  double t, {
  required String dSym,
}) {
  final d = v[0], n = v[1];
  // Kept small enough that the pulley never reaches the two text lines below it.
  final rp = 18 + _cl(d / 500, 0, 1) * 34;
  final c1 = Offset(30 + rp + 8, 80);
  const c2 = Offset(272, 80);
  final path = loopPath(c1, rp + 3, c2, 16 + 3);
  c.drawPath(
    path,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..color = const Color(0xFF2B2F33),
  );
  final pxs = _cl(sp, 0, 40) * 12 + 6;
  for (final mtr in path.computeMetrics()) {
    for (var dd = (t * pxs) % 16; dd < mtr.length; dd += 16) {
      final tg = mtr.getTangentForOffset(dd);
      if (tg != null)
        c.drawCircle(tg.position, 1.6, Paint()..color = AppColors.amber);
    }
  }
  _disc(c, c1, rp, t * pxs / (rp + 3), cSteel);
  _disc(c, c2, 16, t * pxs / 19, AppColors.inkSoft);
  arrow(
    c,
    c1 + Offset(-14, -rp - 3),
    c1 + Offset(26, -rp - 3),
    AppColors.red,
    width: 2.5,
  );
  txt(
    c,
    'v',
    c1 + Offset(32, -rp - 10),
    size: 10,
    bold: true,
    color: AppColors.red,
  );
  txt(
    c,
    '$dSym = ${fm(d)} mm,  n = ${fm(n)} rpm',
    const Offset(160, 156),
    size: 9,
    bold: true,
  );
  txt(
    c,
    'surface speed v = ${fm(sp)} m/s',
    const Offset(160, 172),
    size: 10,
    bold: true,
    color: AppColors.red,
  );
}

void _pCutting(Canvas c, List<double> v, double vc, double t) {
  final d = v[0], n = v[1];
  final r = 12 + _cl(d / 200, 0, 1) * 48;
  box(c, const Rect.fromLTWH(10, 40, 36, 100), fill: cSteelDark, radius: 4);
  txt(c, 'chuck', const Offset(28, 150), size: 8, color: AppColors.grey);
  box(
    c,
    Rect.fromLTWH(46, 90 - r, 190, 2 * r),
    fill: cSteel,
    stroke: AppColors.ink,
    radius: 2,
  );
  final ph = (t * _cl(n, 0, 3000) / 300) % 1;
  for (var k = 0; k < 8; k++) {
    final x = 50 + ((k + ph) / 8) * 180;
    line(
      c,
      Offset(x, 90 - r + 2),
      Offset(x - 6, 90 + r - 2),
      AppColors.muted,
      width: 1,
    );
  }
  final tool = Path()
    ..moveTo(190, 90 + r)
    ..lineTo(206, 90 + r + 30)
    ..lineTo(176, 90 + r + 30)
    ..close();
  c.drawPath(tool, Paint()..color = AppColors.amber);
  _turnArrow(c, Offset(46, 90), r + 10, -1.3, 1.3, AppColors.blue, width: 2);
  txt(
    c,
    'n = ${fm(n)} rpm',
    const Offset(130, 22),
    size: 9,
    bold: true,
    color: AppColors.blue,
  );
  txt(c, 'Ø${fm(d)}', Offset(140, 90), size: 10, bold: true);
  txt(
    c,
    'v = ${fm(vc)} m/min',
    const Offset(270, 60),
    size: 11,
    bold: true,
    color: AppColors.red,
  );
  txt(
    c,
    'speed of the surface past the tool tip',
    const Offset(270, 80),
    size: 8,
    color: AppColors.grey,
    maxWidth: 90,
  );
}

void _pMotion(
  Canvas c,
  List<double> v,
  double out,
  double t, {
  required bool distance,
}) {
  final u = v[0], a = v[1], tEnd = math.max(v[2], 0.5);
  double s(double x) => u * x + 0.5 * a * x * x;
  final total = math.max(s(tEnd), 0.01);
  final k = 260 / total;
  final tau = math.min(t % (tEnd + 1.2), tEnd);
  _ground(c, 120, x0: 20, x1: 300);
  for (var sec = 0; sec <= tEnd.floor(); sec++) {
    final x = 30 + s(sec.toDouble()) * k;
    line(c, Offset(x, 120), Offset(x, 128), AppColors.ink, width: 1);
    txt(c, '${sec}s', Offset(x, 136), size: 7, color: AppColors.grey);
  }
  final x = 30 + s(tau) * k;
  box(
    c,
    Rect.fromLTWH(x - 14, 102, 28, 14),
    fill: AppColors.amber,
    stroke: AppColors.ink,
    radius: 4,
  );
  c.drawCircle(Offset(x - 8, 118), 3.5, Paint()..color = AppColors.ink);
  c.drawCircle(Offset(x + 8, 118), 3.5, Paint()..color = AppColors.ink);
  txt(
    c,
    't = ${tau.toStringAsFixed(1)} s',
    const Offset(80, 30),
    size: 10,
    bold: true,
  );
  txt(
    c,
    'v = ${fm(u + a * tau)} m/s',
    const Offset(80, 48),
    size: 10,
    bold: true,
    color: AppColors.red,
  );
  txt(
    c,
    's = ${fm(s(tau))} m',
    const Offset(80, 66),
    size: 10,
    bold: true,
    color: AppColors.blue,
  );
  txt(
    c,
    distance
        ? 'marks get further apart: it covers more each second'
        : 'speed grows by a every second',
    const Offset(160, 160),
    size: 8.5,
    color: AppColors.grey,
  );
}

void _pSpring(Canvas c, List<double> v, double f, double t) {
  final k = v[0], x = v[1];
  final now = _wave(t, 3);
  _wall(c, 30, 60, 120);
  final xpx = _cl(x, 0, 50) * 2.4 * now;
  final end = 150 + xpx;
  spring(
    c,
    const Offset(30, 90),
    Offset(end, 90),
    coils: 8,
    amp: 9,
    color: AppColors.ink,
  );
  box(
    c,
    Rect.fromLTWH(end, 74, 30, 32),
    fill: AppColors.amber,
    stroke: AppColors.ink,
  );
  final fNow = k * x * now;
  final al = 6 + 50 * _cl(fNow / 2000, 0, 1);
  arrow(
    c,
    Offset(end + 32, 90),
    Offset(end + 32 + al, 90),
    AppColors.red,
    width: 3,
  );
  line(c, const Offset(150, 124), Offset(end, 124), AppColors.blue, width: 1.5);
  txt(
    c,
    'x = ${fm(x * now)} mm',
    Offset(150 + xpx / 2 + 20, 136),
    size: 9,
    bold: true,
    color: AppColors.blue,
  );
  txt(
    c,
    'F = k × x = ${fm(fNow)} N',
    const Offset(160, 30),
    size: 11,
    bold: true,
    color: AppColors.red,
  );
  txt(
    c,
    'twice the stretch = twice the force',
    const Offset(160, 168),
    size: 8.5,
    color: AppColors.grey,
  );
}

void _pCantilever(Canvas c, List<double> v, double d, double t) {
  final f = v[0], l = v[1];
  _wall(c, 30, 40, 130);
  final lpx = 60 + _cl(l / 1000, 0, 1) * 190;
  final dpx = _cl(d * 25, 1, 46) * (0.8 + 0.2 * _wave(t, 2.4));
  final top = <Offset>[], bot = <Offset>[];
  for (var k = 0; k <= 30; k++) {
    final x = lpx * k / 30;
    final y = dpx * (3 * lpx * x * x - x * x * x) / (2 * lpx * lpx * lpx);
    top.add(Offset(30 + x, 72 + y));
    bot.add(Offset(30 + x, 84 + y));
  }
  final p = Path()..moveTo(top.first.dx, top.first.dy);
  for (final q in top.skip(1)) {
    p.lineTo(q.dx, q.dy);
  }
  for (final q in bot.reversed) {
    p.lineTo(q.dx, q.dy);
  }
  c.drawPath(p..close(), Paint()..color = cSteel);
  c.drawPath(
    p,
    Paint()
      ..style = PaintingStyle.stroke
      ..color = AppColors.ink,
  );
  line(c, Offset(30, 78), Offset(30 + lpx, 78), AppColors.muted, width: 1);
  final tip = top.last;
  arrow(
    c,
    tip - const Offset(0, 36),
    tip - const Offset(0, 2),
    AppColors.red,
    width: 3,
  );
  txt(
    c,
    'F = ${fm(f)} N',
    tip - const Offset(0, 44),
    size: 9,
    bold: true,
    color: AppColors.red,
  );
  txt(
    c,
    'δ = ${fm(d)} mm',
    Offset(30 + lpx - 30, 84 + dpx + 16),
    size: 10,
    bold: true,
    color: AppColors.blue,
  );
  txt(c, 'L = ${fm(l)} mm', Offset(30 + lpx / 2, 150), size: 9, bold: true);
  txt(
    c,
    'steel E = 210 000 N/mm²; bend drawn bigger. Double L = 8× the sag',
    const Offset(160, 170),
    size: 8,
    color: AppColors.grey,
  );
}

void _pPascal(Canvas c, List<double> v, double f2, double t) {
  final f1 = v[0], a1 = v[1], a2 = v[2];
  final w1 = 10 + math.sqrt(a1) * 5, w2 = 10 + math.sqrt(a2) * 5;
  final d1 = 30 * _wave(t, 3.4), d2 = d1 * a1 / a2;
  const x1 = 70.0, x2 = 220.0, yb = 150.0;
  final y1 = 70 + d1, y2 = 70 - d2;
  box(
    c,
    Rect.fromLTWH(x1 - w1 / 2, y1, w1, yb - y1),
    fill: AppColors.blueSoft,
    radius: 0,
  );
  box(
    c,
    Rect.fromLTWH(x2 - w2 / 2, y2, w2, yb - y2),
    fill: AppColors.blueSoft,
    radius: 0,
  );
  box(
    c,
    Rect.fromLTWH(x1, yb - 14, x2 - x1, 14),
    fill: AppColors.blueSoft,
    radius: 0,
  );
  for (final (x, w) in [(x1, w1), (x2, w2)]) {
    line(
      c,
      Offset(x - w / 2, 30),
      Offset(x - w / 2, yb),
      AppColors.ink,
      width: 2,
    );
    line(
      c,
      Offset(x + w / 2, 30),
      Offset(x + w / 2, x == x1 ? yb - 14 : yb),
      AppColors.ink,
      width: 2,
    );
  }
  line(
    c,
    Offset(x1 - w1 / 2, yb),
    Offset(x2 + w2 / 2, yb),
    AppColors.ink,
    width: 2,
  );
  box(
    c,
    Rect.fromLTWH(x1 - w1 / 2 + 1, y1 - 8, w1 - 2, 8),
    fill: cSteelDark,
    radius: 1,
  );
  box(
    c,
    Rect.fromLTWH(x2 - w2 / 2 + 1, y2 - 8, w2 - 2, 8),
    fill: cSteelDark,
    radius: 1,
  );
  arrow(c, Offset(x1, y1 - 38), Offset(x1, y1 - 10), AppColors.red, width: 3);
  final l2 = 14 + 40 * _cl(f2 / (f1 * 20), 0, 1);
  arrow(
    c,
    Offset(x2, y2 - 10),
    Offset(x2, y2 - 10 - l2),
    AppColors.red,
    width: 3 + _cl(a2 / a1, 1, 4),
  );
  txt(
    c,
    'F₁ = ${fm(f1)} N',
    Offset(x1 + 44, y1 - 30),
    size: 9,
    bold: true,
    color: AppColors.red,
  );
  txt(
    c,
    'F₂ = ${fm(f2)} N',
    Offset(x2 + 56, y2 - 20),
    size: 10,
    bold: true,
    color: AppColors.red,
  );
  txt(
    c,
    'small piston moves far, big piston moves a little',
    const Offset(160, 168),
    size: 8.5,
    color: AppColors.grey,
  );
}

void _pScrew(Canvas c, double lead, double n, double t, String top) {
  final vmm = lead * n / 60;
  box(
    c,
    const Rect.fromLTWH(10, 72, 40, 36),
    fill: AppColors.blueSoft,
    stroke: AppColors.blue,
  );
  txt(
    c,
    'motor',
    const Offset(30, 90),
    size: 8,
    bold: true,
    color: AppColors.blueText,
  );
  line(c, const Offset(50, 90), const Offset(300, 90), cSteel, width: 12);
  final pitch = _cl(lead * 1.4, 6, 40);
  final ph = (t * n / 60 * 0.15) % 1;
  for (var x = 52 + ph * pitch; x < 298; x += pitch) {
    line(c, Offset(x, 84), Offset(x + pitch * .4, 96), cSteelDark, width: 1.2);
  }
  final span = 200.0;
  final pos = (t * _cl(vmm, 1, 400) * 0.35) % (2 * span);
  final x = 70 + (pos < span ? pos : 2 * span - pos);
  box(
    c,
    Rect.fromLTWH(x, 70, 34, 40),
    fill: AppColors.amber,
    stroke: AppColors.ink,
    radius: 3,
  );
  txt(c, 'nut', Offset(x + 17, 90), size: 8, bold: true);
  txt(
    c,
    top,
    const Offset(170, 30),
    size: 10,
    bold: true,
    color: AppColors.red,
  );
  txt(
    c,
    'one turn moves the nut by one lead (${fm(lead)} mm)',
    const Offset(170, 140),
    size: 8.5,
    color: AppColors.grey,
  );
}

void _pRa(Canvas c, List<double> v, double ra, double t) {
  final f = v[0], r = v[1];
  // Horizontal scale: px per mm. The profile height is tiny (µm), so it is stretched
  // vertically by [vex], chosen so the deepest valley stays inside the picture.
  const s = 220.0, yc = 92.0, x0 = 20.0, x1 = 300.0;
  final fpx = f * s, rpx = r * s;
  final half = math.min(fpx / 2, rpx);
  final rt = rpx - math.sqrt(math.max(rpx * rpx - half * half, 0)); // peak-to-valley, px
  final vex = rt <= 0 ? 1.0 : math.min(40 / rt, 60.0);
  double depth(double dx) => vex * (rt - (rpx - math.sqrt(math.max(rpx * rpx - dx * dx, 0))));
  final tx = x0 + 10 + ((t * 30 + 170) % (x1 - x0 - 30));
  // Machined surface left of the tool: one circular groove per revolution, peaks (cusps) between them.
  final path = Path()..moveTo(x0, 160);
  for (var x = x0; x <= tx; x += 0.5) {
    final k = ((x - tx) / fpx).round();
    final dx = math.min((x - (tx + k * fpx)).abs(), half);
    path.lineTo(x, yc + depth(dx));
  }
  path
    ..lineTo(tx, yc - 14)
    ..lineTo(x1, yc - 14)
    ..lineTo(x1, 160)
    ..close();
  c.drawPath(path, Paint()..color = cSteel);
  // Uncut stock ahead of the tool is a little darker.
  box(c, Rect.fromLTWH(tx, yc - 14, x1 - tx, 160 - yc + 14), fill: cSteelDark.withValues(alpha: .35), radius: 0);
  // Tool: rounded nose touching the bottom of the groove it is cutting.
  final bottom = yc + depth(0);
  final tool = Path()
    ..moveTo(tx - 9, bottom - 9)
    ..lineTo(tx - 4, bottom - 40)
    ..lineTo(tx + 22, bottom - 40)
    ..lineTo(tx + 9, bottom - 9)
    ..close();
  c.drawPath(tool, Paint()..color = AppColors.amber);
  c.drawCircle(Offset(tx, bottom - 9), 9, Paint()..color = AppColors.amber);
  // Peak-to-valley marker on the last finished groove.
  if (tx - x0 > fpx * 1.5) {
    final xm = tx - fpx;
    line(c, Offset(xm - fpx / 2, yc), Offset(xm + fpx / 2, yc), AppColors.red, width: 1);
    line(c, Offset(xm, yc), Offset(xm, yc + depth(0)), AppColors.red, width: 1);
  }
  txt(c, 'tool nose r = ${fm(r)} mm, feed f = ${fm(f)} mm/rev', const Offset(160, 16), size: 9, bold: true);
  txt(c, 'Ra ≈ ${fm(ra)} µm', const Offset(160, 34), size: 12, bold: true, color: AppColors.red);
  txt(
    c,
    'grooves drawn ${vex.round()}× taller than real. Less feed or bigger r = smoother',
    const Offset(160, 172),
    size: 8,
    color: AppColors.grey,
  );
}

void _pFall(Canvas c, List<double> v, double sp, double t) {
  final h = v[0];
  const yg = 160.0;
  final k = 130 / math.max(h, 0.5);
  final tf = math.sqrt(2 * h / 9.81);
  final tau = t % (tf * 2.5 + 0.8);
  final tt = math.min(tau / 2.5, tf); // shown 2.5× slower
  final y = yg - 8 - (h - 0.5 * 9.81 * tt * tt) * k;
  _ground(c, yg);
  c.drawCircle(Offset(110, y), 8, Paint()..color = AppColors.amber);
  line(c, Offset(76, yg), Offset(76, yg - h * k), AppColors.ink, width: 1);
  line(
    c,
    Offset(70, yg - h * k),
    Offset(82, yg - h * k),
    AppColors.ink,
    width: 1,
  );
  txt(c, 'h = ${fm(h)} m', Offset(44, yg - h * k / 2), size: 9, bold: true);
  txt(
    c,
    'v now = ${fm(9.81 * tt)} m/s',
    const Offset(240, 60),
    size: 10,
    bold: true,
    color: AppColors.red,
  );
  txt(
    c,
    'at the floor: ${fm(sp)} m/s',
    const Offset(240, 80),
    size: 9,
    color: AppColors.ink,
  );
  txt(
    c,
    'shown 2.5× slower',
    const Offset(240, 170),
    size: 8,
    color: AppColors.grey,
  );
}

void _pOmega(Canvas c, List<double> v, double w, double t) {
  final n = v[0];
  const o = Offset(110, 90);
  final ang = t * _cl(n, 0, 600) / 60 * 2 * math.pi * 0.25;
  _disc(c, o, 60, ang, AppColors.inkSoft);
  final arc = Path()
    ..moveTo(o.dx, o.dy)
    ..arcTo(Rect.fromCircle(center: o, radius: 60), ang - 1, 1, false)
    ..close();
  c.drawPath(arc, Paint()..color = AppColors.blue.withValues(alpha: .25));
  txt(
    c,
    '1 rad',
    o + Offset(math.cos(ang - .5), math.sin(ang - .5)) * 40,
    size: 8,
    bold: true,
    color: AppColors.blue,
  );
  txt(c, 'n = ${fm(n)} rpm', const Offset(250, 50), size: 10, bold: true);
  txt(
    c,
    'ω = ${fm(w)} rad/s',
    const Offset(250, 72),
    size: 12,
    bold: true,
    color: AppColors.blue,
  );
  txt(
    c,
    'one turn = 2π rad ≈ 6.28 rad',
    const Offset(250, 140),
    size: 8.5,
    color: AppColors.grey,
  );
  txt(
    c,
    'shown 4× slower',
    const Offset(250, 160),
    size: 8,
    color: AppColors.grey,
  );
}

// ----------------------------------------------------------------------------------------- the specs

FSpec _turnSpec(String formula, String out, String arm) => FSpec(
  formula: formula,
  inputs: [
    const FIn('F', 'force', 'N', 50, 5, 200),
    FIn(arm, 'distance from the axis', 'm', 0.3, 0.05, 1),
  ],
  out: out,
  outUnit: 'N·m',
  calc: (v) => v[0] * v[1],
  work: (v, r) => '$out = F × $arm = ${fm(v[0])} × ${fm(v[1])} = ${fm(r)} N·m',
  paint: _pTurn(outSym: out, armSym: arm),
  note: 'Push twice as far from the bolt and you get twice the turning effect for the same push.',
);

final List<(List<String>, FSpec Function())> _registry = [
  ...elecRegistry,
  (
    ['F=m×a'],
    () => FSpec(
      formula: 'F = m × a',
      inputs: const [
        FIn('m', 'mass', 'kg', 10, 1, 50),
        FIn('a', 'acceleration', 'm/s²', 2, 0.5, 10),
      ],
      out: 'F',
      outUnit: 'N',
      calc: (v) => v[0] * v[1],
      work: (v, r) => 'F = m × a = ${fm(v[0])} × ${fm(v[1])} = ${fm(r)} N',
      paint: _pNewton,
      note: 'A heavier block, or a faster speed-up, needs a bigger push.',
    ),
  ),
  (
    ['W=m×g'],
    () => FSpec(
      formula: 'W = m × g',
      inputs: const [
        FIn('m', 'mass', 'kg', 20, 1, 60),
        FIn('g', 'gravity', 'm/s²', 9.81, 1.62, 24.8),
      ],
      out: 'W',
      outUnit: 'N',
      calc: (v) => v[0] * v[1],
      work: (v, r) => 'W = m × g = ${fm(v[0])} × ${fm(v[1])} = ${fm(r)} N',
      paint: _pWeight,
      note: 'The mass is the same everywhere; the weight (the pull of gravity) changes with g. Slide g down to 1.62 to weigh it on the Moon.',
    ),
  ),
  (
    ['F(lift)=m×(g+a)'],
    () => FSpec(
      formula: 'F(lift) = m × (g + a)',
      inputs: const [
        FIn('m', 'mass', 'kg', 50, 5, 200),
        FIn('a', 'upward acceleration', 'm/s²', 1, 0.2, 5),
      ],
      out: 'F',
      outUnit: 'N',
      calc: (v) => v[0] * (9.81 + v[1]),
      work: (v, r) => 'F = m × (g + a) = ${fm(v[0])} × (9.81 + ${fm(v[1])}) = ${fm(r)} N',
      paint: _pLift,
      note: 'Red part of the bar only holds the load up; the blue part is the extra force that speeds it up.',
    ),
  ),
  (['T=F×r'], () => _turnSpec('T = F × r', 'T', 'r')),
  (['T=F×d'], () => _turnSpec('T = F × d', 'T', 'd')),
  (['M=F×d'], () => _turnSpec('M = F × d', 'M', 'd')),
  (['M=F×L'], () => _turnSpec('M = F × L', 'M', 'L')),
  (
    ['W=F×s'],
    () => FSpec(
      formula: 'W = F × s',
      inputs: const [
        FIn('F', 'force', 'N', 100, 10, 500),
        FIn('s', 'distance moved', 'm', 2, 0.5, 5),
      ],
      out: 'W',
      outUnit: 'J',
      calc: (v) => v[0] * v[1],
      work: (v, r) => 'W = F × s = ${fm(v[0])} × ${fm(v[1])} = ${fm(r)} J',
      paint: _pWork,
      note: 'Work is done only while the force moves the block; the bar grows as it moves.',
    ),
  ),
  (
    ['P=W÷t'],
    () => FSpec(
      formula: 'P = W ÷ t',
      inputs: const [
        FIn('W', 'work done', 'J', 1000, 100, 5000),
        FIn('t', 'time taken', 's', 4, 0.5, 20),
      ],
      out: 'P',
      outUnit: 'W',
      calc: (v) => v[0] / v[1],
      work: (v, r) => 'P = W ÷ t = ${fm(v[0])} ÷ ${fm(v[1])} = ${fm(r)} W',
      paint: _pPower,
      note: 'The same lift done in half the time needs twice the power.',
    ),
  ),
  (
    ['P=T×ω', 'P=T×n÷9550'],
    () => FSpec(
      formula: 'P = T × n ÷ 9550',
      inputs: const [
        FIn('T', 'torque', 'N·m', 10, 1, 100),
        FIn('n', 'speed', 'rpm', 1440, 100, 3000),
      ],
      out: 'P',
      outUnit: 'kW',
      calc: (v) => v[0] * v[1] / 9550,
      work: (v, r) =>
          'P = T × n ÷ 9550 = ${fm(v[0])} × ${fm(v[1])} ÷ 9550 = ${fm(r)} kW   (P = T × ω, with ω = 2π × n ÷ 60)',
      paint: (c, v, r, t) => _rotary(c, v[0], v[1], r, t),
      note: 'Power is turning force × turning speed: more torque or more rpm = more kW.',
    ),
  ),
  (
    ['T=9550×P÷n'],
    () => FSpec(
      formula: 'T = 9550 × P ÷ n',
      inputs: const [
        FIn('P', 'motor power', 'kW', 0.75, 0.1, 15),
        FIn('n', 'speed', 'rpm', 1440, 100, 3000),
      ],
      out: 'T',
      outUnit: 'N·m',
      calc: (v) => 9550 * v[0] / v[1],
      work: (v, r) =>
          'T = 9550 × P ÷ n = 9550 × ${fm(v[0])} ÷ ${fm(v[1])} = ${fm(r)} N·m',
      paint: (c, v, r, t) => _rotary(c, r, v[1], v[0], t),
      note: 'Same power at a lower speed gives more torque: that is why gearboxes slow motors down.',
    ),
  ),
  (
    ['σ=F÷A', 'τ=F÷A'],
    () => FSpec(
      formula: 'σ = F ÷ A',
      inputs: const [
        FIn('F', 'pulling force', 'N', 10000, 1000, 50000),
        FIn('A', 'cross-section area', 'mm²', 100, 10, 500),
      ],
      out: 'σ',
      outUnit: 'MPa',
      calc: (v) => v[0] / v[1],
      work: (v, r) =>
          'σ = F ÷ A = ${fm(v[0])} ÷ ${fm(v[1])} = ${fm(r)} N/mm² = ${fm(r)} MPa',
      paint: _pStress,
      note: 'The colour shows how hard the steel is working: green safe, red too much.',
    ),
  ),
  (
    ['ε=ΔL÷L'],
    () => FSpec(
      formula: 'ε = ΔL ÷ L',
      inputs: const [
        FIn('ΔL', 'stretch', 'mm', 0.5, 0.05, 5),
        FIn('L', 'original length', 'mm', 500, 100, 2000),
      ],
      out: 'ε',
      outUnit: '',
      calc: (v) => v[0] / v[1],
      work: (v, r) =>
          'ε = ΔL ÷ L = ${fm(v[0])} ÷ ${fm(v[1])} = ${fm(r)} (no unit)',
      paint: _pStrain,
      note:
          'Strain is the stretch per millimetre of length, so it has no unit.',
    ),
  ),
  (
    ['σ=E×ε'],
    () => FSpec(
      formula: 'σ = E × ε',
      inputs: const [
        FIn('E', "Young's modulus", 'GPa', 210, 70, 210),
        FIn('ε', 'strain', '×10⁻³', 1, 0.1, 2),
      ],
      out: 'σ',
      outUnit: 'MPa',
      calc: (v) => v[0] * v[1],
      work: (v, r) =>
          'σ = E × ε = ${fm(v[0] * 1000)} MPa × ${fm(v[1] / 1000)} = ${fm(r)} MPa',
      paint: (c, v, r, t) => _elastic(c, v[0], v[1], t),
      note: 'A stiffer material (bigger E, steeper line) needs more stress for the same stretch.',
    ),
  ),
  (
    ['E=σ÷ε'],
    () => FSpec(
      formula: 'E = σ ÷ ε',
      inputs: const [
        FIn('σ', 'stress', 'MPa', 210, 20, 420),
        FIn('ε', 'strain', '×10⁻³', 1, 0.1, 2),
      ],
      out: 'E',
      outUnit: 'GPa',
      calc: (v) => v[0] / v[1],
      work: (v, r) =>
          'E = σ ÷ ε = ${fm(v[0])} MPa ÷ ${fm(v[1] / 1000)} = ${fm(r * 1000)} MPa = ${fm(r)} GPa',
      paint: (c, v, r, t) => _elastic(c, r, v[1], t),
      note: 'E is the slope of the straight part of the stress–strain line.',
    ),
  ),
  (
    ['p=F÷A'],
    () => FSpec(
      formula: 'p = F ÷ A',
      inputs: const [
        FIn('F', 'force on the piston', 'N', 1000, 100, 10000),
        FIn('A', 'piston area', 'cm²', 10, 1, 100),
      ],
      out: 'p',
      outUnit: 'bar',
      calc: (v) => v[0] / v[1] / 10,
      work: (v, r) =>
          'p = F ÷ A = ${fm(v[0])} N ÷ ${fm(v[1])} cm² = ${fm(v[0] / v[1])} N/cm² = ${fm(r)} bar  (1 bar = 10 N/cm²)',
      paint: _pPressure,
      note: 'The same force on a smaller piston squeezes the fluid harder.',
    ),
  ),
  (
    ['F=p×π×D²÷4'],
    () => FSpec(
      formula: 'F = p × π × D² ÷ 4',
      inputs: const [
        FIn('p', 'air pressure', 'bar', 6, 1, 10),
        FIn('D', 'bore', 'mm', 32, 10, 100),
      ],
      out: 'F',
      outUnit: 'N',
      calc: (v) => v[0] * 0.1 * math.pi * v[1] * v[1] / 4,
      work: (v, r) =>
          'F = p × π × D² ÷ 4 = ${fm(v[0] * 0.1)} N/mm² × ${fm(math.pi * v[1] * v[1] / 4)} mm² = ${fm(r)} N  (6 bar = 0.6 N/mm²)',
      paint: _pCylinder,
      note: 'Double the bore and the force is four times bigger (area grows with D²).',
    ),
  ),
  (
    ['F=p×π×D²÷40'],
    () => FSpec(
      formula: 'F = p × π × D² ÷ 40',
      inputs: const [
        FIn('p', 'oil pressure', 'bar', 100, 10, 250),
        FIn('D', 'bore', 'mm', 50, 20, 160),
      ],
      out: 'F',
      outUnit: 'N',
      calc: (v) => v[0] * math.pi * v[1] * v[1] / 40,
      work: (v, r) =>
          'F = p × π × D² ÷ 40 = ${fm(v[0])} × π × ${fm(v[1])}² ÷ 40 = ${fm(r)} N  (÷ 40 = ÷ 4 for the area, ÷ 10 for bar → N/mm²)',
      paint: (c, v, r, t) => _pCylinder(c, v, r, t, fluid: 'oil', fScale: 100000),
      note: 'Hydraulic pressure is 15–30 times air pressure, so a small cylinder gives tonnes of force.',
    ),
  ),
  (
    ['F=p×π×(D²−d²)÷40', 'F=p×π×(D²-d²)÷40'],
    () => FSpec(
      formula: 'F = p × π × (D² − d²) ÷ 40',
      inputs: const [
        FIn('p', 'oil pressure', 'bar', 100, 10, 250),
        FIn('D', 'bore', 'mm', 50, 20, 160),
        FIn('d', 'rod diameter', 'mm', 28, 10, 100),
      ],
      out: 'F',
      outUnit: 'N',
      calc: (v) => v[0] * math.pi * (v[1] * v[1] - math.min(v[2], v[1] - 2) * math.min(v[2], v[1] - 2)) / 40,
      work: (v, r) =>
          'F = p × π × (D² − d²) ÷ 40 = ${fm(v[0])} × π × (${fm(v[1])}² − ${fm(v[2])}²) ÷ 40 = ${fm(r)} N',
      paint: (c, v, r, t) => _pCylinder(c, v, r, t,
          fluid: 'oil', fScale: 100000, areaText: 'ring area = π × (D² − d²) ÷ 4 = ${fm(math.pi * (v[1] * v[1] - v[2] * v[2]) / 4)} mm²'),
      note: 'Pulling, the oil pushes only on the ring around the rod, so the pull force is less than the push.',
    ),
  ),
  (
    ['v=Q÷(6×A)'],
    () => FSpec(
      formula: 'v = Q ÷ (6 × A)',
      inputs: const [
        FIn('Q', 'oil flow', 'L/min', 20, 2, 100),
        FIn('A', 'piston area', 'cm²', 20, 2, 80),
      ],
      out: 'v',
      outUnit: 'm/s',
      calc: (v) => v[0] / (6 * v[1]),
      work: (v, r) =>
          'v = Q ÷ (6 × A) = ${fm(v[0])} ÷ (6 × ${fm(v[1])}) = ${fm(r)} m/s  (= ${fm(r * 1000)} mm/s)',
      paint: (c, v, r, t) => _pFlow(c,
          area: v[1], speed: r / 0.5, t: t, flowText: 'Q = ${fm(v[0])} L/min', speedText: 'v = ${fm(r * 1000)} mm/s'),
      note: 'More flow fills the cylinder faster; a bigger piston needs more oil for the same stroke, so it moves slower.',
    ),
  ),
  (
    ['v≈Q÷A'],
    () => FSpec(
      formula: 'v ≈ Q ÷ A',
      inputs: const [
        FIn('Q', 'air flow at working pressure', 'L/min', 30, 2, 200),
        FIn('A', 'piston area', 'cm²', 8, 1, 80),
      ],
      out: 'v',
      outUnit: 'mm/s',
      calc: (v) => v[0] * 1000 / 60 / v[1] * 10,
      work: (v, r) =>
          'v ≈ Q ÷ A = (${fm(v[0])} × 1000 ÷ 60) cm³/s ÷ ${fm(v[1])} cm² = ${fm(r / 10)} cm/s = ${fm(r)} mm/s',
      paint: (c, v, r, t) => _pFlow(c,
          area: v[1], speed: r / 1000, t: t, fluid: 'air', flowText: 'Q = ${fm(v[0])} L/min', speedText: 'v ≈ ${fm(r)} mm/s'),
      note: 'Air compresses, so the real speed also depends on the load; flow control valves set it.',
    ),
  ),
  (
    ['P=p×Q÷(600×η)'],
    () => FSpec(
      formula: 'P = p × Q ÷ (600 × η)',
      inputs: const [
        FIn('p', 'pressure', 'bar', 100, 10, 250),
        FIn('Q', 'pump flow', 'L/min', 20, 2, 100),
        FIn('η', 'pump efficiency', '', 0.85, 0.5, 0.95),
      ],
      out: 'P',
      outUnit: 'kW',
      calc: (v) => v[0] * v[1] / (600 * v[2]),
      work: (v, r) =>
          'P = p × Q ÷ (600 × η) = ${fm(v[0])} × ${fm(v[1])} ÷ (600 × ${fm(v[2])}) = ${fm(r)} kW',
      paint: _pPump,
      note: 'Motor power grows with both pressure and flow; a less efficient pump needs a bigger motor.',
    ),
  ),
  (
    ['F=μ×N'],
    () => FSpec(
      formula: 'F = μ × N',
      inputs: const [
        FIn('μ', 'friction coefficient', '', 0.3, 0.05, 1),
        FIn('N', 'normal force (weight)', 'N', 100, 10, 500),
      ],
      out: 'F',
      outUnit: 'N',
      calc: (v) => v[0] * v[1],
      work: (v, r) =>
          'F = μ × N = ${fm(v[0])} × ${fm(v[1])} = ${fm(r)} N (most friction can give)',
      paint: _pFriction,
      note: 'Friction pushes back only as hard as you push, up to μ × N; above that the block slides.',
    ),
  ),
  (
    ['E(kinetic)=½×m×v²', 'E(k)=½×m×v²', 'KE=½×m×v²'],
    () => FSpec(
      formula: 'E = ½ × m × v²',
      inputs: const [
        FIn('m', 'mass', 'kg', 10, 1, 100),
        FIn('v', 'speed', 'm/s', 2, 0.5, 10),
      ],
      out: 'E',
      outUnit: 'J',
      calc: (v) => 0.5 * v[0] * v[1] * v[1],
      work: (v, r) =>
          'E = ½ × m × v² = 0.5 × ${fm(v[0])} × ${fm(v[1])}² = ${fm(r)} J',
      paint: _pKinetic,
      note: 'Speed counts squared: a stopper must absorb four times the energy at twice the speed.',
    ),
  ),
  (
    ['E(potential)=m×g×h', 'E(p)=m×g×h', 'PE=m×g×h'],
    () => FSpec(
      formula: 'E = m × g × h',
      inputs: const [
        FIn('m', 'mass', 'kg', 10, 1, 50),
        FIn('h', 'height', 'm', 2, 0.5, 10),
      ],
      out: 'E',
      outUnit: 'J',
      calc: (v) => v[0] * 9.81 * v[1],
      work: (v, r) =>
          'E = m × g × h = ${fm(v[0])} × 9.81 × ${fm(v[1])} = ${fm(r)} J',
      paint: _pPotential,
      note: 'Lifting stores energy; when the load drops, the same energy becomes speed.',
    ),
  ),
  (
    ['J=m×r²', 'J=Σm×r²', 'I=m×r²'],
    () => FSpec(
      formula: 'J = m × r²',
      inputs: const [
        FIn('m', 'mass', 'kg', 2, 0.5, 10),
        FIn('r', 'radius of the mass', 'm', 0.2, 0.05, 0.5),
      ],
      out: 'J',
      outUnit: 'kg·m²',
      calc: (v) => v[0] * v[1] * v[1],
      work: (v, r) =>
          'J = m × r² = ${fm(v[0])} × ${fm(v[1])}² = ${fm(r)} kg·m²',
      paint: _pInertia,
      note: 'Move the same mass twice as far out and it is four times harder to spin up and to stop.',
    ),
  ),
  (
    ['i=z₂÷z₁'],
    () => FSpec(
      formula: 'i = z₂ ÷ z₁',
      inputs: const [
        FIn('z₁', 'teeth on the driver', '', 17, 10, 40),
        FIn('z₂', 'teeth on the driven', '', 34, 10, 80),
      ],
      out: 'i',
      outUnit: '',
      calc: (v) => v[1].roundToDouble() / v[0].roundToDouble(),
      work: (v, r) =>
          'i = z₂ ÷ z₁ = ${fm(v[1].roundToDouble())} ÷ ${fm(v[0].roundToDouble())} = ${fm(r)}   →  n₂ = 1440 ÷ ${fm(r)} = ${fm(1440 / r)} rpm',
      paint: _pGears,
      note: 'Watch the red dots: the big gear turns once while the small one turns i times.',
    ),
  ),
  (
    ['v=π×D×n÷60000', 'v=π×d×n÷60000', 'v=π×D₁×n₁÷60000'],
    () => FSpec(
      formula: 'v = π × D × n ÷ 60 000',
      inputs: const [
        FIn('D', 'pulley diameter', 'mm', 100, 20, 500),
        FIn('n', 'speed', 'rpm', 1440, 50, 3000),
      ],
      out: 'v',
      outUnit: 'm/s',
      calc: (v) => math.pi * v[0] * v[1] / 60000,
      work: (v, r) =>
          'v = π × D × n ÷ 60 000 = 3.1416 × ${fm(v[0])} × ${fm(v[1])} ÷ 60 000 = ${fm(r)} m/s',
      paint: (c, v, r, t) => _pBeltSpeed(c, v, r, t, dSym: 'D'),
      note: 'Every point on the rim and on the belt moves at the same surface speed v.',
    ),
  ),
  (
    ['v=π×d×n÷1000', 'v(c)=π×d×n÷1000', 'V=π×D×N÷1000'],
    () => FSpec(
      formula: 'v = π × d × n ÷ 1000',
      inputs: const [
        FIn('d', 'job diameter', 'mm', 50, 5, 200),
        FIn('n', 'spindle speed', 'rpm', 800, 50, 3000),
      ],
      out: 'v',
      outUnit: 'm/min',
      calc: (v) => math.pi * v[0] * v[1] / 1000,
      work: (v, r) =>
          'v = π × d × n ÷ 1000 = 3.1416 × ${fm(v[0])} × ${fm(v[1])} ÷ 1000 = ${fm(r)} m/min',
      paint: _pCutting,
      note: 'A bigger job at the same rpm moves past the tool faster; pick rpm to keep v right for the material.',
    ),
  ),
  (
    ['v=ω×r'],
    () => FSpec(
      formula: 'v = ω × r',
      inputs: const [
        FIn('r', 'radius', 'mm', 50, 10, 250),
        FIn('n', 'speed', 'rpm', 300, 10, 3000),
      ],
      out: 'v',
      outUnit: 'm/s',
      calc: (v) => 2 * math.pi * v[1] / 60 * v[0] / 1000,
      work: (v, r) =>
          'ω = 2π × ${fm(v[1])} ÷ 60 = ${fm(2 * math.pi * v[1] / 60)} rad/s;  v = ω × r = ${fm(2 * math.pi * v[1] / 60)} × ${fm(v[0] / 1000)} m = ${fm(r)} m/s',
      paint: (c, v, r, t) => _pBeltSpeed(c, [v[0] * 2, v[1]], r, t, dSym: 'D'),
      note: 'Further from the centre, the same turning speed gives a faster surface.',
    ),
  ),
  (
    ['ω=2π×n÷60'],
    () => FSpec(
      formula: 'ω = 2π × n ÷ 60',
      inputs: const [FIn('n', 'speed', 'rpm', 60, 10, 3000)],
      out: 'ω',
      outUnit: 'rad/s',
      calc: (v) => 2 * math.pi * v[0] / 60,
      work: (v, r) =>
          'ω = 2π × n ÷ 60 = 6.283 × ${fm(v[0])} ÷ 60 = ${fm(r)} rad/s',
      paint: _pOmega,
      note: 'rpm counts turns per minute; ω counts radians per second.',
    ),
  ),
  (
    ['v=u+a×t'],
    () => FSpec(
      formula: 'v = u + a × t',
      inputs: const [
        FIn('u', 'start speed', 'm/s', 0, 0, 10),
        FIn('a', 'acceleration', 'm/s²', 2, 0.5, 5),
        FIn('t', 'time', 's', 3, 1, 10),
      ],
      out: 'v',
      outUnit: 'm/s',
      calc: (v) => v[0] + v[1] * v[2],
      work: (v, r) =>
          'v = u + a × t = ${fm(v[0])} + ${fm(v[1])} × ${fm(v[2])} = ${fm(r)} m/s',
      paint: (c, v, r, t) => _pMotion(c, v, r, t, distance: false),
    ),
  ),
  (
    ['s=u×t+½×a×t²', 's=½×a×t²'],
    () => FSpec(
      formula: 's = u × t + ½ × a × t²',
      inputs: const [
        FIn('u', 'start speed', 'm/s', 0, 0, 10),
        FIn('a', 'acceleration', 'm/s²', 2, 0.5, 5),
        FIn('t', 'time', 's', 3, 1, 10),
      ],
      out: 's',
      outUnit: 'm',
      calc: (v) => v[0] * v[2] + 0.5 * v[1] * v[2] * v[2],
      work: (v, r) =>
          's = u × t + ½ × a × t² = ${fm(v[0])} × ${fm(v[2])} + 0.5 × ${fm(v[1])} × ${fm(v[2])}² = ${fm(r)} m',
      paint: (c, v, r, t) => _pMotion(c, v, r, t, distance: true),
    ),
  ),
  (
    ['v=√(2×g×h)'],
    () => FSpec(
      formula: 'v = √(2 × g × h)',
      inputs: const [FIn('h', 'drop height', 'm', 0.5, 0.1, 5)],
      out: 'v',
      outUnit: 'm/s',
      calc: (v) => math.sqrt(2 * 9.81 * v[0]),
      work: (v, r) => 'v = √(2 × 9.81 × ${fm(v[0])}) = ${fm(r)} m/s',
      paint: _pFall,
      note: 'Four times the height only doubles the speed at the bottom.',
    ),
  ),
  (
    ['F=k×x'],
    () => FSpec(
      formula: 'F = k × x',
      inputs: const [
        FIn('k', 'spring rate', 'N/mm', 5, 1, 50),
        FIn('x', 'stretch', 'mm', 20, 1, 40),
      ],
      out: 'F',
      outUnit: 'N',
      calc: (v) => v[0] * v[1],
      work: (v, r) => 'F = k × x = ${fm(v[0])} × ${fm(v[1])} = ${fm(r)} N',
      paint: _pSpring,
    ),
  ),
  (
    ['δ=F×L³÷(3×E×I)'],
    () => FSpec(
      formula: 'δ = F × L³ ÷ (3 × E × I)',
      inputs: const [
        FIn('F', 'load at the end', 'N', 500, 50, 3000),
        FIn('L', 'length', 'mm', 500, 100, 1000),
        FIn('I', 'second moment of area', 'mm⁴', 200000, 20000, 2000000),
      ],
      out: 'δ',
      outUnit: 'mm',
      calc: (v) => v[0] * math.pow(v[1], 3) / (3 * 210000 * v[2]),
      work: (v, r) =>
          'δ = ${fm(v[0])} × ${fm(v[1])}³ ÷ (3 × 210 000 × ${fm(v[2])}) = ${fm(r)} mm',
      paint: _pCantilever,
      note:
          'Length counts cubed: a beam twice as long sags eight times as much.',
    ),
  ),
  (
    ['F₂=F₁×A₂÷A₁'],
    () => FSpec(
      formula: 'F₂ = F₁ × A₂ ÷ A₁',
      inputs: const [
        FIn('F₁', 'push on small piston', 'N', 100, 10, 500),
        FIn('A₁', 'small piston area', 'cm²', 5, 1, 20),
        FIn('A₂', 'big piston area', 'cm²', 50, 10, 200),
      ],
      out: 'F₂',
      outUnit: 'N',
      calc: (v) => v[0] * v[2] / v[1],
      work: (v, r) =>
          'F₂ = F₁ × A₂ ÷ A₁ = ${fm(v[0])} × ${fm(v[2])} ÷ ${fm(v[1])} = ${fm(r)} N',
      paint: _pPascal,
      note: 'The pressure is the same everywhere, so the bigger piston gets the bigger force.',
    ),
  ),
  (
    ['v=lead×n÷60', 'v=lead×n'],
    () => FSpec(
      formula: 'v = lead × n ÷ 60',
      inputs: const [
        FIn('lead', 'screw lead', 'mm', 10, 2, 40),
        FIn('n', 'speed', 'rpm', 600, 60, 3000),
      ],
      out: 'v',
      outUnit: 'mm/s',
      calc: (v) => v[0] * v[1] / 60,
      work: (v, r) =>
          'v = lead × n ÷ 60 = ${fm(v[0])} × ${fm(v[1])} ÷ 60 = ${fm(r)} mm/s',
      paint: (c, v, r, t) => _pScrew(c, v[0], v[1], t, 'v = ${fm(r)} mm/s'),
    ),
  ),
  (
    ['T=F×lead÷(2π×η)'],
    () => FSpec(
      formula: 'T = F × lead ÷ (2π × η)',
      inputs: const [
        FIn('F', 'axial force', 'N', 1000, 100, 10000),
        FIn('lead', 'screw lead', 'mm', 10, 2, 40),
        FIn('η', 'efficiency', '', 0.9, 0.3, 0.95),
      ],
      out: 'T',
      outUnit: 'N·m',
      calc: (v) => v[0] * v[1] / 1000 / (2 * math.pi * v[2]),
      work: (v, r) =>
          'T = ${fm(v[0])} × ${fm(v[1] / 1000)} m ÷ (2π × ${fm(v[2])}) = ${fm(r)} N·m',
      paint: (c, v, r, t) =>
          _pScrew(c, v[1], 300, t, 'T = ${fm(r)} N·m to push ${fm(v[0])} N'),
      note: 'A smaller lead needs less torque for the same force, but the nut moves slower.',
    ),
  ),
  (
    ['Ra≈f²÷(32×r)'],
    () => FSpec(
      formula: 'Ra ≈ f² ÷ (32 × r)',
      inputs: const [
        FIn('f', 'feed', 'mm/rev', 0.2, 0.05, 0.5),
        FIn('r', 'tool nose radius', 'mm', 0.8, 0.2, 1.6),
      ],
      out: 'Ra',
      outUnit: 'µm',
      calc: (v) => v[0] * v[0] / (32 * v[1]) * 1000,
      work: (v, r) =>
          'Ra ≈ f² ÷ (32 × r) = ${fm(v[0])}² ÷ (32 × ${fm(v[1])}) = ${fm(r / 1000)} mm = ${fm(r)} µm',
      paint: _pRa,
      note: 'Half the feed gives a surface four times smoother.',
      about: 'Ra is the surface roughness: how rough a machined surface is. Under a microscope every machined surface has tiny hills and valleys. '
          'Ra is their average height, in micrometres (µm; 1 µm = 0.001 mm). Smaller Ra = smoother surface.\n'
          'On a lathe the tool has a rounded tip (nose radius r) and moves along the job by the feed f every turn. '
          'It leaves small grooves, like the thread of a screw, one per turn. This formula estimates Ra from f and r: '
          'a bigger feed makes the grooves wider and deeper (rougher), a bigger nose radius makes them shallower (smoother).\n'
          'Typical values: Ra 3.2 µm normal machining, 1.6 µm for fits and seal faces, 0.8 µm for bearing seats.',
    ),
  ),
];

String _norm(String s) => s.replaceAll(RegExp(r'[\s  ]'), '');

/// The animation for a formula as written in the content (only the part before ' | ' is used), or null.
FSpec? formulaAnimFor(String expr) {
  final e = _norm(expr.split('|').first);
  for (final (keys, make) in _registry) {
    for (final k in keys) {
      if (e == k ||
          e.startsWith('$k=') ||
          e.startsWith('$k,') ||
          e.startsWith('$k('))
        return make();
    }
  }
  return null;
}

/// Opens the animation for [spec] in a bottom sheet.
Future<void> showFormulaAnim(BuildContext context, FSpec spec) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppColors.ground,
      // The keyboard pushes the sheet's content up, so the value being typed stays in view.
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
        child: FractionallySizedBox(
          heightFactor: 0.92,
          child: FormulaAnimView(spec),
        ),
      ),
    );

/// "See animation" button under a formula; nothing if the formula has no animation.
class SeeAnimationButton extends StatelessWidget {
  const SeeAnimationButton(this.expr, {super.key});
  final String expr;

  @override
  Widget build(BuildContext context) {
    final spec = formulaAnimFor(expr);
    if (spec == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: CoachMark(
        id: 'see_animation',
        title: tr('Watch the formula move'),
        text: tr('Tap See animation to watch this formula as a moving picture. Change the values and see the result change at once.'),
        onTap: () => showFormulaAnim(context, spec),
        child: OutlinedButton.icon(
        onPressed: () => showFormulaAnim(context, spec),
        icon: const Icon(Icons.play_circle_outline, size: 20),
        label: Text(tr('See animation')),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          backgroundColor: Colors.white,
          side: const BorderSide(color: AppColors.primary),
          visualDensity: VisualDensity.compact,
        ),
      ),
      ),
    );
  }
}

/// The animation, the inputs (slider + typed value) and the result.
class FormulaAnimView extends StatefulWidget {
  const FormulaAnimView(this.spec, {super.key, this.inline = false});
  final FSpec spec;

  /// Inside a page that already scrolls (Study more): a plain column, no own scrolling.
  final bool inline;

  @override
  State<FormulaAnimView> createState() => _FormulaAnimViewState();
}

class _FormulaAnimViewState extends AnimState<FormulaAnimView> {
  late final List<double> _v = [for (final i in widget.spec.inputs) i.def];
  late final List<TextEditingController> _text = [
    for (final i in widget.spec.inputs) TextEditingController(text: fm(i.def)),
  ];

  /// The values the picture was showing when Pause was pressed. While paused the picture stays
  /// exactly as it was; the result below still follows the sliders.
  List<double>? _frozen;

  /// False until the learner first changes a value; until then a hint floats over the picture.
  bool _touched = false;

  void _togglePause() => setState(() {
    paused = !paused;
    _frozen = paused ? [..._v] : null;
  });

  bool get _pictureBehind => _frozen != null && [for (var k = 0; k < _v.length; k++) _v[k] != _frozen![k]].any((x) => x);

  @override
  void dispose() {
    for (final c in _text) {
      c.dispose();
    }
    super.dispose();
  }

  void _reset() => setState(() {
    for (final (k, i) in widget.spec.inputs.indexed) {
      _v[k] = i.def;
      _text[k].text = fm(i.def);
    }
    if (paused) _frozen = [..._v];
    time = 0;
  });

  @override
  Widget build(BuildContext context) {
    final s = widget.spec;
    final r = s.calc(_v);
    final children = <Widget>[
      Center(
        child: MathText(
          s.formula,
          size: 24,
          fallbackStyle: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      if (s.about.isNotEmpty) ...[
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: AppColors.amberSoft, borderRadius: BorderRadius.circular(12)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(tr('What is this?'), style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.amberText)),
            const SizedBox(height: 4),
            Text(tr(s.about), style: const TextStyle(fontSize: 13.5, height: 1.45, color: AppColors.ink)),
          ]),
        ),
      ],
      const SizedBox(height: 12),
      ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: AspectRatio(
          aspectRatio: kW / kH,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CustomPaint(
                painter: _Painter((c) {
                  final pv = _frozen ?? _v;
                  s.paint(c, pv, _frozen == null ? r : s.calc(pv), time);
                }),
              ),
              if (!_touched)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 6 + 3 * math.sin(time * 4),
                  child: IgnorePointer(child: Center(child: _hint())),
                ),
            ],
          ),
        ),
      ),
      if (_pictureBehind) ...[
        const SizedBox(height: 6),
        Text(
          tr('Paused: the picture still shows the old values. Press Play to see the new ones.'),
          style: const TextStyle(fontSize: 12, color: AppColors.grey),
        ),
      ],
      const SizedBox(height: 12),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.primarySoft,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${s.out} = ${fm(r)} ${s.outUnit}',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.primaryDark,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              s.work(_v, r),
              style: const TextStyle(
                fontSize: 13.5,
                height: 1.4,
                fontFamily: mono,
              ),
            ),
          ],
        ),
      ),
      if (s.note.isNotEmpty) ...[
        const SizedBox(height: 10),
        Text(
          s.note,
          style: const TextStyle(
            fontSize: 13.5,
            height: 1.45,
            color: AppColors.ink,
          ),
        ),
      ],
      const SizedBox(height: 14),
      Text(
        tr('Change the values'),
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: AppColors.grey,
        ),
      ),
      const SizedBox(height: 4),
      for (final (k, i) in s.inputs.indexed) _input(k, i),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        children: [
          actionButton(
            paused ? tr('Play') : tr('Pause'),
            paused ? Icons.play_arrow : Icons.pause,
            _togglePause,
          ),
          actionButton(tr('Reset'), Icons.replay, _reset),
        ],
      ),
    ];
    if (widget.inline) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 28),
      children: children,
    );
  }

  Widget _input(int k, FIn i) {
    final sliderVal = _v[k].clamp(i.min, i.max).toDouble();
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: i.sym,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
                TextSpan(
                  text: '  ${i.name}${i.unit.isEmpty ? '' : ' (${i.unit})'}',
                  style: const TextStyle(color: AppColors.grey, fontSize: 13),
                ),
              ],
            ),
          ),
          Row(
            children: [
              Expanded(
                child: Slider(
                  value: sliderVal,
                  min: i.min,
                  max: i.max,
                  activeColor: AppColors.amber,
                  inactiveColor: AppColors.amberSoft,
                  thumbColor: AppColors.ink,
                  onChanged: (x) => setState(() {
                    _touched = true;
                    _v[k] = _snap(x, i);
                    _text[k].text = fm(_v[k]);
                  }),
                ),
              ),
              SizedBox(
                width: 110,
                child: TextField(
                  controller: _text[k],
                  scrollPadding: const EdgeInsets.only(bottom: 120),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    fontFamily: mono,
                    fontWeight: FontWeight.w700,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onChanged: (t) {
                    final x = double.tryParse(t.replaceAll(',', '.').trim());
                    if (x != null && x >= 0 && x <= i.max * 100)
                      setState(() {
                        _touched = true;
                        _v[k] = x;
                      });
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _hint() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: AppColors.ink.withValues(alpha: .82),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.touch_app_outlined, size: 16, color: Colors.white),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            tr('Change the values below to see the effect'),
            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );

  /// Round slider values to a sensible step for the range.
  static double _snap(double x, FIn i) {
    final span = i.max - i.min;
    final step = span > 2000
        ? 100.0
        : span > 200
        ? 10.0
        : span > 20
        ? 1.0
        : span > 2
        ? 0.1
        : span > 0.5
        ? 0.05
        : 0.01;
    return (x / step).round() * step;
  }
}

class _Painter extends CustomPainter {
  _Painter(this.fn);
  final void Function(Canvas c) fn;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);
    canvas.scale(size.width / kW);
    fn(canvas);
  }

  @override
  bool shouldRepaint(_Painter old) => true;
}

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'anim_kit.dart';

/// The three classic motor starters, live: press the buttons and watch the control circuit,
/// the contactors and the motor (speed, direction, current).
/// Keys: 'starter:dol', 'starter:reversing', 'starter:star-delta'.
enum StarterKind { dol, reversing, starDelta }

class StarterAnim extends StatefulWidget {
  const StarterAnim({super.key, this.kind = StarterKind.dol});
  final StarterKind kind;
  @override
  State<StarterAnim> createState() => _StarterAnimState();
}

/// One element on a rung: a contact (closed or open) or a coil (on or off).
class _El {
  const _El(this.label, this.closed, {this.coil = false, this.nc = false});
  final String label;
  final bool closed, coil, nc;
}

class _StarterAnimState extends AnimState<StarterAnim> {
  // Push buttons are momentary: a tap holds them "pressed" for a short moment.
  double _s1 = 0, _s2 = 0, _s0 = 0;
  bool ol = false;
  bool k1 = false, k2 = false, k3 = false;
  double timer = 0, setT = 4;
  double speed = 0; // -1 … 1 of rated speed (negative = reverse)
  double current = 0; // × rated current

  bool get s1 => _s1 > 0;
  bool get s2 => _s2 > 0;
  bool get s0 => _s0 > 0;

  StarterKind get kind => widget.kind;

  @override
  void tick(double dt) {
    _s1 = math.max(0, _s1 - dt);
    _s2 = math.max(0, _s2 - dt);
    _s0 = math.max(0, _s0 - dt);
    final chainOk = !ol && !s0; // F2 95-96 and S0 (both NC)
    switch (kind) {
      case StarterKind.dol:
        k1 = chainOk && (s1 || k1);
      case StarterKind.reversing:
        final n1 = chainOk && (s1 || k1) && !k2;
        final n2 = chainOk && (s2 || k2) && !k1;
        k1 = n1;
        k2 = n2 && !n1;
      case StarterKind.starDelta:
        k1 = chainOk && (s1 || k1);
        timer = k1 ? timer + dt : 0;
        // KT 15-16 (NC) keeps star on until the time is up; KT 15-18 (NO) then brings delta in
        // after a short dead time, so star and delta never overlap.
        k2 = k1 && timer < setT && !k3;
        k3 = k1 && timer >= setT + 0.08 && !k2;
    }
    // Motor: direction and voltage factor.
    double target = 0, volt = 0;
    if (kind == StarterKind.reversing) {
      if (k1) {
        target = 1;
        volt = 1;
      } else if (k2) {
        target = -1;
        volt = 1;
      }
    } else if (kind == StarterKind.starDelta) {
      if (k1 && k2) {
        target = .9; // star: lower torque, settles a bit lower under load
        volt = 1 / 3;
      } else if (k1 && k3) {
        target = 1;
        volt = 1;
      }
    } else if (k1) {
      target = 1;
      volt = 1;
    }
    final rate = volt == 0 ? 0.35 : (volt < 1 ? 0.25 : 0.7);
    speed = approach(speed, target, rate, dt);
    // Current: high while slip is large (6–7 × at standstill), about 1 × at speed; star = one third.
    final slip = volt == 0 ? 0.0 : (target.sign == speed.sign || speed == 0 ? (1 - speed.abs() / target.abs()).clamp(0.0, 1.0) : 1.0);
    final want = volt == 0 ? 0.0 : volt * (0.9 + 6 * slip);
    current = approach(current, want, 30, dt);
  }

  void _press(String b) => setState(() {
    if (b == 'S1') _s1 = .35;
    if (b == 'S2') _s2 = .35;
    if (b == 'S0') _s0 = .35;
  });

  String get _caption {
    if (ol) {
      return 'Overload tripped: F2 95-96 opened, the coil dropped out and the motor coasts to a stop. Reset the overload, then press START again.';
    }
    switch (kind) {
      case StarterKind.dol:
        if (!k1) return 'Press START (S1). The coil K1 pulls in, and K1 13-14 holds it on after you let go.';
        return speed < .95
            ? 'Starting: full voltage at once, so the motor draws ${current.toStringAsFixed(1)} × its rated current until it is up to speed.'
            : 'Running at rated speed and about 1 × rated current. K1 13-14 keeps the coil on. Press STOP (S0) to stop.';
      case StarterKind.reversing:
        if (!k1 && !k2) {
          return speed.abs() > .05
              ? 'Coasting down. Wait for the motor to stop before starting the other way.'
              : 'Press FORWARD (S1) or REVERSE (S2). K2 swaps L1 and L3, so the motor turns the other way.';
        }
        return k1
            ? 'Forward: K1 is on, and its NC contact 21-22 is open in the K2 line, so REVERSE cannot pull in K2. Press STOP first.'
            : 'Reverse: K2 is on, and its NC contact 21-22 blocks K1. The two contactors can never close together (that would short L1 and L3).';
      case StarterKind.starDelta:
        if (!k1) return 'Press START. K1 (main) and K2 (star) pull in, and the timer KT starts counting.';
        if (k2) {
          return 'Star: each winding gets 240 V (415 ÷ √3) instead of 415 V, so current and torque are one third. Timer ${timer.toStringAsFixed(1)} s of ${setT.round()} s.';
        }
        if (k3) return 'Delta: KT switched K2 off and K3 on. Full voltage on each winding, full torque. A small current peak at the change-over is normal.';
        return 'Change-over: star is off, delta is about to close (a short dead time so they never overlap).';
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimFrame(
      label: 'Motor starter animation',
      painter: _paint,
      caption: _caption,
      height: 200,
      controls: [
        actionButton(kind == StarterKind.reversing ? 'FORWARD (S1)' : 'START (S1)', Icons.play_arrow, () => _press('S1')),
        if (kind == StarterKind.reversing) actionButton('REVERSE (S2)', Icons.replay, () => _press('S2')),
        actionButton('STOP (S0)', Icons.stop, () => _press('S0')),
        choice(ol ? 'Overload tripped: reset' : 'Trip the overload', ol, () => setState(() => ol = !ol)),
        if (kind == StarterKind.starDelta)
          sliderRow('Star time', setT, 2, 10, (v) => setState(() => setT = v.roundToDouble()), '${setT.round()} s'),
      ],
    );
  }

  // ------------------------------------------------------------------ painting

  void _rung(Canvas c, double y, List<_El> els) {
    const x0 = 14.0, x1 = 186.0;
    final step = (x1 - x0) / els.length;
    var live = true;
    for (var i = 0; i < els.length; i++) {
      final e = els[i];
      final a = x0 + step * i, b = a + step;
      final m = (a + b) / 2;
      final col = live ? AppColors.blue : AppColors.muted;
      if (e.coil) {
        line(c, Offset(a, y), Offset(m - 9, y), col, width: 2);
        line(c, Offset(m + 9, y), Offset(b, y), AppColors.blue, width: 2);
        box(c, Rect.fromCenter(center: Offset(m, y), width: 18, height: 14), fill: e.closed ? AppColors.amber : Colors.white, stroke: AppColors.ink, radius: 2);
      } else {
        line(c, Offset(a, y), Offset(m - 7, y), col, width: 2);
        final after = live && e.closed;
        line(c, Offset(m + 7, y), Offset(b, y), after ? AppColors.blue : AppColors.muted, width: 2);
        // Contact: closed = straight bar, open = lifted bar.
        line(c, Offset(m - 7, y), Offset(m + 7, e.closed ? y : y - 7), e.closed ? AppColors.green : AppColors.red, width: 2.5);
        if (e.nc) line(c, Offset(m + 4, y - 8), Offset(m + 4, y + 2), AppColors.grey, width: 1);
      }
      txt(c, e.label, Offset(m, y + 13), size: 7.5, bold: e.coil, color: AppColors.grey);
      if (!e.coil) live = live && e.closed;
    }
    if (live) {
      flow(c, [Offset(x0, y), Offset(x1, y)], time, color: AppColors.amber, speed: 30, gap: 12, r: 2);
    }
  }

  void _paint(Canvas c) {
    // Rails
    line(c, const Offset(14, 14), const Offset(14, 190), AppColors.red, width: 2);
    line(c, const Offset(186, 14), const Offset(186, 190), AppColors.blue, width: 2);
    txt(c, '+24 V', const Offset(30, 8), size: 7.5, color: AppColors.red);
    txt(c, '0 V', const Offset(176, 8), size: 7.5, color: AppColors.blue);
    final f2 = _El('F2 95-96', !ol, nc: true);
    final s0e = _El('S0', !s0, nc: true);
    switch (kind) {
      case StarterKind.dol:
        _rung(c, 50, [f2, s0e, _El('S1 / K1 13-14', s1 || k1), _El('K1', k1, coil: true)]);
        txt(c, 'S1 and K1 13-14 are in parallel (self-holding)', const Offset(100, 90), size: 7.5, color: AppColors.grey);
      case StarterKind.reversing:
        _rung(c, 45, [f2, s0e, _El('S1 / K1', s1 || k1), _El('K2 21-22', !k2, nc: true), _El('K1 fwd', k1, coil: true)]);
        // Second rung shares F2 and S0: draw them as one chain.
        _rung(c, 105, [f2, s0e, _El('S2 / K2', s2 || k2), _El('K1 21-22', !k1, nc: true), _El('K2 rev', k2, coil: true)]);
        txt(c, 'each NC contact blocks the other contactor', const Offset(100, 140), size: 7.5, color: AppColors.grey);
      case StarterKind.starDelta:
        _rung(c, 36, [f2, s0e, _El('S1 / K1', s1 || k1), _El('K1 main', k1, coil: true)]);
        _rung(c, 82, [_El('K1', k1), _El('KT 15-16', k1 && timer < setT, nc: true), _El('K3 21-22', !k3, nc: true), _El('K2 star', k2, coil: true)]);
        _rung(c, 128, [_El('K1', k1), _El('KT 15-18', k1 && timer >= setT), _El('K2 21-22', !k2, nc: true), _El('K3 delta', k3, coil: true)]);
        if (k1) {
          final frac = (timer / setT).clamp(0.0, 1.0);
          box(c, const Rect.fromLTWH(30, 160, 140, 8), fill: AppColors.inkSoft, radius: 4);
          box(c, Rect.fromLTWH(30, 160, 140 * frac, 8), fill: AppColors.violet, radius: 4);
          txt(c, 'KT ${timer.clamp(0, setT).toStringAsFixed(1)} s', const Offset(100, 178), size: 8, color: AppColors.violet);
        }
    }
    // Motor and meters on the right.
    final ang = time * speed * 9;
    motor(c, const Offset(252, 62), 30, ang);
    if (speed.abs() > .02) {
      final dir = speed > 0 ? 'forward ↻' : 'reverse ↺';
      txt(c, dir, const Offset(252, 102), size: 9, bold: true, color: AppColors.blue);
    }
    txt(c, 'speed ${(speed.abs() * 100).round()} %', const Offset(252, 118), size: 9, color: AppColors.grey);
    // Current bar (0–7 × rated)
    final frac = (current / 7).clamp(0.0, 1.0);
    box(c, const Rect.fromLTWH(206, 134, 96, 10), fill: AppColors.inkSoft, radius: 5);
    box(c, Rect.fromLTWH(206, 134, 96 * frac, 10), fill: current > 2 ? AppColors.red : AppColors.green, radius: 5);
    txt(c, 'current ${current.toStringAsFixed(1)} × rated', const Offset(254, 156), size: 9, bold: true, color: current > 2 ? AppColors.red : AppColors.green);
    if (kind == StarterKind.starDelta && k1) {
      txt(c, k2 ? 'STAR (Y)' : (k3 ? 'DELTA (Δ)' : '— change-over —'), const Offset(254, 176), size: 10, bold: true, color: AppColors.violet);
    }
  }
}

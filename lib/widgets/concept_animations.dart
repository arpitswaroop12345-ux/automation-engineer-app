import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'anim_kit.dart';
import 'mech_animations.dart' show arrow, cSteel, cSteelDark;

/// Animations for the concept lessons (basic electrical, basic mechanics, mechanical design).

String _n(double v, [int d = 1]) => v.toStringAsFixed(d);

// ===========================================================================
// Ohm's law
// ===========================================================================

class OhmAnim extends StatefulWidget {
  const OhmAnim({super.key});
  @override
  State<OhmAnim> createState() => _OhmAnimState();
}

class _OhmAnimState extends AnimState<OhmAnim> {
  double v = 12, r = 24;
  double get i => v / r;

  @override
  Widget build(BuildContext context) => AnimFrame(
    label: 'Ohm\'s law animation',
    painter: _paint,
    caption:
        'Voltage is the push, resistance is how narrow the pipe is, current is how much flows. '
        'I = V ÷ R = ${_n(v, 0)} ÷ ${_n(r, 0)} = ${_n(i, 2)} A. More push → more current. More resistance → less current.',
    controls: [
      sliderRow(
        'Voltage',
        v,
        1,
        24,
        (x) => setState(() => v = x),
        '${_n(v, 0)} V',
      ),
      sliderRow(
        'Resistance',
        r,
        4,
        100,
        (x) => setState(() => r = x),
        '${_n(r, 0)} Ω',
      ),
    ],
  );

  void _paint(Canvas c) {
    const loop = [
      Offset(60, 40),
      Offset(260, 40),
      Offset(260, 140),
      Offset(60, 140),
      Offset(60, 40),
    ];
    poly(c, loop, AppColors.ink, width: 2.5);
    flow(c, loop, time, speed: 20 + i * 60, r: 2.4);
    // Battery
    box(
      c,
      const Rect.fromLTWH(44, 70, 32, 40),
      fill: AppColors.amberSoft,
      stroke: AppColors.ink,
    );
    txt(c, '${_n(v, 0)} V', const Offset(60, 90), size: 10, bold: true);
    // Resistor (gets narrower as R rises)
    final h = 22 - (r - 4) / 96 * 14;
    box(
      c,
      Rect.fromCenter(center: const Offset(160, 40), width: 70, height: h),
      fill: const Color(0xFFD9A066),
      stroke: AppColors.ink,
      radius: 3,
    );
    txt(c, '${_n(r, 0)} Ω', const Offset(160, 22), size: 10, bold: true);
    // Lamp brightness from power
    final p = v * i;
    lamp(
      c,
      const Offset(260, 90),
      14,
      AppColors.amber.withValues(alpha: (.25 + p / 20).clamp(.25, 1)),
      p > .5,
    );
    // Ammeter
    box(
      c,
      const Rect.fromLTWH(130, 124, 60, 32),
      fill: AppColors.ink,
      radius: 6,
    );
    txt(
      c,
      '${_n(i, 2)} A',
      const Offset(160, 140),
      size: 12,
      bold: true,
      color: AppColors.amber,
      fixed: true,
    );
  }
}

// ===========================================================================
// Power: P = V × I, energy = P × t
// ===========================================================================

class PowerAnim extends StatefulWidget {
  const PowerAnim({super.key});
  @override
  State<PowerAnim> createState() => _PowerAnimState();
}

class _PowerAnimState extends AnimState<PowerAnim> {
  int dev = 1;
  static const _names = ['LED bulb', 'Ceiling fan', 'Room heater'];
  static const _watts = [9.0, 60.0, 2000.0];
  double disk = 0;

  @override
  void tick(double dt) => disk += dt * (.4 + _watts[dev] / 300);

  @override
  Widget build(BuildContext context) {
    final p = _watts[dev];
    final i = p / 230;
    return AnimFrame(
      label: 'Electrical power animation',
      painter: _paint,
      caption:
          '${_names[dev]}: P = ${_n(p, 0)} W at 230 V → I = P ÷ V = ${_n(i, 2)} A. '
          'In 10 hours it uses ${_n(p * 10 / 1000, 2)} kWh (units on your electricity bill).',
      controls: [
        for (var k = 0; k < 3; k++)
          choice(_names[k], dev == k, () => setState(() => dev = k)),
      ],
    );
  }

  void _paint(Canvas c) {
    final p = _watts[dev];
    // Energy meter with spinning disc
    box(
      c,
      const Rect.fromLTWH(20, 30, 100, 120),
      fill: AppColors.inkSoft,
      stroke: AppColors.ink,
      radius: 10,
    );
    txt(c, 'Energy meter', const Offset(70, 44), size: 9, bold: true);
    c.drawOval(const Rect.fromLTWH(34, 70, 72, 22), Paint()..color = cSteel);
    final mx = 70 + 32 * math.sin(disk * 2 * math.pi);
    line(c, Offset(mx, 72), Offset(mx, 90), AppColors.red, width: 3);
    txt(
      c,
      'faster = more power',
      const Offset(70, 118),
      size: 8,
      color: AppColors.grey,
    );
    poly(c, const [Offset(120, 80), Offset(190, 80)], cBrown, width: 3);
    poly(c, const [Offset(120, 110), Offset(190, 110)], cBlueWire, width: 3);
    flow(c, const [Offset(120, 80), Offset(190, 80)], time, speed: 20 + p / 20);
    // Device
    const d = Offset(245, 95);
    if (dev == 0) {
      lamp(c, d, 18, AppColors.amber, true);
    } else if (dev == 1) {
      for (var k = 0; k < 3; k++) {
        final a = time * 6 + k * 2 * math.pi / 3;
        line(
          c,
          d,
          d + Offset(math.cos(a), math.sin(a)) * 40,
          AppColors.blue,
          width: 8,
        );
      }
      c.drawCircle(d, 8, Paint()..color = AppColors.ink);
    } else {
      box(
        c,
        Rect.fromCenter(center: d, width: 90, height: 60),
        fill: AppColors.ink,
        radius: 8,
      );
      for (var k = 0; k < 4; k++) {
        line(
          c,
          Offset(210, 75.0 + k * 13),
          Offset(280, 75.0 + k * 13),
          cHot.withValues(alpha: .6 + .4 * math.sin(time * 4 + k)),
          width: 4,
        );
      }
    }
    txt(
      c,
      '${_n(p, 0)} W',
      const Offset(245, 160),
      size: 13,
      bold: true,
      color: AppColors.amberDark,
    );
  }
}

// ===========================================================================
// Series and parallel
// ===========================================================================

class SeriesParallelAnim extends StatefulWidget {
  const SeriesParallelAnim({super.key, this.parallel = false});
  final bool parallel;
  @override
  State<SeriesParallelAnim> createState() => _SeriesParallelAnimState();
}

class _SeriesParallelAnimState extends AnimState<SeriesParallelAnim> {
  late bool parallel = widget.parallel;
  bool removed = false;

  @override
  Widget build(BuildContext context) {
    final caption = parallel
        ? (removed
              ? 'Parallel: take one lamp out and the other stays ON — each has its own path. That is how house wiring is done.'
              : 'Parallel: each lamp gets the full 230 V, so both are bright. Total current = sum of the branch currents.')
        : (removed
              ? 'Series: take one lamp out and the loop is broken — everything goes OFF (like old festival lights).'
              : 'Series: the same current flows through both lamps and the voltage is shared, so each is dimmer. R total = R1 + R2.');
    return AnimFrame(
      label: 'Series and parallel animation',
      painter: _paint,
      caption: caption,
      controls: [
        choice('Series', !parallel, () => setState(() => parallel = false)),
        choice('Parallel', parallel, () => setState(() => parallel = true)),
        actionButton(
          removed ? 'Put lamp back' : 'Remove a lamp',
          Icons.lightbulb_outline,
          () => setState(() => removed = !removed),
        ),
      ],
    );
  }

  void _paint(Canvas c) {
    box(
      c,
      const Rect.fromLTWH(20, 70, 34, 40),
      fill: AppColors.amberSoft,
      stroke: AppColors.ink,
    );
    txt(c, '230 V', const Offset(37, 90), size: 8, bold: true);
    if (!parallel) {
      const loop = [
        Offset(37, 70),
        Offset(37, 30),
        Offset(290, 30),
        Offset(290, 150),
        Offset(37, 150),
        Offset(37, 110),
      ];
      poly(c, loop, AppColors.ink, width: 2.5);
      final on = !removed;
      if (on) flow(c, loop, time, speed: 25);
      lamp(
        c,
        const Offset(130, 30),
        14,
        AppColors.amber.withValues(alpha: .45),
        on,
        label: 'L1',
      );
      if (!removed) {
        lamp(
          c,
          const Offset(220, 30),
          14,
          AppColors.amber.withValues(alpha: .45),
          on,
          label: 'L2',
        );
      } else {
        txt(
          c,
          'gap!',
          const Offset(220, 18),
          size: 10,
          bold: true,
          color: AppColors.red,
        );
        box(
          c,
          const Rect.fromLTWH(205, 24, 30, 12),
          fill: Colors.white,
          radius: 0,
        );
      }
    } else {
      const top = [Offset(37, 70), Offset(37, 30), Offset(250, 30)];
      const bot = [Offset(37, 110), Offset(37, 150), Offset(250, 150)];
      poly(c, top, AppColors.ink, width: 2.5);
      poly(c, bot, AppColors.ink, width: 2.5);
      for (final x in const [150.0, 250.0]) {
        poly(c, [Offset(x, 30), Offset(x, 150)], AppColors.ink, width: 2.5);
      }
      flow(
        c,
        const [
          Offset(37, 70),
          Offset(37, 30),
          Offset(150, 30),
          Offset(150, 150),
          Offset(37, 150),
          Offset(37, 110),
        ],
        time,
        speed: 30,
      );
      lamp(c, const Offset(150, 90), 14, AppColors.amber, true);
      txt(c, 'L1', const Offset(178, 90), size: 9, bold: true);
      if (!removed) {
        flow(
          c,
          const [
            Offset(150, 30),
            Offset(250, 30),
            Offset(250, 150),
            Offset(150, 150),
          ],
          time,
          speed: 30,
        );
        lamp(c, const Offset(250, 90), 14, AppColors.amber, true);
        txt(c, 'L2', const Offset(278, 90), size: 9, bold: true);
      } else {
        box(
          c,
          const Rect.fromLTWH(240, 75, 20, 30),
          fill: Colors.white,
          radius: 0,
        );
        txt(
          c,
          'removed',
          const Offset(250, 90),
          size: 8,
          color: AppColors.grey,
        );
      }
    }
  }
}

// ===========================================================================
// AC and DC
// ===========================================================================

class AcDcAnim extends StatefulWidget {
  const AcDcAnim({super.key, this.ac = true});
  final bool ac;
  @override
  State<AcDcAnim> createState() => _AcDcAnimState();
}

class _AcDcAnimState extends AnimState<AcDcAnim> {
  late bool ac = widget.ac;

  @override
  Widget build(BuildContext context) => AnimFrame(
    label: 'AC and DC animation',
    painter: _paint,
    caption: ac
        ? 'AC (alternating current): the push changes direction 50 times a second in India (50 Hz). Mains sockets and motors use AC.'
        : 'DC (direct current): the push is always the same way. Batteries, PLCs, sensors and the 24 V control supply use DC.',
    controls: [
      choice('AC 230 V 50 Hz', ac, () => setState(() => ac = true)),
      choice('DC 24 V', !ac, () => setState(() => ac = false)),
    ],
  );

  void _paint(Canvas c) {
    // Wire with charges moving
    line(c, const Offset(20, 50), const Offset(300, 50), cBrown, width: 6);
    final shift = ac
        ? 18 * math.sin(time * 2 * math.pi * .6)
        : (time * 30) % 20;
    for (var x = 20.0; x < 300; x += 20) {
      c.drawCircle(Offset(x + shift, 50), 3, Paint()..color = AppColors.amber);
    }
    txt(
      c,
      ac ? 'charges move back and forth' : 'charges move one way',
      const Offset(160, 28),
      size: 10,
      bold: true,
    );
    // Graph
    const g = Rect.fromLTWH(30, 80, 260, 80);
    box(c, g, stroke: AppColors.line, radius: 4);
    wave(
      c,
      g.deflate(6),
      3,
      time * 3,
      ac ? AppColors.blue : AppColors.green,
      dc: !ac,
      dcLevel: .7,
    );
    txt(c, 'voltage', const Offset(55, 90), size: 8, color: AppColors.grey);
    txt(c, 'time →', const Offset(270, 152), size: 8, color: AppColors.grey);
  }
}

// ===========================================================================
// Three phase
// ===========================================================================

class ThreePhaseAnim extends StatefulWidget {
  const ThreePhaseAnim({super.key});
  @override
  State<ThreePhaseAnim> createState() => _ThreePhaseAnimState();
}

class _ThreePhaseAnimState extends AnimState<ThreePhaseAnim> {
  @override
  Widget build(BuildContext context) => AnimFrame(
    label: 'Three phase animation',
    painter: _paint,
    caption:
        'Three AC waves L1, L2, L3, each 120° behind the last, like three people pedalling a bicycle in turn. '
        'Phase to phase 415 V, phase to neutral 230 V. Motors get a smooth, rotating push.',
  );

  void _paint(Canvas c) {
    const colors = [cBrown, AppColors.ink, cSteelDark];
    const labels = ['L1', 'L2', 'L3'];
    const ctr = Offset(60, 90);
    c.drawCircle(
      ctr,
      44,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = AppColors.line,
    );
    final a = time * 1.5;
    for (var k = 0; k < 3; k++) {
      final ang = a - k * 2 * math.pi / 3;
      final tip = ctr + Offset(math.cos(ang), -math.sin(ang)) * 42;
      arrow(c, ctr, tip, colors[k]);
      txt(
        c,
        labels[k],
        ctr + Offset(math.cos(ang), -math.sin(ang)) * 54,
        size: 9,
        bold: true,
        color: colors[k],
      );
    }
    const g = Rect.fromLTWH(120, 40, 190, 100);
    for (var k = 0; k < 3; k++) {
      final pts = <Offset>[];
      for (var i = 0; i <= 60; i++) {
        final x = g.left + g.width * i / 60;
        pts.add(
          Offset(
            x,
            g.center.dy -
                44 * math.sin(a - k * 2 * math.pi / 3 - i / 60 * 4 * math.pi),
          ),
        );
      }
      poly(c, pts, colors[k], width: 2);
    }
    line(
      c,
      Offset(g.left, g.center.dy),
      Offset(g.right, g.center.dy),
      AppColors.line,
      width: 1,
    );
    line(
      c,
      Offset(g.left, g.top),
      Offset(g.left, g.bottom),
      AppColors.amber,
      width: 1.5,
    );
  }
}

// ===========================================================================
// Force, mass, friction: F = m × a
// ===========================================================================

class ForceAnim extends StatefulWidget {
  const ForceAnim({super.key});
  @override
  State<ForceAnim> createState() => _ForceAnimState();
}

class _ForceAnimState extends AnimState<ForceAnim> {
  double push = 50, x = 30, v = 0;
  static const m = 10.0, mu = .3, xStart = 30.0, xEnd = kW - 70;
  double get fr => mu * m * 9.81;

  /// The box has reached the end of the floor and waits for Reset.
  bool get atEnd => x >= xEnd;

  @override
  void tick(double dt) {
    if (atEnd) return;
    final net = push > fr || v > 0 ? push - fr : 0;
    v = math.max(0, v + net / m * dt);
    x = math.min(xEnd, x + v * dt * 12);
    if (atEnd) v = 0;
  }

  void _reset() => setState(() {
    x = xStart;
    v = 0;
  });

  /// Friction acting now: while the box is held it matches the push (up to its maximum μ·m·g).
  double get frNow => v > 0 ? fr : math.min(push, fr);

  @override
  Widget build(BuildContext context) {
    final net = math.max(0, push - fr);
    return AnimFrame(
      label: 'Force and friction animation',
      painter: _paint,
      caption: atEnd
          ? 'The box reached the end of the floor. Press Reset to put it back and try another push.'
          : paused
          ? 'Paused. Read the values, then press Play to continue.'
          : push <= fr && v == 0
          ? 'Push ${_n(push, 0)} N is not more than the maximum friction ${_n(fr, 0)} N (μ × m × g = 0.3 × 10 kg × 9.81). '
                'Friction pushes back with the same ${_n(push, 0)} N, so the 10 kg box stays still.'
          : 'Push ${_n(push, 0)} N is more than friction ${_n(fr, 0)} N. Net force ${_n(net.toDouble(), 0)} N → '
                'acceleration a = F ÷ m = ${_n(net / m, 2)} m/s². Speed ${_n(v, 2)} m/s.',
      controls: [
        sliderRow(
          'Push',
          push,
          0,
          80,
          (x) => setState(() => push = x),
          '${_n(push, 0)} N',
        ),
        actionButton(
          paused ? 'Play' : 'Pause',
          paused ? Icons.play_arrow : Icons.pause,
          () => setState(() => paused = !paused),
        ),
        actionButton('Reset', Icons.replay, _reset),
      ],
    );
  }

  void _paint(Canvas c) {
    box(
      c,
      const Rect.fromLTWH(0, 130, kW, 50),
      fill: AppColors.inkSoft,
      radius: 0,
    );
    for (var k = 0.0; k < kW; k += 14) {
      line(c, Offset(k, 130), Offset(k - 8, 140), AppColors.muted, width: 1);
    }
    final b = Rect.fromLTWH(x, 80, 60, 50);
    box(
      c,
      b,
      fill: const Color(0xFFD9A066),
      stroke: const Color(0xFF8B5A2B),
      radius: 4,
    );
    txt(c, '10 kg', b.center, size: 11, bold: true);
    final wins = push > fr || v > 0;
    final pushCol = wins ? AppColors.green : AppColors.red;
    if (push > 0)
      arrow(
        c,
        Offset(b.left - 10 - push * .6, 105),
        Offset(b.left - 4, 105),
        pushCol,
        width: 3,
      );
    txt(
      c,
      'Push ${_n(push, 0)} N',
      Offset(b.left - 34, 86),
      size: 9,
      bold: true,
      color: pushCol,
    );
    if (frNow > 0)
      arrow(
        c,
        Offset(b.right - 10, 136),
        Offset(b.right - 10 - frNow * .6, 136),
        AppColors.blue,
        width: 2.5,
      );
    txt(
      c,
      'Friction ${_n(frNow, 0)} N',
      Offset(b.right - 22, 152),
      size: 9,
      bold: true,
      color: AppColors.blue,
    );

    // Push against the maximum friction, side by side: red while friction holds, green once the push is bigger.
    const x0 = 12.0, w = 150.0;
    final scale = w / 80;
    txt(
      c,
      'Push',
      const Offset(x0 + 14, 14),
      size: 8,
      bold: true,
      color: AppColors.grey,
    );
    box(
      c,
      const Rect.fromLTWH(x0 + 34, 9, w, 10),
      fill: AppColors.inkSoft,
      radius: 5,
    );
    box(
      c,
      Rect.fromLTWH(x0 + 34, 9, push * scale, 10),
      fill: pushCol,
      radius: 5,
    );
    txt(
      c,
      'Friction max',
      const Offset(x0 + 2 + 22, 32),
      size: 8,
      bold: true,
      color: AppColors.grey,
    );
    box(
      c,
      const Rect.fromLTWH(x0 + 52, 27, w - 18, 10),
      fill: AppColors.inkSoft,
      radius: 5,
    );
    box(
      c,
      Rect.fromLTWH(x0 + 52, 27, fr * scale - 18, 10),
      fill: AppColors.blue,
      radius: 5,
    );
    final tag = wins
        ? 'Push > friction: it moves'
        : 'Push ≤ friction: it stays';
    box(
      c,
      Rect.fromLTWH(x0 + w + 44, 9, 110, 28),
      fill: wins ? AppColors.greenSoft : AppColors.redSoft,
      radius: 14,
    );
    txt(
      c,
      tag,
      Offset(x0 + w + 99, 23),
      size: 8.5,
      bold: true,
      color: wins ? AppColors.greenText : AppColors.redText,
      maxWidth: 104,
    );
  }
}

// ===========================================================================
// Motion: speed and acceleration
// ===========================================================================

class MotionAnim extends StatefulWidget {
  const MotionAnim({super.key});
  @override
  State<MotionAnim> createState() => _MotionAnimState();
}

class _MotionAnimState extends AnimState<MotionAnim> {
  double a = 1, v = 0, s = 0, t = 0;
  bool running = false;
  final trail = <double>[];

  @override
  void tick(double dt) {
    if (!running) return;
    t += dt;
    v += a * dt;
    s += v * dt;
    if (trail.isEmpty || t - trail.length * .5 >= .5) trail.add(s);
    if (s > 260 / 8) running = false;
  }

  @override
  Widget build(BuildContext context) => AnimFrame(
    label: 'Motion animation',
    painter: _paint,
    caption:
        'v = a × t = ${_n(v)} m/s,  s = ½ a t² = ${_n(s)} m after ${_n(t)} s. '
        'Marks every 0.5 s: equal acceleration makes the gaps grow.',
    controls: [
      sliderRow(
        'Accel.',
        a,
        .5,
        4,
        (x) => setState(() => a = x),
        '${_n(a)} m/s²',
      ),
      actionButton(running ? 'Running…' : 'Start', Icons.play_arrow, () {
        setState(() {
          v = 0;
          s = 0;
          t = 0;
          trail.clear();
          running = true;
        });
      }),
    ],
  );

  void _paint(Canvas c) {
    box(
      c,
      const Rect.fromLTWH(0, 120, kW, 60),
      fill: AppColors.inkSoft,
      radius: 0,
    );
    for (var k = 0; k <= 8; k++) {
      final x = 30 + k * 32.5;
      line(c, Offset(x, 120), Offset(x, 128), AppColors.grey, width: 1);
      txt(c, '${k * 4} m', Offset(x, 136), size: 7, color: AppColors.grey);
    }
    for (final p in trail) {
      c.drawCircle(
        Offset(30 + p * 8, 112),
        3,
        Paint()..color = AppColors.amberDark,
      );
    }
    final x = 30 + s * 8;
    box(c, Rect.fromLTWH(x - 30, 84, 44, 20), fill: AppColors.blue, radius: 6);
    box(c, Rect.fromLTWH(x - 22, 72, 24, 14), fill: AppColors.blue, radius: 4);
    c.drawCircle(Offset(x - 20, 106), 6, Paint()..color = AppColors.ink);
    c.drawCircle(Offset(x + 4, 106), 6, Paint()..color = AppColors.ink);
    box(
      c,
      const Rect.fromLTWH(220, 14, 90, 40),
      fill: AppColors.ink,
      radius: 8,
    );
    txt(
      c,
      '${_n(v)} m/s',
      const Offset(265, 34),
      size: 13,
      bold: true,
      fixed: true,
      color: AppColors.amber,
    );
  }
}

// ===========================================================================
// Torque: T = F × r
// ===========================================================================

class TorqueAnim extends StatefulWidget {
  const TorqueAnim({super.key});
  @override
  State<TorqueAnim> createState() => _TorqueAnimState();
}

class _TorqueAnimState extends AnimState<TorqueAnim> {
  double f = 60;
  bool long = false;
  double ang = 0;
  static const need = 25.0;
  double get r => long ? .5 : .2;
  double get t => f * r;

  @override
  void tick(double dt) {
    if (t >= need) ang += dt * .8;
  }

  @override
  Widget build(BuildContext context) => AnimFrame(
    label: 'Torque animation',
    painter: _paint,
    caption:
        'Torque = force × distance = ${_n(f, 0)} N × ${_n(r, 1)} m = ${_n(t)} N·m. The nut needs $need N·m. '
        '${t >= need ? 'It turns!' : 'Not enough — push harder or use a longer spanner.'}',
    controls: [
      sliderRow(
        'Force',
        f,
        10,
        150,
        (x) => setState(() => f = x),
        '${_n(f, 0)} N',
      ),
      choice('Short spanner 0.2 m', !long, () => setState(() => long = false)),
      choice('Long spanner 0.5 m', long, () => setState(() => long = true)),
    ],
  );

  void _paint(Canvas c) {
    const nut = Offset(70, 100);
    final len = long ? 220.0 : 100.0;
    c.save();
    c.translate(nut.dx, nut.dy);
    c.rotate(-ang * .3);
    final hex = Path();
    for (var k = 0; k < 6; k++) {
      final a = k * math.pi / 3;
      final p = Offset(math.cos(a), math.sin(a)) * 20;
      k == 0 ? hex.moveTo(p.dx, p.dy) : hex.lineTo(p.dx, p.dy);
    }
    hex.close();
    c.drawPath(hex, Paint()..color = cSteel);
    c.drawPath(
      hex,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = AppColors.ink,
    );
    box(c, Rect.fromLTWH(14, -9, len, 18), fill: AppColors.blue, radius: 9);
    c.restore();
    final end = nut + Offset(14 + len - 8, 0);
    arrow(
      c,
      end + Offset(0, -20 - f * .3),
      end + const Offset(0, -12),
      AppColors.red,
      width: 3,
    );
    txt(
      c,
      '${_n(f, 0)} N',
      end + Offset(0, -30 - f * .3),
      size: 10,
      bold: true,
      color: AppColors.red,
    );
    line(
      c,
      nut + const Offset(0, 30),
      nut + Offset(14 + len - 8, 30),
      AppColors.grey,
      width: 1,
    );
    txt(
      c,
      'r = ${_n(r, 1)} m',
      nut + Offset((14 + len) / 2, 40),
      size: 9,
      color: AppColors.grey,
    );

    // Torque: a curved arrow around the nut; the more torque, the longer and thicker it gets.
    final ok = t >= need;
    final col = ok ? AppColors.green : AppColors.orange;
    final sweep = (.6 + 3.6 * math.min(t, 75) / 75);
    final rect = Rect.fromCircle(center: nut, radius: 34);
    c.drawArc(
      rect,
      -math.pi / 2,
      -sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2 + t / 12
        ..strokeCap = StrokeCap.round
        ..color = col,
    );
    final endA = -math.pi / 2 - sweep;
    final tip = nut + Offset(math.cos(endA), math.sin(endA)) * 34;
    final dir = Offset(
      math.sin(endA),
      -math.cos(endA),
    ); // tangent, anticlockwise
    final side = Offset(-dir.dy, dir.dx);
    c.drawPath(
      Path()
        ..moveTo(
          tip.dx - dir.dx * 9 + side.dx * 6,
          tip.dy - dir.dy * 9 + side.dy * 6,
        )
        ..lineTo(tip.dx + dir.dx * 3, tip.dy + dir.dy * 3)
        ..lineTo(
          tip.dx - dir.dx * 9 - side.dx * 6,
          tip.dy - dir.dy * 9 - side.dy * 6,
        )
        ..close(),
      Paint()..color = col,
    );
    txt(
      c,
      'T = ${_n(t)} N·m',
      nut + const Offset(0, -50),
      size: 10,
      bold: true,
      color: col,
    );

    // Meter: torque now against the torque the nut needs.
    const mx = 12.0, my = 166.0, mw = 296.0;
    box(
      c,
      const Rect.fromLTWH(mx, my, mw, 10),
      fill: AppColors.inkSoft,
      radius: 5,
    );
    box(
      c,
      Rect.fromLTWH(mx, my, mw * math.min(t, 75) / 75, 10),
      fill: col,
      radius: 5,
    );
    final nx = mx + mw * need / 75;
    line(c, Offset(nx, my - 4), Offset(nx, my + 14), AppColors.ink, width: 2);
    txt(
      c,
      'needed ${_n(need, 0)} N·m',
      Offset(nx, my - 9),
      size: 8,
      bold: true,
      color: AppColors.ink,
    );
  }
}

// ===========================================================================
// Moment of inertia: same mass, different radius
// ===========================================================================

class InertiaAnim extends StatefulWidget {
  const InertiaAnim({super.key});
  @override
  State<InertiaAnim> createState() => _InertiaAnimState();
}

class _InertiaAnimState extends AnimState<InertiaAnim> {
  double a1 = 0, a2 = 0, w1 = 0, w2 = 0, push = 0;
  static const i1 = 1.0, i2 = 4.0;

  @override
  void tick(double dt) {
    if (push > 0) {
      w1 += 4 / i1 * dt;
      w2 += 4 / i2 * dt;
      push -= dt;
    } else {
      w1 = math.max(0, w1 - .4 * dt);
      w2 = math.max(0, w2 - .1 * dt);
    }
    a1 += w1 * dt;
    a2 += w2 * dt;
  }

  @override
  Widget build(BuildContext context) => AnimFrame(
    label: 'Moment of inertia animation',
    painter: _paint,
    caption:
        'Both wheels have the same mass and get the same torque. Mass near the middle (small I) spins up fast. '
        'Mass at the rim (I = Σ m r², 4× bigger) is slow to start — and slow to stop.',
    controls: [
      actionButton(
        'Give both a push',
        Icons.rotate_right,
        () => setState(() => push = 1),
      ),
      actionButton(
        'Reset',
        Icons.replay,
        () => setState(() => a1 = a2 = w1 = w2 = push = 0),
      ),
    ],
  );

  void _paint(Canvas c) {
    _wheel(c, const Offset(85, 88), a1, 18, 'mass near hub', 'I small');
    _wheel(c, const Offset(235, 88), a2, 54, 'mass at rim', 'I = 4× bigger');
  }

  void _wheel(
    Canvas c,
    Offset ctr,
    double a,
    double massR,
    String l1,
    String l2,
  ) {
    c.drawCircle(
      ctr,
      60,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = AppColors.muted,
    );
    for (var k = 0; k < 4; k++) {
      final ang = a + k * math.pi / 2;
      final d = Offset(math.cos(ang), math.sin(ang));
      line(c, ctr, ctr + d * 60, AppColors.grey, width: 2);
      c.drawCircle(ctr + d * massR, 8, Paint()..color = AppColors.amberDark);
    }
    c.drawCircle(ctr, 5, Paint()..color = AppColors.ink);
    txt(c, l1, ctr + const Offset(0, 72), size: 9, bold: true);
    txt(c, l2, ctr + const Offset(0, 84), size: 8, color: AppColors.grey);
  }
}

// ===========================================================================
// Pressure: same force on different areas
// ===========================================================================

class PressureAnim extends StatefulWidget {
  const PressureAnim({super.key});
  @override
  State<PressureAnim> createState() => _PressureAnimState();
}

class _PressureAnimState extends AnimState<PressureAnim> {
  int k = 0;
  static const _names = ['Flat shoe', 'High heel', 'Snow shoe'];
  static const _areas = [150.0, 1.0, 900.0]; // cm²
  double sink = 0;

  @override
  void tick(double dt) {
    final target = math.min(1.0, 4.9 / _areas[k] * 2);
    sink = approach(sink, target, 1.2, dt);
  }

  @override
  Widget build(BuildContext context) {
    final p = 490 / (_areas[k] / 10000) / 1000; // kPa
    return AnimFrame(
      label: 'Pressure animation',
      painter: _paint,
      caption:
          '${_names[k]}: the same 50 kg person (490 N) on ${_n(_areas[k], 0)} cm² → p = F ÷ A = ${_n(p, 0)} kPa. '
          'Small area = high pressure = sinks in. 1 bar = 100 kPa.',
      controls: [
        for (var i = 0; i < 3; i++)
          choice(_names[i], k == i, () => setState(() => k = i)),
      ],
    );
  }

  void _paint(Canvas c) {
    box(
      c,
      const Rect.fromLTWH(0, 120, kW, 60),
      fill: const Color(0xFFE8E2D0),
      radius: 0,
    );
    final w = math.sqrt(_areas[k]) * 4;
    final depth = sink * 30;
    final foot = Rect.fromCenter(
      center: Offset(160, 112 + depth),
      width: w.clamp(6, 200),
      height: 16,
    );
    box(
      c,
      Rect.fromLTWH(foot.left - 4, 120, foot.width + 8, depth + 4),
      fill: const Color(0xFFCFC7AE),
      radius: 0,
    );
    person(c, Offset(160, 104 + depth), AppColors.ink);
    box(c, foot, fill: AppColors.blue, radius: 4);
    arrow(c, Offset(250, 30 + depth), Offset(250, 70 + depth), AppColors.red);
    txt(
      c,
      '490 N',
      Offset(272, 50 + depth),
      size: 9,
      bold: true,
      color: AppColors.red,
    );
  }
}

// ===========================================================================
// Stress–strain: ductile vs brittle
// ===========================================================================

class StressStrainAnim extends StatefulWidget {
  const StressStrainAnim({super.key, this.ductile = true});
  final bool ductile;
  @override
  State<StressStrainAnim> createState() => _StressStrainAnimState();
}

class _StressStrainAnimState extends AnimState<StressStrainAnim> {
  late bool ductile = widget.ductile;
  double e = 0; // 0..1 of the plot width

  double get end => ductile ? 1 : .18;

  @override
  void tick(double dt) {
    e = math.min(end, e + dt * .18);
  }

  /// Stress (0..1) for strain x (0..1).
  double stress(double x) {
    if (!ductile) return x / .18 * .75;
    if (x < .06) return x / .06 * .55; // elastic
    if (x < .14) return .55 + (x - .06) * .3; // yield plateau
    if (x < .7)
      return .57 +
          .4 * math.sin((x - .14) / .56 * math.pi / 2); // hardening to UTS
    return .97 - (x - .7) / .3 * .2; // necking
  }

  @override
  Widget build(BuildContext context) {
    final broke = e >= end;
    final caption = ductile
        ? (broke
              ? 'Ductile (mild steel): it stretched a lot, then necked and broke. Ductile materials warn you before they fail.'
              : e < .06
              ? 'Elastic: stress = E × strain. Let go now and it springs back.'
              : e < .14
              ? 'Yield point: the steel starts to stretch permanently.'
              : e < .7
              ? 'Strain hardening up to the ultimate tensile strength (UTS).'
              : 'Necking: the bar gets thin in one place.')
        : (broke
              ? 'Brittle (cast iron, glass): straight line, then a sudden snap with almost no stretch. No warning!'
              : 'Brittle: stress rises in a straight line…');
    return AnimFrame(
      label: 'Stress strain animation',
      painter: _paint,
      caption: caption,
      controls: [
        choice(
          'Ductile steel',
          ductile,
          () => setState(() {
            ductile = true;
            e = 0;
          }),
        ),
        choice(
          'Brittle cast iron',
          !ductile,
          () => setState(() {
            ductile = false;
            e = 0;
          }),
        ),
        actionButton('Pull again', Icons.replay, () => setState(() => e = 0)),
      ],
    );
  }

  void _paint(Canvas c) {
    final broke = e >= end;
    // Test bar
    final stretch = e * 40;
    final neck = ductile && e > .7 ? (e - .7) / .3 : 0.0;
    const y = 40.0;
    box(
      c,
      const Rect.fromLTWH(10, y - 16, 20, 32),
      fill: AppColors.ink,
      radius: 2,
    );
    final right = 110 + stretch;
    box(
      c,
      Rect.fromLTWH(right, y - 16, 20, 32),
      fill: AppColors.ink,
      radius: 2,
    );
    final mid = (30 + right) / 2;
    final h = 10 - neck * 7;
    final gap = broke ? 6.0 : 0.0;
    final bar = Path()
      ..moveTo(30, y - 10)
      ..lineTo(mid - 12 - gap, y - 10)
      ..quadraticBezierTo(mid - gap, y - h, mid - gap, y - h)
      ..lineTo(mid - gap, y + h)
      ..quadraticBezierTo(mid - gap, y + h, mid - 12 - gap, y + 10)
      ..lineTo(30, y + 10)
      ..close();
    final bar2 = Path()
      ..moveTo(right, y - 10)
      ..lineTo(mid + 12 + gap, y - 10)
      ..quadraticBezierTo(mid + gap, y - h, mid + gap, y - h)
      ..lineTo(mid + gap, y + h)
      ..quadraticBezierTo(mid + gap, y + h, mid + 12 + gap, y + 10)
      ..lineTo(right, y + 10)
      ..close();
    c.drawPath(bar, Paint()..color = cSteel);
    c.drawPath(bar2, Paint()..color = cSteel);
    arrow(
      c,
      const Offset(20, 70),
      const Offset(2, 70),
      AppColors.red,
      width: 2,
    );
    arrow(
      c,
      Offset(right + 10, 70),
      Offset(right + 28, 70),
      AppColors.red,
      width: 2,
    );
    // Graph
    const g = Rect.fromLTWH(180, 14, 130, 150);
    line(
      c,
      Offset(g.left, g.bottom),
      Offset(g.right, g.bottom),
      AppColors.ink,
      width: 1.2,
    );
    line(
      c,
      Offset(g.left, g.bottom),
      Offset(g.left, g.top),
      AppColors.ink,
      width: 1.2,
    );
    txt(
      c,
      'stress',
      Offset(g.left + 18, g.top + 4),
      size: 8,
      color: AppColors.grey,
    );
    txt(
      c,
      'strain →',
      Offset(g.right - 18, g.bottom - 8),
      size: 8,
      color: AppColors.grey,
    );
    final pts = <Offset>[];
    for (var i = 0; i <= 100; i++) {
      final x = e * i / 100;
      pts.add(
        Offset(g.left + x * g.width, g.bottom - stress(x) * (g.height - 10)),
      );
    }
    poly(c, pts, ductile ? AppColors.blue : AppColors.red, width: 2.2);
    if (broke)
      txt(
        c,
        'X',
        pts.last + const Offset(4, 0),
        size: 11,
        bold: true,
        color: AppColors.red,
      );
  }
}

// ===========================================================================
// Machining: turning, milling, drilling
// ===========================================================================

class MachiningAnim extends StatefulWidget {
  const MachiningAnim({super.key, this.mode = 0, this.fixed = false});

  /// 0 turning, 1 milling, 2 drilling, 3 grinding.
  final int mode;

  /// True inside a lesson section about one process: only that process is shown, with Pause and Reset.
  final bool fixed;
  @override
  State<MachiningAnim> createState() => _MachiningAnimState();
}

class _MachiningAnimState extends AnimState<MachiningAnim> {
  late int mode = widget.mode;

  @override
  void didUpdateWidget(MachiningAnim old) {
    super.didUpdateWidget(old);
    if (old.mode != widget.mode) mode = widget.mode;
  }

  @override
  Widget build(BuildContext context) => AnimFrame(
    label: 'Machining animation',
    painter: _paint,
    caption: switch (mode) {
      0 => 'Turning (lathe): the JOB spins, the tool stays still and feeds along. Makes round parts: shafts, pins, bushes.',
      1 => 'Milling: the CUTTER spins, the job moves under it. Makes flat faces, slots, pockets and steps.',
      2 => 'Drilling: a spinning drill feeds down to make a hole. For accurate holes, drill under size then ream (H7).',
      _ =>
        'Grinding: a fast abrasive wheel takes off a very thin layer (0.005–0.03 mm per pass; drawn thicker here). '
            'Where the wheel has passed, that layer is gone and the face is flat and smooth. Many passes bring it to size: IT5–IT6, Ra 0.2–0.8. Bearing seats, hardened shafts.',
    },
    controls: widget.fixed
        ? [
            actionButton(
              paused ? 'Play' : 'Pause',
              paused ? Icons.play_arrow : Icons.pause,
              () => setState(() => paused = !paused),
            ),
            actionButton('Reset', Icons.replay, () => setState(() => time = 0)),
          ]
        : [
            choice('Turning', mode == 0, () => setState(() => mode = 0)),
            choice('Milling', mode == 1, () => setState(() => mode = 1)),
            choice('Drilling', mode == 2, () => setState(() => mode = 2)),
            choice('Grinding', mode == 3, () => setState(() => mode = 3)),
          ],
  );

  void _paint(Canvas c) {
    final p = (time * .12) % 1;
    if (mode == 0) {
      box(c, const Rect.fromLTWH(10, 50, 40, 80), fill: cSteelDark, radius: 4);
      txt(c, 'chuck', const Offset(30, 142), size: 8, color: AppColors.grey);
      final toolX = 270 - p * 200;
      box(c, Rect.fromLTWH(50, 62, toolX - 50, 56), fill: cSteel, radius: 0);
      box(
        c,
        Rect.fromLTWH(toolX, 70, 270 - toolX, 40),
        fill: cSteel,
        radius: 0,
      );
      for (var k = 0; k < 8; k++) {
        final yy = 64 + ((time * 80 + k * 7) % 52);
        line(
          c,
          Offset(52, yy),
          Offset(toolX - 2, yy),
          Colors.white.withValues(alpha: .5),
          width: 1,
        );
      }
      final tool = Path()
        ..moveTo(toolX, 70)
        ..lineTo(toolX + 10, 52)
        ..lineTo(toolX + 30, 30)
        ..lineTo(toolX + 40, 40)
        ..lineTo(toolX + 14, 66)
        ..close();
      c.drawPath(tool, Paint()..color = AppColors.amber);
      _chips(c, Offset(toolX + 4, 64));
      arrow(
        c,
        Offset(toolX + 40, 20),
        Offset(toolX + 10, 20),
        AppColors.green,
        width: 2,
      );
      txt(c, 'feed', Offset(toolX + 25, 10), size: 8, color: AppColors.green);
    } else if (mode == 1) {
      // Vertical milling: the end mill stays in place and spins; the table carries the job
      // to the left (feed). Wherever the job has passed under the cutter, a step is cut.
      const cx = 220.0, r = 13.0, top = 100.0, depth = 18.0, w = 190.0;
      final jx = (cx - r) - p * (w - 2 * r);
      // Table (moves with the job).
      box(c, Rect.fromLTWH(jx - 20, 150, w + 40, 14), fill: AppColors.inkSoft, radius: 0);
      // Job: full height ahead of the cutter, cut down by [depth] where it has passed.
      final cutEnd = math.min(cx + r, jx + w);
      box(c, Rect.fromLTWH(jx, top, w, 150 - top), fill: cSteel, radius: 0);
      if (cutEnd > jx) {
        box(c, Rect.fromLTWH(jx, top, cutEnd - jx, depth), fill: Colors.white, radius: 0);
        line(c, Offset(jx, top + depth), Offset(cutEnd, top + depth), Colors.white, width: 1.2);
      }
      txt(c, 'job', Offset(cx + 45, 128), size: 9, color: AppColors.ink);
      txt(c, 'table', Offset(cx + 45, 157), size: 8, color: Colors.white);
      // Spindle and holder.
      box(c, const Rect.fromLTWH(cx - 18, 4, 36, 26), fill: cSteelDark, radius: 3);
      final taper = Path()
        ..moveTo(cx - 14, 30)
        ..lineTo(cx + 14, 30)
        ..lineTo(cx + 9, 46)
        ..lineTo(cx - 9, 46)
        ..close();
      c.drawPath(taper, Paint()..color = cSteelDark.withValues(alpha: .8));
      // End mill: plain shank, then the fluted part down to the floor of the cut.
      box(c, Rect.fromLTWH(cx - 8, 46, 16, 16), fill: const Color(0xFF9AA3AD), radius: 0);
      final flutes = Rect.fromLTRB(cx - r, 62, cx + r, top + depth);
      c.save();
      c.clipRRect(RRect.fromRectAndCorners(flutes, bottomLeft: const Radius.circular(2), bottomRight: const Radius.circular(2)));
      box(c, flutes, fill: const Color(0xFFB8C0C8), radius: 0);
      // Helical flutes scroll down as the tool turns.
      for (var k = -1; k < 8; k++) {
        final y = 62 + ((time * 70 + k * 9) % 63) - 9;
        line(c, Offset(cx - r, y + 9), Offset(cx + r, y), cSteelDark, width: 2.2);
      }
      c.restore();
      txt(c, 'end mill', Offset(cx - 46, 70), size: 9, bold: true);
      // Rotation mark.
      final ang = time * 6;
      c.drawArc(Rect.fromCircle(center: Offset(cx, 17), radius: 24), ang, 4.2,
          false, Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..color = AppColors.amber);
      // Chips fly off where the teeth meet the uncut metal (right side of the cutter).
      if (jx + w > cx) _chips(c, Offset(cx + r + 2, top + 4));
      arrow(c, Offset(jx + 60, 172), Offset(jx + 20, 172), AppColors.green, width: 2);
      txt(c, 'feed', Offset(jx + 78, 172), size: 8, color: AppColors.green);
    } else if (mode == 3) {
      // One pass: the wheel travels left → right. Ahead of it the stock layer is still there;
      // behind it that layer is gone and the surface is lower, flat and bright.
      // The layer is drawn much thicker than real life (a pass removes only 0.005–0.03 mm).
      const ground = 124.0, stock = 7.0, left = 20.0, right = 300.0, wr = 40.0;
      final x = left + 10 + p * (right - left - 10);
      box(
        c,
        const Rect.fromLTWH(0, 150, kW, 12),
        fill: AppColors.inkSoft,
        radius: 0,
      );
      box(
        c,
        const Rect.fromLTWH(left, ground, right - left, 150 - ground),
        fill: cSteel,
        radius: 0,
      );
      // Stock still to be removed (rough, darker), only ahead of the wheel.
      if (x < right) {
        box(
          c,
          Rect.fromLTWH(x, ground - stock, right - x, stock),
          fill: cSteelDark.withValues(alpha: .75),
          radius: 0,
        );
        for (var k = x + 4; k < right; k += 6) {
          line(
            c,
            Offset(k, ground - stock),
            Offset(k + 3, ground - stock + 2),
            Colors.white.withValues(alpha: .35),
            width: 1,
          );
        }
      }
      // Finished surface behind the wheel: a bright line shows the fine finish.
      line(
        c,
        Offset(left, ground),
        Offset(x, ground),
        Colors.white,
        width: 1.6,
      );
      final wc = Offset(x, ground - wr);
      c.drawCircle(wc, wr, Paint()..color = const Color(0xFFB9B2A6));
      for (var k = 0; k < 40; k++) {
        final a = time * 14 + k * .9;
        final rr = 8 + (k * 7.3) % 30;
        c.drawCircle(
          wc + Offset(math.cos(a), math.sin(a)) * rr,
          1.2,
          Paint()..color = const Color(0xFF7D766B),
        );
      }
      c.drawCircle(wc, 8, Paint()..color = cSteelDark);
      // Sparks are the removed chips, glowing hot, thrown backwards from the contact point.
      for (var k = 0; k < 8; k++) {
        final ph = (time * 3 + k / 8) % 1;
        final pos = Offset(
          x - 6 - ph * 60,
          ground - 4 - ph * 26 + ph * ph * 20,
        );
        c.drawCircle(
          pos,
          1.6,
          Paint()..color = AppColors.amber.withValues(alpha: 1 - ph),
        );
      }
      txt(
        c,
        'wheel ~30 m/s',
        Offset(wc.dx, wc.dy - wr - 10),
        size: 8,
        color: AppColors.grey,
        bold: true,
      );
      arrow(
        c,
        Offset(x + wr + 6, 60),
        Offset(x + wr + 26, 60),
        AppColors.green,
        width: 2,
      );
      if (x > 95)
        txt(
          c,
          'ground: flat, Ra 0.4',
          Offset(math.min(x - 50, 70), ground + 12),
          size: 7.5,
          color: AppColors.ink,
          bold: true,
        );
      if (x < 210)
        txt(
          c,
          'stock still to remove',
          Offset(math.max(x + 60, 250), ground + 12),
          size: 7.5,
          color: AppColors.ink,
          bold: true,
        );
      txt(
        c,
        'machine table',
        const Offset(160, 172),
        size: 8,
        color: AppColors.grey,
        bold: true,
      );
    } else {
      box(c, const Rect.fromLTWH(60, 100, 200, 60), fill: cSteel, radius: 0);
      final depth = p * 55;
      box(c, Rect.fromLTWH(150, 100, 20, depth), fill: Colors.white, radius: 0);
      final tip = 100 + depth;
      box(
        c,
        Rect.fromLTWH(150, tip - 90, 20, 82),
        fill: AppColors.amber,
        radius: 0,
      );
      final tipPath = Path()
        ..moveTo(150, tip - 8)
        ..lineTo(160, tip)
        ..lineTo(170, tip - 8)
        ..close();
      c.drawPath(tipPath, Paint()..color = AppColors.amber);
      for (var k = 0; k < 5; k++) {
        final yy = tip - 86 + ((time * 60 + k * 16) % 78);
        line(
          c,
          Offset(150, yy),
          Offset(170, yy - 8),
          AppColors.amberDark,
          width: 2,
        );
      }
      _chips(c, const Offset(176, 98));
    }
  }

  void _chips(Canvas c, Offset at) {
    for (var k = 0; k < 4; k++) {
      final ph = (time * 2 + k * .25) % 1;
      final pos = at + Offset(ph * 24 + k * 2, -ph * 30 + ph * ph * 40);
      c.drawCircle(
        pos,
        2.2,
        Paint()..color = AppColors.amberDark.withValues(alpha: 1 - ph),
      );
    }
  }
}

// ===========================================================================
// Laser cutting
// ===========================================================================

class LaserAnim extends StatefulWidget {
  const LaserAnim({super.key});
  @override
  State<LaserAnim> createState() => _LaserAnimState();
}

class _LaserAnimState extends AnimState<LaserAnim> {
  @override
  Widget build(BuildContext context) => AnimFrame(
    label: 'Laser cutting animation',
    painter: _paint,
    caption:
        'A focused laser melts a thin line (kerf ≈ 0.1–0.3 mm) and assist gas blows the metal out. '
        'The CNC head follows your DXF drawing — holes first, outer profile last so the part does not move.',
  );

  void _paint(Canvas c) {
    box(
      c,
      const Rect.fromLTWH(20, 30, 280, 130),
      fill: const Color(0xFFDDE1E6),
      stroke: cSteelDark,
      radius: 2,
    );
    final outer = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(70, 50, 180, 90),
          const Radius.circular(14),
        ),
      );
    final hole1 = Path()
      ..addOval(Rect.fromCircle(center: const Offset(105, 95), radius: 14));
    final hole2 = Path()
      ..addOval(Rect.fromCircle(center: const Offset(215, 95), radius: 14));
    final paths = [hole1, hole2, outer];
    final lens = [for (final p in paths) p.computeMetrics().first.length];
    final total = lens.reduce((a, b) => a + b);
    var s = (time * 70) % (total + 60);
    Offset? head;
    for (var k = 0; k < paths.length; k++) {
      final m = paths[k].computeMetrics().first;
      final done = s.clamp(0, lens[k]).toDouble();
      if (done > 0) {
        c.drawPath(
          m.extractPath(0, done),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = AppColors.ink,
        );
      }
      if (s > 0 && s < lens[k]) head = m.getTangentForOffset(s)?.position;
      s -= lens[k];
    }
    if (head != null) {
      c.drawCircle(head, 9, Paint()..color = cHot.withValues(alpha: .35));
      c.drawCircle(head, 3, Paint()..color = Colors.white);
      for (var k = 0; k < 5; k++) {
        final a = time * 13 + k * 1.3;
        c.drawCircle(
          head +
              Offset(math.cos(a), math.sin(a).abs()) *
                  (6 + (time * 40 + k * 5) % 10),
          1.4,
          Paint()..color = AppColors.amber,
        );
      }
      box(
        c,
        Rect.fromCenter(
          center: head + const Offset(0, -22),
          width: 16,
          height: 26,
        ),
        fill: AppColors.ink,
        radius: 3,
      );
      line(c, head + const Offset(0, -10), head, cHot, width: 2);
    }
  }
}

// ===========================================================================
// Drawing views: first angle vs third angle projection
// ===========================================================================

class ViewsAnim extends StatefulWidget {
  const ViewsAnim({super.key, this.first = true});
  final bool first;
  @override
  State<ViewsAnim> createState() => _ViewsAnimState();
}

class _ViewsAnimState extends AnimState<ViewsAnim> {
  late bool first = widget.first;

  @override
  Widget build(BuildContext context) {
    final v = (time / 2.5).floor() % 3;
    final what = [
      'FRONT view: looking at the part from the front.',
      'TOP view: looking down from above.',
      first
          ? 'SIDE view from the LEFT: the step is hidden, so it is a dashed line.'
          : 'SIDE view from the RIGHT: the step edge is visible, so it is a solid line.',
    ][v];
    return AnimFrame(
      label: 'Projection views animation',
      painter: _paint,
      caption:
          '$what ${first ? 'First angle (India, Europe, ISO): top view goes BELOW the front view, left view goes on the RIGHT.' : 'Third angle (USA): top view goes ABOVE the front view, right view goes on the RIGHT.'}',
      controls: [
        choice('First angle', first, () => setState(() => first = true)),
        choice('Third angle', !first, () => setState(() => first = false)),
      ],
    );
  }

  void _paint(Canvas c) {
    final v = (time / 2.5).floor() % 3;
    // Isometric L-block: 50 wide (x), 30 deep (y, +y towards you), 50 high (z).
    // Base 50 × 20 high, upright 20 wide × 50 high on the left.
    const o = Offset(62, 104), sc = 1.1;
    Offset iso(double x, double y, double z) =>
        o + Offset((x - y) * .87, (x + y) * .5 - z) * sc;
    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..strokeJoin = StrokeJoin.round
      ..color = AppColors.ink;
    void face(List<Offset> pts, Color fill) {
      final p = polyPath([...pts, pts.first]);
      c.drawPath(p, Paint()..color = fill);
      c.drawPath(p, edge);
    }

    void block(double x0, double x1, double z0, double z1) {
      const y0 = 0.0, y1 = 30.0;
      face([
        iso(x0, y0, z1),
        iso(x1, y0, z1),
        iso(x1, y1, z1),
        iso(x0, y1, z1),
      ], const Color(0xFFDCE7FA)); // top
      face([
        iso(x1, y0, z0),
        iso(x1, y1, z0),
        iso(x1, y1, z1),
        iso(x1, y0, z1),
      ], const Color(0xFF9FB9E8)); // right
      face([
        iso(x0, y1, z0),
        iso(x1, y1, z0),
        iso(x1, y1, z1),
        iso(x0, y1, z1),
      ], v == 0 ? AppColors.amberSoft : const Color(0xFFC3D5F3)); // front
    }

    block(0, 50, 0, 20); // base
    block(0, 20, 20, 50); // upright
    // Eye arrow for the current view.
    final third = !first;
    final eye = switch (v) {
      0 => (iso(30, 72, 10), iso(30, 42, 10)),
      1 => (iso(35, 15, 88), iso(35, 15, 30)),
      _ =>
        third
            ? (iso(96, 15, 10), iso(58, 15, 10))
            : (iso(-28, 15, 34), iso(-8, 15, 34)),
    };
    arrow(c, eye.$1, eye.$2, AppColors.red, width: 2);
    // An eye at the start of the arrow: this is where you stand to see this view.
    final d = eye.$2 - eye.$1;
    final u = d / d.distance;
    lookingEye(c, eye.$1 - u * 9, u);

    // The three views, laid out by the projection method.
    const s2 = .8, gap = 16.0;
    const fx = 178.0;
    final fy = first ? 24.0 : 64.0;
    final topY = first ? fy + 50 * s2 + gap : fy - 30 * s2 - gap;
    const sideX = fx + 50 * s2 + gap;
    final hl = Paint()..color = AppColors.amberSoft;
    final hlEdge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = AppColors.amberDark;
    void view(Path p, bool active) {
      c.drawPath(p, active ? hl : (Paint()..color = Colors.white));
      c.drawPath(p, active ? hlEdge : edge);
    }

    Offset f(double x, double z) => Offset(fx + x * s2, fy + (50 - z) * s2);
    view(
      polyPath([
        f(0, 50),
        f(20, 50),
        f(20, 20),
        f(50, 20),
        f(50, 0),
        f(0, 0),
        f(0, 50),
      ]),
      v == 0,
    );
    txt(
      c,
      'front',
      Offset(fx + 25 * s2, fy + 50 * s2 + 7),
      size: 7.5,
      color: AppColors.grey,
      bold: true,
    );

    final top = Rect.fromLTWH(fx, topY, 50 * s2, 30 * s2);
    view(Path()..addRect(top), v == 1);
    line(
      c,
      Offset(fx + 20 * s2, top.top),
      Offset(fx + 20 * s2, top.bottom),
      AppColors.ink,
      width: 1.3,
    );
    txt(
      c,
      'top',
      Offset(top.center.dx, top.bottom + 7),
      size: 7.5,
      color: AppColors.grey,
      bold: true,
    );

    final side = Rect.fromLTWH(sideX, fy, 30 * s2, 50 * s2);
    view(Path()..addRect(side), v == 2);
    final zLine = fy + 30 * s2;
    if (third) {
      line(
        c,
        Offset(side.left, zLine),
        Offset(side.right, zLine),
        AppColors.ink,
        width: 1.3,
      );
    } else {
      for (var x = side.left; x < side.right; x += 5) {
        line(
          c,
          Offset(x, zLine),
          Offset(math.min(x + 3, side.right), zLine),
          AppColors.ink,
          width: 1,
        );
      }
    }
    txt(
      c,
      third ? 'right side' : 'left side',
      Offset(side.center.dx, side.bottom + 7),
      size: 7.5,
      color: AppColors.grey,
      bold: true,
    );

    // Projection symbol (truncated cone) and its name.
    const sy = 160.0;
    final cone = Path()
      ..moveTo(0, -4)
      ..lineTo(16, -7)
      ..lineTo(16, 7)
      ..lineTo(0, 4)
      ..close();
    final coneX = first ? 236.0 : 262.0, ringX = first ? 270.0 : 246.0;
    c.save();
    c.translate(coneX, sy);
    c.drawPath(cone, edge);
    c.restore();
    c.drawCircle(Offset(ringX, sy), 7, edge);
    c.drawCircle(Offset(ringX, sy), 4, edge);
    txt(
      c,
      first ? '1st angle' : '3rd angle',
      const Offset(298, sy),
      size: 8,
      bold: true,
    );
  }
}

// ===========================================================================
// Fits: clearance, transition, interference
// ===========================================================================

class FitsAnim extends StatefulWidget {
  const FitsAnim({super.key, this.kind = 0});

  /// 0 clearance, 1 transition, 2 interference.
  final int kind;
  @override
  State<FitsAnim> createState() => _FitsAnimState();
}

class _FitsAnimState extends AnimState<FitsAnim> {
  late int k = widget.kind;
  double x = 0;
  static const _names = [
    'Clearance H7/g6',
    'Transition H7/k6',
    'Interference H7/p6',
  ];

  @override
  void tick(double dt) {
    final speed = [60.0, 25.0, 8.0][k];
    x += dt * speed;
    if (x > 140) x = 0;
  }

  @override
  Widget build(BuildContext context) => AnimFrame(
    label: 'Fits and tolerances animation',
    painter: _paint,
    caption: switch (k) {
      0 => 'Clearance: the shaft is always smaller than the hole — slides and turns freely. Pins that move, sliding parts.',
      1 => 'Transition: tiny gap or tiny squeeze — goes in with a light tap. Locating pins, gear hubs with keys.',
      _ => 'Interference: the shaft is bigger than the hole — press it in or heat the hub. Bearings on rotating shafts, bushes.',
    },
    controls: [
      for (var i = 0; i < 3; i++)
        choice(_names[i], k == i, () => setState(() => k = i)),
    ],
  );

  void _paint(Canvas c) {
    // Hub with bore (section)
    box(c, const Rect.fromLTWH(140, 40, 60, 30), fill: cSteelDark, radius: 0);
    box(c, const Rect.fromLTWH(140, 110, 60, 30), fill: cSteelDark, radius: 0);
    if (k == 2)
      box(
        c,
        const Rect.fromLTWH(136, 36, 68, 108),
        fill: cHot.withValues(alpha: .15 + .1 * math.sin(time * 4)),
        radius: 4,
      );
    // Shaft
    final gap = [5.0, 1.0, -2.0][k];
    final shaftH = 40 - gap * 2;
    box(
      c,
      Rect.fromLTWH(20 + x, 90 - shaftH / 2, 120, shaftH),
      fill: AppColors.amber,
      stroke: AppColors.ink,
      radius: 3,
    );
    if (k == 2)
      arrow(c, Offset(x - 10, 90), Offset(x + 16, 90), AppColors.red, width: 3);
    // Tolerance band diagram
    const zx = 230.0, zy = 90.0;
    line(
      c,
      const Offset(zx - 6, zy),
      const Offset(310, zy),
      AppColors.ink,
      width: 1.2,
    );
    txt(c, '0', const Offset(zx - 12, zy), size: 8, color: AppColors.grey);
    // Above the zero line (basic size) = bigger, below = smaller. ToleranceZoneAnim explains it step by step.
    txt(
      c,
      '+',
      const Offset(zx - 12, zy - 20),
      size: 10,
      color: AppColors.grey,
      bold: true,
    );
    txt(
      c,
      '−',
      const Offset(zx - 12, zy + 20),
      size: 10,
      color: AppColors.grey,
      bold: true,
    );
    box(
      c,
      const Rect.fromLTWH(zx + 6, zy - 24, 26, 24),
      fill: AppColors.blueSoft,
      stroke: AppColors.blue,
      radius: 0,
    );
    txt(
      c,
      'hole',
      const Offset(zx + 19, zy - 32),
      size: 8,
      color: AppColors.blueText,
      bold: true,
    );
    final sy = [zy + 6, zy - 14, zy - 40][k];
    box(
      c,
      Rect.fromLTWH(zx + 42, sy, 26, 18),
      fill: AppColors.amberSoft,
      stroke: AppColors.amberDark,
      radius: 0,
    );
    txt(
      c,
      'shaft',
      Offset(zx + 55, sy + 26),
      size: 8,
      color: AppColors.amberText,
      bold: true,
    );
  }
}

// ===========================================================================
// How to read a tolerance-zone (fit) diagram, step by step, with real numbers (Ø20 H7/g6)
// ===========================================================================

/// Builds the fit diagram one idea at a time: the zero line (basic size), the hole zone,
/// the shaft zone, then the smallest and largest gap between them.
class ToleranceZoneAnim extends StatefulWidget {
  const ToleranceZoneAnim({super.key});
  @override
  State<ToleranceZoneAnim> createState() => _ToleranceZoneAnimState();
}

class _ToleranceZoneAnimState extends AnimState<ToleranceZoneAnim> {
  int step = 0;
  static const _steps = [
    'Step 1: Basic size',
    'Step 2: Hole',
    'Step 3: Shaft',
    'Step 4: The fit',
  ];

  @override
  Widget build(BuildContext context) => AnimFrame(
    label: 'Tolerance zone diagram, step by step',
    painter: _paint,
    caption: switch (step) {
      0 =>
        'Step 1. The black line is the BASIC SIZE, here Ø20.000 mm. It is called the zero line. '
            'Anything drawn ABOVE it is bigger than 20 mm, anything BELOW is smaller. The numbers are in mm and are greatly enlarged.',
      1 =>
        'Step 2. The blue box is the HOLE ZONE for Ø20 H7. A good hole can be any size inside the box: from 20.000 to 20.021 mm. '
            'The height of the box (0.021 mm) is the TOLERANCE. "H" means the box starts exactly on the zero line.',
      2 =>
        'Step 3. The yellow box is the SHAFT ZONE for Ø20 g6: from 19.980 to 19.993 mm, a tolerance of 0.013 mm. '
            '"g" puts the box a little below the zero line, so the shaft is always a bit smaller than 20 mm.',
      _ =>
        'Step 4. Compare the boxes. Smallest gap = smallest hole − biggest shaft = 20.000 − 19.993 = 0.007 mm. '
            'Biggest gap = 20.021 − 19.980 = 0.041 mm. The shaft box is fully below the hole box, so there is always a gap: a CLEARANCE fit.',
    },
    controls: [
      for (var i = 0; i < 4; i++)
        choice(_steps[i], step == i, () => setState(() => step = i)),
    ],
  );

  void _paint(Canvas c) {
    const zero = 92.0, k = 2.6; // px per micrometre
    double y(double um) => zero - um * k;
    const x0 = 70.0, x1 = 312.0;
    // Size axis on the left.
    arrow(
      c,
      const Offset(28, 150),
      const Offset(28, 22),
      AppColors.grey,
      width: 1.4,
    );
    txt(
      c,
      'bigger',
      const Offset(28, 12),
      size: 7.5,
      color: AppColors.grey,
      bold: true,
    );
    txt(
      c,
      'smaller',
      const Offset(28, 162),
      size: 7.5,
      color: AppColors.grey,
      bold: true,
    );
    // Zero line = basic size.
    line(
      c,
      const Offset(x0 - 14, zero),
      const Offset(x1, zero),
      AppColors.ink,
      width: 2,
    );
    txt(c, 'Ø20.000', const Offset(x1 - 26, zero + 9), size: 8, bold: true);
    txt(c, '0', const Offset(x0 - 22, zero), size: 8, bold: true);
    if (step == 0) {
      txt(
        c,
        'zero line = basic size',
        const Offset(170, zero - 12),
        size: 9,
        bold: true,
        color: AppColors.ink,
      );
      txt(
        c,
        'above = bigger than 20 mm',
        const Offset(170, 40),
        size: 8.5,
        color: AppColors.blueText,
      );
      txt(
        c,
        'below = smaller than 20 mm',
        const Offset(170, 140),
        size: 8.5,
        color: AppColors.amberText,
      );
      return;
    }
    // Hole zone H7: 0 … +21 µm.
    const hx = 110.0, hw = 56.0;
    box(
      c,
      Rect.fromLTRB(hx, y(21), hx + hw, y(0)),
      fill: AppColors.blueSoft,
      stroke: AppColors.blue,
      radius: 0,
    );
    txt(
      c,
      'HOLE  H7',
      Offset(hx + hw / 2, y(21) - 9),
      size: 8.5,
      color: AppColors.blueText,
      bold: true,
    );
    txt(
      c,
      '+0.021',
      Offset(x0 - 22, y(21)),
      size: 7.5,
      color: AppColors.blueText,
      bold: true,
    );
    line(
      c,
      Offset(x0 - 6, y(21)),
      Offset(hx, y(21)),
      AppColors.blue.withValues(alpha: .5),
      width: 1,
    );
    if (step == 1) {
      arrow(
        c,
        Offset(hx + hw + 10, y(0)),
        Offset(hx + hw + 10, y(21)),
        AppColors.blue,
        width: 1.4,
      );
      txt(
        c,
        'tolerance 0.021',
        Offset(hx + hw + 52, y(10.5)),
        size: 8,
        color: AppColors.blueText,
        bold: true,
      );
      txt(
        c,
        'hole 20.000 … 20.021',
        const Offset(200, 140),
        size: 8.5,
        bold: true,
      );
      return;
    }
    // Shaft zone g6: −7 … −20 µm.
    const sx = 190.0, sw = 56.0;
    box(
      c,
      Rect.fromLTRB(sx, y(-7), sx + sw, y(-20)),
      fill: AppColors.amberSoft,
      stroke: AppColors.amberDark,
      radius: 0,
    );
    txt(
      c,
      'SHAFT  g6',
      Offset(sx + sw / 2, y(-20) + 10),
      size: 8.5,
      color: AppColors.amberText,
      bold: true,
    );
    txt(
      c,
      '−0.007',
      Offset(x0 - 22, y(-7)),
      size: 7.5,
      color: AppColors.amberText,
      bold: true,
    );
    txt(
      c,
      '−0.020',
      Offset(x0 - 22, y(-20)),
      size: 7.5,
      color: AppColors.amberText,
      bold: true,
    );
    line(
      c,
      Offset(x0 - 6, y(-7)),
      Offset(sx, y(-7)),
      AppColors.amberDark.withValues(alpha: .5),
      width: 1,
    );
    line(
      c,
      Offset(x0 - 6, y(-20)),
      Offset(sx, y(-20)),
      AppColors.amberDark.withValues(alpha: .5),
      width: 1,
    );
    if (step == 2) {
      arrow(
        c,
        Offset(sx + sw + 10, y(-20)),
        Offset(sx + sw + 10, y(-7)),
        AppColors.amberDark,
        width: 1.4,
      );
      txt(
        c,
        'tol. 0.013',
        Offset(sx + sw + 36, y(-13.5)),
        size: 8,
        color: AppColors.amberText,
        bold: true,
      );
      return;
    }
    // Step 4: the smallest and the biggest gap.
    arrow(
      c,
      Offset(sx - 12, y(-7)),
      Offset(sx - 12, y(0)),
      AppColors.green,
      width: 1.6,
    );
    txt(
      c,
      'min gap 0.007',
      Offset(sx - 44, y(-3.5) + 14),
      size: 8,
      color: AppColors.green,
      bold: true,
    );
    arrow(
      c,
      Offset(sx + sw + 12, y(-20)),
      Offset(sx + sw + 12, y(21)),
      AppColors.red,
      width: 1.6,
    );
    line(
      c,
      Offset(hx + hw, y(21)),
      Offset(sx + sw + 18, y(21)),
      AppColors.red.withValues(alpha: .5),
      width: 1,
    );
    txt(
      c,
      'max gap',
      Offset(sx + sw + 40, y(12)),
      size: 8,
      color: AppColors.red,
      bold: true,
    );
    txt(
      c,
      '0.041',
      Offset(sx + sw + 40, y(12) + 11),
      size: 8,
      color: AppColors.red,
      bold: true,
    );
  }
}

// ===========================================================================
// Stress–strain curve with every point named (material properties lesson)
// ===========================================================================

/// A full stress–strain curve drawn point by point, with each point lettered and named,
/// the elastic slope E, the yield and strength levels on the stress axis, and the stage bands on top.
class LabelledCurveAnim extends StatefulWidget {
  const LabelledCurveAnim({super.key});
  @override
  State<LabelledCurveAnim> createState() => _LabelledCurveAnimState();
}

class _LabelledCurveAnimState extends AnimState<LabelledCurveAnim> {
  bool steel = true;
  double p = 0; // 0..1 of the curve drawn

  static const _o = Offset(40, 215); // origin of the plot
  static const _xEnd = 308.0;

  @override
  void tick(double dt) {
    p = math.min(1, p + dt / 8);
  }

  double get slope => steel
      ? (215 - 105) / 28
      : (215 - 125) / 32; // px of stress per px of strain on the elastic line

  /// The curve as a list of points, plus the named points on it.
  ({List<Offset> pts, Map<String, Offset> named}) _curve() {
    final pts = <Offset>[];
    final named = <String, Offset>{};
    void seg(int n, Offset Function(double t) f, {bool first = false}) {
      for (var i = first ? 0 : 1; i <= n; i++) {
        pts.add(f(i / n));
      }
    }

    if (steel) {
      const a = Offset(68, 105),
          b = Offset(71, 96),
          cUp = Offset(74, 88),
          d = Offset(78, 100),
          g = Offset(112, 97);
      const e = Offset(195, 40), f = Offset(268, 72);
      seg(20, (t) => Offset.lerp(_o, a, t)!, first: true);
      seg(
        6,
        (t) => Offset(
          a.dx + (b.dx - a.dx) * t,
          a.dy + (b.dy - a.dy) * math.sqrt(t),
        ),
      );
      seg(6, (t) => Offset.lerp(b, cUp, t)!);
      seg(5, (t) => Offset.lerp(cUp, d, t)!);
      seg(
        20,
        (t) => Offset(
          d.dx + (g.dx - d.dx) * t,
          d.dy + (g.dy - d.dy) * t + 1.6 * math.sin(t * math.pi * 4),
        ),
      );
      seg(
        40,
        (t) => Offset(
          g.dx + (e.dx - g.dx) * t,
          g.dy - (g.dy - e.dy) * math.sin(t * math.pi / 2),
        ),
      );
      seg(
        30,
        (t) => Offset(
          e.dx + (f.dx - e.dx) * t,
          e.dy + (f.dy - e.dy) * math.pow(t, 1.7),
        ),
      );
      named.addAll({'A': a, 'B': b, 'C': cUp, 'D': d, 'E': e, 'F': f});
    } else {
      const a = Offset(72, 125), e = Offset(195, 62), f = Offset(250, 80);
      seg(20, (t) => Offset.lerp(_o, a, t)!, first: true);
      seg(
        50,
        (t) => Offset(
          a.dx + (e.dx - a.dx) * t,
          e.dy + (a.dy - e.dy) * math.pow(1 - t, 3.2),
        ),
      );
      seg(
        30,
        (t) => Offset(
          e.dx + (f.dx - e.dx) * t,
          e.dy + (f.dy - e.dy) * math.pow(t, 1.7),
        ),
      );
      // 0.2 % proof stress: where a line parallel to the elastic line, starting 0.2 % along the strain axis, meets the curve.
      const off = 12.0;
      for (final q in pts.skip(21)) {
        if (q.dy <= _o.dy - slope * (q.dx - _o.dx - off)) {
          named['P'] = q;
          break;
        }
      }
      named.addAll({'A': a, 'E': e, 'F': f});
    }
    return (pts: pts, named: named);
  }

  List<(String, String)> get _legend => steel
      ? const [
          ('A', 'Proportional limit'),
          ('B', 'Elastic limit'),
          ('C', 'Upper yield point (ReH)'),
          ('D', 'Lower yield point (ReL)'),
          ('E', 'Ultimate tensile strength (Rm)'),
          ('F', 'Fracture'),
        ]
      : const [
          ('A', 'Proportional limit'),
          ('P', '0.2 % proof stress (Rp0.2)'),
          ('E', 'Ultimate tensile strength (Rm)'),
          ('F', 'Fracture'),
        ];

  /// Which named points the moving dot has passed.
  Set<String> _reached(List<Offset> pts, Map<String, Offset> named) {
    final at = pts[(p * (pts.length - 1)).round()];
    return {
      for (final e in named.entries)
        if (e.value.dx <= at.dx + .01 && (e.key != 'F' || p >= 1)) e.key,
    };
  }

  @override
  Widget build(BuildContext context) {
    final c = _curve();
    final r = _reached(c.pts, c.named);
    final String caption;
    if (steel) {
      caption = r.contains('F')
          ? 'F · Fracture: the bar breaks in the neck. The stretch that stays after breaking is the elongation A %.'
          : r.contains('E')
          ? 'E → F · Necking: past the ultimate strength Rm one spot gets thinner and the force drops.'
          : r.contains('D')
          ? 'D → E · Strain hardening: the steel gets stronger as it stretches, up to the highest stress, Rm.'
          : r.contains('C')
          ? 'C → D · Yield: at the upper yield point ReH the steel suddenly gives, drops to the lower yield point ReL and stretches at almost constant stress.'
          : r.contains('A')
          ? 'A → B · Elastic limit: the line bends slightly, but the bar still springs fully back when unloaded.'
          : 'O → A · Proportional limit: a straight line, σ = E × ε. The slope of this line is Young\'s modulus E.';
    } else {
      caption = r.contains('F')
          ? 'F · Fracture. Aluminium stretches less than mild steel before it breaks.'
          : r.contains('E')
          ? 'E → F · Necking after the ultimate strength Rm, then fracture.'
          : r.contains('P')
          ? 'P · No clear yield point, so we draw a line parallel to the elastic line from 0.2 % strain. Where it cuts the curve is Rp0.2.'
          : r.contains('A')
          ? 'A → P · The curve bends smoothly into the plastic region with no sudden yield.'
          : 'O → A · Proportional limit: a straight line, σ = E × ε. Aluminium\'s line is less steep: E is a third of steel\'s.';
    }
    return AnimFrame(
      label: 'Labelled stress strain curve',
      height: 250,
      painter: (cv) => _paint(cv, c.pts, c.named, r),
      caption: caption,
      controls: [
        choice(
          'Mild steel',
          steel,
          () => setState(() {
            steel = true;
            p = 0;
          }),
        ),
        choice(
          'Aluminium',
          !steel,
          () => setState(() {
            steel = false;
            p = 0;
          }),
        ),
        actionButton('Draw again', Icons.replay, () => setState(() => p = 0)),
      ],
    );
  }

  void _dashed(Canvas c, Offset a, Offset b, Color color, {double w = 1}) {
    final len = (b - a).distance;
    final dir = (b - a) / len;
    for (var s = 0.0; s < len; s += 6) {
      line(c, a + dir * s, a + dir * math.min(len, s + 3.5), color, width: w);
    }
  }

  void _left(
    Canvas c,
    String s,
    Offset at, {
    double size = 8.5,
    Color color = AppColors.ink,
    bool bold = false,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: s,
        style: TextStyle(
          fontSize: size,
          color: color,
          fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
          fontFamily: appFont,
          fontFamilyFallback: appFontFallback,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(c, at - Offset(0, tp.height / 2));
  }

  void _paint(
    Canvas c,
    List<Offset> pts,
    Map<String, Offset> named,
    Set<String> reached,
  ) {
    final blue = AppColors.primary;
    // Stage bands on top
    final bands = steel
        ? [
            (40.0, 73.0, 'Elastic', AppColors.blueSoft),
            (73.0, 112.0, 'Yield', AppColors.amberSoft),
            (112.0, 195.0, 'Strain hardening', AppColors.greenSoft),
            (195.0, 268.0, 'Necking', AppColors.redSoft),
          ]
        : [
            (40.0, 72.0, 'Elastic', AppColors.blueSoft),
            (72.0, 195.0, 'Plastic (hardening)', AppColors.greenSoft),
            (195.0, 250.0, 'Necking', AppColors.redSoft),
          ];
    for (final b in bands) {
      box(c, Rect.fromLTRB(b.$1 + .5, 4, b.$2 - .5, 18), fill: b.$4, radius: 4);
      txt(
        c,
        b.$3,
        Offset((b.$1 + b.$2) / 2, 11),
        size: 7.5,
        bold: true,
        color: AppColors.ink,
        maxWidth: b.$2 - b.$1,
      );
    }
    // Light shading: elastic region and plastic region
    c.drawRect(
      Rect.fromLTRB(_o.dx, 22, bands.first.$2, _o.dy),
      Paint()..color = const Color(0x0F2456F5),
    );

    // Axes
    line(c, _o, const Offset(_xEnd, 215), AppColors.ink, width: 1.3);
    line(c, _o, const Offset(40, 24), AppColors.ink, width: 1.3);
    txt(
      c,
      'Stress σ',
      const Offset(20, 27),
      size: 8,
      bold: true,
      color: AppColors.grey,
    );
    txt(
      c,
      'Strain ε →',
      const Offset(240, 226),
      size: 8,
      bold: true,
      color: AppColors.grey,
    );
    txt(
      c,
      'O',
      _o + const Offset(-7, 8),
      size: 9,
      bold: true,
      color: AppColors.ink,
    );

    // Levels on the stress axis
    void level(String key, String label) {
      final q = named[key];
      if (q == null) return;
      _dashed(c, Offset(_o.dx, q.dy), q, AppColors.placeholder);
      txt(
        c,
        label,
        Offset(_o.dx - 17, q.dy),
        size: 7.5,
        bold: true,
        color: reached.contains(key) ? blue : AppColors.grey,
      );
    }

    if (steel) {
      level('C', 'ReH');
      level('D', 'ReL');
    } else {
      level('P', 'Rp0.2');
    }
    level('E', 'Rm');

    // 0.2 % offset line (aluminium)
    if (!steel && named['P'] != null) {
      const x0 = 52.0;
      final q = named['P']!;
      _dashed(
        c,
        const Offset(x0, 215),
        q + Offset((q.dx - x0) * .15, -(q.dx - x0) * .15 * slope),
        AppColors.orange,
        w: 1.2,
      );
      txt(
        c,
        '0.2 %',
        const Offset(x0, 223),
        size: 7,
        bold: true,
        color: AppColors.orange,
      );
    }

    // Slope triangle for E on the elastic line
    final t1 = Offset(48, 215 - slope * 8),
        t2 = Offset(60, 215 - slope * 8),
        t3 = Offset(60, 215 - slope * 20);
    line(c, t1, t2, AppColors.grey, width: 1);
    line(c, t2, t3, AppColors.grey, width: 1);
    _left(
      c,
      'slope = E',
      Offset(64, 215 - slope * 14),
      size: 8,
      color: AppColors.grey,
      bold: true,
    );

    // Elongation after fracture: the elastic part springs back along a line parallel to O–A.
    final f = named['F']!;
    final fx = f.dx + (215 - f.dy) / slope;
    if (reached.contains('F')) {
      _dashed(c, f, Offset(fx, 215), AppColors.red);
      txt(
        c,
        'A %',
        Offset(fx, 224),
        size: 7.5,
        bold: true,
        color: AppColors.red,
      );
    }

    // The whole curve faint, the drawn part strong, and the moving dot.
    poly(c, pts, AppColors.line, width: 2.4);
    final n = (p * (pts.length - 1)).round();
    if (n > 0) poly(c, pts.sublist(0, n + 1), blue, width: 2.6);
    c.drawCircle(pts[n], 4.5, Paint()..color = blue);
    c.drawCircle(pts[n], 2, Paint()..color = Colors.white);

    // Named points
    const labelOff = {
      'A': Offset(-9, -2),
      'B': Offset(-9, -4),
      'C': Offset(0, -9),
      'D': Offset(7, 7),
      'E': Offset(0, -9),
      'F': Offset(8, -4),
      'P': Offset(-2, -10),
    };
    for (final e in named.entries) {
      final on = reached.contains(e.key);
      c.drawCircle(
        e.value,
        3,
        Paint()..color = on ? AppColors.orange : AppColors.placeholder,
      );
      txt(
        c,
        e.key,
        e.value + labelOff[e.key]!,
        size: 9.5,
        bold: true,
        color: on ? AppColors.orange : AppColors.grey,
      );
    }

    // Legend under the curve
    final items = _legend;
    var y = steel ? 122.0 : 138.0;
    for (final (k, name) in items) {
      final on = reached.contains(k);
      box(
        c,
        Rect.fromCenter(center: Offset(118, y), width: 13, height: 12),
        fill: on ? AppColors.orange : AppColors.inkSoft,
        radius: 3,
      );
      txt(
        c,
        k,
        Offset(118, y),
        size: 8,
        bold: true,
        color: on ? Colors.white : AppColors.grey,
      );
      _left(
        c,
        name,
        Offset(128, y),
        size: 8.5,
        color: on ? AppColors.ink : AppColors.grey,
        bold: on,
      );
      y += 13;
    }
  }
}

// ===========================================================================
// Vectors: components of a force, and adding two forces
// ===========================================================================

class VectorAnim extends StatefulWidget {
  const VectorAnim({super.key, this.adding = false});
  final bool adding;
  @override
  State<VectorAnim> createState() => _VectorAnimState();
}

class _VectorAnimState extends AnimState<VectorAnim> {
  late bool adding = widget.adding;
  double f = 80, theta = 30; // components mode
  double phi = 90; // adding mode: angle between the two forces
  static const f1 = 40.0, f2 = 30.0;

  double get _rad => theta * math.pi / 180;
  double get _r => math.sqrt(
    f1 * f1 + f2 * f2 + 2 * f1 * f2 * math.cos(phi * math.pi / 180),
  );

  @override
  void tick(double dt) {}

  @override
  Widget build(BuildContext context) => AnimFrame(
    label: 'Vector animation',
    height: 200,
    painter: _paint,
    caption: adding
        ? 'Two forces, 40 N and ${_n(f2, 0)} N, at ${_n(phi, 0)}° to each other. Put them head to tail: the result R goes from the start of the first '
              'to the tip of the second. R = ${_n(_r)} N. Only at 0° do the numbers simply add (70 N); at 180° they cancel to 10 N. '
              'A scalar such as mass has no direction: 40 kg + 30 kg is always 70 kg.'
        : 'A force of ${_n(f, 0)} N at ${_n(theta, 0)}° splits into a horizontal part Fx = F cos θ = ${_n(f * math.cos(_rad))} N and a vertical part '
              'Fy = F sin θ = ${_n(f * math.sin(_rad))} N. The two parts together do exactly what the single force does.',
    controls: [
      Wrap(
        spacing: 8,
        children: [
          choice('Components', !adding, () => setState(() => adding = false)),
          choice(
            'Adding two forces',
            adding,
            () => setState(() => adding = true),
          ),
        ],
      ),
      if (!adding) ...[
        sliderRow(
          'Force F',
          f,
          20,
          100,
          (x) => setState(() => f = x),
          '${_n(f, 0)} N',
        ),
        sliderRow(
          'Angle θ',
          theta,
          0,
          90,
          (x) => setState(() => theta = x),
          '${_n(theta, 0)}°',
        ),
      ] else
        sliderRow(
          'Angle',
          phi,
          0,
          180,
          (x) => setState(() => phi = x),
          '${_n(phi, 0)}°',
        ),
    ],
  );

  void _dash(Canvas c, Offset a, Offset b, Color col) {
    final d = b - a;
    final len = d.distance;
    if (len < 1) return;
    final u = d / len;
    final p = Paint()
      ..color = col
      ..strokeWidth = 1.2;
    for (var s = 0.0; s < len; s += 8) {
      c.drawLine(a + u * s, a + u * math.min(s + 4, len), p);
    }
  }

  void _paint(Canvas c) => adding ? _paintAdd(c) : _paintComponents(c);

  void _paintComponents(Canvas c) {
    const o = Offset(50, 170);
    const k = 1.35; // px per N
    // Axes
    arrow(c, o, const Offset(205, 170), AppColors.grey, width: 1.2);
    arrow(c, o, const Offset(50, 22), AppColors.grey, width: 1.2);
    txt(c, 'x', const Offset(212, 170), size: 9, color: AppColors.grey);
    txt(c, 'y', const Offset(50, 14), size: 9, color: AppColors.grey);
    final tip = o + Offset(math.cos(_rad), -math.sin(_rad)) * f * k;
    final fx = Offset(tip.dx, o.dy), fy = Offset(o.dx, tip.dy);
    _dash(c, tip, fx, AppColors.grey);
    _dash(c, tip, fy, AppColors.grey);
    if (f * math.cos(_rad) > 3) arrow(c, o, fx, AppColors.blue, width: 3);
    if (f * math.sin(_rad) > 3) arrow(c, o, fy, AppColors.green, width: 3);
    arrow(c, o, tip, AppColors.red, width: 3.5);
    // Angle arc
    c.drawArc(
      Rect.fromCircle(center: o, radius: 26),
      -_rad,
      _rad,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3
        ..color = AppColors.ink,
    );
    if (theta > 8)
      txt(
        c,
        'θ',
        o + Offset(math.cos(_rad / 2), -math.sin(_rad / 2)) * 36,
        size: 10,
        bold: true,
      );
    txt(
      c,
      'F',
      tip + Offset(10, -8),
      size: 11,
      bold: true,
      color: AppColors.red,
    );
    txt(
      c,
      'Fx',
      Offset((o.dx + fx.dx) / 2, o.dy + 9),
      size: 9,
      bold: true,
      color: AppColors.blue,
    );
    txt(
      c,
      'Fy',
      Offset(o.dx - 14, (o.dy + fy.dy) / 2),
      size: 9,
      bold: true,
      color: AppColors.green,
    );
    // Numbers on the right
    txt(
      c,
      'F = ${_n(f, 0)} N',
      const Offset(268, 60),
      size: 10,
      bold: true,
      color: AppColors.red,
    );
    txt(
      c,
      'Fx = ${_n(f * math.cos(_rad))} N',
      const Offset(268, 84),
      size: 10,
      bold: true,
      color: AppColors.blue,
    );
    txt(
      c,
      'Fy = ${_n(f * math.sin(_rad))} N',
      const Offset(268, 108),
      size: 10,
      bold: true,
      color: AppColors.green,
    );
  }

  void _paintAdd(Canvas c) {
    const o = Offset(70, 150);
    const k = 2.0; // px per N
    final a = o + const Offset(f1 * k, 0);
    final rad = phi * math.pi / 180;
    final b = a + Offset(math.cos(rad), -math.sin(rad)) * f2 * k;
    arrow(c, o, a, AppColors.blue, width: 3);
    arrow(c, a, b, AppColors.green, width: 3);
    arrow(c, o, b, AppColors.red, width: 3.5);
    txt(
      c,
      '40 N',
      Offset((o.dx + a.dx) / 2, o.dy + 11),
      size: 9,
      bold: true,
      color: AppColors.blue,
    );
    txt(
      c,
      '30 N',
      b + Offset(phi > 120 ? -4 : 16, phi > 120 ? 12 : -4),
      size: 9,
      bold: true,
      color: AppColors.green,
    );
    final mid = (o + b) / 2;
    txt(
      c,
      'R = ${_n(_r)} N',
      mid + const Offset(-12, -14),
      size: 10,
      bold: true,
      color: AppColors.red,
    );
    // Scalar for comparison
    box(
      c,
      const Rect.fromLTWH(222, 20, 90, 64),
      fill: const Color(0xFFF3F4F8),
      radius: 8,
    );
    txt(
      c,
      'Scalar',
      const Offset(267, 32),
      size: 9,
      bold: true,
      color: AppColors.grey,
    );
    txt(c, '40 kg + 30 kg', const Offset(267, 52), size: 9);
    txt(c, '= 70 kg always', const Offset(267, 68), size: 9, bold: true);
  }
}

// ===========================================================================
// Shared drawing for the mechanics diagrams below
// ===========================================================================

const _boxFill = Color(0xFFD9A066), _boxEdge = Color(0xFF8B5A2B);

void _hatchFloor(Canvas c, double x0, double x1, double y) {
  line(c, Offset(x0, y), Offset(x1, y), AppColors.ink, width: 1.6);
  for (var x = x0 + 4; x < x1; x += 10) {
    line(c, Offset(x, y + 1), Offset(x - 7, y + 9), AppColors.grey, width: 1);
  }
}

void _dashLine(Canvas c, Offset a, Offset b, Color col) {
  final d = b - a;
  final len = d.distance;
  if (len < 1) return;
  final u = d / len;
  final p = Paint()
    ..color = col
    ..strokeWidth = 1.2;
  for (var s = 0.0; s < len; s += 8) {
    c.drawLine(a + u * s, a + u * math.min(s + 4, len), p);
  }
}

// ===========================================================================
// Free-body diagram: a box pulled by a rope
// ===========================================================================

class FbdAnim extends StatefulWidget {
  const FbdAnim({super.key});
  @override
  State<FbdAnim> createState() => _FbdAnimState();
}

/// Three views of one problem: the real scene (the box really slides when the pull wins),
/// a step-by-step build-up of the free-body diagram, and the finished diagram with
/// the pull split into its parts, the net force and a "who wins" meter.
class _FbdAnimState extends AnimState<FbdAnim> {
  int mode = 1; // 0 real, 1 step by step, 2 full diagram
  double pull = 117;
  double x = 0, v = 0; // slide of the box in the real scene (px, px/s)
  double stepT = 0; // time inside the step-by-step view
  static const m = 20.0, mu = .4, th = 30 * math.pi / 180;
  double get w => m * 9.81;
  double get n => math.max(0, w - pull * math.sin(th));
  double get fx => pull * math.cos(th);
  double get fy => pull * math.sin(th);
  double get fmax => mu * n;
  bool get slides => fx > fmax + .01;
  double get fric => math.min(fx, fmax);
  double get net => slides ? fx - fmax : 0;
  int get step => math.min(6, (stepT / 1.8).floor());

  static const _steps = [
    '1. Cut the box free: draw it on its own, without the floor or the rope.',
    '2. Weight W acts down from the centre of mass: W = m × g.',
    '3. The floor pushes up with the normal force N where they touch.',
    '4. The rope pulls with F at 30°. Split it: F cos 30° along the floor, F sin 30° lifting up.',
    '5. Friction f acts along the floor, against the way the box wants to move.',
    '6. Add the forces in each direction. The leftover (net) force moves the box.',
    '',
  ];

  @override
  void tick(double dt) {
    if (mode == 1) stepT += dt;
    if (mode == 0) {
      if (!slides) {
        x = 0;
        v = 0;
      } else {
        v += net / m * 8 * dt; // scaled px/s²
        x += v * dt;
        if (x > 95) {
          x = 0;
          v = 0;
        }
      }
    }
  }

  void _setMode(int k) => setState(() {
        mode = k;
        stepT = 0;
        x = 0;
        v = 0;
      });

  String get _verdict => slides
      ? 'It slides: ${_n(fx, 0)} N along the floor beats the ${_n(fmax, 0)} N friction can give, net force ${_n(net, 0)} N → a = ${_n(net / m, 2)} m/s².'
      : 'It stays still: the ${_n(fx, 0)} N along the floor is less than the ${_n(fmax, 0)} N friction can give, so friction matches it exactly.';

  @override
  Widget build(BuildContext context) => AnimFrame(
        label: 'Free-body diagram animation',
        height: 210,
        painter: _paint,
        caption: switch (mode) {
          0 => 'The real scene: a 20 kg box pulled by a rope at 30°. ${slides ? 'The pull is strong enough, so the box slides.' : 'The box does not move yet: pull harder with the slider.'} '
              'From this picture alone you cannot calculate anything; switch to the free-body diagram.',
          1 => step < 6 ? _steps[step] : 'Done. ΣFy = 0 gives N = W − F sin 30° = ${_n(n, 0)} N. $_verdict',
          _ => 'Vertical: N + F sin 30° = W → N = ${_n(w, 0)} − ${_n(fy, 0)} = ${_n(n, 0)} N. '
              'Horizontal: $_verdict',
        },
        controls: [
          Wrap(spacing: 8, runSpacing: 8, children: [
            choice('Real situation', mode == 0, () => _setMode(0)),
            choice('Step by step', mode == 1, () => _setMode(1)),
            choice('Free-body diagram', mode == 2, () => _setMode(2)),
          ]),
          sliderRow('Rope pull', pull, 0, 200, (x) => setState(() => pull = x), '${_n(pull, 0)} N'),
        ],
      );

  void _pill(Canvas c, Offset at, String s, Color col) {
    final r = Rect.fromCenter(center: at, width: 7.0 * s.length + 14, height: 18);
    box(c, r, fill: col.withValues(alpha: .14), stroke: col, radius: 9, width: 1.2);
    txt(c, s, at, size: 9, bold: true, color: col);
  }

  void _paint(Canvas c) {
    final dir = Offset(math.cos(th), -math.sin(th));
    if (mode == 0) {
      final b = Rect.fromLTWH(40 + x, 92, 70, 50);
      _hatchFloor(c, 10, 310, b.bottom);
      // Speed lines behind a sliding box
      if (v > 4) {
        for (var k = 0; k < 3; k++) {
          line(c, Offset(b.left - 8 - k * 7, b.top + 12 + k * 12), Offset(b.left - 26 - k * 7, b.top + 12 + k * 12), AppColors.muted, width: 1.5);
        }
      }
      box(c, b, fill: _boxFill, stroke: _boxEdge, radius: 4);
      txt(c, '20 kg', b.center, size: 11, bold: true);
      final hook = Offset(b.right, b.center.dy);
      final hand = hook + dir * 105;
      line(c, hook, hand, const Color(0xFF6B5B45), width: 2.2);
      c.drawCircle(hand, 7, Paint()..color = const Color(0xFFE0B08A));
      txt(c, 'pull ${_n(pull, 0)} N', hand + const Offset(0, -16), size: 9, color: AppColors.grey);
      _pill(c, const Offset(250, 22), slides ? 'MOVING →' : 'NOT MOVING', slides ? AppColors.green : AppColors.red);
      return;
    }
    final b = const Rect.fromLTWH(85, 62, 70, 50);
    final ctr = b.center;
    const k = .33; // px per N
    final show = mode == 2 ? 6 : step;
    final pulse = 0.5 + 0.5 * math.sin(time * 6);
    bool isNew(int s) => mode == 1 && step == s;
    double wd(int s) => isNew(s) ? 3 + 1.5 * pulse : 3;

    // 1 the body alone
    box(c, b, fill: _boxFill.withValues(alpha: .35), stroke: _boxEdge, radius: 4);
    c.drawCircle(ctr, 2.5, Paint()..color = AppColors.ink);
    if (mode == 1 && step == 0) {
      _dashLine(c, Offset(40, b.bottom), Offset(200, b.bottom), AppColors.muted);
      txt(c, 'floor and rope removed', Offset(ctr.dx, b.bottom + 16), size: 9, color: AppColors.grey);
    }
    // 2 weight
    if (show >= 1) {
      arrow(c, ctr + const Offset(-12, 0), ctr + Offset(-12, w * k), AppColors.red, width: wd(1));
      txt(c, 'W = ${_n(w, 0)} N', ctr + Offset(-46, w * k - 4), size: 9.5, bold: true, color: AppColors.red);
    }
    // 3 normal force
    if (show >= 2 && n > 1) {
      arrow(c, Offset(ctr.dx + 14, b.bottom + n * k), Offset(ctr.dx + 14, b.bottom), AppColors.blue, width: wd(2));
      txt(c, 'N = ${_n(n, 0)} N', Offset(ctr.dx + 48, b.bottom + n * k - 4), size: 9.5, bold: true, color: AppColors.blue);
    }
    // 4 pull and its two parts
    if (show >= 3 && pull > 1) {
      final hook = Offset(b.right, ctr.dy);
      final tip = hook + dir * pull * k;
      _dashLine(c, hook, Offset(tip.dx, hook.dy), AppColors.green);
      _dashLine(c, Offset(tip.dx, hook.dy), tip, AppColors.green);
      txt(c, 'F cos30° = ${_n(fx, 0)}', Offset((hook.dx + tip.dx) / 2 + 4, hook.dy + 10), size: 8, color: AppColors.green);
      txt(c, 'F sin30°', Offset(tip.dx + 24, (hook.dy + tip.dy) / 2), size: 8, color: AppColors.green);
      arrow(c, hook, tip, AppColors.green, width: wd(3));
      txt(c, 'F', tip + const Offset(6, -8), size: 11, bold: true, color: AppColors.green);
    }
    // 5 friction
    if (show >= 4 && fric > 1) {
      final y = b.bottom + 3;
      arrow(c, Offset(b.left + 10, y), Offset(b.left + 10 - fric * k, y), AppColors.orange, width: wd(4));
      txt(c, 'f = ${_n(fric, 0)} N', Offset(b.left + 4 - fric * k - 14, y + 12), size: 9.5, bold: true, color: AppColors.orange);
    }
    // 6 result: net force and the tug-of-war meter
    if (show >= 5) {
      if (slides) {
        arrow(c, Offset(ctr.dx - 10, b.top - 14), Offset(ctr.dx - 10 + 14 + net * .5, b.top - 14), AppColors.violet, width: wd(5) + 1);
        txt(c, 'net ${_n(net, 0)} N', Offset(ctr.dx + 6 + net * .25, b.top - 26), size: 9.5, bold: true, color: AppColors.violet);
      }
      // Meter on the right: pull along the floor vs most friction can give
      const mx = 232.0, my = 70.0, mw = 76.0;
      final full = math.max(math.max(fx, fmax), 1);
      txt(c, 'Along the floor', const Offset(mx + mw / 2, my - 14), size: 9, bold: true);
      box(c, const Rect.fromLTWH(mx, my, mw, 10), fill: AppColors.inkSoft, radius: 4);
      box(c, Rect.fromLTWH(mx, my, mw * fx / full, 10), fill: AppColors.green, radius: 4);
      txt(c, 'pull ${_n(fx, 0)} N', const Offset(mx + mw / 2, my + 20), size: 8.5, color: AppColors.green);
      box(c, const Rect.fromLTWH(mx, my + 32, mw, 10), fill: AppColors.inkSoft, radius: 4);
      box(c, Rect.fromLTWH(mx, my + 32, mw * fmax / full, 10), fill: AppColors.orange, radius: 4);
      txt(c, 'max friction ${_n(fmax, 0)} N', Offset(mx + mw / 2, my + 52), size: 8.5, color: AppColors.orange);
      _pill(c, const Offset(mx + mw / 2, my + 78), slides ? 'SLIDES →' : 'STAYS', slides ? AppColors.green : AppColors.red);
    }
    if (mode == 1) {
      // Progress dots for the six steps
      for (var s = 0; s < 6; s++) {
        c.drawCircle(Offset(20 + s * 14, 14), 4, Paint()..color = s <= step ? AppColors.primary : AppColors.inkSoft);
      }
      if (step >= 6) txt(c, 'replay: tap Step by step', const Offset(250, 196), size: 8, color: AppColors.grey);
    }
  }
}

// ===========================================================================
// Trapezoidal motion profile: speed against time
// ===========================================================================

class ProfileAnim extends StatefulWidget {
  const ProfileAnim({super.key});
  @override
  State<ProfileAnim> createState() => _ProfileAnimState();
}

class _ProfileAnimState extends AnimState<ProfileAnim> {
  double ta = 1 / 3; // acceleration time (s); the move takes 1 s
  static const total = 1.0, dist = .5;
  double get vmax => dist / (total - ta);
  double get acc => vmax / ta;

  @override
  void tick(double dt) {}

  double _v(double t) {
    if (t <= 0 || t >= total) return 0;
    if (t < ta) return vmax * t / ta;
    if (t > total - ta) return vmax * (total - t) / ta;
    return vmax;
  }

  @override
  Widget build(BuildContext context) => AnimFrame(
    label: 'Motion profile animation',
    height: 200,
    painter: _paint,
    caption:
        'A 0.5 m move in 1 s. Speed up for ${_n(ta, 2)} s, run, slow down for ${_n(ta, 2)} s. Top speed ${_n(vmax, 2)} m/s, '
        'acceleration ${_n(acc, 1)} m/s². The shaded area under the line is the distance. '
        '${ta < .25
            ? 'Short ramps: low top speed but very high acceleration, so a big motor torque.'
            : ta > .45
            ? 'Almost a triangle: the highest top speed.'
            : 'The ⅓–⅓–⅓ profile is a good balance between top speed and acceleration.'}',
    controls: [
      sliderRow(
        'Ramp time',
        ta,
        .1,
        .5,
        (x) => setState(() => ta = x),
        '${_n(ta, 2)} s',
      ),
    ],
  );

  void _paint(Canvas c) {
    const o = Offset(46, 172);
    const sx = 210.0; // px per s
    const sy = 120.0; // px per m/s
    arrow(c, o, const Offset(280, 172), AppColors.grey, width: 1.2);
    arrow(c, o, const Offset(46, 14), AppColors.grey, width: 1.2);
    txt(c, 't (s)', const Offset(290, 172), size: 8, color: AppColors.grey);
    txt(c, 'v (m/s)', const Offset(46, 6), size: 8, color: AppColors.grey);
    Offset pt(double t, double v) => o + Offset(t * sx, -v * sy);
    final shape = Path()
      ..moveTo(o.dx, o.dy)
      ..lineTo(pt(ta, vmax).dx, pt(ta, vmax).dy)
      ..lineTo(pt(total - ta, vmax).dx, pt(total - ta, vmax).dy)
      ..lineTo(pt(total, 0).dx, pt(total, 0).dy)
      ..close();
    c.drawPath(shape, Paint()..color = AppColors.blue.withValues(alpha: .14));
    c.drawPath(
      shape,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = AppColors.blue,
    );
    txt(
      c,
      'area = distance = 0.5 m',
      pt(total / 2, vmax / 2),
      size: 9,
      bold: true,
      color: AppColors.blue,
    );
    // Phase labels and ticks
    for (final t in [ta, total - ta, total]) {
      line(
        c,
        pt(t, 0),
        pt(t, 0) + const Offset(0, 4),
        AppColors.grey,
        width: 1,
      );
      txt(
        c,
        _n(t, 2),
        pt(t, 0) + const Offset(0, 11),
        size: 7.5,
        color: AppColors.grey,
      );
    }
    txt(
      c,
      'speed up',
      pt(ta / 2, 0) + const Offset(0, -10),
      size: 7.5,
      color: AppColors.green,
    );
    txt(
      c,
      'slow down',
      pt(total - ta / 2, 0) + const Offset(0, -10),
      size: 7.5,
      color: AppColors.red,
    );
    _dashLine(c, pt(0, vmax), pt(ta, vmax), AppColors.grey);
    txt(
      c,
      _n(vmax, 2),
      pt(0, vmax) + const Offset(-16, 0),
      size: 8,
      color: AppColors.ink,
    );
    // Moving dot, looping with a short pause
    final t = (time % 1.6).clamp(0.0, total);
    c.drawCircle(pt(t, _v(t)), 5, Paint()..color = AppColors.red);
  }
}

// ===========================================================================
// Tension, compression and shear
// ===========================================================================

class LoadTypesAnim extends StatefulWidget {
  const LoadTypesAnim({super.key});
  @override
  State<LoadTypesAnim> createState() => _LoadTypesAnimState();
}

class _LoadTypesAnimState extends AnimState<LoadTypesAnim> {
  int mode = 0; // 0 tension, 1 compression, 2 shear
  double kn = 6;
  static const area = 100.0; // mm²
  double get stress => kn * 1000 / area;

  @override
  void tick(double dt) {}

  @override
  Widget build(BuildContext context) => AnimFrame(
    label: 'Tension, compression and shear animation',
    height: 190,
    painter: _paint,
    caption: switch (mode) {
      0 =>
        'Tension: the forces pull the bar apart. It gets a little longer and thinner (drawn much bigger here). '
            'σ = F ÷ A = ${_n(kn * 1000, 0)} N ÷ 100 mm² = ${_n(stress, 0)} MPa. Examples: a crane rope, a bolt, a tie rod.',
      1 =>
        'Compression: the forces squeeze the bar. It gets shorter and fatter. σ = ${_n(stress, 0)} MPa. '
            'Examples: a column, a press ram. Long thin parts can buckle sideways before the material fails.',
      _ =>
        'Shear: the forces act along the face and try to slide one layer over the next, like scissors. '
            'τ = F ÷ A = ${_n(stress, 0)} MPa. Examples: a pin in a clevis, a key in a shaft, a bolt in a lap joint.',
    },
    controls: [
      Wrap(
        spacing: 8,
        children: [
          choice('Tension', mode == 0, () => setState(() => mode = 0)),
          choice('Compression', mode == 1, () => setState(() => mode = 1)),
          choice('Shear', mode == 2, () => setState(() => mode = 2)),
        ],
      ),
      sliderRow(
        'Force',
        kn,
        0,
        12,
        (x) => setState(() => kn = x),
        '${_n(kn, 1)} kN',
      ),
    ],
  );

  void _paint(Canvas c) {
    final e = kn / 12; // 0..1, exaggerated deformation
    const cy = 90.0;
    if (mode < 2) {
      final sign = mode == 0 ? 1.0 : -1.0;
      final len = 150 + sign * 30 * e;
      final h = 34 - sign * 8 * e;
      final r = Rect.fromCenter(
        center: const Offset(160, cy),
        width: len,
        height: h,
      );
      _dashLine(
        c,
        const Offset(85, cy - 17),
        const Offset(85, cy + 17),
        AppColors.grey,
      );
      _dashLine(
        c,
        const Offset(235, cy - 17),
        const Offset(235, cy + 17),
        AppColors.grey,
      );
      box(c, r, fill: cSteel, stroke: cSteelDark, radius: 3);
      final al = 18 + 30 * e;
      if (mode == 0) {
        arrow(
          c,
          Offset(r.left, cy),
          Offset(r.left - al, cy),
          AppColors.red,
          width: 3,
        );
        arrow(
          c,
          Offset(r.right, cy),
          Offset(r.right + al, cy),
          AppColors.red,
          width: 3,
        );
      } else {
        arrow(
          c,
          Offset(r.left - al - 4, cy),
          Offset(r.left - 4, cy),
          AppColors.red,
          width: 3,
        );
        arrow(
          c,
          Offset(r.right + al + 4, cy),
          Offset(r.right + 4, cy),
          AppColors.red,
          width: 3,
        );
      }
      txt(
        c,
        'F',
        Offset(r.left - al / 2 - 4, cy - 12),
        size: 10,
        bold: true,
        color: AppColors.red,
      );
      txt(
        c,
        'F',
        Offset(r.right + al / 2 + 4, cy - 12),
        size: 10,
        bold: true,
        color: AppColors.red,
      );
      txt(
        c,
        'original length',
        const Offset(160, cy + 34),
        size: 8,
        color: AppColors.grey,
      );
      txt(
        c,
        mode == 0 ? 'longer, thinner' : 'shorter, fatter',
        const Offset(160, cy - 30),
        size: 9,
        bold: true,
        color: AppColors.ink,
      );
    } else {
      // A block fixed at the bottom, pushed sideways at the top: it skews.
      const bottom = 140.0, top = 60.0, x0 = 110.0, x1 = 210.0;
      final s = 28 * e;
      _hatchFloor(c, 70, 250, bottom);
      _dashLine(
        c,
        const Offset(x0, top),
        const Offset(x0, bottom),
        AppColors.grey,
      );
      _dashLine(
        c,
        const Offset(x0, top),
        const Offset(x1, top),
        AppColors.grey,
      );
      final p = Path()
        ..moveTo(x0, bottom)
        ..lineTo(x1, bottom)
        ..lineTo(x1 + s, top)
        ..lineTo(x0 + s, top)
        ..close();
      c.drawPath(p, Paint()..color = cSteel);
      c.drawPath(
        p,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = cSteelDark,
      );
      arrow(
        c,
        Offset(x0 + s - 50, top - 10),
        Offset(x0 + s + 10, top - 10),
        AppColors.red,
        width: 3,
      );
      txt(
        c,
        'F',
        Offset(x0 + s - 54, top - 22),
        size: 10,
        bold: true,
        color: AppColors.red,
      );
      arrow(
        c,
        Offset(x1 + 50, bottom + 14),
        Offset(x1 - 10, bottom + 14),
        AppColors.red,
        width: 3,
      );
      txt(
        c,
        'F (from the base)',
        Offset(x1 + 30, bottom + 26),
        size: 8,
        color: AppColors.red,
      );
      txt(
        c,
        'layers slide',
        const Offset(160, 100),
        size: 9,
        bold: true,
        color: AppColors.ink,
      );
    }
  }
}

// ===========================================================================
// Friction on a slope
// ===========================================================================

class SlopeAnim extends StatefulWidget {
  const SlopeAnim({super.key});
  @override
  State<SlopeAnim> createState() => _SlopeAnimState();
}

class _SlopeAnimState extends AnimState<SlopeAnim> {
  double deg = 15, mu = .4;
  double s = 0, v = 0; // position along the slope (m) and speed
  static const m = 10.0, g = 9.81, slopeLen = 190.0, startS = 40.0;
  double get th => deg * math.pi / 180;
  double get along => m * g * math.sin(th);
  double get maxFric => mu * m * g * math.cos(th);
  bool get slides => along > maxFric;

  void _reset() => setState(() {
    s = 0;
    v = 0;
  });

  @override
  void tick(double dt) {
    if (!slides) return;
    final pos = startS + s * 60;
    if (pos >= slopeLen - 34) return;
    v += g * (math.sin(th) - mu * math.cos(th)) * dt;
    s += v * dt;
  }

  @override
  Widget build(BuildContext context) => AnimFrame(
    label: 'Friction on a slope animation',
    height: 200,
    painter: _paint,
    caption:
        'A 10 kg block on a ${_n(deg, 0)}° slope. Down the slope: m g sin θ = ${_n(along)} N. Friction can hold at most μ m g cos θ = ${_n(maxFric)} N. '
        'tan θ = ${_n(math.tan(th), 2)} ${slides ? '> μ = ${_n(mu, 2)}, so the block slides.' : '≤ μ = ${_n(mu, 2)}, so the block stays put (friction = ${_n(along)} N).'}',
    controls: [
      sliderRow(
        'Angle θ',
        deg,
        0,
        45,
        (x) => setState(() {
          deg = x;
          s = 0;
          v = 0;
        }),
        '${_n(deg, 0)}°',
      ),
      sliderRow(
        'μ',
        mu,
        .1,
        .8,
        (x) => setState(() {
          mu = x;
          s = 0;
          v = 0;
        }),
        _n(mu, 2),
      ),
      actionButton('Reset', Icons.replay, _reset),
    ],
  );

  void _paint(Canvas c) {
    const baseY = 186.0, x0 = 40.0;
    final a = Offset(x0, baseY - slopeLen * math.sin(th));
    final b = Offset(x0 + slopeLen * math.cos(th), baseY);
    final ground = Path()
      ..moveTo(a.dx, a.dy)
      ..lineTo(b.dx, b.dy)
      ..lineTo(x0, baseY)
      ..close();
    c.drawPath(ground, Paint()..color = const Color(0xFFE8E2D0));
    line(c, a, b, AppColors.ink, width: 1.6);
    line(c, Offset(x0, baseY), Offset(300, baseY), AppColors.ink, width: 1.6);
    if (deg > 3) {
      c.drawArc(
        Rect.fromCircle(center: b, radius: 30),
        math.pi,
        -th,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = AppColors.ink,
      );
      txt(
        c,
        'θ',
        b + Offset(-40 * math.cos(th / 2), -40 * math.sin(th / 2)),
        size: 10,
        bold: true,
      );
    }
    final d = Offset(math.cos(th), math.sin(th)); // down the slope
    final nrm = Offset(math.sin(th), -math.cos(th)); // out of the slope
    const bw = 40.0, bh = 28.0;
    final p = a + d * math.min(startS + s * 60, slopeLen - 34);
    final ctr = p + nrm * (bh / 2);
    c.save();
    c.translate(ctr.dx, ctr.dy);
    c.rotate(th);
    box(
      c,
      const Rect.fromLTWH(-bw / 2, -bh / 2, bw, bh),
      fill: _boxFill,
      stroke: _boxEdge,
      radius: 3,
    );
    c.restore();
    const k = .55; // px per N
    // Weight straight down
    arrow(c, ctr, ctr + Offset(0, m * g * k), AppColors.red, width: 2.6);
    txt(
      c,
      'W',
      ctr + Offset(-10, m * g * k - 4),
      size: 10,
      bold: true,
      color: AppColors.red,
    );
    // Its part down the slope (dashed guide)
    _dashLine(c, ctr, ctr + d * along * k, AppColors.red);
    // Normal force out of the slope
    final nf = m * g * math.cos(th);
    arrow(c, p, p + nrm * nf * k, AppColors.blue, width: 2.6);
    txt(
      c,
      'N',
      p + nrm * nf * k + nrm * 9,
      size: 10,
      bold: true,
      color: AppColors.blue,
    );
    // Friction up the slope, along the contact face
    final f = slides ? maxFric : along;
    if (f > .5) {
      final fp = p - d * (bw / 2 - 4) + nrm * 2;
      arrow(c, fp, fp - d * f * k, AppColors.orange, width: 2.6);
      txt(
        c,
        'f',
        fp - d * f * k + nrm * 10,
        size: 10,
        bold: true,
        color: AppColors.orange,
      );
    }
    txt(
      c,
      slides ? 'slides' : 'stays',
      const Offset(268, 30),
      size: 12,
      bold: true,
      color: slides ? AppColors.red : AppColors.green,
    );
  }
}

// ===========================================================================
// Surface finish symbol (ISO 1302 / ISO 21920) on a drawing
// ===========================================================================

/// The three forms of the surface texture symbol, drawn on the edge of a part with Ra written on it.
class SurfaceSymbolAnim extends StatefulWidget {
  const SurfaceSymbolAnim({super.key});
  @override
  State<SurfaceSymbolAnim> createState() => _SurfaceSymbolAnimState();
}

class _SurfaceSymbolAnimState extends AnimState<SurfaceSymbolAnim> {
  int kind = 1; // 0 any process, 1 machining required, 2 no machining allowed
  int raIndex = 2;
  static const _ra = [6.3, 3.2, 1.6, 0.8, 0.4];
  static const _use = [
    'rough machining',
    'normal machining',
    'fits and seal faces',
    'bearing seats, sliding faces',
    'ground precision faces',
  ];

  @override
  Widget build(BuildContext context) {
    final ra = _ra[raIndex];
    return AnimFrame(
      label: 'Surface finish symbol',
      painter: _paint,
      caption:
          switch (kind) {
            0 => 'Basic tick (√): any process may be used. Alone, with no value, it says nothing useful; always add the Ra value. ',
            1 => 'Tick with a bar across the top: the surface MUST be machined (turned, milled, ground). This is the one you will use most. ',
            _ => 'Tick with a circle: material must NOT be removed; leave the surface as cast, forged or rolled. ',
          } +
          'The value on the long arm, Ra $ra, means the average roughness must not be more than $ra µm: $_use[raIndex]. '
              'The tip of the tick touches the surface (or an extension line from it).',
      controls: [
        choice('Any process', kind == 0, () => setState(() => kind = 0)),
        choice('Must machine', kind == 1, () => setState(() => kind = 1)),
        choice('No machining', kind == 2, () => setState(() => kind = 2)),
        sliderRow(
          'Ra',
          raIndex.toDouble(),
          0,
          4,
          (x) => setState(() => raIndex = x.round()),
          'Ra ${_ra[raIndex]} µm',
        ),
      ],
    );
  }

  void _paint(Canvas c) {
    // The part: a block whose top face carries the symbol.
    box(c, const Rect.fromLTWH(30, 112, 260, 50), fill: cSteel, radius: 2);
    txt(c, 'part', const Offset(160, 140), size: 9, color: AppColors.grey);
    txt(
      c,
      'the surface the symbol points at',
      const Offset(205, 172),
      size: 8,
      color: AppColors.grey,
    );
    // Tick: short arm at 60° on the left, long arm on the right, tip on the surface.
    const tip = Offset(120, 112);
    const h = 26.0;
    final left = tip + Offset(-h / math.tan(math.pi / 3), -h);
    final right = tip + Offset(2 * h / math.tan(math.pi / 3), -2 * h);
    const col = AppColors.ink;
    line(c, tip, left, col, width: 2);
    line(c, tip, right, col, width: 2);
    if (kind == 1)
      line(
        c,
        left,
        Offset(left.dx + (right.dx - left.dx) * 2 / 3, left.dy),
        col,
        width: 2,
      );
    if (kind == 2) {
      c.drawCircle(
        tip + const Offset(0, -h * 2 / 3),
        h / 3,
        Paint()
          ..color = col
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
    // ISO style: a horizontal line from the top of the long arm, the requirement written under it.
    final end = right + const Offset(70, 0);
    line(c, right, end, col, width: 2);
    txt(
      c,
      'Ra ${_ra[raIndex]}',
      Offset((right.dx + end.dx) / 2, right.dy + 10),
      size: 12,
      bold: true,
      color: AppColors.red,
    );
    // Labels.
    txt(
      c,
      kind == 0
          ? 'basic tick'
          : kind == 1
          ? 'bar = remove material'
          : 'circle = do not remove',
      const Offset(62, 50),
      size: 9,
      bold: true,
      color: AppColors.blue,
    );
    txt(
      c,
      'value in µm',
      Offset(end.dx + 32, right.dy + 10),
      size: 8,
      color: AppColors.grey,
    );
  }
}


/// A small eye looking along the unit vector [dir], centred at [at].
void lookingEye(Canvas c, Offset at, Offset dir) {
  // Always upright and seen from the front; only the pupil turns a little towards the view it looks at.
  c.save();
  c.translate(at.dx, at.dy);
  final lid = Path()
    ..moveTo(-9, 0)
    ..quadraticBezierTo(0, -9, 9, 0)
    ..quadraticBezierTo(0, 9, -9, 0)
    ..close();
  c.drawPath(lid, Paint()..color = Colors.white);
  c.save();
  c.clipPath(lid);
  final d = dir.distance == 0 ? Offset.zero : dir / dir.distance * 1.6;
  c.drawCircle(d, 4, Paint()..color = const Color(0xFF2F6FD6));
  c.drawCircle(d, 1.8, Paint()..color = AppColors.ink);
  c.drawCircle(d + const Offset(-1.2, -1.2), .8, Paint()..color = Colors.white);
  c.restore();
  c.drawPath(
    lid,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = AppColors.ink,
  );
  c.restore();
}

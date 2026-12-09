import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'anim_kit.dart';

// ===========================================================================
// Inductive proximity sensor
// ===========================================================================

class InductiveAnim extends StatefulWidget {
  const InductiveAnim({super.key});
  @override
  State<InductiveAnim> createState() => _InductiveAnimState();
}

class _InductiveAnimState extends AnimState<InductiveAnim> {
  int mat = 0;
  static const _mats = [('Steel', 8.0, Color(0xFF8E949A)), ('Aluminium', 3.5, Color(0xFFCFD6DD)), ('Plastic', 0.0, Color(0xFFFFFFFF))];

  double get dist => 2 + 14 * (0.5 + 0.5 * math.cos(time * 1.1));
  bool get on => dist <= _mats[mat].$2;

  @override
  Widget build(BuildContext context) {
    final m = _mats[mat];
    final caption = m.$2 == 0
        ? 'Plastic does not disturb the magnetic bubble, so the sensor never sees it.'
        : on
            ? '${m.$1} is ${dist.toStringAsFixed(1)} mm away — inside the bubble. The sensor feels it: LED ON, PLC input ON.'
            : '${m.$1} is ${dist.toStringAsFixed(1)} mm away. It is detected closer than ${m.$2} mm.';
    return AnimFrame(
      label: 'Inductive sensor animation',
      painter: _paint,
      caption: caption,
      controls: [for (final (i, x) in _mats.indexed) choice(x.$1, mat == i, () => setState(() => mat = i))],
    );
  }

  void _paint(Canvas c) {
    const face = 120.0, px = 7.0, cy = 86.0;
    // Field lobes.
    final damp = on ? .45 : 1.0;
    for (var i = 1; i <= 4; i++) {
      final r = i * 13.0 * damp;
      c.drawArc(Rect.fromCircle(center: const Offset(face, cy), radius: r), -math.pi / 2, math.pi, false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..color = AppColors.blue.withValues(alpha: .5 - i * .08 + .08 * math.sin(time * 8 - i)));
    }
    // Sensor body.
    poly(c, const [Offset(4, cy), Offset(22, cy)], AppColors.grey, width: 5);
    box(c, const Rect.fromLTWH(22, cy - 18, 92, 36), fill: AppColors.muted, stroke: AppColors.grey, radius: 3);
    for (var x = 34.0; x < 108; x += 6) {
      line(c, Offset(x, cy - 18), Offset(x + 3, cy + 18), AppColors.grey.withValues(alpha: .4), width: 1);
    }
    box(c, const Rect.fromLTWH(112, cy - 18, 8, 36), fill: AppColors.blue, radius: 2);
    led(c, const Offset(34, cy - 26), on);
    txt(c, 'M18 sensor', const Offset(68, cy + 28), size: 8.5, color: AppColors.grey);
    // Target.
    final m = _mats[mat];
    final x = face + dist * px;
    box(c, Rect.fromLTWH(x, cy - 30, 40, 60), fill: m.$3, stroke: AppColors.ink, radius: 3);
    txt(c, m.$1, Offset(x + 20, cy), size: 8, bold: true, color: AppColors.ink, maxWidth: 38);
    // Ruler.
    line(c, const Offset(face, 140), const Offset(face + 16 * px, 140), AppColors.grey, width: 1);
    for (var mm = 0; mm <= 16; mm += 2) {
      line(c, Offset(face + mm * px, 136), Offset(face + mm * px, 144), AppColors.grey, width: 1);
      txt(c, '$mm', Offset(face + mm * px, 152), size: 7.5, color: AppColors.grey);
    }
    txt(c, 'mm', Offset(face + 16 * px + 14, 152), size: 7.5, color: AppColors.grey);
    if (m.$2 > 0) {
      box(c, Rect.fromLTWH(face, 132, m.$2 * px, 4), fill: AppColors.amber, radius: 2);
      txt(c, 'detect zone', Offset(face + m.$2 * px / 2, 126), size: 7.5, color: AppColors.amberText);
    }
    // PLC input.
    box(c, const Rect.fromLTWH(262, 8, 52, 26), fill: AppColors.ink, radius: 4);
    txt(c, 'I0.0', const Offset(280, 21), size: 8.5, fixed: true, color: Colors.white);
    led(c, const Offset(303, 21), on);
  }
}

// ===========================================================================
// Capacitive level sensor
// ===========================================================================

class CapacitiveAnim extends StatefulWidget {
  const CapacitiveAnim({super.key});
  @override
  State<CapacitiveAnim> createState() => _CapacitiveAnimState();
}

class _CapacitiveAnimState extends AnimState<CapacitiveAnim> {
  bool filling = true;
  double level = .2;

  // Sensor mid-height sits at 55 % of the tank.
  bool get on => level > .55;

  @override
  void tick(double dt) {
    level = approach(level, filling ? .92 : .08, .12, dt);
  }

  @override
  Widget build(BuildContext context) {
    final caption = on
        ? 'The water is in front of the sensor. It feels the water right through the plastic wall: output ON → "tank is full enough".'
        : 'Only air in front of the sensor: output OFF. Level ${(level * 100).round()} %.';
    return AnimFrame(
      label: 'Capacitive sensor animation',
      painter: _paint,
      caption: caption,
      controls: [
        choice('Fill tank', filling, () => setState(() => filling = true)),
        choice('Empty tank', !filling, () => setState(() => filling = false)),
      ],
    );
  }

  void _paint(Canvas c) {
    const tank = Rect.fromLTWH(80, 16, 120, 150);
    final top = tank.bottom - tank.height * level;
    final surface = Path()..moveTo(tank.left, top);
    for (var x = tank.left; x <= tank.right; x += 4) {
      surface.lineTo(x, top + 2.5 * math.sin(x / 9 + time * 3));
    }
    surface
      ..lineTo(tank.right, tank.bottom)
      ..lineTo(tank.left, tank.bottom)
      ..close();
    c.drawPath(surface, Paint()..color = AppColors.blue.withValues(alpha: .35));
    box(c, tank, stroke: AppColors.grey, width: 4, radius: 4);
    txt(c, 'plastic tank', const Offset(140, 176), size: 8, color: AppColors.grey);
    // Sensor on the outside wall at 55 %.
    final sy = tank.bottom - tank.height * .55;
    box(c, Rect.fromLTWH(204, sy - 11, 56, 22), fill: AppColors.muted, stroke: AppColors.grey, radius: 3);
    box(c, Rect.fromLTWH(202, sy - 11, 6, 22), fill: AppColors.amber, radius: 2);
    led(c, Offset(252, sy - 18), on);
    poly(c, [Offset(260, sy), Offset(300, sy), Offset(300, 40)], AppColors.grey, width: 3);
    box(c, const Rect.fromLTWH(270, 12, 46, 26), fill: AppColors.ink, radius: 4);
    txt(c, 'I0.1', const Offset(286, 25), size: 8.5, fixed: true, color: Colors.white);
    led(c, const Offset(307, 25), on);
    if (on) {
      for (var i = 1; i <= 3; i++) {
        c.drawArc(Rect.fromCircle(center: Offset(204, sy), radius: i * 8.0), math.pi / 2, math.pi, false,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.5
              ..color = AppColors.amber.withValues(alpha: .7 - i * .15));
      }
    }
    txt(c, '${(level * 100).round()} %', Offset(140, math.max(top - 10, 24)), size: 10, bold: true, fixed: true, color: AppColors.blueText);
  }
}

// ===========================================================================
// Photoelectric sensors
// ===========================================================================

class PhotoAnim extends StatefulWidget {
  const PhotoAnim({super.key});
  @override
  State<PhotoAnim> createState() => _PhotoAnimState();
}

class _PhotoAnimState extends AnimState<PhotoAnim> {
  int mode = 0;
  int count = 0;
  bool _was = false;
  static const _beamX = 160.0, _w = 46.0, _spacing = 150.0, _speed = 45.0;

  /// Left edges of the boxes on the belt (top view).
  List<double> get boxes {
    final o = (time * _speed) % _spacing;
    return [for (var k = -1; k < 3; k++) o + k * _spacing - 30];
  }

  bool get blocked => boxes.any((x) => x < _beamX && x + _w > _beamX);

  @override
  void tick(double dt) {
    final b = blocked;
    if (b && !_was) count++;
    _was = b;
  }

  @override
  Widget build(BuildContext context) {
    final caption = switch (mode) {
      0 => 'Through-beam: one side shines, the other side watches. A box blocks the light → output ON. Boxes counted: $count.',
      1 => 'Retro-reflective: the sensor shines at a mirror (reflector) and sees its own light come back. A box blocks it → ON. Count: $count.',
      _ => 'Diffuse: the sensor shines down and sees light bounce off the box itself → ON. Count: $count.',
    };
    return AnimFrame(
      label: 'Photoelectric sensor animation',
      painter: _paint,
      caption: caption,
      controls: [
        choice('Through-beam', mode == 0, () => setState(() => mode = 0)),
        choice('Retro-reflective', mode == 1, () => setState(() => mode = 1)),
        choice('Diffuse', mode == 2, () => setState(() => mode = 2)),
      ],
    );
  }

  void _paint(Canvas c) {
    const belt = Rect.fromLTWH(0, 66, kW, 56);
    box(c, belt, fill: AppColors.inkSoft, radius: 0);
    for (var x = -(time * _speed) % 20; x < kW; x += 20) {
      line(c, Offset(x + 20, belt.top), Offset(x + 20, belt.bottom), AppColors.muted, width: 1);
    }
    for (final x in boxes) {
      box(c, Rect.fromLTWH(x, 72, _w, 44), fill: const Color(0xFFD9A066), stroke: const Color(0xFF8B5A2B), radius: 3);
    }
    final hit = blocked;
    final on = hit;
    const red = Color(0xFFE53935);
    final beam = Paint()
      ..strokeWidth = 2.5
      ..color = red.withValues(alpha: .8);
    // Sensor on top.
    box(c, const Rect.fromLTWH(_beamX - 20, 18, 40, 28), fill: AppColors.ink, radius: 4);
    led(c, const Offset(_beamX + 12, 26), on);
    txt(c, mode == 0 ? 'emitter' : 'sensor', const Offset(_beamX, 10), size: 8, color: AppColors.grey);
    switch (mode) {
      case 0:
        box(c, const Rect.fromLTWH(_beamX - 20, 142, 40, 28), fill: AppColors.ink, radius: 4);
        led(c, const Offset(_beamX + 12, 162), on);
        txt(c, 'receiver', const Offset(_beamX - 2, 176), size: 8, color: AppColors.grey);
        c.drawLine(const Offset(_beamX, 46), Offset(_beamX, hit ? 72 : 142), beam);
      case 1:
        box(c, const Rect.fromLTWH(_beamX - 18, 146, 36, 14), fill: red.withValues(alpha: .6), stroke: red, radius: 2);
        txt(c, 'reflector', const Offset(_beamX, 172), size: 8, color: AppColors.grey);
        c.drawLine(const Offset(_beamX - 6, 46), Offset(_beamX - 6, hit ? 72 : 146), beam);
        if (!hit) c.drawLine(const Offset(_beamX + 6, 146), const Offset(_beamX + 6, 46), beam..color = red.withValues(alpha: .45));
      default:
        c.drawLine(const Offset(_beamX - 6, 46), Offset(_beamX - 6, hit ? 72 : 122), beam);
        if (hit) c.drawLine(const Offset(_beamX + 6, 72), const Offset(_beamX + 6, 46), beam..color = red.withValues(alpha: .45));
    }
    box(c, const Rect.fromLTWH(254, 10, 60, 40), fill: AppColors.ink, radius: 4);
    txt(c, 'count', const Offset(284, 20), size: 8, color: AppColors.muted);
    txt(c, '$count', const Offset(284, 37), size: 13, bold: true, fixed: true, color: AppColors.amber);
  }
}

// ===========================================================================
// Limit switch
// ===========================================================================

class LimitAnim extends StatefulWidget {
  const LimitAnim({super.key});
  @override
  State<LimitAnim> createState() => _LimitAnimState();
}

class _LimitAnimState extends AnimState<LimitAnim> {
  double target = .2, pos = .2;

  @override
  void tick(double dt) => pos = approach(pos, target, .5, dt);

  double get right => 30 + 60 + pos * 160; // trolley right edge
  double get push => ((right - 218) / 18).clamp(0.0, 1.0);
  bool get on => push > .7;

  @override
  Widget build(BuildContext context) {
    return AnimFrame(
      label: 'Limit switch animation',
      painter: _paint,
      caption: on
          ? 'The trolley pushed the roller arm. Click! Contact 13–14 closed: "end of travel reached". The PLC stops the motor.'
          : 'Move the trolley to the right. When it bumps the roller arm, the switch clicks.',
      controls: [sliderRow('Trolley', target, 0, 1, (v) => setState(() => target = v), '${(target * 100).round()} %')],
    );
  }

  void _paint(Canvas c) {
    line(c, const Offset(10, 132), const Offset(310, 132), AppColors.grey, width: 4);
    final x = 30 + pos * 160;
    box(c, Rect.fromLTWH(x, 80, 60, 40), fill: AppColors.amberSoft, stroke: AppColors.amber, radius: 4);
    txt(c, 'trolley', Offset(x + 30, 100), size: 9, bold: true);
    for (final wx in [x + 12, x + 48]) {
      c.drawCircle(Offset(wx, 124), 7, Paint()..color = AppColors.ink);
    }
    // Cam on the trolley.
    box(c, Rect.fromLTWH(x + 56, 62, 10, 22), fill: AppColors.ink, radius: 2);
    // Switch body.
    box(c, const Rect.fromLTWH(250, 50, 50, 70), fill: AppColors.muted, stroke: AppColors.grey, radius: 4);
    txt(c, 'B4', const Offset(275, 112), size: 9, bold: true, color: AppColors.ink);
    // Roller lever from pivot (258,60), angle from leaning left (rest) to vertical (pushed).
    final a = -math.pi / 2 - (1 - push) * .55;
    final tip = const Offset(258, 60) + Offset(math.cos(a), math.sin(a)) * 34;
    line(c, const Offset(258, 60), tip, AppColors.ink, width: 3.5);
    c.drawCircle(tip, 6, Paint()..color = AppColors.grey);
    c.drawCircle(tip, 6, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = AppColors.ink);
    // Contact inside.
    line(c, const Offset(262, 92), Offset(290, on ? 92 : 82), AppColors.ink, width: 2.5);
    txt(c, '13', const Offset(262, 102), size: 7.5, fixed: true, color: AppColors.grey);
    txt(c, '14', const Offset(290, 102), size: 7.5, fixed: true, color: AppColors.grey);
    led(c, const Offset(290, 60), on);
    if (on) txt(c, 'CLICK!', const Offset(222, 30), size: 11, bold: true, color: AppColors.amberDark);
  }
}

// ===========================================================================
// Ultrasonic level
// ===========================================================================

class UltrasonicAnim extends StatefulWidget {
  const UltrasonicAnim({super.key});
  @override
  State<UltrasonicAnim> createState() => _UltrasonicAnimState();
}

class _UltrasonicAnimState extends AnimState<UltrasonicAnim> {
  double level = .5;
  static const _face = 40.0, _bottom = 170.0, _range = 2.0; // metres between face and bottom

  double get surfaceY => _bottom - (_bottom - _face) * level;
  double get metres => (surfaceY - _face) / (_bottom - _face) * _range;
  double get mA => 4 + 16 * (1 - metres / _range);

  @override
  Widget build(BuildContext context) {
    return AnimFrame(
      label: 'Ultrasonic sensor animation',
      painter: _paint,
      caption:
          'The sensor shouts a sound too high for us to hear and times the echo. Echo after ${(metres * 2 / 343 * 1000).toStringAsFixed(1)} ms → '
          '${metres.toStringAsFixed(2)} m to the surface → ${mA.toStringAsFixed(1)} mA to the PLC.',
      controls: [sliderRow('Level', level, .05, .9, (v) => setState(() => level = v), '${(level * 100).round()} %')],
    );
  }

  void _paint(Canvas c) {
    const tank = Rect.fromLTWH(90, 30, 140, 142);
    final sy = surfaceY;
    c.drawRect(Rect.fromLTRB(tank.left, sy, tank.right, tank.bottom), Paint()..color = AppColors.blue.withValues(alpha: .3));
    line(c, Offset(tank.left, sy), Offset(tank.right, sy), AppColors.blue, width: 2);
    poly(c, [tank.topLeft, tank.bottomLeft, tank.bottomRight, tank.topRight], AppColors.grey, width: 4);
    // Sensor.
    box(c, const Rect.fromLTWH(140, 8, 40, 32), fill: AppColors.muted, stroke: AppColors.grey, radius: 4);
    box(c, const Rect.fromLTWH(144, 36, 32, 5), fill: AppColors.ink, radius: 2);
    // Pulses: go down, bounce, come back.
    final dist = sy - _face;
    const speed = 160.0;
    final period = 2 * dist / speed + .5;
    final t = time % period;
    final travelled = t * speed;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (var k = 0; k < 3; k++) {
      final d = travelled - k * 8;
      if (d < 0 || d > 2 * dist) continue;
      final down = d <= dist;
      final y = down ? _face + d : sy - (d - dist);
      paint.color = (down ? AppColors.amber : AppColors.amberDark).withValues(alpha: .9 - k * .25);
      final w = 30 + (down ? d : dist + (d - dist)) * .25;
      c.drawArc(Rect.fromCenter(center: Offset(160, y - (down ? 6 : -6)), width: w, height: 14), down ? 0 : math.pi, math.pi, false, paint);
    }
    // Distance arrow.
    line(c, const Offset(244, _face), Offset(244, sy), AppColors.grey, width: 1);
    txt(c, '${metres.toStringAsFixed(2)} m', Offset(272, (sy + _face) / 2), size: 9, bold: true, fixed: true);
    box(c, const Rect.fromLTWH(254, 140, 60, 30), fill: AppColors.ink, radius: 4);
    txt(c, '${mA.toStringAsFixed(1)} mA', const Offset(284, 155), size: 9.5, bold: true, fixed: true, color: AppColors.amber);
  }
}

// ===========================================================================
// PT100
// ===========================================================================

class RtdAnim extends StatefulWidget {
  const RtdAnim({super.key});
  @override
  State<RtdAnim> createState() => _RtdAnimState();
}

class _RtdAnimState extends AnimState<RtdAnim> {
  double temp = 20;
  double get ohms => 100 * (1 + 0.00385 * temp);

  @override
  Widget build(BuildContext context) {
    return AnimFrame(
      label: 'PT100 animation',
      painter: _paint,
      caption: 'At ${temp.round()} °C the platinum wire measures ${ohms.toStringAsFixed(1)} Ω. Hotter → the wire resists more. '
          '0 °C is always exactly 100 Ω — that is why it is called PT100.',
      controls: [sliderRow('Temp', temp, -50, 250, (v) => setState(() => temp = v), '${temp.round()} °C')],
    );
  }

  void _paint(Canvas c) {
    final f = ((temp + 50) / 300).clamp(0.0, 1.0);
    final liquid = Color.lerp(const Color(0xFF64B5F6), const Color(0xFFE53935), f)!;
    // Pot with liquid.
    box(c, const Rect.fromLTWH(20, 80, 110, 80), fill: liquid.withValues(alpha: .35), stroke: AppColors.grey, width: 3, radius: 6);
    if (temp > 90) {
      for (var i = 0; i < 5; i++) {
        final y = 150 - ((time * 30 + i * 17) % 60);
        c.drawCircle(Offset(34 + i * 20.0, y), 3, Paint()..color = Colors.white.withValues(alpha: .8));
      }
    }
    // Probe.
    box(c, const Rect.fromLTWH(68, 20, 14, 126), fill: AppColors.muted, stroke: AppColors.grey, radius: 6);
    box(c, const Rect.fromLTWH(60, 8, 30, 18), fill: AppColors.ink, radius: 3);
    final coil = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = Color.lerp(AppColors.grey, cHot, f)!;
    for (var i = 0; i < 6; i++) {
      c.drawOval(Rect.fromCenter(center: Offset(75, 112 + i * 5.0), width: 10, height: 4), coil);
    }
    txt(c, 'platinum', const Offset(110, 140), size: 7.5, color: AppColors.grey);
    // Graph R vs T.
    const g = Rect.fromLTWH(170, 22, 136, 120);
    box(c, g, fill: Colors.white, stroke: AppColors.line, radius: 4);
    Offset pt(double t) => Offset(g.left + (t + 50) / 300 * g.width, g.bottom - (100 * (1 + .00385 * t) - 75) / 125 * g.height);
    poly(c, [pt(-50), pt(250)], AppColors.blue, width: 2);
    final p = pt(temp);
    line(c, Offset(p.dx, g.bottom), p, AppColors.muted, width: 1);
    line(c, Offset(g.left, p.dy), p, AppColors.muted, width: 1);
    c.drawCircle(p, 5, Paint()..color = AppColors.amber);
    final zero = pt(0);
    c.drawCircle(zero, 2.5, Paint()..color = AppColors.ink);
    txt(c, '100 Ω @ 0 °C', zero + const Offset(28, 10), size: 7.5, color: AppColors.grey);
    txt(c, 'temperature →', Offset(g.center.dx, g.bottom + 10), size: 8, color: AppColors.grey);
    txt(c, '${ohms.toStringAsFixed(1)} Ω', Offset(g.center.dx, 166), size: 13, bold: true, fixed: true);
  }
}

// ===========================================================================
// Pressure transmitter 4–20 mA
// ===========================================================================

class TransmitterAnim extends StatefulWidget {
  const TransmitterAnim({super.key});
  @override
  State<TransmitterAnim> createState() => _TransmitterAnimState();
}

class _TransmitterAnimState extends AnimState<TransmitterAnim> {
  double bar = 4, needle = 4;
  bool broken = false;

  double get mA => broken ? 0 : 4 + 1.6 * needle;

  @override
  void tick(double dt) => needle = approach(needle, bar, 8, dt);

  @override
  Widget build(BuildContext context) {
    return AnimFrame(
      label: 'Pressure transmitter animation',
      painter: _paint,
      caption: broken
          ? 'Wire broken: 0 mA. The PLC knows a real signal is never below 4 mA, so it raises a "wire break" alarm instead of showing 0 bar.'
          : '${needle.toStringAsFixed(1)} bar → ${mA.toStringAsFixed(1)} mA. 0 bar is 4 mA (not 0!) and 10 bar is 20 mA.',
      controls: [
        sliderRow('Pressure', bar, 0, 10, (v) => setState(() => bar = v), '${bar.toStringAsFixed(1)} bar'),
        choice('Cut the wire', broken, () => setState(() => broken = !broken)),
      ],
    );
  }

  void _paint(Canvas c) {
    // Pipe.
    box(c, const Rect.fromLTWH(0, 134, 130, 24), fill: AppColors.blue.withValues(alpha: .25), stroke: AppColors.grey, radius: 2);
    for (var i = 0; i < 6; i++) {
      final x = (time * (10 + needle * 8) + i * 24) % 130;
      line(c, Offset(x, 146), Offset(x + 8, 146), AppColors.blue, width: 2);
    }
    // Gauge.
    line(c, const Offset(40, 134), const Offset(40, 106), AppColors.grey, width: 6);
    const g = Offset(40, 72);
    c.drawCircle(g, 32, Paint()..color = Colors.white);
    c.drawCircle(g, 32, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = AppColors.ink);
    for (var i = 0; i <= 10; i++) {
      final a = math.pi * .75 + i / 10 * math.pi * 1.5;
      line(c, g + Offset(math.cos(a), math.sin(a)) * 25, g + Offset(math.cos(a), math.sin(a)) * 30, AppColors.grey, width: 1);
    }
    final a = math.pi * .75 + needle / 10 * math.pi * 1.5;
    line(c, g, g + Offset(math.cos(a), math.sin(a)) * 24, AppColors.red, width: 2.5);
    txt(c, 'bar', g + const Offset(0, 14), size: 7.5, color: AppColors.grey);
    // Transmitter.
    line(c, const Offset(100, 134), const Offset(100, 110), AppColors.grey, width: 6);
    box(c, const Rect.fromLTWH(84, 78, 32, 34), fill: AppColors.muted, stroke: AppColors.grey, radius: 4);
    txt(c, 'PT', const Offset(100, 95), size: 9, bold: true);
    // Loop wires to PLC.
    poly(c, const [Offset(116, 86), Offset(200, 86)], broken ? AppColors.muted : cBrown, width: 2.5);
    poly(c, const [Offset(116, 104), Offset(200, 104)], AppColors.ink, width: 2.5);
    if (broken) {
      line(c, const Offset(152, 80), const Offset(160, 92), AppColors.red, width: 2);
      line(c, const Offset(160, 80), const Offset(152, 92), AppColors.red, width: 2);
    } else {
      flow(c, const [Offset(200, 86), Offset(116, 86)], time, color: AppColors.amber, speed: 10 + mA * 2);
      flow(c, const [Offset(116, 104), Offset(200, 104)], time, color: AppColors.amber, speed: 10 + mA * 2);
    }
    box(c, const Rect.fromLTWH(200, 70, 112, 50), fill: AppColors.ink, radius: 5);
    txt(c, 'PLC AI0', const Offset(256, 80), size: 8.5, color: AppColors.muted);
    txt(c, broken ? 'WIRE BREAK' : '${mA.toStringAsFixed(1)} mA', const Offset(256, 102), size: 12, bold: true, fixed: true, color: broken ? const Color(0xFFFF6B5E) : AppColors.amber);
    // mA bar.
    const bar = Rect.fromLTWH(200, 138, 112, 14);
    box(c, bar, fill: AppColors.inkSoft, radius: 3);
    box(c, Rect.fromLTWH(bar.left, bar.top, bar.width * mA / 20, bar.height), fill: broken ? AppColors.red : AppColors.amber, radius: 3);
    final four = bar.left + bar.width * 4 / 20;
    line(c, Offset(four, bar.top - 3), Offset(four, bar.bottom + 3), AppColors.ink, width: 1.5);
    txt(c, '4', Offset(four, bar.bottom + 10), size: 7.5, fixed: true, color: AppColors.grey);
    txt(c, '20 mA', Offset(bar.right - 12, bar.bottom + 10), size: 7.5, fixed: true, color: AppColors.grey);
  }
}

// ===========================================================================
// Incremental encoder
// ===========================================================================

class EncoderAnim extends StatefulWidget {
  const EncoderAnim({super.key});
  @override
  State<EncoderAnim> createState() => _EncoderAnimState();
}

class _EncoderAnimState extends AnimState<EncoderAnim> {
  int dir = 1; // 1 clockwise, -1 counter-clockwise, 0 stopped
  double angle = 0, speed = 0;
  final _hist = <(bool, bool)>[];
  static const _slots = 12;

  bool get a => math.sin(_slots * angle) > 0;
  bool get b => math.sin(_slots * angle - math.pi / 2) > 0;
  int get count => (_slots * angle / (2 * math.pi) * 4).floor();

  @override
  void tick(double dt) {
    speed = approach(speed, dir * 1.1, 3, dt);
    angle += speed * dt;
    _hist.add((a, b));
    if (_hist.length > 150) _hist.removeAt(0);
  }

  @override
  Widget build(BuildContext context) {
    final caption = dir == 0
        ? 'Stopped: no pulses. The count stays at $count.'
        : 'Light through the slots makes blinks. A ${dir > 0 ? 'comes before' : 'comes after'} B, so the PLC knows the direction is '
            '${dir > 0 ? 'clockwise and counts UP' : 'counter-clockwise and counts DOWN'}. Count: $count.';
    return AnimFrame(
      label: 'Encoder animation',
      painter: _paint,
      caption: caption,
      controls: [
        choice('Clockwise', dir == 1, () => setState(() => dir = 1)),
        choice('Stop', dir == 0, () => setState(() => dir = 0)),
        choice('Counter-clockwise', dir == -1, () => setState(() => dir = -1)),
      ],
    );
  }

  void _paint(Canvas c) {
    const cen = Offset(70, 92);
    c.drawCircle(cen, 56, Paint()..color = AppColors.ink);
    for (var i = 0; i < _slots; i++) {
      final th = angle + i * 2 * math.pi / _slots;
      c.save();
      c.translate(cen.dx, cen.dy);
      c.rotate(th);
      box(c, const Rect.fromLTWH(38, -4, 14, 8), fill: AppColors.ground, radius: 1);
      c.restore();
    }
    c.drawCircle(cen, 10, Paint()..color = AppColors.grey);
    // Read heads A and B at the top of the disc.
    led(c, cen + const Offset(-8, -45), a, color: const Color(0xFFE53935), r: 3.5);
    led(c, cen + const Offset(8, -45), b, color: AppColors.blue, r: 3.5);
    txt(c, 'A', cen + const Offset(-8, -66), size: 9, bold: true, color: const Color(0xFFE53935));
    txt(c, 'B', cen + const Offset(8, -66), size: 9, bold: true, color: AppColors.blue);
    // Traces.
    void trace(double y, Color col, bool Function((bool, bool)) pick, String name) {
      txt(c, name, Offset(146, y - 8), size: 9, bold: true, color: col);
      final pts = <Offset>[];
      for (var i = 0; i < _hist.length; i++) {
        final x = 160 + i * 1.0;
        final hy = pick(_hist[i]) ? y - 18 : y;
        if (pts.isNotEmpty && pts.last.dy != hy) pts.add(Offset(x, pts.last.dy));
        pts.add(Offset(x, hy));
      }
      if (pts.length > 1) poly(c, pts, col, width: 2);
    }

    trace(60, const Color(0xFFE53935), (s) => s.$1, 'A');
    trace(112, AppColors.blue, (s) => s.$2, 'B');
    txt(c, 'count $count', const Offset(234, 150), size: 12, bold: true, fixed: true);
  }
}

// ===========================================================================
// 24 V power supply
// ===========================================================================

class SmpsAnim extends StatefulWidget {
  const SmpsAnim({super.key});
  @override
  State<SmpsAnim> createState() => _SmpsAnimState();
}

class _SmpsAnimState extends AnimState<SmpsAnim> {
  double load = 40;

  @override
  Widget build(BuildContext context) {
    return AnimFrame(
      label: 'Power supply animation',
      painter: _paint,
      caption: 'In: wobbly 230 V AC. Out: steady 24.0 V DC, even when the load changes. '
          'Now giving ${(5 * load / 100).toStringAsFixed(1)} A of its 5 A.',
      controls: [sliderRow('Load', load, 0, 100, (v) => setState(() => load = v), '${load.round()} %')],
    );
  }

  void _paint(Canvas c) {
    box(c, const Rect.fromLTWH(6, 46, 82, 70), fill: AppColors.amberSoft, radius: 6);
    wave(c, const Rect.fromLTWH(12, 56, 70, 50), 2, time * 6, AppColors.amberDark);
    txt(c, '230 V AC', const Offset(47, 128), size: 9, bold: true);
    // Stages.
    box(c, const Rect.fromLTWH(104, 30, 112, 110), fill: Colors.white, stroke: AppColors.ink, radius: 8);
    const stages = ['1 Rectify', '2 Switch fast', '3 Small transformer', '4 Smooth'];
    final active = (time * 1.2).floor() % 4;
    for (final (i, s) in stages.indexed) {
      final r = Rect.fromLTWH(112, 38 + i * 25.0, 96, 20);
      box(c, r, fill: i == active ? AppColors.amber : AppColors.inkSoft, radius: 4);
      txt(c, s, r.center, size: 8.5, bold: i == active);
    }
    txt(c, 'G1', const Offset(160, 150), size: 9, bold: true, color: AppColors.grey);
    for (final x in const [92.0, 220.0]) {
      line(c, Offset(x, 82), Offset(x + 8, 82), AppColors.ink, width: 2);
      final p = Path()
        ..moveTo(x + 8, 77)
        ..lineTo(x + 13, 82)
        ..lineTo(x + 8, 87)
        ..close();
      c.drawPath(p, Paint()..color = AppColors.ink);
    }
    box(c, const Rect.fromLTWH(236, 46, 78, 70), fill: AppColors.blueSoft, radius: 6);
    wave(c, const Rect.fromLTWH(242, 56, 66, 50), 0, 0, AppColors.blue, dc: true, dcLevel: .55);
    txt(c, '24.0 V DC', const Offset(275, 128), size: 9, bold: true, fixed: true, color: AppColors.blueText);
    box(c, const Rect.fromLTWH(242, 140, 66, 8), fill: AppColors.inkSoft, radius: 3);
    box(c, Rect.fromLTWH(242, 140, 66 * load / 100, 8), fill: AppColors.blue, radius: 3);
    txt(c, '${(5 * load / 100).toStringAsFixed(1)} A', const Offset(275, 160), size: 8.5, fixed: true, color: AppColors.grey);
  }
}

// ===========================================================================
// VFD
// ===========================================================================

class VfdAnim extends StatefulWidget {
  const VfdAnim({super.key, this.torque = false});

  /// Start on the torque-speed chart.
  final bool torque;
  @override
  State<VfdAnim> createState() => _VfdAnimState();
}

class _VfdAnimState extends AnimState<VfdAnim> {
  double setHz = 25, hz = 0, angle = 0, phase = 0;
  late bool torqueView = widget.torque;

  int get rpm => (1500 * hz / 50).round();

  /// Continuous torque available in % of rated: constant up to 50 Hz, then about 50 ÷ f (field weakening).
  static double torqueAt(double f) => f <= 50 ? 100 : 100 * 50 / f;
  static double powerAt(double f) => f <= 50 ? 100 * f / 50 : 100;
  static double voltsAt(double f) => f <= 50 ? 415 * f / 50 : 415;

  @override
  void tick(double dt) {
    hz = approach(hz, setHz, 10, dt); // 10 Hz/s ramp
    angle += dt * hz * .35;
    phase += dt * hz * .25;
  }

  @override
  Widget build(BuildContext context) {
    final ramping = (hz - setHz).abs() > .2;
    final f = hz;
    final t = torqueAt(f).round(), p = powerAt(f).round(), v = voltsAt(f).round();
    final String caption;
    if (!torqueView) {
      caption = '${ramping ? 'Ramping smoothly… ' : ''}${f.toStringAsFixed(1)} Hz → about $rpm rpm (4-pole motor: 1500 × f ÷ 50, minus a little slip). '
          'Less frequency = slower motor, with no jerk at start. Tap Torque to see how much the motor can push at each speed.';
    } else if (f < 10) {
      caption = '${f.toStringAsFixed(0)} Hz, $v V. Very low speed: plain V/f loses torque here because of the winding resistance. '
          'Use torque boost, or sensorless vector mode for 150–200 % starting torque. Long running at low speed needs a forced-cooling fan.';
    } else if (f <= 50) {
      caption = '${f.toStringAsFixed(0)} Hz, $v V. CONSTANT TORQUE zone: the VFD keeps V ÷ f constant (415 ÷ 50 = 8.3 V per Hz), so the flux and the full '
          'rated torque ($t %) stay the same. Only the power falls ($p %), because P = T × speed.';
    } else {
      caption = '${f.toStringAsFixed(0)} Hz. FIELD WEAKENING: the voltage cannot go above 415 V, so the flux falls and torque drops to about 50 ÷ f = $t %. '
          'Power stays constant (100 %). Fine for fast light loads, not for heavy ones.';
    }
    return AnimFrame(
      label: 'VFD animation',
      painter: _paint,
      caption: caption,
      controls: [
        choice('Speed', !torqueView, () => setState(() => torqueView = false)),
        choice('Torque', torqueView, () => setState(() => torqueView = true)),
        sliderRow('Frequency', setHz, 0, 100, (v) => setState(() => setHz = v.roundToDouble()), '${setHz.round()} Hz'),
      ],
    );
  }

  void _paint(Canvas c) => torqueView ? _paintTorque(c) : _paintSpeed(c);

  void _paintSpeed(Canvas c) {
    box(c, const Rect.fromLTWH(4, 52, 70, 60), fill: AppColors.amberSoft, radius: 6);
    wave(c, const Rect.fromLTWH(8, 60, 62, 44), 2.5, time * 8, AppColors.amberDark);
    txt(c, 'Mains 50 Hz', const Offset(39, 124), size: 8.5, bold: true);
    box(c, const Rect.fromLTWH(86, 30, 104, 110), fill: AppColors.ink, radius: 8);
    txt(c, 'VFD', const Offset(138, 44), size: 10, bold: true, color: AppColors.amber);
    const steps = ['AC → DC', 'DC bus', 'DC → new AC'];
    for (final (i, s) in steps.indexed) {
      box(c, Rect.fromLTWH(96, 56 + i * 24.0, 84, 18), fill: AppColors.panelLine, radius: 4);
      txt(c, s, Offset(138, 65 + i * 24.0), size: 8.5, color: Colors.white);
    }
    box(c, const Rect.fromLTWH(108, 128, 60, 8), fill: AppColors.panelLine, radius: 2);
    box(c, Rect.fromLTWH(108, 128, 60 * hz / 100, 8), fill: AppColors.amber, radius: 2);
    // Output wave: more cycles and more voltage at higher frequency (V/f).
    box(c, const Rect.fromLTWH(198, 8, 116, 56), fill: AppColors.blueSoft, radius: 6);
    wave(c, const Rect.fromLTWH(204, 14, 104, 44), hz / 12, phase * 6, AppColors.blue, amp: math.min(1, .1 + hz / 50));
    txt(c, '${hz.toStringAsFixed(1)} Hz · ${voltsAt(hz).round()} V', const Offset(256, 74), size: 8.5, bold: true, fixed: true, color: AppColors.blueText);
    poly(c, const [Offset(190, 116), Offset(228, 116)], AppColors.ink, width: 3);
    motor(c, const Offset(262, 120), 30, angle);
    txt(c, '$rpm rpm', const Offset(262, 166), size: 10, bold: true, fixed: true);
  }

  void _paintTorque(Canvas c) {
    const g = Rect.fromLTWH(40, 16, 250, 128);
    double gx(double f) => g.left + f / 100 * g.width;
    double gy(double pct) => g.bottom - pct / 200 * g.height;
    // Zones
    c.drawRect(Rect.fromLTRB(g.left, g.top, gx(50), g.bottom), Paint()..color = AppColors.blueSoft.withValues(alpha: .6));
    c.drawRect(Rect.fromLTRB(gx(50), g.top, g.right, g.bottom), Paint()..color = AppColors.amberSoft.withValues(alpha: .6));
    txt(c, 'constant torque', Offset(gx(25), g.bottom - 10), size: 8, bold: true, color: AppColors.blueText);
    txt(c, 'constant power', Offset(gx(75), g.bottom - 10), size: 8, bold: true, color: AppColors.amberText);
    // Axes
    line(c, Offset(g.left, g.bottom), Offset(g.right, g.bottom), AppColors.ink, width: 1.2);
    line(c, Offset(g.left, g.bottom), Offset(g.left, g.top), AppColors.ink, width: 1.2);
    for (final pct in const [100.0, 200.0]) {
      line(c, Offset(g.left - 3, gy(pct)), Offset(g.left, gy(pct)), AppColors.ink, width: 1);
      txt(c, '${pct.round()}%', Offset(g.left - 17, gy(pct)), size: 7.5, color: AppColors.grey);
    }
    for (final f in const [0.0, 50.0, 100.0]) {
      txt(c, '${f.round()} Hz', Offset(gx(f), g.bottom + 9), size: 7.5, color: AppColors.grey);
    }
    // Short-time starting torque with sensorless vector control (dashed).
    for (var f = 0.0; f < 50; f += 4) {
      line(c, Offset(gx(f), gy(170)), Offset(gx(math.min(f + 2, 50)), gy(170)), AppColors.amberDark, width: 1.4);
    }
    txt(c, 'vector start 150–200%', Offset(gx(25), gy(170) - 8), size: 7.5, color: AppColors.amberText, bold: true);
    // Curves: power (green), torque (blue).
    poly(c, [for (var f = 0.0; f <= 100; f += 2) Offset(gx(f), gy(powerAt(f)))], AppColors.green, width: 2);
    poly(c, [for (var f = 2.0; f <= 100; f += 2) Offset(gx(f), gy(torqueAt(f)))], AppColors.blue, width: 2.6);
    txt(c, 'torque', Offset(gx(90), gy(torqueAt(90)) + 10), size: 8, bold: true, color: AppColors.blue);
    txt(c, 'power', Offset(gx(30), gy(powerAt(30)) + 10), size: 8, bold: true, color: AppColors.green);
    // Marker at the running frequency.
    final mx = gx(hz);
    line(c, Offset(mx, g.top), Offset(mx, g.bottom), AppColors.ink, width: 1);
    c.drawCircle(Offset(mx, gy(torqueAt(hz))), 4.5, Paint()..color = AppColors.blue);
    c.drawCircle(Offset(mx, gy(powerAt(hz))), 3.5, Paint()..color = AppColors.green);
    txt(c, 'T ${torqueAt(hz).round()}%  ·  P ${powerAt(hz).round()}%  ·  ${voltsAt(hz).round()} V', const Offset(165, 171), size: 9, bold: true, fixed: true);
  }
}

// ===========================================================================
// PLC scan
// ===========================================================================

class PlcAnim extends StatefulWidget {
  const PlcAnim({super.key});
  @override
  State<PlcAnim> createState() => _PlcAnimState();
}

class _PlcAnimState extends AnimState<PlcAnim> {
  bool start = false, stop = false;
  bool i0 = false, i1 = true, q = false;
  int stage = 0;
  double angle = 0, speed = 0, _acc = 0;

  @override
  void tick(double dt) {
    _acc += dt;
    if (_acc > .25) {
      _acc = 0;
      stage = (stage + 1) % 3;
      switch (stage) {
        case 0: // read inputs
          i0 = start;
          i1 = !stop; // NC button: input is ON while not pressed
        case 1: // run program
          _next = (i0 || q) && i1;
        default: // write outputs
          q = _next;
      }
    }
    speed = approach(speed, q ? 9 : 0, 8, dt);
    angle += speed * dt;
  }

  bool _next = false;

  @override
  Widget build(BuildContext context) {
    final caption = q
        ? 'Running! Q0.0 keeps itself on through its own contact (self-hold), even after you let go of START. Hold STOP to stop it.'
        : 'Hold START. The PLC reads the inputs, runs the program, then switches the output — over and over, many times a second.';
    return AnimFrame(
      label: 'PLC animation',
      painter: _paint,
      caption: caption,
      controls: [
        HoldButton(label: 'START', color: AppColors.green, onChanged: (v) => setState(() => start = v)),
        HoldButton(label: 'STOP', color: AppColors.red, onChanged: (v) => setState(() => stop = v)),
      ],
    );
  }

  void _paint(Canvas c) {
    // Scan stages.
    const stages = ['1 Read inputs', '2 Run program', '3 Write outputs'];
    for (final (i, s) in stages.indexed) {
      final r = Rect.fromLTWH(10 + i * 102.0, 6, 96, 20);
      box(c, r, fill: stage == i ? AppColors.amber : AppColors.inkSoft, radius: 10);
      txt(c, s, r.center, size: 8.5, bold: stage == i);
    }
    // Inputs.
    for (final (i, l) in [('I0.0 START', i0), ('I0.1 STOP', i1)].indexed) {
      final y = 54 + i * 34.0;
      txt(c, l.$1, Offset(36, y), size: 8, fixed: true, color: AppColors.grey);
      led(c, Offset(36, y + 12), l.$2, color: cLampGreen);
    }
    // Ladder rung.
    box(c, const Rect.fromLTWH(70, 36, 180, 108), fill: AppColors.ink, radius: 8);
    const y = 70.0;
    final on = AppColors.amber, off = AppColors.panelLine;
    line(c, const Offset(80, 46), const Offset(80, 134), Colors.white, width: 2);
    line(c, const Offset(240, 46), const Offset(240, 134), Colors.white, width: 2);
    void contact(double x, double yy, bool closed, String name) {
      line(c, Offset(x, yy - 8), Offset(x, yy + 8), closed ? on : Colors.white, width: 2);
      line(c, Offset(x + 12, yy - 8), Offset(x + 12, yy + 8), closed ? on : Colors.white, width: 2);
      txt(c, name, Offset(x + 6, yy - 16), size: 7.5, fixed: true, color: Colors.white);
    }

    final afterStart = i0 || q;
    final afterStop = afterStart && i1;
    line(c, const Offset(80, y), const Offset(100, y), on, width: 2);
    contact(100, y, i0, 'I0.0');
    line(c, const Offset(112, y), const Offset(150, y), afterStart ? on : off, width: 2);
    poly(c, const [Offset(90, y), Offset(90, 108), Offset(100, 108)], on, width: 2);
    contact(100, 108, q, 'Q0.0');
    poly(c, const [Offset(112, 108), Offset(124, 108), Offset(124, y)], q ? on : off, width: 2);
    contact(150, y, i1, 'I0.1');
    line(c, const Offset(162, y), const Offset(196, y), afterStop ? on : off, width: 2);
    c.drawArc(Rect.fromCircle(center: const Offset(206, y), radius: 9), -math.pi / 2 - .9, 1.8, false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = q ? on : Colors.white);
    c.drawArc(Rect.fromCircle(center: const Offset(206, y), radius: 9), math.pi / 2 - .9, 1.8, false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = q ? on : Colors.white);
    txt(c, 'Q0.0', const Offset(206, y - 18), size: 7.5, fixed: true, color: Colors.white);
    line(c, const Offset(216, y), const Offset(240, y), q ? on : off, width: 2);
    // Output and motor.
    txt(c, 'Q0.0', const Offset(272, 52), size: 8, fixed: true, color: AppColors.grey);
    led(c, const Offset(296, 52), q);
    motor(c, const Offset(282, 110), 26, angle);
  }
}

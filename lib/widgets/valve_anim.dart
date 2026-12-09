import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../l10n/lang.dart';
import '../theme.dart';
import 'anim_kit.dart';

/// One switching position of a valve: the paths that are open (from → to) and the ports that are closed.
class _Pos {
  const _Pos(this.flows, this.blocked);
  final List<(String, String)> flows;
  final List<String> blocked;
}

class _Type {
  const _Type(this.name, this.top, this.bottom, this.boxes,
      {this.rest = 1, this.coilRight = false, this.springLeft = false, this.springRight = true});
  final String name;

  /// Ports above the symbol (to the actuator) and below it (supply and exhausts), with their x position in a box (0–1).
  final Map<String, double> top, bottom;
  final List<_Pos> boxes;

  /// The box under the ports when no coil is on (null: no spring, the valve stays where it was).
  final int? rest;
  final bool coilRight, springLeft, springRight;
}

const _types = [
  _Type('2/2 NC', {'2': .5}, {'1': .5}, [
    _Pos([('1', '2')], []),
    _Pos([], ['1', '2']),
  ]),
  _Type('3/2 NC', {'2': .3}, {'1': .3, '3': .7}, [
    _Pos([('1', '2')], ['3']),
    _Pos([('2', '3')], ['1']),
  ]),
  _Type('3/2 NO', {'2': .3}, {'1': .3, '3': .7}, [
    _Pos([('2', '3')], ['1']),
    _Pos([('1', '2')], ['3']),
  ]),
  _Type('5/2 single', {'4': .3, '2': .7}, {'5': .15, '1': .5, '3': .85}, [
    _Pos([('1', '4'), ('2', '3')], ['5']),
    _Pos([('1', '2'), ('4', '5')], ['3']),
  ]),
  _Type('5/2 double', {'4': .3, '2': .7}, {'5': .15, '1': .5, '3': .85}, [
    _Pos([('1', '4'), ('2', '3')], ['5']),
    _Pos([('1', '2'), ('4', '5')], ['3']),
  ], rest: null, coilRight: true, springRight: false),
  _Type('5/3 closed centre', {'4': .3, '2': .7}, {'5': .15, '1': .5, '3': .85}, [
    _Pos([('1', '4'), ('2', '3')], ['5']),
    _Pos([], ['4', '2', '5', '1', '3']),
    _Pos([('1', '2'), ('4', '5')], ['3']),
  ], coilRight: true, springLeft: true),
];

const _say = {
  '2/2 NC|0': 'Coil ON: the valve opens and air (or water) flows 1 → 2. Used to switch a blow-off nozzle, vacuum or coolant on and off.',
  '2/2 NC|1': 'Coil OFF: the spring keeps the valve closed (normally closed, NC). Nothing passes from 1 to 2.',
  '3/2 NC|0': 'Coil ON: supply 1 → 2, exhaust 3 closed. A single-acting cylinder goes out.',
  '3/2 NC|1': 'Coil OFF: 1 is closed and 2 vents to 3. The cylinder\'s own spring brings the rod back.',
  '3/2 NO|0': 'Coil ON: 1 is closed and 2 vents to 3.',
  '3/2 NO|1': 'Coil OFF: air already flows 1 → 2 (normally open, NO). Used where air must stay on when power fails, e.g. a clamp that must keep holding.',
  '5/2 single|0': 'Coil Y1 ON: the spool shifts. Air 1 → 4 to the back of the cylinder, the front exhausts 2 → 3. The rod goes OUT.',
  '5/2 single|1': 'Coil Y1 OFF: the spring pushes the spool back. Air 1 → 2 to the front, the back exhausts 4 → 5. The rod comes IN.',
  '5/2 double|0': 'A short pulse on Y1 moves the spool, and it STAYS there (no spring): 1 → 4, rod out. It remembers the last pulse even if the power fails.',
  '5/2 double|1': 'A short pulse on Y2 moves it back and it stays: 1 → 2, rod in. Never switch Y1 and Y2 on together.',
  '5/3 closed centre|0': 'Y1 ON: 1 → 4, 2 → 3. The rod goes out while the coil stays on.',
  '5/3 closed centre|1': 'Both coils OFF: the springs centre the spool and every port is closed. The cylinder stops where it is: a mid-stroke stop.',
  '5/3 closed centre|2': 'Y2 ON: 1 → 2, 4 → 5. The rod comes in while the coil stays on.',
};

/// A solenoid valve as its ISO symbol: pick the type, switch the coil, and watch the boxes slide under the ports.
class SolenoidValveAnim extends StatefulWidget {
  const SolenoidValveAnim({super.key});
  @override
  State<SolenoidValveAnim> createState() => _SolenoidValveAnimState();
}

class _SolenoidValveAnimState extends AnimState<SolenoidValveAnim> {
  int t = 3; // 5/2 single, the most common
  int at = 1; // box under the ports
  double pos = 1;
  double flash = 0; // a double-solenoid pulse, seconds left
  int flashCoil = 0;

  /// Inside view (a cut through the valve with the air moving) or the ISO symbol.
  bool inside = true;

  /// Seconds since the valve last switched: exhaust air flows out for a moment, then stops.
  double since = 9;
  int _lastAt = 1;

  _Type get type => _types[t];

  @override
  void tick(double dt) {
    pos = approach(pos, at.toDouble(), 3, dt);
    flash = (flash - dt).clamp(0, 1);
    if (at != _lastAt) {
      _lastAt = at;
      since = 0;
    }
    since += dt;
  }

  void _pick(int i) => setState(() {
    t = i;
    at = _types[i].rest ?? 1;
    pos = at.toDouble();
    _lastAt = at;
    since = 9;
  });

  void _pulse(int box, int coil) => setState(() {
    at = box;
    flash = .6;
    flashCoil = coil;
  });

  bool get _y1 => type.rest == null ? (flash > 0 && flashCoil == 1) : at == 0;
  bool get _y2 => type.rest == null ? (flash > 0 && flashCoil == 2) : at == 2;

  @override
  Widget build(BuildContext context) {
    final ty = type;
    final List<Widget> switches;
    if (ty.rest == null) {
      switches = [
        actionButton(tr('Pulse Y1'), Icons.bolt, () => _pulse(0, 1)),
        actionButton(tr('Pulse Y2'), Icons.bolt, () => _pulse(1, 2)),
      ];
    } else if (ty.boxes.length == 3) {
      switches = [
        choice(tr('Y1 ON'), at == 0, () => setState(() => at = 0)),
        choice(tr('Both OFF'), at == 1, () => setState(() => at = 1)),
        choice(tr('Y2 ON'), at == 2, () => setState(() => at = 2)),
      ];
    } else {
      switches = [
        choice(tr('Coil OFF'), at == 1, () => setState(() => at = 1)),
        choice(tr('Coil ON'), at == 0, () => setState(() => at = 0)),
      ];
    }
    return AnimFrame(
      label: 'Solenoid valve animation',
      height: 170,
      painter: inside ? _paintInside : _paint,
      caption: tr(_say['${ty.name}|$at'] ?? ''),
      controls: [
        choice(tr('Inside view'), inside, () => setState(() => inside = true)),
        choice(tr('Symbol'), !inside, () => setState(() => inside = false)),
        for (final (i, x) in _types.indexed) choice(x.name, t == i, () => _pick(i)),
        ...switches,
      ],
    );
  }

  void _paint(Canvas c) {
    final ty = type;
    const sq = 48.0, vy = 70.0, frame = 160 - sq / 2;
    final rowLeft = frame - pos * sq;
    final active = pos.round() == pos ? pos.round() : -1;
    final ink = AppColors.ink;
    final air = AppColors.blue;

    // Title: what the numbers mean.
    txt(c, '${ty.name} ${tr('solenoid valve')}', const Offset(160, 12), size: 10, bold: true);
    txt(c, tr('first number = ports, second = positions (boxes)'), const Offset(160, 26), size: 7.5, color: AppColors.grey);

    // Fixed ports above and below the frame.
    String sideName(String p) => switch (p) {
      '1' => tr('supply'),
      '3' || '5' => tr('exhaust'),
      _ => tr('to actuator'),
    };
    final live = <String>{};
    if (active >= 0) {
      for (final (a, b) in ty.boxes[active].flows) {
        if (a == '1') live.add(b); // only ports fed from the supply carry pressure
      }
    }
    for (final e in ty.top.entries) {
      final x = frame + e.value * sq;
      line(c, Offset(x, vy - 16), Offset(x, vy), live.contains(e.key) ? air : ink, width: 1.4);
      txt(c, e.key, Offset(x, vy - 22), size: 8.5, bold: true);
    }
    for (final e in ty.bottom.entries) {
      final x = frame + e.value * sq;
      line(c, Offset(x, vy + sq), Offset(x, vy + sq + 14), e.key == '1' ? air : ink, width: 1.4);
      txt(c, e.key, Offset(x, vy + sq + 21), size: 8.5, bold: true);
    }
    txt(c, ty.top.keys.map((k) => '$k ${sideName(k)}').join(' · '), Offset(frame + sq / 2, vy - 34), size: 7.5, color: AppColors.blueText);
    txt(c, ty.bottom.keys.map((k) => '$k ${sideName(k)}').join(' · '), Offset(frame + sq / 2, vy + sq + 34), size: 7.5, color: AppColors.blueText);

    // The boxes.
    for (final (k, b) in ty.boxes.indexed) {
      final r = Rect.fromLTWH(rowLeft + k * sq, vy, sq, sq);
      final on = k == active;
      box(c, r, fill: on ? AppColors.amberSoft : Colors.white, stroke: ink, radius: 0, width: 1.4);
      Offset port(String p) {
        final topX = ty.top[p];
        return topX != null ? Offset(r.left + topX * sq, r.top + 3) : Offset(r.left + ty.bottom[p]! * sq, r.bottom - 3);
      }

      for (final (a, z) in b.flows) {
        _arrow(c, port(a), port(z), on ? (a == '1' ? air : ink) : AppColors.grey);
      }
      for (final p in b.blocked) {
        final isTop = ty.top.containsKey(p);
        final pt = port(p);
        final dir = isTop ? 1.0 : -1.0;
        line(c, pt, pt + Offset(0, 7 * dir), on ? ink : AppColors.grey, width: 1.3);
        line(c, pt + Offset(-4, 7 * dir), pt + Offset(4, 7 * dir), on ? ink : AppColors.grey, width: 1.3);
      }
    }

    // Coils and springs at the ends of the row.
    final rowRight = rowLeft + ty.boxes.length * sq;
    void coil(double x, bool lit, String name) {
      final r = Rect.fromLTWH(x, vy + 12, 20, 24);
      box(c, r, fill: lit ? AppColors.amber : AppColors.inkSoft, stroke: ink, radius: 0, width: 1.2);
      line(c, r.bottomLeft, r.topRight, ink, width: 1);
      txt(c, name, Offset(r.center.dx, r.bottom + 8), size: 7.5, bold: true, color: lit ? AppColors.amberDark : AppColors.grey);
    }

    void spring(double x0, double x1) {
      final p = Path()..moveTo(x0, vy + sq / 2);
      const n = 6;
      for (var i = 1; i <= n; i++) {
        p.lineTo(x0 + (x1 - x0) * i / n, vy + sq / 2 + (i == n ? 0 : (i.isOdd ? -7 : 7)));
      }
      c.drawPath(p, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = ink);
    }

    coil(rowLeft - 20, _y1, 'Y1');
    if (ty.springLeft) spring(rowLeft - 20, rowLeft - 36);
    if (ty.coilRight) {
      coil(rowRight, _y2, 'Y2');
      if (ty.springRight) spring(rowRight + 20, rowRight + 36);
    } else if (ty.springRight) {
      spring(rowRight, rowRight + 18);
    }
  }

  /// A cut through the valve body: ports, the spool with its lands, the coil and spring, and air moving
  /// through the passages that are open in this position.
  void _paintInside(Canvas c) {
    final ty = type;
    final ink = AppColors.ink;
    const bx0 = 64.0, bx1 = 256.0, top = 66.0, bot = 108.0, cy = 87.0;
    double px(double f) => 72 + f * 176;
    double portX(String p) => px(ty.top[p] ?? ty.bottom[p]!);
    bool isTop(String p) => ty.top.containsKey(p);
    String sideName(String p) => switch (p) {
      '1' => tr('supply'),
      '3' || '5' => tr('exhaust'),
      _ => tr('to cylinder'),
    };

    // Body with the bore, and the port channels.
    box(c, const Rect.fromLTRB(bx0, top, bx1, bot), fill: const Color(0xFFDDE3EA), stroke: ink, radius: 4, width: 1.3);
    c.drawRect(const Rect.fromLTRB(bx0 + 2, cy - 9, bx1 - 2, cy + 9), Paint()..color = Colors.white);
    for (final p in [...ty.top.keys, ...ty.bottom.keys]) {
      final x = portX(p);
      final r = isTop(p) ? Rect.fromLTRB(x - 6, 36, x + 6, cy - 8) : Rect.fromLTRB(x - 6, cy + 8, x + 6, 144);
      c.drawRect(r, Paint()..color = Colors.white);
      line(c, r.topLeft, r.bottomLeft, ink, width: 1.2);
      line(c, r.topRight, r.bottomRight, ink, width: 1.2);
      final ly = isTop(p) ? 29.0 : 152.0;
      txt(c, p, Offset(x, ly), size: 9, bold: true, color: p == '1' ? AppColors.blueText : ink);
      txt(c, sideName(p), Offset(x, isTop(p) ? 18.0 : 162.0), size: 6.5, color: AppColors.grey);
    }

    // The position the spool is in (or moving to), and its lands: solid steel everywhere except the open passages.
    final box0 = ty.boxes[at];
    final open = <(double, double)>[];
    for (final (a, b) in box0.flows) {
      final xa = portX(a), xb = portX(b);
      open.add((math.min(xa, xb) - 9, math.max(xa, xb) + 9));
    }
    open.sort((a, b) => a.$1.compareTo(b.$1));
    final slide = (pos - at) * 26; // the spool slides into place when it switches
    final lands = <Rect>[];
    var x = bx0 + 2;
    for (final (a, b) in open) {
      if (a > x) lands.add(Rect.fromLTRB(x, cy - 9, a, cy + 9));
      x = math.max(x, b);
    }
    if (x < bx1 - 2) lands.add(Rect.fromLTRB(x, cy - 9, bx1 - 2, cy + 9));
    c.save();
    c.clipRect(const Rect.fromLTRB(bx0 + 2, cy - 9, bx1 - 2, cy + 9));
    line(c, Offset(bx0, cy), Offset(bx1, cy), cSteelLike, width: 5); // spool shaft
    for (final r in lands) {
      box(c, r.shift(Offset(slide, 0)).deflate(.5), fill: const Color(0xFF7D8A97), stroke: ink, radius: 2, width: .8);
    }
    c.restore();

    // Air moving through each open passage: from the outer end of one port, along the bore, out of the other.
    if (pos.round() == at && (pos - at).abs() < .05) {
      for (final (a, b) in box0.flows) {
        final xa = portX(a), xb = portX(b);
        final pts = [
          Offset(xa, isTop(a) ? 38 : 142),
          Offset(xa, cy),
          Offset(xb, cy),
          Offset(xb, isTop(b) ? 38 : 142),
        ];
        final exhaust = b == '3' || b == '5' || (ty.boxes.length < 3 && b == '3');
        final fromSupply = a == '1';
        // Supply air keeps the line under pressure; exhaust air rushes out after a switch, then stops.
        final strength = fromSupply ? (since < 2.5 ? 1.0 : .45) : (1 - since / 2.5).clamp(0.0, 1.0);
        if (strength <= 0) continue;
        final color = (exhaust ? AppColors.grey : AppColors.blue).withValues(alpha: .35 + .65 * strength);
        _dots(c, pts, time * (fromSupply ? 1.4 : 1.8), color, 10);
        // A small arrow where the air leaves.
        final end = pts.last, before = pts[2];
        final dir = (end - before) / (end - before).distance;
        _arrow(c, end - dir * 14, end - dir * 2, color);
      }
    }

    // Coil (left), and spring or second coil (right).
    void coil(double x0, bool lit, String name, {bool right = false}) {
      final r = Rect.fromLTWH(x0, top + 2, 34, bot - top - 4);
      box(c, r, fill: lit ? AppColors.amber : const Color(0xFFB8C0C8), stroke: ink, radius: 3, width: 1.2);
      for (var k = 0; k < 6; k++) {
        final yy = r.top + 5 + k * (r.height - 10) / 5;
        line(c, Offset(r.left + 4, yy), Offset(r.right - 4, yy), lit ? AppColors.amberDark : AppColors.grey, width: 1);
      }
      // Plunger pushing on the spool end.
      final push = lit ? 6.0 : 0.0;
      final pr = right ? Rect.fromLTRB(r.left - 6 - push, cy - 4, r.left + 4, cy + 4) : Rect.fromLTRB(r.right - 4, cy - 4, r.right + 6 + push, cy + 4);
      box(c, pr, fill: cSteelLike, stroke: ink, radius: 1, width: .8);
      txt(c, name, Offset(r.center.dx, r.bottom + 9), size: 8, bold: true, color: lit ? AppColors.amberDark : AppColors.grey);
      if (lit) txt(c, tr('magnet ON'), Offset(r.center.dx, r.top - 8), size: 7, bold: true, color: AppColors.amberDark);
    }

    void spring(double x0, double x1) {
      final p = Path()..moveTo(x0, cy);
      const n = 8;
      for (var i = 1; i <= n; i++) {
        p.lineTo(x0 + (x1 - x0) * i / n, cy + (i == n ? 0 : (i.isOdd ? -8 : 8)));
      }
      c.drawPath(p, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3
        ..color = ink);
    }

    coil(bx0 - 36, _y1, 'Y1');
    if (ty.coilRight) {
      coil(bx1 + 2, _y2, 'Y2', right: true);
    } else {
      spring(bx1, bx1 + 32);
      txt(c, tr('spring'), Offset(bx1 + 16, bot + 9), size: 7, color: AppColors.grey);
    }
  }

  /// Dots moving along a polyline, [n] of them, offset by [t].
  static void _dots(Canvas c, List<Offset> pts, double t, Color color, int n) {
    final segs = <double>[];
    var total = 0.0;
    for (var i = 1; i < pts.length; i++) {
      final d = (pts[i] - pts[i - 1]).distance;
      segs.add(d);
      total += d;
    }
    if (total == 0) return;
    for (var k = 0; k < n; k++) {
      var s = ((t * 40 / total + k / n) % 1) * total;
      for (var i = 0; i < segs.length; i++) {
        if (s <= segs[i] || i == segs.length - 1) {
          final f = segs[i] == 0 ? 0.0 : (s / segs[i]).clamp(0.0, 1.0);
          c.drawCircle(Offset.lerp(pts[i], pts[i + 1], f)!, 2.2, Paint()..color = color);
          break;
        }
        s -= segs[i];
      }
    }
  }

  static void _arrow(Canvas c, Offset a, Offset b, Color color) {
    line(c, a, b, color, width: 1.4);
    final d = (b - a) / (b - a).distance;
    final n = Offset(-d.dy, d.dx);
    c.drawPath(
      Path()
        ..moveTo(b.dx, b.dy)
        ..lineTo((b - d * 6 + n * 3).dx, (b - d * 6 + n * 3).dy)
        ..lineTo((b - d * 6 - n * 3).dx, (b - d * 6 - n * 3).dy)
        ..close(),
      Paint()..color = color,
    );
  }
}

/// FRL unit: filter (bowl, element, water and drain), regulator (knob, spring, gauge) and lubricator (oil drops).
class FrlAnim extends StatefulWidget {
  const FrlAnim({super.key});
  @override
  State<FrlAnim> createState() => _FrlAnimState();
}

class _FrlAnimState extends AnimState<FrlAnim> {
  double set = 6; // bar
  double water = .25; // 0–1 of the bowl
  bool draining = false;
  double s = 0;

  @override
  void tick(double dt) {
    s += dt * 40;
    water = draining ? (water - dt * .6).clamp(0, 1) : (water + dt * .02).clamp(0, .8);
    if (draining && water == 0) draining = false;
  }

  @override
  Widget build(BuildContext context) => AnimFrame(
    label: 'FRL unit animation',
    height: 190,
    painter: _paint,
    caption: water > .6
        ? tr('The filter bowl is nearly full of water. Drain it now, or the water goes on to the valves and cylinders.')
        : trf(
            'Air from the compressor (8 bar, wet and dirty) is spun in the filter bowl: water and dirt fall out and the element stops fine dust. The regulator knob sets the outlet to {p} bar, shown on the gauge. The lubricator adds a fine oil mist (only if the valves need it).',
            {'p': set.toStringAsFixed(1)},
          ),
    controls: [
      sliderRow(tr('Regulator'), set, 1, 8, (v) => setState(() => set = (v * 2).round() / 2), '${set.toStringAsFixed(1)} bar'),
      actionButton(tr('Drain the bowl'), Icons.water_drop_outlined, () => setState(() => draining = true)),
    ],
  );

  void _paint(Canvas c) {
    const py = 62.0;
    final ink = AppColors.ink;
    const body = Color(0xFFDDE3EA);
    // Pipe and the moving air.
    box(c, const Rect.fromLTRB(0, py - 6, 320, py + 6), fill: const Color(0xFFEFF3F8), stroke: ink, radius: 0, width: 1);
    for (var x = (s % 16) - 16; x < 320; x += 16) {
      final dirty = x < 60, oily = x > 262;
      c.drawCircle(Offset(x, py), 2.2, Paint()..color = dirty ? const Color(0xFF8C7B6B) : (oily ? AppColors.amber : cAirLight));
      if (dirty && (x ~/ 16).isEven) c.drawCircle(Offset(x + 6, py + 3), 1.6, Paint()..color = AppColors.blue);
    }
    txt(c, tr('from compressor · 8 bar'), const Offset(48, 10), size: 7.5, color: AppColors.grey);
    txt(c, trf('to machine · {p} bar', {'p': set.toStringAsFixed(1)}), const Offset(276, 10), size: 7.5, bold: true, color: AppColors.blueText);

    // ---- Filter (x 60)
    const fx = 62.0;
    box(c, Rect.fromCenter(center: const Offset(fx, py), width: 46, height: 26), fill: body, stroke: ink, radius: 3, width: 1.2);
    const bowl = Rect.fromLTRB(fx - 18, py + 13, fx + 18, 150);
    final bowlPath = Path()..addRRect(RRect.fromRectAndCorners(bowl, bottomLeft: const Radius.circular(14), bottomRight: const Radius.circular(14)));
    c.drawPath(bowlPath, Paint()..color = const Color(0x22000000));
    c.save();
    c.clipPath(bowlPath);
    final wl = bowl.bottom - water * (bowl.height - 10);
    c.drawRect(Rect.fromLTRB(bowl.left, wl, bowl.right, bowl.bottom), Paint()..color = AppColors.blue.withValues(alpha: .45));
    c.restore();
    c.drawPath(bowlPath, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = ink);
    // Element (a dashed cylinder) and swirl arrows.
    for (var y = bowl.top + 4; y < bowl.top + 40; y += 5) {
      line(c, Offset(fx - 6, y), Offset(fx - 6, y + 3), AppColors.grey, width: 1.2);
      line(c, Offset(fx + 6, y), Offset(fx + 6, y + 3), AppColors.grey, width: 1.2);
    }
    final sw = (s / 20) % 1;
    c.drawArc(Rect.fromCenter(center: Offset(fx, bowl.top + 22), width: 30, height: 12), sw * 6.28, 4, false, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = AppColors.blue);
    // Drain valve under the bowl.
    box(c, Rect.fromCenter(center: const Offset(fx, 155), width: 10, height: 8), fill: draining ? AppColors.amber : body, stroke: ink, radius: 1, width: 1);
    if (draining) {
      for (var k = 0; k < 3; k++) {
        c.drawCircle(Offset(fx, 162 + ((s / 2 + k * 3) % 8)), 1.8, Paint()..color = AppColors.blue);
      }
    }
    txt(c, tr('FILTER'), const Offset(fx, 176), size: 8.5, bold: true);
    txt(c, tr('water, dirt out'), const Offset(fx, 186), size: 7, color: AppColors.grey);

    // ---- Regulator (x 160): knob, spring, diaphragm; gauge below.
    const rx = 160.0;
    box(c, Rect.fromCenter(center: const Offset(rx, py), width: 46, height: 26), fill: body, stroke: ink, radius: 3, width: 1.2);
    box(c, Rect.fromCenter(center: const Offset(rx, 22), width: 26, height: 12), fill: ink, radius: 3);
    final turns = (set - 1) / 7; // knob screwed in → spring shorter → more pressure
    final top = 30 + turns * 10;
    box(c, Rect.fromLTRB(rx - 2, 28, rx + 2, top), fill: cSteelLike);
    final spr = Path()..moveTo(rx, top);
    const n = 7;
    for (var i = 1; i <= n; i++) {
      final y = top + (py - 14 - top) * i / n;
      spr.lineTo(rx + (i == n ? 0 : (i.isOdd ? -7 : 7)), y);
    }
    c.drawPath(spr, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = ink);
    line(c, Offset(rx - 16, py - 13), Offset(rx + 16, py - 13), ink, width: 1.6); // diaphragm
    txt(c, tr('knob'), const Offset(rx + 30, 22), size: 7, color: AppColors.grey);
    txt(c, tr('spring'), Offset(rx + 30, (top + py - 14) / 2), size: 7, color: AppColors.grey);
    // Gauge.
    const g = Offset(rx, 118.0);
    line(c, Offset(rx, py + 13), Offset(rx, g.dy - 22), ink, width: 2);
    c.drawCircle(g, 22, Paint()..color = Colors.white);
    c.drawCircle(g, 22, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = ink);
    for (var b = 0; b <= 10; b += 2) {
      final a = 2.36 + b / 10 * 4.71;
      final u = Offset(_cos(a), _sin(a));
      line(c, g + u * 17, g + u * 21, ink, width: 1);
      txt(c, '$b', g + u * 12, size: 5.5, color: AppColors.grey, fixed: true);
    }
    final na = 2.36 + set / 10 * 4.71;
    line(c, g, g + Offset(_cos(na), _sin(na)) * 17, AppColors.red, width: 1.6);
    c.drawCircle(g, 2, Paint()..color = ink);
    txt(c, 'bar', g + const Offset(0, 10), size: 5.5, color: AppColors.grey);
    txt(c, tr('REGULATOR'), const Offset(rx, 176), size: 8.5, bold: true);
    txt(c, tr('sets the pressure'), const Offset(rx, 186), size: 7, color: AppColors.grey);

    // ---- Lubricator (x 258): sight dome with drops, oil bowl.
    const lx = 258.0;
    box(c, Rect.fromCenter(center: const Offset(lx, py), width: 46, height: 26), fill: body, stroke: ink, radius: 3, width: 1.2);
    final dome = Rect.fromCenter(center: const Offset(lx, py - 22), width: 18, height: 18);
    c.drawOval(dome, Paint()..color = Colors.white);
    c.drawOval(dome, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = ink);
    final dropY = dome.top + 3 + ((s / 3) % 12);
    c.drawCircle(Offset(lx, dropY), 2, Paint()..color = AppColors.amber);
    const ob = Rect.fromLTRB(lx - 18, py + 13, lx + 18, 140);
    final obPath = Path()..addRRect(RRect.fromRectAndCorners(ob, bottomLeft: const Radius.circular(12), bottomRight: const Radius.circular(12)));
    c.save();
    c.clipPath(obPath);
    c.drawRect(Rect.fromLTRB(ob.left, ob.top + 18, ob.right, ob.bottom), Paint()..color = AppColors.amber.withValues(alpha: .5));
    c.restore();
    c.drawPath(obPath, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = ink);
    line(c, Offset(lx, ob.bottom - 6), Offset(lx, dome.bottom), AppColors.amberDark, width: 1.2); // oil tube
    txt(c, tr('drops'), Offset(lx + 24, py - 22), size: 7, color: AppColors.grey);
    txt(c, tr('LUBRICATOR'), const Offset(lx, 176), size: 8.5, bold: true);
    txt(c, tr('adds oil mist'), const Offset(lx, 186), size: 7, color: AppColors.grey);
  }
}

const cAirLight = Color(0xFF6CB4EE);
const cSteelLike = Color(0xFF9AA4AE);
double _cos(double a) => math.cos(a);
double _sin(double a) => math.sin(a);

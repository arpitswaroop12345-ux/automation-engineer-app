import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'anim_kit.dart';
import 'mech_animations.dart' show arrow, cSteel, cSteelDark;

/// One GD&T characteristic: its frame, its tolerance zone and what the real feature does inside it.
class GdtItem {
  const GdtItem(this.id, this.name, this.group, this.cells, this.caption);
  final String id;
  final String name;
  final String group;

  /// Feature control frame cells after the symbol, e.g. ['0.05', 'A'].
  final List<String> cells;
  final String caption;
}

const gdtItems = <GdtItem>[
  GdtItem('straightness', 'Straightness', 'Form', ['0.02'],
      'Each line along the surface must lie between two parallel lines 0.02 mm apart. Checks one line at a time — a bent pin fails.'),
  GdtItem('flatness', 'Flatness', 'Form', ['0.05'],
      'The whole surface must lie between two parallel planes 0.05 mm apart. No datum: it controls the surface on its own.'),
  GdtItem('circularity', 'Circularity (roundness)', 'Form', ['0.02'],
      'Each cross-section must lie between two concentric circles 0.02 mm apart (on radius). An oval or lobed shaft fails.'),
  GdtItem('cylindricity', 'Cylindricity', 'Form', ['0.03'],
      'The whole surface must lie between two coaxial cylinders 0.03 mm apart. Roundness + straightness + taper all in one.'),
  GdtItem('line-profile', 'Profile of a line', 'Profile', ['0.1', 'A'],
      'Each cross-section of a curved edge must lie inside a band 0.1 mm wide around the true (CAD) curve.'),
  GdtItem('surface-profile', 'Profile of a surface', 'Profile', ['0.2', 'A', 'B'],
      'The whole curved surface must lie inside a 0.2 mm shell around the true shape. The most powerful tolerance — it can control size, form, orientation and location.'),
  GdtItem('perpendicularity', 'Perpendicularity', 'Orientation', ['0.05', 'A'],
      'The wall must lie between two planes 0.05 mm apart that are exactly 90° to datum A.'),
  GdtItem('parallelism', 'Parallelism', 'Orientation', ['0.05', 'A'],
      'The top face must lie between two planes 0.05 mm apart that are parallel to datum A. It does not control the height — only the tilt and waviness.'),
  GdtItem('angularity', 'Angularity', 'Orientation', ['0.05', 'A'],
      'The sloped face must lie between two planes 0.05 mm apart at exactly 30° (boxed, basic) to datum A.'),
  GdtItem('position', 'Position', 'Location', ['Ø0.1', 'A', 'B', 'C'],
      'The hole axis must be inside a Ø0.1 cylinder at the exact (boxed) distances from datums A, B and C. The most used GD&T symbol.'),
  GdtItem('concentricity', 'Concentricity', 'Location', ['Ø0.05', 'A'],
      'The median points of the bore must be inside a Ø0.05 zone around datum axis A. Removed from ASME Y14.5-2018 (still in ISO) — use position or runout instead.'),
  GdtItem('symmetry', 'Symmetry', 'Location', ['0.1', 'A'],
      'The centre plane of the slot must be between two planes 0.1 apart, centred on datum plane A. Also removed from ASME 2018 — use position.'),
  GdtItem('circular-runout', 'Circular runout', 'Runout', ['0.05', 'A'],
      'Spin the part on datum axis A. At each section the dial indicator may move at most 0.05 mm (full indicator movement).'),
  GdtItem('total-runout', 'Total runout', 'Runout', ['0.05', 'A'],
      'Spin the part AND slide the indicator along the whole surface: the total needle movement must stay within 0.05 mm.'),
  GdtItem('datum', 'Datums A, B, C (3-2-1)', 'Datums', [],
      'Datum A: the part rests on 3 points (primary plane). B: pushed against 2 points. C: against 1 point. This locks all 6 degrees of freedom, just like a fixture.'),
  GdtItem('mmc', 'MMC and bonus tolerance', 'Modifiers', ['Ø0.1 (M)', 'A', 'B', 'C'],
      '(M) — an M in a circle — means maximum material condition. The Ø0.1 position tolerance applies when the hole is smallest (Ø10.0). As the hole grows, the extra size is added as bonus tolerance.'),
];

GdtItem gdtItem(String id) => gdtItems.firstWhere((g) => g.id == id, orElse: () => gdtItems.first);

class GdtAnim extends StatefulWidget {
  const GdtAnim({super.key, this.symbol});

  /// Starts on this characteristic; null = the first one.
  final String? symbol;

  @override
  State<GdtAnim> createState() => _GdtAnimState();
}

class _GdtAnimState extends AnimState<GdtAnim> {
  late int k = math.max(0, gdtItems.indexWhere((g) => g.id == widget.symbol));
  double hole = 10.2;

  GdtItem get item => gdtItems[k];

  @override
  Widget build(BuildContext context) {
    final it = item;
    final controls = <Widget>[
      if (it.id == 'mmc')
        sliderRow('Hole', hole, 10.0, 10.4, (v) => setState(() => hole = v), 'Ø${hole.toStringAsFixed(2)}'),
      if (widget.symbol == null) ...[
        actionButton('Previous', Icons.chevron_left, () => setState(() => k = (k - 1 + gdtItems.length) % gdtItems.length)),
        actionButton('Next', Icons.chevron_right, () => setState(() => k = (k + 1) % gdtItems.length)),
      ],
    ];
    final cap = it.id == 'mmc'
        ? 'Hole Ø${hole.toStringAsFixed(2)} → allowed position zone Ø${(0.1 + hole - 10.0).toStringAsFixed(2)} (0.1 + bonus ${(hole - 10.0).toStringAsFixed(2)}). ${it.caption}'
        : it.caption;
    return AnimFrame(
      label: 'GD&T ${it.name} animation',
      painter: _paint,
      caption: '${it.group} · ${it.name}. $cap',
      controls: controls,
    );
  }

  // -------------------------------------------------------------------------

  void _paint(Canvas c) {
    final it = item;
    _frame(c, it);
    final w = math.sin(time * 2);
    switch (it.id) {
      case 'straightness':
        box(c, const Rect.fromLTWH(30, 96, 260, 44), fill: cSteel, radius: 0);
        final pts = [for (var i = 0; i <= 52; i++) Offset(30 + i * 5.0, 96 + 3 * math.sin(i * .35 + time) * (.7 + .3 * w))];
        _fillUnder(c, pts, 96, cSteel);
        poly(c, pts, AppColors.ink, width: 1.5);
        _zone(c, const Offset(24, 92), const Offset(296, 92));
        _zone(c, const Offset(24, 100), const Offset(296, 100));
        _note(c, 'zone: two parallel lines 0.02 apart (enlarged)', const Offset(160, 160));
      case 'flatness':
        box(c, const Rect.fromLTWH(40, 110, 240, 44), fill: cSteel, radius: 0);
        final pts = [for (var i = 0; i <= 40; i++) Offset(40 + i * 6.0, 104 + 4 * math.sin(i * .7 + time * 2) * (.6 + .4 * w))];
        _fillUnder(c, pts, 110, cSteel);
        poly(c, pts, AppColors.ink, width: 1.5);
        _zone(c, const Offset(30, 98), const Offset(290, 98));
        _zone(c, const Offset(30, 110), const Offset(290, 110));
        _note(c, 'zone: two parallel planes 0.05 apart (enlarged)', const Offset(160, 168));
      case 'circularity':
        const ctr = Offset(110, 108);
        _wobblyCircle(c, ctr, 44, 3.5, 5);
        _zoneCircle(c, ctr, 40);
        _zoneCircle(c, ctr, 48);
        _note(c, 'cross-section', const Offset(110, 168));
        _note(c, 'zone: 2 concentric circles', const Offset(240, 90));
        _note(c, '0.02 apart on radius', const Offset(240, 104));
      case 'cylindricity':
        _wobblyCircle(c, const Offset(66, 108), 32, 3, 4);
        _zoneCircle(c, const Offset(66, 108), 28);
        _zoneCircle(c, const Offset(66, 108), 36);
        final top = [for (var i = 0; i <= 30; i++) Offset(130 + i * 5.0, 76 + 3 * math.sin(i * .5 + time * 2))];
        final bot = [for (var i = 0; i <= 30; i++) Offset(130 + i * 5.0, 140 + 3 * math.sin(i * .5 + time * 2 + 1))];
        final body = Path()..moveTo(top.first.dx, top.first.dy);
        for (final p in [...top, ...bot.reversed]) {
          body.lineTo(p.dx, p.dy);
        }
        body.close();
        c.drawPath(body, Paint()..color = cSteel);
        poly(c, top, AppColors.ink, width: 1.4);
        poly(c, bot, AppColors.ink, width: 1.4);
        for (final y in const [72.0, 80.0, 136.0, 144.0]) {
          _zone(c, Offset(124, y), Offset(286, y));
        }
        _note(c, 'end view', const Offset(66, 160));
        _note(c, 'side view: two coaxial cylinders', const Offset(205, 160));
      case 'line-profile':
      case 'surface-profile':
        final surface = it.id == 'surface-profile';
        Offset curve(double t, double off) {
          final x = 40 + t * 240;
          final y = 130 - 50 * math.sin(t * math.pi) + off;
          return Offset(x, y);
        }
        if (surface) {
          final back = [for (var i = 0; i <= 40; i++) curve(i / 40, 0) + const Offset(22, -18)];
          final front = [for (var i = 0; i <= 40; i++) curve(i / 40, 0)];
          final p = Path()..moveTo(front.first.dx, front.first.dy);
          for (final q in [...front, ...back.reversed]) {
            p.lineTo(q.dx, q.dy);
          }
          p.close();
          c.drawPath(p, Paint()..color = const Color(0xFFD5DAE0));
          poly(c, back, cSteelDark, width: 1.2);
        }
        final base = Path()..moveTo(40, 160);
        for (var i = 0; i <= 40; i++) {
          final q = curve(i / 40, 0);
          base.lineTo(q.dx, q.dy);
        }
        base
          ..lineTo(280, 160)
          ..close();
        c.drawPath(base, Paint()..color = cSteel);
        final real = [for (var i = 0; i <= 40; i++) curve(i / 40, 3.5 * math.sin(i * .6 + time * 2))];
        poly(c, real, AppColors.ink, width: 1.5);
        final outer = [for (var i = 0; i <= 40; i++) curve(i / 40, -6)];
        final inner = [for (var i = 0; i <= 40; i++) curve(i / 40, 6)];
        _dashedPoly(c, outer);
        _dashedPoly(c, inner);
        line(c, const Offset(30, 160), const Offset(290, 160), AppColors.ink, width: 1.5);
        txt(c, 'A', const Offset(296, 168), size: 10, bold: true);
        _note(c, surface ? 'zone: a shell around the true surface' : 'zone: a band around the true curve', const Offset(160, 50));
      case 'perpendicularity':
        _datumBase(c);
        final lean = w * 4;
        final wall = Path()
          ..moveTo(150, 146)
          ..lineTo(150 + lean, 52)
          ..lineTo(180 + lean, 52)
          ..lineTo(180, 146)
          ..close();
        c.drawPath(wall, Paint()..color = cSteel);
        line(c, const Offset(180, 146), Offset(180 + lean, 52), AppColors.ink, width: 1.5);
        _zone(c, const Offset(175, 146), const Offset(175, 44));
        _zone(c, const Offset(185, 146), const Offset(185, 44));
        _note(c, 'zone at 90° to A', const Offset(245, 80));
      case 'parallelism':
        _datumBase(c);
        box(c, const Rect.fromLTWH(60, 90, 200, 56), fill: cSteel, radius: 0);
        final pts = [for (var i = 0; i <= 40; i++) Offset(60 + i * 5.0, 86 + w * 3 * (i / 40 - .5) + 1.5 * math.sin(i * .8 + time * 3))];
        _fillUnder(c, pts, 92, cSteel);
        poly(c, pts, AppColors.ink, width: 1.5);
        _zone(c, const Offset(50, 80), const Offset(270, 80));
        _zone(c, const Offset(50, 92), const Offset(270, 92));
        _note(c, 'zone parallel to A', const Offset(160, 66));
      case 'angularity':
        _datumBase(c);
        const ang = 30 * math.pi / 180;
        final w0 = Path()
          ..moveTo(60, 146)
          ..lineTo(260, 146)
          ..lineTo(260, 146 - 200 * math.tan(ang))
          ..close();
        c.drawPath(w0, Paint()..color = cSteel);
        final d = Offset(math.cos(ang), -math.sin(ang));
        final n = Offset(-d.dy, d.dx);
        final real = [for (var i = 0; i <= 30; i++) const Offset(60, 146) + d * (i * 7.6) + n * (2.5 * math.sin(i * .7 + time * 2))];
        poly(c, real, AppColors.ink, width: 1.5);
        _zone(c, const Offset(60, 146) + n * 6, const Offset(60, 146) + d * 232 + n * 6);
        _zone(c, const Offset(60, 146) - n * 6, const Offset(60, 146) + d * 232 - n * 6);
        box(c, const Rect.fromLTWH(92, 126, 30, 14), fill: Colors.white, stroke: AppColors.ink, radius: 0, width: 1);
        txt(c, '30°', const Offset(107, 133), size: 9, fixed: true);
      case 'position':
        box(c, const Rect.fromLTWH(60, 46, 200, 110), fill: cSteel, radius: 0);
        final hc = Offset(180 + w * 3, 100 + math.cos(time * 1.3) * 3);
        c.drawCircle(hc, 16, Paint()..color = Colors.white);
        c.drawCircle(hc, 16, _stroke(AppColors.ink, 1));
        c.drawCircle(const Offset(180, 100), 5, _stroke(AppColors.green, 1.5));
        c.drawCircle(hc, 1.8, Paint()..color = AppColors.red);
        // Centre lines of the true position.
        line(c, const Offset(150, 100), const Offset(210, 100), AppColors.grey, width: .8);
        line(c, const Offset(180, 70), const Offset(180, 130), AppColors.grey, width: .8);
        // 120 from datum B (left edge) to the hole centre, 55 from datum C (bottom edge).
        line(c, const Offset(60, 158), const Offset(60, 176), AppColors.grey, width: .8);
        line(c, const Offset(180, 132), const Offset(180, 176), AppColors.grey, width: .8);
        _dim(c, const Offset(60, 170), const Offset(180, 170), '120');
        line(c, const Offset(262, 156), const Offset(292, 156), AppColors.grey, width: .8);
        line(c, const Offset(212, 100), const Offset(292, 100), AppColors.grey, width: .8);
        _dim(c, const Offset(284, 156), const Offset(284, 100), '55', vertical: true);
        _datumTag(c, const Offset(60, 72), const Offset(-1, 0), 'B');
        _datumTag(c, const Offset(232, 156), const Offset(0, 1), 'C');
        _note(c, 'A = back face', const Offset(108, 38));
      case 'concentricity':
        const ctr = Offset(120, 104);
        c.drawCircle(ctr, 56, Paint()..color = cSteel);
        c.drawCircle(ctr, 56, _stroke(AppColors.ink, 1.2));
        final bc = ctr + Offset(w * 3, math.cos(time * 1.5) * 3);
        c.drawCircle(bc, 26, Paint()..color = Colors.white);
        c.drawCircle(bc, 26, _stroke(AppColors.ink, 1.2));
        c.drawCircle(ctr, 4, _stroke(AppColors.green, 1.5));
        c.drawCircle(bc, 1.8, Paint()..color = AppColors.red);
        _note(c, 'datum axis A = outer Ø', const Offset(250, 70));
        _note(c, 'bore centre must stay', const Offset(250, 100));
        _note(c, 'inside the green zone', const Offset(250, 114));
      case 'symmetry':
        box(c, const Rect.fromLTWH(60, 60, 200, 96), fill: cSteel, radius: 0);
        final sx = 160 + w * 4;
        box(c, Rect.fromLTWH(sx - 20, 60, 40, 50), fill: Colors.white, radius: 0);
        line(c, Offset(sx, 52), Offset(sx, 118), AppColors.red, width: 1.2);
        _zone(c, const Offset(155, 44), const Offset(155, 164));
        _zone(c, const Offset(165, 44), const Offset(165, 164));
        _note(c, 'datum plane A = centre of block', const Offset(160, 172));
      case 'circular-runout':
      case 'total-runout':
        final total = it.id == 'total-runout';
        box(c, const Rect.fromLTWH(40, 92, 240, 36), fill: cSteel, radius: 3);
        for (var x = 40 + (time * 30) % 16; x < 280; x += 16) {
          line(c, Offset(x, 93), Offset(x, 127), Colors.white.withValues(alpha: .5), width: 1);
        }
        for (final x in const [70.0, 250.0]) {
          final v = Path()
            ..moveTo(x - 16, 150)
            ..lineTo(x, 128)
            ..lineTo(x + 16, 150)
            ..close();
          c.drawPath(v, Paint()..color = AppColors.ink);
        }
        txt(c, 'A', const Offset(160, 160), size: 10, bold: true);
        final ix = total ? 90 + 140 * (.5 - .5 * math.cos(time * .7)) : 160.0;
        final dev = math.sin(time * 6);
        box(c, Rect.fromLTWH(ix - 18, 40, 36, 36), fill: Colors.white, stroke: AppColors.ink, radius: 18);
        line(c, Offset(ix, 58), Offset(ix, 58) + Offset(math.sin(dev * .8), -math.cos(dev * .8)) * 14, AppColors.red, width: 2);
        line(c, Offset(ix, 76), Offset(ix, 91), AppColors.ink, width: 2);
        if (total) arrow(c, const Offset(100, 32), const Offset(220, 32), AppColors.green, width: 1.5);
        _note(c, total ? 'indicator slides along' : 'one section at a time', const Offset(250, 58));
      case 'datum':
        final slide = (1 - (time * .5 % 2).clamp(0.0, 1.0)) * 20.0;
        final part = Rect.fromLTWH(84 + slide, 66 - slide * .5, 150, 70);
        box(c, part, fill: cSteel, stroke: AppColors.ink, radius: 2, width: 1);
        for (final x in const [100.0, 160.0, 220.0]) {
          c.drawCircle(Offset(x, 142), 5, Paint()..color = AppColors.amber);
        }
        for (final y in const [80.0, 122.0]) {
          c.drawCircle(Offset(78, y), 5, Paint()..color = AppColors.blue);
        }
        c.drawCircle(const Offset(270, 101), 5, Paint()..color = AppColors.red);
        txt(c, 'A · 3 points', const Offset(160, 160), size: 9, bold: true, color: AppColors.amberDark);
        txt(c, 'B · 2', const Offset(56, 101), size: 9, bold: true, color: AppColors.blue);
        txt(c, 'C · 1 (end)', const Offset(282, 82), size: 9, bold: true, color: AppColors.red);
      case 'mmc':
        box(c, const Rect.fromLTWH(40, 46, 160, 120), fill: cSteel, radius: 0);
        const ctr = Offset(120, 106);
        final r = 26 + (hole - 10) * 30;
        c.drawCircle(ctr + Offset(w * 2, 0), r, Paint()..color = Colors.white);
        c.drawCircle(ctr + Offset(w * 2, 0), r, _stroke(AppColors.ink, 1));
        final zr = (0.1 + hole - 10.0) * 25;
        c.drawCircle(ctr, zr, _stroke(AppColors.green, 1.5));
        txt(c, 'zone Ø${(0.1 + hole - 10).toStringAsFixed(2)}', const Offset(260, 90), size: 10, bold: true, color: AppColors.green);
        txt(c, 'hole Ø${hole.toStringAsFixed(2)}', const Offset(260, 110), size: 10, bold: true);
        _note(c, 'size limits Ø10.0–10.4', const Offset(260, 130));
    }
  }

  // -------------------------------------------------------------------------

  void _frame(Canvas c, GdtItem it) {
    var x = 12.0;
    const y = 6.0, h = 22.0;
    final cells = [if (it.id != 'datum') '', ...it.cells];
    for (var i = 0; i < cells.length; i++) {
      final wd = i == 0 && it.id != 'datum' ? 26.0 : math.max(22.0, cells[i].length * 7.0 + 10);
      box(c, Rect.fromLTWH(x, y, wd, h), fill: Colors.white, stroke: AppColors.ink, radius: 0, width: 1.2);
      if (i == 0 && it.id != 'datum') {
        gdtSymbol(c, Offset(x + 13, y + h / 2), it.id == 'mmc' ? 'position' : it.id);
      } else {
        txt(c, cells[i], Offset(x + wd / 2, y + h / 2), size: 10, bold: true, fixed: true);
      }
      x += wd;
    }
    if (it.id == 'datum') {
      for (final (i, l) in const ['A', 'B', 'C'].indexed) {
        final bx = 14.0 + i * 30;
        box(c, Rect.fromLTWH(bx, 6, 20, 18), fill: Colors.white, stroke: AppColors.ink, radius: 0, width: 1.2);
        txt(c, l, Offset(bx + 10, 15), size: 10, bold: true);
        final tri = Path()
          ..moveTo(bx + 4, 30)
          ..lineTo(bx + 16, 30)
          ..lineTo(bx + 10, 24)
          ..close();
        c.drawPath(tri, Paint()..color = AppColors.ink);
      }
    }
  }

  Paint _stroke(Color color, double w) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..color = color;

  void _note(Canvas c, String s, Offset at) => txt(c, s, at, size: 8.5, color: AppColors.green, bold: true, maxWidth: 150);

  void _datumBase(Canvas c) {
    box(c, const Rect.fromLTWH(40, 146, 240, 16), fill: cSteelDark, radius: 0);
    txt(c, 'A', const Offset(30, 154), size: 10, bold: true);
  }

  void _fillUnder(Canvas c, List<Offset> pts, double baseY, Color color) {
    final p = Path()..moveTo(pts.first.dx, baseY + 4);
    for (final q in pts) {
      p.lineTo(q.dx, q.dy);
    }
    p
      ..lineTo(pts.last.dx, baseY + 4)
      ..close();
    c.drawPath(p, Paint()..color = color);
  }

  void _wobblyCircle(Canvas c, Offset ctr, double r, double amp, int lobes) {
    final p = Path();
    for (var i = 0; i <= 72; i++) {
      final a = i / 72 * 2 * math.pi;
      final rr = r + amp * math.sin(lobes * a + time * 2);
      final q = ctr + Offset(math.cos(a), math.sin(a)) * rr;
      i == 0 ? p.moveTo(q.dx, q.dy) : p.lineTo(q.dx, q.dy);
    }
    p.close();
    c.drawPath(p, Paint()..color = cSteel);
    c.drawPath(p, _stroke(AppColors.ink, 1.4));
  }

  void _zone(Canvas c, Offset a, Offset b) {
    final d = b - a;
    final len = d.distance;
    final u = d / len;
    for (var s = 0.0; s < len; s += 8) {
      line(c, a + u * s, a + u * math.min(s + 4, len), AppColors.green, width: 1.2);
    }
  }

  void _zoneCircle(Canvas c, Offset ctr, double r) {
    final n = (2 * math.pi * r / 8).floor();
    for (var i = 0; i < n; i++) {
      final a0 = i / n * 2 * math.pi;
      c.drawArc(Rect.fromCircle(center: ctr, radius: r), a0, math.pi / n, false, _stroke(AppColors.green, 1.2));
    }
  }

  void _dashedPoly(Canvas c, List<Offset> pts) {
    for (final m in polyPath(pts).computeMetrics()) {
      for (var s = 0.0; s < m.length; s += 8) {
        c.drawPath(m.extractPath(s, math.min(s + 4, m.length)), _stroke(AppColors.green, 1.2));
      }
    }
  }

  /// Dimension line with an arrowhead at each end and the value in a box (basic dimension).
  void _dim(Canvas c, Offset a, Offset b, String v, {bool vertical = false}) {
    line(c, a, b, AppColors.ink, width: .9);
    final d = (b - a) / (b - a).distance;
    final n = Offset(-d.dy, d.dx);
    for (final (tip, dir) in [(a, d), (b, -d)]) {
      c.drawPath(
        Path()
          ..moveTo(tip.dx, tip.dy)
          ..lineTo((tip + dir * 7 + n * 2.6).dx, (tip + dir * 7 + n * 2.6).dy)
          ..lineTo((tip + dir * 7 - n * 2.6).dx, (tip + dir * 7 - n * 2.6).dy)
          ..close(),
        Paint()..color = AppColors.ink,
      );
    }
    final m = (a + b) / 2;
    box(c, Rect.fromCenter(center: m, width: 24, height: 12), fill: Colors.white, stroke: AppColors.ink, radius: 0, width: 1);
    txt(c, v, m, size: 8, fixed: true);
  }

  /// Datum feature symbol: a filled triangle on the edge, a short leader and the letter in a box.
  void _datumTag(Canvas c, Offset on, Offset out, String letter) {
    final n = Offset(-out.dy, out.dx);
    c.drawPath(
      Path()
        ..moveTo((on + n * 4.5).dx, (on + n * 4.5).dy)
        ..lineTo((on - n * 4.5).dx, (on - n * 4.5).dy)
        ..lineTo((on + out * 6).dx, (on + out * 6).dy)
        ..close(),
      Paint()..color = AppColors.ink,
    );
    final boxC = on + out * 17;
    line(c, on + out * 6, boxC - out * 6, AppColors.ink, width: 1);
    box(c, Rect.fromCenter(center: boxC, width: 12, height: 12), fill: Colors.white, stroke: AppColors.ink, radius: 0, width: 1);
    txt(c, letter, boxC, size: 8.5, bold: true);
  }
}

/// Draws the ISO/ASME symbol for a characteristic, about 18 units wide.
void gdtSymbol(Canvas c, Offset o, String id) {
  final p = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.4
    ..strokeCap = StrokeCap.round
    ..color = AppColors.ink;
  void l(double x1, double y1, double x2, double y2) => c.drawLine(o + Offset(x1, y1), o + Offset(x2, y2), p);
  switch (id) {
    case 'straightness':
      l(-8, 0, 8, 0);
    case 'flatness':
      c.drawPath(polyPath([o + const Offset(-8, 4), o + const Offset(4, 4), o + const Offset(8, -4), o + const Offset(-4, -4), o + const Offset(-8, 4)]), p);
    case 'circularity':
      c.drawCircle(o, 6, p);
    case 'cylindricity':
      c.drawCircle(o, 5, p);
      l(-6, 7, 0, -7);
      l(0, 7, 6, -7);
    case 'line-profile':
      c.drawArc(Rect.fromCircle(center: o + const Offset(0, 4), radius: 8), math.pi, math.pi, false, p);
    case 'surface-profile':
      c.drawArc(Rect.fromCircle(center: o + const Offset(0, 4), radius: 8), math.pi, math.pi, false, p);
      l(-8, 4, 8, 4);
    case 'perpendicularity':
      l(-8, 6, 8, 6);
      l(0, 6, 0, -7);
    case 'parallelism':
      l(-5, 7, 1, -7);
      l(-1, 7, 5, -7);
    case 'angularity':
      l(-8, 6, 8, 6);
      l(-8, 6, 6, -6);
    case 'position':
      c.drawCircle(o, 5.5, p);
      l(-9, 0, 9, 0);
      l(0, -9, 0, 9);
    case 'concentricity':
      c.drawCircle(o, 3, p);
      c.drawCircle(o, 7, p);
    case 'symmetry':
      l(-5, -5, 5, -5);
      l(-8, 0, 8, 0);
      l(-5, 5, 5, 5);
    case 'circular-runout':
      l(-5, 7, 5, -5);
      c.drawPath(
          Path()
            ..moveTo((o + const Offset(5, -5)).dx, (o + const Offset(5, -5)).dy)
            ..lineTo((o + const Offset(-1, -5)).dx, (o + const Offset(-1, -5)).dy)
            ..lineTo((o + const Offset(5, 1)).dx, (o + const Offset(5, 1)).dy)
            ..close(),
          Paint()..color = AppColors.ink);
    case 'total-runout':
      l(-8, 7, 8, 7);
      for (final dx in const [-6.0, 1.0]) {
        l(dx, 7, dx + 6, -5);
        c.drawPath(
            Path()
              ..moveTo((o + Offset(dx + 6, -5)).dx, (o + Offset(dx + 6, -5)).dy)
              ..lineTo((o + Offset(dx + 1, -5)).dx, (o + Offset(dx + 1, -5)).dy)
              ..lineTo((o + Offset(dx + 6, 0)).dx, (o + Offset(dx + 6, 0)).dy)
              ..close(),
            Paint()..color = AppColors.ink);
      }
  }
}

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../l10n/lang.dart';
import '../theme.dart';
import 'anim_kit.dart';
import 'gdt_animation.dart' show gdtSymbol;
import 'mech_animations.dart' show arrow, cSteel, cSteelDark;

/// Diagrams for the mechanical design course: a sample drawing, section views, flat patterns,
/// weld symbols and joints, the feature control frame, DXF layers and structural sections.
/// Most of them are walked through step by step with Previous / Next, one idea at a time.

// ----------------------------------------------------------------------------- shared helpers

/// Highlight behind the part of the picture the current step talks about.
void _mark(Canvas c, Rect r) {
  final rr = RRect.fromRectAndRadius(r, const Radius.circular(5));
  c.drawRRect(rr, Paint()..color = AppColors.amber.withValues(alpha: .22));
  c.drawRRect(
    rr,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = AppColors.amberDark,
  );
}

Paint _stroke(double w, [Color color = AppColors.ink]) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round
  ..color = color;

void _dashed(Canvas c, Offset a, Offset b, Paint p, {double dash = 4, double gap = 3}) {
  final d = b - a, len = d.distance;
  if (len == 0) return;
  final u = d / len;
  for (var s = 0.0; s < len; s += dash + gap) {
    c.drawLine(a + u * s, a + u * math.min(s + dash, len), p);
  }
}

/// Thin chain line (centre line): long dash, short dash.
void _chain(Canvas c, Offset a, Offset b, {Color color = AppColors.grey}) {
  final d = b - a, len = d.distance;
  final u = d / len;
  final p = _stroke(.8, color);
  for (var s = 0.0; s < len; s += 14) {
    c.drawLine(a + u * s, a + u * math.min(s + 8, len), p);
    if (s + 10 < len) c.drawLine(a + u * (s + 10), a + u * math.min(s + 11.5, len), p);
  }
}

/// 45° hatching inside [area].
void _hatch(Canvas c, Path area, {double gap = 5, Color color = AppColors.ink}) {
  final b = area.getBounds();
  c.save();
  c.clipPath(area);
  final p = _stroke(.8, color);
  for (var x = b.left - b.height; x < b.right; x += gap) {
    c.drawLine(Offset(x, b.bottom), Offset(x + b.height, b.top), p);
  }
  c.restore();
}

/// A dimension line with arrow heads, extension stubs and its value in the middle.
void _dim(Canvas c, Offset a, Offset b, String text, {Color color = AppColors.ink, double size = 7.5}) {
  final p = _stroke(.8, color);
  c.drawLine(a, b, p);
  final u = (b - a) / (b - a).distance;
  final n = Offset(-u.dy, u.dx);
  for (final (pt, dir) in [(a, u), (b, -u)]) {
    final head = Path()
      ..moveTo(pt.dx, pt.dy)
      ..lineTo((pt + dir * 5 + n * 2).dx, (pt + dir * 5 + n * 2).dy)
      ..lineTo((pt + dir * 5 - n * 2).dx, (pt + dir * 5 - n * 2).dy)
      ..close();
    c.drawPath(head, Paint()..color = color);
  }
  final m = (a + b) / 2;
  final vertical = (b - a).dx.abs() < (b - a).dy.abs();
  if (vertical) {
    c.save();
    c.translate(m.dx - 6, m.dy);
    c.rotate(-math.pi / 2);
    txt(c, text, Offset.zero, size: size, color: color, fixed: true);
    c.restore();
  } else {
    // The number sits just above the dimension line (no white box, so a highlight behind it stays visible).
    txt(c, text, m + Offset(0, -size * .85), size: size, color: color, fixed: true);
  }
}

List<Widget> _stepButtons(int step, int count, ValueChanged<int> go) => [
  actionButton(tr('Previous'), Icons.chevron_left, () => go((step - 1 + count) % count)),
  actionButton(tr('Next'), Icons.chevron_right, () => go((step + 1) % count)),
];

String _stepOf(int step, int count) => trf('Step {n} of {total}', {'n': step + 1, 'total': count});

// ----------------------------------------------------------------------------- sample drawing

/// One small but complete drawing; each step highlights one thing every drawing has.
class DrawingSampleAnim extends StatefulWidget {
  const DrawingSampleAnim({super.key});
  @override
  State<DrawingSampleAnim> createState() => _DrawingSampleAnimState();
}

class _DrawingSampleAnimState extends State<DrawingSampleAnim> {
  int step = 0;
  static const _say = [
    'A real drawing of a small plate with a hole. Tap Next: each step points to one thing you will find on every drawing.',
    'VIEWS: the same part seen from the front, from above (below it) and from the side. Each view is drawn flat-on.',
    'DIMENSIONS: the sizes, in mm. Arrows touch the extension lines; the number sits on the dimension line.',
    'TOLERANCES: how far a size may vary. 100 ±0.2 may be 99.8 to 100.2. H7 on the hole is a fit class (next chapters).',
    'CENTRE LINES: thin long-dash short-dash lines through the middle of every hole and round feature.',
    'HIDDEN LINES: thin dashed lines show edges you cannot see from that side, here the hole seen from above and from the side.',
    'TITLE BLOCK: part name and number, material, scale, units, general tolerance and who drew and checked it.',
    'PROJECTION SYMBOL: tells you how the views are arranged. This one is first angle (India, Europe).',
  ];

  @override
  Widget build(BuildContext context) => AnimFrame(
    label: 'Sample engineering drawing',
    height: 200,
    painter: _paint,
    caption: '${_stepOf(step, _say.length)}: ${tr(_say[step])}',
    controls: _stepButtons(step, _say.length, (s) => setState(() => step = s)),
  );

  void _paint(Canvas c) {
    // Highlights go under the lines.
    switch (step) {
      case 1:
        _mark(c, const Rect.fromLTRB(24, 36, 136, 104));
        _mark(c, const Rect.fromLTRB(24, 110, 136, 136));
        _mark(c, const Rect.fromLTRB(146, 36, 170, 104));
      case 2:
        _mark(c, const Rect.fromLTRB(26, 14, 134, 30));
        _mark(c, const Rect.fromLTRB(4, 38, 20, 102));
      case 3:
        _mark(c, const Rect.fromLTRB(56, 12, 106, 28));
        _mark(c, const Rect.fromLTRB(168, 28, 206, 44));
      case 4:
        _mark(c, const Rect.fromLTRB(70, 36, 90, 104));
        _mark(c, const Rect.fromLTRB(46, 62, 114, 78));
      case 5:
        _mark(c, const Rect.fromLTRB(62, 112, 98, 134));
        _mark(c, const Rect.fromLTRB(148, 52, 168, 88));
      case 6:
        _mark(c, const Rect.fromLTRB(196, 132, 316, 196));
      case 7:
        _mark(c, const Rect.fromLTRB(276, 106, 316, 128));
    }
    final thick = _stroke(1.6), thin = _stroke(.8);
    // Sheet border.
    c.drawRect(const Rect.fromLTRB(2, 2, 318, 198), _stroke(1.2));
    // Front view: plate 100 × 60 with a Ø24 hole (scale 1 : 1 → 1 mm = 1 px).
    c.drawRect(const Rect.fromLTRB(30, 40, 130, 100), thick);
    c.drawCircle(const Offset(80, 70), 12, thick);
    _chain(c, const Offset(80, 50), const Offset(80, 90));
    _chain(c, const Offset(60, 70), const Offset(100, 70));
    // Top view below (first angle): plate 100 × 15, hole hidden.
    c.drawRect(const Rect.fromLTRB(30, 115, 130, 130), thick);
    _dashed(c, const Offset(68, 115), const Offset(68, 130), thin, dash: 3, gap: 2);
    _dashed(c, const Offset(92, 115), const Offset(92, 130), thin, dash: 3, gap: 2);
    _chain(c, const Offset(80, 111), const Offset(80, 134));
    // Side view on the right (first angle: the left view): 15 × 60, hole hidden.
    c.drawRect(const Rect.fromLTRB(150, 40, 165, 100), thick);
    _dashed(c, const Offset(150, 58), const Offset(165, 58), thin, dash: 3, gap: 2);
    _dashed(c, const Offset(150, 82), const Offset(165, 82), thin, dash: 3, gap: 2);
    _chain(c, const Offset(146, 70), const Offset(169, 70));
    // Dimensions.
    c.drawLine(const Offset(30, 38), const Offset(30, 18), thin);
    c.drawLine(const Offset(130, 38), const Offset(130, 18), thin);
    _dim(c, const Offset(30, 22), const Offset(130, 22), '100 ±0.2');
    c.drawLine(const Offset(28, 40), const Offset(8, 40), thin);
    c.drawLine(const Offset(28, 100), const Offset(8, 100), thin);
    _dim(c, const Offset(12, 40), const Offset(12, 100), '60');
    // Hole callout with a leader.
    // Bent leader: from the hole edge (arrow pointing at the centre) up to a short horizontal landing.
    const hole = Offset(80, 70), knee = Offset(146, 36);
    final u = (knee - hole) / (knee - hole).distance;
    final tip = hole + u * 12;
    c.drawPath(polyPath([tip, knee, const Offset(168, 36)]), thin);
    final n = Offset(-u.dy, u.dx);
    c.drawPath(
      Path()
        ..moveTo(tip.dx, tip.dy)
        ..lineTo((tip + u * 6 + n * 2).dx, (tip + u * 6 + n * 2).dy)
        ..lineTo((tip + u * 6 - n * 2).dx, (tip + u * 6 - n * 2).dy)
        ..close(),
      Paint()..color = AppColors.ink,
    );
    txt(c, 'Ø24 H7', const Offset(186, 36), size: 8, fixed: true);
    // Title block.
    const tb = Rect.fromLTRB(198, 134, 316, 196);
    c.drawRect(tb, _stroke(1.2));
    c.drawLine(const Offset(198, 150), const Offset(316, 150), thin);
    c.drawLine(const Offset(198, 166), const Offset(316, 166), thin);
    c.drawLine(const Offset(198, 181), const Offset(316, 181), thin);
    c.drawLine(const Offset(257, 150), const Offset(257, 196), thin);
    txt(c, 'PLATE  ·  PRT-0042  ·  Rev A', const Offset(257, 142), size: 7, bold: true);
    txt(c, 'MAT: S235 / E250', const Offset(227, 158), size: 6.2);
    txt(c, 'SCALE 1:1', const Offset(286, 158), size: 6.2);
    txt(c, 'ISO 2768-m', const Offset(227, 174), size: 6.2);
    txt(c, 'UNITS: mm', const Offset(286, 174), size: 6.2);
    txt(c, 'DRAWN: AS', const Offset(227, 189), size: 6.2);
    txt(c, 'CHECKED: RK', const Offset(286, 189), size: 6.2);
    // First-angle projection symbol: truncated cone side view + circles on its right.
    final cone = Path()
      ..moveTo(281, 110)
      ..lineTo(297, 113)
      ..lineTo(297, 123)
      ..lineTo(281, 126)
      ..close();
    c.drawPath(cone, thin);
    c.drawCircle(const Offset(306, 118), 7, thin);
    c.drawCircle(const Offset(306, 118), 3.5, thin);
    // Labels of the views (small, grey).
    txt(c, tr('front'), const Offset(80, 106), size: 6.5, color: AppColors.grey);
    txt(c, tr('top'), const Offset(80, 140), size: 6.5, color: AppColors.grey);
    txt(c, tr('side'), const Offset(158, 106), size: 6.5, color: AppColors.grey);
  }
}

// ----------------------------------------------------------------------------- section view

/// A flanged bush: outside view vs section A–A.
class SectionViewAnim extends StatefulWidget {
  const SectionViewAnim({super.key});
  @override
  State<SectionViewAnim> createState() => _SectionViewAnimState();
}

class _SectionViewAnimState extends State<SectionViewAnim> {
  bool cut = true;

  @override
  Widget build(BuildContext context) => AnimFrame(
    label: 'Section view',
    painter: _paint,
    caption: cut
        ? tr(
            'SECTION A–A: imagine the part cut along the line A–A and the near half taken away. '
            'Cut solid metal is hatched; the bore and the two bolt holes now show as clear gaps, with no dashed lines to puzzle over.',
          )
        : tr(
            'OUTSIDE VIEW from the side: the bore and the bolt holes are inside, so they can only be shown as dashed hidden lines. '
            'With many hidden features this gets hard to read; that is why we draw a section.',
          ),
    controls: [choice(tr('Outside view'), !cut, () => setState(() => cut = false)), choice(tr('Section A–A'), cut, () => setState(() => cut = true))],
  );

  void _paint(Canvas c) {
    const o = Offset(70, 90);
    final thick = _stroke(1.6), thin = _stroke(.8);
    // Front view: flange Ø80, hub Ø48, bore Ø32, two bolt holes Ø8 on a Ø60 circle (top and bottom).
    c.drawCircle(o, 40, thick);
    c.drawCircle(o, 24, thin);
    c.drawCircle(o, 16, thick);
    c.drawCircle(o + const Offset(0, -30), 4, thick);
    c.drawCircle(o + const Offset(0, 30), 4, thick);
    _chain(c, o + const Offset(-46, 0), o + const Offset(46, 0));
    // Cutting plane A–A: vertical through the centre, thick at the ends, arrows show the viewing direction.
    _chain(c, o + const Offset(0, -50), o + const Offset(0, 50), color: AppColors.red);
    for (final y in const [-52.0, 52.0]) {
      c.drawLine(o + Offset(0, y - (y < 0 ? 6 : -6)), o + Offset(0, y), _stroke(2.4, AppColors.red));
      arrow(c, o + Offset(0, y), o + Offset(14, y), AppColors.red, width: 1.6);
      txt(c, 'A', o + Offset(22, y), size: 9, bold: true, color: AppColors.red);
    }
    txt(c, tr('front view'), o + const Offset(0, 62), size: 7.5, color: AppColors.grey);

    // Side view / section: flange 16 thick (x 180..196), hub to x 236.
    const x0 = 180.0, x1 = 196.0, x2 = 236.0, cy = 90.0;
    final outline = Path()
      ..moveTo(x0, cy - 40)
      ..lineTo(x1, cy - 40)
      ..lineTo(x1, cy - 24)
      ..lineTo(x2, cy - 24)
      ..lineTo(x2, cy + 24)
      ..lineTo(x1, cy + 24)
      ..lineTo(x1, cy + 40)
      ..lineTo(x0, cy + 40)
      ..close();
    if (cut) {
      // Solid cut regions (bore and bolt holes left open).
      final solid = Path()
        ..fillType = PathFillType.evenOdd
        ..addPath(outline, Offset.zero)
        ..addRect(const Rect.fromLTRB(x0 - 1, cy - 16, x2 + 1, cy + 16))
        ..addRect(const Rect.fromLTRB(x0 - 1, cy - 34, x1 + 1, cy - 26))
        ..addRect(const Rect.fromLTRB(x0 - 1, cy + 26, x1 + 1, cy + 34));
      c.drawPath(solid, Paint()..color = const Color(0xFFEAF0FB));
      _hatch(c, solid);
      c.drawPath(outline, thick);
      for (final y in const [cy - 16, cy + 16]) {
        c.drawLine(Offset(x0, y), Offset(x2, y), thick);
      }
      for (final y in const [cy - 34, cy - 26, cy + 26, cy + 34]) {
        c.drawLine(Offset(x0, y), Offset(x1, y), thick);
      }
      txt(c, tr('SECTION A–A'), const Offset(208, 146), size: 8, bold: true);
    } else {
      c.drawPath(outline, thick);
      final hid = _stroke(.8);
      _dashed(c, const Offset(x0, cy - 16), const Offset(x2, cy - 16), hid, dash: 3, gap: 2);
      _dashed(c, const Offset(x0, cy + 16), const Offset(x2, cy + 16), hid, dash: 3, gap: 2);
      for (final y in const [cy - 34, cy - 26, cy + 26, cy + 34]) {
        _dashed(c, Offset(x0, y), Offset(x1, y), hid, dash: 3, gap: 2);
      }
      txt(c, tr('side view'), const Offset(208, 146), size: 8, bold: true);
    }
    _chain(c, const Offset(172, cy), const Offset(244, cy));
    txt(c, tr('bore'), const Offset(270, cy), size: 7.5, color: AppColors.grey);
    txt(c, tr('bolt hole'), const Offset(272, cy - 30), size: 7.5, color: AppColors.grey);
    c.drawLine(const Offset(252, cy - 30), const Offset(198, cy - 30), _stroke(.5, AppColors.grey));
    c.drawLine(const Offset(256, cy), const Offset(238, cy - 6), _stroke(.5, AppColors.grey));
    if (cut) txt(c, tr('hatched = cut metal'), const Offset(276, cy + 44), size: 7, color: AppColors.grey);
  }
}

// ----------------------------------------------------------------------------- flat pattern

/// A U-channel folding from its flat pattern and back.
class FlatPatternAnim extends StatefulWidget {
  const FlatPatternAnim({super.key});
  @override
  State<FlatPatternAnim> createState() => _FlatPatternAnimState();
}

class _FlatPatternAnimState extends AnimState<FlatPatternAnim> {
  double angle = 0; // 0 = flat, 90 = bent

  @override
  void tick(double dt) {
    // Fold, hold, unfold, hold: one cycle in 8 s.
    final ph = (time % 8) / 8;
    final f = ph < .35
        ? ph / .35
        : ph < .5
        ? 1.0
        : ph < .85
        ? 1 - (ph - .5) / .35
        : 0.0;
    angle = 90 * (0.5 - 0.5 * math.cos(math.pi * f));
  }

  @override
  Widget build(BuildContext context) => AnimFrame(
    label: 'Flat pattern animation',
    painter: _paint,
    caption: tr(
      'A sheet-metal part starts as a FLAT PATTERN: the shape cut from flat sheet before it is bent. '
      'Watch the U-channel unfold. The flat length (102.8 mm) is shorter than 30 + 50 + 30 = 110 mm, because the metal stretches '
      'around each bend. The dashed lines on the flat pattern are the BEND LINES.',
    ),
    controls: [
      actionButton(paused ? tr('Play') : tr('Pause'), paused ? Icons.play_arrow : Icons.pause, () => setState(() => paused = !paused)),
      SizedBox(
        width: 190,
        child: Slider(
          value: angle,
          max: 90,
          divisions: 18,
          label: '${angle.round()}°',
          onChanged: (v) => setState(() {
            paused = true;
            angle = v;
          }),
        ),
      ),
    ],
  );

  void _paint(Canvas c) {
    const s = 1.7, t = 4.0; // px per mm, drawn thickness
    const web = 50 * s, fl = 30 * s;
    const a = Offset(160 - web / 2, 126), b = Offset(160 + web / 2, 126);
    final th = angle * math.pi / 180;
    final l = a + Offset(-math.cos(th), -math.sin(th)) * fl;
    final r = b + Offset(math.cos(th), -math.sin(th)) * fl;
    final metal = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = t
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.butt
      ..color = cSteelDark;
    c.drawPath(polyPath([l, a, b, r]), metal);
    final flat = angle < 3, bent = angle > 87;
    if (flat) {
      // Bend lines and the flat length.
      for (final p in [a, b]) {
        _dashed(c, p + const Offset(0, -16), p + const Offset(0, 16), _stroke(1, AppColors.primary), dash: 3, gap: 2);
      }
      txt(c, tr('bend line'), a + const Offset(0, -24), size: 7.5, color: AppColors.primary);
      txt(c, tr('bend line'), b + const Offset(0, -24), size: 7.5, color: AppColors.primary);
      _dim(c, Offset(l.dx, 152), Offset(r.dx, 152), '${tr('flat length')} 102.8');
    } else if (bent) {
      _dim(c, Offset(a.dx, 146), Offset(b.dx, 146), '50');
      _dim(c, Offset(l.dx - 14, l.dy), Offset(a.dx - 14, a.dy), '30');
      _dim(c, Offset(r.dx + 14, r.dy), Offset(b.dx + 14, b.dy), '30');
    }
    txt(
      c,
      flat ? tr('FLAT PATTERN') : (bent ? tr('BENT PART') : '${angle.round()}°'),
      const Offset(160, 18),
      size: 10,
      bold: true,
      color: flat ? AppColors.primary : AppColors.ink,
    );
    txt(c, tr('2 mm sheet · inside radius 2 mm · K = 0.4'), const Offset(160, 34), size: 7.5, color: AppColors.grey);
  }
}

// ----------------------------------------------------------------------------- weld symbol

class WeldSymbolAnim extends StatefulWidget {
  const WeldSymbolAnim({super.key});
  @override
  State<WeldSymbolAnim> createState() => _WeldSymbolAnimState();
}

class _WeldSymbolAnimState extends State<WeldSymbolAnim> {
  int step = 0;
  static const _say = [
    'A weld symbol is a short sentence that tells the welder WHERE to weld, WHICH weld, HOW BIG and HOW LONG. Tap Next to read it part by part.',
    'ARROW LINE: points to the joint to be welded. The side it touches is the "arrow side".',
    'REFERENCE LINE: the horizontal line. Everything else is written on it.',
    'WELD TYPE: the triangle means a fillet weld. Here it sits under the solid reference line: weld on the arrow side. AWS: above the line = the other side. ISO adds a dashed line: a symbol on the dashed line = the other side.',
    'SIZE: written before the symbol. a5 = throat 5 mm (ISO). z7 would mean leg 7 mm. Here the weld is about 7 mm along each leg.',
    'LENGTH: written after the symbol: 100 mm of weld. 3 × 50 (100) would mean three 50 mm welds at 100 mm pitch.',
    'Optional: a CIRCLE at the bend = weld all round. A FLAG = weld on site, not in the workshop.',
    'TAIL: notes such as the process number, 135 = MAG welding (ISO 4063).',
  ];

  @override
  Widget build(BuildContext context) => AnimFrame(
    label: 'Weld symbol',
    height: 170,
    painter: _paint,
    caption: '${_stepOf(step, _say.length)}: ${tr(_say[step])}',
    controls: _stepButtons(step, _say.length, (s) => setState(() => step = s)),
  );

  void _paint(Canvas c) {
    const j = Offset(164, 70); // arrow-line / reference-line junction
    switch (step) {
      case 1:
        _mark(c, const Rect.fromLTRB(96, 64, 170, 120));
      case 2:
        _mark(c, const Rect.fromLTRB(160, 62, 286, 78));
      case 3:
        _mark(c, const Rect.fromLTRB(194, 68, 216, 88));
      case 4:
        _mark(c, const Rect.fromLTRB(172, 70, 196, 88));
      case 5:
        _mark(c, const Rect.fromLTRB(216, 70, 244, 88));
      case 6:
        _mark(c, const Rect.fromLTRB(152, 38, 182, 80));
      case 7:
        _mark(c, const Rect.fromLTRB(276, 56, 316, 84));
    }
    // The joint: a T-joint in cross-section with a fillet weld on the right corner.
    box(c, const Rect.fromLTRB(30, 122, 150, 134), fill: cSteel, radius: 0);
    box(c, const Rect.fromLTRB(82, 58, 94, 122), fill: cSteel, radius: 0);
    final weld = Path()
      ..moveTo(94, 122)
      ..lineTo(105, 122)
      ..lineTo(94, 111)
      ..close();
    c.drawPath(weld, Paint()..color = AppColors.amber);
    txt(c, tr('weld'), const Offset(130, 118), size: 7.5, color: AppColors.amberText, bold: true);
    // Arrow line from the junction to the weld.
    arrow(c, j, const Offset(101, 117), AppColors.ink, width: 1.4);
    // Reference line and tail.
    final p = _stroke(1.4);
    c.drawLine(j, const Offset(280, 70), p);
    c.drawLine(const Offset(280, 70), const Offset(290, 61), p);
    c.drawLine(const Offset(280, 70), const Offset(290, 79), p);
    txt(c, '135', const Offset(302, 70), size: 8, fixed: true);
    // Fillet symbol below the line (arrow side): vertical side on the left.
    final tri = Path()
      ..moveTo(199, 71)
      ..lineTo(199, 84)
      ..lineTo(212, 71)
      ..close();
    c.drawPath(tri, p);
    txt(c, 'a5', const Offset(186, 78), size: 8.5, fixed: true, bold: true);
    txt(c, '100', const Offset(230, 78), size: 8.5, fixed: true, bold: true);
    if (step == 6) {
      c.drawCircle(j, 4.5, p);
      c.drawLine(j, j + const Offset(0, -26), p);
      final flag = Path()
        ..moveTo(j.dx, j.dy - 26)
        ..lineTo(j.dx + 14, j.dy - 21)
        ..lineTo(j.dx, j.dy - 16)
        ..close();
      c.drawPath(flag, Paint()..color = AppColors.ink);
    }
    txt(c, tr('arrow side'), const Offset(124, 146), size: 7, color: AppColors.grey);
  }
}

// ----------------------------------------------------------------------------- weld joints

class WeldJointsAnim extends StatefulWidget {
  const WeldJointsAnim({super.key});
  @override
  State<WeldJointsAnim> createState() => _WeldJointsAnimState();
}

class _WeldJointsAnimState extends AnimState<WeldJointsAnim> {
  int kind = 0;
  static const _names = ['Butt', 'T (fillet)', 'Lap', 'Corner'];
  static const _say = [
    'BUTT JOINT: two plates edge to edge in one plane. Thick plates get a V-groove so the weld goes all the way through. Used for joining plates and pipes end to end.',
    'T-JOINT: one plate stands on another. Welded with fillet welds in the corners. The most common joint in machine frames, brackets and stiffeners.',
    'LAP JOINT: the plates overlap and fillet welds run along the edges. Easy to fit up; used for sheet metal and patch plates.',
    'CORNER JOINT: two plates meet at their edges, at 90°. Used for boxes, covers and tank corners.',
  ];

  @override
  Widget build(BuildContext context) => AnimFrame(
    label: 'Weld joint types',
    painter: _paint,
    caption: tr(_say[kind]),
    controls: [for (final (i, n) in _names.indexed) choice(tr(n), kind == i, () => setState(() => kind = i))],
  );

  void _paint(Canvas c) {
    // The weld bead fills in, as the welder lays it, then stays for a moment.
    final grow = ((time % 4) / 2.5).clamp(0.0, 1.0);
    final bead = Paint()..color = Color.lerp(AppColors.red, AppColors.amber, grow)!;
    void plate(Rect r) => box(c, r, fill: cSteel, stroke: cSteelDark, radius: 0, width: 1);
    void weldPath(Path p) {
      c.save();
      final b = p.getBounds();
      c.clipRect(Rect.fromLTRB(b.left - 1, b.top - 1, b.left + b.width * grow + 1, b.bottom + 1));
      c.drawPath(p, bead);
      c.restore();
    }

    switch (kind) {
      case 0:
        plate(const Rect.fromLTRB(40, 90, 156, 112));
        plate(const Rect.fromLTRB(164, 90, 280, 112));
        weldPath(
          Path()
            ..moveTo(150, 88)
            ..quadraticBezierTo(160, 82, 170, 88)
            ..lineTo(164, 112)
            ..lineTo(156, 112)
            ..close(),
        );
      case 1:
        plate(const Rect.fromLTRB(60, 120, 260, 136));
        plate(const Rect.fromLTRB(152, 40, 168, 120));
        weldPath(
          Path()
            ..moveTo(140, 120)
            ..lineTo(152, 120)
            ..lineTo(152, 108)
            ..close(),
        );
        weldPath(
          Path()
            ..moveTo(168, 108)
            ..lineTo(168, 120)
            ..lineTo(180, 120)
            ..close(),
        );
      case 2:
        plate(const Rect.fromLTRB(40, 104, 200, 120));
        plate(const Rect.fromLTRB(120, 88, 280, 104));
        weldPath(
          Path()
            ..moveTo(108, 104)
            ..lineTo(120, 104)
            ..lineTo(120, 92)
            ..close(),
        );
        weldPath(
          Path()
            ..moveTo(200, 104)
            ..lineTo(200, 116)
            ..lineTo(212, 104)
            ..close(),
        );
      default:
        plate(const Rect.fromLTRB(100, 120, 240, 136));
        plate(const Rect.fromLTRB(100, 40, 116, 120));
        weldPath(
          Path()
            ..moveTo(100, 136)
            ..lineTo(88, 136)
            ..lineTo(100, 124)
            ..close(),
        );
        weldPath(
          Path()
            ..moveTo(116, 108)
            ..lineTo(116, 120)
            ..lineTo(128, 120)
            ..close(),
        );
    }
    txt(c, '${tr(_names[kind])} ${tr('joint')}', const Offset(160, 20), size: 11, bold: true);
    txt(c, tr('grey = plates (cut through) · yellow = weld metal'), const Offset(160, 166), size: 7.5, color: AppColors.grey);
  }
}

// ----------------------------------------------------------------------------- feature control frame

class FcfAnim extends StatefulWidget {
  const FcfAnim({super.key});
  @override
  State<FcfAnim> createState() => _FcfAnimState();
}

class _FcfAnimState extends State<FcfAnim> {
  int step = 0;
  static const _say = [
    'A feature control frame is one rule written as a row of boxes, read from left to right. The arrow shows which feature it controls: here, the hole.',
    'Box 1, WHAT is controlled: the symbol. ⌖ = position, where the hole must be.',
    'Box 2, HOW MUCH: the tolerance. Ø0.1 = the hole centre must stay inside a circle 0.1 mm across. No Ø = a band between two lines.',
    'MODIFIER: (M) = maximum material condition. A bigger hole gets extra (bonus) tolerance. Covered in GD&T part 2.',
    'Box 3, PRIMARY DATUM A: the face the part sits on first. Measure from it.',
    'Boxes 4 and 5, DATUMS B and C: the edges the part is pushed against next. A, B and C together fix the part like a fixture.',
    'Read it as one sentence: "The position of this hole may be off by Ø0.1 at MMC, measured from A, then B, then C."',
  ];

  @override
  Widget build(BuildContext context) => AnimFrame(
    label: 'Feature control frame',
    height: 170,
    painter: _paint,
    caption: '${_stepOf(step, _say.length)}: ${tr(_say[step])}',
    controls: _stepButtons(step, _say.length, (s) => setState(() => step = s)),
  );

  void _paint(Canvas c) {
    const y0 = 22.0, h = 26.0;
    const xs = [70.0, 102.0, 172.0, 200.0, 228.0, 256.0];
    switch (step) {
      case 1:
        _mark(c, Rect.fromLTRB(xs[0] - 3, y0 - 3, xs[1] + 3, y0 + h + 3));
      case 2:
        _mark(c, Rect.fromLTRB(xs[1] - 3, y0 - 3, xs[2] - 20, y0 + h + 3));
      case 3:
        _mark(c, Rect.fromLTRB(xs[2] - 22, y0 - 3, xs[2] + 3, y0 + h + 3));
      case 4:
        _mark(c, Rect.fromLTRB(xs[2] - 3, y0 - 3, xs[3] + 3, y0 + h + 3));
        _mark(c, const Rect.fromLTRB(150, 146, 176, 170));
      case 5:
        _mark(c, Rect.fromLTRB(xs[3] - 3, y0 - 3, xs[5] + 3, y0 + h + 3));
        _mark(c, const Rect.fromLTRB(40, 100, 64, 126));
      case 6:
        _mark(c, Rect.fromLTRB(xs[0] - 3, y0 - 3, xs[5] + 3, y0 + h + 3));
    }
    final p = _stroke(1.3);
    c.drawRect(Rect.fromLTRB(xs.first, y0, xs.last, y0 + h), p);
    for (final x in xs.sublist(1, 5)) {
      c.drawLine(Offset(x, y0), Offset(x, y0 + h), p);
    }
    gdtSymbol(c, Offset((xs[0] + xs[1]) / 2, y0 + h / 2), 'position');
    txt(c, 'Ø0.1', Offset(xs[1] + 24, y0 + h / 2), size: 10, fixed: true, bold: true);
    c.drawCircle(Offset(xs[2] - 11, y0 + h / 2), 6.5, _stroke(1));
    txt(c, 'M', Offset(xs[2] - 11, y0 + h / 2), size: 7.5, bold: true);
    for (final (i, d) in ['A', 'B', 'C'].indexed) {
      txt(c, d, Offset((xs[i + 2] + xs[i + 3]) / 2, y0 + h / 2), size: 11, bold: true);
    }
    // Labels above the boxes, always shown, so the frame can be read at a glance.
    final lab = _stroke(.7, AppColors.blueText);
    for (final (x, name) in [
      ((xs[0] + xs[1]) / 2, tr('symbol')),
      ((xs[1] + xs[2] - 22) / 2, tr('tolerance')),
      (xs[2] - 11, tr('modifier')),
      ((xs[3] + xs[4]) / 2, tr('datums A · B · C')),
    ]) {
      txt(c, name, Offset(x, 9), size: 7, color: AppColors.blueText);
      c.drawLine(Offset(x, 14), Offset(x, y0 - 1), lab);
    }
    // The part: a plate with one hole; datum A = bottom face, B = left face.
    const plate = Rect.fromLTRB(66, 84, 272, 140);
    box(c, plate, fill: const Color(0xFFEFF3F8), stroke: AppColors.ink, radius: 0, width: 1.3);
    const hole = Offset(190, 112);
    c.drawCircle(hole, 11, _stroke(1.3));
    // Leader from the frame to the hole.
    arrow(c, Offset(xs[1], y0 + h), hole + const Offset(-8, -8), AppColors.ink, width: 1.2);
    // Datum features.
    void datum(Offset foot, Offset box0, String letter) {
      final t = Path()
        ..moveTo(foot.dx - 5, foot.dy)
        ..lineTo(foot.dx + 5, foot.dy)
        ..lineTo(foot.dx, foot.dy + (box0.dy > foot.dy ? 7 : -7))
        ..close();
      if (box0.dx < foot.dx) {
        t.reset();
        t
          ..moveTo(foot.dx, foot.dy - 5)
          ..lineTo(foot.dx, foot.dy + 5)
          ..lineTo(foot.dx - 7, foot.dy)
          ..close();
      }
      c.drawPath(t, Paint()..color = AppColors.ink);
      c.drawLine(foot, box0, _stroke(1));
      box(
        c,
        Rect.fromCenter(center: box0, width: 18, height: 16),
        fill: Colors.white,
        stroke: AppColors.ink,
        radius: 0,
        width: 1.2,
      );
      txt(c, letter, box0, size: 9, bold: true);
    }

    datum(const Offset(163, 140), const Offset(163, 160), 'A');
    datum(const Offset(66, 112), const Offset(48, 112), 'B');
    txt(c, tr('C = the back edge (not visible here)'), const Offset(250, 156), size: 6.8, color: AppColors.grey);
  }
}

// ----------------------------------------------------------------------------- DXF layers

class DxfAnim extends StatefulWidget {
  const DxfAnim({super.key});
  @override
  State<DxfAnim> createState() => _DxfAnimState();
}

class _DxfAnimState extends State<DxfAnim> {
  int step = 0;
  static const _say = [
    'A DXF file is a plain 2D drawing exchange file. It holds only lines, arcs and circles at their true size, sorted into LAYERS, '
        'and almost every CAD program and every cutting machine can read it. The laser follows the lines.',
    'CUT layer: the closed outline and the holes. Every line here will be cut, so draw it 1 : 1 in mm, with no gaps and no double lines.',
    'BEND layer: the bend lines, for the press-brake operator. On their own layer, so the laser does not cut them.',
    'NOTES layer: part number, material, thickness and quantity. Never on the cut layer, or the text gets cut into the part.',
  ];

  @override
  Widget build(BuildContext context) => AnimFrame(
    label: 'DXF layers',
    height: 170,
    painter: _paint,
    caption: '${_stepOf(step, _say.length)}: ${tr(_say[step])}',
    controls: _stepButtons(step, _say.length, (s) => setState(() => step = s)),
  );

  void _paint(Canvas c) {
    final cutOn = step == 0 || step == 1, bendOn = step == 0 || step == 2, noteOn = step == 0 || step == 3;
    // Layer legend.
    final layers = [('CUT', AppColors.red, cutOn), ('BEND', AppColors.primary, bendOn), ('NOTES', AppColors.green, noteOn)];
    for (final (i, (name, col, on)) in layers.indexed) {
      final x = 30.0 + i * 70;
      box(c, Rect.fromLTWH(x, 10, 12, 12), fill: on ? col : Colors.white, stroke: col, radius: 2, width: 1.2);
      txt(c, name, Offset(x + 34, 16), size: 8.5, bold: true, color: on ? col : AppColors.muted);
    }
    final cut = _stroke(1.6, cutOn ? AppColors.red : AppColors.muted);
    final outline = RRect.fromLTRBR(40, 40, 280, 140, const Radius.circular(8));
    c.drawRRect(outline, cut);
    c.drawCircle(const Offset(70, 70), 7, cut);
    c.drawCircle(const Offset(70, 110), 7, cut);
    c.drawRRect(RRect.fromLTRBR(232, 82, 262, 96, const Radius.circular(7)), cut);
    final bend = _stroke(1.4, bendOn ? AppColors.primary : AppColors.muted);
    _dashed(c, const Offset(200, 34), const Offset(200, 146), bend, dash: 6, gap: 3);
    if (bendOn) txt(c, 'UP 90°', const Offset(200, 154), size: 7.5, color: AppColors.primary, bold: true);
    final noteColor = noteOn ? AppColors.green : AppColors.muted;
    txt(c, 'BRK-012  ·  3 mm  ·  MS  ·  ×20', const Offset(120, 162), size: 8, color: noteColor, bold: true);
  }
}

// ----------------------------------------------------------------------------- structural sections

class SectionsAnim extends StatefulWidget {
  const SectionsAnim({super.key});
  @override
  State<SectionsAnim> createState() => _SectionsAnimState();
}

class _SectionsAnimState extends State<SectionsAnim> {
  int kind = 0;
  static const _names = ['SHS', 'RHS', 'Angle', 'Channel', 'I-beam', 'Al profile'];
  static const _title = ['SHS 40 × 40 × 3', 'RHS 60 × 40 × 3', 'ISA 50 × 50 × 6', 'ISMC 75', 'ISMB 100', 'Al profile 40 × 40 (HFS8-4040)'];
  static const _say = [
    'Square hollow section (box tube). IS 4923, steel YSt 310 / E250. Stiff in both directions and against twisting; the first choice for machine frames.',
    'Rectangular hollow section. IS 4923. Put the tall side upright: it is much stiffer that way, for beams and long spans.',
    'Equal angle (ISA). IS 808, IS 2062 E250. Cheap; used for brackets, small frames and stiffeners. Weak in twist.',
    'Channel (ISMC). IS 808. Flat back to bolt onto; used for base frames, skids and machine bases.',
    'I-beam (ISMB). IS 808. Most stiffness per kg for bending in one direction; used for heavy bases and gantries.',
    'Aluminium extrusion (6063-T5, MISUMI A6N01SS-T5). T-slots on every side take T-nuts, so parts bolt on anywhere without drilling or welding. 8 series: slot 10 mm, M8 screws.',
  ];

  @override
  Widget build(BuildContext context) => AnimFrame(
    label: 'Structural sections',
    painter: _paint,
    caption: tr(_say[kind]),
    controls: [for (final (i, n) in _names.indexed) choice(tr(n), kind == i, () => setState(() => kind = i))],
  );

  void _paint(Canvas c) {
    const o = Offset(110, 96);
    final fill = Paint()..color = const Color(0xFFC9D3DF);
    final edge = _stroke(1.4);
    void shape(Path p) {
      p.fillType = PathFillType.evenOdd;
      c.drawPath(p, fill);
      c.drawPath(p, edge);
    }

    switch (kind) {
      case 0:
        shape(
          Path()
            ..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: 100, height: 100), const Radius.circular(8)))
            ..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: 85, height: 85), const Radius.circular(4))),
        );
      case 1:
        shape(
          Path()
            ..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: 80, height: 120), const Radius.circular(8)))
            ..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: 65, height: 105), const Radius.circular(4))),
        );
      case 2:
        shape(
          Path()
            ..moveTo(o.dx - 50, o.dy - 50)
            ..lineTo(o.dx - 38, o.dy - 50)
            ..lineTo(o.dx - 38, o.dy + 38)
            ..lineTo(o.dx + 50, o.dy + 38)
            ..lineTo(o.dx + 50, o.dy + 50)
            ..lineTo(o.dx - 50, o.dy + 50)
            ..close(),
        );
      case 3:
        shape(
          Path()
            ..moveTo(o.dx + 36, o.dy - 56)
            ..lineTo(o.dx - 30, o.dy - 56)
            ..lineTo(o.dx - 30, o.dy + 56)
            ..lineTo(o.dx + 36, o.dy + 56)
            ..lineTo(o.dx + 36, o.dy + 46)
            ..lineTo(o.dx - 20, o.dy + 44)
            ..lineTo(o.dx - 20, o.dy - 44)
            ..lineTo(o.dx + 36, o.dy - 46)
            ..close(),
        );
      case 4:
        shape(
          Path()
            ..moveTo(o.dx - 36, o.dy - 60)
            ..lineTo(o.dx + 36, o.dy - 60)
            ..lineTo(o.dx + 36, o.dy - 50)
            ..lineTo(o.dx + 4, o.dy - 48)
            ..lineTo(o.dx + 4, o.dy + 48)
            ..lineTo(o.dx + 36, o.dy + 50)
            ..lineTo(o.dx + 36, o.dy + 60)
            ..lineTo(o.dx - 36, o.dy + 60)
            ..lineTo(o.dx - 36, o.dy + 50)
            ..lineTo(o.dx - 4, o.dy + 48)
            ..lineTo(o.dx - 4, o.dy - 48)
            ..lineTo(o.dx - 36, o.dy - 50)
            ..close(),
        );
      default:
        // 40 × 40 profile drawn at 2.5 px/mm: an outer square with a T-slot in the middle of each side and a centre bore.
        const hw = 50.0, slot = 20.0, neck = 11.0, under = 34.0;
        final outer = Path();
        final pts = <Offset>[];
        for (var side = 0; side < 4; side++) {
          final rot = side * math.pi / 2;
          Offset rp(double x, double y) => o + Offset(x * math.cos(rot) - y * math.sin(rot), x * math.sin(rot) + y * math.cos(rot));
          pts.addAll([
            rp(-hw, -hw),
            rp(-slot / 2, -hw),
            rp(-slot / 2, -hw + 5),
            rp(-under / 2, -hw + neck),
            rp(-under / 2, -hw + 20),
            rp(under / 2, -hw + 20),
            rp(under / 2, -hw + neck),
            rp(slot / 2, -hw + 5),
            rp(slot / 2, -hw),
          ]);
        }
        outer.addPolygon(pts, true);
        outer.addOval(Rect.fromCircle(center: o, radius: 9));
        shape(outer);
    }
    txt(c, _title[kind], const Offset(240, 60), size: 10, bold: true, maxWidth: 150);
    txt(
      c,
      kind == 5 ? tr('Ordered cut to length,\ne.g. HFS8-4040-800.') : tr('Stock length 6 m\n(some sizes 5.5–12 m).'),
      const Offset(240, 104),
      size: 8.5,
      color: AppColors.grey,
      maxWidth: 150,
    );
    txt(c, tr('cross-section'), Offset(o.dx, 172), size: 7.5, color: AppColors.grey);
  }
}

// ----------------------------------------------------------------------------- end mill types

/// The common milling cutters: the tool on the left, the shape it cuts on the right.
class EndMillTypesAnim extends StatefulWidget {
  const EndMillTypesAnim({super.key});
  @override
  State<EndMillTypesAnim> createState() => _EndMillTypesAnimState();
}

class _EndMillTypesAnimState extends State<EndMillTypesAnim> {
  int step = 0;
  static const _names = [
    'Flat (square) end mill',
    'Ball nose end mill',
    'Bull nose (corner radius) end mill',
    'Roughing end mill',
    'Chamfer mill',
    'T-slot cutter',
    'Face mill',
  ];
  static const _say = [
    'Square corners and a flat end. Cuts slots, pockets and shoulders with a flat floor and sharp inside corners. The most used cutter.',
    'A round (half-ball) tip. Cuts 3D curved surfaces in moulds and dies, and grooves with a round bottom. Leaves small ridges (scallops) between passes.',
    'A flat end with rounded corners. The corner is stronger than a sharp one, so it lasts longer; leaves a small radius between the wall and the floor.',
    'Wavy (serrated) cutting edges break the chip into small pieces. Removes a lot of metal fast with less vibration, but leaves a rough surface: finish with a normal end mill.',
    'A V-shaped tip (usually 90°). Cuts chamfers on edges, removes burrs and makes spot holes before drilling.',
    'A wide cutting head on a thin neck. First cut a slot with an end mill, then this cutter makes the wide undercut at the bottom: a T-slot like on a machine table.',
    'A large body with replaceable inserts around it. Machines big flat faces quickly in one pass (facing).',
  ];

  @override
  Widget build(BuildContext context) => AnimFrame(
    label: tr('Types of end mill'),
    height: 175,
    painter: _paint,
    caption: '${_stepOf(step, _say.length)}: ${tr(_names[step])}. ${tr(_say[step])}',
    controls: _stepButtons(step, _say.length, (s) => setState(() => step = s)),
  );

  void _paint(Canvas c) {
    const cx = 80.0, r = 16.0, top = 54.0, end = 132.0;
    // Shank (held in the tool holder).
    if (step == 6) {
      box(c, const Rect.fromLTRB(66, 14, 94, 96), fill: cSteelDark, radius: 2);
    } else {
      box(c, const Rect.fromLTRB(cx - r, 14, cx + r, top), fill: cSteelDark, radius: 2);
    }
    final body = Path();
    switch (step) {
      case 0 || 3:
        body.addRect(const Rect.fromLTRB(cx - r, top, cx + r, end));
      case 1:
        body
          ..moveTo(cx - r, top)
          ..lineTo(cx + r, top)
          ..lineTo(cx + r, end - r)
          ..arcToPoint(Offset(cx - r, end - r), radius: const Radius.circular(r))
          ..close();
      case 2:
        body.addRRect(RRect.fromRectAndCorners(const Rect.fromLTRB(cx - r, top, cx + r, end),
            bottomLeft: const Radius.circular(6), bottomRight: const Radius.circular(6)));
      case 4:
        body
          ..moveTo(cx - r, top)
          ..lineTo(cx + r, top)
          ..lineTo(cx + r, end - r)
          ..lineTo(cx, end)
          ..lineTo(cx - r, end - r)
          ..close();
      case 5:
        body
          ..addRect(const Rect.fromLTRB(cx - 6, top, cx + 6, end - 16))
          ..addRect(const Rect.fromLTRB(cx - 24, end - 16, cx + 24, end));
      default:
        body.addRect(const Rect.fromLTRB(40, 96, 120, end));
    }
    c.drawPath(body, Paint()..color = cSteel);
    c.drawPath(body, _stroke(1.2));
    // Flutes: slanted lines (helix), or wavy edges on the roughing cutter.
    c.save();
    c.clipPath(body);
    final fl = _stroke(1, cSteelDark);
    if (step != 6) {
      for (var y = top - 20; y < end; y += 14) {
        c.drawLine(Offset(cx - r, y + 16), Offset(cx + r, y), fl);
      }
    }
    c.restore();
    if (step == 3) {
      final w = _stroke(1.4);
      for (final s in [-1.0, 1.0]) {
        final p = Path()..moveTo(cx + s * r, top);
        for (var y = top; y < end; y += 6) {
          p.lineTo(cx + s * (r + 3), y + 3);
          p.lineTo(cx + s * r, y + 6);
        }
        c.drawPath(p, w);
      }
    }
    if (step == 6) {
      for (final x in [42.0, 70.0, 98.0]) {
        box(c, Rect.fromLTWH(x, end - 10, 16, 10), fill: AppColors.amber, radius: 1, width: 1);
      }
      txt(c, tr('inserts'), const Offset(80, 146), size: 7.5, color: AppColors.amberText, bold: true);
    }
    // The workpiece in section, with the shape this cutter leaves.
    const block = Rect.fromLTRB(176, 66, 306, 150);
    final cut = Path();
    const m = 241.0, t = 66.0;
    switch (step) {
      case 0:
        cut.addRect(const Rect.fromLTRB(m - 16, t - 2, m + 16, t + 34));
      case 1:
        cut
          ..moveTo(m - 16, t - 2)
          ..lineTo(m + 16, t - 2)
          ..lineTo(m + 16, t + 18)
          ..arcToPoint(const Offset(m - 16, t + 18), radius: const Radius.circular(16))
          ..close();
      case 2:
        cut.addRRect(RRect.fromRectAndCorners(const Rect.fromLTRB(m - 16, t - 2, m + 16, t + 34),
            bottomLeft: const Radius.circular(6), bottomRight: const Radius.circular(6)));
      case 3:
        cut.moveTo(m - 16, t - 2);
        for (var y = t; y < t + 34; y += 5) {
          cut.lineTo(m - 16 + ((y ~/ 5).isEven ? 2.0 : 0.0), y);
        }
        cut
          ..lineTo(m + 16, t + 34)
          ..lineTo(m + 16, t - 2)
          ..close();
      case 4:
        cut
          ..moveTo(block.left - 2, t - 2)
          ..lineTo(block.left + 18, t - 2)
          ..lineTo(block.left - 2, t + 18)
          ..close()
          ..moveTo(block.right + 2, t - 2)
          ..lineTo(block.right - 18, t - 2)
          ..lineTo(block.right + 2, t + 18)
          ..close();
      case 5:
        cut
          ..addRect(const Rect.fromLTRB(m - 7, t - 2, m + 7, t + 46))
          ..addRect(const Rect.fromLTRB(m - 25, t + 46, m + 25, t + 64));
      default:
        cut.addRect(Rect.fromLTRB(block.left - 2, t - 2, block.right + 2, t + 10));
    }
    final part = Path.combine(PathOperation.difference, Path()..addRect(block), cut);
    c.drawPath(part, Paint()..color = const Color(0xFFDCE3EA));
    _hatch(c, part, gap: 7, color: AppColors.grey);
    c.drawPath(part, _stroke(1.2));
    if (step == 6) {
      _dashed(c, Offset(block.left, t), Offset(block.right, t), _stroke(1, AppColors.amberDark));
      txt(c, tr('layer removed'), Offset(m, t - 8), size: 7.5, color: AppColors.amberText, bold: true);
    }
    txt(c, tr('cutter'), const Offset(80, 162), size: 8, color: AppColors.grey);
    txt(c, tr('shape it cuts (section)'), const Offset(241, 162), size: 8, color: AppColors.grey);
  }
}

// ----------------------------------------------------------------------------- end mill gallery

/// All seven common milling cutters side by side, each with its name and main use.
class EndMillGallery extends StatelessWidget {
  const EndMillGallery({super.key});

  static const _names = ['Flat', 'Ball nose', 'Bull nose', 'Roughing', 'Chamfer', 'T-slot', 'Face mill'];
  static const _use = ['slots, pockets', '3D curves', 'strong corners', 'fast removal', 'edges, deburr', 'T-slot undercut', 'big flat faces'];

  @override
  Widget build(BuildContext context) => AnimFrame(
    label: tr('All end mill types'),
    height: 232,
    painter: _paint,
    caption: tr('The seven common milling cutters. Grey is the shank held in the tool holder; the lighter part with slanted lines (flutes) does the cutting.'),
  );

  static void _cutter(Canvas c, int i, double cx, double top) {
    const r = 11.0, sh = 20.0, len = 46.0;
    final y0 = top + sh, y1 = top + sh + len;
    final body = Path();
    switch (i) {
      case 0 || 3:
        body.addRect(Rect.fromLTRB(cx - r, y0, cx + r, y1));
      case 1:
        body
          ..moveTo(cx - r, y0)
          ..lineTo(cx + r, y0)
          ..lineTo(cx + r, y1 - r)
          ..arcToPoint(Offset(cx - r, y1 - r), radius: const Radius.circular(r))
          ..close();
      case 2:
        body.addRRect(RRect.fromRectAndCorners(Rect.fromLTRB(cx - r, y0, cx + r, y1),
            bottomLeft: const Radius.circular(4.5), bottomRight: const Radius.circular(4.5)));
      case 4:
        body
          ..moveTo(cx - r, y0)
          ..lineTo(cx + r, y0)
          ..lineTo(cx + r, y1 - r)
          ..lineTo(cx, y1)
          ..lineTo(cx - r, y1 - r)
          ..close();
      case 5:
        body
          ..addRect(Rect.fromLTRB(cx - 4, y0, cx + 4, y1 - 11))
          ..addRect(Rect.fromLTRB(cx - 17, y1 - 11, cx + 17, y1));
      default:
        body.addRect(Rect.fromLTRB(cx - 26, y1 - 22, cx + 26, y1));
    }
    // Shank.
    if (i == 6) {
      box(c, Rect.fromLTRB(cx - 9, top + 4, cx + 9, y1 - 22), fill: cSteelDark, radius: 2);
    } else {
      box(c, Rect.fromLTRB(cx - r, top, cx + r, y0), fill: cSteelDark, radius: 2);
    }
    c.drawPath(body, Paint()..color = cSteel);
    c.save();
    c.clipPath(body);
    final fl = _stroke(0.9, cSteelDark);
    if (i != 6) {
      for (var y = y0 - 14; y < y1; y += 10) {
        c.drawLine(Offset(cx - 18, y + 12), Offset(cx + 18, y), fl);
      }
    }
    c.restore();
    c.drawPath(body, _stroke(1.1));
    if (i == 3) {
      final w = _stroke(1.1);
      for (final s in [-1.0, 1.0]) {
        final p = Path()..moveTo(cx + s * r, y0);
        for (var y = y0; y < y1; y += 5) {
          p.lineTo(cx + s * (r + 2.5), y + 2.5);
          p.lineTo(cx + s * r, y + 5);
        }
        c.drawPath(p, w);
      }
    }
    if (i == 6) {
      for (final x in [-20.0, -6.0, 8.0]) {
        box(c, Rect.fromLTWH(cx + x, y1 - 7, 12, 7), fill: AppColors.amber, radius: 1, width: 0.8);
      }
    }
  }

  static void _paint(Canvas c) {
    for (var i = 0; i < 7; i++) {
      final row = i < 4 ? 0 : 1;
      final col = row == 0 ? i : i - 4;
      final cx = row == 0 ? 40.0 + col * 80 : 80.0 + col * 80;
      final top = row == 0 ? 6.0 : 120.0;
      _cutter(c, i, cx, top);
      txt(c, tr(_names[i]), Offset(cx, top + 78), size: 9, bold: true);
      txt(c, tr(_use[i]), Offset(cx, top + 91), size: 7.5, color: AppColors.grey);
    }
  }
}

// ----------------------------------------------------------------------------- tapping

/// An M8 × 1.25 blind tapped hole in section, made step by step.
class TappingAnim extends StatefulWidget {
  const TappingAnim({super.key});
  @override
  State<TappingAnim> createState() => _TappingAnimState();
}

class _TappingAnimState extends State<TappingAnim> {
  int step = 0;
  static const _say = [
    'DRILL the tap drill hole first. For M8 × 1.25: 8 − 1.25 = 6.75, so a Ø6.8 drill. The tap then cuts the thread into the wall of this hole.',
    'CHAMFER (countersink) the top of the hole, a little bigger than 8 mm. The tap starts straight and the first thread has no burr.',
    'TAP: the tap cuts the thread. Its outside makes the major diameter (8 mm); the drilled hole stays as the minor (inner) diameter.',
    'BLIND HOLE: the tap cannot cut a full thread right to the bottom. Drill deeper than the thread: thread depth + about 3 to 4 pitches + the drill point.',
    'CHIPS: in a blind hole use a SPIRAL FLUTE tap, which lifts the chips up and out. In a through hole use a SPIRAL POINT (gun) tap, which pushes them forward out of the bottom.',
    'FORM (roll) TAP: it presses the metal into a thread instead of cutting it. No chips and a stronger thread, but it needs a bigger hole: about 7.4 mm for M8 × 1.25. Good in aluminium and mild steel; not in cast iron.',
  ];

  @override
  Widget build(BuildContext context) => AnimFrame(
    label: tr('Tapping a hole (M8 × 1.25)'),
    height: 200,
    painter: _paint,
    caption: '${_stepOf(step, _say.length)}: ${tr(_say[step])}',
    controls: _stepButtons(step, _say.length, (s) => setState(() => step = s)),
  );

  void _paint(Canvas c) {
    const k = 6.0; // pixels per mm
    const cx = 150.0, top = 40.0;
    final form = step == 5;
    final r1 = (form ? 7.4 : 6.8) / 2 * k; // drilled radius
    const r2 = 4 * k; // thread major radius
    const pitch = 1.25 * k;
    const thread = 16 * k, drill = 21 * k;
    final point = r1 / math.tan(59 * math.pi / 180);
    final hole = Path()
      ..moveTo(cx - r1, top - 2)
      ..lineTo(cx + r1, top - 2)
      ..lineTo(cx + r1, top + drill)
      ..lineTo(cx, top + drill + point)
      ..lineTo(cx - r1, top + drill)
      ..close();
    if (step >= 1) {
      const rc = 4.6 * k;
      hole
        ..moveTo(cx - rc, top - 0.01)
        ..lineTo(cx + rc, top - 0.01)
        ..lineTo(cx + r1, top + rc - r1)
        ..lineTo(cx - r1, top + rc - r1)
        ..close();
    }
    if (step >= 2) {
      // Thread grooves: triangles cut into both walls, one per pitch.
      for (var y = top + 6; y + pitch <= top + thread; y += pitch) {
        for (final s in [-1.0, 1.0]) {
          hole
            ..moveTo(cx + s * (r1 - .5), y)
            ..lineTo(cx + s * r2, y + pitch / 2)
            ..lineTo(cx + s * (r1 - .5), y + pitch)
            ..close();
        }
      }
    }
    const block = Rect.fromLTRB(60, top, 240, 192);
    var part = Path()..addRect(block);
    // Combine the hole pieces one by one so overlapping sub-paths are all removed.
    for (final m in hole.computeMetrics()) {
      part = Path.combine(PathOperation.difference, part, m.extractPath(0, m.length)..close());
    }
    c.drawPath(part, Paint()..color = const Color(0xFFDCE3EA));
    _hatch(c, part, gap: 6, color: AppColors.grey);
    c.drawPath(part, _stroke(1.2));
    _chain(c, const Offset(cx, top - 30), const Offset(cx, 196));

    if (step == 2) {
      // The tap coming down into the hole.
      box(c, Rect.fromLTRB(cx - r2 + 4, 4, cx + r2 - 4, top + 4), fill: cSteelDark, radius: 2);
      txt(c, tr('tap'), Offset(cx + r2 + 8, 16), size: 8, bold: true);
    }
    final v = AppColors.amberDark;
    switch (step) {
      case 0 || 5:
        _dim(c, Offset(cx - r1, top + 40), Offset(cx + r1, top + 40), form ? 'Ø7.4' : 'Ø6.8', color: v);
      case 1:
        _mark(c, Rect.fromLTRB(cx - 34, top - 6, cx + 34, top + 14));
      case 2:
        _dim(c, Offset(cx - r2, top + 70), Offset(cx + r2, top + 70), 'M8', color: v);
      case 3:
        _dim(c, const Offset(258, top), const Offset(258, top + thread), '16', color: v);
        _dim(c, const Offset(280, top), const Offset(280, top + drill), '21', color: v);
        txt(c, tr('thread'), const Offset(258, top + thread + 10), size: 7, color: AppColors.amberText);
        txt(c, tr('drill'), const Offset(284, top + drill + 10), size: 7, color: AppColors.amberText);
      case 4:
        for (var i = 0; i < 3; i++) {
          arrow(c, Offset(cx - 4 + i * 4, top + 80 - i * 8), Offset(cx - 4 + i * 4, top - 20 - i * 4), AppColors.amberDark, width: 1.4);
        }
        txt(c, tr('chips out'), Offset(cx + 46, top - 22), size: 8, color: AppColors.amberText, bold: true);
    }
    if (step == 5) txt(c, tr('no chips'), Offset(cx + 56, top - 22), size: 8, color: AppColors.amberText, bold: true);
  }
}

// ----------------------------------------------------------------------------- poka-yoke

/// Two plates on two fixtures: one loaded the right way, one turned round. Step by step the fixture is
/// changed so the wrong way cannot happen, and then a sensor checks it.
class PokaYokeAnim extends StatefulWidget {
  const PokaYokeAnim({super.key});
  @override
  State<PokaYokeAnim> createState() => _PokaYokeAnimState();
}

class _PokaYokeAnimState extends State<PokaYokeAnim> {
  int step = 0;
  static const _say = [
    'PROBLEM: the plate has a chamfered corner that must be at the top right. The two pins are placed symmetrically, so the plate also fits turned round. The wrong part is machined without anyone noticing.',
    'PREVENTION: move one pin off the centre line. Now the holes line up only one way: turned round, the plate does not go onto the pins. The mistake cannot be made.',
    'DETECTION: a sensor checks the chamfered corner. If the plate is not seated or is the wrong way, the sensor sees metal, the lamp turns red and the machine will not start.',
  ];

  @override
  Widget build(BuildContext context) => AnimFrame(
    label: tr('Poka-yoke on a fixture'),
    height: 170,
    painter: _paint,
    caption: '${_stepOf(step, _say.length)}: ${tr(_say[step])}',
    controls: _stepButtons(step, _say.length, (s) => setState(() => step = s)),
  );

  void _paint(Canvas c) {
    _fixture(c, 10, right: true);
    _fixture(c, 166, right: false);
  }

  void _fixture(Canvas c, double x0, {required bool right}) {
    final base = Rect.fromLTWH(x0, 18, 144, 112);
    box(c, base, fill: const Color(0xFFE6EAEE), stroke: AppColors.grey, radius: 4, width: 1);
    // Pins in the fixture.
    final pinY = base.top + 56;
    final pins = [Offset(x0 + 42, pinY), Offset(x0 + 102, step >= 1 ? pinY - 22 : pinY)];
    // The plate: chamfer top-right when loaded the right way, bottom-left when turned round.
    final pl = Rect.fromLTWH(x0 + 18, base.top + 14, 108, 84);
    const ch = 18.0;
    final plate = Path();
    if (right) {
      plate
        ..moveTo(pl.left, pl.top)
        ..lineTo(pl.right - ch, pl.top)
        ..lineTo(pl.right, pl.top + ch)
        ..lineTo(pl.right, pl.bottom)
        ..lineTo(pl.left, pl.bottom)
        ..close();
    } else {
      plate
        ..moveTo(pl.left, pl.top)
        ..lineTo(pl.right, pl.top)
        ..lineTo(pl.right, pl.bottom)
        ..lineTo(pl.left + ch, pl.bottom)
        ..lineTo(pl.left, pl.bottom - ch)
        ..close();
    }
    // Holes in the plate: they follow the plate, so turned round they are mirrored about its centre.
    final mid = pl.center;
    final holes = right ? pins : [for (final p in pins) mid * 2 - p];
    final fits = right || step == 0;
    final lift = fits ? 0.0 : 6.0; // a plate that does not fit sits on top of a pin, shifted
    c.save();
    c.translate(lift, -lift);
    c.drawPath(plate, Paint()..color = cSteel.withValues(alpha: .92));
    c.drawPath(plate, _stroke(1.3));
    for (final h in holes) {
      c.drawCircle(h, 7, Paint()..color = const Color(0xFFE6EAEE));
      c.drawCircle(h, 7, _stroke(1));
    }
    c.restore();
    for (final p in pins) {
      final hit = !fits && !holes.any((h) => (h - p).distance < 1);
      c.drawCircle(p, 5, Paint()..color = hit ? AppColors.red : AppColors.ink);
    }
    if (step == 2) {
      // Proximity sensor at the chamfer corner: it must see no metal there.
      final s = Offset(pl.right - 6, pl.top + 6);
      c.drawCircle(s, 6, Paint()..color = AppColors.amber);
      c.drawCircle(s, 6, _stroke(1));
      final ok = right;
      c.drawCircle(Offset(base.right - 12, base.bottom - 12), 6, Paint()..color = ok ? AppColors.green : AppColors.red);
    }
    // Result under the fixture.
    final col = right || step > 0 ? AppColors.green : AppColors.red;
    final label = right
        ? tr('Right way')
        : switch (step) {
            0 => tr('Turned round: still fits (mistake!)'),
            1 => tr('Turned round: will not fit'),
            _ => tr('Turned round: sensor stops it'),
          };
    txt(c, label, Offset(base.center.dx, base.bottom + 18), size: 8, color: col, bold: true);
  }
}

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Shared building blocks for the part animations: a 320 × 180 drawing space,
/// a ticker that advances the scene, brand-coloured controls and drawing helpers.
const kW = 320.0;
const kH = 180.0;

/// A state with a running clock. Override [tick] to advance the scene.
abstract class AnimState<T extends StatefulWidget> extends State<T> with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  Duration _last = Duration.zero;

  /// Seconds since the animation started.
  double time = 0;

  /// While true the scene is frozen: [tick] is not called and nothing moves. The picture in
  /// [AnimFrame] also stays as it was, even if a slider is moved; it catches up on Play.
  bool paused = false;

  /// The last picture drawn while running, shown again while paused.
  ui.Picture? _still;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick)..start();
  }

  void _onTick(Duration elapsed) {
    final dt = ((elapsed - _last).inMicroseconds / 1e6).clamp(0.0, 0.1);
    _last = elapsed;
    if (paused) return;
    time += dt;
    tick(dt);
    setState(() {});
  }

  void tick(double dt) {}

  @override
  void dispose() {
    _ticker.dispose();
    _still?.dispose();
    super.dispose();
  }
}

/// Moves [v] towards [target] at [rate] per second.
double approach(double v, double target, double rate, double dt) {
  final step = rate * dt;
  if ((target - v).abs() <= step) return target;
  return v + (target > v ? step : -step);
}

/// Picture + caption + controls.
class AnimFrame extends StatelessWidget {
  const AnimFrame({super.key, required this.painter, required this.caption, this.controls = const [], this.label = 'Animation', this.height = kH});

  /// Height of the drawing in canvas units (the width is always [kW]).
  final double height;
  final void Function(Canvas c) painter;
  final String caption;
  final List<Widget> controls;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          label: label,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: AspectRatio(
              aspectRatio: kW / height,
              child: CustomPaint(painter: _FnPainter(painter, context.findAncestorStateOfType<AnimState>(), height)),
            ),
          ),
        ),
        const SizedBox(height: 10),
        CaptionPoints(caption),
        if (controls.isNotEmpty) ...[
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: controls),
        ],
      ],
    );
  }
}

class _FnPainter extends CustomPainter {
  _FnPainter(this.fn, this.owner, this.h);
  final void Function(Canvas c) fn;
  final AnimState? owner;
  final double h;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);
    canvas.scale(size.width / kW);
    final o = owner;
    if (o == null) {
      fn(canvas);
      return;
    }
    if (o.paused && o._still != null) {
      canvas.drawPicture(o._still!);
      return;
    }
    final rec = ui.PictureRecorder();
    fn(Canvas(rec, Rect.fromLTWH(0, 0, kW, h)));
    final pic = rec.endRecording();
    canvas.drawPicture(pic);
    o._still?.dispose();
    o._still = pic;
  }

  @override
  bool shouldRepaint(_FnPainter old) => true;
}

// ---------------------------------------------------------------------------
// Controls
// ---------------------------------------------------------------------------

Widget choice(String label, bool selected, VoidCallback onTap) => ChoiceChip(
  label: Text(label),
  selected: selected,
  showCheckmark: false,
  selectedColor: AppColors.amber,
  backgroundColor: Colors.white,
  side: BorderSide(color: selected ? AppColors.amber : AppColors.muted),
  labelStyle: TextStyle(color: AppColors.ink, fontWeight: selected ? FontWeight.w700 : FontWeight.w500),
  onSelected: (_) => onTap(),
);

Widget actionButton(String label, IconData icon, VoidCallback onTap) => OutlinedButton.icon(
  onPressed: onTap,
  icon: Icon(icon, size: 18),
  label: Text(label),
  style: OutlinedButton.styleFrom(
    foregroundColor: AppColors.ink,
    side: const BorderSide(color: AppColors.ink),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    visualDensity: VisualDensity.compact,
  ),
);

/// A button that is "pressed" only while the finger is on it, like a real push button.
class HoldButton extends StatefulWidget {
  const HoldButton({super.key, required this.label, required this.color, required this.onChanged});
  final String label;
  final Color color;
  final ValueChanged<bool> onChanged;

  @override
  State<HoldButton> createState() => _HoldButtonState();
}

class _HoldButtonState extends State<HoldButton> {
  bool _down = false;

  void _set(bool v) {
    if (_down == v) return;
    setState(() => _down = v);
    widget.onChanged(v);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: widget.label,
      child: GestureDetector(
        onTapDown: (_) => _set(true),
        onTapUp: (_) => _set(false),
        onTapCancel: () => _set(false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 80),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          decoration: BoxDecoration(
            color: _down ? widget.color : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: widget.color, width: 2),
          ),
          child: Text(
            'Hold: ${widget.label}',
            style: TextStyle(fontWeight: FontWeight.w700, color: _down ? Colors.white : AppColors.ink),
          ),
        ),
      ),
    );
  }
}

Widget sliderRow(String label, double value, double min, double max, ValueChanged<double> onChanged, String display) => Builder(
  builder: (context) => SizedBox(
    width: MediaQuery.sizeOf(context).width - 72,
    child: Row(
      children: [
        Text(label, style: const TextStyle(fontSize: 13, color: AppColors.grey)),
        Expanded(
          child: Slider(
            value: value,
            min: min,
            max: max,
            activeColor: AppColors.amber,
            inactiveColor: AppColors.amberSoft,
            thumbColor: AppColors.ink,
            onChanged: onChanged,
          ),
        ),
        // Wide enough for values like "1.0 m/s²"; longer ones shrink instead of wrapping.
        SizedBox(
          width: 84,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(
              display,
              maxLines: 1,
              style: const TextStyle(fontFamily: mono, fontWeight: FontWeight.w700, fontSize: 13),
            ),
          ),
        ),
      ],
    ),
  ),
);

// ---------------------------------------------------------------------------
// Drawing helpers
// ---------------------------------------------------------------------------

const cBrown = Color(0xFF8B5A2B);
const cBlueWire = Color(0xFF2F7FE0);
const cHot = Color(0xFFE4572E);
const cLampGreen = Color(0xFF2FB463);

void txt(Canvas c, String s, Offset center, {double size = 10, Color color = AppColors.ink, bool bold = false, bool fixed = false, double maxWidth = 300}) {
  final tp = TextPainter(
    text: TextSpan(
      text: s,
      style: TextStyle(
        fontSize: size,
        color: color,
        fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
        fontFamily: fixed ? mono : appFont,
        fontFamilyFallback: appFontFallback,
        height: 1.15,
      ),
    ),
    textAlign: TextAlign.center,
    textDirection: ui.TextDirection.ltr,
  )..layout(maxWidth: maxWidth);
  tp.paint(c, center - Offset(tp.width / 2, tp.height / 2));
}

void box(Canvas c, Rect r, {Color? fill, Color? stroke, double radius = 6, double width = 1.5}) {
  final rr = RRect.fromRectAndRadius(r, Radius.circular(radius));
  if (fill != null) c.drawRRect(rr, Paint()..color = fill);
  if (stroke != null) {
    c.drawRRect(
      rr,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..color = stroke,
    );
  }
}

Path polyPath(List<Offset> pts) {
  final p = Path()..moveTo(pts.first.dx, pts.first.dy);
  for (final q in pts.skip(1)) {
    p.lineTo(q.dx, q.dy);
  }
  return p;
}

void poly(Canvas c, List<Offset> pts, Color color, {double width = 3}) {
  c.drawPath(
    polyPath(pts),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = color,
  );
}

void line(Canvas c, Offset a, Offset b, Color color, {double width = 3}) => c.drawLine(
  a,
  b,
  Paint()
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..color = color,
);

/// Dots moving along a path: electric current. [phase] grows with time; [speed] in units/s.
void flow(Canvas c, List<Offset> pts, double time, {Color color = AppColors.amber, double speed = 30, double gap = 12, double r = 2}) {
  final paint = Paint()..color = color;
  for (final m in polyPath(pts).computeMetrics()) {
    for (var s = (time * speed) % gap; s < m.length; s += gap) {
      final t = m.getTangentForOffset(s);
      if (t != null) c.drawCircle(t.position, r, paint);
    }
  }
}

void motor(Canvas c, Offset center, double r, double angle, {String label = 'M'}) {
  c.drawCircle(center, r, Paint()..color = AppColors.blueSoft);
  c.drawCircle(
    center,
    r,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = AppColors.blue,
  );
  final blade = Paint()
    ..strokeWidth = 3
    ..strokeCap = StrokeCap.round
    ..color = AppColors.blue.withValues(alpha: .45);
  for (var i = 0; i < 3; i++) {
    final a = angle + i * 2 * math.pi / 3;
    c.drawLine(center + Offset(math.cos(a), math.sin(a)) * (r * .35), center + Offset(math.cos(a), math.sin(a)) * (r * .8), blade);
  }
  txt(c, label, center, size: r * .7, bold: true, color: AppColors.blueText);
}

void lamp(Canvas c, Offset center, double r, Color color, bool on, {String? label}) {
  if (on) {
    c.drawCircle(center, r * 2.1, Paint()..color = color.withValues(alpha: .18));
    c.drawCircle(center, r * 1.5, Paint()..color = color.withValues(alpha: .25));
  }
  c.drawCircle(center, r, Paint()..color = on ? color : AppColors.inkSoft);
  c.drawCircle(
    center,
    r,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = AppColors.ink,
  );
  if (!on) {
    final x = Paint()
      ..strokeWidth = 1.2
      ..color = AppColors.grey;
    final d = r * .6;
    c.drawLine(center + Offset(-d, -d), center + Offset(d, d), x);
    c.drawLine(center + Offset(d, -d), center + Offset(-d, d), x);
  }
  if (label != null) txt(c, label, center + Offset(0, r + 10), size: 9, color: AppColors.grey);
}

void led(Canvas c, Offset center, bool on, {Color color = AppColors.amber, double r = 4}) {
  if (on) c.drawCircle(center, r * 2.2, Paint()..color = color.withValues(alpha: .3));
  c.drawCircle(center, r, Paint()..color = on ? color : AppColors.muted);
}

void spring(Canvas c, Offset a, Offset b, {int coils = 6, double amp = 5, Color color = AppColors.grey}) {
  final d = b - a;
  final n = Offset(-d.dy, d.dx) / d.distance;
  final pts = <Offset>[a];
  for (var i = 1; i < coils * 2; i++) {
    pts.add(a + d * (i / (coils * 2)) + n * (i.isOdd ? amp : -amp));
  }
  pts.add(b);
  poly(c, pts, color, width: 1.6);
}

void earth(Canvas c, Offset p) {
  final paint = Paint()
    ..strokeWidth = 2
    ..color = AppColors.green;
  for (var i = 0; i < 3; i++) {
    final w = 12.0 - i * 4;
    c.drawLine(p + Offset(-w, i * 4.0), p + Offset(w, i * 4.0), paint);
  }
}

/// A simple person (for the RCCB demo).
void person(Canvas c, Offset feet, Color color) {
  final p = Paint()
    ..strokeWidth = 3
    ..strokeCap = StrokeCap.round
    ..color = color;
  final hip = feet + const Offset(0, -22);
  final neck = hip + const Offset(0, -24);
  c.drawLine(feet + const Offset(-8, 0), hip, p);
  c.drawLine(feet + const Offset(8, 0), hip, p);
  c.drawLine(hip, neck, p);
  c.drawCircle(neck + const Offset(0, -8), 7, p..style = PaintingStyle.stroke);
  p.style = PaintingStyle.fill;
  c.drawLine(neck + const Offset(0, 4), neck + const Offset(-16, -12), p);
  c.drawLine(neck + const Offset(0, 4), neck + const Offset(14, 10), p);
}

/// A sine wave in a box: [freq] cycles across the width; [amp] 0..1.
void wave(Canvas c, Rect r, double cycles, double phase, Color color, {double amp = 1, bool dc = false, double dcLevel = .7}) {
  final pts = <Offset>[];
  for (var i = 0; i <= 60; i++) {
    final x = r.left + r.width * i / 60;
    final y = dc ? r.center.dy - r.height / 2 * dcLevel : r.center.dy - r.height / 2 * amp * math.sin(2 * math.pi * (cycles * i / 60) - phase);
    pts.add(Offset(x, y));
  }
  line(c, Offset(r.left, r.center.dy), Offset(r.right, r.center.dy), AppColors.line, width: 1);
  poly(c, pts, color, width: 2);
}

/// A drawing caption shown point by point: a leading "Step 2 of 6:" becomes a small label,
/// and each sentence gets its own bullet, so long captions are easy to read.
class CaptionPoints extends StatelessWidget {
  const CaptionPoints(this.text, {super.key});
  final String text;

  static final _lead = RegExp(r'^(Step\s*\d+\s*of\s*\d+|\d+\s*में से step\s*\d+)\s*[:.]\s*');
  static final _split = RegExp(r'(?<!e\.g\.)(?<!i\.e\.)(?<!approx\.)(?<=[.!?।])\s+(?=[A-Z0-9"(ऀ-ॿ])');

  /// The sentences of [text] after any step label.
  static (String?, List<String>) parse(String text) {
    var body = text.trim();
    String? label;
    final m = _lead.firstMatch(body);
    if (m != null) {
      label = m.group(1);
      body = body.substring(m.end);
    }
    final parts = body.split(_split).map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    return (label, parts);
  }

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(fontSize: 13.5, height: 1.4, color: AppColors.ink);
    final (label, parts) = parse(text);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (label != null) ...[
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary)),
        const SizedBox(height: 4),
      ],
      if (parts.length <= 1)
        Text(parts.isEmpty ? '' : parts.first, style: style)
      else
        for (final p in parts)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Padding(
                padding: EdgeInsets.only(top: 7, right: 8),
                child: SizedBox(width: 5, height: 5, child: DecoratedBox(decoration: BoxDecoration(color: AppColors.primary, shape: BoxShape.circle))),
              ),
              Expanded(child: Text(p, style: style)),
            ]),
          ),
    ]);
  }
}

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../data/parts.dart';
import '../theme.dart';

/// Draws a [WiringDiagram]. "Power on" animates current flowing along the wires.
class WiringDiagramView extends StatefulWidget {
  const WiringDiagramView(this.diagram, {super.key, this.initiallyPowered = false});
  final WiringDiagram diagram;
  final bool initiallyPowered;

  @override
  State<WiringDiagramView> createState() => _WiringDiagramViewState();
}

class _WiringDiagramViewState extends State<WiringDiagramView> with SingleTickerProviderStateMixin {
  late final AnimationController _flow = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  late bool _on = widget.initiallyPowered;

  @override
  void initState() {
    super.initState();
    if (_on) _flow.repeat();
  }

  @override
  void dispose() {
    _flow.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() => _on = !_on);
    _on ? _flow.repeat() : _flow.stop();
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.diagram;
    final used = {for (final w in d.wires) w.color}.toList()..sort((a, b) => a.index.compareTo(b.index));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          label: 'Wiring diagram: ${d.title}',
          child: AspectRatio(
            aspectRatio: d.width / d.height,
            child: RepaintBoundary(
              child: AnimatedBuilder(
                animation: _flow,
                builder: (_, _) => CustomPaint(painter: WiringPainter(d, _flow.value, _on)),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            FilterChip(
              label: Text(_on ? 'Power on' : 'Power off'),
              avatar: Icon(_on ? Icons.bolt : Icons.power_settings_new, size: 18, color: _on ? AppColors.ink : AppColors.grey),
              selected: _on,
              showCheckmark: false,
              selectedColor: AppColors.amber,
              backgroundColor: Colors.white,
              side: BorderSide(color: _on ? AppColors.amber : AppColors.muted),
              onSelected: (_) => _toggle(),
            ),
            for (final c in used)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 18,
                    height: 5,
                    decoration: BoxDecoration(
                      color: wireColor(c),
                      borderRadius: BorderRadius.circular(3),
                      gradient: c == WColor.pe
                          ? const LinearGradient(colors: [Color(0xFF2E9E4A), Color(0xFFF2D400), Color(0xFF2E9E4A), Color(0xFFF2D400)])
                          : null,
                      border: c == WColor.white ? Border.all(color: AppColors.muted) : null,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text('${c.label} · ${c.use}', style: const TextStyle(fontSize: 11, color: AppColors.grey)),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

Color wireColor(WColor c) => switch (c) {
  WColor.brown => const Color(0xFF8B5A2B),
  WColor.black => const Color(0xFF16191D),
  WColor.grey => const Color(0xFF8E949A),
  WColor.blue => const Color(0xFF2F7FE0),
  WColor.pe => const Color(0xFF2E9E4A),
  WColor.red => const Color(0xFFD13B2E),
  WColor.darkBlue => const Color(0xFF1B3C8F),
  WColor.white => const Color(0xFFFFFFFF),
  WColor.orange => const Color(0xFFF08A00),
  WColor.air => const Color(0xFF6CB4EE),
  WColor.oil => const Color(0xFFB8741A),
};

class WiringPainter extends CustomPainter {
  WiringPainter(this.d, this.t, this.powered);
  final WiringDiagram d;
  final double t;
  final bool powered;

  static const _stub = 10.0;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / d.width);
    final blocks = {for (final b in d.blocks) b.id: b};

    (Offset, Offset) pin(String ref) {
      final i = ref.indexOf('.');
      final b = blocks[ref.substring(0, i)];
      final tm = b?.terms.where((x) => x.id == ref.substring(i + 1)).firstOrNull;
      if (b == null || tm == null) return (Offset.zero, Offset.zero);
      return switch (tm.side) {
        Side.top => (Offset(b.x + tm.o, b.y), const Offset(0, -1)),
        Side.bottom => (Offset(b.x + tm.o, b.y + b.h), const Offset(0, 1)),
        Side.left => (Offset(b.x, b.y + tm.o), const Offset(-1, 0)),
        Side.right => (Offset(b.x + b.w, b.y + tm.o), const Offset(1, 0)),
      };
    }

    // Wires under the blocks.
    for (final w in d.wires) {
      final (p1, d1) = pin(w.from);
      final (p2, d2) = pin(w.to);
      final q1 = p1 + d1 * _stub;
      final q2 = p2 + d2 * _stub;
      final List<Offset> mid;
      if (w.midX != null) {
        mid = [Offset(w.midX!, q1.dy), Offset(w.midX!, q2.dy)];
      } else if (w.midY != null) {
        mid = [Offset(q1.dx, w.midY!), Offset(q2.dx, w.midY!)];
      } else if (d1.dy != 0) {
        final my = (q1.dy + q2.dy) / 2;
        mid = [Offset(q1.dx, my), Offset(q2.dx, my)];
      } else {
        final mx = (q1.dx + q2.dx) / 2;
        mid = [Offset(mx, q1.dy), Offset(mx, q2.dy)];
      }
      final pts = [p1, q1, ...mid, q2, p2];
      final path = Path()..moveTo(pts.first.dx, pts.first.dy);
      for (final p in pts.skip(1)) {
        path.lineTo(p.dx, p.dy);
      }
      final base = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round;
      if (w.color == WColor.white) {
        canvas.drawPath(
          path,
          base
            ..color = AppColors.grey
            ..strokeWidth = 3.6,
        );
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = Colors.white,
        );
      } else {
        canvas.drawPath(path, base..color = wireColor(w.color));
      }
      if (w.color == WColor.pe) _dashes(canvas, path, const Color(0xFFF2D400), 5, 5, 0, 2.6);
      if (powered && w.color != WColor.pe) {
        _dots(canvas, path, w.color == WColor.white || w.color == WColor.orange ? AppColors.ink : AppColors.amber);
      }
      if (w.label != null) {
        final m = (mid[0] + mid[1]) / 2;
        _label(canvas, w.label!, m, 8, AppColors.ink, bg: true);
      }
    }

    for (final b in d.blocks) {
      final r = RRect.fromRectAndRadius(Rect.fromLTWH(b.x, b.y, b.w, b.h), const Radius.circular(7));
      final (fill, border, text) = switch (b.kind) {
        BlockKind.supply => (AppColors.amberSoft, AppColors.amber, AppColors.ink),
        BlockKind.device => (Colors.white, AppColors.ink, AppColors.ink),
        BlockKind.load => (AppColors.blueSoft, AppColors.blue, AppColors.blueText),
        BlockKind.plc => (AppColors.ink, AppColors.ink, Colors.white),
      };
      canvas.drawRRect(r, Paint()..color = fill);
      canvas.drawRRect(
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = border,
      );
      // Terminal labels sit inside the block next to their pin; the block name uses the space left between them.
      double side(Side s) => b.terms.where((t) => t.side == s).fold(0.0, (w, t) => math.max(w, _textWidth(t.label ?? t.id, 7.5, fixed: true) + 12));
      final insetL = side(Side.left), insetR = side(Side.right);
      bool has(Side s) => b.terms.any((t) => t.side == s);
      final insetT = has(Side.top) ? 15.0 : 0.0, insetB = has(Side.bottom) ? 15.0 : 0.0;
      final centre = Offset(b.x + insetL + (b.w - insetL - insetR) / 2, b.y + insetT + (b.h - insetT - insetB) / 2);
      final nameWidth = math.max(30.0, b.w - insetL - insetR - 8);
      final hasSub = b.sub != null;
      // Name and sub-line are stacked by their real heights, so a name that wraps to two lines
      // pushes the sub-line down instead of printing over it.
      final nameH = _textHeight(b.label, 10, nameWidth, bold: true);
      final subH = hasSub ? _textHeight(b.sub!, 8, nameWidth) : 0.0;
      final gap = hasSub ? 2.0 : 0.0;
      final top = centre.dy - (nameH + gap + subH) / 2;
      _label(canvas, b.label, Offset(centre.dx, top + nameH / 2), 10, text, bold: true, maxWidth: nameWidth);
      if (hasSub) {
        _label(canvas, b.sub!, Offset(centre.dx, top + nameH + gap + subH / 2), 8, text.withValues(alpha: .75), maxWidth: nameWidth);
      }
      for (final tm in b.terms) {
        final (p, dir) = pin('${b.id}.${tm.id}');
        canvas.drawCircle(p, 3.4, Paint()..color = Colors.white);
        canvas.drawCircle(
          p,
          3.4,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.3
            ..color = AppColors.ink,
        );
        final label = tm.label ?? tm.id;
        final half = _textWidth(label, 7.5, fixed: true) / 2;
        final inside = switch (tm.side) {
          Side.left => p + Offset(7 + half, 0),
          Side.right => p - Offset(7 + half, 0),
          Side.top => p + const Offset(0, 10),
          Side.bottom => p - const Offset(0, 10),
        };
        _label(canvas, label, inside, 7.5, b.kind == BlockKind.plc ? AppColors.amber : AppColors.grey, fixed: true);
      }
    }
  }

  void _dots(Canvas canvas, Path path, Color color) {
    final paint = Paint()..color = color;
    for (final m in path.computeMetrics()) {
      for (var s = (t * 14) % 14; s < m.length; s += 14) {
        final tan = m.getTangentForOffset(s);
        if (tan != null) canvas.drawCircle(tan.position, 1.7, paint);
      }
    }
  }

  void _dashes(Canvas canvas, Path path, Color color, double on, double off, double phase, double width) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = width
      ..style = PaintingStyle.stroke;
    for (final m in path.computeMetrics()) {
      for (var s = phase; s < m.length; s += on + off) {
        canvas.drawPath(m.extractPath(s, (s + on).clamp(0, m.length)), paint);
      }
    }
  }

  double _textHeight(String text, double size, double maxWidth, {bool bold = false}) => (TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(fontSize: size, fontFamily: appFont, fontFamilyFallback: appFontFallback, fontWeight: bold ? FontWeight.w700 : FontWeight.w500, height: 1.1),
    ),
    textAlign: TextAlign.center,
    textDirection: ui.TextDirection.ltr,
    maxLines: 2,
  )..layout(maxWidth: maxWidth)).height;

  double _textWidth(String text, double size, {bool fixed = false}) => (TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(fontSize: size, fontFamily: fixed ? mono : appFont, fontFamilyFallback: appFontFallback, fontWeight: FontWeight.w500),
    ),
    textDirection: ui.TextDirection.ltr,
  )..layout()).width;

  void _label(Canvas canvas, String text, Offset c, double size, Color color, {bool bold = false, bool fixed = false, bool bg = false, double maxWidth = 200}) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: size,
          color: color,
          fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
          fontFamily: fixed ? mono : appFont,
          fontFamilyFallback: appFontFallback,
          height: 1.1,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: ui.TextDirection.ltr,
      maxLines: 2,
      ellipsis: '…',
    )..layout(maxWidth: maxWidth);
    final o = c - Offset(tp.width / 2, tp.height / 2);
    if (bg) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(o.dx - 3, o.dy - 1.5, tp.width + 6, tp.height + 3), const Radius.circular(4)),
        Paint()..color = Colors.white,
      );
    }
    tp.paint(canvas, o);
  }

  @override
  bool shouldRepaint(WiringPainter old) => old.t != t || old.powered != powered || old.d != d;
}

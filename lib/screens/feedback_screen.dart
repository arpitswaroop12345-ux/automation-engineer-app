import 'dart:io' show Platform;
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../services/feedback_service.dart';
import '../theme.dart';
import '../l10n/lang.dart';

enum _Tool { arrow, circle, rect, pen }

class _Mark {
  _Mark(this.tool, this.color, List<Offset> pts) : pts = List.of(pts);
  final _Tool tool;
  final Color color;

  /// Points in image fractions (0–1), so marks stay put at any display size.
  final List<Offset> pts;
}

const _markColors = [Color(0xFFE53935), Color(0xFFF2A900), Color(0xFF1F5FD1)];

/// Step 1: mark the problem on the captured screen. Step 2: choose the kind and describe it, then send.
class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key, required this.image, required this.screen});
  final ui.Image image;
  final String screen;

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  final _marks = <_Mark>[];
  final _text = TextEditingController();
  _Tool _tool = _Tool.circle;
  Color _color = _markColors.first;
  _Mark? _drawing;
  int _step = 0;
  FeedbackType? _type;
  bool _sending = false;
  Uint8List? _preview;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------- rendering

  /// The screenshot with the marks drawn on it, as PNG, kept under ~850 KB so it fits a Firestore document.
  Future<Uint8List> _render() async {
    final img = widget.image;
    var scale = 1.0;
    while (true) {
      final w = (img.width * scale).round(), h = (img.height * scale).round();
      final rec = ui.PictureRecorder();
      final c = Canvas(rec);
      c.drawImageRect(img, Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()),
          Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()), Paint()..filterQuality = FilterQuality.medium);
      _paintMarks(c, Size(w.toDouble(), h.toDouble()), _marks);
      final out = await rec.endRecording().toImage(w, h);
      final bytes = (await out.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
      out.dispose();
      if (bytes.length <= 850000 || scale < .3) return bytes;
      scale *= .75;
    }
  }

  // ---------------------------------------------------------------- actions

  void _next() async {
    final png = await _render();
    if (!mounted) return;
    setState(() {
      _preview = png;
      _step = 1;
    });
  }

  Future<void> _send() async {
    final type = _type;
    final text = _text.text.trim();
    final messenger = ScaffoldMessenger.of(context);
    if (type == null) {
      messenger.showSnackBar(SnackBar(content: Text(tr('Choose Bug, Wrong information or Suggestion.'))));
      return;
    }
    if (text.length < 5) {
      messenger.showSnackBar(SnackBar(content: Text(tr('Write a few words about what is wrong or what to improve.'))));
      return;
    }
    setState(() => _sending = true);
    try {
      final size = MediaQuery.sizeOf(context);
      final device = '${Platform.operatingSystem} ${Platform.operatingSystemVersion} · '
          '${size.width.round()}×${size.height.round()} dp · app 1.0.0';
      await FeedbackService.instance.submit(
        type: type,
        text: text,
        png: _preview ?? await _render(),
        screen: widget.screen,
        device: device,
      );
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(tr('Thanks! Your report was sent.'))));
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _sending = false);
      messenger.showSnackBar(SnackBar(content: Text(trf('Could not send: {e}', {'e': e}))));
    }
  }

  // ---------------------------------------------------------------- UI

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ground,
      body: SafeArea(
        child: Column(children: [
          _header(),
          Expanded(child: _step == 0 ? _markStep() : _detailsStep()),
        ]),
      ),
    );
  }

  Widget _header() => Container(
        padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
        decoration: const BoxDecoration(color: Colors.white, border: Border(bottom: BorderSide(color: AppColors.line))),
        child: Row(children: [
          IconButton(
            icon: Icon(_step == 0 ? Icons.close : Icons.arrow_back),
            tooltip: _step == 0 ? tr('Cancel') : tr('Back to marking'),
            onPressed: _sending ? null : () => _step == 0 ? Navigator.pop(context) : setState(() => _step = 0),
          ),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(_step == 0 ? tr('Mark the problem') : tr('Describe it'),
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
              Text(_step == 0 ? tr('Step 1 of 2 · draw on the screen') : tr('Step 2 of 2 · then send'),
                  style: const TextStyle(fontSize: 12, color: AppColors.grey)),
            ]),
          ),
          if (_step == 0)
            FilledButton(
              onPressed: _next,
              style: FilledButton.styleFrom(backgroundColor: AppColors.amber, foregroundColor: AppColors.ink),
              child: Text(tr('Next')),
            ),
        ]),
      );

  Widget _markStep() => Column(children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
            child: Center(
              child: AspectRatio(
                aspectRatio: widget.image.width / widget.image.height,
                child: LayoutBuilder(builder: (context, box) {
                  Offset frac(Offset p) => Offset((p.dx / box.maxWidth).clamp(0, 1), (p.dy / box.maxHeight).clamp(0, 1));
                  return DecoratedBox(
                    decoration: BoxDecoration(border: Border.all(color: AppColors.line, width: 1.5)),
                    child: GestureDetector(
                      onPanStart: (d) => setState(() => _drawing = _Mark(_tool, _color, [frac(d.localPosition), frac(d.localPosition)])),
                      onPanUpdate: (d) => setState(() {
                        final m = _drawing;
                        if (m == null) return;
                        if (m.tool == _Tool.pen) {
                          m.pts.add(frac(d.localPosition));
                        } else {
                          m.pts[1] = frac(d.localPosition);
                        }
                      }),
                      onPanEnd: (_) => setState(() {
                        final m = _drawing;
                        if (m != null && (m.tool == _Tool.pen ? m.pts.length > 2 : (m.pts[0] - m.pts[1]).distance > .01)) {
                          _marks.add(m);
                        }
                        _drawing = null;
                      }),
                      child: CustomPaint(
                        foregroundPainter: _MarksPainter([..._marks, ?_drawing]),
                        child: RawImage(image: widget.image, fit: BoxFit.fill),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
          color: Colors.white,
          child: Column(children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              _toolButton(_Tool.arrow, Icons.north_east, tr('Arrow')),
              _toolButton(_Tool.circle, Icons.circle_outlined, tr('Circle')),
              _toolButton(_Tool.rect, Icons.crop_square, tr('Box')),
              _toolButton(_Tool.pen, Icons.gesture, tr('Pen')),
              _iconAction(Icons.undo, tr('Undo'), _marks.isEmpty ? null : () => setState(_marks.removeLast)),
            ]),
            const SizedBox(height: 10),
            Row(children: [
              Text(tr('Colour'), style: TextStyle(fontSize: 13, color: AppColors.grey)),
              const SizedBox(width: 10),
              for (final c in _markColors)
                GestureDetector(
                  onTap: () => setState(() => _color = c),
                  child: Container(
                    width: 28,
                    height: 28,
                    margin: const EdgeInsets.only(right: 10),
                    decoration: BoxDecoration(
                      color: c,
                      shape: BoxShape.circle,
                      border: Border.all(color: _color == c ? AppColors.ink : Colors.white, width: 3),
                    ),
                  ),
                ),
              const Spacer(),
              Text(_marks.isEmpty ? tr('Marking is optional') : (_marks.length == 1 ? tr('1 mark') : trf('{n} marks', {'n': _marks.length})),
                  style: const TextStyle(fontSize: 12.5, color: AppColors.grey)),
            ]),
          ]),
        ),
      ]);

  Widget _toolButton(_Tool t, IconData icon, String label) {
    final on = _tool == t;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => setState(() => _tool = t),
      child: Container(
        width: 62,
        padding: const EdgeInsets.symmetric(vertical: 7),
        decoration: BoxDecoration(
          color: on ? AppColors.amberSoft : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: on ? AppColors.amber : AppColors.line),
        ),
        child: Column(children: [
          Icon(icon, size: 22, color: AppColors.ink),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(fontSize: 11.5, fontWeight: on ? FontWeight.w700 : FontWeight.w500)),
        ]),
      ),
    );
  }

  Widget _iconAction(IconData icon, String label, VoidCallback? onTap) => InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: SizedBox(
          width: 52,
          child: Column(children: [
            Icon(icon, size: 22, color: onTap == null ? AppColors.muted : AppColors.ink),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(fontSize: 11.5, color: onTap == null ? AppColors.muted : AppColors.ink)),
          ]),
        ),
      );

  Widget _detailsStep() => ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          Text(tr('What kind of report is this?'), style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          for (final t in FeedbackType.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => setState(() => _type = t),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: _type == t ? AppColors.amberSoft : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _type == t ? AppColors.amber : AppColors.line, width: _type == t ? 1.6 : 1),
                  ),
                  child: Row(children: [
                    Icon(t.icon, size: 22),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(tr(t.label), style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600)),
                        Text(
                          switch (t) {
                            FeedbackType.bug => tr('Something broken: crash, overlap, wrong button, does not load'),
                            FeedbackType.wrongInfo => tr('A fact, formula, number or drawing is incorrect'),
                            FeedbackType.suggestion => tr('An idea to make the app or a lesson better'),
                          },
                          style: const TextStyle(fontSize: 12.5, color: AppColors.grey),
                        ),
                      ]),
                    ),
                    Icon(_type == t ? Icons.radio_button_checked : Icons.radio_button_off,
                        color: _type == t ? AppColors.amberDark : AppColors.placeholder),
                  ]),
                ),
              ),
            ),
          const SizedBox(height: 10),
          Text(tr('Details'), style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          TextField(
            controller: _text,
            minLines: 4,
            maxLines: 8,
            maxLength: 1500,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: switch (_type) {
                FeedbackType.wrongInfo => tr('What is wrong, and what should it say? A source helps (book, standard, datasheet).'),
                FeedbackType.suggestion => tr('What would you like to see?'),
                _ => tr('What happened, and what did you expect?'),
              },
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 6),
          Row(children: [
            if (_preview != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.memory(_preview!, height: 120, fit: BoxFit.contain),
              ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                trf('Sent with your marked screenshot, the screen name ({screen}) and phone model. Only the app admin can see reports.', {'screen': widget.screen}),
                style: const TextStyle(fontSize: 12.5, color: AppColors.grey, height: 1.4),
              ),
            ),
          ]),
          const SizedBox(height: 18),
          SizedBox(
            height: 52,
            child: FilledButton.icon(
              onPressed: _sending ? null : _send,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.amber,
                foregroundColor: AppColors.ink,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              icon: _sending
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2.2, color: AppColors.ink))
                  : const Icon(Icons.send),
              label: Text(_sending ? tr('Sending…') : tr('Send report'), style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      );
}

class _MarksPainter extends CustomPainter {
  _MarksPainter(this.marks);
  final List<_Mark> marks;

  @override
  void paint(Canvas canvas, Size size) => _paintMarks(canvas, size, marks);

  @override
  bool shouldRepaint(_MarksPainter old) => true;
}

/// Draws the marks with a white halo so they stand out on any background.
void _paintMarks(Canvas c, Size size, List<_Mark> marks) {
  final w = math.max(3.0, size.shortestSide * .009);
  Offset at(Offset f) => Offset(f.dx * size.width, f.dy * size.height);
  for (final m in marks) {
    final path = Path();
    switch (m.tool) {
      case _Tool.rect:
        path.addRect(Rect.fromPoints(at(m.pts[0]), at(m.pts[1])));
      case _Tool.circle:
        path.addOval(Rect.fromPoints(at(m.pts[0]), at(m.pts[1])));
      case _Tool.pen:
        path.moveTo(at(m.pts.first).dx, at(m.pts.first).dy);
        for (final p in m.pts.skip(1)) {
          path.lineTo(at(p).dx, at(p).dy);
        }
      case _Tool.arrow:
        final a = at(m.pts[0]), b = at(m.pts[1]);
        final ang = math.atan2(b.dy - a.dy, b.dx - a.dx);
        final head = math.max(14.0, w * 5);
        path
          ..moveTo(a.dx, a.dy)
          ..lineTo(b.dx, b.dy)
          ..moveTo(b.dx - head * math.cos(ang - .5), b.dy - head * math.sin(ang - .5))
          ..lineTo(b.dx, b.dy)
          ..lineTo(b.dx - head * math.cos(ang + .5), b.dy - head * math.sin(ang + .5));
    }
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    c.drawPath(path, stroke
      ..color = Colors.white.withValues(alpha: .9)
      ..strokeWidth = w + 3);
    c.drawPath(path, stroke
      ..color = m.color
      ..strokeWidth = w);
  }
}

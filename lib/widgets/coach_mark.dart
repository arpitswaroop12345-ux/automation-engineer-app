import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/lang.dart';
import '../theme.dart';

/// A one-time "spotlight" for a new feature: the screen goes dark, only [child] stays lit with a
/// pulsing ring, and a short card explains what to do. Shown once per [id] per install, the
/// first time [child] is fully on screen. Tapping the lit button runs [onTap]; anywhere else closes it.
class CoachMark extends StatefulWidget {
  const CoachMark({super.key, required this.id, required this.title, required this.text, required this.child, this.onTap});
  final String id;
  final String title;
  final String text;
  final Widget child;
  final VoidCallback? onTap;

  /// Coach marks already shown in this run (so two buttons on one page do not both light up).
  static final Set<String> _shown = {};

  /// Off in widget tests, where an overlay would cover the widgets being tapped.
  /// Set true only to take screenshots in a test.
  static bool forceInTests = false;
  static bool get enabled => forceInTests || !WidgetsBinding.instance.runtimeType.toString().contains('Test');

  @override
  State<CoachMark> createState() => _CoachMarkState();
}

class _CoachMarkState extends State<CoachMark> {
  final _key = GlobalKey();
  ScrollPosition? _pos;
  OverlayEntry? _entry;
  bool _armed = false;

  @override
  void initState() {
    super.initState();
    if (!CoachMark.enabled || CoachMark._shown.contains(widget.id)) return;
    _arm();
  }

  Future<void> _arm() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getBool('coach_${widget.id}') ?? false) return;
    } catch (_) {
      return;
    }
    if (!mounted || CoachMark._shown.contains(widget.id)) return;
    _armed = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _pos = Scrollable.maybeOf(context)?.position;
      _pos?.addListener(_check);
      _check();
    });
  }

  Rect? _rect() {
    final box = _key.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.attached || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  void _check() {
    if (!_armed || _entry != null || !mounted || CoachMark._shown.contains(widget.id)) return;
    final r = _rect();
    if (r == null) return;
    final screen = MediaQuery.sizeOf(context);
    // Fully visible, and clear of the top bar and the bottom buttons.
    if (r.top < 120 || r.bottom > screen.height - 140) return;
    if (_pos != null && _pos!.isScrollingNotifier.value) {
      // Wait until the list stops, so the spotlight does not jump.
      Timer(const Duration(milliseconds: 350), _check);
      return;
    }
    _show(r);
  }

  void _show(Rect r) {
    CoachMark._shown.add(widget.id);
    _armed = false;
    _pos?.removeListener(_check);
    SharedPreferences.getInstance().then((p) => p.setBool('coach_${widget.id}', true)).catchError((_) => false);
    _entry = OverlayEntry(builder: (_) => _Spotlight(
          hole: r.inflate(6),
          title: widget.title,
          text: widget.text,
          onClose: _close,
          onTapHole: () {
            _close();
            widget.onTap?.call();
          },
        ));
    Overlay.of(context, rootOverlay: true).insert(_entry!);
  }

  void _close() {
    _entry?.remove();
    _entry = null;
  }

  @override
  void dispose() {
    _pos?.removeListener(_check);
    _close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => KeyedSubtree(key: _key, child: widget.child);
}

class _Spotlight extends StatefulWidget {
  const _Spotlight({required this.hole, required this.title, required this.text, required this.onClose, required this.onTapHole});
  final Rect hole;
  final String title, text;
  final VoidCallback onClose, onTapHole;

  @override
  State<_Spotlight> createState() => _SpotlightState();
}

class _SpotlightState extends State<_Spotlight> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final h = widget.hole;
    final below = h.center.dy < size.height / 2;
    final card = Container(
      width: math.min(size.width - 40, 340),
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: const [
        BoxShadow(color: Color(0x33000000), blurRadius: 24, offset: Offset(0, 8)),
      ]),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(color: AppColors.amberSoft, borderRadius: BorderRadius.circular(20)),
            child: Text(tr('New'), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.amberText)),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(widget.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700))),
        ]),
        const SizedBox(height: 8),
        Text(widget.text, style: const TextStyle(fontSize: 14, height: 1.45, color: AppColors.grey)),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(onPressed: widget.onClose, child: Text(tr('Got it'))),
        ),
      ]),
    );
    return Material(
      type: MaterialType.transparency,
      child: Stack(children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: (d) => h.contains(d.globalPosition) ? widget.onTapHole() : widget.onClose(),
            child: AnimatedBuilder(
              animation: _c,
              builder: (_, __) => CustomPaint(painter: _ScrimPainter(h, _c.value)),
            ),
          ),
        ),
        Positioned(
          left: 20,
          right: 20,
          top: below ? h.bottom + 22 : null,
          bottom: below ? null : size.height - h.top + 22,
          child: Center(child: card),
        ),
      ]),
    );
  }
}

class _ScrimPainter extends CustomPainter {
  _ScrimPainter(this.hole, this.t);
  final Rect hole;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final rr = RRect.fromRectAndRadius(hole, Radius.circular(hole.height / 2));
    final path = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addRRect(rr);
    canvas.drawPath(path, Paint()..color = const Color(0xC0000000));
    // Pulsing ring round the lit button
    final grow = 4 + 8 * t;
    canvas.drawRRect(
      RRect.fromRectAndRadius(hole.inflate(grow), Radius.circular(hole.height / 2 + grow)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = AppColors.amber.withValues(alpha: 1 - t * .7),
    );
  }

  @override
  bool shouldRepaint(_ScrimPainter old) => old.t != t || old.hole != hole;
}

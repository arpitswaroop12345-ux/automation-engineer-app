import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../data/modules.dart';
import '../data/parts.dart';
import '../screens/feedback_screen.dart';
import '../services/feedback_service.dart';
import '../theme.dart';
import '../l10n/lang.dart';

/// The app's navigator, so the floating report button can open screens from above it.
final appNavigatorKey = GlobalKey<NavigatorState>();

/// Keeps [FeedbackService.screen] up to date with the route on top.
class FeedbackRouteObserver extends NavigatorObserver {
  final _stack = <Route<dynamic>>[];

  void _update() {
    final r = _stack.isEmpty ? null : _stack.last;
    if (r == null) return;
    final name = r.settings.name ?? r.runtimeType.toString();
    final arg = r.settings.arguments;
    final extra = switch (arg) {
      LearningModule m => ' · module ${m.id} "${m.title}"',
      Lesson l => ' · lesson ${l.moduleId} "${l.title}"',
      Part p => ' · ${p.id} "${p.name}"',
      PartCategory c => ' · ${c.name}',
      String s => ' · $s',
      _ => '',
    };
    FeedbackService.instance.route = '$name$extra';
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is PageRoute) _stack.add(route);
    _update();
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _stack.remove(route);
    _update();
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _stack.remove(route);
    _update();
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    final i = oldRoute == null ? -1 : _stack.indexOf(oldRoute);
    if (i >= 0 && newRoute is PageRoute) {
      _stack[i] = newRoute;
    } else if (i >= 0) {
      _stack.removeAt(i);
    }
    _update();
  }
}

/// Wraps the whole app: records what is on screen and, for allowed testers, shows a floating
/// bug button that can be dragged to any edge. Tapping it captures the screen and opens the report.
class FeedbackOverlay extends StatefulWidget {
  const FeedbackOverlay({super.key, required this.child});
  final Widget child;

  @override
  State<FeedbackOverlay> createState() => _FeedbackOverlayState();
}

class _FeedbackOverlayState extends State<FeedbackOverlay> {
  final _shotKey = GlobalKey();
  StreamSubscription<bool>? _sub;
  bool _allowed = false;
  bool _open = false;
  bool _busy = false;
  Offset? _pos;

  @override
  void initState() {
    super.initState();
    _sub = FeedbackService.instance.allowed().listen((a) {
      if (mounted) setState(() => _allowed = a);
    }, onError: (Object _) {});
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Future<void> _report() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final boundary = _shotKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;
      final ratio = (MediaQuery.devicePixelRatioOf(context)).clamp(1.0, 2.0);
      final ui.Image image = await boundary.toImage(pixelRatio: ratio);
      final nav = appNavigatorKey.currentState;
      if (nav == null) return;
      // Read the screen name before the report screen itself goes on top.
      final where = FeedbackService.instance.where;
      setState(() => _open = true);
      await nav.push(MaterialPageRoute<void>(
        settings: const RouteSettings(name: 'feedback'),
        builder: (_) => FeedbackScreen(image: image, screen: where),
      ));
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _open = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final pad = MediaQuery.paddingOf(context);
    const d = 48.0;
    final pos = _pos ?? Offset(size.width - d - 8, size.height * .62);
    return Stack(children: [
      RepaintBoundary(key: _shotKey, child: widget.child),
      if (_allowed && !_open)
        Positioned(
          left: pos.dx,
          top: pos.dy,
          child: GestureDetector(
            onPanUpdate: (u) => setState(() {
              final p = (_pos ?? pos) + u.delta;
              _pos = Offset(p.dx.clamp(4, size.width - d - 4), p.dy.clamp(pad.top + 4, size.height - d - pad.bottom - 4));
            }),
            onPanEnd: (_) => setState(() {
              // Snap to the nearer side so it never covers the middle of the screen.
              final p = _pos ?? pos;
              _pos = Offset(p.dx + d / 2 < size.width / 2 ? 8 : size.width - d - 8, p.dy);
            }),
            onTap: _report,
            child: Semantics(
              button: true,
              label: tr('Report a bug or send feedback'),
              child: Container(
                width: d,
                height: d,
                decoration: BoxDecoration(
                  color: AppColors.ink.withValues(alpha: .88),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.amber, width: 2),
                  boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 8, offset: Offset(0, 3))],
                ),
                child: _busy
                    ? const Padding(
                        padding: EdgeInsets.all(13),
                        child: CircularProgressIndicator(strokeWidth: 2.2, color: AppColors.amber),
                      )
                    : const Icon(Icons.bug_report_outlined, color: AppColors.amber, size: 24),
              ),
            ),
          ),
        ),
    ]);
  }
}

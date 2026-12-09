import 'package:material_ui/material_ui.dart';

import 'theme.dart';

/// App name and brand mark. Change [name] here once the final name is chosen.
class AppBrand {
  static const name = 'Automation Engineer';
  static const tagline = 'Learn it. Wire it. Run it.';

  /// Splash and icon tile colour (same as `brand_ink` in android/app/src/main/res/values/colors.xml).
  static const splashInk = Color(0xFF111318);
}

/// Geometry of the "Shift" mark, in logo units: a circle (r = 86) split by a 10-unit gap into a
/// blue and a yellow half; in the logo pose the blue half sits 14 units up and the yellow half
/// 14 units down. Shared by [BrandMark] and the splash animation.
class ShiftGeometry {
  static const r = 86.0;
  static const gap = 10.0;
  static const shift = 14.0;
  static const blue = AppColors.primary;
  static const yellow = AppColors.amber;

  /// One half as a path. [left] picks the blue half; [dy] moves it up (−) or down (+).
  static Path half({required bool left, double dy = 0, Path? holes}) {
    final circle = Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: r));
    final side = Path()..addRect(left ? const Rect.fromLTRB(-130, -130, -gap / 2, 130) : const Rect.fromLTRB(gap / 2, -130, 130, 130));
    var p = Path.combine(PathOperation.intersect, circle, side);
    if (holes != null) p = Path.combine(PathOperation.difference, p, holes);
    return p.shift(Offset(0, dy));
  }
}

/// The brand mark "Shift" on an ink tile. [closed] 0 → 1 slides the halves from level into the
/// logo pose (the login screen animates it once); 1 is the resting logo.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 44, this.closed = 1});
  final double size;

  /// 0 = halves level, 1 = logo pose.
  final double closed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '${AppBrand.name} logo',
      child: SizedBox.square(dimension: size, child: CustomPaint(painter: BrandMarkPainter(closed))),
    );
  }
}

class BrandMarkPainter extends CustomPainter {
  BrandMarkPainter(this.closed, {this.tile = true});
  final double closed;
  final bool tile;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    if (tile) {
      canvas.drawRRect(RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(w * .23)), Paint()..color = AppBrand.splashInk);
    }
    canvas.save();
    canvas.translate(w / 2, size.height / 2);
    canvas.scale(w * .62 / 200); // mark height (2r + 2·shift = 200 units) = 62 % of the tile
    final s = ShiftGeometry.shift * closed.clamp(0.0, 1.0);
    canvas.drawPath(ShiftGeometry.half(left: true, dy: -s), Paint()..color = ShiftGeometry.blue);
    canvas.drawPath(ShiftGeometry.half(left: false, dy: s), Paint()..color = ShiftGeometry.yellow);
    canvas.restore();
  }

  @override
  bool shouldRepaint(BrandMarkPainter old) => old.closed != closed || old.tile != tile;
}

/// Logo + name, for headers.
class BrandLockup extends StatelessWidget {
  const BrandLockup({super.key, this.onDark = false, this.size = 40, this.closed = 1});
  final bool onDark;
  final double size;
  final double closed;

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      BrandMark(size: size, closed: closed),
      const SizedBox(width: 10),
      Flexible(
        child: Text(AppBrand.name,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: onDark ? Colors.white : AppColors.ink, fontSize: size * 0.48, fontWeight: FontWeight.w700)),
      ),
    ]);
  }
}

import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// 44×44 square icon button with a border (back, bookmark, notifications…).
class SquareIconButton extends StatelessWidget {
  const SquareIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    this.onPressed,
    this.background = Colors.white,
    this.foreground = AppColors.ink,
    this.bordered = true,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final Color background;
  final Color foreground;
  final bool bordered;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: background,
        shape: CircleBorder(side: bordered ? const BorderSide(color: AppColors.line) : BorderSide.none),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed ?? () {},
          child: SizedBox(width: 44, height: 44, child: Icon(icon, size: 21, color: foreground, semanticLabel: tooltip)),
        ),
      ),
    );
  }
}

/// Full-width (or hugging) rounded action button.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.background = AppColors.primary,
    this.foreground,
    this.leading,
    this.trailing,
    this.height = 52,
    this.expand = true,
    this.outlined = false,
    this.loading = false,
  });

  /// Shows a spinner and ignores taps while true.
  final bool loading;
  final String label;
  final VoidCallback? onPressed;
  final Color background;

  /// Text and icon colour; by default white on dark backgrounds and ink on light ones.
  final Color? foreground;
  final IconData? leading;
  final IconData? trailing;
  final double height;
  final bool expand;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final disabled = onPressed == null && !loading;
    final auto = this.background.computeLuminance() > .5 ? AppColors.ink : Colors.white;
    final foreground = disabled ? AppColors.placeholder : (this.foreground ?? auto);
    final background = disabled ? AppColors.line : this.background;
    final child = loading
        ? Center(child: SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.4, color: foreground)))
        : Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (leading != null) ...[Icon(leading, size: 20, color: foreground), const SizedBox(width: 8)],
        Flexible(
          child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: TextStyle(color: foreground, fontWeight: FontWeight.w600, fontSize: 15)),
        ),
        if (trailing != null) ...[const SizedBox(width: 8), Icon(trailing, size: 18, color: foreground)],
      ],
    );
    return Material(
      color: background,
      shape: StadiumBorder(side: outlined ? const BorderSide(color: AppColors.line, width: 1.2) : BorderSide.none),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: loading || disabled ? null : onPressed,
        child: SizedBox(
          height: height,
          width: expand ? double.infinity : null,
          child: Padding(padding: const EdgeInsets.symmetric(horizontal: 18), child: child),
        ),
      ),
    );
  }
}

class ProgressBar extends StatelessWidget {
  const ProgressBar({super.key, required this.value, this.track = AppColors.line, this.color = AppColors.primary, this.height = 8});
  final double value;
  final Color track;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: LinearProgressIndicator(value: value, minHeight: height, backgroundColor: track, color: color),
    );
  }
}

/// White rounded card on the grey ground (flat, no shadow, no border unless given), tappable.
class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.onTap, this.padding = const EdgeInsets.all(18), this.radius = 24, this.color = Colors.white, this.borderColor = Colors.transparent});
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;
  final double radius;
  final Color color;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      // Flat on the grey ground: a shadow under every card read as a grey line below it in lists (tester report).
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(radius)),
      child: Material(
        color: color,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: borderColor == Colors.transparent ? BorderSide.none : BorderSide(color: borderColor),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(radius),
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

class IconTile extends StatelessWidget {
  const IconTile({super.key, required this.icon, required this.background, this.color = AppColors.ink, this.size = 40, this.radius = 20});
  final IconData icon;
  final Color background;
  final Color color;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(radius)),
      child: Icon(icon, color: color, size: size * 0.55),
    );
  }
}

/// Placeholder for sections designed later (Calculators, Team, Profile, AI).
class ComingSoon extends StatelessWidget {
  const ComingSoon({super.key, required this.title, required this.icon, required this.text});
  final String title;
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            IconTile(icon: icon, background: AppColors.amberSoft, size: 64, radius: 18),
            const SizedBox(height: 16),
            Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(text, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.grey, height: 1.5)),
          ]),
        ),
      ),
    );
  }
}

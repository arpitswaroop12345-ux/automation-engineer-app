import 'package:material_ui/material_ui.dart';

import '../l10n/lang.dart';
import '../theme.dart';

/// Two-button switch: English | हिंदी. Saves the choice and redraws the app.
class LanguageSwitch extends StatelessWidget {
  const LanguageSwitch({super.key, this.onDark = false});

  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppLang>(
      valueListenable: appLang,
      builder: (context, lang, _) => Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: onDark ? Colors.white.withValues(alpha: .08) : AppColors.ground,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: onDark ? Colors.white24 : AppColors.line),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          for (final l in AppLang.values)
            Semantics(
              button: true,
              selected: l == lang,
              child: GestureDetector(
                onTap: () => setLang(l),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: l == lang ? (onDark ? AppColors.amber : AppColors.primary) : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    l.label,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: l == lang
                          ? (onDark ? AppColors.ink : Colors.white)
                          : (onDark ? Colors.white70 : AppColors.grey),
                    ),
                  ),
                ),
              ),
            ),
        ]),
      ),
    );
  }
}

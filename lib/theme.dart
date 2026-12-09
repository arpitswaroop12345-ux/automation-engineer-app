import 'package:material_ui/material_ui.dart';

/// Brand palette. Electric blue is the main action colour (buttons, selection, highlights);
/// Ink gives structure; Amber is kept for accents (wiring, safety, highlights).
/// Soft tints fill the round icon badges; green and red are kept for right/wrong and faults.
class AppColors {
  static const primary = Color(0xFF2456F5);
  static const primaryDark = Color(0xFF1A3FC4);
  static const primarySoft = Color(0xFFE7EDFF);
  static const sky = Color(0xFF7FA6FF);
  static const ink = Color(0xFF14171C);
  static const ground = Color(0xFFF1F2F6);
  static const line = Color(0xFFE4E6EC);
  static const orangeSoft = Color(0xFFFFEDE2);
  static const orange = Color(0xFFF26B1D);
  static const violetSoft = Color(0xFFEFEAFF);
  static const violet = Color(0xFF6C4CE0);
  static const grey = Color(0xFF5B6168);
  static const placeholder = Color(0xFF8A9097);
  static const amber = Color(0xFFF2A900);
  static const amberDark = Color(0xFFD18F00);
  static const amberSoft = Color(0xFFFFF3CC);
  static const amberText = Color(0xFF6B4A00);
  static const amberLine = Color(0xFFF2D27A);
  static const safetyText = Color(0xFF4A3300);
  static const blue = Color(0xFF1F5FD1);
  static const blueSoft = Color(0xFFE3ECFB);
  static const blueText = Color(0xFF173F8A);
  static const inkSoft = Color(0xFFE8E9E7);
  static const greenSoft = Color(0xFFE6F2EA);
  static const greenText = Color(0xFF1D5B33);
  static const green = Color(0xFF2E7D4A);
  static const redSoft = Color(0xFFFDECEA);
  static const red = Color(0xFFC0392B);
  static const redText = Color(0xFF8A1F14);
  static const panel = Color(0xFF23282E);
  static const panelLine = Color(0xFF343A41);
  static const muted = Color(0xFFC9CDD2);
}

const mono = 'monospace';

/// The app's typeface (bundled in assets/fonts).
const appFont = 'PlusJakartaSans';

/// Plus Jakarta Sans has no Greek letters (Σ σ θ ω μ…) or some math signs: those come from Roboto.
const appFontFallback = ['Roboto', 'sans-serif'];

/// The one shadow used by floating cards and the bottom bar.
const softShadow = [BoxShadow(color: Color(0x141B2440), blurRadius: 28, offset: Offset(0, 10))];

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    fontFamily: appFont,
    fontFamilyFallback: appFontFallback,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      secondary: AppColors.amber,
      surface: AppColors.ground,
    ),
    scaffoldBackgroundColor: AppColors.ground,
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(bodyColor: AppColors.ink, displayColor: AppColors.ink),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.ink,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: const BorderSide(color: AppColors.line)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: const BorderSide(color: AppColors.line)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: const BorderSide(color: AppColors.primary, width: 1.5)),
      hintStyle: const TextStyle(color: AppColors.placeholder),
    ),
  );
}


/// Short words that stay in capitals when a label is put in sentence case.
const _keepCaps = {'PLC', 'VFD', 'AI', 'MCB', 'DOL', 'HMI', 'I/O', 'IO', 'AC', 'DC', 'NO', 'NC', 'SI', 'GD&T', 'ISO', 'IEC', 'EMC', 'RCD', 'ELCB', 'MCCB', 'RTD', 'PID', 'CAD', 'BOM', 'MISUMI'};

/// Small labels above titles are written in normal sentence case, not in shouting capitals:
/// "MECHANICAL · BASICS" → "Mechanical · Basics", "QUESTION 1 OF 2" → "Question 1 of 2".
String sentence(String s) {
  if (s != s.toUpperCase()) return s; // already mixed case, or Hindi
  return s.split(' · ').map((part) {
    var first = true;
    return part.split(' ').map((w) {
      if (w.isEmpty) return w;
      if (_keepCaps.contains(w)) {
        first = false;
        return w;
      }
      final lower = w.toLowerCase();
      if (first && RegExp('[a-z]').hasMatch(lower)) {
        first = false;
        final i = lower.indexOf(RegExp('[a-z]'));
        return lower.substring(0, i) + lower[i].toUpperCase() + lower.substring(i + 1);
      }
      return lower;
    }).join(' ');
  }).join(' · ');
}

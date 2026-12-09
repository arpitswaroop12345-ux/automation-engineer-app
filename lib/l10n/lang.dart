import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'hi.dart';

/// App language. English is the source text; Hindi is simple Hindi with English technical words.
enum AppLang {
  en('English'),
  hi('हिंदी');

  const AppLang(this.label);
  final String label;
}

/// The language now in use. Change it with [setLang].
final appLang = ValueNotifier<AppLang>(AppLang.en);

bool get isHindi => appLang.value == AppLang.hi;

const _prefKey = 'appLang';

/// Reads the saved language. Call once at start-up.
Future<void> loadLang() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    appLang.value = prefs.getString(_prefKey) == 'hi' ? AppLang.hi : AppLang.en;
  } catch (_) {}
}

/// Switches the language, saves it and redraws every screen.
Future<void> setLang(AppLang lang) async {
  if (appLang.value == lang) return;
  appLang.value = lang;
  // Many widgets are const, so a normal rebuild would skip them. Mark every element dirty,
  // the same way hot reload does, so all text is drawn again in the new language.
  final root = WidgetsBinding.instance.rootElement;
  if (root != null) {
    void mark(Element e) {
      e.markNeedsBuild();
      e.visitChildren(mark);
    }

    mark(root);
  }
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, lang.name);
  } catch (_) {}
}

/// Translates a piece of English UI text. Text without a Hindi version stays in English.
String tr(String en) => isHindi ? (hiStrings[en] ?? en) : en;

/// Translates a template with {name} placeholders, then fills them in.
/// `trf('{n} modules done', {'n': 3})`
String trf(String en, Map<String, Object?> args) {
  var s = tr(en);
  args.forEach((k, v) => s = s.replaceAll('{$k}', '$v'));
  return s;
}

/// Learning content from Firestore keeps its Hindi version in a `hi` field with the same shape
/// (only the text). In Hindi, lays that over the English fields; anything missing stays English.
Map<String, dynamic> localized(Map<String, dynamic> m) {
  final hi = m['hi'];
  if (!isHindi || hi is! Map) return m;
  return Map<String, dynamic>.from(overlayText(m, hi) as Map);
}

/// Puts the text of [over] onto [base]: maps by key, lists by position, non-empty strings replace.
Object? overlayText(Object? base, Object? over) {
  if (base is Map && over is Map) {
    return <String, dynamic>{
      for (final e in base.entries) e.key as String: over.containsKey(e.key) ? overlayText(e.value, over[e.key]) : e.value,
    };
  }
  if (base is List && over is List) {
    return [for (var i = 0; i < base.length; i++) i < over.length ? overlayText(base[i], over[i]) : base[i]];
  }
  if (base is String && over is String && over.trim().isNotEmpty) return over;
  return base;
}

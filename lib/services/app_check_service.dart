import 'dart:math';

import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Firebase App Check: proves to Firebase (the AI tutor, later the database) that requests come from
/// the real app.
///
/// - Normal build (Play Store): Play Integrity. Works for installs from Google Play.
/// - Tester build (`flutter build apk --dart-define=TESTER_BUILD=true`) and debug runs: the debug
///   provider with a code made once per phone. The tester copies it from Profile and the admin adds it in
///   Firebase console → App Check → Apps → Android app → ⋮ → Manage debug tokens.
class AppCheckService {
  AppCheckService._();

  static const testerBuild = bool.fromEnvironment('TESTER_BUILD');

  /// True when this build uses debug codes instead of Play Integrity.
  static bool get usesDebugCode => testerBuild || kDebugMode;

  static String? _debugToken;

  /// This phone's debug code (tester builds only), to register in the Firebase console.
  static String? get debugToken => _debugToken;

  static bool _started = false;

  static Future<void> start() async {
    if (_started) return;
    _started = true;
    try {
      if (usesDebugCode) {
        final prefs = await SharedPreferences.getInstance();
        var token = prefs.getString('appCheckDebugToken');
        if (token == null) {
          token = _uuidV4();
          await prefs.setString('appCheckDebugToken', token);
        }
        _debugToken = token;
        await FirebaseAppCheck.instance.activate(providerAndroid: AndroidDebugProvider(debugToken: token));
      } else {
        await FirebaseAppCheck.instance.activate(providerAndroid: const AndroidPlayIntegrityProvider());
      }
      await FirebaseAppCheck.instance.setTokenAutoRefreshEnabled(true);
      // The AI SDK fails the whole question when getting a token throws (code not registered yet, or
      // Play Integrity unavailable on a hand-installed APK). Give it a wrapper that sends no token instead:
      // accepted while App Check is unenforced, blocked once enforced — exactly what enforcement means.
      Firebase.app().registerService<FirebaseAppCheck>(_SafeAppCheck(FirebaseAppCheck.instance));
    } catch (e) {
      // Never block the app: while App Check is unenforced everything still works without it.
      debugPrint('App Check could not start: $e');
    }
  }

  /// Asks Firebase for a token now, to show whether this phone passes App Check.
  static Future<String> check() async {
    try {
      final t = await FirebaseAppCheck.instance.getToken(true);
      return t == null || t.isEmpty ? 'No token' : 'OK — this phone passes App Check';
    } catch (e) {
      final s = e.toString();
      if (usesDebugCode && (s.contains('403') || s.contains('debug') || s.contains('App attestation failed'))) {
        return 'Not allowed yet — the admin must add this code in Firebase';
      }
      return 'Failed: ${s.length > 160 ? s.substring(0, 160) : s}';
    }
  }

  static String _uuidV4() {
    final r = Random.secure();
    final b = List<int>.generate(16, (_) => r.nextInt(256));
    b[6] = (b[6] & 0x0f) | 0x40;
    b[8] = (b[8] & 0x3f) | 0x80;
    final h = b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();
    return '${h.substring(0, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}-${h.substring(16, 20)}-${h.substring(20)}';
  }
}

/// Same as [FirebaseAppCheck], but a failed token request gives "no token" instead of an error.
class _SafeAppCheck implements FirebaseAppCheck {
  _SafeAppCheck(this._real);
  final FirebaseAppCheck _real;

  @override
  Future<String?> getToken([bool? forceRefresh]) async {
    try {
      return await _real.getToken(forceRefresh);
    } catch (e) {
      debugPrint('App Check token unavailable: $e');
      return null;
    }
  }

  @override
  Future<String> getLimitedUseToken() async {
    try {
      return await _real.getLimitedUseToken();
    } catch (e) {
      debugPrint('App Check limited-use token unavailable: $e');
      return '';
    }
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

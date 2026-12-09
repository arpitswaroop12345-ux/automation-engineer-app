import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../main.dart';
import '../services/auth_service.dart';
import '../brand.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../l10n/lang.dart';
import '../widgets/language_switch.dart';
import 'home_screen.dart' show TwoTone;

/// 1 · Sign in with Google (Firebase Authentication). Phone OTP returns later (otp_screen.dart is kept).
/// Only in widget tests (no Firebase) does the button go straight to Home.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _googleBusy = false;

  void _demoEnter() => Navigator.pushReplacementNamed(context, Routes.app);

  void _toast(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  Future<void> _google() async {
    if (!AuthService.firebaseReady) return _demoEnter();
    setState(() => _googleBusy = true);
    try {
      await AuthService.signInWithGoogle(); // AuthGate switches to Home on success
    } catch (e) {
      if (mounted) _toast(AuthFailure.from(e).message);
    } finally {
      if (mounted) setState(() => _googleBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const terminals = [
      ('L1', Color(0x33FFFFFF), Colors.white),
      ('L2', Color(0x33FFFFFF), Colors.white),
      ('L3', Color(0x33FFFFFF), Colors.white),
      ('K1', AppColors.amber, AppColors.ink),
      ('F2', Color(0x33FFFFFF), Colors.white),
      ('M1', Colors.white, AppColors.primary),
    ];
    return Scaffold(
      backgroundColor: Colors.white,
      body: LayoutBuilder(
        builder: (context, c) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: c.maxHeight),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              // Hero: blue panel with the brand, a row of panel terminals and a large faint watermark.
              Container(
                height: math.max(300.0, c.maxHeight * .44),
                clipBehavior: Clip.antiAlias,
                decoration: const BoxDecoration(
                  borderRadius: BorderRadius.vertical(bottom: Radius.circular(36)),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.primaryDark, AppColors.primary, AppColors.sky],
                    stops: [0, .6, 1],
                  ),
                ),
                child: Stack(children: [
                  Positioned(
                    left: -6,
                    top: 120,
                    child: ExcludeSemantics(
                      child: Text('AUTO\nMATE',
                          style: TextStyle(fontSize: 96, height: .95, fontWeight: FontWeight.w900, letterSpacing: -3, color: Colors.white.withValues(alpha: .08))),
                    ),
                  ),
                  SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Align(alignment: Alignment.centerRight, child: LanguageSwitch(onDark: true)),
                        const SizedBox(height: 16),
                        // The contact closes once on start: the brand "switching on".
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: 1),
                          duration: const Duration(milliseconds: 1100),
                          curve: const Interval(0.45, 1, curve: Curves.easeInCubic),
                          builder: (context, t, _) => BrandLockup(onDark: true, size: 44, closed: t),
                        ),
                        const Spacer(),
                        ExcludeSemantics(
                          child: Row(children: [
                            for (final (i, t) in terminals.indexed) ...[
                              if (i > 0) const SizedBox(width: 6),
                              Expanded(
                                child: Container(
                                  height: 64,
                                  padding: const EdgeInsets.all(7),
                                  alignment: Alignment.bottomLeft,
                                  decoration: BoxDecoration(color: t.$2, borderRadius: BorderRadius.circular(14)),
                                  child: Text(t.$1, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: t.$3)),
                                ),
                              ),
                            ],
                          ]),
                        ),
                      ]),
                    ),
                  ),
                ]),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    TwoTone(tr('Learn smarter,'), tr('work better.'), size: 32),
                    const SizedBox(height: 12),
                    Text(
                      tr('Built for industrial automation engineers: electrical and mechanical lessons, field calculators and a shared workspace, with an AI tutor on every screen.'),
                      style: const TextStyle(color: AppColors.grey, fontSize: 14.5, height: 1.5),
                    ),
                    const SizedBox(height: 26),
                    AppButton(label: tr('Continue with Google'), leading: Icons.mail_outline, height: 56, loading: _googleBusy, onPressed: _google),
                    const SizedBox(height: 10),
                    Text(tr('Phone number sign-in is coming soon.'),
                        textAlign: TextAlign.center, style: const TextStyle(color: AppColors.grey, fontSize: 12)),
                    const SizedBox(height: 8),
                    Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.center, children: [
                      TextButton(onPressed: () {}, child: Text(tr('Join a team with invite code'), style: const TextStyle(color: AppColors.primary))),
                      Text(tr('Terms · Privacy'), style: const TextStyle(color: AppColors.grey, fontSize: 13)),
                    ]),
                  ]),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

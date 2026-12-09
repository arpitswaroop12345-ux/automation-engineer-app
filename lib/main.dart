import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import 'firebase_options.dart';
import 'screens/ai_tutor_screen.dart';
import 'screens/app_shell.dart';
import 'screens/lesson_screen.dart';
import 'screens/login_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/pro_screen.dart';
import 'services/app_check_service.dart';
import 'services/app_data.dart';
import 'services/auth_service.dart';
import 'theme.dart';
import 'widgets/feedback_overlay.dart';
import 'widgets/splash_animation.dart';
import 'l10n/lang.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const StartupGate());
}

/// Connects to Firebase before anything else. The app cannot be used without
/// signing in, so if Firebase cannot start we show a retry screen instead.
class StartupGate extends StatefulWidget {
  const StartupGate({super.key});

  @override
  State<StartupGate> createState() => _StartupGateState();
}

class _StartupGateState extends State<StartupGate> {
  late Future<void> _init = _connect();

  /// The opening animation plays while Firebase connects; the app opens when both are done.
  bool _splashDone = false;

  Future<void> _connect() async {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    }
    await AppCheckService.start();
    await loadLang();
    AuthService.firebaseReady = true;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _init,
      builder: (context, snap) {
        final ready = snap.connectionState == ConnectionState.done;
        final Widget child;
        if (!_splashDone || (!ready && !snap.hasError)) {
          child = MaterialApp(
            key: const ValueKey('splash'),
            debugShowCheckedModeBanner: false,
            theme: buildTheme(),
            home: SplashAnimation(waiting: _splashDone, onDone: () => setState(() => _splashDone = true)),
          );
        } else if (!snap.hasError) {
          child = const AutomationApp(key: ValueKey('app'));
        } else {
          child = _offline();
        }
        return Directionality(
          textDirection: TextDirection.ltr,
          child: AnimatedSwitcher(duration: const Duration(milliseconds: 350), child: child),
        );
      },
    );
  }

  Widget _offline() {
    return MaterialApp(
      key: const ValueKey('offline'),
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off, size: 48, color: AppColors.grey),
                const SizedBox(height: 16),
                Text(tr('Could not connect'), style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text(tr('Check your internet connection and try again.'), textAlign: TextAlign.center),
                const SizedBox(height: 20),
                FilledButton(onPressed: () => setState(() => _init = _connect()), child: Text(tr('Try again'))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class Routes {
  static const login = '/';
  static const app = '/app';
  static const lesson = '/lesson';
  static const pro = '/pro';
  static const ai = '/ai';
}

class AutomationApp extends StatelessWidget {
  const AutomationApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Automation Engineer',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      initialRoute: Routes.login,
      navigatorKey: appNavigatorKey,
      navigatorObservers: [FeedbackRouteObserver()],
      builder: (context, child) => AppDataScope(child: FeedbackOverlay(child: child!)),
      routes: {
        Routes.login: (_) => const AuthGate(),
        Routes.app: (_) => const AppShell(),
        Routes.lesson: (_) => const LessonScreen(),
        Routes.pro: (_) => const ProScreen(),
        Routes.ai: (_) => const AiTutorScreen(),
      },
    );
  }
}

/// After sign-in: asks the learner questions once (new and existing users), then shows the app.
class ProfileGate extends StatelessWidget {
  const ProfileGate({super.key});

  @override
  Widget build(BuildContext context) {
    final p = AppData.of(context).progress;
    if (!p.loaded) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    // The Firestore listener switches to the app as soon as the answers are saved.
    // The admin account is never asked.
    if (p.profile == null && !AuthService.isAdmin) return const OnboardingScreen(onDone: _noop);
    return const AppShell();
  }

  static void _noop() {}
}

/// Signing in is required: shows the app only for a signed-in Firebase user.
/// (Without Firebase — only in widget tests — the login buttons enter directly.)
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  // Made once: a new stream on every rebuild (e.g. a language change) would restart the app at Home.
  late final Stream<User?>? _changes = AuthService.firebaseReady ? AuthService.authChanges() : null;

  @override
  Widget build(BuildContext context) {
    final changes = _changes;
    if (changes == null) return const LoginScreen();
    return StreamBuilder<User?>(
      stream: changes,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        return snap.data == null ? const LoginScreen() : const ProfileGate();
      },
    );
  }
}

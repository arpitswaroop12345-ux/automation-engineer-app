import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../data/modules.dart';
import '../data/parts.dart';
import '../data/bundled.dart';
import '../l10n/lang.dart';
import 'auth_service.dart';
import 'content_service.dart';

/// Keeps the module list and the signed-in user's progress live for every screen.
/// Sits above the navigator (MaterialApp.builder), so pushed screens see it too.
class AppDataScope extends StatefulWidget {
  const AppDataScope({super.key, required this.child});
  final Widget child;

  @override
  State<AppDataScope> createState() => _AppDataScopeState();
}

class _AppDataScopeState extends State<AppDataScope> {
  StreamSubscription<User?>? _auth;
  StreamSubscription<List<LearningModule>>? _modulesSub;
  StreamSubscription<UserProgress>? _progressSub;
  StreamSubscription<List<Part>>? _partsSub;

  List<LearningModule> _modules = const [];
  UserProgress _progress = const UserProgress();
  List<Part> _parts = const [];
  bool _loading = true;
  String? _error;

  ContentService get _content => ContentService.instance;

  @override
  void initState() {
    super.initState();
    appLang.addListener(_onLang);
    if (AuthService.firebaseReady) {
      _auth = AuthService.authChanges().listen((user) {
        if (user == null) {
          _stop();
          setState(() {
            _modules = const [];
            _progress = const UserProgress();
            _loading = true;
          });
        } else {
          _content.ensureUserDoc().catchError((Object e) => debugPrint('User profile not saved: $e'));
          _start();
        }
      });
    } else {
      _start();
    }
  }

  void _start() {
    _stop();
    _modulesSub = _content.modules().listen(
      (m) => setState(() {
        _modules = m;
        _loading = false;
        _error = null;
      }),
      onError: (Object e) => setState(() {
        _loading = false;
        _error = 'Could not load lessons. Check your internet connection.';
        debugPrint('modules: $e');
      }),
    );
    _partsSub = _content.parts().listen(
      (p) => setState(() => _parts = p),
      onError: (Object e) {
        debugPrint('parts: $e');
        setState(() => _parts = bundledParts);
      },
    );
    _progressSub = _content.progress().listen(
      (p) => setState(() => _progress = p),
      onError: (Object e) {
        debugPrint('progress: $e');
        // Could not read the profile (offline): let the learner in rather than block on the questions.
        if (!_progress.loaded) setState(() => _progress = const UserProgress(loaded: true, profile: {}));
      },
    );
  }

  /// Courses and parts are read in the chosen language, so read them again when it changes.
  void _onLang() {
    if (_modulesSub != null) _start();
  }

  void _stop() {
    _modulesSub?.cancel();
    _progressSub?.cancel();
    _partsSub?.cancel();
    _modulesSub = _progressSub = _partsSub = null;
  }

  @override
  void dispose() {
    appLang.removeListener(_onLang);
    _auth?.cancel();
    _stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppData(
        modules: _modules,
        progress: _progress,
        parts: _parts,
        loading: _loading,
        error: _error,
        child: widget.child,
      );
}

class AppData extends InheritedWidget {
  const AppData({
    super.key,
    required this.modules,
    required this.progress,
    this.parts = const [],
    required this.loading,
    required this.error,
    required super.child,
  });

  final List<LearningModule> modules;
  final UserProgress progress;
  final List<Part> parts;
  final bool loading;
  final String? error;

  static AppData of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<AppData>()!;

  ModuleStatus statusOf(LearningModule m) => progress.statusOf(m, modules);

  int get doneCount => modules.where((m) => progress.completed.contains(m.id)).length;

  List<LearningModule> modulesOf(String track) => modules.where((m) => m.track == track).toList();

  int doneIn(String track) => modulesOf(track).where((m) => progress.completed.contains(m.id)).length;

  /// The module to continue with: the next one in the most recently started course,
  /// else the first course's first module. Null when everything available is done.
  LearningModule? get current {
    final next = modules.where((m) => statusOf(m) == ModuleStatus.inProgress).toList();
    if (next.isEmpty) return null;
    final started = next.where((m) => doneIn(m.track) > 0).toList();
    return (started.isNotEmpty ? started : next).first;
  }

  @override
  bool updateShouldNotify(AppData old) =>
      old.modules != modules || old.parts != parts || old.progress != progress || old.loading != loading || old.error != error;
}

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../data/bundled.dart';
import '../data/modules.dart';
import '../data/parts.dart';
import '../data/tracks.dart';
import 'auth_service.dart';

/// Where learning content and the user's progress come from.
/// The real app uses Firestore; widget tests use the built-in seed content.
abstract class ContentService {
  static ContentService? _instance;

  static ContentService get instance =>
      _instance ??= AuthService.firebaseReady ? FirestoreContentService() : LocalContentService();

  /// For tests.
  static set instance(ContentService s) => _instance = s;

  Stream<List<LearningModule>> modules();
  Future<Lesson?> lesson(String moduleId);

  /// Every lesson, for search.
  Future<List<Lesson>> allLessons();
  Stream<UserProgress> progress();

  /// Standard parts library. Falls back to the built-in parts until the admin uploads them.
  Stream<List<Part>> parts();
  Future<void> markComplete(String moduleId);

  /// Saves the answers to the sign-up questions in `users/{uid}.profile`.
  Future<void> saveProfile(Map<String, Object> answers);

  /// Creates or refreshes `users/{uid}` after sign-in.
  Future<void> ensureUserDoc();

  /// Admin only: writes the built-in seed content to the database. Returns the number of documents written.
  Future<int> uploadSeedContent();
}

class FirestoreContentService implements ContentService {
  final _db = FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>>? get _userDoc {
    final uid = AuthService.currentUser?.uid;
    return uid == null ? null : _db.collection('users').doc(uid);
  }

  @override
  Stream<List<LearningModule>> modules() => _db.collection('modules').snapshots().map((s) {
        final online = [for (final d in s.docs) LearningModule.fromMap(d.id, d.data())];
        return sortModules(mergeById(online, bundledModules, (m) => m.id));
      });

  @override
  Stream<List<Part>> parts() => _db.collection('parts').snapshots().map((s) {
        final online = [for (final d in s.docs) Part.fromMap(d.id, d.data())];
        return mergeById(online, bundledParts, (p) => p.id)..sort((a, b) => a.order.compareTo(b.order));
      });

  @override
  Future<Lesson?> lesson(String moduleId) async {
    final d = await _db.collection('lessons').doc(moduleId).get();
    if (d.exists) return Lesson.fromMap(d.data()!);
    // Not uploaded yet: use the built-in copy (admin and debug builds only).
    return bundledLessons.where((l) => l.moduleId == moduleId).firstOrNull;
  }

  @override
  Future<List<Lesson>> allLessons() async {
    final s = await _db.collection('lessons').get();
    final online = [for (final d in s.docs) Lesson.fromMap(d.data())];
    return mergeById(online, bundledLessons, (l) => l.moduleId);
  }

  @override
  Stream<UserProgress> progress() {
    final doc = _userDoc;
    if (doc == null) return Stream.value(const UserProgress());
    return doc.snapshots().map((s) {
      final m = s.data() ?? const {};
      return UserProgress(
        completed: Set<String>.from(m['completed'] as List? ?? const []),
        plan: m['plan'] as String? ?? 'free',
        name: m['name'] as String?,
        profile: m['profile'] is Map ? Map<String, dynamic>.from(m['profile'] as Map) : null,
        loaded: true,
        activity: {
          if (m['activity'] is Map)
            for (final e in (m['activity'] as Map).entries)
              if (e.value is num) e.key.toString(): (e.value as num).toInt(),
        },
      );
    });
  }

  @override
  Future<void> saveProfile(Map<String, Object> answers) async {
    await _userDoc?.set({
      'profile': {...answers, 'answeredAt': FieldValue.serverTimestamp(), 'version': 1},
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  Future<void> markComplete(String moduleId) async {
    await _userDoc?.set({
      'completed': FieldValue.arrayUnion([moduleId]),
      'activity': {UserProgress.dayKey(DateTime.now()): FieldValue.increment(1)},
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  Future<void> ensureUserDoc() async {
    final doc = _userDoc;
    final u = AuthService.currentUser;
    if (doc == null || u == null) return;
    final profile = {
      'name': u.displayName,
      'email': u.email,
      'phone': u.phoneNumber,
      'photoUrl': u.photoURL,
      'lastSeen': FieldValue.serverTimestamp(),
    };
    final snap = await doc.get();
    if (snap.exists) {
      await doc.update(profile);
    } else {
      await doc.set({...profile, 'plan': 'free', 'completed': <String>[], 'createdAt': FieldValue.serverTimestamp()});
    }
  }

  @override
  Future<int> uploadSeedContent() async {
    final batch = _db.batch();
    for (final m in bundledModules) {
      batch.set(_db.collection('modules').doc(m.id), {...m.toMap(), 'updatedAt': FieldValue.serverTimestamp()}, SetOptions(merge: true));
    }
    // Pro lessons stay off the server until paid plans exist: any signed-in user can read the lessons collection.
    final pro = {for (final m in bundledModules) if (m.tier == Tier.pro) m.id};
    final lessons = bundledLessons.where((l) => !pro.contains(l.moduleId)).toList();
    for (final l in lessons) {
      batch.set(_db.collection('lessons').doc(l.moduleId), {...l.toMap(), 'updatedAt': FieldValue.serverTimestamp()}, SetOptions(merge: true));
    }
    for (final p in bundledParts) {
      batch.set(_db.collection('parts').doc(p.id), {...p.toMap(), 'updatedAt': FieldValue.serverTimestamp()}, SetOptions(merge: true));
    }
    await batch.commit();
    return bundledModules.length + lessons.length + bundledParts.length;
  }
}

/// Online items win; built-in items fill in anything not uploaded yet.
List<T> mergeById<T>(List<T> online, List<T> builtIn, String Function(T) id) {
  final ids = {for (final x in online) id(x)};
  return [...online, ...builtIn.where((x) => !ids.contains(id(x)))];
}

/// Courses in the order of [tracks], then by module number.
List<LearningModule> sortModules(List<LearningModule> list) {
  int t(LearningModule m) {
    final i = tracks.indexWhere((x) => x.id == m.track);
    return i < 0 ? 99 : i;
  }

  return [...list]..sort((a, b) => t(a) != t(b) ? t(a).compareTo(t(b)) : a.number.compareTo(b.number));
}

/// In-memory content for tests (no Firebase).
class LocalContentService implements ContentService {
  LocalContentService({Set<String> completed = const {}}) : _completed = {...completed};

  final Set<String> _completed;
  final _activity = <String, int>{};
  final _changes = StreamController<UserProgress>.broadcast();

  Map<String, dynamic>? _profile = const {'who': 'student'};

  UserProgress get _now => UserProgress(completed: {..._completed}, profile: _profile, loaded: true, activity: {..._activity});

  @override
  Future<void> saveProfile(Map<String, Object> answers) async {
    _profile = answers;
    _changes.add(_now);
  }

  @override
  Stream<List<LearningModule>> modules() => Stream.value(bundledModules);

  @override
  Stream<List<Part>> parts() => Stream.value(bundledParts);

  @override
  Future<Lesson?> lesson(String moduleId) async => bundledLessons.where((l) => l.moduleId == moduleId).firstOrNull;

  @override
  Future<List<Lesson>> allLessons() async => bundledLessons;

  @override
  Stream<UserProgress> progress() async* {
    yield _now;
    yield* _changes.stream;
  }

  @override
  Future<void> markComplete(String moduleId) async {
    if (_completed.add(moduleId)) {
      final k = UserProgress.dayKey(DateTime.now());
      _activity[k] = (_activity[k] ?? 0) + 1;
    }
    _changes.add(_now);
  }

  @override
  Future<void> ensureUserDoc() async {}

  @override
  Future<int> uploadSeedContent() async => 0;
}

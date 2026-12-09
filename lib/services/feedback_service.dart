import 'dart:async';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import 'auth_service.dart';

/// Kinds of report a tester can send.
enum FeedbackType {
  bug('bug', 'Bug', Icons.bug_report_outlined),
  wrongInfo('wrong-info', 'Wrong information', Icons.report_gmailerrorred_outlined),
  suggestion('suggestion', 'Suggestion', Icons.lightbulb_outline);

  const FeedbackType(this.id, this.label, this.icon);
  final String id;
  final String label;
  final IconData icon;

  static FeedbackType of(String? id) => values.firstWhere((t) => t.id == id, orElse: () => bug);
}

/// Review state the admin sets on a report.
enum FeedbackStatus {
  fresh('new', 'New'),
  checking('checking', 'Checking'),
  fixed('fixed', 'Fixed'),
  notABug('not-a-bug', 'Not a problem');

  const FeedbackStatus(this.id, this.label);
  final String id;
  final String label;

  static FeedbackStatus of(String? id) => values.firstWhere((s) => s.id == id, orElse: () => fresh);
}

class FeedbackReport {
  FeedbackReport({
    required this.id,
    required this.type,
    required this.status,
    required this.text,
    required this.email,
    required this.screen,
    required this.device,
    required this.shot,
    required this.createdAt,
    required this.adminNote,
  });

  final String id;
  final FeedbackType type;
  final FeedbackStatus status;
  final String text;
  final String email;
  final String screen;
  final String device;
  final Uint8List? shot;
  final DateTime? createdAt;
  final String adminNote;

  factory FeedbackReport.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? const {};
    final shot = m['shot'];
    return FeedbackReport(
      id: d.id,
      type: FeedbackType.of(m['type'] as String?),
      status: FeedbackStatus.of(m['status'] as String?),
      text: m['text'] as String? ?? '',
      email: m['email'] as String? ?? '',
      screen: m['screen'] as String? ?? '',
      device: m['device'] as String? ?? '',
      shot: shot is Blob ? shot.bytes : null,
      createdAt: (m['createdAt'] as Timestamp?)?.toDate(),
      adminNote: m['adminNote'] as String? ?? '',
    );
  }
}

/// Bug reports and feedback from allowed testers, saved in Firestore.
///
/// - `config/feedback` holds `testers`: the e-mails allowed to see the report button (the admin always can).
/// - `feedback/{id}` holds each report, with the marked-up screenshot as PNG bytes.
class FeedbackService {
  FeedbackService._();
  static final instance = FeedbackService._();

  /// Where the user is in the app, for the report. Kept up to date by the app.
  String route = '';

  /// The bottom tab open in the main shell (Home, Learn…).
  String tab = 'Home';

  String get where => route == '/' || route == '/app' || route.isEmpty ? 'tab $tab' : (route.startsWith('/') ? route : '$route (tab $tab)');

  FirebaseFirestore get _db => FirebaseFirestore.instance;
  DocumentReference<Map<String, dynamic>> get _config => _db.collection('config').doc('feedback');

  /// True while the signed-in user may send reports.
  Stream<bool> allowed() {
    if (!AuthService.firebaseReady) return Stream.value(false);
    return AuthService.authChanges().asyncExpand((User? u) {
      if (u == null) return Stream.value(false);
      if (AuthService.isAdmin) return Stream.value(true);
      final email = (u.email ?? '').toLowerCase();
      if (email.isEmpty) return Stream.value(false);
      return _config.snapshots().map((s) => testersOf(s.data()).contains(email)).handleError((Object _) => false);
    });
  }

  static List<String> testersOf(Map<String, dynamic>? m) =>
      [for (final e in (m?['testers'] as List? ?? const [])) (e as String).toLowerCase()];

  Stream<List<String>> testers() => _config.snapshots().map((s) => testersOf(s.data())..sort());

  /// Admin: everyone who has signed in to the app (from `users/{uid}`), most recently active first,
  /// so a tester can be picked from a list instead of typing the e-mail.
  Stream<List<AppUser>> appUsers() => _db.collection('users').limit(1000).snapshots().map((q) {
        final list = [
          for (final d in q.docs)
            if ((d.data()['email'] as String? ?? '').isNotEmpty)
              AppUser(
                email: (d.data()['email'] as String).toLowerCase(),
                name: d.data()['name'] as String? ?? '',
                lastSeen: (d.data()['lastSeen'] as Timestamp?)?.toDate(),
              ),
        ];
        list.sort((a, b) => (b.lastSeen ?? DateTime(2000)).compareTo(a.lastSeen ?? DateTime(2000)));
        return list;
      });

  Future<void> addTester(String email) =>
      _config.set({'testers': FieldValue.arrayUnion([email.trim().toLowerCase()])}, SetOptions(merge: true));

  Future<void> removeTester(String email) =>
      _config.set({'testers': FieldValue.arrayRemove([email])}, SetOptions(merge: true));

  Future<void> submit({
    required FeedbackType type,
    required String text,
    required Uint8List png,
    required String screen,
    required String device,
  }) async {
    final u = FirebaseAuth.instance.currentUser!;
    await _db.collection('feedback').add({
      'uid': u.uid,
      'email': u.email ?? '',
      'name': u.displayName ?? '',
      'type': type.id,
      'text': text,
      'screen': screen,
      'device': device,
      'shot': Blob(png),
      'status': FeedbackStatus.fresh.id,
      'adminNote': '',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<FeedbackReport>> reports() => _db
      .collection('feedback')
      .orderBy('createdAt', descending: true)
      .limit(200)
      .snapshots()
      .map((s) => [for (final d in s.docs) FeedbackReport.fromDoc(d)]);

  Future<void> setStatus(String id, FeedbackStatus status, {String? note}) => _db.collection('feedback').doc(id).update({
        'status': status.id,
        'adminNote': ?note,
        'reviewedAt': FieldValue.serverTimestamp(),
      });

  Future<void> delete(String id) => _db.collection('feedback').doc(id).delete();
}

/// One signed-in user of the app, as the admin sees it in the tester list.
class AppUser {
  const AppUser({required this.email, required this.name, this.lastSeen});
  final String email;
  final String name;
  final DateTime? lastSeen;

  bool matches(String q) => q.isEmpty || email.contains(q) || name.toLowerCase().contains(q);
}

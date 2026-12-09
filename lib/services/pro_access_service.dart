import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'auth_service.dart';

/// State of a request for Pro access.
enum ProRequestStatus {
  pending('pending'),
  approved('approved'),
  rejected('rejected');

  const ProRequestStatus(this.id);
  final String id;

  static ProRequestStatus of(String? id) => values.firstWhere((s) => s.id == id, orElse: () => pending);
}

/// One user's request for Pro access, stored at `proRequests/{uid}`.
class ProRequest {
  const ProRequest({
    required this.uid,
    required this.email,
    required this.name,
    required this.note,
    required this.status,
    this.createdAt,
  });

  final String uid;
  final String email;
  final String name;
  final String note;
  final ProRequestStatus status;
  final DateTime? createdAt;

  factory ProRequest.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? const {};
    return ProRequest(
      uid: d.id,
      email: m['email'] as String? ?? '',
      name: m['name'] as String? ?? '',
      note: m['note'] as String? ?? '',
      status: ProRequestStatus.of(m['status'] as String?),
      createdAt: (m['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}

/// Testers ask for Pro from the Pro page; the admin approves or rejects from Profile.
///
/// Approving sets `users/{uid}.plan` to `pro`, which unlocks the Pro modules at once
/// (the app listens to the user document).
class ProAccessService {
  ProAccessService._();
  static final instance = ProAccessService._();

  FirebaseFirestore get _db => FirebaseFirestore.instance;
  CollectionReference<Map<String, dynamic>> get _requests => _db.collection('proRequests');

  /// The signed-in user's own request, or null if they have not asked yet.
  Stream<ProRequest?> mine() {
    if (!AuthService.firebaseReady) return Stream.value(null);
    return AuthService.authChanges().asyncExpand((User? u) {
      if (u == null) return Stream.value(null);
      return _requests.doc(u.uid).snapshots().map((d) => d.exists ? ProRequest.fromDoc(d) : null);
    });
  }

  /// Sends (or re-sends, after a rejection) a request for Pro access.
  Future<void> ask(String note) async {
    final u = FirebaseAuth.instance.currentUser!;
    await _requests.doc(u.uid).set({
      'uid': u.uid,
      'email': u.email ?? '',
      'name': u.displayName ?? '',
      'note': note.trim(),
      'status': ProRequestStatus.pending.id,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Admin: all requests, newest first.
  Stream<List<ProRequest>> all() => _requests
      .orderBy('createdAt', descending: true)
      .limit(300)
      .snapshots()
      .map((s) => [for (final d in s.docs) ProRequest.fromDoc(d)]);

  /// Admin: give Pro and mark the request approved.
  Future<void> approve(String uid) {
    final b = _db.batch();
    b.update(_db.collection('users').doc(uid), {'plan': 'pro'});
    b.update(_requests.doc(uid), {'status': ProRequestStatus.approved.id, 'reviewedAt': FieldValue.serverTimestamp()});
    return b.commit();
  }

  /// Admin: refuse the request, or take Pro away again after approving it.
  Future<void> reject(String uid) {
    final b = _db.batch();
    b.update(_db.collection('users').doc(uid), {'plan': 'free'});
    b.update(_requests.doc(uid), {'status': ProRequestStatus.rejected.id, 'reviewedAt': FieldValue.serverTimestamp()});
    return b.commit();
  }
}

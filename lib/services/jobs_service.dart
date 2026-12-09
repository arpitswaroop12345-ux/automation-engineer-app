import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';

import 'auth_service.dart';
import 'prep_service.dart';

/// One job post found on a job site. We do not recruit: we only show the post and its link,
/// and the learner applies on the site where it was posted.
class Job {
  const Job({
    required this.id,
    required this.title,
    required this.company,
    required this.location,
    required this.url,
    this.category = 'Automation',
    this.expMin = 0,
    this.expMax = 0,
    this.skills = const [],
    this.software = const [],
    this.source = '',
    this.postedOn = '',
    this.addedAt,
    this.prep = const CompanyPrep(),
  });

  final String id;
  final String title;
  final String company;
  final String location;

  /// Link to the original post (LinkedIn, Naukri, …).
  final String url;

  /// One of [Job.categories].
  final String category;

  /// Experience asked for, in years (expMax 0 = no upper limit given).
  final int expMin;
  final int expMax;
  final List<String> skills;
  final List<String> software;

  /// Where it was posted: LinkedIn, Naukri, company site…
  final String source;

  /// Date shown on the post, as written there (e.g. "2026-12-07").
  final String postedOn;
  final DateTime? addedAt;

  /// What we found about the company for "Prepare for this job" (may be empty).
  final CompanyPrep prep;

  static const categories = [
    'Automation',
    'SPM',
    'Design',
    'Production',
    'Electrical',
  ];

  String get experience => expMax > expMin
      ? '$expMin–$expMax yrs'
      : expMin == 0
      ? 'Fresher'
      : '$expMin+ yrs';

  Map<String, dynamic> toMap() => {
    'title': title,
    'company': company,
    'location': location,
    'url': url,
    'category': category,
    'expMin': expMin,
    'expMax': expMax,
    'skills': skills,
    'software': software,
    'source': source,
    'postedOn': postedOn,
  };

  factory Job.fromDoc(String id, Map<String, dynamic> m) => Job(
    id: id,
    title: m['title'] as String? ?? '',
    company: m['company'] as String? ?? '',
    location: m['location'] as String? ?? '',
    url: m['url'] as String? ?? '',
    category: m['category'] as String? ?? 'Automation',
    expMin: (m['expMin'] as num?)?.toInt() ?? 0,
    expMax: (m['expMax'] as num?)?.toInt() ?? 0,
    skills: List<String>.from(m['skills'] as List? ?? const []),
    software: List<String>.from(m['software'] as List? ?? const []),
    source: m['source'] as String? ?? '',
    postedOn: m['postedOn'] as String? ?? '',
    addedAt: (m['addedAt'] as Timestamp?)?.toDate(),
    prep: CompanyPrep.fromMap(m['prep'] is Map ? Map<String, dynamic>.from(m['prep'] as Map) : null),
  );

  /// True if this job fits a learner with [years] of experience.
  bool fitsExperience(int years) =>
      years >= expMin - 1 && (expMax == 0 || years <= expMax + 1);
}

class JobsService {
  JobsService._();
  static CollectionReference<Map<String, dynamic>> get _col =>
      FirebaseFirestore.instance.collection('jobs');
  static const _links = MethodChannel('automation_app/links');

  /// Newest post first (by the date the job was posted on the site; jobs whose post date
  /// is unknown use the day they were added). The 300 most recently added are loaded.
  static Stream<List<Job>> jobs() => !AuthService.firebaseReady
      ? Stream.error('offline')
      : _col
            .orderBy('addedAt', descending: true)
            .limit(300)
            .snapshots()
            .map((q) => sortByPosted([for (final d in q.docs) Job.fromDoc(d.id, d.data())]));

  /// Sorts newest post first; ties keep the most recently added first.
  static List<Job> sortByPosted(List<Job> jobs) {
    DateTime day(Job j) {
      final p = DateTime.tryParse(j.postedOn.trim());
      final a = j.addedAt;
      return p ?? (a == null ? DateTime(2000) : DateTime(a.year, a.month, a.day));
    }

    final added = {for (var i = 0; i < jobs.length; i++) jobs[i]: i};
    return [...jobs]..sort((a, b) {
        final c = day(b).compareTo(day(a));
        return c != 0 ? c : added[a]!.compareTo(added[b]!);
      });
  }

  static Future<void> add(Job j) =>
      _col.add({...j.toMap(), 'addedAt': FieldValue.serverTimestamp()});

  static Future<void> delete(String id) => _col.doc(id).delete();

  /// Opens the post in the browser (or the LinkedIn / Naukri app). Returns false if it could not.
  static Future<bool> open(String url) async {
    try {
      return await _links.invokeMethod<bool>('open', {'url': url}) ?? false;
    } catch (_) {
      return false;
    }
  }
}

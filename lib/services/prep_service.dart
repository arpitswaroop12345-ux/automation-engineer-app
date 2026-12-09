import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_service.dart';
import 'jobs_service.dart';

/// Interview preparation: a question bank per type of job (config/prep_<role>) and, for each job,
/// what we found about the company (the `prep` field of the job). Together they make the course
/// shown by "Prepare for this job".

/// One question with a model answer.
class PrepQ {
  const PrepQ({required this.q, required this.a, this.topic = '', this.level = 'm', this.tags = const [], this.exp = '', this.source = PrepSource.role});

  final String q, a, topic;

  /// h, m or l: how likely it is to be asked.
  final String level;

  /// Words that make it more likely when they appear in the job post (skills, software).
  final List<String> tags;

  /// '' any experience, 'f' freshers only, 's' experienced only.
  final String exp;
  final PrepSource source;

  PrepQ copyWith({String? level, PrepSource? source}) =>
      PrepQ(q: q, a: a, topic: topic, level: level ?? this.level, tags: tags, exp: exp, source: source ?? this.source);

  factory PrepQ.fromMap(Map<String, dynamic> m, {PrepSource source = PrepSource.role}) => PrepQ(
    q: m['q'] as String? ?? '',
    a: m['a'] as String? ?? '',
    topic: m['t'] as String? ?? '',
    level: m['l'] as String? ?? 'm',
    tags: List<String>.from(m['tags'] as List? ?? const []),
    exp: m['x'] as String? ?? '',
    source: source,
  );

  /// Stable key for the "I know this" tick.
  String get key {
    var h = 0x811c9dc5;
    for (final c in q.codeUnits) {
      h = ((h ^ c) * 0x01000193) & 0xffffffff;
    }
    return h.toRadixString(36);
  }
}

/// Why a question is in the course.
enum PrepSource {
  /// Candidates reported it for this company (Glassdoor, AmbitionBox, posts).
  reported,

  /// It is about a skill or software named in the job post.
  jobPost,

  /// Commonly asked for this type of job.
  role,
}

/// The question bank for one type of job.
class PrepRole {
  const PrepRole({required this.id, required this.title, required this.rounds, required this.qs});
  final String id, title;
  final List<String> rounds;
  final List<PrepQ> qs;

  factory PrepRole.fromMap(String id, Map<String, dynamic> m) => PrepRole(
    id: id,
    title: m['title'] as String? ?? id,
    rounds: List<String>.from(m['rounds'] as List? ?? const []),
    qs: [for (final x in m['qs'] as List? ?? const []) PrepQ.fromMap(Map<String, dynamic>.from(x as Map))],
  );
}

/// What we found about the company of one job (all optional).
class CompanyPrep {
  const CompanyPrep({
    this.role = '',
    this.about = '',
    this.rounds = const [],
    this.reported = const [],
    this.focus = const [],
    this.whyUs = '',
    this.sources = const [],
    this.agency = false,
  });

  /// Role bank to use (overrides the guess from the title).
  final String role;
  final String about;
  final List<String> rounds;
  final List<PrepQ> reported;

  /// Topics to revise for this company in particular.
  final List<String> focus;
  final String whyUs;

  /// Where the information came from (site names or links).
  final List<String> sources;

  /// Posted by a recruitment agency; the hiring company is not named.
  final bool agency;

  bool get isEmpty => about.isEmpty && reported.isEmpty && rounds.isEmpty && focus.isEmpty && !agency;

  factory CompanyPrep.fromMap(Map<String, dynamic>? m) {
    if (m == null) return const CompanyPrep();
    return CompanyPrep(
      role: m['role'] as String? ?? '',
      about: m['about'] as String? ?? '',
      rounds: List<String>.from(m['rounds'] as List? ?? const []),
      reported: [
        for (final x in m['reported'] as List? ?? const [])
          PrepQ.fromMap(Map<String, dynamic>.from(x as Map), source: PrepSource.reported).copyWith(level: 'h'),
      ],
      focus: List<String>.from(m['focus'] as List? ?? const []),
      whyUs: m['whyUs'] as String? ?? '',
      sources: List<String>.from(m['sources'] as List? ?? const []),
      agency: m['agency'] as bool? ?? false,
    );
  }
}

class PrepService {
  PrepService._();

  /// The role banks, in the order shown on the Interview prep page.
  static const roles = <(String, String)>[
    ('plc', 'PLC / Automation Engineer'),
    ('spm', 'SPM / Machine Design Engineer'),
    ('fixture', 'Tool, Fixture and Gauge Design'),
    ('mechdesign', 'Mechanical Design Engineer'),
    ('cncop', 'CNC / VMC Operator and Setter'),
    ('cncprog', 'CNC / VMC / HMC Programmer'),
    ('production', 'Production / Manufacturing Engineer'),
    ('elecmaint', 'Maintenance / Electrical Maintenance'),
    ('elecdesign', 'Electrical Design (Panels, Substations)'),
  ];

  static final _cache = <String, PrepRole>{};

  static Future<PrepRole?> role(String id) async {
    if (_cache[id] case final r?) return r;
    if (!AuthService.firebaseReady) return null;
    final d = await FirebaseFirestore.instance.collection('config').doc('prep_$id').get();
    final m = d.data();
    if (m == null) return null;
    return _cache[id] = PrepRole.fromMap(id, m);
  }

  /// Which role bank fits a job, from its title (and category when the title says little).
  static String roleFor(Job j) {
    final p = j.prep.role;
    if (p.isNotEmpty && roles.any((r) => r.$1 == p)) return p;
    final t = j.title.toLowerCase();
    bool has(String re) => RegExp(re).hasMatch(t);
    if (has(r'fixture|jig|gauge|tool design|tooling|biw')) return 'fixture';
    if (has(r'spm|special purpose|machine design|design trainee')) return 'spm';
    if (has(r'(cnc|vmc|hmc|vtl).*program|program.*(cnc|vmc|hmc)')) return 'cncprog';
    if (has(r'cnc|vmc|hmc|vtl|machinist|operator|setter|turn.?mill')) return 'cncop';
    if (has(r'substation|protection|spel|panel|secondary design|switchgear')) return 'elecdesign';
    if (has(r'plc|automation|controls?\b|commissioning|deltav|scada|system engineer|systems engineering')) return 'plc';
    if (has(r'electrical|maintenance|reliability|instrumentation|e&i')) return 'elecmaint';
    if (has(r'production|manufactur|industrial|process|quality|machining|machine shop')) return 'production';
    if (has(r'design|r&d|mechanical|chassis')) return 'mechdesign';
    return switch (j.category) {
      'Automation' => 'plc',
      'SPM' => 'spm',
      'Production' => 'production',
      'Electrical' => 'elecmaint',
      _ => 'mechdesign',
    };
  }

  /// The full course for a job: reported questions first, then the role bank ranked for this job.
  /// Without a job, the role bank as it is.
  static List<PrepQ> course(PrepRole role, PrepRole? hr, {Job? job}) {
    final text = job == null ? '' : [job.title, ...job.skills, ...job.software].join(' ').toLowerCase();
    final fresher = job != null && job.expMin <= 1;
    final senior = job != null && job.expMin >= 3;
    bool fits(PrepQ q) => q.exp.isEmpty || job == null || (q.exp == 'f' && fresher) || (q.exp == 's' && senior);
    final out = <PrepQ>[...?job?.prep.reported];
    for (final q in role.qs) {
      if (!fits(q)) continue;
      final inPost = text.isNotEmpty && q.tags.any((t) => text.contains(t.toLowerCase()));
      out.add(inPost ? q.copyWith(level: 'h', source: PrepSource.jobPost) : q);
    }
    for (final q in hr?.qs ?? const <PrepQ>[]) {
      if (fits(q)) out.add(q);
    }
    const order = {'h': 0, 'm': 1, 'l': 2};
    final idx = {for (var i = 0; i < out.length; i++) out[i]: i};
    out.sort((a, b) {
      final c = (order[a.level] ?? 1).compareTo(order[b.level] ?? 1);
      if (c != 0) return c;
      final s = a.source.index.compareTo(b.source.index);
      return s != 0 ? s : idx[a]!.compareTo(idx[b]!);
    });
    return out;
  }

  // "I know this" ticks, kept on the phone.
  static const _known = 'prepKnown';

  static Future<Set<String>> known() async {
    try {
      final p = await SharedPreferences.getInstance();
      return (p.getStringList(_known) ?? const []).toSet();
    } catch (_) {
      return {};
    }
  }

  static Future<void> setKnown(String key, bool on) async {
    try {
      final p = await SharedPreferences.getInstance();
      final s = (p.getStringList(_known) ?? const []).toSet();
      on ? s.add(key) : s.remove(key);
      await p.setStringList(_known, s.toList());
    } catch (_) {}
  }
}

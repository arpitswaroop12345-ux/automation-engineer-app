// ignore_for_file: prefer_initializing_formals
/// The short questionnaire every learner answers once after signing in.
/// Answers are stored in `users/{uid}.profile` as option ids (language-independent),
/// and are used to pitch the AI tutor and AI quiz at the right level.
library;

import '../l10n/lang.dart';

class ProfileOption {
  const ProfileOption(this.id, this._label);
  final String id;
  final String _label;
  String get label => tr(_label);
}

class ProfileQuestion {
  const ProfileQuestion({
    required this.id,
    required String title,
    String? hint,
    required this.options,
    this.multi = false,
    this.showIf,
  })  : _title = title,
        _hint = hint;

  final String id;
  final String _title;
  final String? _hint;
  final List<ProfileOption> options;

  /// Several answers allowed (stored as a list).
  final bool multi;

  /// Shown only when this returns true for the answers so far.
  final bool Function(Map<String, Object> a)? showIf;

  String get title => tr(_title);
  String? get hint => _hint == null ? null : tr(_hint);
}

bool _is(Map<String, Object> a, String q, Set<String> ids) => ids.contains(a[q]);

const _studentCourse = {'iti', 'diploma', 'btech', 'pg'};

final profileQuestions = <ProfileQuestion>[
  const ProfileQuestion(id: 'who', title: 'What best describes you?', options: [
    ProfileOption('student', 'Student'),
    ProfileOption('pro', 'Working professional'),
    ProfileOption('seeker', 'Looking for a job'),
    ProfileOption('other', 'Other'),
  ]),
  ProfileQuestion(
    id: 'study',
    title: 'What are you studying now?',
    showIf: (a) => _is(a, 'who', {'student'}),
    options: const [
      ProfileOption('school', 'School (up to class 12)'),
      ProfileOption('iti', 'ITI'),
      ProfileOption('diploma', 'Diploma / Polytechnic'),
      ProfileOption('btech', 'Engineering degree (B.E. / B.Tech)'),
      ProfileOption('pg', 'M.Tech or other higher studies'),
    ],
  ),
  ProfileQuestion(
    id: 'schoolClass',
    title: 'Which class are you in?',
    showIf: (a) => _is(a, 'study', {'school'}),
    options: const [
      ProfileOption('c8', 'Class 8 or below'),
      ProfileOption('c9_10', 'Class 9–10'),
      ProfileOption('c11_12sci', 'Class 11–12, Science'),
      ProfileOption('c11_12oth', 'Class 11–12, other stream'),
    ],
  ),
  ProfileQuestion(
    id: 'branch',
    title: 'What is your branch or trade?',
    showIf: (a) => _is(a, 'study', _studentCourse) || _is(a, 'who', {'seeker'}),
    options: const [
      ProfileOption('mech', 'Mechanical'),
      ProfileOption('elec', 'Electrical'),
      ProfileOption('ece', 'Electronics / E&TC'),
      ProfileOption('mechatronics', 'Mechatronics'),
      ProfileOption('instru', 'Instrumentation'),
      ProfileOption('fitter', 'Fitter (ITI)'),
      ProfileOption('electrician', 'Electrician (ITI)'),
      ProfileOption('machinist', 'Machinist / Turner (ITI)'),
      ProfileOption('cs', 'Computer / IT'),
      ProfileOption('other', 'Other'),
    ],
  ),
  ProfileQuestion(
    id: 'year',
    title: 'Which year are you in?',
    showIf: (a) => _is(a, 'study', _studentCourse),
    options: const [
      ProfileOption('y1', '1st year'),
      ProfileOption('y2', '2nd year'),
      ProfileOption('y3', '3rd year'),
      ProfileOption('final', 'Final year'),
    ],
  ),
  ProfileQuestion(
    id: 'role',
    title: 'What work do you do?',
    showIf: (a) => _is(a, 'who', {'pro'}),
    options: const [
      ProfileOption('machinist', 'Machinist / CNC operator'),
      ProfileOption('assembly', 'Assembly / fitter'),
      ProfileOption('maintenance', 'Maintenance technician'),
      ProfileOption('electrician', 'Electrician / panel wiring'),
      ProfileOption('design', 'Design engineer'),
      ProfileOption('automation', 'Automation / controls engineer'),
      ProfileOption('production', 'Production or quality engineer'),
      ProfileOption('other', 'Other'),
    ],
  ),
  ProfileQuestion(
    id: 'education',
    title: 'What is your highest education?',
    showIf: (a) => _is(a, 'who', {'pro', 'seeker', 'other'}),
    options: const [
      ProfileOption('upto10', 'Up to class 10'),
      ProfileOption('c12', 'Class 12'),
      ProfileOption('iti', 'ITI'),
      ProfileOption('diploma', 'Diploma'),
      ProfileOption('btech', 'Engineering degree (B.E. / B.Tech)'),
      ProfileOption('grad', 'Other graduate degree'),
      ProfileOption('pg', 'Post-graduate'),
    ],
  ),
  const ProfileQuestion(
    id: 'interests',
    title: 'What do you want to learn?',
    hint: 'Choose all that apply.',
    multi: true,
    options: [
      ProfileOption('el-basics', 'Electrical basics'),
      ProfileOption('panel', 'Panel wiring and motor control'),
      ProfileOption('plc', 'PLC and automation'),
      ProfileOption('sensors', 'Sensors and instruments'),
      ProfileOption('me-basics', 'Mechanical basics'),
      ProfileOption('design', 'Machine design, drawings and GD&T'),
      ProfileOption('fluid', 'Pneumatics and hydraulics'),
      ProfileOption('interview', 'Interview preparation'),
    ],
  ),
  const ProfileQuestion(id: 'source', title: 'How did you hear about this app?', options: [
    ProfileOption('friend', 'From a friend or colleague'),
    ProfileOption('youtube', 'YouTube'),
    ProfileOption('social', 'Instagram or Facebook'),
    ProfileOption('whatsapp', 'WhatsApp group'),
    ProfileOption('college', 'College or teacher'),
    ProfileOption('company', 'My company or trainer'),
    ProfileOption('playstore', 'Play Store search'),
    ProfileOption('other', 'Other'),
  ]),
];

/// The questions that apply to these answers, in order.
List<ProfileQuestion> activeQuestions(Map<String, Object> a) =>
    [for (final q in profileQuestions) if (q.showIf == null || q.showIf!(a)) q];

/// Plain-English summary for the AI prompts, e.g. "Working professional; Maintenance technician; …".
String describeLearner(Map<String, dynamic>? p) {
  if (p == null) return '';
  String label(String qid, Object? v) {
    final q = profileQuestions.where((x) => x.id == qid).firstOrNull;
    if (q == null || v == null) return '';
    String one(Object id) => q.options.where((o) => o.id == id).map((o) => o._label).firstOrNull ?? '';
    return v is List ? v.map((x) => one(x as Object)).where((s) => s.isNotEmpty).join(', ') : one(v);
  }

  final parts = <String>[
    for (final k in ['who', 'study', 'schoolClass', 'branch', 'year', 'role', 'education'])
      if (label(k, p[k]).isNotEmpty) label(k, p[k]),
  ];
  final interests = label('interests', p['interests']);
  return [
    if (parts.isNotEmpty) 'Learner: ${parts.join('; ')}.',
    if (interests.isNotEmpty) 'Wants to learn: $interests.',
  ].join(' ');
}

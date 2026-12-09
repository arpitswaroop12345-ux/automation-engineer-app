import '../l10n/lang.dart';
import 'tracks.dart';

/// Learning content models. The same shapes are stored in Firestore
/// (`modules/{id}` and `lessons/{id}`), so phone, PC and web read one source.
enum ModuleStatus { done, inProgress, open, locked }

enum Tier { free, pro }

class LearningModule {
  const LearningModule({
    required this.id,
    required this.number,
    required this.title,
    required this.meta,
    required this.tier,
    this.track = 'el-auto',
  });

  final String id;
  final int number;
  final String title;
  final String meta;
  final Tier tier;
  final String track;

  Map<String, dynamic> toMap() => {
        'number': number,
        'title': title,
        'meta': meta,
        'tier': tier.name,
        'track': track,
      };

  factory LearningModule.fromMap(String id, Map<String, dynamic> raw) => LearningModule._fromMap(id, localized(raw));

  factory LearningModule._fromMap(String id, Map<String, dynamic> m) => LearningModule(
        id: id,
        number: (m['number'] as num?)?.toInt() ?? 0,
        title: m['title'] as String? ?? '',
        meta: m['meta'] as String? ?? '',
        tier: m['tier'] == 'pro' ? Tier.pro : Tier.free,
        track: normaliseTrack(m['track'] as String?),
      );
}

class LessonSection {
  const LessonSection(this.heading, this.body,
      {this.formulas = const [], this.diagram, this.caption, this.photo, this.more = const []});
  final String heading;
  final String body;

  /// Formulas of this subtopic, each shown on its own highlighted line under the text,
  /// e.g. 'F = m × a' or 'F = m × a   (F in N, m in kg, a in m/s²)'.
  final List<String> formulas;

  /// Optional animation for this subtopic (see widgets/part_animations.dart), e.g. 'gdt:flatness'.
  final String? diagram;
  final String? caption;

  /// Optional photo key (see data/photos.dart), shown under the text, e.g. 'mat_steel'.
  final String? photo;

  /// The same section with its "Study more" parts set.
  LessonSection withMore(List<LessonSection> parts) =>
      LessonSection(heading, body, formulas: formulas, diagram: diagram, caption: caption, photo: photo, more: parts);

  /// The same section with a photo.
  LessonSection withPhoto(String? key) =>
      LessonSection(heading, body, formulas: formulas, diagram: diagram, caption: caption, photo: key, more: more);

  /// "Study more": a deeper explanation of this subtopic (up to B.Tech level), in parts of its own.
  /// Shown on a separate page from a small button under the subtopic.
  final List<LessonSection> more;

  Map<String, dynamic> toMap() => {
        'heading': heading,
        'body': body,
        'formulas': formulas,
        'diagram': diagram,
        'caption': caption,
        'photo': photo,
        'more': [for (final p in more) p.toMap()],
      };
  factory LessonSection.fromMap(Map<String, dynamic> m) => LessonSection(
        m['heading'] as String? ?? '',
        m['body'] as String? ?? '',
        formulas: [for (final f in (m['formulas'] as List? ?? const [])) f.toString()],
        diagram: m['diagram'] as String?,
        caption: m['caption'] as String?,
        photo: m['photo'] as String?,
        more: [for (final p in (m['more'] as List? ?? const [])) LessonSection.fromMap(Map<String, dynamic>.from(p as Map))],
      );
}

class QuizQuestion {
  const QuizQuestion(this.question, this.options, this.correct, this.explanation);
  final String question;
  final List<String> options;
  final int correct;

  /// Shown after answering, right or wrong.
  final String explanation;

  Map<String, dynamic> toMap() =>
      {'question': question, 'options': options, 'correct': correct, 'explanation': explanation};

  factory QuizQuestion.fromMap(Map<String, dynamic> m) => QuizQuestion(
        m['question'] as String? ?? '',
        List<String>.from(m['options'] as List? ?? const []),
        (m['correct'] as num?)?.toInt() ?? 0,
        m['explanation'] as String? ?? '',
      );
}

/// One lesson per module: reading sections, numbered steps, a safety note and a quiz.
class Lesson {
  const Lesson({
    required this.moduleId,
    required this.title,
    required this.intro,
    this.diagram,
    this.diagramCaption,
    this.sections = const [],
    this.stepsTitle = 'How it works',
    this.steps = const [],
    this.safety,
    this.quiz = const [],
  });

  final String moduleId;
  final String title;
  final String intro;

  /// Key of a built-in drawing or animation, e.g. 'dol' or 'ohm'. Null for none.
  final String? diagram;
  final String? diagramCaption;
  final List<LessonSection> sections;
  final String stepsTitle;
  final List<String> steps;
  final String? safety;
  final List<QuizQuestion> quiz;

  /// The same lesson with "Study more" parts added from [more], keyed `'moduleId|section heading'`.
  Lesson withStudyMore(Map<String, List<LessonSection>> more) {
    if (!more.keys.any((k) => k.startsWith('$moduleId|'))) return this;
    return Lesson(
      moduleId: moduleId,
      title: title,
      intro: intro,
      diagram: diagram,
      diagramCaption: diagramCaption,
      sections: [for (final s in sections) more.containsKey('$moduleId|${s.heading}') ? s.withMore(more['$moduleId|${s.heading}']!) : s],
      stepsTitle: stepsTitle,
      steps: steps,
      safety: safety,
      quiz: quiz,
    );
  }

  /// The same lesson with section photos from [photos], keyed `'moduleId|section heading'`.
  Lesson withPhotos(Map<String, String> photos) {
    if (!photos.keys.any((k) => k.startsWith('$moduleId|'))) return this;
    return Lesson(
      moduleId: moduleId,
      title: title,
      intro: intro,
      diagram: diagram,
      diagramCaption: diagramCaption,
      sections: [for (final s in sections) photos.containsKey('$moduleId|${s.heading}') ? s.withPhoto(photos['$moduleId|${s.heading}']) : s],
      stepsTitle: stepsTitle,
      steps: steps,
      safety: safety,
      quiz: quiz,
    );
  }

  Map<String, dynamic> toMap() => {
        'moduleId': moduleId,
        'title': title,
        'intro': intro,
        'diagram': diagram,
        'diagramCaption': diagramCaption,
        'sections': [for (final s in sections) s.toMap()],
        'stepsTitle': stepsTitle,
        'steps': steps,
        'safety': safety,
        'quiz': [for (final q in quiz) q.toMap()],
      };

  factory Lesson.fromMap(Map<String, dynamic> raw) => Lesson._fromMap(localized(raw));

  factory Lesson._fromMap(Map<String, dynamic> m) => Lesson(
        moduleId: m['moduleId'] as String? ?? '',
        title: m['title'] as String? ?? '',
        intro: m['intro'] as String? ?? '',
        diagram: m['diagram'] as String?,
        diagramCaption: m['diagramCaption'] as String?,
        sections: [
          for (final s in (m['sections'] as List? ?? const [])) LessonSection.fromMap(Map<String, dynamic>.from(s as Map))
        ],
        stepsTitle: m['stepsTitle'] as String? ?? 'How it works',
        steps: List<String>.from(m['steps'] as List? ?? const []),
        safety: m['safety'] as String?,
        quiz: [for (final q in (m['quiz'] as List? ?? const [])) QuizQuestion.fromMap(Map<String, dynamic>.from(q as Map))],
      );
}

/// What the signed-in user has done, from `users/{uid}`.
class UserProgress {
  const UserProgress({this.completed = const {}, this.plan = 'free', this.name, this.profile, this.loaded = false, this.activity = const {}});
  final Set<String> completed;
  final String plan;
  final String? name;

  /// Answers to the sign-up questions (see learner_profile.dart); null until answered.
  final Map<String, dynamic>? profile;

  /// True once the user's document has been read, so a missing [profile] really means "not answered".
  final bool loaded;

  /// Modules finished per day, keyed 'yyyy-mm-dd' (local date).
  final Map<String, int> activity;

  bool get isPro => plan == 'pro';

  static String dayKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// Done, in progress (first unfinished free module of its course), open, or locked (Pro without a Pro plan).
  ModuleStatus statusOf(LearningModule m, List<LearningModule> all) {
    if (completed.contains(m.id)) return ModuleStatus.done;
    if (m.tier == Tier.pro && !isPro) return ModuleStatus.locked;
    final next = all
        .where((x) => x.track == m.track && !completed.contains(x.id) && (x.tier == Tier.free || isPro))
        .firstOrNull;
    return next?.id == m.id ? ModuleStatus.inProgress : ModuleStatus.open;
  }
}

import 'dart:convert';

import 'package:firebase_ai/firebase_ai.dart';

import '../data/modules.dart';
import '../l10n/lang.dart';
import 'ai_grounding.dart';
import '../screens/ai_tutor_screen.dart' show tutorModels;

/// Makes fresh multiple-choice questions for a lesson with Gemini (Firebase AI Logic).
/// Every call gives a new set; pass the questions already asked in [avoid] so they are not repeated.
class AiQuiz {
  AiQuiz._();

  static Future<List<QuizQuestion>> make(Lesson l, {int count = 5, List<String> avoid = const [], String learner = ''}) async {
    final chapter = StringBuffer('${l.title}\n${l.intro}\n');
    for (final s in l.sections) {
      chapter.writeln('${s.heading}: ${s.body}');
    }
    if (l.steps.isNotEmpty) chapter.writeln('${l.stepsTitle}: ${l.steps.join(' / ')}');
    if (l.safety != null) chapter.writeln('Safety: ${l.safety}');
    var text = chapter.toString();
    if (text.length > 12000) text = text.substring(0, 12000);

    final lang = isHindi
        ? 'Write everything in simple, standard Hindi (Devanagari) in a professional tone. Keep technical words, '
            'numbers, units and formulas in English (motor, contactor, torque, 24 V, I = V ÷ R). No difficult or Sanskrit words.'
        : 'Write in simple, clear English for learners whose English is basic.';
    final old = avoid.isEmpty ? '' : '\nDo NOT repeat or rephrase these questions already asked:\n- ${avoid.take(60).join('\n- ')}\n';
    final prompt = '''
Make $count new multiple-choice quiz questions for an industrial automation learner, based only on this chapter.
Mix the kinds: understanding (why / what happens if), a small calculation with numbers when the chapter has formulas,
a real factory or panel situation, and safety. Each question has 3 or 4 short options and exactly one correct answer.
Put the correct option in different positions. Professional, neutral wording; no jokes.
Every fact, number and term must come from the chapter and be correct; the right option must be clearly right by the
chapter and every wrong option clearly wrong. Check each calculation before you write it. Do not ask about part numbers,
prices or standards that the chapter does not give.
${learner.isEmpty ? '' : 'Pitch the difficulty at this learner: $learner'} The explanation is 1–2 short sentences saying why the answer is right.
$lang
$old
Return only JSON: [{"question": "...", "options": ["...", "..."], "correct": 0, "explanation": "..."}]  (correct = index of the right option)

$aiDomainRules

CHAPTER:
$text''';

    final ai = FirebaseAI.googleAI();
    Object? lastError;
    for (final m in tutorModels) {
      try {
        final model = ai.generativeModel(
          model: m,
          generationConfig: GenerationConfig(responseMimeType: 'application/json', temperature: 0.7),
        );
        final r = await model.generateContent([Content.text(prompt)]);
        final list = parse(r.text ?? '');
        if (list.isNotEmpty) return list;
        lastError = 'empty';
      } catch (e) {
        lastError = e;
      }
    }
    throw Exception('AI quiz failed: $lastError');
  }

  /// Reads the model's JSON and keeps only well-formed questions.
  static List<QuizQuestion> parse(String raw) {
    var s = raw.trim();
    final a = s.indexOf('['), b = s.lastIndexOf(']');
    if (a < 0 || b <= a) return const [];
    s = s.substring(a, b + 1);
    final Object? data;
    try {
      data = jsonDecode(s);
    } catch (_) {
      return const [];
    }
    if (data is! List) return const [];
    final out = <QuizQuestion>[];
    for (final x in data) {
      if (x is! Map) continue;
      final q = (x['question'] ?? '').toString().trim();
      final opts = [for (final o in (x['options'] as List? ?? const [])) o.toString().trim()]..removeWhere((o) => o.isEmpty);
      final c = x['correct'] is num ? (x['correct'] as num).toInt() : int.tryParse('${x['correct']}') ?? -1;
      if (q.isEmpty || opts.length < 2 || opts.length > 5 || c < 0 || c >= opts.length) continue;
      out.add(QuizQuestion(q, opts, c, (x['explanation'] ?? '').toString().trim()));
    }
    return out;
  }
}

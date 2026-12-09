import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart' show debugPrint;

import '../data/modules.dart';
import '../l10n/lang.dart';
import 'ai_quiz.dart';

/// One quiz question with a stable id, so we can remember who has seen it.
class BankQuestion {
  const BankQuestion(this.id, this.q, {this.ai = false});
  final String id;
  final QuizQuestion q;

  /// Made by the AI (shown with an "AI-made" tag).
  final bool ai;
}

/// Shared store of quiz questions per lesson and language.
///
/// - Questions the AI makes are saved in `quizBank`. Their maker gets them back at once; other learners get
///   them after the admin has checked and approved them (tool/quizbank.js).
/// - Each learner's shown questions are kept in `users/{uid}/quizSeen/{lesson_lang}`, so nobody sees the
///   same question twice.
/// - Every set is shuffled, so different learners get the questions in a different mix and order.
/// - The AI is asked only when fewer than [count] unseen questions are left.
class QuizBank {
  QuizBank._();

  static final _db = FirebaseFirestore.instance;
  static final _rnd = Random();

  /// Id for a question that ships with the lesson: a short hash of its text.
  static String bundledId(QuizQuestion q) => 'b-${_hash(q.question)}';

  static String _hash(String s) {
    var h = 0x811c9dc5;
    for (final c in utf8.encode(s.trim().toLowerCase())) {
      h = ((h ^ c) * 0x01000193) & 0xffffffff;
    }
    return h.toRadixString(36);
  }

  /// The next [count] questions for this learner: unseen, shuffled, topped up by the AI when needed.
  static Future<List<BankQuestion>> next(
    Lesson l, {
    int count = 5,
    String learner = '',
  }) async {
    final lang = isHindi ? 'hi' : 'en';
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final lessonId = l.moduleId;

    // 1. Everything we have: the lesson's own questions and the saved AI questions.
    final pool = <BankQuestion>[
      for (final q in l.quiz) BankQuestion(bundledId(q), q),
    ];
    var bankOk = true;
    try {
      // The rules show a learner only questions the admin approved, plus the ones they made themselves.
      final base = _db.collection('quizBank').where('lessonId', isEqualTo: lessonId).where('lang', isEqualTo: lang);
      final snaps = await Future.wait([
        base.where('approved', isEqualTo: true).limit(400).get(),
        if (uid != null) base.where('by', isEqualTo: uid).limit(100).get(),
      ]).timeout(const Duration(seconds: 6));
      final ids = <String>{};
      for (final snap in snaps) {
        for (final d in snap.docs) {
          if (!ids.add(d.id)) continue;
          final q = QuizQuestion.fromMap(d.data());
          if (q.question.isNotEmpty && q.options.length >= 2) pool.add(BankQuestion(d.id, q, ai: true));
        }
      }
    } catch (e) {
      bankOk = false; // rules not deployed yet, or offline: carry on with what we have
      debugPrint('quizBank read: $e');
    }

    // 2. What this learner has already seen.
    final seenRef = uid == null
        ? null
        : _db
              .collection('users')
              .doc(uid)
              .collection('quizSeen')
              .doc('${lessonId}_$lang');
    final seen = <String>{};
    if (seenRef != null) {
      try {
        final d = await seenRef.get().timeout(const Duration(seconds: 4));
        seen.addAll(List<String>.from(d.data()?['ids'] as List? ?? const []));
      } catch (e) {
        debugPrint('quizSeen read: $e');
      }
    }

    final unseen = pool.where((b) => !seen.contains(b.id)).toList()
      ..shuffle(_rnd);

    // 3. Not enough left: ask the AI for a fresh set and save it (shared once the admin approves it). The learner does not
    //    wait for it when the lesson already has enough questions: they get seen ones mixed in now,
    //    and the new ones are ready next time.
    if (unseen.length < count) {
      Future<List<BankQuestion>> topUp() async {
        final made = await AiQuiz.make(
          l,
          count: count,
          avoid: [for (final b in pool) b.q.question],
          learner: learner,
        ).timeout(const Duration(seconds: 30));
        final known = {for (final b in pool) _hash(b.q.question)};
        final out = <BankQuestion>[];
        for (final q in made) {
          if (!known.add(_hash(q.question)))
            continue; // the AI repeated a question we already have
          var id = 'ai-${_hash(q.question)}';
          if (bankOk && uid != null) {
            try {
              final ref = _db.collection('quizBank').doc();
              await ref.set({
                'lessonId': lessonId,
                'lang': lang,
                ...q.toMap(),
                'by': uid,
                'createdAt': FieldValue.serverTimestamp(),
                'approved': false, // others see it only after the admin checks it
              });
              id = ref.id;
            } catch (e) {
              debugPrint('quizBank write: $e');
            }
          }
          out.add(BankQuestion(id, q, ai: true));
        }
        return out;
      }

      if (pool.length >= count) {
        unawaited(topUp().catchError((Object e) {
          debugPrint('AI quiz (background): $e');
          return <BankQuestion>[];
        }));
        final again = pool.where((b) => seen.contains(b.id)).toList()..shuffle(_rnd);
        unseen.addAll(again.take(count - unseen.length));
      } else {
        try {
          unseen.addAll(await topUp());
        } catch (e) {
          debugPrint('AI quiz: $e');
          if (unseen.isEmpty) rethrow;
        }
      }
    }

    final set = unseen.take(count).toList()..shuffle(_rnd);

    // 4. Remember them, so this learner never gets them again.
    if (seenRef != null && set.isNotEmpty) {
      try {
        unawaited(seenRef.set({
          'ids': FieldValue.arrayUnion([for (final b in set) b.id]),
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true)).catchError((Object e) => debugPrint('quizSeen write: $e')));
      } catch (e) {
        debugPrint('quizSeen write: $e');
      }
    }
    return set;
  }
}

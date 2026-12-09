import 'package:firebase_ai/firebase_ai.dart';
import 'package:material_ui/material_ui.dart';

import '../data/learner_profile.dart';
import '../data/modules.dart';
import '../data/parts.dart' as parts;
import '../services/ai_grounding.dart';
import '../services/app_data.dart';
import '../services/content_service.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../l10n/lang.dart';

/// Gemini models used by the tutor (through Firebase AI Logic, no key in the app), best first.
/// When one is busy (overloaded) or out of free quota, the next one answers instead.
const tutorModels = ['gemini-3.5-flash-lite', 'gemini-flash-lite-latest', 'gemini-3.5-flash'];

const _baseInstruction = '''
You are the AI tutor inside "Automation Engineer", a learning app for industrial automation engineers in India.
Topics: electrical (motors, starters, contactors, VFDs, PLCs, sensors, wiring, safety) and mechanical (forces, motion,
gears, bearings, pneumatics, hydraulics, materials, sheet metal, machining, drawings, fits, GD&T).
Rules:
- Explain clearly and professionally, in plain language, like an experienced trainer. Short paragraphs, real examples from factories.
- Calm, respectful tone: no jokes, no slang, no exclamation marks, no flattery.
- Use SI units and Indian practice (415 V three-phase, 230 V single-phase, 50 Hz) unless asked otherwise.
- Show formulas with a worked number example when useful.
- Plain text only: no markdown headings, no ** bold, no tables. Use "- " for lists.
- Answer the question first. When it involves live electrical work, stored energy or machinery, end with one short safety line; never start the answer with it.
- Answer only engineering, maths and study questions; politely decline anything else.
$aiDomainRules''';

/// Route argument for the tutor when the student asks from a "Study more" page:
/// the chapter, and the one subtopic they are studying in detail.
class TutorTopic {
  const TutorTopic(this.lesson, this.section);
  final Lesson lesson;
  final LessonSection section;
}

/// Chat with the AI tutor. Pass a [Lesson] (or a [TutorTopic]) as the route argument to ask about that chapter.
class AiTutorScreen extends StatefulWidget {
  const AiTutorScreen({super.key});

  @override
  State<AiTutorScreen> createState() => _AiTutorScreenState();
}

class _Msg {
  _Msg(this.user, this.text);
  final bool user;
  String text;
  bool error = false;
}

class _AiTutorScreenState extends State<AiTutorScreen> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final _msgs = <_Msg>[];
  final _history = <Content>[];
  final _models = <GenerativeModel>[];
  Lesson? _lesson;
  LessonSection? _topic;
  parts.Part? _part;
  List<Lesson> _allLessons = const [];
  bool _busy = false;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final arg = ModalRoute.of(context)?.settings.arguments;
    _lesson = arg is Lesson ? arg : (arg is TutorTopic ? arg.lesson : null);
    _topic = arg is TutorTopic ? arg.section : null;
    var instruction = _baseInstruction;
    final l = _lesson;
    if (l != null) {
      final text = StringBuffer('${l.title}\n${l.intro}\n');
      for (final s in l.sections) {
        text.writeln('${s.heading}: ${s.body}');
      }
      if (l.steps.isNotEmpty) text.writeln('${l.stepsTitle}: ${l.steps.join(' / ')}');
      if (l.safety != null) text.writeln('Safety: ${l.safety}');
      var chapter = text.toString();
      if (chapter.length > 12000) chapter = chapter.substring(0, 12000);
      instruction += '\n\nThe student is reading this chapter. Base your answers on it and go deeper where asked:\n$chapter';
    }
    final t = _topic;
    if (t != null) {
      final text = StringBuffer('${t.heading}: ${t.body}\n');
      for (final f in t.formulas) {
        text.writeln('Formula: $f');
      }
      for (final p in t.more) {
        text.writeln('${p.heading}: ${p.body}');
        for (final f in p.formulas) {
          text.writeln('Formula: $f');
        }
      }
      var topic = text.toString();
      if (topic.length > 12000) topic = topic.substring(0, 12000);
      instruction += '\n\nRight now the student is on the "Study more" page of the topic "${t.heading}" and is studying it '
          'in depth, up to B.Tech (engineering degree) level. Questions like "this", "it" or "the formula" are about this '
          'topic. You may use derivations and degree-level maths when asked, but still explain step by step. The page says:\n$topic';
    }
    final part = arg is parts.Part ? arg : null;
    _part = part;
    if (part != null) {
      final text = StringBuffer()
        ..writeln(part.name)
        ..writeln(part.definition)
        ..writeln(part.short)
        ..writeln('In plain words: ${part.kid}');
      text.writeln('How it works: ${part.how.join(' / ')}');
      text.writeln('How to choose: ${part.choose.join(' / ')}');
      for (final f in part.formulas) {
        text.writeln('Formula (${f.name}): ${f.expr} (${f.where})');
      }
      if (part.wiringSteps.isNotEmpty) text.writeln('Connecting it: ${part.wiringSteps.join(' / ')}');
      if (part.safety != null) text.writeln('Safety: ${part.safety}');
      text.writeln('Example makes and models: ${[for (final m in part.models) '${m.make} ${m.model}'].join(', ')}');
      var page = text.toString();
      if (page.length > 12000) page = page.substring(0, 12000);
      instruction += '\n\nThe student is reading the app page about this standard part (bought-out part, BOP). '
          'Questions like "this", "it" or "how does it work" are about this part. Base your answers on the page and go deeper where asked; '
          'never invent part numbers or prices. The page says:\n$page';
    }
    final learner = describeLearner(AppData.of(context).progress.profile);
    if (learner.isNotEmpty) {
      instruction += '\n\n$learner Match the depth, examples and maths to this learner.';
    }
    if (isHindi) {
      instruction += '\n\nLanguage: the student chose Hindi. Always answer in simple, standard Hindi written in '
          'Devanagari, in a professional tone. Keep technical words in English (motor, torque, '
          'contactor, gearbox, bearing, VFD, PLC, pressure…) and never use difficult or pure Sanskrit Hindi words. '
          'Numbers, units and formulas stay in English. If the student writes in English or Hinglish, still answer in this simple Hindi.';
    }
    // All lessons (cached by Firestore), so each question can be answered from the app's checked text.
    ContentService.instance.allLessons().then((l) => _allLessons = l).catchError((Object _) => _allLessons);
    try {
      final ai = FirebaseAI.googleAI();
      for (final m in tutorModels) {
        _models.add(ai.generativeModel(
          model: m,
          systemInstruction: Content.system(instruction),
          generationConfig: GenerationConfig(temperature: 0.3),
        ));
      }
    } catch (e) {
      _msgs.add(_Msg(false, trf('The AI tutor could not start: {e}', {'e': e}))..error = true);
    }
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  List<String> get _suggestions => _part != null
      ? [tr('Explain how this part works step by step'), tr('How do I choose the right size?'), tr('What problems happen with it and how to fix them?')]
      : _topic != null
      ? [tr('Explain this topic again in simple words'), tr('Derive the main formula step by step'), tr('Give me a solved numerical on this')]
      : _lesson != null
      ? [tr('Explain this chapter more simply'), tr('Give me a real factory example'), tr('Ask me 3 interview questions on this')]
      : [tr('How does a VFD control motor torque?'), tr('Size a pneumatic cylinder for 500 N'), tr('Explain GD&T position with MMC')];

  Future<void> _send([String? preset]) async {
    final text = (preset ?? _input.text).trim();
    if (text.isEmpty || _busy || _models.isEmpty) return;
    _input.clear();
    final reply = _Msg(false, '');
    setState(() {
      _busy = true;
      _msgs.add(_Msg(true, text));
      _msgs.add(reply);
    });
    _toBottom();
    // The page the student opened the tutor from. Generic questions ("explain this topic") must be about it,
    // so it leads the search for notes and is named in the question itself.
    final here = _part?.name ?? _topic?.heading ?? _lesson?.title;
    final notes = groundingNotes(here == null ? text : '$here $text', lessons: _allLessons, parts: AppData.of(context).parts);
    final asked = here == null
        ? text
        : '$text\n\n(The student opened the tutor from the app page "$here". Words like "this", "this topic" or "it" mean "$here". '
            'Answer about "$here" only; use the reference notes only where they are about it.)';
    final question = Content.text(groundedQuestion(asked, notes));
    Object? lastError;
    // Try each model; on a busy or quota error move to the next one, with a short pause.
    var cutOff = false;
    for (final (i, model) in _models.indexed) {
      final last = i == _models.length - 1;
      try {
        if (reply.text.isNotEmpty) setState(() => reply.text = ''); // a cut-off answer from the model before
        cutOff = false;
        final chat = model.startChat(history: List.of(_history));
        FinishReason? finish;
        await for (final r in chat.sendMessageStream(question)) {
          finish = r.candidates.firstOrNull?.finishReason ?? finish;
          final t = r.text;
          if (t == null || !mounted) continue;
          setState(() => reply.text += t);
          _toBottom();
        }
        // The stream can end early (blocked, length limit, dropped connection). A few words are not
        // an answer: ask the next model instead of leaving half a sentence on screen.
        cutOff = finish != null && finish != FinishReason.stop;
        if ((cutOff || reply.text.trim().length < 40) && !last) continue;
        if (reply.text.trim().isEmpty) {
          reply.text = tr('No answer came back. Try asking in a different way.');
        } else {
          _history
            ..add(Content.text(text)) // the plain question, so the notes are not repeated in every turn
            ..add(Content.model([TextPart(reply.text)]));
        }
        lastError = null;
        break;
      } catch (e) {
        lastError = e;
        // A real error, or part of an answer arrived and then the connection failed: try the next model.
        if (!_isTemporary(e) && reply.text.isEmpty) break;
        cutOff = reply.text.isNotEmpty;
        if (!last) await Future<void>.delayed(const Duration(milliseconds: 600));
      }
    }
    if (cutOff && reply.text.trim().isNotEmpty) {
      reply.text += '\n\n${tr('(The answer was cut off. Please ask again.)')}';
      lastError = null;
    }
    if (lastError != null && reply.text.isEmpty) {
      reply
        ..error = true
        ..text = _friendlyError(lastError);
    }
    if (mounted) setState(() => _busy = false);
    _toBottom();
  }

  /// Busy, out of quota or model missing: worth trying another model.
  static bool _isTemporary(Object e) {
    final s = e.toString().toLowerCase();
    return s.contains('overloaded') || s.contains('quota') || s.contains('429') || s.contains('503') ||
        s.contains('500') || s.contains('unavailable') || s.contains('resource exhausted') ||
        s.contains('not found') || s.contains('no longer available') || s.contains('404');
  }

  String _friendlyError(Object e) {
    final s = e.toString();
    if (_isTemporary(e)) return tr('The AI is very busy right now. Wait a minute and ask again.');
    if (s.contains('SocketException') || s.contains('network')) return tr('No internet connection. Check it and try again.');
    if (s.contains('App Check')) {
      return tr('The AI service blocked this request (Firebase App Check). The admin needs to check App Check for AI Logic.');
    }
    if (s.contains('API has not been used') || s.contains('PERMISSION_DENIED') || s.contains('Permission denied') || s.contains('403')) {
      return tr('AI is not switched on for this Firebase project yet (Firebase console → AI Logic → Get started).');
    }
    return trf('Something went wrong: {e}', {'e': s});
  }

  void _toBottom() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) {
          _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 200), curve: Curves.easeOut);
        }
      });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ground,
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(children: [
              SquareIconButton(icon: Icons.arrow_back, tooltip: tr('Back'), onPressed: () => Navigator.pop(context)),
              const SizedBox(width: 12),
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(color: AppColors.ink, borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.auto_awesome, color: AppColors.amber, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(tr('AI tutor'), style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  Text(
                    _topic?.heading ?? _lesson?.title ?? tr('Electrical and mechanical questions'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12.5, color: AppColors.grey),
                  ),
                ]),
              ),
            ]),
          ),
          Expanded(
            child: ListView(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              children: [
                if (_msgs.isEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    _part != null
                        ? trf('Ask anything about the {p}. I have read its page, so you can say "how does it work" or "how do I choose one".', {'p': _part!.name})
                        : _topic != null
                        ? trf('Ask anything about "{t}". I have read this topic and its lesson, so you can say "derive this" or "solve an example".', {'t': _topic!.heading})
                        : _lesson != null
                        ? tr('Ask anything about this chapter. I have read it, so you can say "explain the second part" or "give me an example".')
                        : tr('Ask any question about automation, electrical or mechanical design. Answers can be wrong, so check important numbers.'),
                    style: const TextStyle(fontSize: 14.5, height: 1.5, color: AppColors.grey),
                  ),
                  const SizedBox(height: 16),
                  for (final s in _suggestions)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => _send(s),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.line),
                          ),
                          child: Row(children: [
                            const Icon(Icons.auto_awesome, size: 16, color: AppColors.amberDark),
                            const SizedBox(width: 10),
                            Expanded(child: Text(s, style: const TextStyle(fontSize: 14))),
                          ]),
                        ),
                      ),
                    ),
                ],
                for (final m in _msgs) _bubble(m),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: AppColors.line))),
            child: Row(children: [
              Expanded(
                child: TextField(
                  controller: _input,
                  minLines: 1,
                  maxLines: 4,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _send(),
                  decoration: InputDecoration(
                    hintText: tr('Ask a question…'),
                    filled: true,
                    fillColor: AppColors.ground,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 48,
                height: 48,
                child: FilledButton(
                  onPressed: _busy ? null : _send,
                  style: FilledButton.styleFrom(
                    padding: EdgeInsets.zero,
                    backgroundColor: AppColors.amber,
                    foregroundColor: AppColors.ink,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: _busy
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.4, color: AppColors.ink))
                      : const Icon(Icons.arrow_upward),
                ),
              ),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _bubble(_Msg m) {
    final thinking = !m.user && m.text.isEmpty;
    return Align(
      alignment: m.user ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * .82),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: m.user ? AppColors.ink : (m.error ? AppColors.redSoft : Colors.white),
          borderRadius: BorderRadius.circular(14),
          border: m.user ? null : Border.all(color: m.error ? AppColors.red : AppColors.line),
        ),
        child: thinking
            ? Text(tr('Thinking…'), style: TextStyle(color: AppColors.grey, fontStyle: FontStyle.italic))
            : SelectableText(
                m.text.replaceAll('**', ''),
                style: TextStyle(
                  fontSize: 14.5,
                  height: 1.5,
                  color: m.user ? Colors.white : (m.error ? AppColors.redText : AppColors.ink),
                ),
              ),
      ),
    );
  }
}

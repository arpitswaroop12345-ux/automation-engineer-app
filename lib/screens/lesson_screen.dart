import 'package:material_ui/material_ui.dart';

import '../data/flow.dart';
import '../data/learner_profile.dart';
import '../data/modules.dart';
import '../data/tracks.dart';
import '../main.dart';
import '../services/app_data.dart';
import '../services/quiz_bank.dart';
import '../services/content_service.dart';
import '../theme.dart';
import '../widgets/body_text.dart';
import '../widgets/common.dart';
import '../widgets/formula_box.dart';
import 'study_more_screen.dart';
import '../widgets/dol_circuit.dart';
import '../widgets/part_animations.dart';
import '../widgets/photo_card.dart';
import '../l10n/lang.dart';

/// Lesson for one module, loaded from Firestore: Learn / Quiz / Notes.
/// Open with Navigator.pushNamed(context, Routes.lesson, arguments: module).
class LessonScreen extends StatefulWidget {
  const LessonScreen({super.key});

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  int _tab = 0;
  int _q = 0;
  int? _picked;
  int _score = 0;
  bool _saving = false;
  bool _started = false;
  LearningModule? _module;
  Future<Lesson?>? _lesson;

  /// Scrolls the Learn tab; with [_secKeys] it lets "In this chapter" jump to a subtopic.
  final _scroll = ScrollController();
  final _secKeys = <GlobalKey>[];

  GlobalKey _keyFor(int i) {
    while (_secKeys.length <= i) {
      _secKeys.add(GlobalKey());
    }
    return _secKeys[i];
  }

  /// Jumps to subtopic [i]. Far sections may not be built yet, so first scroll near it, then exactly to it.
  Future<void> _jumpTo(int i, int count) async {
    var ctx = _keyFor(i).currentContext;
    if (ctx == null && _scroll.hasClients) {
      final max = _scroll.position.maxScrollExtent;
      await _scroll.animateTo(max * (i + .3) / (count + 1), duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      await WidgetsBinding.instance.endOfFrame;
      ctx = _keyFor(i).currentContext;
    }
    if (ctx != null && ctx.mounted) {
      await Scrollable.ensureVisible(ctx, duration: const Duration(milliseconds: 300), curve: Curves.easeOut, alignment: .02);
    }
  }

  /// Other chapters in the same course, in reading order.
  List<LearningModule> _courseOf(LearningModule m) {
    final list = AppData.of(context).modulesOf(m.track)..sort((a, b) => a.number.compareTo(b.number));
    return list;
  }

  void _openModule(LearningModule target) => Navigator.pushNamed(context, Routes.lesson, arguments: target);

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// The current set of 5 questions from the shared question bank (see [QuizBank]); null until loaded.
  /// If it cannot be loaded, the lesson's own questions are used.
  List<BankQuestion>? _set;
  bool _aiBusy = false;
  bool _setTried = false;

  List<QuizQuestion> _quizOf(Lesson l) => _set == null ? l.quiz : [for (final b in _set!) b.q];

  /// Loads 5 questions this learner has not seen yet: saved ones first, the AI only when too few are left.
  Future<void> _newSet(Lesson l, {bool quiet = false}) async {
    setState(() {
      _aiBusy = true;
      _setTried = true;
    });
    final messenger = ScaffoldMessenger.of(context);
    try {
      final list = await QuizBank.next(l, learner: describeLearner(AppData.of(context).progress.profile));
      if (!mounted) return;
      setState(() {
        _set = list;
        _q = 0;
        _score = 0;
        _picked = null;
        _tab = 1;
      });
    } catch (e) {
      debugPrint('$e');
      if (!quiet) messenger.showSnackBar(SnackBar(content: Text(tr('AI could not make questions right now. Try again in a minute.'))));
    } finally {
      if (mounted) setState(() => _aiBusy = false);
    }
  }

  Widget _aiQuizButton(Lesson l) => AppButton(
    label: _set == null ? tr('New questions from AI') : tr('More new questions from AI'),
    leading: Icons.auto_awesome,
    background: Colors.white,
    outlined: true,
    loading: _aiBusy,
    onPressed: _aiBusy ? null : () => _newSet(l),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      final arg = ModalRoute.of(context)?.settings.arguments;
      _module = arg is LearningModule ? arg : AppData.of(context).current;
      if (_module != null) _lesson = ContentService.instance.lesson(_module!.id);
    }
  }

  Future<void> _finish() async {
    setState(() => _saving = true);
    final nav = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final already = AppData.of(context).progress.completed.contains(_module!.id);
    try {
      // Counted once in the daily activity, so re-finishing a module does not inflate the week chart.
      if (!already) await ContentService.instance.markComplete(_module!.id);
      messenger.showSnackBar(SnackBar(content: Text(trf('Module {n} complete.', {'n': _module!.number}))));
      nav.pop();
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(trf('Could not save progress: {e}', {'e': e}))));
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = _module;
    return Scaffold(
      body: SafeArea(
        child: m == null
            ? _message(tr('Nothing to continue — every free module is done.'))
            : FutureBuilder<Lesson?>(
                future: _lesson,
                builder: (context, snap) {
                  if (snap.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
                  if (snap.hasError) return _message(tr('Could not load this lesson. Check your internet connection.'));
                  final lesson = snap.data;
                  if (lesson == null) return _message(tr('This lesson has not been published yet.'));
                  return _body(m, lesson);
                },
              ),
      ),
    );
  }

  Widget _message(String text) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
        child: Row(
          children: [SquareIconButton(icon: Icons.arrow_back, tooltip: tr('Back'), onPressed: () => Navigator.pop(context))],
        ),
      ),
      Expanded(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Text(text, textAlign: TextAlign.center),
          ),
        ),
      ),
    ],
  );

  Widget _body(LearningModule m, Lesson lesson) {
    final quiz = _quizOf(lesson);
    final quizDone = _q >= quiz.length;
    final String nextLabel;
    final VoidCallback? next;
    if (_tab == 1 && !quizDone) {
      nextLabel = _q == quiz.length - 1 ? tr('See result') : tr('Next question');
      next = _picked == null
          ? null
          : () => setState(() {
              if (_picked == quiz[_q].correct) _score++;
              _q++;
              _picked = null;
            });
    } else if (_tab == 1 || quiz.isEmpty) {
      nextLabel = tr('Mark module complete');
      next = _saving ? null : _finish;
    } else {
      nextLabel = tr('Take the quiz');
      next = () => setState(() => _tab = 1);
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: Column(
            children: [
              Row(
                children: [
                  SquareIconButton(icon: Icons.arrow_back, tooltip: tr('Back to modules'), onPressed: () => Navigator.pop(context)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          trf('Module {n}', {'n': m.number}),
                          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.primary),
                        ),
                        const SizedBox(height: 2),
                        Text(lesson.title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _Segmented(labels: [tr('Learn'), tr('Quiz'), tr('Notes')], index: _tab, onChanged: (i) => setState(() => _tab = i)),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            controller: _scroll,
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            children: switch (_tab) {
              0 => _learn(lesson),
              1 => _quiz(lesson),
              _ => _notes(),
            },
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: AppColors.line)),
          ),
          child: Row(
            children: [
              AppButton(
                label: tr('Ask AI'),
                leading: Icons.auto_awesome,
                background: Colors.white,
                outlined: true,
                expand: false,
                onPressed: () => Navigator.pushNamed(context, Routes.ai, arguments: lesson),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppButton(label: nextLabel, loading: _saving, onPressed: next),
              ),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _learn(Lesson l) => [
    ..._buildsOn(l),
    Text(l.intro, style: const TextStyle(fontSize: 15, height: 1.55)),
    const SizedBox(height: 16),
    if (l.diagram == 'dol') ...[
      AppCard(
        padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const DolCircuit(),
            if (l.diagramCaption != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
                child: Text(l.diagramCaption!, style: const TextStyle(fontSize: 12, color: AppColors.grey)),
              ),
          ],
        ),
      ),
      const SizedBox(height: 16),
    ] else if (l.diagram != null && partAnimation(l.diagram!) != null) ...[
      AppCard(padding: const EdgeInsets.all(12), child: partAnimation(l.diagram!)!),
      const SizedBox(height: 16),
    ],
    if (l.sections.length >= 3) ...[
      _Contents([for (final s in l.sections) s.heading], onTap: (i) => _jumpTo(i, l.sections.length)),
      const SizedBox(height: 20),
    ],
    for (final (i, s) in l.sections.indexed) ...[
      // A clear line between subtopics, so each one reads as its own block.
      if (i > 0)
        const Padding(
          padding: EdgeInsets.only(bottom: 22),
          child: Divider(height: 1, thickness: 1, color: AppColors.line),
        ),
      Row(
        key: _keyFor(i),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: AppColors.ink, borderRadius: BorderRadius.circular(8)),
            child: Text(
              '${i + 1}',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.amber),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Text(s.heading, style: const TextStyle(fontSize: 17, height: 1.3, fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
      const SizedBox(height: 8),
      BodyText(s.body),
      if (PhotoCard.has(s.photo)) ...[const SizedBox(height: 12), PhotoCard(s.photo!)],
      for (final f in s.formulas) ...[const SizedBox(height: 10), FormulaBox(f)],
      if (s.diagram != null && partAnimation(s.diagram!) != null) ...[
        const SizedBox(height: 12),
        AppCard(padding: const EdgeInsets.all(12), child: partAnimation(s.diagram!)!),
        if (s.caption != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(s.caption!, style: const TextStyle(fontSize: 12.5, color: AppColors.grey, height: 1.4)),
          ),
      ],
      if (s.more.isNotEmpty) ...[
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: () => StudyMoreScreen.open(context, lesson: l, section: s, moduleNumber: _module?.number ?? 0),
            icon: const Icon(Icons.menu_book_rounded, size: 18),
            label: Text(tr('Study more')),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary),
              shape: const StadiumBorder(),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              visualDensity: VisualDensity.compact,
              textStyle: const TextStyle(fontFamily: appFont, fontFamilyFallback: appFontFallback, fontSize: 13.5, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
      const SizedBox(height: 22),
    ],
    if (l.steps.isNotEmpty) ...[
      Text(l.stepsTitle, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
      const SizedBox(height: 10),
      for (final (i, t) in l.steps.indexed) _Step(i + 1, t, i == 1 ? AppColors.amber : AppColors.ink, i == 1 ? AppColors.ink : Colors.white),
      const SizedBox(height: 6),
    ],
    if (l.safety != null)
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.amberSoft,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.amberLine),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.warning_amber_rounded, color: AppColors.amberText),
            const SizedBox(width: 12),
            Expanded(
              child: Text(l.safety!, style: const TextStyle(fontSize: 13, height: 1.5, color: AppColors.safetyText)),
            ),
          ],
        ),
      ),
    ..._upNext(),
  ];

  /// "Builds on": the earlier chapters this one uses. Tap one to go back and read it first.
  List<Widget> _buildsOn(Lesson l) {
    final m = _module;
    final need = prerequisites[l.moduleId];
    if (m == null || need == null) return const [];
    final all = AppData.of(context).modules;
    final items = [
      for (final (id, why) in need)
        if (all.where((x) => x.id == id).firstOrNull case final target?) (target, why),
    ];
    if (items.isEmpty) return const [];
    return [
      Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.account_tree_outlined, size: 17, color: AppColors.primary),
                const SizedBox(width: 6),
                Text(
                  tr('Builds on'),
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primary),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              tr('This chapter uses ideas from the chapters below, some from another course. Read them first if they are new to you.'),
              style: const TextStyle(fontSize: 12.5, color: AppColors.grey, height: 1.35),
            ),
            const SizedBox(height: 6),
            for (final (t, why) in items)
              InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => _openModule(t),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  child: Row(
                    children: [
                      Container(
                        width: 26,
                        height: 26,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(color: AppColors.blueSoft, borderRadius: BorderRadius.circular(7)),
                        child: Text(
                          t.track != m.track ? '↗' : '${t.number}',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.blueText),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (t.track != m.track)
                              Text(
                                trf('{course} · Module {n}', {'course': tr(trackById(t.track).title), 'n': t.number}),
                                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppColors.primary, height: 1.3),
                              ),
                            Text(t.title, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, height: 1.3)),
                            Text(tr(why), style: const TextStyle(fontSize: 12, color: AppColors.grey, height: 1.3)),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right, size: 20, color: AppColors.grey),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
      const SizedBox(height: 16),
    ];
  }

  /// "Up next": the following chapter of the same course, so reading flows on.
  List<Widget> _upNext() {
    final m = _module;
    if (m == null) return const [];
    final course = _courseOf(m);
    final i = course.indexWhere((x) => x.id == m.id);
    if (i < 0 || i + 1 >= course.length) return const [];
    final n = course[i + 1];
    return [
      const SizedBox(height: 20),
      InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _openModule(n),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: AppColors.ink, borderRadius: BorderRadius.circular(14)),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      trf('Up next · Module {n}', {'n': n.number}),
                      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.amber),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      n.title,
                      style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: Colors.white, height: 1.3),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      tr('Take the quiz first to check this chapter, then continue.'),
                      style: const TextStyle(fontSize: 12, color: Colors.white70, height: 1.3),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_rounded, color: AppColors.amber),
            ],
          ),
        ),
      ),
    ];
  }

  List<Widget> _quiz(Lesson lesson) {
    if (!_setTried) WidgetsBinding.instance.addPostFrameCallback((_) => mounted && !_setTried ? _newSet(lesson, quiet: true) : null);
    if (_set == null && (_aiBusy || !_setTried)) {
      return [
        const SizedBox(height: 40),
        const Center(child: CircularProgressIndicator()),
        const SizedBox(height: 14),
        Center(
          child: Text(tr('Getting your questions…'), style: const TextStyle(color: AppColors.grey)),
        ),
      ];
    }
    final quiz = _quizOf(lesson);
    if (quiz.isEmpty) return [Text(tr('No quiz for this module.')), const SizedBox(height: 16), _aiQuizButton(lesson)];
    if (_q >= quiz.length) {
      return [
        Text(
          sentence(tr('QUIZ RESULT')),
          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.primary),
        ),
        const SizedBox(height: 8),
        Text(trf('{score} of {total} correct', {'score': _score, 'total': quiz.length}), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () => setState(() {
              _q = 0;
              _score = 0;
              _picked = null;
            }),
            child: Text(tr('Try the quiz again')),
          ),
        ),
        const SizedBox(height: 8),
        _aiQuizButton(lesson),
        const SizedBox(height: 8),
        Text(
          tr('The AI makes a fresh set from this chapter every time, so you can keep practising.'),
          style: const TextStyle(fontSize: 12.5, color: AppColors.grey, height: 1.4),
        ),
      ];
    }
    final q = quiz[_q];
    final isAi = _set != null && _q < _set!.length && _set![_q].ai;
    return [
      Row(
        children: [
          Text(
            sentence(trf('QUESTION {n} OF {total}', {'n': _q + 1, 'total': quiz.length})),
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.primary),
          ),
          if (isAi) ...[
            const SizedBox(width: 8),
            const Icon(Icons.auto_awesome, size: 14, color: AppColors.amberText),
            const SizedBox(width: 3),
            Text(
              tr('AI-made'),
              style: const TextStyle(fontSize: 12, color: AppColors.amberText, fontWeight: FontWeight.w600),
            ),
          ],
        ],
      ),
      const SizedBox(height: 8),
      Text(q.question, style: const TextStyle(fontSize: 20, height: 1.3, fontWeight: FontWeight.w700)),
      const SizedBox(height: 14),
      for (final (i, text) in q.options.indexed) ...[
        _Option(
          letter: String.fromCharCode(65 + i),
          text: text,
          state: _picked == null
              ? _OptState.idle
              : i == q.correct
              ? _OptState.right
              : (i == _picked ? _OptState.wrong : _OptState.idle),
          onTap: _picked == null ? () => setState(() => _picked = i) : null,
        ),
        const SizedBox(height: 10),
      ],
      if (_picked != null)
        AppCard(
          radius: 12,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Text('${_picked == q.correct ? tr('Correct.') : tr('Not quite.')} ${q.explanation}', style: const TextStyle(fontSize: 14, height: 1.5)),
        ),
    ];
  }

  List<Widget> _notes() => [
    TextField(
      minLines: 8,
      maxLines: 14,
      decoration: InputDecoration(labelText: tr('My notes'), alignLabelWithHint: true, hintText: tr('Write what you want to remember…')),
    ),
    SizedBox(height: 8),
    Text(tr('Notes stay on this phone for now.'), style: TextStyle(fontSize: 12, color: AppColors.grey)),
  ];
}

class _Segmented extends StatelessWidget {
  const _Segmented({required this.labels, required this.index, required this.onChanged});
  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: AppColors.line, borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          for (final (i, l) in labels.indexed)
            Expanded(
              child: Material(
                color: i == index ? Colors.white : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => onChanged(i),
                  child: SizedBox(
                    height: 40,
                    child: Center(
                      child: Text(
                        l,
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: i == index ? AppColors.ink : AppColors.grey),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step(this.n, this.text, this.bg, this.fg);
  final int n;
  final String text;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
            child: Text('$n', style: TextStyle(fontSize: 13, color: fg)),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 14, height: 1.5))),
        ],
      ),
    );
  }
}

enum _OptState { idle, right, wrong }

class _Option extends StatelessWidget {
  const _Option({required this.letter, required this.text, required this.state, this.onTap});
  final String letter;
  final String text;
  final _OptState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (bg, border, fg, w) = switch (state) {
      _OptState.idle => (Colors.white, AppColors.muted, AppColors.ink, 1.0),
      _OptState.right => (AppColors.greenSoft, AppColors.green, AppColors.greenText, 2.0),
      _OptState.wrong => (AppColors.redSoft, AppColors.red, AppColors.redText, 2.0),
    };
    return Material(
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: border, width: w),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Text(
                letter,
                style: TextStyle(fontWeight: FontWeight.w500, color: fg),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(text, style: TextStyle(fontSize: 14, height: 1.4, color: fg)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "In this chapter": the subtopics of a lesson, numbered.
class _Contents extends StatelessWidget {
  const _Contents(this.items, {this.onTap});
  final List<String> items;

  /// Jumps to subtopic i.
  final ValueChanged<int>? onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
      decoration: BoxDecoration(color: AppColors.blueSoft, borderRadius: BorderRadius.circular(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            sentence(tr('IN THIS CHAPTER')),
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.blueText),
          ),
          const SizedBox(height: 8),
          for (final (i, t) in items.indexed)
            InkWell(
              onTap: onTap == null ? null : () => onTap!(i),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 24,
                      child: Text(
                        '${i + 1}.',
                        style: const TextStyle(fontSize: 13, color: AppColors.blueText, fontWeight: FontWeight.w700),
                      ),
                    ),
                    Expanded(
                      child: Text(t, style: const TextStyle(fontSize: 13.5, color: AppColors.blueText, height: 1.35)),
                    ),
                    if (onTap != null) const Icon(Icons.south_rounded, size: 15, color: AppColors.blueText),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

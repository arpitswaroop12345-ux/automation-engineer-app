import 'package:material_ui/material_ui.dart';

import '../l10n/lang.dart';
import '../services/jobs_service.dart';
import '../services/prep_service.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// Home → "Interview prep": the most asked topics for each type of job, for quick revision.
class InterviewPrepScreen extends StatelessWidget {
  const InterviewPrepScreen({super.key});

  static const _icons = {
    'plc': Icons.memory_outlined,
    'spm': Icons.precision_manufacturing_outlined,
    'fixture': Icons.handyman_outlined,
    'mechdesign': Icons.architecture_outlined,
    'cncop': Icons.settings_outlined,
    'cncprog': Icons.code,
    'production': Icons.factory_outlined,
    'elecmaint': Icons.build_circle_outlined,
    'elecdesign': Icons.electrical_services_outlined,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _Header(title: tr('Interview prep'), over: tr('Revise before the interview')),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  Text(
                    tr('Common questions for each type of job, with short model answers. '
                        'Pick your field, read the High-priority questions first, and tick the ones you can answer.'),
                    style: const TextStyle(fontSize: 14, height: 1.5, color: AppColors.grey),
                  ),
                  const SizedBox(height: 12),
                  const PredictedNote(),
                  const SizedBox(height: 14),
                  for (final (id, title) in PrepService.roles) ...[
                    AppCard(
                      radius: 18,
                      padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(builder: (_) => PrepCourseScreen(roleId: id)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(12)),
                            child: Icon(_icons[id] ?? Icons.work_outline, color: AppColors.primary),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(tr(title), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                          ),
                          const Icon(Icons.chevron_right, color: AppColors.grey),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The course for one job ([job]) or one type of job ([roleId]).
class PrepCourseScreen extends StatefulWidget {
  const PrepCourseScreen({super.key, this.job, this.roleId});
  final Job? job;
  final String? roleId;

  @override
  State<PrepCourseScreen> createState() => _PrepCourseScreenState();
}

class _PrepCourseScreenState extends State<PrepCourseScreen> {
  late final String _roleId = widget.roleId ?? PrepService.roleFor(widget.job!);
  PrepRole? _role;
  List<PrepQ> _qs = const [];
  Set<String> _known = {};
  final _open = <String>{};
  String _filter = 'h';
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final role = await PrepService.role(_roleId);
      final hr = await PrepService.role('hr');
      final known = await PrepService.known();
      if (!mounted) return;
      setState(() {
        _role = role;
        _qs = role == null ? const [] : PrepService.course(role, hr, job: widget.job);
        _known = known;
        _loading = false;
        _failed = role == null;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _failed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final job = widget.job;
    final title = job?.title ?? tr(PrepService.roles.firstWhere((r) => r.$1 == _roleId, orElse: () => (_roleId, _roleId)).$2);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _Header(title: title, over: job == null ? tr('Interview prep') : trf('Prepare for {company}', {'company': job.company})),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _failed
                  ? Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        tr('Could not load the questions. Check your internet and try again.'),
                        style: const TextStyle(color: AppColors.red),
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                      children: _body(),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _body() {
    final job = widget.job;
    final prep = job?.prep ?? const CompanyPrep();
    final role = _role!;
    final shown = _filter == 'all' ? _qs : _qs.where((q) => q.level == _filter).toList();
    final ready = _qs.where((q) => _known.contains(q.key)).length;
    return [
      const PredictedNote(),
      const SizedBox(height: 12),
      if (job != null) ...[
        _CompanyCard(job: job, prep: prep),
        const SizedBox(height: 12),
      ],
      _Block(
        icon: Icons.format_list_numbered,
        title: tr('How the interview usually goes'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, r) in (prep.rounds.isNotEmpty ? prep.rounds : role.rounds).indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: 22, child: Text('${i + 1}.', style: const TextStyle(fontWeight: FontWeight.w700))),
                    Expanded(child: Text(r, style: const TextStyle(fontSize: 13.5, height: 1.45))),
                  ],
                ),
              ),
            if (prep.rounds.isEmpty)
              Text(
                tr('Typical for this type of job; each company differs.'),
                style: const TextStyle(fontSize: 12, color: AppColors.grey),
              ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      if (prep.focus.isNotEmpty) ...[
        _Block(
          icon: Icons.center_focus_strong_outlined,
          title: tr('Revise these topics first'),
          child: Wrap(spacing: 6, runSpacing: 6, children: [for (final f in prep.focus) _chip(f, AppColors.amberSoft, AppColors.amberText)]),
        ),
        const SizedBox(height: 12),
      ],
      _Block(
        icon: Icons.event_note_outlined,
        title: tr('Study plan'),
        child: Text(
          tr('1 day left: read all High questions and say the answers aloud.\n'
              '3 days: High and Medium, and prepare your project story with numbers.\n'
              '7 days: everything, plus revise the related lessons in the Learn tab.'),
          style: const TextStyle(fontSize: 13.5, height: 1.55),
        ),
      ),
      const SizedBox(height: 16),
      Row(
        children: [
          Expanded(
            child: Text(
              trf('{n} questions', {'n': _qs.length}),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
          ),
          Text(
            trf('{a} of {b} ready', {'a': ready, 'b': _qs.length}),
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.green),
          ),
        ],
      ),
      const SizedBox(height: 8),
      ProgressBar(value: _qs.isEmpty ? 0 : ready / _qs.length),
      const SizedBox(height: 10),
      Wrap(
        spacing: 8,
        children: [
          for (final (k, label) in [('h', tr('High')), ('m', tr('Medium')), ('l', tr('Low')), ('all', tr('All'))])
            ChoiceChip(
              label: Text(k == 'all' ? label : '$label (${_qs.where((q) => q.level == k).length})'),
              selected: _filter == k,
              onSelected: (_) => setState(() => _filter = k),
            ),
        ],
      ),
      const SizedBox(height: 10),
      if (shown.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(tr('No questions at this level.'), style: const TextStyle(color: AppColors.grey)),
        ),
      for (final q in shown) ...[_question(q), const SizedBox(height: 8)],
      const SizedBox(height: 12),
      Text(
        tr('These are likely questions based on the job post, the company and what candidates report. '
            'An interview can still include other questions.'),
        style: const TextStyle(fontSize: 12, height: 1.45, color: AppColors.grey),
      ),
    ];
  }

  Widget _question(PrepQ q) {
    final open = _open.contains(q.key);
    final known = _known.contains(q.key);
    final (srcLabel, srcBg, srcFg) = switch (q.source) {
      PrepSource.reported => (tr('Reported by candidates'), AppColors.redSoft, AppColors.redText),
      PrepSource.jobPost => (tr('From the job post'), AppColors.amberSoft, AppColors.amberText),
      PrepSource.role => (tr('Common for this role'), AppColors.ground, AppColors.grey),
    };
    return AppCard(
      radius: 16,
      padding: const EdgeInsets.fromLTRB(14, 12, 8, 10),
      borderColor: known ? AppColors.green : Colors.transparent,
      onTap: () => setState(() => open ? _open.remove(q.key) : _open.add(q.key)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    _chip(
                      switch (q.level) { 'h' => tr('High'), 'l' => tr('Low'), _ => tr('Medium') },
                      q.level == 'h' ? AppColors.primarySoft : AppColors.ground,
                      q.level == 'h' ? AppColors.primaryDark : AppColors.grey,
                    ),
                    _chip(srcLabel, srcBg, srcFg),
                    if (q.topic.isNotEmpty) _chip(q.topic, Colors.white, AppColors.grey),
                  ],
                ),
              ),
              IconButton(
                tooltip: tr('I can answer this'),
                visualDensity: VisualDensity.compact,
                icon: Icon(known ? Icons.check_circle : Icons.radio_button_unchecked, color: known ? AppColors.green : AppColors.muted),
                onPressed: () {
                  setState(() => known ? _known.remove(q.key) : _known.add(q.key));
                  PrepService.setKnown(q.key, !known);
                },
              ),
            ],
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: Text(q.q, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, height: 1.35)),
          ),
          const SizedBox(height: 6),
          if (open)
            Padding(
              padding: const EdgeInsets.only(right: 6, bottom: 4),
              child: Text(q.a.isEmpty ? tr('Prepare your own answer for this one.') : q.a, style: const TextStyle(fontSize: 14, height: 1.55)),
            )
          else
            Text(tr('Tap to see the answer'), style: const TextStyle(fontSize: 12.5, color: AppColors.primary, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _CompanyCard extends StatelessWidget {
  const _CompanyCard({required this.job, required this.prep});
  final Job job;
  final CompanyPrep prep;

  @override
  Widget build(BuildContext context) {
    final skills = [...job.skills, ...job.software];
    final String about;
    if (prep.agency) {
      about = tr('This job was posted by a recruitment agency and the hiring company is not named, so this course is built from the job post and the questions usually asked for this type of job.');
    } else if (prep.about.isNotEmpty) {
      about = prep.about;
    } else {
      about = tr('We found little public information about this company. This course is built from the job post and the questions usually asked for this type of job.');
    }
    return _Block(
      icon: Icons.apartment_outlined,
      title: job.company,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(about, style: const TextStyle(fontSize: 13.5, height: 1.5)),
          if (prep.whyUs.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(tr('For "Why do you want to join us?"'), style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.primary)),
            const SizedBox(height: 2),
            Text(prep.whyUs, style: const TextStyle(fontSize: 13.5, height: 1.5)),
          ],
          const SizedBox(height: 10),
          Text(
            [job.location, job.experience].where((s) => s.isNotEmpty).join(' · '),
            style: const TextStyle(fontSize: 12.5, color: AppColors.grey),
          ),
          if (skills.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(tr('The job post asks for'), style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.grey)),
            const SizedBox(height: 4),
            Wrap(spacing: 6, runSpacing: 6, children: [for (final s in skills.take(10)) _chip(s, AppColors.ground, AppColors.ink)]),
          ],
          if (prep.sources.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              trf('Sources: {s}', {'s': prep.sources.join(', ')}),
              style: const TextStyle(fontSize: 11.5, color: AppColors.grey),
            ),
          ],
        ],
      ),
    );
  }
}

class _Block extends StatelessWidget {
  const _Block({required this.icon, required this.title, required this.child});
  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => AppCard(
    radius: 18,
    padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: AppColors.primary),
            const SizedBox(width: 8),
            Expanded(child: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700))),
          ],
        ),
        const SizedBox(height: 8),
        child,
      ],
    ),
  );
}

class _Header extends StatelessWidget {
  const _Header({required this.title, required this.over});
  final String title, over;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SquareIconButton(icon: Icons.arrow_back, tooltip: tr('Back'), onPressed: () => Navigator.pop(context)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(over, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.primary)),
              const SizedBox(height: 2),
              Text(title, style: const TextStyle(fontSize: 19, height: 1.25, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ],
    ),
  );
}

Widget _chip(String s, Color bg, Color fg) => Container(
  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
  decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8), border: bg == Colors.white ? Border.all(color: AppColors.line) : null),
  child: Text(s, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: fg)),
);

/// Honest notice at the top of interview prep: the questions are predicted from public sources, and
/// freshers are asked mostly about their own resume.
class PredictedNote extends StatelessWidget {
  const PredictedNote({super.key});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
    decoration: BoxDecoration(
      color: AppColors.amberSoft,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.amberLine),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(padding: EdgeInsets.only(top: 1), child: Icon(Icons.info_outline, size: 18, color: AppColors.amberText)),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(tr('These questions are predicted, not confirmed'),
                  style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.amberText)),
              const SizedBox(height: 4),
              Text(
                tr('We researched them on the internet. No company has confirmed it will ask these exact questions, '
                    'so use them for practice, not as the real question paper.'),
                style: const TextStyle(fontSize: 12.5, height: 1.45, color: AppColors.amberText),
              ),
              const SizedBox(height: 8),
              Text(
                tr('Fresher? Most questions will come from your resume. Prepare every line of it: your projects, '
                    'internship, final-year project, skills and software you have listed.'),
                style: const TextStyle(fontSize: 12.5, height: 1.45, fontWeight: FontWeight.w600, color: AppColors.amberText),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

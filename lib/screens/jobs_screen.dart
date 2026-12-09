import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/lang.dart';
import '../services/auth_service.dart';
import '../services/jobs_service.dart';
import 'interview_prep_screen.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// Jobs tab: design, automation, SPM, production and electrical jobs found on LinkedIn and Naukri.
/// We are not the recruiter; each card links to the original post, where the learner applies.
class JobsScreen extends StatefulWidget {
  const JobsScreen({super.key});

  @override
  State<JobsScreen> createState() => _JobsScreenState();
}

class _JobsScreenState extends State<JobsScreen> {
  late final Stream<List<Job>> _jobs = JobsService.jobs();
  String? _category, _skill, _software, _location;
  int? _years;
  final _search = TextEditingController();

  static const _expChoices = [
    (0, 'Fresher'),
    (1, '1 yr'),
    (2, '2 yrs'),
    (3, '3 yrs'),
    (5, '5 yrs'),
    (8, '8+ yrs'),
  ];

  @override
  void initState() {
    super.initState();
    _search.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<Job> _filter(List<Job> all) {
    final q = _search.text.trim().toLowerCase();
    return [
      for (final j in all)
        if ((_category == null || j.category == _category) &&
            (_skill == null || j.skills.contains(_skill)) &&
            (_software == null || j.software.contains(_software)) &&
            (_location == null ||
                j.location.toLowerCase().contains(_location!.toLowerCase())) &&
            (_years == null || j.fitsExperience(_years!)) &&
            (q.isEmpty ||
                '${j.title} ${j.company} ${j.location} ${j.skills.join(' ')} ${j.software.join(' ')}'
                    .toLowerCase()
                    .contains(q)))
          j,
    ];
  }

  static List<String> _distinct(Iterable<String> xs) {
    final m = <String, int>{};
    for (final x in xs) {
      if (x.trim().isNotEmpty) m[x.trim()] = (m[x.trim()] ?? 0) + 1;
    }
    return m.keys.toList()..sort((a, b) => m[b]!.compareTo(m[a]!));
  }

  /// City part of a location ("Pune, Maharashtra" → "Pune").
  static String _city(String loc) => loc.split(',').first.trim();

  Future<void> _pick(
    String title,
    List<String> options,
    String? current,
    ValueChanged<String?> set,
  ) async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      constraints: BoxConstraints(
        minWidth: MediaQuery.sizeOf(context).width,
        maxHeight: MediaQuery.sizeOf(context).height * 0.75,
      ),
      builder: (ctx) => _PickSheet(title: title, options: options, current: current),
    );
    if (picked != null) setState(() => set(picked.isEmpty ? null : picked));
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: StreamBuilder<List<Job>>(
        stream: _jobs,
        builder: (context, snap) {
          final all = snap.data ?? const <Job>[];
          final shown = _filter(all);
          final filtersOn = [
            _category,
            _skill,
            _software,
            _location,
            _years,
          ].where((x) => x != null).length;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      tr('Jobs'),
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (AuthService.isAdmin)
                    FilledButton.icon(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => const AddJobScreen(),
                        ),
                      ),
                      icon: const Icon(Icons.add),
                      label: const Text('Add job'),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                tr(
                  'Automation, SPM, design, production and electrical jobs posted on LinkedIn and Naukri. Tap a job to open the post and apply there.',
                ),
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.grey,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _search,
                decoration: InputDecoration(
                  hintText: tr('Search title, company, skill'),
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _search.text.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: _search.clear,
                        ),
                  filled: true,
                  fillColor: Colors.white,
                  isDense: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _chip(
                      tr('All'),
                      _category == null,
                      () => setState(() => _category = null),
                    ),
                    for (final c in Job.categories)
                      _chip(
                        tr(c),
                        _category == c,
                        () => setState(
                          () => _category = _category == c ? null : c,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _filterButton(
                    Icons.handyman_outlined,
                    tr('Skill'),
                    _skill,
                    () => _pick(
                      tr('Skill'),
                      _distinct(all.expand((j) => j.skills)),
                      _skill,
                      (v) => _skill = v,
                    ),
                  ),
                  _filterButton(
                    Icons.computer_outlined,
                    tr('Software'),
                    _software,
                    () => _pick(
                      tr('Software'),
                      _distinct(all.expand((j) => j.software)),
                      _software,
                      (v) => _software = v,
                    ),
                  ),
                  _filterButton(
                    Icons.place_outlined,
                    tr('Location'),
                    _location,
                    () => _pick(
                      tr('Location'),
                      _distinct(all.map((j) => _city(j.location))),
                      _location,
                      (v) => _location = v,
                    ),
                  ),
                  _filterButton(
                    Icons.work_history_outlined,
                    tr('Experience'),
                    _years == null
                        ? null
                        : _expChoices.firstWhere((e) => e.$1 == _years).$2,
                    () => _pick(
                      tr('Your experience'),
                      [for (final e in _expChoices) e.$2],
                      _years == null
                          ? null
                          : _expChoices.firstWhere((e) => e.$1 == _years).$2,
                      (v) => _years = v == null
                          ? null
                          : _expChoices.firstWhere((e) => e.$2 == v).$1,
                    ),
                  ),
                  if (filtersOn > 0)
                    TextButton(
                      onPressed: () => setState(() {
                        _category = _skill = _software = _location = null;
                        _years = null;
                      }),
                      child: Text(tr('Clear filters')),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              if (snap.hasError)
                Text(
                  tr('Could not load jobs. Check your internet and try again.'),
                  style: const TextStyle(color: AppColors.red),
                )
              else if (!snap.hasData)
                const Padding(
                  padding: EdgeInsets.all(30),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (shown.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 30),
                  child: Text(
                    all.isEmpty
                        ? tr('No jobs yet. New jobs are added every few hours.')
                        : tr('No job matches these filters.'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.grey, height: 1.4),
                  ),
                )
              else ...[
                Text(
                  trf('{n} jobs', {'n': shown.length}),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.grey,
                  ),
                ),
                const SizedBox(height: 8),
                for (final j in shown) ...[
                  _JobCard(j),
                  const SizedBox(height: 10),
                ],
              ],
              const SizedBox(height: 10),
              Text(
                tr(
                  'We are not the recruiter and do not take any fee. We only share links to jobs that companies posted on LinkedIn and Naukri; you apply on that site. Check every job yourself before you share your details.',
                ),
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.grey,
                  height: 1.45,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) => Padding(
    padding: const EdgeInsets.only(right: 8),
    child: ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      selectedColor: AppColors.primary,
      backgroundColor: Colors.white,
      labelStyle: TextStyle(
        color: selected ? Colors.white : AppColors.ink,
        fontWeight: FontWeight.w600,
      ),
      side: BorderSide(color: selected ? AppColors.primary : AppColors.line),
      onSelected: (_) => onTap(),
    ),
  );

  Widget _filterButton(
    IconData icon,
    String label,
    String? value,
    VoidCallback onTap,
  ) => ActionChip(
    avatar: Icon(
      icon,
      size: 18,
      color: value == null ? AppColors.grey : AppColors.primary,
    ),
    label: Text(value == null ? label : '$label: $value'),
    backgroundColor: value == null ? Colors.white : AppColors.primarySoft,
    side: BorderSide(color: value == null ? AppColors.line : AppColors.primary),
    labelStyle: TextStyle(
      color: value == null ? AppColors.ink : AppColors.primaryDark,
      fontWeight: FontWeight.w600,
    ),
    onPressed: onTap,
  );
}

class _JobCard extends StatelessWidget {
  const _JobCard(this.j);
  final Job j;

  Future<void> _open(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    if (!await JobsService.open(j.url)) {
      await Clipboard.setData(ClipboardData(text: j.url));
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            tr(
              'Could not open the link. It is copied; paste it in your browser.',
            ),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tags = [...j.skills, ...j.software];
    return AppCard(
      radius: 18,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      onTap: () => _open(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  j.title,
                  style: const TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.amberSoft,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  tr(j.category),
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.amberText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            j.company,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.blueText,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 14,
            runSpacing: 4,
            children: [
              _info(Icons.place_outlined, j.location),
              _info(Icons.work_history_outlined, j.experience),
              if (j.postedOn.isNotEmpty)
                _info(Icons.event_outlined, j.postedOn),
            ],
          ),
          if (tags.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final t in tags.take(8))
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.ground,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      t,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(builder: (_) => PrepCourseScreen(job: j)),
              ),
              icon: const Icon(Icons.school_outlined, size: 18),
              label: Text(tr('Prepare for this job')),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Text(
                  j.source.isEmpty
                      ? ''
                      : trf('Posted on {site}', {'site': j.source}),
                  style: const TextStyle(fontSize: 12, color: AppColors.grey),
                ),
              ),
              if (AuthService.isAdmin)
                IconButton(
                  tooltip: 'Delete',
                  icon: const Icon(Icons.delete_outline, color: AppColors.red),
                  onPressed: () => JobsService.delete(j.id),
                ),
              FilledButton.tonalIcon(
                onPressed: () => _open(context),
                icon: const Icon(Icons.open_in_new, size: 18),
                label: Text(
                  j.source.isEmpty
                      ? tr('Apply')
                      : trf('Apply on {site}', {'site': j.source}),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _info(IconData icon, String text) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 15, color: AppColors.grey),
      const SizedBox(width: 4),
      Text(text, style: const TextStyle(fontSize: 13, color: AppColors.grey)),
    ],
  );
}

/// Admin: add a job by hand from a LinkedIn / Naukri post.
class AddJobScreen extends StatefulWidget {
  const AddJobScreen({super.key});

  @override
  State<AddJobScreen> createState() => _AddJobScreenState();
}

class _AddJobScreenState extends State<AddJobScreen> {
  final _f = {
    for (final k in [
      'title',
      'company',
      'location',
      'url',
      'expMin',
      'expMax',
      'skills',
      'software',
      'postedOn',
    ])
      k: TextEditingController(),
  };
  String _category = 'Automation', _source = 'LinkedIn';
  bool _busy = false;

  @override
  void dispose() {
    for (final c in _f.values) {
      c.dispose();
    }
    super.dispose();
  }

  List<String> _list(String k) => [
    for (final x in _f[k]!.text.split(','))
      if (x.trim().isNotEmpty) x.trim(),
  ];

  Future<void> _save() async {
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    final url = _f['url']!.text.trim();
    if (_f['title']!.text.trim().isEmpty ||
        _f['company']!.text.trim().isEmpty ||
        !url.startsWith('https://')) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Title, company and an https:// link are needed.'),
        ),
      );
      return;
    }
    setState(() => _busy = true);
    try {
      await JobsService.add(
        Job(
          id: '',
          title: _f['title']!.text.trim(),
          company: _f['company']!.text.trim(),
          location: _f['location']!.text.trim(),
          url: url,
          category: _category,
          expMin: int.tryParse(_f['expMin']!.text.trim()) ?? 0,
          expMax: int.tryParse(_f['expMax']!.text.trim()) ?? 0,
          skills: _list('skills'),
          software: _list('software'),
          source: _source,
          postedOn: _f['postedOn']!.text.trim(),
        ),
      );
      messenger.showSnackBar(const SnackBar(content: Text('Job added.')));
      nav.pop();
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Could not add: $e')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _field(String k, String label, {String? hint, TextInputType? type}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
          controller: _f[k],
          keyboardType: type,
          decoration: InputDecoration(
            labelText: label,
            hintText: hint,
            border: const OutlineInputBorder(),
            isDense: true,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add job')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _field(
            'url',
            'Link to the post',
            hint: 'https://www.linkedin.com/jobs/view/…',
            type: TextInputType.url,
          ),
          _field('title', 'Job title', hint: 'Design Engineer – SPM'),
          _field('company', 'Company'),
          _field('location', 'Location', hint: 'Pune, Maharashtra'),
          Row(
            children: [
              Expanded(
                child: _field(
                  'expMin',
                  'Experience from (yrs)',
                  type: TextInputType.number,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _field(
                  'expMax',
                  'to (yrs, 0 = no limit)',
                  type: TextInputType.number,
                ),
              ),
            ],
          ),
          _field(
            'skills',
            'Skills (comma separated)',
            hint: 'Machine design, GD&T, Pneumatics',
          ),
          _field(
            'software',
            'Software (comma separated)',
            hint: 'SolidWorks, AutoCAD',
          ),
          _field('postedOn', 'Posted on (as on the site)', hint: '2026-12-07'),
          const Text('Category', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            children: [
              for (final c in Job.categories)
                ChoiceChip(
                  label: Text(c),
                  selected: _category == c,
                  onSelected: (_) => setState(() => _category = c),
                ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Posted on site',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            children: [
              for (final s in ['LinkedIn', 'Naukri', 'Company site'])
                ChoiceChip(
                  label: Text(s),
                  selected: _source == s,
                  onSelected: (_) => setState(() => _source = s),
                ),
            ],
          ),
          const SizedBox(height: 20),
          AppButton(
            label: 'Save job',
            loading: _busy,
            onPressed: _busy ? null : _save,
          ),
        ],
      ),
    );
  }
}


/// Bottom sheet with a search box and the choices as chips. The search box appears when there
/// are more than 8 choices; typing filters the chips (any part of the word, any case).
class _PickSheet extends StatefulWidget {
  const _PickSheet({required this.title, required this.options, required this.current});
  final String title;
  final List<String> options;
  final String? current;

  @override
  State<_PickSheet> createState() => _PickSheetState();
}

class _PickSheetState extends State<_PickSheet> {
  String q = '';

  @override
  Widget build(BuildContext context) {
    final words = q.trim().toLowerCase();
    final shown = words.isEmpty ? widget.options : widget.options.where((o) => o.toLowerCase().contains(words)).toList();
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            if (widget.options.length > 8) ...[
              TextField(
                onChanged: (v) => setState(() => q = v),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: trf('Search {what}', {'what': widget.title.toLowerCase()}),
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: q.isEmpty
                      ? null
                      : IconButton(icon: const Icon(Icons.close), tooltip: tr('Clear'), onPressed: () => setState(() => q = '')),
                  isDense: true,
                  filled: true,
                  fillColor: AppColors.ground,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 12),
            ],
            if (widget.options.isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(tr('No choices yet. They appear when the job list has loaded.'), style: const TextStyle(color: AppColors.grey)),
              ),
            if (widget.options.isNotEmpty && shown.isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(trf('Nothing matches "{q}".', {'q': q.trim()}), style: const TextStyle(color: AppColors.grey)),
              ),
            Flexible(
              child: SingleChildScrollView(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (words.isEmpty)
                      ChoiceChip(
                        label: Text(tr('Any')),
                        selected: widget.current == null,
                        onSelected: (_) => Navigator.pop(context, ''),
                      ),
                    for (final o in shown)
                      ChoiceChip(
                        label: Text(o),
                        selected: widget.current == o,
                        onSelected: (_) => Navigator.pop(context, o),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

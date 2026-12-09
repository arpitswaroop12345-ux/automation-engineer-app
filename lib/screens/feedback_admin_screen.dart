import 'package:material_ui/material_ui.dart';

import '../services/feedback_service.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// Admin only: who may send reports, and the reports themselves.
class FeedbackAdminScreen extends StatefulWidget {
  const FeedbackAdminScreen({super.key});

  @override
  State<FeedbackAdminScreen> createState() => _FeedbackAdminScreenState();
}

class _FeedbackAdminScreenState extends State<FeedbackAdminScreen> {
  int _tab = 0;
  FeedbackStatus? _filter;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ground,
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(children: [
              SquareIconButton(icon: Icons.arrow_back, tooltip: 'Back', onPressed: () => Navigator.pop(context)),
              const SizedBox(width: 12),
              const Expanded(child: Text('Feedback', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700))),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 0, label: Text('Reports'), icon: Icon(Icons.inbox_outlined)),
                ButtonSegment(value: 1, label: Text('Testers'), icon: Icon(Icons.group_outlined)),
              ],
              selected: {_tab},
              onSelectionChanged: (s) => setState(() => _tab = s.first),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(child: _tab == 0 ? _reports() : const _Testers()),
        ]),
      ),
    );
  }

  Widget _reports() => StreamBuilder<List<FeedbackReport>>(
        stream: FeedbackService.instance.reports(),
        builder: (context, snap) {
          if (snap.hasError) return Center(child: Text('Could not load: ${snap.error}'));
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final all = snap.data!;
          final list = _filter == null ? all : all.where((r) => r.status == _filter).toList();
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(children: [
                  _chip('All (${all.length})', _filter == null, () => setState(() => _filter = null)),
                  for (final s in FeedbackStatus.values)
                    _chip('${s.label} (${all.where((r) => r.status == s).length})', _filter == s, () => setState(() => _filter = s)),
                ]),
              ),
              const SizedBox(height: 10),
              if (list.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 40),
                  child: Center(child: Text('No reports here.', style: TextStyle(color: AppColors.grey))),
                ),
              for (final r in list)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => _ReportDetail(r))),
                    child: AppCard(
                      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        if (r.shot != null)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: Image.memory(r.shot!, width: 54, height: 96, fit: BoxFit.cover),
                          ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Row(children: [
                              Icon(r.type.icon, size: 16),
                              const SizedBox(width: 6),
                              Text(r.type.label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                              const Spacer(),
                              _StatusPill(r.status),
                            ]),
                            const SizedBox(height: 6),
                            Text(r.text, maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14, height: 1.35)),
                            const SizedBox(height: 6),
                            Text('${r.email} · ${_when(r.createdAt)}', style: const TextStyle(fontSize: 12, color: AppColors.grey)),
                          ]),
                        ),
                      ]),
                    ),
                  ),
                ),
            ],
          );
        },
      );

  Widget _chip(String label, bool on, VoidCallback onTap) => Padding(
        padding: const EdgeInsets.only(right: 8),
        child: ChoiceChip(label: Text(label), selected: on, onSelected: (_) => onTap()),
      );
}

String _when(DateTime? t) {
  if (t == null) return 'just now';
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(t.day)}/${two(t.month)}/${t.year} ${two(t.hour)}:${two(t.minute)}';
}

class _StatusPill extends StatelessWidget {
  const _StatusPill(this.s);
  final FeedbackStatus s;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (s) {
      FeedbackStatus.fresh => (AppColors.amberSoft, AppColors.amberText),
      FeedbackStatus.checking => (AppColors.blueSoft, AppColors.blueText),
      FeedbackStatus.fixed => (AppColors.greenSoft, AppColors.greenText),
      FeedbackStatus.notABug => (AppColors.inkSoft, AppColors.grey),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(s.label, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: fg)),
    );
  }
}

class _ReportDetail extends StatefulWidget {
  const _ReportDetail(this.r);
  final FeedbackReport r;

  @override
  State<_ReportDetail> createState() => _ReportDetailState();
}

class _ReportDetailState extends State<_ReportDetail> {
  late final _note = TextEditingController(text: widget.r.adminNote);
  late FeedbackStatus _status = widget.r.status;
  bool _saving = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await FeedbackService.instance.setStatus(widget.r.id, _status, note: _note.text.trim());
      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Save failed: $e')));
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Delete this report?'),
        content: const Text('It is removed from the cloud and cannot be brought back.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Delete')),
        ],
      ),
    );
    if (ok != true) return;
    await FeedbackService.instance.delete(widget.r.id);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.r;
    return Scaffold(
      backgroundColor: AppColors.ground,
      appBar: AppBar(
        title: Text(r.type.label),
        actions: [IconButton(icon: const Icon(Icons.delete_outline), tooltip: 'Delete', onPressed: _delete)],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          if (r.shot != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: InteractiveViewer(maxScale: 4, child: Image.memory(r.shot!, fit: BoxFit.contain)),
            ),
          const SizedBox(height: 14),
          SelectableText(r.text, style: const TextStyle(fontSize: 15, height: 1.5)),
          const SizedBox(height: 12),
          _info('From', r.email),
          _info('When', _when(r.createdAt)),
          _info('Screen', r.screen),
          _info('Device', r.device),
          _info('Report id', r.id),
          const SizedBox(height: 16),
          const Text('Status', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final s in FeedbackStatus.values)
              ChoiceChip(label: Text(s.label), selected: _status == s, onSelected: (_) => setState(() => _status = s)),
          ]),
          const SizedBox(height: 12),
          TextField(
            controller: _note,
            minLines: 2,
            maxLines: 5,
            decoration: const InputDecoration(labelText: 'Admin note (what was checked or fixed)', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 16),
          AppButton(label: 'Save', loading: _saving, onPressed: _save),
        ],
      ),
    );
  }

  Widget _info(String k, String v) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 82, child: Text(k, style: const TextStyle(fontSize: 13, color: AppColors.grey))),
          Expanded(child: SelectableText(v, style: const TextStyle(fontSize: 13))),
        ]),
      );
}

class _Testers extends StatefulWidget {
  const _Testers();

  @override
  State<_Testers> createState() => _TestersState();
}

class _TestersState extends State<_Testers> {
  final _email = TextEditingController();
  late final Stream<List<String>> _testers = FeedbackService.instance.testers();
  late final Stream<List<AppUser>> _users = FeedbackService.instance.appUsers();
  final _busy = <String>{};

  @override
  void initState() {
    super.initState();
    _email.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _add([String? email]) async {
    final e = (email ?? _email.text).trim();
    final messenger = ScaffoldMessenger.of(context);
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(e)) {
      messenger.showSnackBar(const SnackBar(content: Text('Pick a user from the list, or type a full e-mail address.')));
      return;
    }
    setState(() => _busy.add(e));
    try {
      await FeedbackService.instance.addTester(e);
      if (email == null) _email.clear();
      messenger.showSnackBar(SnackBar(content: Text('$e is now a tester.')));
    } catch (err) {
      messenger.showSnackBar(SnackBar(content: Text('Could not add: $err')));
    } finally {
      if (mounted) setState(() => _busy.remove(e));
    }
  }

  static String _ago(DateTime? t) {
    if (t == null) return '';
    final d = DateTime.now().difference(t);
    if (d.inMinutes < 60) return 'active ${d.inMinutes} min ago';
    if (d.inHours < 24) return 'active ${d.inHours} h ago';
    return 'active ${d.inDays} d ago';
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<String>>(
      stream: _testers,
      builder: (context, tSnap) {
        final testers = tSnap.data ?? const <String>[];
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            const Text(
              'Testers see the floating bug button on every screen and can send reports. '
              'Search a user below by name or e-mail and tap Make tester. You (admin) always see it.',
              style: TextStyle(fontSize: 13.5, color: AppColors.grey, height: 1.45),
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: TextField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  onSubmitted: (_) => _add(),
                  decoration: InputDecoration(
                    hintText: 'Search name or e-mail',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _email.text.isEmpty
                        ? null
                        : IconButton(icon: const Icon(Icons.close), tooltip: 'Clear', onPressed: _email.clear),
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(onPressed: _add, child: const Text('Allow')),
            ]),
            const SizedBox(height: 16),
            _heading('Testers (${testers.length})'),
            if (testers.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: Text('No testers yet.', style: TextStyle(color: AppColors.grey)),
              ),
            for (final e in testers)
              Card(
                elevation: 0,
                color: Colors.white,
                child: ListTile(
                  leading: const Icon(Icons.verified_user_outlined, color: AppColors.primary),
                  title: Text(e),
                  trailing: IconButton(
                    icon: const Icon(Icons.remove_circle_outline),
                    tooltip: 'Remove access',
                    onPressed: () => FeedbackService.instance.removeTester(e),
                  ),
                ),
              ),
            const SizedBox(height: 16),
            StreamBuilder<List<AppUser>>(
              stream: _users,
              builder: (context, uSnap) {
                if (uSnap.hasError) return Text('Could not load users: ${uSnap.error}');
                if (!uSnap.hasData) return const Padding(padding: EdgeInsets.all(20), child: Center(child: CircularProgressIndicator()));
                final q = _email.text.trim().toLowerCase();
                final all = uSnap.data!.where((u) => !testers.contains(u.email)).toList();
                final shown = all.where((u) => u.matches(q)).toList();
                return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  _heading(q.isEmpty ? 'People using the app (${all.length})' : 'Matches (${shown.length})'),
                  if (shown.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 10),
                      child: Text('Nobody found. They must sign in to the app once, or type their full e-mail and tap Allow.',
                          style: TextStyle(color: AppColors.grey, height: 1.4)),
                    ),
                  for (final u in shown.take(100))
                    Card(
                      elevation: 0,
                      color: Colors.white,
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppColors.primarySoft,
                          child: Text(
                            (u.name.isNotEmpty ? u.name : u.email).substring(0, 1).toUpperCase(),
                            style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700),
                          ),
                        ),
                        title: Text(u.name.isNotEmpty ? u.name : u.email, overflow: TextOverflow.ellipsis),
                        subtitle: Text(
                          [if (u.name.isNotEmpty) u.email, _ago(u.lastSeen)].where((x) => x.isNotEmpty).join('\n'),
                          style: const TextStyle(fontSize: 12.5, height: 1.35),
                        ),
                        isThreeLine: u.name.isNotEmpty && u.lastSeen != null,
                        trailing: _busy.contains(u.email)
                            ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2))
                            : FilledButton.tonal(onPressed: () => _add(u.email), child: const Text('Make tester')),
                      ),
                    ),
                ]);
              },
            ),
          ],
        );
      },
    );
  }

  Widget _heading(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(t, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.grey)),
      );
}

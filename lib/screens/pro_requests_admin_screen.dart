import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import '../services/pro_access_service.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// Admin only: requests for Pro access from testers. Approve gives the user Pro at once.
class ProRequestsAdminScreen extends StatefulWidget {
  const ProRequestsAdminScreen({super.key});

  @override
  State<ProRequestsAdminScreen> createState() => _ProRequestsAdminScreenState();
}

class _ProRequestsAdminScreenState extends State<ProRequestsAdminScreen> {
  late final Stream<List<ProRequest>> _all = ProAccessService.instance.all();
  final _busy = <String>{};

  Future<void> _run(String uid, Future<void> Function() action, String done) async {
    setState(() => _busy.add(uid));
    try {
      await action();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(done)));
    } on FirebaseException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed: ${e.message ?? e.code}')));
    } finally {
      if (mounted) setState(() => _busy.remove(uid));
    }
  }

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
              const Expanded(child: Text('Pro access requests', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700))),
            ]),
          ),
          Expanded(
            child: StreamBuilder<List<ProRequest>>(
              stream: _all,
              builder: (context, snap) {
                if (snap.hasError) return Center(child: Padding(padding: const EdgeInsets.all(24), child: Text('Could not load: ${snap.error}')));
                if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                final list = snap.data!;
                if (list.isEmpty) {
                  return const Center(child: Text('No requests yet.', style: TextStyle(color: AppColors.grey)));
                }
                final pending = list.where((r) => r.status == ProRequestStatus.pending).toList();
                final done = list.where((r) => r.status != ProRequestStatus.pending).toList();
                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  children: [
                    Text('Waiting (${pending.length})', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.grey)),
                    const SizedBox(height: 8),
                    if (pending.isEmpty)
                      const Padding(padding: EdgeInsets.only(bottom: 12), child: Text('Nothing waiting.', style: TextStyle(color: AppColors.grey))),
                    for (final r in pending) _card(r),
                    if (done.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      const Text('Reviewed', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.grey)),
                      const SizedBox(height: 8),
                      for (final r in done) _card(r),
                    ],
                  ],
                );
              },
            ),
          ),
        ]),
      ),
    );
  }

  Widget _card(ProRequest r) {
    final busy = _busy.contains(r.uid);
    final (label, color) = switch (r.status) {
      ProRequestStatus.pending => ('Waiting', AppColors.amber),
      ProRequestStatus.approved => ('Pro given', Colors.green),
      ProRequestStatus.rejected => ('Rejected', AppColors.grey),
    };
    final when = r.createdAt == null
        ? ''
        : '${r.createdAt!.day}/${r.createdAt!.month}/${r.createdAt!.year}';
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
              child: Text(r.name.isNotEmpty ? r.name : r.email,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(8)),
              child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
            ),
          ]),
          if (r.name.isNotEmpty) Text(r.email, style: const TextStyle(fontSize: 13, color: AppColors.grey)),
          if (when.isNotEmpty) Text('Asked on $when', style: const TextStyle(fontSize: 12, color: AppColors.grey)),
          if (r.note.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text('"${r.note}"', style: const TextStyle(fontSize: 14, height: 1.4)),
          ],
          const SizedBox(height: 12),
          Row(children: [
            if (r.status != ProRequestStatus.approved)
              Expanded(
                child: AppButton(
                  label: 'Approve',
                  leading: Icons.check,
                  height: 44,
                  loading: busy,
                  onPressed: () => _run(r.uid, () => ProAccessService.instance.approve(r.uid), 'Pro given to ${r.email}'),
                ),
              ),
            if (r.status != ProRequestStatus.approved && r.status != ProRequestStatus.rejected) const SizedBox(width: 10),
            if (r.status != ProRequestStatus.rejected)
              Expanded(
                child: AppButton(
                  label: r.status == ProRequestStatus.approved ? 'Take Pro away' : 'Reject',
                  leading: Icons.close,
                  height: 44,
                  background: Colors.white,
                  outlined: true,
                  loading: busy,
                  onPressed: () => _run(r.uid, () => ProAccessService.instance.reject(r.uid), 'Updated ${r.email}'),
                ),
              ),
          ]),
        ]),
      ),
    );
  }
}

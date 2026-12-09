import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../services/app_check_service.dart';
import '../services/app_data.dart';
import '../services/pro_access_service.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../l10n/lang.dart';

/// 6 · Unlock Pro (exclusive content). Payments are not wired up yet.
///
/// Tester builds can ask for Pro access instead; the admin approves it from Profile.
class ProScreen extends StatefulWidget {
  const ProScreen({super.key});

  @override
  State<ProScreen> createState() => _ProScreenState();
}

class _ProScreenState extends State<ProScreen> {
  bool _team = false;
  bool _sending = false;
  late final Stream<ProRequest?> _mine = ProAccessService.instance.mine();

  /// Testers (and debug runs) may ask for Pro until payments are live.
  static bool get _canAsk => AppCheckService.testerBuild || !kReleaseMode;

  Future<void> _ask() async {
    final note = TextEditingController();
    final send = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr('Ask for Pro access')),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(tr('The admin will see your request and can unlock Pro for your account.'),
              style: const TextStyle(fontSize: 14, height: 1.4, color: AppColors.grey)),
          const SizedBox(height: 12),
          TextField(
            controller: note,
            maxLength: 300,
            maxLines: 3,
            minLines: 2,
            decoration: InputDecoration(hintText: tr('Why do you need Pro? (optional)'), border: const OutlineInputBorder()),
          ),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(tr('Cancel'))),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(tr('Send request'))),
        ],
      ),
    );
    final text = note.text;
    note.dispose();
    if (send != true || !mounted) return;
    setState(() => _sending = true);
    try {
      await ProAccessService.instance.ask(text);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('Request sent. Pro unlocks as soon as the admin approves it.'))));
      }
    } on FirebaseException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(trf('Could not send the request: {error}', {'error': e.message ?? e.code}))));
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Widget _askSection() => StreamBuilder<ProRequest?>(
        stream: _mine,
        builder: (context, snap) {
          final r = snap.data;
          if (r != null && r.status == ProRequestStatus.pending) {
            return _Note(icon: Icons.hourglass_top, text: tr('Request sent. Pro unlocks here as soon as the admin approves it.'));
          }
          if (r != null && r.status == ProRequestStatus.approved) {
            return _Note(icon: Icons.verified_outlined, text: tr('Approved. Pro is being unlocked…'));
          }
          return Column(children: [
            if (r != null && r.status == ProRequestStatus.rejected) ...[
              _Note(icon: Icons.info_outline, text: tr('Your last request was not approved. You can ask again.')),
              const SizedBox(height: 10),
            ],
            AppButton(
              label: r == null ? tr('Ask for Pro access') : tr('Ask again'),
              leading: Icons.key_outlined,
              background: AppColors.amber,
              foreground: AppColors.ink,
              loading: _sending,
              onPressed: _ask,
            ),
          ]);
        },
      );

  @override
  Widget build(BuildContext context) {
    final perks = [
      tr('Reversing, timer relays and star-delta modules'),
      tr('Real projects: ventilation, freight lift, pump station'),
      tr('Every calculator, with saved results'),
      tr('Unlimited AI tutor questions'),
    ];
    return Scaffold(
      backgroundColor: AppColors.ink,
      body: SafeArea(
        child: Column(children: [
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(0, 12, 20, 0),
              child: SquareIconButton(
                icon: Icons.close,
                tooltip: tr('Close'),
                background: AppColors.panel,
                foreground: Colors.white,
                bordered: false,
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              children: [
                const Align(alignment: Alignment.centerLeft, child: IconTile(icon: Icons.lock_outline, background: AppColors.amber, size: 56, radius: 16)),
                const SizedBox(height: 22),
                Text(tr('Go Pro to unlock reversing and star-delta'),
                    style: TextStyle(color: Colors.white, fontSize: 30, height: 1.15, fontWeight: FontWeight.w700)),
                const SizedBox(height: 10),
                Text(tr('The free track teaches the basics. Pro adds the circuits you wire on site.'),
                    style: TextStyle(color: AppColors.muted, fontSize: 15, height: 1.5)),
                const SizedBox(height: 22),
                for (final p in perks)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Icon(Icons.check, color: AppColors.amber, size: 22),
                      const SizedBox(width: 12),
                      Expanded(child: Text(p, style: const TextStyle(color: Colors.white, fontSize: 15, height: 1.4))),
                    ]),
                  ),
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(child: _Plan(name: tr('Individual'), note: tr('per month'), selected: !_team, onTap: () => setState(() => _team = false))),
                  const SizedBox(width: 10),
                  Expanded(child: _Plan(name: tr('Team'), note: tr('per seat / month'), selected: _team, onTap: () => setState(() => _team = true))),
                ]),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
            child: Column(children: [
              if (AppData.of(context).progress.isPro) ...[
                _Note(icon: Icons.verified, text: tr('You have Pro access. All Pro modules are unlocked.')),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(tr('Back to learning'), style: TextStyle(color: AppColors.amber, fontWeight: FontWeight.w500)),
                ),
              ] else ...[
                AppButton(
                  label: tr('Start Pro'),
                  onPressed: () => ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(tr('Pro plans open soon. The free modules are all yours meanwhile.')))),
                ),
                if (_canAsk) ...[
                  const SizedBox(height: 10),
                  _askSection(),
                ],
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(tr('Not now, keep learning free'), style: TextStyle(color: AppColors.amber, fontWeight: FontWeight.w500)),
                ),
              ],
            ]),
          ),
        ]),
      ),
    );
  }
}

class _Plan extends StatelessWidget {
  const _Plan({required this.name, required this.note, required this.selected, required this.onTap});
  final String name;
  final String note;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? AppColors.ink : Colors.white;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? Colors.white : AppColors.panel,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: selected ? AppColors.amber : AppColors.panelLine, width: 2),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(name, style: TextStyle(color: fg, fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text('[PRICE]', style: TextStyle(color: fg, fontSize: 20, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(note, style: TextStyle(color: selected ? AppColors.grey : AppColors.muted, fontSize: 12)),
            ]),
          ),
        ),
      ),
    );
  }
}

/// A short status line on the dark Pro page.
class _Note extends StatelessWidget {
  const _Note({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.panel,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.panelLine),
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, color: AppColors.amber, size: 22),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.4))),
        ]),
      );
}

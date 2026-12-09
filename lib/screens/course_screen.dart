import 'package:material_ui/material_ui.dart';

import '../data/modules.dart';
import '../data/tracks.dart';
import '../main.dart';
import '../services/app_data.dart';
import '../services/auth_service.dart';
import '../services/content_service.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../l10n/lang.dart';

/// Opens one course (track) as its own page.
void openCourse(BuildContext context, String trackId) => Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (ctx) => Scaffold(body: CourseScreen(trackId: trackId, onBack: () => Navigator.of(ctx).pop())),
    ));

/// The modules of one course, with All / Free / Pro filter.
class CourseScreen extends StatefulWidget {
  const CourseScreen({super.key, required this.trackId, required this.onBack});
  final String trackId;
  final VoidCallback onBack;

  @override
  State<CourseScreen> createState() => _CourseScreenState();
}

enum _Filter { all, free, pro }

class _CourseScreenState extends State<CourseScreen> {
  _Filter _filter = _Filter.all;

  @override
  Widget build(BuildContext context) {
    final data = AppData.of(context);
    final track = trackById(widget.trackId);
    final modules = data.modulesOf(track.id);
    final done = data.doneIn(track.id);
    final total = modules.length;
    final shown = modules.where((m) => switch (_filter) {
          _Filter.all => true,
          _Filter.free => m.tier == Tier.free,
          _Filter.pro => m.tier == Tier.pro,
        });

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            SquareIconButton(icon: Icons.arrow_back, tooltip: tr('Back'), onPressed: widget.onBack),
            SquareIconButton(icon: Icons.download_outlined, tooltip: tr('Download for offline')),
          ]),
          const SizedBox(height: 16),
          Text(sentence(track.label), style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.primary)),
          const SizedBox(height: 6),
          Text(track.title, style: const TextStyle(fontSize: 28, height: 1.15, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(track.sub, style: const TextStyle(fontSize: 14, color: AppColors.grey, height: 1.45)),
          const SizedBox(height: 16),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            radius: 14,
            child: Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text(trf('{done} of {total} modules done', {'done': done, 'total': total}), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                Text('${total == 0 ? 0 : (done * 100 / total).round()}%', style: const TextStyle(fontSize: 13, color: AppColors.grey)),
              ]),
              const SizedBox(height: 6),
              ProgressBar(value: total == 0 ? 0 : done / total),
            ]),
          ),
          const SizedBox(height: 16),
          Wrap(spacing: 8, children: [
            for (final f in _Filter.values)
              ChoiceChip(
                label: Text(switch (f) { _Filter.all => tr('All'), _Filter.free => tr('Free'), _Filter.pro => tr('Pro') }),
                selected: _filter == f,
                onSelected: (_) => setState(() => _filter = f),
                showCheckmark: false,
                selectedColor: AppColors.ink,
                backgroundColor: Colors.white,
                labelStyle: TextStyle(color: _filter == f ? Colors.white : AppColors.ink, fontWeight: FontWeight.w500),
                side: BorderSide(color: _filter == f ? AppColors.ink : AppColors.muted),
                shape: const StadiumBorder(),
              ),
          ]),
          const SizedBox(height: 12),
          if (data.loading)
            const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()))
          else if (data.error != null)
            _Empty(data.error!)
          else if (total == 0)
            _Empty(tr('No lessons published yet.'), canUpload: true),
          for (final m in shown) ...[
            _ModuleRow(m, data.statusOf(m)),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class _Empty extends StatefulWidget {
  const _Empty(this.text, {this.canUpload = false});
  final String text;
  final bool canUpload;

  @override
  State<_Empty> createState() => _EmptyState();
}

class _EmptyState extends State<_Empty> {
  bool _busy = false;

  Future<void> _upload() async {
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final n = await ContentService.instance.uploadSeedContent();
      messenger.showSnackBar(SnackBar(content: Text('Uploaded $n documents.')));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Upload failed: $e')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(widget.text, style: const TextStyle(fontSize: 14, height: 1.5)),
        if (widget.canUpload && AuthService.isAdmin) ...[
          const SizedBox(height: 12),
          AppButton(label: 'Upload learning content', leading: Icons.cloud_upload_outlined, loading: _busy, onPressed: _upload),
        ],
      ]),
    );
  }
}

class _ModuleRow extends StatelessWidget {
  const _ModuleRow(this.m, this.status);
  final LearningModule m;
  final ModuleStatus status;

  @override
  Widget build(BuildContext context) {
    final (numBg, numFg, badgeBg, badgeFg, badge) = switch (status) {
      ModuleStatus.done => (AppColors.ink, Colors.white, AppColors.greenSoft, AppColors.greenText, tr('Done')),
      ModuleStatus.inProgress => (AppColors.amber, AppColors.ink, AppColors.amberSoft, AppColors.amberText, tr('Up next')),
      ModuleStatus.open => (Colors.white, AppColors.ink, AppColors.ground, AppColors.grey, tr('Free')),
      ModuleStatus.locked => (AppColors.ground, AppColors.grey, AppColors.ink, AppColors.amber, tr('Pro')),
    };
    return AppCard(
      padding: const EdgeInsets.all(14),
      onTap: () => status == ModuleStatus.locked
          ? Navigator.pushNamed(context, Routes.pro)
          : Navigator.pushNamed(context, Routes.lesson, arguments: m),
      child: Row(children: [
        Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: numBg,
            borderRadius: BorderRadius.circular(10),
            border: status == ModuleStatus.locked || status == ModuleStatus.open ? Border.all(color: AppColors.line) : null,
          ),
          child: Text(m.number.toString().padLeft(2, '0'), style: TextStyle(fontSize: 14, color: numFg)),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(m.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, height: 1.3)),
            const SizedBox(height: 3),
            Text(m.meta, style: const TextStyle(fontSize: 12, color: AppColors.grey)),
          ]),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(color: badgeBg, borderRadius: BorderRadius.circular(8)),
          child: Text(badge, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: badgeFg)),
        ),
      ]),
    );
  }
}

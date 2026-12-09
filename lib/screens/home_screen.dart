import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../data/tracks.dart';
import '../main.dart';
import '../services/app_data.dart';
import '../services/auth_service.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/part_calcs.dart';
import 'domain_screen.dart';
import 'interview_prep_screen.dart';
import 'learn_screen.dart';
import 'search_screen.dart';
import '../l10n/lang.dart';

/// 2 · Home: greeting, the next lesson and the step-by-step path around it, then the two big areas.
/// No streaks or weekly targets: people learn at their own pace.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onOpenCalculators, this.onOpenLearn, this.onOpenProfile});
  final VoidCallback onOpenCalculators;
  final VoidCallback? onOpenLearn;
  final VoidCallback? onOpenProfile;

  @override
  Widget build(BuildContext context) {
    final data = AppData.of(context);
    final user = AuthService.currentUser;
    final first = (data.progress.name ?? user?.displayName ?? '').trim().split(' ').first;
    final name = first.isEmpty ? tr('Engineer') : first;
    final current = data.current;
    final total = data.modules.length;
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        children: [
          // Header: avatar, greeting with overall progress, quick round actions.
          Row(children: [
            GestureDetector(
              onTap: onOpenProfile,
              child: CircleAvatar(
                radius: 24,
                backgroundColor: AppColors.primarySoft,
                foregroundImage: user?.photoURL != null ? NetworkImage(user!.photoURL!) : null,
                child: Text(name.characters.first.toUpperCase(),
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.primary)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(trf('Hi, {name}', {'name': name}),
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                _PercentPill(value: total == 0 ? 0 : data.doneCount / total),
              ]),
            ),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30), boxShadow: softShadow),
              child: Row(children: [
                SquareIconButton(icon: Icons.notifications_none_rounded, tooltip: tr('Notifications'), bordered: false),
                const SizedBox(width: 4),
                SquareIconButton(
                  icon: Icons.auto_awesome,
                  tooltip: tr('AI tutor'),
                  bordered: false,
                  background: AppColors.primary,
                  foreground: Colors.white,
                  onPressed: () => Navigator.pushNamed(context, Routes.ai),
                ),
              ]),
            ),
          ]),
          const SizedBox(height: 18),
          _Hero(name: name, done: data.doneCount, total: total),
          const SizedBox(height: 16),
          const SearchBarButton(),
          const SizedBox(height: 24),
          if (current != null) ...[
            _SectionHead(title: tr('Next lesson'), action: tr('View all'), onAction: onOpenLearn),
            const SizedBox(height: 12),
            Builder(builder: (context) {
              final t = trackById(current.track);
              return _TodayCard(
                track: t.title,
                domain: t.domain,
                number: current.number,
                title: current.title,
                started: data.doneIn(t.id) > 0,
                onResume: () => Navigator.pushNamed(context, Routes.lesson, arguments: current),
              );
            }),
          ] else if (data.modules.isNotEmpty)
            AppCard(
              child: Text(trf('All {n} available modules done. Pro modules unlock with the Pro plan.', {'n': data.doneCount}),
                  style: const TextStyle(fontSize: 14, height: 1.5)),
            ),
          const SizedBox(height: 12),
          IntrinsicHeight(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Expanded(child: _MiniStat(icon: Icons.task_alt_rounded, label: tr('Modules done'), value: '${data.doneCount}')),
              const SizedBox(width: 10),
              Expanded(child: _MiniStat(icon: Icons.flag_outlined, label: tr('Still to learn'), value: '${total - data.doneCount}')),
            ]),
          ),
          const SizedBox(height: 26),
          _SectionHead(title: tr('Choose your field')),
          const SizedBox(height: 12),
          for (final d in Domain.values) ...[
            _DomainCard(d),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 4),
          IntrinsicHeight(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Expanded(
                child: _Tile(
                  icon: Icons.calculate_outlined,
                  bg: AppColors.primarySoft,
                  fg: AppColors.primary,
                  title: tr('Calculators'),
                  sub: trf('{n} sizing tools', {'n': allCalcSpecs.length + 2}),
                  onTap: onOpenCalculators,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _Tile(
                  icon: Icons.auto_awesome,
                  bg: AppColors.violetSoft,
                  fg: AppColors.violet,
                  title: tr('AI tutor'),
                  sub: tr('Ask anything'),
                  onTap: () => Navigator.pushNamed(context, Routes.ai),
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }
}

/// "Strong words" in ink followed by "light words" in grey, the heading style used across Home.
class TwoTone extends StatelessWidget {
  const TwoTone(this.strong, this.light, {super.key, this.size = 20, this.onDark = false, this.lightFirst = false, this.maxLines});
  final String strong;
  final String light;
  final double size;
  final bool onDark;
  final bool lightFirst;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final s = TextSpan(text: strong, style: TextStyle(fontWeight: FontWeight.w800, color: onDark ? Colors.white : AppColors.ink));
    final l = TextSpan(
        text: light, style: TextStyle(fontWeight: FontWeight.w400, color: onDark ? Colors.white.withValues(alpha: .78) : AppColors.placeholder));
    return Text.rich(
      TextSpan(style: TextStyle(fontSize: size, height: 1.18), children: lightFirst ? [l, const TextSpan(text: ' '), s] : [s, const TextSpan(text: ' '), l]),
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
    );
  }
}

class _PercentPill extends StatelessWidget {
  const _PercentPill({required this.value});
  final double value;

  @override
  Widget build(BuildContext context) {
    final pct = (value * 100).round();
    return Semantics(
      label: trf('{n}% of all modules done', {'n': pct}),
      excludeSemantics: true,
      child: SizedBox(
        width: 120,
        height: 18,
        child: Stack(children: [
          Positioned.fill(child: DecoratedBox(decoration: ShapeDecoration(color: AppColors.primarySoft, shape: const StadiumBorder()))),
          FractionallySizedBox(
            widthFactor: math.max(.3, value),
            child: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 8),
              decoration: const ShapeDecoration(color: AppColors.primary, shape: StadiumBorder()),
              child: Text('$pct%', style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w700)),
            ),
          ),
        ]),
      ),
    );
  }
}

/// Big blue banner: "Time to learn, Name" over a soft circuit backdrop, with how far the learner has come.
class _Hero extends StatelessWidget {
  const _Hero({required this.name, required this.done, required this.total});
  final String name;
  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 178),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primaryDark, AppColors.primary, AppColors.sky],
          stops: [0, .55, 1],
        ),
      ),
      child: Stack(children: [
        const Positioned.fill(child: ExcludeSemantics(child: CustomPaint(painter: _HeroPainter()))),
        Positioned(
          left: 14,
          bottom: -18,
          child: ExcludeSemantics(
            child: Text('AUTOMATE',
                style: TextStyle(fontSize: 64, fontWeight: FontWeight.w900, letterSpacing: -1, color: Colors.white.withValues(alpha: .08))),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            TwoTone(name, tr('Time to learn,'), size: 27, onDark: true, lightFirst: true, maxLines: 2),
            const SizedBox(height: 6),
            Text(tr('Step by step, from the basics to real machines, at your own pace.'),
                maxLines: 2, style: TextStyle(color: Colors.white.withValues(alpha: .8), fontSize: 13.5, height: 1.4)),
            const SizedBox(height: 22),
            Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: ShapeDecoration(
                color: Colors.white.withValues(alpha: .18),
                shape: StadiumBorder(side: BorderSide(color: Colors.white.withValues(alpha: .35))),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.route_rounded, size: 16, color: Colors.white),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(done == 0 ? tr('Start with step 1') : trf('{done} of {total} modules done', {'done': done, 'total': total}),
                      maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w600)),
                ),
              ]),
            ),
            // Quick revision of the topics interviewers ask most, by job type.
            Material(
              color: Colors.white,
              shape: const StadiumBorder(),
              child: InkWell(
                customBorder: const StadiumBorder(),
                onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const InterviewPrepScreen())),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.record_voice_over_outlined, size: 16, color: AppColors.primaryDark),
                    const SizedBox(width: 6),
                    Text(tr('Interview prep'),
                        style: const TextStyle(color: AppColors.primaryDark, fontSize: 12.5, fontWeight: FontWeight.w700)),
                  ]),
                ),
              ),
            ),
            ]),
          ]),
        ),
      ]),
    );
  }
}

/// Soft rings and a dotted signal trace: a quiet nod to circuits and motion.
class _HeroPainter extends CustomPainter {
  const _HeroPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = Colors.white.withValues(alpha: .14);
    final c = Offset(size.width * .88, size.height * .2);
    for (final r in [34.0, 62.0, 94.0, 130.0]) {
      canvas.drawCircle(c, r, ring);
    }
    canvas.drawCircle(c, 9, Paint()..color = Colors.white.withValues(alpha: .35));
    final trace = Path()..moveTo(size.width * .45, size.height * .92);
    trace.lineTo(size.width * .62, size.height * .92);
    trace.lineTo(size.width * .70, size.height * .58);
    trace.lineTo(size.width * 1.05, size.height * .58);
    final dot = Paint()..color = Colors.white.withValues(alpha: .4);
    for (final m in trace.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 9) {
        final t = m.getTangentForOffset(d);
        if (t != null) canvas.drawCircle(t.position, 1.5, dot);
      }
    }
  }

  @override
  bool shouldRepaint(_HeroPainter old) => false;
}

class _SectionHead extends StatelessWidget {
  const _SectionHead({required this.title, this.action, this.onAction});
  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Expanded(child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
      if (action != null && onAction != null)
        InkWell(
          onTap: onAction,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: Text(action!, style: const TextStyle(fontSize: 13, color: AppColors.grey, fontWeight: FontWeight.w500)),
          ),
        ),
    ]);
  }
}

class _TodayCard extends StatelessWidget {
  const _TodayCard({
    required this.track,
    required this.domain,
    required this.number,
    required this.title,
    required this.started,
    required this.onResume,
  });
  final String track;
  final Domain domain;
  final int number;
  final String title;
  final bool started;
  final VoidCallback onResume;

  @override
  Widget build(BuildContext context) {
    final elec = domain == Domain.electrical;
    return AppCard(
      padding: const EdgeInsets.all(12),
      onTap: onResume,
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 104,
          height: 132,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: elec ? const [AppColors.ink, AppColors.panel] : const [AppColors.primaryDark, AppColors.sky],
            ),
          ),
          child: Stack(children: [
            Positioned(
              right: -14,
              bottom: -14,
              child: Icon(domainIcon(domain), size: 92, color: Colors.white.withValues(alpha: .12)),
            ),
            Center(child: Icon(domainIcon(domain), size: 40, color: elec ? AppColors.amber : Colors.white)),
          ]),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SizedBox(height: 4),
            Text(sentence(trf('CONTINUE · MODULE {n}', {'n': number})),
                style: const TextStyle(fontSize: 12.5, color: AppColors.orange, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(title, maxLines: 2, overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 17, height: 1.2, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(track, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.5, color: AppColors.placeholder)),
            const SizedBox(height: 12),
            AppButton(label: started ? tr('Continue') : tr('Start lesson'), height: 40, onPressed: onResume),
          ]),
        ),
      ]),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.icon, required this.label, required this.value});
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 12, 14),
      radius: 20,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: AppColors.grey)),
          ),
          Icon(icon, size: 17, color: AppColors.placeholder),
        ]),
        const SizedBox(height: 14),
        Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
      ]),
    );
  }
}

/// A card for Electrical or Mechanical with its three sections.
class _DomainCard extends StatelessWidget {
  const _DomainCard(this.domain);
  final Domain domain;

  @override
  Widget build(BuildContext context) {
    final data = AppData.of(context);
    final elec = domain == Domain.electrical;
    final ts = tracks.where((t) => t.domain == domain).toList();
    final total = ts.fold<int>(0, (n, t) => n + data.modulesOf(t.id).length);
    final done = ts.fold<int>(0, (n, t) => n + data.doneIn(t.id));
    final bops = partsOf(context).where((p) => p.category.domain == domain).length;
    final chips = elec ? [tr('Basic electronics'), tr('Automation engineer'), 'BOPs'] : [tr('Basic mechanics'), tr('Design engineer'), 'BOPs'];
    return Semantics(
      button: true,
      label: trf('{name} section', {'name': domain.title}),
      child: AppCard(
        onTap: () => openDomain(context, domain),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: elec ? const [AppColors.ink, AppColors.panel] : const [AppColors.primaryDark, AppColors.sky],
                ),
              ),
              child: Icon(domainIcon(domain), color: elec ? AppColors.amber : Colors.white, size: 28),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(domain.title, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
                const SizedBox(height: 2),
                Text(trf('{done} of {total} modules · {bops} BOPs', {'done': done, 'total': total, 'bops': bops}),
                    style: const TextStyle(color: AppColors.grey, fontSize: 12.5)),
              ]),
            ),
            Container(
              width: 38,
              height: 38,
              decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.ground),
              child: const Icon(Icons.arrow_forward_rounded, size: 20, color: AppColors.ink),
            ),
          ]),
          const SizedBox(height: 14),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final label in chips)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: const ShapeDecoration(color: AppColors.ground, shape: StadiumBorder()),
                child: Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
              ),
          ]),
          if (total > 0) ...[
            const SizedBox(height: 14),
            ProgressBar(value: done / total, track: AppColors.ground, color: elec ? AppColors.ink : AppColors.primary),
          ],
        ]),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.icon, required this.bg, required this.title, required this.sub, this.onTap, this.fg = AppColors.ink});
  final IconData icon;
  final Color bg;
  final Color fg;
  final String title;
  final String sub;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      onTap: onTap ?? () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(trf('{title} is coming soon.', {'title': title})))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        IconTile(icon: icon, background: bg, color: fg, size: 44),
        const SizedBox(height: 18),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: AppColors.grey)),
        ]),
      ]),
    );
  }
}

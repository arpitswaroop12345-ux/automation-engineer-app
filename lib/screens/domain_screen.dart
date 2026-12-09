import 'package:material_ui/material_ui.dart';

import '../data/parts.dart';
import '../data/tracks.dart';
import '../services/app_data.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/elec_calcs.dart';
import '../widgets/part_calcs.dart';
import 'course_screen.dart';
import 'learn_screen.dart';
import 'search_screen.dart';
import '../l10n/lang.dart';

IconData domainIcon(Domain d) => switch (d) { Domain.electrical => Icons.bolt, Domain.mechanical => Icons.settings };

IconData trackIcon(Track t) => switch (t.id) {
      'el-basics' => Icons.electric_bolt,
      'el-auto' => Icons.developer_board,
      'me-basics' => Icons.speed,
      'me-design' => Icons.architecture,
      'me-prod' => Icons.precision_manufacturing,
      _ => Icons.menu_book,
    };

void openDomain(BuildContext context, Domain d) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => DomainScreen(d)));

/// One big area (Electrical or Mechanical): basics course, engineer course and BOPs.
class DomainScreen extends StatelessWidget {
  const DomainScreen(this.domain, {super.key});
  final Domain domain;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              SquareIconButton(icon: Icons.arrow_back, tooltip: tr('Back'), onPressed: () => Navigator.pop(context)),
              SquareIconButton(icon: Icons.search, tooltip: tr('Search'), onPressed: () => openSearch(context)),
            ]),
            const SizedBox(height: 16),
            Text(domain.title, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.primary)),
            const SizedBox(height: 6),
            Text(trf('{name} engineering', {'name': domain.title}), style: const TextStyle(fontSize: 28, height: 1.15, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(domain.sub, style: const TextStyle(fontSize: 14, color: AppColors.grey, height: 1.45)),
            const SizedBox(height: 20),
            DomainSections(domain),
            if (domain == Domain.electrical) ...[
              const SizedBox(height: 26),
              SectionHeading(tr('Electrical calculators'), tr('Motor current, cables, 24 V supplies, 4–20 mA, starters, drives')),
              const SizedBox(height: 10),
              TwoColumnGrid(children: [for (final c in elecCalcSpecs.values) CalcTile(c)]),
            ],
            if (domain == Domain.mechanical) ...[
              const SizedBox(height: 26),
              SectionHeading(tr('Design calculators'), tr('Size gearboxes, bearings, guides, screws and cylinders')),
              const SizedBox(height: 10),
              TwoColumnGrid(children: [for (final c in calcSpecs.values) CalcTile(c)]),
            ],
          ],
        ),
      ),
    );
  }
}

/// 1 Basics · 2 Engineer course · 3 BOPs, for one domain.
class DomainSections extends StatelessWidget {
  const DomainSections(this.domain, {super.key});
  final Domain domain;

  @override
  Widget build(BuildContext context) {
    final data = AppData.of(context);
    final parts = partsOf(context);
    final domainTracks = tracks.where((t) => t.domain == domain).toList();
    final cats = PartCategory.values.where((c) => c.domain == domain).toList();
    final bopCount = parts.where((p) => p.category.domain == domain).length;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (final (i, t) in domainTracks.indexed) ...[
        Builder(builder: (context) {
          final total = data.modulesOf(t.id).length;
          final done = data.doneIn(t.id);
          return CourseCard(
            icon: trackIcon(t),
            tint: const [AppColors.amberSoft, AppColors.blueSoft, AppColors.greenSoft, AppColors.violetSoft][i % 4],
            label: '${i + 1} · ${i == 0 ? tr('BASICS') : tr('ENGINEER COURSE')}',
            title: t.title,
            sub: total == 0 ? t.sub : trf('{done} of {total} modules done', {'done': done, 'total': total}),
            progress: total == 0 ? null : done / total,
            onTap: () => openCourse(context, t.id),
          );
        }),
        const SizedBox(height: 12),
      ],
      const SizedBox(height: 12),
      SectionHeading(trf('{n} · BOPs — bought-out parts', {'n': domainTracks.length + 1}),
          trf(domain == Domain.electrical ? '{n} panel parts: how they work, how to wire them, which models to buy' : '{n} mechanical parts: how they work, how to size them, which models to buy', {'n': bopCount})),
      const SizedBox(height: 10),
      TwoColumnGrid(children: [for (final c in cats) CategoryCard(c, parts.where((p) => p.category == c).length)]),
    ]);
  }
}

class CalcTile extends StatelessWidget {
  const CalcTile(this.spec, {super.key});
  final CalcSpec spec;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      radius: 20,
      onTap: () => Navigator.push(context, MaterialPageRoute<void>(settings: RouteSettings(name: 'calculator', arguments: spec.id), builder: (_) => PartCalcScreen(spec))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          IconTile(icon: spec.icon, background: AppColors.blueSoft, color: AppColors.blue, size: 42, radius: 14),
          const Spacer(),
          const Icon(Icons.calculate_outlined, size: 18, color: AppColors.placeholder),
        ]),
        const SizedBox(height: 10),
        Text(spec.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14.5, height: 1.2, fontWeight: FontWeight.w700)),
        const SizedBox(height: 3),
        Text(spec.sub, maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11.5, height: 1.3, color: AppColors.grey)),
      ]),
    );
  }
}

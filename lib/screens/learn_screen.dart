import 'package:material_ui/material_ui.dart';

import '../data/abbreviations.dart';
import '../data/parts.dart';
import '../data/tracks.dart';
import '../data/bundled.dart';
import '../services/app_data.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/part_animations.dart';
import '../widgets/math_text.dart';
import '../widgets/formula_anims.dart';
import '../widgets/part_calcs.dart';
import '../widgets/wiring_diagram.dart';
import 'domain_screen.dart';
import 'search_screen.dart';
import '../widgets/photo_card.dart';
import '../l10n/lang.dart';
import '../main.dart' show Routes;

List<Part> partsOf(BuildContext context) {
  final p = AppData.of(context).parts;
  return p.isEmpty ? bundledParts : p;
}

IconData categoryIcon(PartCategory c) => switch (c) {
      PartCategory.protection => Icons.shield_outlined,
      PartCategory.switching => Icons.toggle_on_outlined,
      PartCategory.sensors => Icons.sensors,
      PartCategory.power => Icons.electrical_services,
      PartCategory.controllers => Icons.memory,
      PartCategory.transmission => Icons.settings,
      PartCategory.motion => Icons.straighten,
      PartCategory.fluid => Icons.compress,
    };

Color categoryTint(PartCategory c) => switch (c) {
      PartCategory.protection || PartCategory.power => AppColors.amberSoft,
      PartCategory.switching || PartCategory.controllers => AppColors.blueSoft,
      PartCategory.sensors || PartCategory.motion => AppColors.inkSoft,
      PartCategory.transmission => AppColors.amberSoft,
      PartCategory.fluid => AppColors.blueSoft,
    };

/// Learn tab: search, then each domain with its basics course, engineer course and BOPs.
class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          Text(sentence(tr('LEARN')), style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.primary)),
          const SizedBox(height: 6),
          Text(tr('What do you want to learn today?'), style: TextStyle(fontSize: 26, height: 1.15, fontWeight: FontWeight.w700)),
          const SizedBox(height: 14),
          const SearchBarButton(),
          for (final d in Domain.values) ...[
            const SizedBox(height: 24),
            Row(children: [
              IconTile(icon: domainIcon(d), background: AppColors.ink, color: AppColors.amber, size: 34, radius: 10),
              const SizedBox(width: 10),
              Expanded(child: Text(d.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700))),
              TextButton(onPressed: () => openDomain(context, d), child: Text(tr('Open'))),
            ]),
            const SizedBox(height: 12),
            DomainSections(d),
          ],
        ],
      ),
    );
  }
}

class SectionHeading extends StatelessWidget {
  const SectionHeading(this.title, this.sub, {super.key});
  final String title;
  final String sub;

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
      const SizedBox(height: 2),
      Text(sub, style: const TextStyle(fontSize: 13, color: AppColors.grey, height: 1.4)),
    ]);
  }
}

class CourseCard extends StatelessWidget {
  const CourseCard({super.key, required this.icon, required this.tint, required this.label, required this.title, required this.sub, this.progress, this.onTap});
  final IconData icon;
  final Color tint;
  final String label;
  final String title;
  final String sub;
  final double? progress;
  final VoidCallback? onTap;

  /// A bold two-colour gradient picked from the soft tint, so each course has its own colour.
  static List<Color> gradientFor(Color tint) => switch (tint) {
        AppColors.amberSoft => const [Color(0xFFF7B500), Color(0xFFF26B1D)],
        AppColors.blueSoft => const [AppColors.primary, AppColors.primaryDark],
        AppColors.greenSoft => const [Color(0xFF2FA36B), Color(0xFF1D6B45)],
        AppColors.orangeSoft => const [Color(0xFFF26B1D), Color(0xFFC0392B)],
        _ => const [AppColors.violet, Color(0xFF4A2FB8)],
      };

  @override
  Widget build(BuildContext context) {
    final soon = onTap == null;
    final g = gradientFor(tint);
    final pct = progress == null ? null : (progress! * 100).round();
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(colors: g, begin: Alignment.topLeft, end: Alignment.bottomRight),
        boxShadow: [BoxShadow(color: g.last.withValues(alpha: 0.28), blurRadius: 16, offset: const Offset(0, 6))],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: onTap ?? () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(trf('{title} is coming soon.', {'title': title})))),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Stack(children: [
              // Big faded icon in the corner gives each card its own picture.
              Positioned(right: -18, bottom: -22, child: Icon(icon, size: 130, color: Colors.white.withValues(alpha: 0.13))),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.22), borderRadius: BorderRadius.circular(20)),
                      child: Text(sentence(label), style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: Colors.white)),
                    ),
                    const Spacer(),
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                      child: Icon(icon, color: g.last, size: 22),
                    ),
                  ]),
                  const SizedBox(height: 12),
                  Text(title, style: const TextStyle(fontSize: 19, height: 1.2, fontWeight: FontWeight.w800, color: Colors.white)),
                  const SizedBox(height: 4),
                  Text(sub, style: TextStyle(fontSize: 12.5, height: 1.35, color: Colors.white.withValues(alpha: soon ? 0.7 : 0.9))),
                  const SizedBox(height: 14),
                  Row(children: [
                    if (pct != null) ...[
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 7,
                            backgroundColor: Colors.white.withValues(alpha: 0.25),
                            valueColor: const AlwaysStoppedAnimation(Colors.white),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text('$pct%', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: Colors.white)),
                      const SizedBox(width: 12),
                    ] else
                      const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Text(soon ? tr('Soon') : (pct == null || pct == 0 ? tr('Start') : tr('Continue')),
                            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: g.last)),
                        const SizedBox(width: 4),
                        Icon(soon ? Icons.lock_clock_outlined : Icons.arrow_forward, size: 16, color: g.last),
                      ]),
                    ),
                  ]),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

/// A square tile for one family of bought-out parts, laid out two per row.
class CategoryCard extends StatelessWidget {
  const CategoryCard(this.category, this.count, {super.key});
  final PartCategory category;
  final int count;

  @override
  Widget build(BuildContext context) {
    final tint = categoryTint(category);
    return AppCard(
      padding: const EdgeInsets.all(14),
      radius: 20,
      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(settings: RouteSettings(name: 'parts', arguments: category), builder: (_) => PartsListScreen(category))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          IconTile(icon: categoryIcon(category), background: tint, size: 42, radius: 14),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(color: AppColors.ground, borderRadius: BorderRadius.circular(10)),
            child: Text(trf('{n} parts', {'n': count}), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.grey)),
          ),
        ]),
        const SizedBox(height: 10),
        Text(category.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14.5, height: 1.2, fontWeight: FontWeight.w700)),
        const SizedBox(height: 3),
        Text(category.sub, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11.5, height: 1.3, color: AppColors.grey)),
      ]),
    );
  }
}

/// Lays children out two per row with equal heights per row.
class TwoColumnGrid extends StatelessWidget {
  const TwoColumnGrid({super.key, required this.children, this.gap = 10});
  final List<Widget> children;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i += 2) {
      rows.add(IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(child: children[i]),
          SizedBox(width: gap),
          Expanded(child: i + 1 < children.length ? children[i + 1] : const SizedBox()),
        ]),
      ));
      if (i + 2 < children.length) rows.add(SizedBox(height: gap));
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: rows);
  }
}

/// One part in a list.
class PartRow extends StatelessWidget {
  const PartRow(this.part, {super.key});
  final Part part;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(settings: RouteSettings(name: 'part', arguments: part), builder: (_) => PartDetailScreen(part))),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _SymbolChip(part.symbol),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(part.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
            const SizedBox(height: 3),
            Text(part.short, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.5, color: AppColors.grey, height: 1.4)),
          ]),
        ),
        const Icon(Icons.chevron_right, color: AppColors.grey),
      ]),
    );
  }
}

class _SymbolChip extends StatelessWidget {
  const _SymbolChip(this.symbol);
  final String symbol;

  @override
  Widget build(BuildContext context) {
    final s = symbol.split(' ').first;
    return Container(
      width: 42,
      height: 42,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: AppColors.ink, borderRadius: BorderRadius.circular(10)),
      child: Text(s, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.amber)),
    );
  }
}

Widget _backRow(BuildContext context) => Row(children: [
      SquareIconButton(icon: Icons.arrow_back, tooltip: tr('Back'), onPressed: () => Navigator.of(context).pop()),
    ]);

/// All parts in one category.
class PartsListScreen extends StatelessWidget {
  const PartsListScreen(this.category, {super.key});
  final PartCategory category;

  @override
  Widget build(BuildContext context) {
    final parts = partsOf(context).where((p) => p.category == category).toList()..sort((a, b) => a.order.compareTo(b.order));
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            _backRow(context),
            const SizedBox(height: 16),
            Text(sentence(tr('STANDARD PARTS')), style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.primary)),
            const SizedBox(height: 6),
            Text(category.title, style: const TextStyle(fontSize: 28, height: 1.15, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(category.sub, style: const TextStyle(fontSize: 14, color: AppColors.grey, height: 1.45)),
            const SizedBox(height: 16),
            for (final p in parts) ...[PartRow(p), const SizedBox(height: 10)],
          ],
        ),
      ),
    );
  }
}

/// Everything about one part.
class PartDetailScreen extends StatelessWidget {
  const PartDetailScreen(this.part, {super.key});
  final Part part;

  @override
  Widget build(BuildContext context) {
    final anim = partAnimation(part.animation);
    final calc = part.calc == null ? null : allCalcSpecs[part.calc];
    final mech = part.category.domain == Domain.mechanical;
    final shortForms = abbreviationsIn([
      part.name, part.short, part.kid, ...part.how, ...part.choose, ...part.wiringSteps, part.safety ?? '',
      for (final f in part.formulas) '${f.expr} ${f.where}',
      for (final m in part.models) m.spec,
    ].join(' '));
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'askAiPart',
        onPressed: () => Navigator.pushNamed(context, Routes.ai, arguments: part),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.auto_awesome),
        label: Text(tr('Ask AI')),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
          children: [
            _backRow(context),
            const SizedBox(height: 16),
            Text('${part.category.title} · ${tr('Letter on drawings')}: ${part.symbol.replaceAll(' / ', ' or ')}',
                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.primary)),
            const SizedBox(height: 6),
            Text(part.name, style: const TextStyle(fontSize: 26, height: 1.15, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(part.short, style: const TextStyle(fontSize: 14.5, color: AppColors.grey, height: 1.45)),
            const SizedBox(height: 16),
            // Definition first: what the part is, before how it works.
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.primary.withValues(alpha: .35)),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  const Icon(Icons.menu_book_outlined, color: AppColors.primary, size: 20),
                  const SizedBox(width: 6),
                  Text(tr('What is it?'), style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary)),
                ]),
                const SizedBox(height: 8),
                Text(tr(part.definition), style: const TextStyle(fontSize: 15, height: 1.5, color: AppColors.ink)),
              ]),
            ),
            if (PhotoCard.has('part_${part.id}')) ...[const SizedBox(height: 16), PhotoCard('part_${part.id}')],
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppColors.amberSoft, borderRadius: BorderRadius.circular(16)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Icon(Icons.emoji_objects_outlined, color: AppColors.amberText, size: 20),
                  SizedBox(width: 6),
                  Text(tr('In plain words'), style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.amberText)),
                ]),
                const SizedBox(height: 8),
                Text(part.kid, style: const TextStyle(fontSize: 15, height: 1.5, color: AppColors.ink)),
              ]),
            ),
            if (anim != null) ...[
              const SizedBox(height: 18),
              _Section(tr('See it work'), tr('Tap the buttons and watch what happens')),
              const SizedBox(height: 10),
              AppCard(padding: const EdgeInsets.all(12), child: anim),
            ],
            const SizedBox(height: 22),
            _Section(tr('How it works'), null),
            const SizedBox(height: 8),
            _Numbered(part.how),
            if (part.wiring != null) ...[
              const SizedBox(height: 22),
              _Section(mech ? tr('How to connect it') : tr('How to wire it'), part.wiring!.title),
              const SizedBox(height: 10),
              AppCard(padding: const EdgeInsets.all(12), child: WiringDiagramView(part.wiring!)),
              const SizedBox(height: 12),
              _Numbered(part.wiringSteps),
            ] else if (part.wiringSteps.isNotEmpty) ...[
              const SizedBox(height: 22),
              _Section(tr('How to install it'), null),
              const SizedBox(height: 8),
              _Numbered(part.wiringSteps),
            ],
            if (part.formulas.isNotEmpty || calc != null) ...[
              const SizedBox(height: 22),
              _Section(tr('How to calculate'), tr('Formulas for sizing, then try the calculator')),
              const SizedBox(height: 10),
              if (part.formulas.isNotEmpty) _FormulaList(part.formulas),
              if (calc != null) ...[const SizedBox(height: 12), PartCalcCard(calc)],
            ],
            const SizedBox(height: 22),
            _Section(tr('How to choose'), null),
            const SizedBox(height: 8),
            _Numbered(part.choose, bullets: true),
            const SizedBox(height: 22),
            _Section(tr('Common models'), tr('Make · model number · rating')),
            const SizedBox(height: 10),
            _ModelsTable(part.models),
            if (shortForms.isNotEmpty) ...[
              const SizedBox(height: 22),
              _Section(tr('Short forms on this page'), null),
              const SizedBox(height: 8),
              AppCard(
                padding: const EdgeInsets.all(14),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  for (final e in shortForms)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Text.rich(TextSpan(children: [
                        TextSpan(text: '${e.key}  ', style: const TextStyle(fontWeight: FontWeight.w700)),
                        TextSpan(text: tr(e.value)),
                      ]), style: const TextStyle(fontSize: 13.5, height: 1.4, color: AppColors.ink)),
                    ),
                ]),
              ),
            ],
            if (part.safety != null) ...[
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.amberSoft,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.amberLine),
                ),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Icon(Icons.warning_amber_rounded, color: AppColors.amberDark),
                  const SizedBox(width: 10),
                  Expanded(child: Text(part.safety!, style: const TextStyle(fontSize: 14, height: 1.45, color: AppColors.safetyText))),
                ]),
              ),
            ],
            const SizedBox(height: 18),
            Text(
              mech
                  ? tr("Model numbers are common catalogue examples. Check load ratings, sizes and mounting in the maker's catalogue before ordering.")
                  : tr("Model numbers are common catalogue examples. Check rating, coil voltage and terminal numbers in the maker's datasheet before ordering."),
              style: const TextStyle(fontSize: 12, color: AppColors.placeholder, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title, this.sub);
  final String title;
  final String? sub;

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
      if (sub != null) ...[
        const SizedBox(height: 2),
        Text(sub!, style: const TextStyle(fontSize: 12.5, color: AppColors.grey, height: 1.4)),
      ],
    ]);
  }
}

class _Numbered extends StatelessWidget {
  const _Numbered(this.items, {this.bullets = false});
  final List<String> items;
  final bool bullets;

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      for (final (i, s) in items.indexed)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: bullets ? AppColors.blueSoft : AppColors.ink, borderRadius: BorderRadius.circular(7)),
              child: bullets
                  ? const Icon(Icons.check, size: 15, color: AppColors.blueText)
                  : Text('${i + 1}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.amber)),
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(s, style: const TextStyle(fontSize: 14.5, height: 1.45))),
          ]),
        ),
    ]);
  }
}

class _ModelsTable extends StatelessWidget {
  const _ModelsTable(this.models);
  final List<PartModel> models;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(children: [
        for (final (i, m) in models.indexed)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(border: i == 0 ? null : const Border(top: BorderSide(color: AppColors.line))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(m.make, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.grey)),
              const SizedBox(height: 3),
              SelectableText(m.model, style: const TextStyle(fontFamily: mono, fontSize: 14, fontWeight: FontWeight.w700)),
              const SizedBox(height: 3),
              Text(m.spec, style: const TextStyle(fontSize: 13, color: AppColors.grey, height: 1.35)),
            ]),
          ),
      ]),
    );
  }
}

class _FormulaList extends StatelessWidget {
  const _FormulaList(this.formulas);
  final List<Formula> formulas;

  /// Part formulas write subscripts with an underscore (`T_out`); the textbook renderer
  /// takes them in brackets (`T(out)`) and prints the word small below the letter.
  static String _textbook(String e) =>
      e.replaceAllMapped(RegExp(r'([A-Za-zηθωαμσρΔ])_([A-Za-z0-9]+)'), (m) => '${m[1]}(${m[2]})');

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(children: [
        for (final (i, f) in formulas.indexed)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(border: i == 0 ? null : const Border(top: BorderSide(color: AppColors.line))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(f.name, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.grey)),
              const SizedBox(height: 4),
              const SizedBox(height: 2),
              // Printed like a textbook formula, the same as in the lessons.
              MathText(
                _textbook(f.expr),
                size: 20,
                fallbackStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, height: 1.35),
              ),
              if (f.where.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(f.where, style: const TextStyle(fontSize: 12.5, color: AppColors.grey, height: 1.4)),
              ],
              SeeAnimationButton(_textbook(f.expr)),
            ]),
          ),
      ]),
    );
  }
}

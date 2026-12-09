import 'package:material_ui/material_ui.dart';

import '../data/modules.dart';
import '../data/parts.dart';
import '../services/content_service.dart';
import '../data/tracks.dart';
import '../main.dart';
import '../services/app_data.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/part_calcs.dart';
import 'calculators_screen.dart';
import 'course_screen.dart';
import 'domain_screen.dart';
import 'learn_screen.dart';
import '../l10n/lang.dart';

void openSearch(BuildContext context) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const SearchScreen()));

/// One thing you can jump to from search.
class SearchItem {
  SearchItem({required this.kind, required this.title, required this.sub, required this.icon, required this.text, required this.open});
  final String kind;
  final String title;
  final String sub;
  final IconData icon;

  /// Everything searchable, lower case.
  final String text;
  final void Function(BuildContext context) open;
}

/// Builds the search index from courses, lessons, parts, calculators and sections.
List<SearchItem> buildSearchIndex(AppData data, List<Part> parts, [List<Lesson> allLessons = const []]) {
  final lessons = {for (final l in allLessons) l.moduleId: l};
  final items = <SearchItem>[];
  void push(BuildContext c, Widget w, [String name = 'screen', Object? arg]) =>
      Navigator.of(c).push(MaterialPageRoute<void>(settings: RouteSettings(name: name, arguments: arg), builder: (_) => w));

  for (final d in Domain.values) {
    items.add(SearchItem(
      kind: 'Section',
      title: d.title,
      sub: d.sub,
      icon: domainIcon(d),
      text: '${d.title} ${d.sub} engineering'.toLowerCase(),
      open: (c) => openDomain(c, d),
    ));
  }
  for (final t in tracks) {
    items.add(SearchItem(
      kind: 'Course',
      title: t.title,
      sub: t.sub,
      icon: trackIcon(t),
      text: '${t.title} ${t.sub} ${t.label} course'.toLowerCase(),
      open: (c) => openCourse(c, t.id),
    ));
  }
  for (final m in data.modules) {
    final l = lessons[m.id];
    final body = l == null ? '' : '${l.intro} ${l.sections.map((s) => '${s.heading} ${s.body}').join(' ')} ${l.steps.join(' ')}';
    final track = trackById(m.track);
    items.add(SearchItem(
      kind: 'Lesson',
      title: m.title,
      sub: '${track.title} · Module ${m.number}',
      icon: Icons.menu_book_outlined,
      text: '${m.title} ${m.meta} ${track.title}\n$body'.toLowerCase(),
      open: (c) => data.statusOf(m) == ModuleStatus.locked
          ? Navigator.pushNamed(c, Routes.pro)
          : Navigator.pushNamed(c, Routes.lesson, arguments: m),
    ));
  }
  for (final cat in PartCategory.values) {
    items.add(SearchItem(
      kind: 'BOPs',
      title: cat.title,
      sub: '${cat.domain.title} · ${cat.sub}',
      icon: categoryIcon(cat),
      text: '${cat.title} ${cat.sub} bop bought out parts ${cat.domain.title}'.toLowerCase(),
      open: (c) => push(c, PartsListScreen(cat), 'parts', cat),
    ));
  }
  for (final p in parts) {
    items.add(SearchItem(
      kind: 'Part',
      title: p.name,
      sub: p.short,
      icon: categoryIcon(p.category),
      text: '${p.name} ${p.id} ${p.short} ${p.category.title} ${p.models.map((m) => '${m.make} ${m.model}').join(' ')}\n'
              '${p.kid} ${p.how.join(' ')} ${p.formulas.map((f) => f.name).join(' ')}'
          .toLowerCase(),
      open: (c) => push(c, PartDetailScreen(p), 'part', p),
    ));
  }
  for (final s in allCalcSpecs.values) {
    items.add(SearchItem(
      kind: 'Calculator',
      title: s.title,
      sub: s.sub,
      icon: s.icon,
      text: '${s.title} ${s.sub} calculator calculation'.toLowerCase(),
      open: (c) => push(c, PartCalcScreen(s), 'calculator', s.id),
    ));
  }
  items
    ..add(SearchItem(
      kind: 'Calculator',
      title: tr('Conveyor motor selection'),
      sub: tr('Belt pull, torque, power, gear ratio, IEC motor size'),
      icon: Icons.conveyor_belt,
      text: 'conveyor motor selection belt pull torque power gear ratio calculator'.toLowerCase(),
      open: (c) => push(c, const ConveyorCalcScreen(), 'calculator', 'conveyor'),
    ))
    ..add(SearchItem(
      kind: 'Calculator',
      title: tr('Ball screw motor selection'),
      sub: tr('Speed, torque, inertia ratio, critical speed'),
      icon: Icons.linear_scale,
      text: 'ball screw motor selection servo inertia ratio critical speed calculator',
      open: (c) => push(c, const BallScrewCalcScreen(), 'calculator', 'ballscrew-axis'),
    ))
    ..add(SearchItem(
      kind: 'Page',
      title: tr('Pro plan'),
      sub: tr('Unlock every module'),
      icon: Icons.workspace_premium_outlined,
      text: 'pro plan subscription upgrade premium',
      open: (c) => Navigator.pushNamed(c, Routes.pro),
    ));
  return items;
}

/// Ranks items for a query: every word must match; title hits come first.
List<SearchItem> searchItems(List<SearchItem> items, String query) {
  final words = query.toLowerCase().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
  if (words.isEmpty) return const [];
  final scored = <(int, SearchItem)>[];
  for (final it in items) {
    if (!words.every(it.text.contains)) continue;
    final title = it.title.toLowerCase();
    var score = 0;
    for (final w in words) {
      if (title.startsWith(w)) {
        score += 30;
      } else if (title.contains(w)) {
        score += 20;
      } else if (it.text.split('\n').first.contains(w)) {
        score += 8;
      }
    }
    score += switch (it.kind) { 'Section' || 'Course' => 4, 'Part' || 'Calculator' => 3, 'Lesson' => 2, _ => 0 };
    scored.add((score, it));
  }
  scored.sort((a, b) => b.$1.compareTo(a.$1));
  return [for (final s in scored.take(60)) s.$2];
}

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String _q = '';
  List<Lesson> _lessons = const [];

  @override
  void initState() {
    super.initState();
    // Lesson text for searching inside lessons (from Firebase; cached by Firestore after the first time).
    ContentService.instance.allLessons().then((l) {
      if (mounted) setState(() => _lessons = l);
    }).catchError((Object _) {});
  }

  static const _suggestions = ['MPCB', 'Ohm\'s law', 'Bearing', 'Gearbox', 'GD&T', 'Sensor', 'Pneumatic', 'Torque', 'VFD', 'Laser'];

  @override
  Widget build(BuildContext context) {
    final data = AppData.of(context);
    final index = buildSearchIndex(data, partsOf(context), _lessons);
    final hits = searchItems(index, _q);
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 16, 8),
            child: Row(children: [
              IconButton(icon: const Icon(Icons.arrow_back), tooltip: tr('Back'), onPressed: () => Navigator.pop(context)),
              Expanded(
                child: TextField(
                  key: const Key('global-search'),
                  autofocus: true,
                  onChanged: (v) => setState(() => _q = v),
                  textInputAction: TextInputAction.search,
                  decoration: searchDecoration(tr('Search lessons, parts, calculators…')),
                ),
              ),
            ]),
          ),
          Expanded(
            child: _q.trim().isEmpty
                ? ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 24), children: [
                    Text(tr('Try'), style: TextStyle(fontSize: 13, color: AppColors.grey)),
                    const SizedBox(height: 8),
                    Wrap(spacing: 8, runSpacing: 8, children: [
                      for (final s in _suggestions)
                        ActionChip(
                          label: Text(s),
                          backgroundColor: Colors.white,
                          side: const BorderSide(color: AppColors.muted),
                          onPressed: () => setState(() => _q = s),
                        ),
                    ]),
                    const SizedBox(height: 20),
                    Text(trf('{n} things to find: topics, lessons, parts, calculators.', {'n': index.length}),
                        style: const TextStyle(fontSize: 12.5, color: AppColors.placeholder)),
                  ])
                : hits.isEmpty
                    ? Center(
                        child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(tr('Nothing found. Try another word.'), style: TextStyle(color: AppColors.grey)),
                      ))
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                        itemCount: hits.length + 1,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, i) {
                          if (i == 0) {
                            return Text(trf(hits.length == 1 ? '1 result for "{q}"' : '{n} results for "{q}"', {'n': hits.length, 'q': _q.trim()}),
                                style: const TextStyle(fontSize: 12.5, color: AppColors.grey));
                          }
                          return _ResultRow(hits[i - 1]);
                        },
                      ),
          ),
        ]),
      ),
    );
  }
}

class _ResultRow extends StatelessWidget {
  const _ResultRow(this.item);
  final SearchItem item;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      onTap: () => item.open(context),
      child: Row(children: [
        IconTile(icon: item.icon, background: AppColors.amberSoft, size: 38, radius: 10),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(tr(item.kind), style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppColors.grey)),
            const SizedBox(height: 2),
            Text(item.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
            const SizedBox(height: 2),
            Text(item.sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: AppColors.grey)),
          ]),
        ),
        const Icon(Icons.chevron_right, color: AppColors.grey),
      ]),
    );
  }
}

InputDecoration searchDecoration(String hint) => InputDecoration(
      hintText: hint,
      prefixIcon: const Icon(Icons.search),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(vertical: 12),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.line)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.line)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.ink)),
    );

/// A search bar that opens the search page (used on Home and Learn).
class SearchBarButton extends StatelessWidget {
  const SearchBarButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: tr('Search the app'),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: () => openSearch(context),
        child: Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          decoration: const ShapeDecoration(color: Colors.white, shape: StadiumBorder(), shadows: softShadow),
          child: Row(children: [
            Icon(Icons.search, color: AppColors.grey),
            SizedBox(width: 10),
            Expanded(
              child: Text(tr('Search lessons, parts, calculators…'),
                  maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: AppColors.placeholder, fontSize: 14.5)),
            ),
          ]),
        ),
      ),
    );
  }
}

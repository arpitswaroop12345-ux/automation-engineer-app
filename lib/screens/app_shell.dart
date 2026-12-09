import 'package:material_ui/material_ui.dart';

import '../services/feedback_service.dart';
import '../theme.dart';
import 'calculators_screen.dart';
import 'home_screen.dart';
import 'jobs_screen.dart';
import 'learn_screen.dart';
import 'profile_screen.dart';
import '../l10n/lang.dart';

/// Bottom tab bar: Home · Learn · Calculate · Jobs · Profile.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _tab = 0;

  static const _tabNames = ['Home', 'Learn', 'Calculate', 'Jobs', 'Profile'];

  void _go(int i) {
    FeedbackService.instance.tab = _tabNames[i];
    setState(() => _tab = i);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(onOpenCalculators: () => _go(2), onOpenLearn: () => _go(1), onOpenProfile: () => _go(4)),
      const LearnScreen(),
      const CalculatorsScreen(),
      const JobsScreen(),
      const ProfileScreen(),
    ];
    const items = [
      (Icons.home_outlined, Icons.home_rounded, 'Home'),
      (Icons.menu_book_outlined, Icons.menu_book_rounded, 'Learn'),
      (Icons.calculate_outlined, Icons.calculate_rounded, 'Calculate'),
      (Icons.work_outline_rounded, Icons.work_rounded, 'Jobs'),
      (Icons.person_outline_rounded, Icons.person_rounded, 'Profile'),
    ];
    return Scaffold(
      body: IndexedStack(index: _tab, children: pages),
      // A floating pill bar on the grey ground; the selected tab sits in its own soft pill.
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.only(bottom: 10),
        child: Container(
          margin: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(32), boxShadow: softShadow),
          child: Row(children: [
            for (final (i, it) in items.indexed)
              Expanded(child: _NavItem(icon: _tab == i ? it.$2 : it.$1, label: tr(it.$3), selected: _tab == i, onTap: () => _go(i))),
          ]),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({required this.icon, required this.label, required this.selected, required this.onTap});
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : AppColors.grey;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          height: 56,
          decoration: ShapeDecoration(color: selected ? AppColors.primarySoft : Colors.transparent, shape: const StadiumBorder()),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, size: 23, color: color),
            const SizedBox(height: 3),
            Text(label, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 10.5, fontWeight: selected ? FontWeight.w700 : FontWeight.w500, color: color)),
          ]),
        ),
      ),
    );
  }
}

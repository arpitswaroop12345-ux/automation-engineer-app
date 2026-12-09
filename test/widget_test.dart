import 'package:automation_app/l10n/hi.dart';
import 'package:automation_app/l10n/lang.dart';
import 'package:automation_app/main.dart';
import 'package:automation_app/screens/calculators_screen.dart';
import 'package:automation_app/screens/course_screen.dart';
import 'package:automation_app/screens/domain_screen.dart';
import 'package:automation_app/screens/home_screen.dart';
import 'package:automation_app/screens/learn_screen.dart';
import 'package:automation_app/screens/profile_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// Scrolls the Profile tab until [text] is built and on screen.
Future<void> profileShows(WidgetTester tester, String text) async {
  await tester.scrollUntilVisible(find.text(text), 200,
      scrollable: find.descendant(of: find.byType(ProfileScreen), matching: find.byType(Scrollable)).first);
  await tester.pumpAndSettle();
}

/// Pops the top route directly (back buttons may be scrolled off screen).
Future<void> popTop(WidgetTester tester) async {
  tester.state<NavigatorState>(find.byType(Navigator).first).pop();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  testWidgets('sign in → domains → course → quiz → search → parts → calculators', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    // No Firebase in tests: content comes from the built-in seed and login buttons enter directly.
    await tester.pumpWidget(const AutomationApp());
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Phone number sign-in is coming soon.'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);

    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();
    expect(find.text('Hi, Engineer'), findsOneWidget);
    expect(find.text('Continue · Module 1'), findsOneWidget);
    expect(find.text('Basic electrical & electronics'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Choose your field'), 200,
        scrollable: find.descendant(of: find.byType(HomeScreen), matching: find.byType(Scrollable)).first);
    expect(find.text('Electrical'), findsOneWidget);

    // Profile signs out back to the login screen
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await profileShows(tester, 'Free plan');
    await profileShows(tester, 'Sign out');
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();

    // Electrical → Automation electrical engineer course
    await tester.scrollUntilVisible(find.text('Electrical'), 200,
        scrollable: find.descendant(of: find.byType(HomeScreen), matching: find.byType(Scrollable)).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Electrical'));
    await tester.pumpAndSettle();
    expect(find.byType(DomainScreen), findsOneWidget);
    expect(find.text('Basic electrical & electronics'), findsOneWidget);
    expect(find.text('3 · BOPs — bought-out parts'), findsOneWidget);
    await tester.tap(find.text('Automation electrical engineer'));
    await tester.pumpAndSettle();
    expect(find.text('0 of 10 modules done'), findsOneWidget);

    // Module 1: read, quiz, complete
    await tester.tap(find.text('What is industrial automation?'));
    await tester.pumpAndSettle();
    expect(find.text('The three layers'), findsOneWidget);
    await tester.tap(find.text('Take the quiz'));
    await tester.pumpAndSettle();
    expect(find.text('Question 1 of 4'), findsOneWidget);
    await tester.tap(find.text('PLC or relay control circuit'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Correct.'), findsOneWidget);
    await tester.tap(find.text('Next question'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Measure motor speed'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Not quite.'), findsOneWidget);
    await tester.tap(find.text('Next question'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('5 bar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next question'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('The wire is broken or the sensor has no supply'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('See result'));
    await tester.pumpAndSettle();
    expect(find.text('3 of 4 correct'), findsOneWidget);
    await tester.tap(find.text('Mark module complete'));
    await tester.pumpAndSettle();
    expect(find.text('1 of 10 modules done'), findsOneWidget);

    // DOL lesson shows its circuit drawing
    await tester.scrollUntilVisible(find.text('Reversing starter with interlocks'), 200,
        scrollable: find.descendant(of: find.byType(CourseScreen), matching: find.byType(Scrollable)).first);
    await tester.tap(find.text('Direct-on-Line starting'));
    await tester.pumpAndSettle();
    expect(find.text('Module 6'), findsOneWidget);
    expect(find.text('Control circuit. The self-holding branch is shown in amber.'), findsOneWidget);
    await tester.tap(find.byTooltip('Back to modules'));
    await tester.pumpAndSettle();
    await popTop(tester); // course
    await popTop(tester); // domain
    // Home now continues the started course.
    await tester.scrollUntilVisible(find.text('Continue · Module 2'), -200,
        scrollable: find.descendant(of: find.byType(HomeScreen), matching: find.byType(Scrollable)).first);
    expect(find.text('Continue · Module 2'), findsOneWidget);

    // Mechanical → Basic mechanics → a lesson with an animation
    final homeList = find.descendant(of: find.byType(HomeScreen), matching: find.byType(Scrollable)).first;
    await tester.scrollUntilVisible(find.text('Mechanical'), 200, scrollable: homeList);
    await tester.ensureVisible(find.text('Mechanical'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mechanical'));
    await tester.pumpAndSettle();
    expect(find.text('Mechanical design engineer'), findsOneWidget);
    expect(find.text('Power transmission'), findsOneWidget);
    await tester.tap(find.text('Basic mechanics'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Torque and moments'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Long spanner 0.5 m'), findsOneWidget);
    await tester.ensureVisible(find.text('Long spanner 0.5 m'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Long spanner 0.5 m'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('It turns!'), findsOneWidget);
    await popTop(tester); // lesson
    await popTop(tester); // course

    // Mechanical BOP: gearbox page with formulas and a calculator
    final domainList = find.descendant(of: find.byType(DomainScreen), matching: find.byType(Scrollable)).first;
    await tester.scrollUntilVisible(find.text('Power transmission'), 200, scrollable: domainList);
    await tester.ensureVisible(find.text('Power transmission'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Power transmission'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gearbox (speed reducer)'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    final detail = find.descendant(of: find.byType(PartDetailScreen), matching: find.byType(Scrollable)).first;
    await tester.scrollUntilVisible(find.text('How to calculate'), 300, scrollable: detail);
    expect(find.text('How to calculate'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Ratio i'), 300, scrollable: detail);
    await tester.ensureVisible(find.text('Ratio i'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.textContaining('20.0 : 1'), findsOneWidget); // 1440 ÷ 72
    await popTop(tester); // part
    await popTop(tester); // category
    await popTop(tester); // domain

    // Global search from Home (scroll back to the top first)
    await tester.drag(homeList, const Offset(0, 3000));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Search lessons, parts, calculators…'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('global-search')), 'mpcb');
    await tester.pump();
    expect(find.text('MPCB · Motor protection circuit breaker'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('global-search')), 'inertia');
    await tester.pump();
    expect(find.text('Moment of inertia'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('global-search')), 'bearing life');
    await tester.pump();
    await tester.tap(find.text('Ball bearing life'));
    await tester.pumpAndSettle();
    expect(find.text('L10h life'), findsOneWidget);
    expect(find.text('32018 h'), findsOneWidget); // (14.8 / 1.5)³ × 10⁶ ÷ (60 × 500)
    await popTop(tester); // calculator
    await popTop(tester); // search

    // Learn tab: both domains and the electrical parts library
    await tester.tap(find.text('Learn'));
    await tester.pumpAndSettle();
    expect(find.text('Basic electrical & electronics'), findsOneWidget);
    final learnList = find.descendant(of: find.byType(LearnScreen), matching: find.byType(Scrollable)).first;
    await tester.scrollUntilVisible(find.text('Protection'), 200, scrollable: learnList);
    await tester.ensureVisible(find.text('Protection'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Protection'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('MCB · Miniature circuit breaker'));
    // Part pages run endless animations, so pump a fixed time instead of pumpAndSettle.
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    // The definition comes first on every part page.
    expect(find.text('What is it?'), findsOneWidget);
    final mcb = find.descendant(of: find.byType(PartDetailScreen), matching: find.byType(Scrollable)).first;
    await tester.scrollUntilVisible(find.text('In plain words'), 200, scrollable: mcb);
    expect(find.text('In plain words'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Short circuit'), 200, scrollable: mcb);
    await tester.ensureVisible(find.text('Short circuit'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('Short circuit'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.textContaining('A huge current'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Acti9 iC60N · A9F74106'), 300, scrollable: mcb);
    await tester.ensureVisible(find.text('Acti9 iC60N · A9F74106'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Acti9 iC60N · A9F74106'), findsOneWidget);
    await popTop(tester);
    await popTop(tester);

    // Calculators
    await tester.tap(find.text('Calculate'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Conveyor motor selection'));
    await tester.pumpAndSettle();
    expect(find.text('0.37 kW'), findsOneWidget);
    await tester.tap(find.byTooltip('Back to calculators'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ball screw motor selection'));
    await tester.pumpAndSettle();
    expect(find.text('0.58 N·m peak'), findsOneWidget);
    await tester.tap(find.byTooltip('Back to calculators'));
    await tester.pumpAndSettle();
    final calcList = find.descendant(of: find.byType(CalculatorsScreen), matching: find.byType(Scrollable)).first;
    await tester.scrollUntilVisible(find.text('Pneumatic cylinder'), 200, scrollable: calcList);
    await tester.tap(find.text('Pneumatic cylinder'));
    await tester.pumpAndSettle();
    expect(find.text('1178 N'), findsOneWidget); // 6 bar × π × 50² ÷ 4 ÷ 10
  });

  testWidgets('language switch turns the screens into Hindi and back', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    addTearDown(() => appLang.value = AppLang.en);

    await tester.pumpWidget(const AutomationApp());
    await tester.tap(find.text('हिंदी'));
    await tester.pumpAndSettle();
    expect(find.text('Google से आगे बढ़ें'), findsOneWidget);

    await tester.tap(find.text('Google से आगे बढ़ें'));
    await tester.pumpAndSettle();
    expect(find.text('नमस्ते, Engineer'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('अपना field चुनें'), 200,
        scrollable: find.descendant(of: find.byType(HomeScreen), matching: find.byType(Scrollable)).first);

    await tester.tap(find.text('प्रोफ़ाइल'));
    await tester.pumpAndSettle();
    await profileShows(tester, 'App की भाषा');
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('App language'), findsOneWidget);
    await profileShows(tester, 'Free plan');
  });

  test('every Hindi template keeps the same {placeholders} as the English text', () {
    final ph = RegExp(r'\{\w+\}');
    for (final e in hiStrings.entries) {
      final a = ph.allMatches(e.key).map((m) => m[0]).toSet();
      final b = ph.allMatches(e.value).map((m) => m[0]).toSet();
      expect(b, a, reason: e.key);
    }
  });
}

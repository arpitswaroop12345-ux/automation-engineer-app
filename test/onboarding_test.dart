import 'package:automation_app/data/learner_profile.dart';
import 'package:automation_app/l10n/lang.dart';
import 'package:automation_app/screens/onboarding_screen.dart';
import 'package:automation_app/services/content_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _Recorder extends LocalContentService {
  Map<String, Object>? saved;
  @override
  Future<void> saveProfile(Map<String, Object> answers) async => saved = answers;
}

void main() {
  tearDown(() => appLang.value = AppLang.en);

  test('the questions follow the answers', () {
    final student = activeQuestions({'who': 'student', 'study': 'btech'}).map((q) => q.id);
    expect(student, containsAll(['study', 'branch', 'year']));
    expect(student, isNot(contains('role')));
    final pro = activeQuestions({'who': 'pro'}).map((q) => q.id);
    expect(pro, containsAll(['role', 'education', 'interests', 'source']));
    expect(pro, isNot(contains('dept')));
    expect(pro.length, 5);
    expect(pro, isNot(contains('study')));
    final school = activeQuestions({'who': 'student', 'study': 'school'}).map((q) => q.id);
    expect(school, contains('schoolClass'));
    expect(school, isNot(contains('branch')));
  });

  test('the AI gets a plain-English summary of the learner', () {
    final s = describeLearner({'who': 'pro', 'role': 'assembly', 'education': 'iti', 'interests': ['plc', 'fluid']});
    expect(s, contains('Assembly / fitter'));
    expect(s, contains('PLC and automation, Pneumatics and hydraulics'));
  });

  testWidgets('a professional answers every question and the answers are saved', (tester) async {
    final rec = _Recorder();
    ContentService.instance = rec;
    var done = false;
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: OnboardingScreen(onDone: () => done = true)));

    Future<void> pick(String label) async {
      await tester.ensureVisible(find.text(label));
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pumpAndSettle(const Duration(milliseconds: 400));
    }

    expect(find.text('Set up your learning'), findsOneWidget);
    await pick('Working professional');
    await pick('Assembly / fitter');
    await pick('ITI');
    await tester.tap(find.text('PLC and automation'));
    await tester.tap(find.text('Pneumatics and hydraulics'));
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await pick('YouTube');
    await tester.tap(find.text('Finish'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(done, isTrue);
    expect(rec.saved!['role'], 'assembly');
    expect(rec.saved!['interests'], ['plc', 'fluid']);
    expect(rec.saved!['source'], 'youtube');
    expect(rec.saved!.containsKey('study'), isFalse);
  });

  testWidgets('the questions switch to Hindi', (tester) async {
    ContentService.instance = _Recorder();
    await tester.pumpWidget(MaterialApp(home: OnboardingScreen(onDone: () {})));
    await tester.tap(find.text('हिंदी'));
    await tester.pumpAndSettle();
    expect(find.text('आप क्या करते हैं?'), findsOneWidget);
    expect(find.text('नौकरी ढूंढ रहे हैं'), findsOneWidget);
  });
}

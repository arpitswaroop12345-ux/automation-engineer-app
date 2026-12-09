import 'package:automation_app/data/modules.dart';
import 'package:automation_app/l10n/lang.dart';
import 'package:automation_app/services/ai_quiz.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() => appLang.value = AppLang.en);

  final doc = {
    'moduleId': 'eb-01',
    'title': 'Voltage',
    'intro': 'Push',
    'diagram': 'ohm',
    'sections': [
      {'heading': 'A', 'body': 'a', 'diagram': 'ohm'},
      {'heading': 'B', 'body': 'b'},
    ],
    'quiz': [
      {'question': 'Q?', 'options': ['x', 'y', 'z'], 'correct': 1, 'explanation': 'e'},
    ],
    'hi': {
      'title': 'वोल्टेज',
      'sections': [
        {'heading': 'ए', 'body': 'अ'},
      ],
      'quiz': [
        {'question': 'सवाल?', 'options': ['क', 'ख', 'ग'], 'explanation': 'क्योंकि'},
      ],
    },
  };

  test('English reads the English fields', () {
    final l = Lesson.fromMap(doc);
    expect(l.title, 'Voltage');
    expect(l.quiz.first.question, 'Q?');
  });

  test('Hindi lays the hi text over English and keeps everything else', () {
    appLang.value = AppLang.hi;
    final l = Lesson.fromMap(doc);
    expect(l.title, 'वोल्टेज');
    expect(l.intro, 'Push'); // not translated: stays English
    expect(l.sections[0].heading, 'ए');
    expect(l.sections[0].diagram, 'ohm'); // non-text fields untouched
    expect(l.sections[1].heading, 'B');
    expect(l.quiz.first.options, ['क', 'ख', 'ग']);
    expect(l.quiz.first.correct, 1);
    expect(l.diagram, 'ohm');
  });

  test('AI quiz JSON is read and bad questions are dropped', () {
    final qs = AiQuiz.parse('''```json
[{"question":"Q1","options":["a","b","c"],"correct":2,"explanation":"why"},
 {"question":"bad","options":["a"],"correct":0},
 {"question":"Q3","options":["a","b"],"correct":"1"},
 {"question":"Q4","options":["a","b"],"correct":5}]
```''');
    expect(qs.map((q) => q.question), ['Q1', 'Q3']);
    expect(qs[1].correct, 1);
    expect(AiQuiz.parse('sorry'), isEmpty);
  });
}

import 'package:automation_app/data/seed_content.dart';
import 'package:automation_app/data/seed_parts.dart';
import 'package:automation_app/services/ai_grounding.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final lessons = seedLessons;

  test('glossary gives the machine-building meaning of BOP', () {
    expect(aiDomainRules, contains('BOP = bought-out part'));
  });

  test('a BOP question finds the design-for-manufacture chapter', () {
    final n = groundingNotes('what is BOP', lessons: lessons, parts: seedParts);
    expect(n, contains('bought-out'));
  });

  test('a tap drill question finds the tap drill table', () {
    final n = groundingNotes('tap drill size for M8 thread', lessons: lessons, parts: seedParts);
    expect(n, contains('M8'));
  });

  test('a question about a part finds the part', () {
    final n = groundingNotes('how does an FRL unit work', lessons: lessons, parts: seedParts);
    expect(n.toLowerCase(), contains('regulator'));
  });

  test('nothing for an unrelated question', () {
    expect(groundingNotes('hello', lessons: lessons, parts: seedParts), isEmpty);
  });
}

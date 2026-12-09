import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:automation_app/data/photos.dart';
import 'package:automation_app/data/seed_content.dart';
import 'package:automation_app/data/seed_parts.dart';

void main() {
  test('every photo has its file and a credit', () {
    for (final e in photos.entries) {
      expect(File('assets/photos/${e.key}.jpg').existsSync(), isTrue, reason: e.key);
      expect(e.value.credit, contains('Wikimedia Commons'), reason: e.key);
      expect(e.value.caption.trim(), isNotEmpty, reason: e.key);
    }
  });

  test('every section photo is attached to a real section', () {
    final attached = <String>{};
    for (final l in seedLessons) {
      for (final s in l.sections) {
        if (s.photo != null) {
          attached.add('${l.moduleId}|${s.heading}');
          expect(photos.containsKey(s.photo), isTrue, reason: s.photo);
        }
      }
    }
    for (final k in sectionPhotos.keys) {
      expect(attached, contains(k), reason: 'no section "$k"');
    }
  });

  test('part photos belong to real parts', () {
    final ids = {for (final p in seedParts) 'part_${p.id}'};
    for (final k in photos.keys.where((k) => k.startsWith('part_'))) {
      expect(ids, contains(k));
    }
  });
}

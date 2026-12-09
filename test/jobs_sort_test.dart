import 'package:flutter_test/flutter_test.dart';
import 'package:automation_app/services/jobs_service.dart';

Job _j(String id, String posted, [DateTime? added]) =>
    Job(id: id, title: id, company: 'c', location: 'l', url: 'https://x/$id', postedOn: posted, addedAt: added);

void main() {
  test('jobs are sorted newest post first', () {
    final list = JobsService.sortByPosted([
      _j('old', '2026-11-17'),
      _j('new', '2026-12-07'),
      _j('noDate', '', DateTime(2026, 12, 5, 9)),
      _j('mid', '2026-12-04'),
      _j('new2', '2026-12-07'),
    ]);
    expect(list.map((j) => j.id), ['new', 'new2', 'noDate', 'mid', 'old']);
  });
}

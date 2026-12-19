import 'package:flutter_test/flutter_test.dart';
import 'package:mapkathi/models.dart';

void main() {
  test('student json round trip keeps topics and behaviour', () {
    final s = Student(name: 'রাহুল', className: 'পঞ্চম', batchId: 'b1');
    s.subjects.add(SubjectRecord(
      name: 'অঙ্ক',
      strength: 2,
      topics: [Topic(name: 'ভগ্নাংশ', strength: 1, struggling: true)],
    ));
    s.behaviour.add(BehaviourEntry(
      date: DateTime(2026, 12, 18),
      punctuality: 2,
      attention: 3,
      homework: 2,
      discipline: 4,
      note: 'ক্লাসে কথা বলেছে',
    ));
    s.notes.add(NoteEntry(date: DateTime(2026, 12, 18), text: 'বাড়িতে অভিভাবকের সাথে কথা বলতে হবে'));

    final copy = Student.fromJson(s.toJson());
    expect(copy.name, 'রাহুল');
    expect(copy.subjects.single.topics.single.name, 'ভগ্নাংশ');
    expect(copy.weakTopics.length, 1);
    expect(copy.behaviour.single.note, 'ক্লাসে কথা বলেছে');
    expect(copy.notes.single.text, contains('অভিভাবক'));
    expect(copy.attention, greaterThan(30));
  });
}

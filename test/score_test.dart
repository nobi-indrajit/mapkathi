// ignore_for_file: avoid_print
import 'package:flutter_test/flutter_test.dart';
import 'package:mapkathi/models.dart';

void main() {
  test('absence pattern', () {
    final s = Student(name: 'রাহুল দাস', batchId: 'b1', behaviour: [
      BehaviourEntry(date: DateTime(2026, 12, 18), present: false),
      BehaviourEntry(date: DateTime(2026, 12, 16), present: false),
      BehaviourEntry(date: DateTime(2026, 12, 14)),
      BehaviourEntry(date: DateTime(2026, 12, 12), present: false),
      BehaviourEntry(date: DateTime(2026, 12, 10)),
    ]);
    print('last5=${s.absencesInLastFive} pattern=${s.absencePattern} score=${s.hasScoreEvidence} needs=${s.needsAttention}');
    expect(s.absencesInLastFive, 3);
    expect(s.absencePattern, isTrue);
    expect(s.needsAttention, isTrue);
  });
}

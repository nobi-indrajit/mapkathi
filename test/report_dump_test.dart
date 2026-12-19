// ignore_for_file: avoid_print
import 'package:flutter_test/flutter_test.dart';
import 'package:mapkathi/l10n.dart';
import 'package:mapkathi/models.dart';
import 'package:mapkathi/screens/report.dart';

BehaviourEntry reg(DateTime d, {int overall = 0, bool present = true}) =>
    BehaviourEntry(date: d, overall: overall, present: present);

BehaviourEntry dims(DateTime d, int a, int b, int c, int e) => BehaviourEntry(
    date: d, punctuality: a, attention: b, homework: c, discipline: e);

Student mk(String name, List<BehaviourEntry> b, {List<SubjectRecord>? subs}) => Student(
      name: name,
      className: 'দশম গ্রেড',
      batchId: 'b1',
      behaviour: b,
      subjects: subs ?? [],
    );

void main() {
  final now = DateTime(2026, 12, 19);
  const l = L(AppLang.bn);

  test('dump', () {
    // A: nobody rated at all, attendance only from the register
    final a = mk('অরিন্দম ঘোষ', [
      reg(now.subtract(const Duration(days: 2))),
      reg(now.subtract(const Duration(days: 4)), present: false),
    ]);
    print('=== A nobody rated (attendance only, one absence)');
    print(buildParentReport(a, 'সন্ধ্যার অঙ্ক ব্যাচ ২', l));

    // B: two rated by the register's overall rating, three not
    final b1 = mk('বিক্রম সেন', [reg(now.subtract(const Duration(days: 2)), overall: 4)]);
    final b2 = mk('তুহিন মণ্ডল', [
      reg(now.subtract(const Duration(days: 2)), overall: 3),
      reg(now.subtract(const Duration(days: 5)), overall: 4),
    ]);
    final b3 = mk('সায়ন দে', [reg(now.subtract(const Duration(days: 3)))]);
    print('=== B1 rated overall 4 (one day)');
    print(buildParentReport(b1, 'সন্ধ্যার অঙ্ক ব্যাচ ২', l));
    print('=== B2 rated overall 3 and 4');
    print(buildParentReport(b2, 'সন্ধ্যার অঙ্ক ব্যাচ ২', l));
    print('=== B3 attendance only, same batch');
    print(buildParentReport(b3, 'সন্ধ্যার অঙ্ক ব্যাচ ২', l));

    // C: old style, four aspects rated - must still print four lines
    final c = mk('শুভদীপ চক্রবর্তী', [
      dims(now.subtract(const Duration(days: 1)), 5, 3, 4, 4),
      dims(now.subtract(const Duration(days: 3)), 4, 2, 3, 4),
    ]);
    print('=== C four aspects rated');
    print(buildParentReport(c, 'সন্ধ্যার অঙ্ক ব্যাচ ২', l));

    // D: mixed - one day with aspects, one with the register rating only
    final d = mk('রাহুল দাস', [
      dims(now.subtract(const Duration(days: 1)), 5, 5, 4, 4),
      reg(now.subtract(const Duration(days: 3)), overall: 3),
    ]);
    print('=== D mixed');
    print(buildParentReport(d, 'সন্ধ্যার অঙ্ক ব্যাচ ২', l));
    print('=== attention scores: A=${a.attention} B3=${b3.attention} B1=${b1.attention} C=${c.attention}');
    print('=== behaviourAvg: A=${a.behaviourAvg} B3=${b3.behaviourAvg} B1=${b1.behaviourAvg} C=${c.behaviourAvg}');
  });
}

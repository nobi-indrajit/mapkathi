import 'package:flutter/material.dart';

import '../l10n.dart';
import '../models.dart';
import '../nav.dart';
import '../store.dart';
import '../widgets.dart';
import 'student_detail.dart';

Future<void> openAttendance(BuildContext context, String batchId) =>
    Navigator.of(context).push(appRoute<void>(AttendanceScreen(batchId: batchId)));

/// Who came to the last few classes of one batch, read from the same daily
/// entries the rest of the app uses. Nothing extra to fill in.
const Color presentColor = Color(0xFF2E7D5B);
const Color absentColor = Color(0xFFD04B4B);

class AttendanceScreen extends StatelessWidget {
  final String batchId;

  const AttendanceScreen({super.key, required this.batchId});

  static const int _columns = 6;
  static const double _colWidth = 30;

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final l = store.l;
    final scheme = Theme.of(context).colorScheme;
    final batch = store.batchById(batchId);
    if (batch == null) {
      return Scaffold(
          body: Center(child: Text(l.t('ব্যাচ পাওয়া যায়নি', 'Batch not found'))));
    }
    final students = store.studentsOfBatch(batchId)
      ..sort((a, b) => a.name.compareTo(b.name));

    final days = <DateTime>{};
    for (final s in students) {
      for (final e in s.behaviour) {
        days.add(DateTime(e.date.year, e.date.month, e.date.day));
      }
    }
    final all = days.toList()..sort((a, b) => b.compareTo(a));
    final shown = all.take(_columns).toList();

    return Scaffold(
      appBar: AppBar(title: Text(l.attendance)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          SoftCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.fact_check_outlined, color: scheme.tertiary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(batch.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(l.attendanceSub,
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: scheme.onSurfaceVariant)),
                if (shown.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      _legend(context, presentColor, l.present),
                      const SizedBox(width: 14),
                      _legend(context, absentColor, l.absent),
                      const SizedBox(width: 14),
                      _legend(context, scheme.outlineVariant, l.noEntryMark),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          if (students.isEmpty)
            SoftCard(
                child: Text(l.noStudentsInBatch,
                    style: TextStyle(color: scheme.onSurfaceVariant)))
          else if (shown.isEmpty)
            SoftCard(
                child: Text(l.noAttendanceYet,
                    style: TextStyle(color: scheme.onSurfaceVariant)))
          else ...[
            SectionTitle(l.lastClasses(l.n(shown.length))),
            SoftCard(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Spacer(),
                      ...shown.map((d) => SizedBox(
                            width: _colWidth,
                            child: Column(
                              children: [
                                Text(l.n(d.day),
                                    textAlign: TextAlign.center,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelMedium
                                        ?.copyWith(
                                            fontWeight: FontWeight.w600,
                                            color: scheme.onSurfaceVariant)),
                                Text(l.n(d.month),
                                    textAlign: TextAlign.center,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                            fontSize: 9,
                                            color: scheme.onSurfaceVariant
                                                .withOpacity(0.7))),
                              ],
                            ),
                          )),
                    ],
                  ),
                  const SizedBox(height: 2),
                  ...students.map((s) => _studentRow(context, l, scheme, s, shown)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _legend(BuildContext context, Color color, String label) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }

  Widget _studentRow(BuildContext context, L l, ColorScheme scheme, Student s,
      List<DateTime> shown) {
    int came = 0;
    int marked = 0;
    final marks = shown.map((d) {
      final match = s.behaviour
          .where((e) =>
              e.date.year == d.year && e.date.month == d.month && e.date.day == d.day)
          .toList();
      if (match.isEmpty) return null;
      marked++;
      final present = match.first.present;
      if (present) came++;
      return present;
    }).toList();

    return InkWell(
      onTap: () => openStudent(context, s.id),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w600)),
                  if (marked > 0)
                    Text(l.attendedOf(l.n(came), l.n(marked)),
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: scheme.onSurfaceVariant)),
                ],
              ),
            ),
            ...marks.map((m) => SizedBox(
                  width: _colWidth,
                  child: Center(
                    child: Container(
                      width: 13,
                      height: 13,
                      decoration: BoxDecoration(
                        color: m == null
                            ? scheme.outlineVariant.withOpacity(0.5)
                            : m
                                ? presentColor
                                : absentColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                )),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../store.dart';
import '../theme.dart';
import '../widgets.dart';
import 'attendance.dart';
import 'student_detail.dart';

class BatchDetailScreen extends StatelessWidget {
  final String batchId;

  const BatchDetailScreen({super.key, required this.batchId});

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final l = store.l;
    final batch = store.batchById(batchId);
    final scheme = Theme.of(context).colorScheme;
    if (batch == null) {
      return Scaffold(body: Center(child: Text(l.t('ব্যাচ পাওয়া যায়নি', 'Batch not found'))));
    }
    final students = store.studentsOfBatch(batchId)
      ..sort((a, b) => b.attention.compareTo(a.attention));

    return Scaffold(
      appBar: AppBar(title: Text(batch.name)),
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
                    Icon(Icons.groups_rounded, color: scheme.tertiary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(batch.name,
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontWeight: FontWeight.w700)),
                    ),
                    Text(l.people(students.length),
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: scheme.onSurfaceVariant)),
                  ],
                ),
                if (batch.subject.isNotEmpty || batch.schedule.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    [if (batch.subject.isNotEmpty) batch.subject,
                     if (batch.schedule.isNotEmpty) batch.schedule].join(' • '),
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          SectionTitle(l.batchStudents,
              trailing: TextButton.icon(
                onPressed: () => openAttendance(context, batchId),
                icon: const Icon(Icons.fact_check_outlined, size: 18),
                label: Text(l.attendance),
              )),
          if (students.isEmpty)
            SoftCard(
              child: Text(l.noStudentsInBatch,
                  style: TextStyle(color: scheme.onSurfaceVariant)),
            )
          else
            ...students.map((s) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: SoftCard(
                    padding: const EdgeInsets.all(14),
                    onTap: () => openStudent(context, s.id),
                    child: Row(
                      children: [
                        ScoreRing(s.attention, size: 46, l: l),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(s.name,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w700)),
                              const SizedBox(height: 3),
                              Text(
                                s.lastEntryDate == null
                                    ? l.noEntryYet
                                    : '${l.latestEntry}: ${l.shortDate(s.lastEntryDate!)}',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: scheme.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                        if (s.absentLastEntry)
                          Pill(l.absent, color: const Color(0xFFD04B4B))
                        else
                          Pill(studentAttentionLabel(l, s),
                              color: studentAttentionColor(s)),
                      ],
                    ),
                  ),
                )),
        ],
      ),
    );
  }
}

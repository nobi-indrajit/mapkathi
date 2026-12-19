import 'package:flutter/material.dart';

import '../models.dart';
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
    final weak = weakTopicsOf(students);
    final totalTopics =
        students.fold<int>(0, (sum, s) => sum + s.allTopics.length);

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
          SectionTitle(l.weakTopicsTitle, subtitle: l.weakTopicsSub),
          if (totalTopics < 3)
            SoftCard(
              child: Text(l.notEnoughTopics,
                  style: TextStyle(color: scheme.onSurfaceVariant)),
            )
          else if (weak.isEmpty)
            SoftCard(
              child: Text(l.noWeakTopics,
                  style: TextStyle(color: scheme.onSurfaceVariant)),
            )
          else
            SoftCard(
              padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
              child: Column(
                children: [
                  for (var i = 0; i < weak.length; i++)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 20,
                            child: Text(l.n(i + 1),
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: scheme.onSurfaceVariant)),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(weak[i].name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(fontWeight: FontWeight.w600)),
                                if (weak[i].subject.isNotEmpty)
                                  Text(weak[i].subject,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                              color: scheme.onSurfaceVariant)),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Pill(l.people(weak[i].students),
                              color: const Color(0xFFB26B00)),
                        ],
                      ),
                    ),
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


class WeakTopic {
  final String name;
  final String subject;
  final int students;
  final double strength;

  const WeakTopic(this.name, this.subject, this.students, this.strength);
}

/// Ranks the topics a batch keeps getting wrong, counted once per student so a
/// single student with many entries cannot dominate the list.
List<WeakTopic> weakTopicsOf(List<Student> students) {
  final byName = <String, List<Topic>>{};
  final subjectOf = <String, String>{};
  final studentOf = <String, Set<String>>{};
  for (final s in students) {
    for (final sub in s.subjects) {
      for (final t in sub.topics) {
        final key = t.name.trim();
        if (key.isEmpty) continue;
        subjectOf.putIfAbsent(key, () => sub.name);
        (studentOf[key] ??= <String>{}).add(s.id);
        if (t.isWeak) (byName[key] ??= <Topic>[]).add(t);
      }
    }
  }
  final list = byName.entries.map((e) {
    final topics = e.value;
    final avg = topics.fold<int>(0, (a, t) => a + t.strength) / topics.length;
    return WeakTopic(
      e.key,
      subjectOf[e.key] ?? '',
      studentOf[e.key]?.length ?? topics.length,
      avg,
    );
  }).toList();
  list.sort((a, b) {
    final byCount = b.students.compareTo(a.students);
    if (byCount != 0) return byCount;
    final byStrength = a.strength.compareTo(b.strength);
    if (byStrength != 0) return byStrength;
    return a.name.compareTo(b.name);
  });
  return list.take(6).toList();
}

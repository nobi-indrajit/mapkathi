import 'package:flutter/material.dart';

import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';
import 'student_detail.dart';
import 'student_editor.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    final students = [...store.students]..sort((a, b) => b.attention.compareTo(a.attention));
    final needAttention = students.where((s) => s.attention >= 30).toList();
    final today = DateTime.now();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('মাপকাঠি',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w700, letterSpacing: 0.2)),
                  const SizedBox(height: 4),
                  Text(bengaliDate(today),
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: scheme.onSurfaceVariant)),
                ],
              ),
            ),
            FilledButton.tonalIcon(
              onPressed: () => openStudentEditor(context),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('নতুন ছাত্র'),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _TodayStrip(store: store),
        const SizedBox(height: 14),
        if (store.students.isEmpty)
          EmptyState(
            title: 'শুরু করুন প্রথম ছাত্র দিয়ে',
            message: 'নাম, ক্লাস আর ব্যাচ যোগ করুন। তারপর বিষয়ভিত্তিক শক্তি-দুর্বলতা, '
                'আচরণ আর নোট যোগ করলে এখানেই পুরো ছবিটা দেখা যাবে।',
            actionLabel: 'ছাত্র যোগ করুন',
            onAction: () => openStudentEditor(context),
          )
        else ...[
          Row(
            children: [
              Expanded(
                  child: StatTile(
                      label: 'ছাত্রছাত্রী',
                      value: bn(store.students.length),
                      icon: Icons.people_alt_rounded)),
              const SizedBox(width: 12),
              Expanded(
                  child: StatTile(
                      label: 'ব্যাচ',
                      value: bn(store.batches.length),
                      icon: Icons.groups_rounded,
                      accent: scheme.tertiary)),
              const SizedBox(width: 12),
              Expanded(
                  child: StatTile(
                      label: 'নজর দরকার',
                      value: bn(needAttention.length),
                      icon: Icons.priority_high_rounded,
                      accent: const Color(0xFFD04B4B))),
            ],
          ),
          const SizedBox(height: 22),
          const SectionTitle('যাদের এখন নজর দরকার',
              subtitle: 'আচরণ, দুর্বল টপিক আর সাম্প্রতিকতা মিলিয়ে হিসাব'),
          if (needAttention.isEmpty)
            SoftCard(
              child: Row(
                children: [
                  Icon(Icons.check_circle_rounded, color: attentionColor(20)),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text('এই মুহূর্তে কারও জন্য বাড়তি নজর দরকার নেই। '
                        'নতুন আচরণ বা নোট যোগ করলে হিসাব আবার আপডেট হবে।'),
                  ),
                ],
              ),
            )
          else
            ...needAttention.take(5).map((s) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _AttentionTile(student: s, batchName: store.batchName(s.batchId)),
                )),
          const SizedBox(height: 20),
          const SectionTitle('ব্যাচের দুর্বল বিষয়',
              subtitle: 'ব্যাচের গড় হিসাবে সবচেয়ে পিছিয়ে থাকা বিষয়'),
          _BatchWeakness(store: store),
          const SizedBox(height: 20),
          const SectionTitle('সাম্প্রতিক নোট'),
          _RecentNotes(store: store),
        ],
      ],
    );
  }
}

class _AttentionTile extends StatelessWidget {
  final Student student;
  final String batchName;

  const _AttentionTile({required this.student, required this.batchName});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final weak = student.weakTopics.take(2).map((t) => t.name).join(', ');
    final reason = weak.isNotEmpty
        ? 'দুর্বল: $weak'
        : student.behaviour.isNotEmpty
            ? 'আচরণ গড় ${bnFixed(student.behaviourAvg)}/৫'
            : 'এখনও আচরণ লেখা হয়নি';
    return SoftCard(
      onTap: () => openStudent(context, student.id),
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          ScoreRing(student.attention, size: 54),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(student.name,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 3),
                Text('${student.className.isEmpty ? 'ক্লাস নেই' : student.className} • $batchName',
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: scheme.onSurfaceVariant)),
                const SizedBox(height: 4),
                Text(reason,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: scheme.onSurfaceVariant)),
              ],
            ),
          ),
          Pill(attentionLabel(student.attention), color: attentionColor(student.attention)),
        ],
      ),
    );
  }
}

class _BatchWeakness extends StatelessWidget {
  final AppStore store;

  const _BatchWeakness({required this.store});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final rows = <Widget>[];
    for (final batch in store.batches) {
      final members = store.studentsOfBatch(batch.id);
      if (members.isEmpty) continue;
      final totals = <String, List<int>>{};
      for (final s in members) {
        for (final sub in s.subjects) {
          totals.putIfAbsent(sub.name, () => []).add(sub.strength);
        }
      }
      if (totals.isEmpty) {
        rows.add(Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: SoftCard(
            padding: const EdgeInsets.all(14),
            child: Text('${batch.name}: বিষয়ভিত্তিক তথ্য এখনও নেই',
                style: TextStyle(color: scheme.onSurfaceVariant)),
          ),
        ));
        continue;
      }
      final avgs = totals.entries
          .map((e) => MapEntry(e.key, e.value.reduce((a, b) => a + b) / e.value.length))
          .toList()
        ..sort((a, b) => a.value.compareTo(b.value));
      final worst = avgs.first;
      rows.add(Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: SoftCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(batch.name,
                        style: Theme.of(context)
                            .textTheme
                            .titleSmall
                            ?.copyWith(fontWeight: FontWeight.w700)),
                  ),
                  Text('${bn(members.length)} জন',
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: scheme.onSurfaceVariant)),
                ],
              ),
              const SizedBox(height: 10),
              for (final e in avgs.take(3))
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 96,
                        child: Text(e.key,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall),
                      ),
                      Expanded(child: MeterBar(e.value / 5, color: ratingColor(e.value.round()))),
                      const SizedBox(width: 8),
                      Text(bnFixed(e.value),
                          style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
              Text('সবচেয়ে দুর্বল: ${worst.key}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: ratingColor(worst.value.round()),
                      fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ));
    }
    if (rows.isEmpty) {
      return SoftCard(
        child: Text('ব্যাচ যোগ করলে এখানে ব্যাচভিত্তিক ছবিটা দেখা যাবে।',
            style: TextStyle(color: scheme.onSurfaceVariant)),
      );
    }
    return Column(children: rows);
  }
}

class _RecentNotes extends StatelessWidget {
  final AppStore store;

  const _RecentNotes({required this.store});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final entries = <MapEntry<Student, NoteEntry>>[];
    for (final s in store.students) {
      for (final n in s.notes) {
        entries.add(MapEntry(s, n));
      }
    }
    entries.sort((a, b) => b.value.date.compareTo(a.value.date));
    if (entries.isEmpty) {
      return SoftCard(
        child: Text('ছাত্রের প্রোফাইলে যা খুশি নোট লিখে রাখুন, এখানে সাম্প্রতিকগুলো দেখা যাবে।',
            style: TextStyle(color: scheme.onSurfaceVariant)),
      );
    }
    return Column(
      children: entries.take(5).map((e) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: SoftCard(
            padding: const EdgeInsets.all(14),
            onTap: () => openStudent(context, e.key.id),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(e.key.name,
                        style: Theme.of(context)
                            .textTheme
                            .titleSmall
                            ?.copyWith(fontWeight: FontWeight.w700)),
                    const Spacer(),
                    Text(shortDate(e.value.date),
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: scheme.onSurfaceVariant)),
                  ],
                ),
                const SizedBox(height: 6),
                Text(e.value.text,
                    maxLines: 3, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}


class _TodayStrip extends StatelessWidget {
  final AppStore store;

  const _TodayStrip({required this.store});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final today = DateTime.now();
    final entriesToday = store.students.fold<int>(
      0,
      (a, s) =>
          a +
          s.behaviour
              .where((e) =>
                  e.date.year == today.year &&
                  e.date.month == today.month &&
                  e.date.day == today.day)
              .length,
    );
    final notesToday = store.students.fold<int>(
      0,
      (a, s) =>
          a +
          s.notes
              .where((n) =>
                  n.date.year == today.year &&
                  n.date.month == today.month &&
                  n.date.day == today.day)
              .length,
    );
    return SoftCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(Icons.today_rounded, size: 20, color: scheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('আজ, ${bengaliDate(today)}',
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(
                  entriesToday == 0 && notesToday == 0
                      ? 'আজ এখনও কোনো এন্ট্রি হয়নি'
                      : 'আজ ${bn(entriesToday)}টি আচরণের এন্ট্রি, ${bn(notesToday)}টি নোট',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

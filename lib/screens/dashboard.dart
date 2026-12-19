import 'package:flutter/material.dart';

import '../l10n.dart';
import '../models.dart';
import '../nav.dart';
import '../store.dart';
import '../tokens.dart';
import '../theme.dart';
import '../widgets.dart';
import 'daily.dart';
import 'student_detail.dart';
import 'student_editor.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final l = store.l;
    final scheme = Theme.of(context).colorScheme;
    final students = [...store.students]..sort((a, b) => b.attention.compareTo(a.attention));
    // A run of absences puts a child here even when there is no score yet.
    final needAttention = students.where((s) => s.needsAttention).toList();

    return ListView(
      key: const PageStorageKey('dashboard'),
      padding: kPagePadding,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.appName,
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w700, letterSpacing: 0.2)),
                  const SizedBox(height: 4),
                ],
              ),
            ),
            FilledButton.tonalIcon(
              onPressed: () => openStudentEditor(context),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(l.newStudent),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _TodayStrip(store: store, l: l),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => Navigator.of(context).push(
                appRoute<void>(const DailyMarkingScreen())),
            icon: const Icon(Icons.checklist_rounded, size: 18),
            label: Text(l.markToday),
          ),
        ),
        _PendingToday(store: store, l: l),
        const SizedBox(height: 14),
        if (store.backupOverdue) ...[
          _BackupReminder(store: store, l: l),
          const SizedBox(height: 14),
        ],
        if (store.students.isEmpty)
          EmptyState(
            title: l.startFirstStudent,
            message: l.startFirstStudentBody,
            actionLabel: l.addStudent,
            onAction: () => openStudentEditor(context),
          )
        else ...[
          Row(
            children: [
              Expanded(
                  child: StatTile(
                      label: l.students,
                      value: l.n(store.students.length),
                      icon: Icons.people_alt_rounded)),
              const SizedBox(width: 12),
              Expanded(
                  child: StatTile(
                      label: l.batches,
                      value: l.n(store.batches.length),
                      icon: Icons.groups_rounded,
                      accent: scheme.tertiary)),
              const SizedBox(width: 12),
              Expanded(
                  // A red warning on a zero reads as an alarm with nothing
                  // behind it, so the tile calms down when nobody needs him.
                  child: StatTile(
                      label: l.flagged,
                      value: l.n(needAttention.length),
                      icon: needAttention.isEmpty
                          ? Icons.check_circle_rounded
                          : Icons.priority_high_rounded,
                      accent: needAttention.isEmpty
                          ? attentionColor(0)
                          : const Color(0xFFD04B4B))),
            ],
          ),
          const SizedBox(height: 22),
          SectionTitle(l.attentionSection, subtitle: l.attentionSectionSub),
          if (needAttention.isEmpty)
            SoftCard(
              child: Row(
                children: [
                  Icon(Icons.check_circle_rounded, color: attentionColor(20)),
                  const SizedBox(width: 12),
                  Expanded(child: Text(l.attentionNone)),
                ],
              ),
            )
          else
            ...needAttention.take(5).toList().asMap().entries.map((e) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: FadeSlideIn(
                    index: e.key,
                    child: _AttentionTile(
                        student: e.value,
                        batchName: store.batchName(e.value.batchId, l),
                        l: l),
                  ),
                )),
          const SizedBox(height: 20),
          SectionTitle(l.batchWeakness, subtitle: l.batchWeaknessSub),
          _BatchWeakness(store: store, l: l),
          const SizedBox(height: 20),
          SectionTitle(l.recentNotes),
          _RecentNotes(store: store, l: l),
        ],
      ],
    );
  }
}

class _AttentionTile extends StatelessWidget {
  final Student student;
  final String batchName;
  final L l;

  const _AttentionTile({required this.student, required this.batchName, required this.l});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final weak = student.weakTopics.take(2).map((t) => t.name).join(', ');
    // Only a rated day produces a behaviour line here. Attendance alone has
    // no score, and the label says which kind of average it is.
    // A pattern of absences is its own reason and is said in his words with the
    // count, not as a number out of a hundred he would have to interpret.
    final reason = weak.isNotEmpty
        ? '${l.weak}: $weak'
        : student.absencePattern
            ? l.absenceReason(student.absencesInLastFive)
            : student.behaviourAvg > 0
            ? '${student.behaviourAvgFromDimensions ? l.behaviourDims : l.behaviourOverall} '
                '${l.fixed(student.behaviourAvg)}${l.outOf5}'
            : student.absenceCount > 0
                ? l.absencesCount(student.absenceCount)
                : l.t('এখনও আচরণ লেখা হয়নি', 'No behaviour recorded yet');
    return SoftCard(
      onTap: () => openStudent(context, student.id),
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ScoreOrNoData(student, size: 54, l: l),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(student.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 3),
                Text(
                    '${student.className.isEmpty ? l.t('ক্লাস নেই', 'No class') : student.className} • $batchName',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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
                const SizedBox(height: 8),
                // On this card the pill's job is to say why he is here. A
                // student with no score is here because of his absences, so
                // the pill says that rather than "not enough information",
                // which would read as the app contradicting its own list.
                Pill(
                    student.hasScoreEvidence
                        ? studentAttentionLabel(l, student)
                        : l.absenceTag,
                    color: studentAttentionColor(student)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BatchWeakness extends StatelessWidget {
  final AppStore store;
  final L l;

  const _BatchWeakness({required this.store, required this.l});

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
            child: Text('${batch.name}: ${l.batchNeedsSubjects}',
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
                  Text(l.people(members.length),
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
                      Expanded(
                          child: MeterBar(e.value / 5,
                              color: ratingColor(e.value.round()))),
                      const SizedBox(width: 8),
                      Text(l.fixed(e.value),
                          style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
              Text('${l.weakestIs}: ${worst.key}',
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
        child: Text(l.batchNeedsBatch,
            style: TextStyle(color: scheme.onSurfaceVariant)),
      );
    }
    return Column(children: rows);
  }
}

class _RecentNotes extends StatelessWidget {
  final AppStore store;
  final L l;

  const _RecentNotes({required this.store, required this.l});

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
        child: Text(l.recentNotesEmpty,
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
                    Text(l.shortDate(e.value.date),
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: scheme.onSurfaceVariant)),
                  ],
                ),
                const SizedBox(height: 6),
                Text(e.value.text, maxLines: 3, overflow: TextOverflow.ellipsis),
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
  final L l;

  const _TodayStrip({required this.store, required this.l});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final today = DateTime.now();
    bool sameDay(DateTime d) =>
        d.year == today.year && d.month == today.month && d.day == today.day;
    final entriesToday = store.students
        .fold<int>(0, (a, s) => a + s.behaviour.where((e) => sameDay(e.date)).length);
    final notesToday = store.students
        .fold<int>(0, (a, s) => a + s.notes.where((n) => sameDay(n.date)).length);
    final absentToday = store.students.fold<int>(
        0,
        (a, s) => a + s.behaviour.where((e) => !e.present && sameDay(e.date)).length);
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
                Text('${l.today}, ${l.date(today)}',
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(
                  entriesToday == 0 && notesToday == 0
                      ? l.noEntriesToday
                      : '${l.todayCounts(entriesToday, notesToday)}'
                          '${absentToday > 0 ? ' • ${l.absentToday(absentToday)}' : ''}',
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


/// A quiet nudge, only while a backup is actually due. It disappears by
/// itself for a fortnight once he takes one.
class _BackupReminder extends StatelessWidget {
  final AppStore store;
  final L l;
  const _BackupReminder({required this.store, required this.l});

  Future<void> _take(BuildContext context) async {
    final result = await store.exportBackup();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(result == 'ok'
            ? l.backupMade
            : l.t('এই পেজ থেকে ফাইল নামানো যাচ্ছে না। পেজটি নতুন ট্যাবে খুলে আবার চেষ্টা করুন।',
                'The page could not save a file. Open it in a new tab and try again.'))));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final last = store.lastBackupAt;
    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.shield_outlined, color: scheme.tertiary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(l.backupReminderTitle,
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(l.backupReminderBody,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant)),
          const SizedBox(height: 6),
          Text(last == null ? l.neverBackedUp : '${l.lastBackup}: ${l.date(last)}',
              style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton.tonalIcon(
              onPressed: () => _take(context),
              icon: const Icon(Icons.download_rounded, size: 18),
              label: Text(l.backupNow),
            ),
          ),
        ],
      ),
    );
  }
}

/// Today's leftovers, right under the mark button. It only appears once he has
/// started marking today, and only for the batches he is marking today, so a
/// day off never turns into a list of missing entries. Tapping goes straight to
/// those students with only them on the screen.
class _PendingToday extends StatelessWidget {
  final AppStore store;
  final L l;

  const _PendingToday({required this.store, required this.l});

  bool _sameDay(DateTime d, DateTime today) =>
      d.year == today.year && d.month == today.month && d.day == today.day;

  void _open(BuildContext context, String batchId, List<Student> members) {
    Navigator.of(context).push(appRoute<void>(DailyMarkingScreen(
      initialBatchId: batchId,
      onlyIds: members.map((s) => s.id).toList(),
    )));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final today = DateTime.now();

    // A batch counts as taught today once somebody in it has an entry today.
    final batchesToday = <String>{};
    for (final s in store.students) {
      if (s.behaviour.any((e) => _sameDay(e.date, today))) batchesToday.add(s.batchId);
    }
    if (batchesToday.isEmpty) return const SizedBox.shrink();

    final todayDay = DateTime(today.year, today.month, today.day);
    final byBatch = <String, List<Student>>{};
    for (final s in store.students) {
      if (!batchesToday.contains(s.batchId)) continue;
      // Someone who joined after today was not in this class to be marked.
      if (DateTime(s.joined.year, s.joined.month, s.joined.day).isAfter(todayDay)) continue;
      if (s.behaviour.any((e) => _sameDay(e.date, today))) continue;
      byBatch.putIfAbsent(s.batchId, () => []).add(s);
    }
    if (byBatch.isEmpty) return const SizedBox.shrink();

    final total = byBatch.values.fold<int>(0, (a, list) => a + list.length);
    final single = byBatch.length == 1 ? byBatch.keys.first : null;

    void openSheet() {
      showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        builder: (ctx) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                child: Text(l.pendingTodaySheetTitle,
                    style: Theme.of(ctx)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700)),
              ),
              for (final entry in byBatch.entries)
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                  leading: const Icon(Icons.groups_rounded, size: 20),
                  title: Text(store.batchName(entry.key, l)),
                  trailing: Text(l.people(entry.value.length),
                      style: Theme.of(ctx)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: Theme.of(ctx).colorScheme.onSurfaceVariant)),
                  onTap: () {
                    Navigator.of(ctx).pop();
                    _open(context, entry.key, entry.value);
                  },
                ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: SoftCard(
        onTap: () {
          if (single != null) {
            _open(context, single, byBatch[single]!);
          } else {
            openSheet();
          }
        },
        padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
        child: Row(
          children: [
            Icon(Icons.pending_actions_rounded, size: 20, color: scheme.tertiary),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                      l.pendingTodayTitle(
                          total, single == null ? null : store.batchName(single, l)),
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(l.pendingTodaySub,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: scheme.onSurfaceVariant)),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: scheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

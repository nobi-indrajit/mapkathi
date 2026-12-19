import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n.dart';
import '../models.dart';
import '../phone.dart';
import '../nav.dart';
import '../store.dart';
import '../tokens.dart';
import '../theme.dart';
import '../widgets.dart';
import 'report.dart';
import 'student_editor.dart';

Future<void> openStudent(BuildContext context, String id) {
  return Navigator.of(context).push(appRoute<void>(StudentDetailScreen(studentId: id)));
}

class StudentDetailScreen extends StatefulWidget {
  final String studentId;

  const StudentDetailScreen({super.key, required this.studentId});

  @override
  State<StudentDetailScreen> createState() => _StudentDetailScreenState();
}

class _StudentDetailScreenState extends State<StudentDetailScreen> {
  /// The log shows the newest dozen entries; older ones are one tap away, so
  /// every entry can still be edited or deleted.
  bool _showAllEntries = false;

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final studentId = widget.studentId;
    final l = store.l;
    final student = store.students.where((s) => s.id == studentId).firstOrNull;
    if (student == null) {
      return Scaffold(body: Center(child: Text(l.studentGone)));
    }
    final scheme = Theme.of(context).colorScheme;
    final behaviour = student.behaviourSorted;
    // Newest first, straight from the append-only log.
    final sends = store.reportLog.where((e) => e.studentId == student.id).toList();
    final guardianDigits = phoneDialDigits(student.guardianPhone);
    final canCall = hasPhone(student.guardianPhone);

    return Scaffold(
      appBar: AppBar(
        title: Text(student.name),
        actions: [
          IconButton(
            tooltip: l.edit,
            onPressed: () => openStudentEditor(context, student: student),
            icon: const Icon(Icons.edit_outlined),
          ),
          PopupMenuButton<String>(
            onSelected: (v) async {
              if (v == 'delete') {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: Text(l.deleteStudentTitle),
                    content: Text(l.deleteStudentConfirm(student.name)),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: Text(l.no)),
                      FilledButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          child: Text(l.delete)),
                    ],
                  ),
                );
                if (ok == true) {
                  await store.deleteStudent(student.id);
                  if (context.mounted) Navigator.of(context).pop();
                }
              }
            },
            itemBuilder: (_) => [PopupMenuItem(value: 'delete', child: Text(l.deleteStudent))],
          ),
        ],
      ),
      body: ListView(
        key: const PageStorageKey('profile'),
        padding: kPagePadding,
        children: [
          SoftCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ScoreOrNoData(student, size: 62, caption: l.attentionCaption, l: l),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(student.name,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 4),
                          Text(
                            [
                              if (student.className.isNotEmpty) student.className,
                              store.batchName(student.batchId, l),
                              if (student.guardianName.isNotEmpty)
                                '${l.guardian}: ${student.guardianName}',
                            ].join(' • '),
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                          const SizedBox(height: 8),
                          Pill(studentAttentionLabel(l, student),
                              color: studentAttentionColor(student)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _kv(
                    context,
                    l.subjectAverage,
                    student.subjects.isEmpty
                        ? l.t('এখনও নেই', 'None yet')
                        : '${l.fixed(student.subjectAvg)}${l.outOf5}'),
                // The label says which average it is: the four aspects when he
                // rated them, otherwise the register's single rating. Days with
                // no rating contribute nothing.
                _kv(
                    context,
                    student.behaviourAvgFromDimensions
                        ? l.behaviourAverage
                        : l.behaviourOverall,
                    student.behaviourAvg > 0
                        ? '${l.fixed(student.behaviourAvg)}${l.outOf5}'
                        : student.absenceCount > 0
                            ? l.absencesCount(student.absenceCount)
                            : l.t('এখনও নেই', 'None yet')),
                // "০টি" claims a measured none. With no topics at all nothing
                // was ever measured, and the card below already says what to
                // add, so the two counts stay away until there is something
                // to count.
                if (student.allTopics.isNotEmpty) ...[
                  _kv(context, l.weakTopicCount,
                      '${l.n(student.weakTopics.length)}${l.topicCountSuffix}'),
                  _kv(context, l.strongTopicCount,
                      '${l.n(student.strongTopics.length)}${l.topicCountSuffix}'),
                ],
                // Two points make a line, not a trend, and one point makes a
                // strip with a dot at each end that looks like a chart that
                // failed to load. Three entries is the first honest trend.
                if (behaviour.where((b) => b.hasRating).length >= 3) ...[
                  const SizedBox(height: 14),
                  Text(l.behaviourTrend,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: scheme.onSurfaceVariant)),
                  const SizedBox(height: 6),
                  Sparkline(
                      behaviour
                          .where((b) => b.hasRating)
                          .toList()
                          .reversed
                          .map((b) => b.rating!)
                          .toList(),
                      startLabel: l.shortDate(behaviour
                          .where((b) => b.hasRating)
                          .toList()
                          .last
                          .date),
                      endLabel: l.shortDate(behaviour
                          .where((b) => b.hasRating)
                          .toList()
                          .first
                          .date)),
                ],
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                        builder: (_) => ReportScreen(studentId: student.id))),
                    icon: const Icon(Icons.description_outlined),
                    label: Text(l.makeReport),
                  ),
                ),
                if (canCall) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(Icons.person_outline_rounded,
                          size: 16, color: scheme.onSurfaceVariant),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(prettyPhone(guardianDigits),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w600)),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        height: 40,
                        child: FilledButton.tonalIcon(
                          onPressed: () => _callGuardian(context, guardianDigits),
                          icon: const Icon(Icons.call_rounded, size: 18),
                          label: Text(l.callGuardian),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 22),
          SectionTitle(l.subjectsAndTopics,
              subtitle: l.subjectsAndTopicsSub,
              trailing: TextButton.icon(
                onPressed: () => _editSubject(context, student, null),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: Text(l.subject),
              )),
          if (student.subjects.isEmpty)
            SoftCard(child: Text(l.noSubjectYet, style: TextStyle(color: scheme.onSurfaceVariant)))
          else
            ...student.subjects.map((sub) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: SoftCard(
                    padding: const EdgeInsets.all(14),
                    onTap: () => _editSubject(context, student, sub),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(sub.name,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w700)),
                            ),
                            Pill(ratingWord(l, sub.strength),
                                color: ratingColor(sub.strength)),
                          ],
                        ),
                        const SizedBox(height: 10),
                        MeterBar(sub.strength / 5, color: ratingColor(sub.strength)),
                        if (sub.topics.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: sub.topics
                                .map((t) => Pill(
                                      t.name,
                                      color: t.isWeak
                                          ? const Color(0xFFD04B4B)
                                          : t.isStrong
                                              ? const Color(0xFF2E9168)
                                              : scheme.onSurfaceVariant,
                                      icon: t.isWeak
                                          ? Icons.trending_down_rounded
                                          : t.isStrong
                                              ? Icons.trending_up_rounded
                                              : null,
                                    ))
                                .toList(),
                          ),
                        ],
                      ],
                    ),
                  ),
                )),
          const SizedBox(height: 22),
          SectionTitle(l.behaviourWithDates,
              subtitle: l.behaviourSub,
              trailing: TextButton.icon(
                onPressed: () => _addBehaviour(context, student),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: Text(l.entry),
              )),
          if (behaviour.isEmpty)
            SoftCard(child: Text(l.behaviourEmpty, style: TextStyle(color: scheme.onSurfaceVariant)))
          else
            ...(_showAllEntries ? behaviour : behaviour.take(12)).map((b) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: SoftCard(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(l.shortDate(b.date),
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w700)),
                            const Spacer(),
                            Pill(
                                b.hasRating
                                    ? '${b.hasDimensions ? l.t('গড়', 'Avg') : l.overallBehaviour} '
                                        '${l.fixed(b.rating!)}${l.outOf5}'
                                    : (b.present ? l.attendanceOnly : l.absent),
                                color: b.hasRating
                                    ? ratingColor(b.rating!.round())
                                    : scheme.onSurfaceVariant),
                            SizedBox(
                              width: 30,
                              height: 30,
                              child: PopupMenuButton<String>(
                                tooltip: l.entryOptions,
                                padding: EdgeInsets.zero,
                                iconSize: 18,
                                icon: Icon(Icons.more_vert_rounded,
                                    color: scheme.onSurfaceVariant),
                                onSelected: (v) {
                                  if (v == 'edit') {
                                    _editBehaviour(context, student, b);
                                  } else if (v == 'clearRating') {
                                    _clearRating(context, student, b);
                                  } else {
                                    _deleteBehaviour(context, student, b);
                                  }
                                },
                                itemBuilder: (_) => [
                                  PopupMenuItem(
                                      value: 'edit',
                                      child: Row(
                                        children: [
                                          const Icon(Icons.edit_outlined, size: 18),
                                          const SizedBox(width: 10),
                                          Text(l.edit),
                                        ],
                                      )),
                                  // A day saved by the old register carries
                                  // ratings nobody gave. This clears those and
                                  // keeps the day; deleting would take the
                                  // attendance with it.
                                  if (b.hasRating)
                                    PopupMenuItem(
                                        value: 'clearRating',
                                        child: Row(
                                          children: [
                                            const Icon(Icons.restart_alt_rounded,
                                                size: 18),
                                            const SizedBox(width: 10),
                                            Text(l.clearRating),
                                          ],
                                        )),
                                  PopupMenuItem(
                                      value: 'delete',
                                      child: Row(
                                        children: [
                                          Icon(Icons.delete_outline_rounded,
                                              size: 18, color: scheme.error),
                                          const SizedBox(width: 10),
                                          Text(l.delete,
                                              style: TextStyle(color: scheme.error)),
                                        ],
                                      )),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        // The four bars only when he actually rated the four
                        // aspects. A register save has one rating, and four
                        // bars at zero would read as four bad scores.
                        if (b.hasDimensions) ...[
                          _scoreRow(context, l.punctualityShort, b.punctuality, l),
                          _scoreRow(context, l.attentionShort, b.attention, l),
                          _scoreRow(context, l.homeworkShort, b.homework, l),
                          _scoreRow(context, l.disciplineShort, b.discipline, l),
                        ],
                        if (b.note.trim().isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(b.note, style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ],
                    ),
                  ),
                )),
          if (behaviour.length > 12)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () =>
                    setState(() => _showAllEntries = !_showAllEntries),
                child: Text(_showAllEntries
                    ? l.showFewerEntries
                    : l.showAllEntries(l.n(behaviour.length))),
              ),
            ),
          const SizedBox(height: 22),
          SectionTitle(l.notes,
              subtitle: l.notesSub,
              trailing: TextButton.icon(
                onPressed: () => _addNote(context, student),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: Text(l.notes),
              )),
          if (student.notes.isEmpty)
            SoftCard(child: Text(l.notesEmpty, style: TextStyle(color: scheme.onSurfaceVariant)))
          else
            ...student.notesSorted.map((n) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: SoftCard(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(l.shortDate(n.date),
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: scheme.onSurfaceVariant)),
                            const Spacer(),
                            SizedBox(
                              width: 30,
                              height: 26,
                              child: PopupMenuButton<String>(
                                tooltip: l.noteOptions,
                                padding: EdgeInsets.zero,
                                iconSize: 18,
                                icon: Icon(Icons.more_vert_rounded,
                                    color: scheme.onSurfaceVariant),
                                onSelected: (v) => v == 'edit'
                                    ? _editNote(context, student, n)
                                    : _deleteNote(context, student, n),
                                itemBuilder: (_) => [
                                  PopupMenuItem(
                                      value: 'edit',
                                      child: Row(
                                        children: [
                                          const Icon(Icons.edit_outlined, size: 18),
                                          const SizedBox(width: 10),
                                          Text(l.edit),
                                        ],
                                      )),
                                  PopupMenuItem(
                                      value: 'delete',
                                      child: Row(
                                        children: [
                                          Icon(Icons.delete_outline_rounded,
                                              size: 18, color: scheme.error),
                                          const SizedBox(width: 10),
                                          Text(l.delete,
                                              style: TextStyle(color: scheme.error)),
                                        ],
                                      )),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(n.text),
                      ],
                    ),
                  ),
                )),
          const SizedBox(height: 22),
          SectionTitle(l.reportLogTitle, subtitle: l.reportLogSub),
          if (sends.isEmpty)
            SoftCard(
                child: Text(l.reportLogEmpty,
                    style: TextStyle(color: scheme.onSurfaceVariant)))
          else
            ...sends.map((e) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: SoftCard(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.send_rounded, size: 16, color: scheme.tertiary),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(l.reportLogRow(l.shortDate(e.forDate)),
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(fontWeight: FontWeight.w600)),
                              const SizedBox(height: 2),
                              Text(
                                  '${l.sentOn} ${l.shortDate(e.sentAt)} · ${l.clock(e.sentAt)}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(color: scheme.onSurfaceVariant)),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(e.phone.isEmpty ? l.noNumber : prettyPhone(e.phone),
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: scheme.onSurfaceVariant)),
                      ],
                    ),
                  ),
                )),
        ],
      ),
    );
  }

  /// Opens the phone's dialler on the guardian's number. Nothing is dialled
  /// until he presses call there, so a mistap cannot ring a parent.
  Future<void> _callGuardian(BuildContext context, String digits) async {
    var ok = false;
    try {
      ok = await launchUrl(Uri.parse('tel:$digits'));
    } catch (_) {
      ok = false;
    }
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppScope.of(context).l.callFailed)));
    }
  }

  Widget _kv(BuildContext context, String k, String v) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
              child: Text(k,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant))),
          Text(v,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _scoreRow(BuildContext context, String label, int v, L l) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          SizedBox(
              width: 78, child: Text(label, style: Theme.of(context).textTheme.bodySmall)),
          Expanded(child: MeterBar(v / 5, color: ratingColor(v), height: 6)),
          const SizedBox(width: 8),
          Text(l.n(v), style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }

  Future<void> _editSubject(BuildContext context, Student student, SubjectRecord? subject) async {
    final store = AppScope.of(context);
    final result = await showDialog<SubjectRecord>(
      context: context,
      builder: (_) => _SubjectDialog(subject: subject),
    );
    if (result == null) return;
    final i = student.subjects.indexWhere((s) => s.id == result.id);
    if (i >= 0) {
      student.subjects[i] = result;
    } else {
      student.subjects.add(result);
    }
    await store.updateStudent(student);
  }

  Future<void> _addBehaviour(BuildContext context, Student student) async {
    final store = AppScope.of(context);
    final entry = await showModalBottomSheet<BehaviourEntry>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _BehaviourSheet(),
    );
    if (entry == null) return;
    student.behaviour.add(entry);
    await store.updateStudent(student);
  }

  /// Editing an entry keeps the same record and the same date unless he picks
  /// another date in the sheet himself.
  Future<void> _editBehaviour(
      BuildContext context, Student student, BehaviourEntry entry) async {
    final store = AppScope.of(context);
    final edited = await showModalBottomSheet<BehaviourEntry>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _BehaviourSheet(initial: entry),
    );
    if (edited == null) return;
    final i = student.behaviour.indexWhere((e) => e.id == entry.id);
    if (i < 0) return;
    edited.id = entry.id;
    student.behaviour[i] = edited;
    await store.updateStudent(student);
  }

  /// Drops the numbers from one day and keeps the day. The entry stays with the
  /// same date and the same present or absent, and reads "শুধু উপস্থিতি" like a
  /// day saved by the new register. One entry at a time, on his say-so: some of
  /// those fours are real and the app must not guess which.
  Future<void> _clearRating(
      BuildContext context, Student student, BehaviourEntry entry) async {
    final store = AppScope.of(context);
    final l = store.l;
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.clearRating),
        content: Text(l.clearRatingConfirm(l.shortDate(entry.date))),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l.clearRating)),
        ],
      ),
    );
    if (ok != true) return;
    final wasOverall = entry.overall;
    final wasRatings = [
      entry.punctuality,
      entry.attention,
      entry.homework,
      entry.discipline
    ];
    entry.overall = 0;
    entry.punctuality = 0;
    entry.attention = 0;
    entry.homework = 0;
    entry.discipline = 0;
    await store.updateStudent(student);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(
      content: Text(l.ratingCleared(l.shortDate(entry.date))),
      action: SnackBarAction(
        label: l.undo,
        onPressed: () async {
          entry.overall = wasOverall;
          entry.punctuality = wasRatings[0];
          entry.attention = wasRatings[1];
          entry.homework = wasRatings[2];
          entry.discipline = wasRatings[3];
          await store.updateStudent(student);
        },
      ),
    ));
  }

  /// The entry leaves the list in place and can be put back from the same
  /// screen with one tap, at its old position.
  Future<void> _deleteBehaviour(
      BuildContext context, Student student, BehaviourEntry entry) async {
    final store = AppScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final i = student.behaviour.indexWhere((e) => e.id == entry.id);
    if (i < 0) return;
    student.behaviour.removeAt(i);
    await store.updateStudent(student);
    final l = store.l;
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(
      content: Text(l.entryDeleted(l.shortDate(entry.date))),
      action: SnackBarAction(
        label: l.undo,
        onPressed: () async {
          final at = i.clamp(0, student.behaviour.length);
          student.behaviour.insert(at, entry);
          await store.updateStudent(student);
        },
      ),
    ));
  }

  Future<void> _addNote(BuildContext context, Student student) async {
    final store = AppScope.of(context);
    final text = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _NoteSheet(),
    );
    if (text == null || text.trim().isEmpty) return;
    student.notes.add(NoteEntry(date: DateTime.now(), text: text.trim()));
    await store.updateStudent(student);
  }

  /// A note keeps its own date when edited; only its words change.
  Future<void> _editNote(BuildContext context, Student student, NoteEntry note) async {
    final store = AppScope.of(context);
    final text = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _NoteSheet(initial: note.text),
    );
    if (text == null || text.trim().isEmpty) return;
    final i = student.notes.indexWhere((n) => n.id == note.id);
    if (i < 0) return;
    student.notes[i] = NoteEntry(id: note.id, date: note.date, text: text.trim());
    await store.updateStudent(student);
  }

  Future<void> _deleteNote(BuildContext context, Student student, NoteEntry note) async {
    final store = AppScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final i = student.notes.indexWhere((n) => n.id == note.id);
    if (i < 0) return;
    student.notes.removeAt(i);
    await store.updateStudent(student);
    final l = store.l;
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(
      content: Text(l.noteDeleted(l.shortDate(note.date))),
      action: SnackBarAction(
        label: l.undo,
        onPressed: () async {
          final at = i.clamp(0, student.notes.length);
          student.notes.insert(at, note);
          await store.updateStudent(student);
        },
      ),
    ));
  }
}

class _SubjectDialog extends StatefulWidget {
  final SubjectRecord? subject;

  const _SubjectDialog({this.subject});

  @override
  State<_SubjectDialog> createState() => _SubjectDialogState();
}

class _SubjectDialogState extends State<_SubjectDialog> {
  late final TextEditingController _name;
  late int _strength;
  late List<Topic> _topics;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.subject?.name ?? '');
    _strength = widget.subject?.strength ?? 3;
    _topics = [...(widget.subject?.topics ?? <Topic>[])];
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _addTopic() async {
    final topic = await showDialog<Topic>(
      context: context,
      builder: (_) => const _TopicDialog(),
    );
    if (topic != null) setState(() => _topics.add(topic));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppScope.of(context).l;
    return AlertDialog(
      title: Text(widget.subject == null ? l.addSubject : l.editSubject),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _name,
              decoration: InputDecoration(labelText: l.subjectName),
            ),
            const SizedBox(height: 14),
            Text('${l.strength}: ${ratingWord(l, _strength)}'),
            Slider(
              value: _strength.toDouble(),
              min: 1,
              max: 5,
              divisions: 4,
              label: l.n(_strength),
              onChanged: (v) => setState(() => _strength = v.round()),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(child: Text(l.topic)),
                TextButton.icon(
                  onPressed: _addTopic,
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: Text(l.add),
                ),
              ],
            ),
            if (_topics.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Text(l.topicInsideHint),
              ),
            for (var i = 0; i < _topics.length; i++)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(_topics[i].name),
                subtitle: Text(
                    '${ratingWord(l, _topics[i].strength)}${_topics[i].struggling ? ' • ${l.strugglingHere}' : ''}'),
                trailing: IconButton(
                  icon: const Icon(Icons.close_rounded, size: 18),
                  onPressed: () => setState(() => _topics.removeAt(i)),
                ),
                onTap: () async {
                  final t = await showDialog<Topic>(
                    context: context,
                    builder: (_) => _TopicDialog(topic: _topics[i]),
                  );
                  if (t != null) setState(() => _topics[i] = t);
                },
              ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
        FilledButton(
          onPressed: () {
            final name = _name.text.trim();
            if (name.isEmpty) return;
            Navigator.pop(
              context,
              SubjectRecord(
                id: widget.subject?.id,
                name: name,
                strength: _strength,
                topics: _topics,
              ),
            );
          },
          child: Text(l.save),
        ),
      ],
    );
  }
}

class _TopicDialog extends StatefulWidget {
  final Topic? topic;

  const _TopicDialog({this.topic});

  @override
  State<_TopicDialog> createState() => _TopicDialogState();
}

class _TopicDialogState extends State<_TopicDialog> {
  late final TextEditingController _name;
  late int _strength;
  late bool _struggling;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.topic?.name ?? '');
    _strength = widget.topic?.strength ?? 3;
    _struggling = widget.topic?.struggling ?? false;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppScope.of(context).l;
    return AlertDialog(
      title: Text(widget.topic == null ? l.addTopic : l.editTopic),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _name,
            decoration: InputDecoration(labelText: l.topic, hintText: l.topicHint),
          ),
          const SizedBox(height: 12),
          Text('${l.strength}: ${ratingWord(l, _strength)}'),
          Slider(
            value: _strength.toDouble(),
            min: 1,
            max: 5,
            divisions: 4,
            label: l.n(_strength),
            onChanged: (v) => setState(() => _strength = v.round()),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _struggling,
            onChanged: (v) => setState(() => _struggling = v),
            title: Text(l.strugglingHere),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
        FilledButton(
          onPressed: () {
            final name = _name.text.trim();
            if (name.isEmpty) return;
            Navigator.pop(
              context,
              Topic(
                id: widget.topic?.id,
                name: name,
                strength: _strength,
                struggling: _struggling,
              ),
            );
          },
          child: Text(l.ok),
        ),
      ],
    );
  }
}

class _BehaviourSheet extends StatefulWidget {
  final BehaviourEntry? initial;

  const _BehaviourSheet({this.initial});

  @override
  State<_BehaviourSheet> createState() => _BehaviourSheetState();
}

class _BehaviourSheetState extends State<_BehaviourSheet> {
  late DateTime _date;
  late int _punctuality;
  late int _attention;
  late int _homework;
  late int _discipline;
  final TextEditingController _note = TextEditingController();

  @override
  void initState() {
    super.initState();
    final e = widget.initial;
    _date = e?.date ?? DateTime.now();
    // A day saved from the register carries 0 ("not rated"), and 0 is below
    // the slider's minimum, so an edit starts those sliders at 4.
    _punctuality = (e?.punctuality ?? 0) > 0 ? e!.punctuality : 4;
    _attention = (e?.attention ?? 0) > 0 ? e!.attention : 4;
    _homework = (e?.homework ?? 0) > 0 ? e!.homework : 4;
    _discipline = (e?.discipline ?? 0) > 0 ? e!.discipline : 4;
    _note.text = e?.note ?? '';
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppScope.of(context).l;
    final insets = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + insets),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
                widget.initial == null ? l.behaviourEntry : l.behaviourEntryEdit,
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _date,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2100),
                );
                if (picked != null) setState(() => _date = picked);
              },
              icon: const Icon(Icons.calendar_today_rounded, size: 18),
              label: Text(l.shortDate(_date)),
            ),
            const SizedBox(height: 8),
            _slider(l, l.punctuality, _punctuality, (v) => setState(() => _punctuality = v)),
            _slider(l, l.attention, _attention, (v) => setState(() => _attention = v)),
            _slider(l, l.homework, _homework, (v) => setState(() => _homework = v)),
            _slider(l, l.discipline, _discipline, (v) => setState(() => _discipline = v)),
            const SizedBox(height: 8),
            TextField(
              controller: _note,
              maxLines: 2,
              decoration: InputDecoration(labelText: l.optionalNote),
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  BehaviourEntry(
                    id: widget.initial?.id,
                    date: _date,
                    punctuality: _punctuality,
                    attention: _attention,
                    homework: _homework,
                    discipline: _discipline,
                    overall: widget.initial?.overall ?? 0,
                    note: _note.text.trim(),
                    present: widget.initial?.present ?? true,
                  ),
                );
              },
              child: Text(l.save),
            ),
          ],
        ),
      ),
    );
  }

  Widget _slider(L l, String label, int value, ValueChanged<int> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$label: ${ratingWord(l, value)}'),
        Slider(
          value: value.toDouble(),
          min: 1,
          max: 5,
          divisions: 4,
          label: l.n(value),
          onChanged: (v) => onChanged(v.round()),
        ),
      ],
    );
  }
}

class _NoteSheet extends StatefulWidget {
  final String? initial;

  const _NoteSheet({this.initial});

  @override
  State<_NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends State<_NoteSheet> {
  late final TextEditingController _text = TextEditingController(text: widget.initial ?? '');

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppScope.of(context).l;
    final insets = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + insets),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.initial == null ? l.newNote : l.noteEdit,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          TextField(
            controller: _text,
            autofocus: true,
            maxLines: 4,
            decoration: InputDecoration(hintText: l.noteHint),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => Navigator.pop(context, _text.text),
            child: Text(l.save),
          ),
        ],
      ),
    );
  }
}


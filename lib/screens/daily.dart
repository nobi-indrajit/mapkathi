import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n.dart';
import '../models.dart';
import '../store.dart';
import '../widgets.dart';

class DailyMarkingScreen extends StatefulWidget {
  final String? initialBatchId;

  /// When set, the screen only shows and saves these students - used when he
  /// comes in from the "still to mark" line, so the ones already marked today
  /// are not entered a second time.
  final List<String>? onlyIds;

  const DailyMarkingScreen({super.key, this.initialBatchId, this.onlyIds});

  @override
  State<DailyMarkingScreen> createState() => _DailyMarkingScreenState();
}

class _Row {
  bool present = true;

  /// 0 means he left the rating alone. The register only records what he
  /// actually tapped: a save with no rating stores attendance, not a guess.
  int overall = 0;
}

class _DailyMarkingScreenState extends State<DailyMarkingScreen> {
  String _batchId = '';
  final Map<String, _Row> _rows = {};
  bool _saving = false;

  /// False until he touches a row, so an untouched screen never reads like a
  /// finished register.
  bool _touched = false;

  @override
  void initState() {
    super.initState();
    final store = AppScope.of(context);
    _batchId = widget.initialBatchId ?? (store.batches.isNotEmpty ? store.batches.first.id : '');
  }

  List<Student> _students(AppStore store) {
    var list = _batchId.isEmpty ? [...store.students] : store.studentsOfBatch(_batchId);
    final only = widget.onlyIds;
    if (only != null) {
      final set = only.toSet();
      list = list.where((s) => set.contains(s.id)).toList();
    }
    list.sort((a, b) => a.name.compareTo(b.name));
    return list;
  }

  _Row _rowFor(String id) => _rows.putIfAbsent(id, () => _Row());

  Future<void> _save(AppStore store, L l) async {
    final students = _students(store);
    if (students.isEmpty) return;
    HapticFeedback.lightImpact();
    setState(() => _saving = true);
    final now = DateTime.now();
    final entries = <String, BehaviourEntry>{};
    for (final s in students) {
      final row = _rowFor(s.id);
      // One tap cannot rate the four aspects separately, so it writes the
      // entry's own overall rating and leaves the aspects for the student
      // screen. An untouched row stores attendance and nothing else.
      entries[s.id] = row.present
          ? BehaviourEntry(date: now, overall: row.overall)
          : BehaviourEntry(date: now, present: false);
    }
    final ids = await store.saveEntries(entries);
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l.saved),
        duration: const Duration(seconds: 6),
        action: SnackBarAction(
          label: l.undo,
          onPressed: () async {
            await store.removeEntries(ids);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final l = store.l;
    final scheme = Theme.of(context).colorScheme;
    final students = _students(store);
    final presentCount = students.where((s) => _rowFor(s.id).present).length;
    final absentCount = students.length - presentCount;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.dailyMarking),
            Text(l.shortDate(DateTime.now()),
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: scheme.onSurfaceVariant)),
          ],
        ),
      ),
      body: Column(
        children: [
          if (store.batches.isNotEmpty && widget.onlyIds == null)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
              child: Row(
                children: [
                  ChoiceChip(
                    label: Text(l.all),
                    selected: _batchId.isEmpty,
                    onSelected: (_) => setState(() => _batchId = ''),
                  ),
                  for (final b in store.batches) ...[
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: Text(b.name),
                      selected: _batchId == b.id,
                      onSelected: (_) => setState(() => _batchId = b.id),
                    ),
                  ],
                ],
              ),
            ),
          if (widget.onlyIds != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
              child: Row(
                children: [
                  Icon(Icons.pending_actions_rounded, size: 16, color: scheme.tertiary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                        '${store.batchName(_batchId, l)} • ${l.onlyPendingHeader(students.length)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: scheme.onSurfaceVariant)),
                  ),
                ],
              ),
            ),
          Expanded(
            child: students.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(l.noStudentsInBatch,
                          style: TextStyle(color: scheme.onSurfaceVariant)),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
                    itemCount: students.length,
                    itemBuilder: (context, i) {
                      final s = students[i];
                      final row = _rowFor(s.id);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: SoftCard(
                          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(s.name,
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleMedium
                                                ?.copyWith(fontWeight: FontWeight.w700)),
                                        if (s.className.isNotEmpty)
                                          Text(s.className,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall
                                                  ?.copyWith(color: scheme.onSurfaceVariant)),
                                      ],
                                    ),
                                  ),
                                  SegmentedButton<bool>(
                                    showSelectedIcon: false,
                                    style: const ButtonStyle(
                                        visualDensity: VisualDensity.compact),
                                    segments: [
                                      ButtonSegment(value: true, label: Text(l.present)),
                                      ButtonSegment(value: false, label: Text(l.absent)),
                                    ],
                                    selected: {row.present},
                                    onSelectionChanged: (v) {
                                      HapticFeedback.selectionClick();
                                      setState(() {
                                        row.present = v.first;
                                        _touched = true;
                                      });
                                    },
                                  ),
                                ],
                              ),
                              if (row.present) ...[
                                const SizedBox(height: 6),
                                Text(l.quickRating,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(color: scheme.onSurfaceVariant)),
                                Row(
                                  children: [
                                    for (var star = 1; star <= 5; star++)
                                      SizedBox(
                                        width: 48,
                                        height: 48,
                                        child: InkResponse(
                                          radius: 24,
                                          onTap: () {
                                            HapticFeedback.selectionClick();
                                            setState(() {
                                              // Tapping the same dot again
                                              // clears it, so "I am not rating
                                              // today" is a thing he can say.
                                              row.overall =
                                                  row.overall == star ? 0 : star;
                                              _touched = true;
                                            });
                                          },
                                          child: Center(
                                            child: Icon(
                                              star <= row.overall
                                                  ? Icons.circle_rounded
                                                  : Icons.circle_outlined,
                                              size: 20,
                                              color: star <= row.overall
                                                  ? scheme.primary
                                                  : scheme.outlineVariant,
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: Row(
            children: [
              Expanded(
                child: _touched
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(l.markedCount(l.present, presentCount),
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(fontWeight: FontWeight.w600)),
                          Text(l.markedCount(l.absent, absentCount),
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: scheme.onSurfaceVariant)),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(l.allPresentDefault,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(fontWeight: FontWeight.w600)),
                          Text(l.correctAbsentees,
                              maxLines: 2,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: scheme.onSurfaceVariant)),
                        ],
                      ),
              ),
              FilledButton.icon(
                onPressed: _saving || students.isEmpty ? null : () => _save(store, l),
                icon: const Icon(Icons.check_rounded, size: 18),
                label: Text(l.save),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../store.dart';
import '../tokens.dart';
import '../theme.dart';
import '../widgets.dart';
import 'student_detail.dart';
import 'student_editor.dart';

class StudentsScreen extends StatefulWidget {
  const StudentsScreen({super.key});

  @override
  State<StudentsScreen> createState() => _StudentsScreenState();
}

enum _Sort { attention, name, batch }

class _StudentsScreenState extends State<StudentsScreen> {
  String _query = '';
  String _batchFilter = '';
  _Sort _sort = _Sort.attention;

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final l = store.l;
    final scheme = Theme.of(context).colorScheme;
    var list = [...store.students];
    if (_query.trim().isNotEmpty) {
      final q = _query.trim().toLowerCase();
      list = list
          .where((s) =>
              s.name.toLowerCase().contains(q) || s.className.toLowerCase().contains(q))
          .toList();
    }
    if (_batchFilter.isNotEmpty) {
      list = list.where((s) => s.batchId == _batchFilter).toList();
    }
    switch (_sort) {
      case _Sort.attention:
        list.sort((a, b) => b.attention.compareTo(a.attention));
        break;
      case _Sort.name:
        list.sort((a, b) => a.name.compareTo(b.name));
        break;
      case _Sort.batch:
        list.sort((a, b) {
          final byBatch = store.batchName(a.batchId, l).compareTo(store.batchName(b.batchId, l));
          return byBatch != 0 ? byBatch : a.name.compareTo(b.name);
        });
        break;
    }

    // Lazy: a tuition year is around a hundred students, and building every
    // card up front is what makes a long list feel heavy.
    final headers = <Widget>[
        Row(
          children: [
            Expanded(
              child: Text(l.students,
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w700)),
            ),
            PopupMenuButton<_Sort>(
              tooltip: l.sortBy,
              icon: const Icon(Icons.sort_rounded),
              initialValue: _sort,
              onSelected: (v) => setState(() => _sort = v),
              itemBuilder: (_) => [
                PopupMenuItem(value: _Sort.attention, child: Text(l.byAttention)),
                PopupMenuItem(value: _Sort.name, child: Text(l.byName)),
                PopupMenuItem(value: _Sort.batch, child: Text(l.byBatch)),
              ],
            ),
            const SizedBox(width: 6),
            FilledButton.tonalIcon(
              onPressed: () => openStudentEditor(context),
              icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
              label: Text(l.addButton),
            ),
          ],
        ),
        const SizedBox(height: 14),
        TextField(
          onChanged: (v) => setState(() => _query = v),
          decoration: InputDecoration(
            hintText: l.searchHint,
            prefixIcon: const Icon(Icons.search_rounded),
          ),
        ),
        if (store.batches.isNotEmpty) ...[
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ChoiceChip(
                  label: Text(l.all),
                  selected: _batchFilter.isEmpty,
                  onSelected: (_) => setState(() => _batchFilter = ''),
                ),
                for (final b in store.batches) ...[
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: Text(b.name),
                    selected: _batchFilter == b.id,
                    onSelected: (_) => setState(() => _batchFilter = b.id),
                  ),
                ],
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),
        ];

    return ListView.builder(
      key: const PageStorageKey('students'),
      padding: kPagePadding,
      itemCount: headers.length + (list.isEmpty ? 1 : list.length),
      itemBuilder: (context, i) {
        if (i < headers.length) return headers[i];
        if (list.isEmpty) {
          return EmptyState(
            icon: Icons.people_outline_rounded,
            title: store.students.isEmpty ? l.noStudentsYet : l.nothingFound,
            message: store.students.isEmpty ? l.noStudentsYetBody : l.nothingFoundBody,
            actionLabel: store.students.isEmpty ? l.addStudent : null,
            onAction: store.students.isEmpty ? () => openStudentEditor(context) : null,
          );
        }
        final s = list[i - headers.length];
        return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: SoftCard(
                  padding: const EdgeInsets.all(14),
                  onTap: () => openStudent(context, s.id),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: scheme.primaryContainer,
                        child: Text(
                          s.name.isEmpty ? '?' : s.name.characters.first,
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: scheme.onPrimaryContainer),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w700)),
                            const SizedBox(height: 3),
                            Text(
                              [
                                if (s.className.isNotEmpty) s.className,
                                store.batchName(s.batchId, l),
                                if (s.behaviour.isNotEmpty)
                                  '${l.latestEntry} ${l.shortDate(s.behaviourSorted.first.date)}',
                              ].join(' • '),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                if (s.absentLastEntry)
                                  Pill(l.absent, color: const Color(0xFFD04B4B)),
                                Pill(studentAttentionLabel(l, s),
                                    color: studentAttentionColor(s)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
      },
    );
  }
}

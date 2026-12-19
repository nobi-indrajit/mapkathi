import 'package:flutter/material.dart';

import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';
import 'student_detail.dart';
import 'student_editor.dart';

class StudentsScreen extends StatefulWidget {
  const StudentsScreen({super.key});

  @override
  State<StudentsScreen> createState() => _StudentsScreenState();
}

class _StudentsScreenState extends State<StudentsScreen> {
  String _query = '';
  String _batchFilter = '';

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    var list = [...store.students];
    if (_query.trim().isNotEmpty) {
      final q = _query.trim().toLowerCase();
      list = list
          .where((s) =>
              s.name.toLowerCase().contains(q) ||
              s.className.toLowerCase().contains(q))
          .toList();
    }
    if (_batchFilter.isNotEmpty) {
      list = list.where((s) => s.batchId == _batchFilter).toList();
    }
    list.sort((a, b) => b.attention.compareTo(a.attention));

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: [
        Row(
          children: [
            Expanded(
              child: Text('ছাত্রছাত্রী',
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w700)),
            ),
            FilledButton.tonalIcon(
              onPressed: () => openStudentEditor(context),
              icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
              label: const Text('যোগ করুন'),
            ),
          ],
        ),
        const SizedBox(height: 14),
        TextField(
          onChanged: (v) => setState(() => _query = v),
          decoration: const InputDecoration(
            hintText: 'নাম বা ক্লাস দিয়ে খুঁজুন',
            prefixIcon: Icon(Icons.search_rounded),
          ),
        ),
        if (store.batches.isNotEmpty) ...[
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('সব'),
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
        if (list.isEmpty)
          EmptyState(
            icon: Icons.people_outline_rounded,
            title: store.students.isEmpty ? 'এখনও কোনো ছাত্র যোগ করা হয়নি' : 'কিছু পাওয়া যায়নি',
            message: store.students.isEmpty
                ? 'নাম, ক্লাস আর ব্যাচ দিয়ে শুরু করুন। প্রতিটি ছাত্রের জন্য আলাদা প্রোফাইল থাকবে।'
                : 'খোঁজা বা ব্যাচ ফিল্টার বদলে দেখুন।',
            actionLabel: store.students.isEmpty ? 'ছাত্র যোগ করুন' : null,
            onAction: store.students.isEmpty ? () => openStudentEditor(context) : null,
          )
        else
          ...list.map((s) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: SoftCard(
                  padding: const EdgeInsets.all(14),
                  onTap: () => openStudent(context, s.id),
                  child: Row(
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
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w700)),
                            const SizedBox(height: 3),
                            Text(
                              [
                                if (s.className.isNotEmpty) s.className,
                                store.batchName(s.batchId),
                                if (s.subjects.isNotEmpty)
                                  'বিষয় ${bn(s.subjects.length)}',
                                if (s.behaviour.isNotEmpty)
                                  'শেষ এন্ট্রি ${shortDate(s.behaviourSorted.first.date)}',
                              ].join(' • '),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Pill(attentionLabel(s.attention),
                          color: attentionColor(s.attention)),
                    ],
                  ),
                ),
              )),
      ],
    );
  }
}

import 'package:flutter/material.dart';

import '../models.dart';
import '../nav.dart';
import '../store.dart';
import '../tokens.dart';
import '../widgets.dart';
import 'batch_detail.dart';

class BatchesScreen extends StatelessWidget {
  const BatchesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final l = store.l;
    final scheme = Theme.of(context).colorScheme;
    return ListView(
      key: const PageStorageKey('batches'),
      padding: kPagePadding,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(l.batches,
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w700)),
            ),
            FilledButton.tonalIcon(
              onPressed: () => _edit(context, null),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(l.newBatch),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (store.batches.isEmpty)
          EmptyState(
            icon: Icons.groups_outlined,
            title: l.batchEmpty,
            message: l.batchEmptyBody,
            actionLabel: l.addBatch,
            onAction: () => _edit(context, null),
          )
        else
          ...store.batches.map((b) {
            final count = store.studentsOfBatch(b.id).length;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SoftCard(
                padding: const EdgeInsets.all(14),
                onTap: () => Navigator.of(context).push(appRoute<void>(BatchDetailScreen(batchId: b.id))),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: scheme.tertiaryContainer,
                      child: Icon(Icons.groups_rounded,
                          size: 20, color: scheme.onTertiaryContainer),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(b.name,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 3),
                          Text(
                            [
                              l.people(count),
                              if (b.subject.isNotEmpty) b.subject,
                              if (b.schedule.isNotEmpty) b.schedule,
                            ].join(' • '),
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: l.edit,
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () => _edit(context, b),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline_rounded),
                      onPressed: () async {
                        final ok = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: Text(l.deleteBatchTitle),
                            content: Text(l.deleteBatchBody(b.name, count)),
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
                        if (ok == true) await store.deleteBatch(b.id);
                      },
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }

  Future<void> _edit(BuildContext context, Batch? batch) async {
    final store = AppScope.of(context);
    final l = store.l;
    final name = TextEditingController(text: batch?.name ?? '');
    final subject = TextEditingController(text: batch?.subject ?? '');
    final schedule = TextEditingController(text: batch?.schedule ?? '');
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(batch == null ? l.newBatch : l.editBatch),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: name,
                decoration: InputDecoration(labelText: l.batchName),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: subject,
                decoration: InputDecoration(labelText: l.batchSubject),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: schedule,
                decoration: InputDecoration(
                    labelText: l.batchTime, hintText: l.batchTimeHint),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
          FilledButton(
            onPressed: () async {
              final n = name.text.trim();
              if (n.isEmpty) return;
              if (batch == null) {
                await store.addBatch(Batch(
                    name: n,
                    subject: subject.text.trim(),
                    schedule: schedule.text.trim()));
              } else {
                batch.name = n;
                batch.subject = subject.text.trim();
                batch.schedule = schedule.text.trim();
                await store.updateBatch(batch);
              }
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: Text(l.save),
          ),
        ],
      ),
    );
    name.dispose();
    subject.dispose();
    schedule.dispose();
  }
}

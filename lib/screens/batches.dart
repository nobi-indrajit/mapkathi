import 'package:flutter/material.dart';

import '../models.dart';
import '../store.dart';
import '../widgets.dart';

class BatchesScreen extends StatelessWidget {
  const BatchesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: [
        Row(
          children: [
            Expanded(
              child: Text('ব্যাচ',
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w700)),
            ),
            FilledButton.tonalIcon(
              onPressed: () => _edit(context, null),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('নতুন ব্যাচ'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (store.batches.isEmpty)
          EmptyState(
            icon: Icons.groups_outlined,
            title: 'ব্যাচ তৈরি করুন',
            message: 'একই সময়ে যাদের একসাথে পড়ান, তাদের একটি ব্যাচে রাখুন। '
                'তাহলে ব্যাচের গড় অবস্থা আর দুর্বল বিষয় একনজরে দেখা যাবে।',
            actionLabel: 'ব্যাচ যোগ করুন',
            onAction: () => _edit(context, null),
          )
        else
          ...store.batches.map((b) {
            final count = store.studentsOfBatch(b.id).length;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SoftCard(
                padding: const EdgeInsets.all(14),
                onTap: () => _edit(context, b),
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
                              '$count জন ছাত্র',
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
                      icon: const Icon(Icons.delete_outline_rounded),
                      onPressed: () async {
                        final ok = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('ব্যাচ মুছে ফেলবেন?'),
                            content: Text(
                                '${b.name} মুছে গেলে এর $count জন ছাত্র "ব্যাচ নেই"-তে চলে যাবে। ছাত্রদের তথ্য মুছবে না।'),
                            actions: [
                              TextButton(
                                  onPressed: () => Navigator.pop(ctx, false),
                                  child: const Text('না')),
                              FilledButton(
                                  onPressed: () => Navigator.pop(ctx, true),
                                  child: const Text('মুছুন')),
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
    final name = TextEditingController(text: batch?.name ?? '');
    final subject = TextEditingController(text: batch?.subject ?? '');
    final schedule = TextEditingController(text: batch?.schedule ?? '');
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(batch == null ? 'নতুন ব্যাচ' : 'ব্যাচ সম্পাদনা'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: name,
                decoration: const InputDecoration(labelText: 'ব্যাচের নাম'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: subject,
                decoration: const InputDecoration(
                    labelText: 'বিষয় (ঐচ্ছিক)', hintText: 'যেমন: অঙ্ক'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: schedule,
                decoration: const InputDecoration(
                    labelText: 'সময় (ঐচ্ছিক)', hintText: 'যেমন: শনি-সোম সন্ধ্যা ৬টা'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('বাতিল')),
          FilledButton(
            onPressed: () async {
              final n = name.text.trim();
              if (n.isEmpty) return;
              if (batch == null) {
                await store.addBatch(Batch(
                    name: n, subject: subject.text.trim(), schedule: schedule.text.trim()));
              } else {
                batch.name = n;
                batch.subject = subject.text.trim();
                batch.schedule = schedule.text.trim();
                await store.updateBatch(batch);
              }
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('সংরক্ষণ'),
          ),
        ],
      ),
    );
    name.dispose();
    subject.dispose();
    schedule.dispose();
  }
}

import 'package:flutter/material.dart';

import '../models.dart';
import '../store.dart';
import '../widgets.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: [
        Text('সেটিংস',
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 18),
        const SectionTitle('থিম'),
        SoftCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SegmentedButton<ThemeMode>(
                segments: const [
                  ButtonSegment(
                      value: ThemeMode.light,
                      icon: Icon(Icons.light_mode_rounded),
                      label: Text('দিন')),
                  ButtonSegment(
                      value: ThemeMode.dark,
                      icon: Icon(Icons.dark_mode_rounded),
                      label: Text('রাত')),
                  ButtonSegment(
                      value: ThemeMode.system,
                      icon: Icon(Icons.brightness_auto_rounded),
                      label: Text('স্বয়ংক্রিয়')),
                ],
                selected: {store.themeMode},
                onSelectionChanged: (v) => store.setTheme(v.first),
              ),
              const SizedBox(height: 10),
              Text('দিনে-রাতে দুভাবেই চোখের আরামের জন্য রং নিজে থেকে বদলে যাবে।',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant)),
            ],
          ),
        ),
        const SizedBox(height: 22),
        const SectionTitle('ব্যাকআপ ও ফিরিয়ে আনা',
            subtitle: 'ফোন বদলালে বা নষ্ট হলে এই ফাইল থেকেই সব ফিরে আসবে'),
        SoftCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.save_alt_rounded, color: scheme.primary),
                title: const Text('ব্যাকআপ ফাইল তৈরি করুন'),
                subtitle: const Text('সব ছাত্র, নোট, আচরণ আর বিষয়ের তথ্য একটি JSON ফাইলে'),
                onTap: () async {
                  final msg = await store.exportBackup();
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(msg)));
                },
              ),
              const Divider(),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.restore_rounded, color: scheme.tertiary),
                title: const Text('ব্যাকআপ থেকে ফিরিয়ে আনুন'),
                subtitle: const Text('এখনকার সব তথ্য বদলে যাবে, তাই আগে ব্যাকআপ রাখুন'),
                onTap: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('ফিরিয়ে আনবেন?'),
                      content: const Text(
                          'ব্যাকআপ ফাইলের তথ্য দিয়ে এখনকার সব তথ্য বদলে যাবে।'),
                      actions: [
                        TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text('না')),
                        FilledButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text('হ্যাঁ, ফিরিয়ে আনুন')),
                      ],
                    ),
                  );
                  if (confirm != true) return;
                  final err = await store.importBackup();
                  if (!context.mounted) return;
                  if (err == null) return;
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(err.isEmpty
                          ? 'ব্যাকআপ ফিরিয়ে আনা হয়েছে।'
                          : err)));
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        const SectionTitle('তথ্য'),
        SoftCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _row(context, 'ছাত্রছাত্রী', bn(store.students.length)),
              _row(context, 'ব্যাচ', bn(store.batches.length)),
              _row(context, 'নোট', bn(store.students.fold<int>(0, (a, s) => a + s.notes.length))),
              _row(context, 'আচরণের এন্ট্রি',
                  bn(store.students.fold<int>(0, (a, s) => a + s.behaviour.length))),
            ],
          ),
        ),
        const SizedBox(height: 22),
        SoftCard(
          tint: scheme.errorContainer.withOpacity(0.35),
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.delete_forever_rounded, color: scheme.error),
            title: Text('সব তথ্য মুছে ফেলুন',
                style: TextStyle(color: scheme.error, fontWeight: FontWeight.w600)),
            subtitle: const Text('ছাত্র, ব্যাচ, নোট সব মুছে যাবে। ফিরিয়ে আনার একমাত্র উপায় ব্যাকআপ ফাইল।'),
            onTap: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('সব মুছে ফেলবেন?'),
                  content: const Text(
                      'এটা আর ফেরানো যাবে না। আগে ব্যাকআপ ফাইল তৈরি করে রাখুন।'),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('না')),
                    FilledButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('সব মুছুন')),
                  ],
                ),
              );
              if (ok == true) {
                await store.clearAll();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('সব তথ্য মুছে ফেলা হয়েছে।')));
                }
              }
            },
          ),
        ),
        const SizedBox(height: 22),
        SoftCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('মাপকাঠি',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text(
                'ছাত্রের পড়াশোনা, আচরণ আর খুঁটিনাটি এক জায়গায় রাখার জন্য একটি সম্পূর্ণ অফলাইন অ্যাপ। '
                'কোনো লগইন নেই, সার্ভারে কিছু যায় না। সব তথ্য শুধু আপনার ডিভাইসে থাকে।',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: scheme.onSurfaceVariant, height: 1.5),
              ),
              const SizedBox(height: 10),
              Text('সংস্করণ 1.0.0',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _row(BuildContext context, String k, String v) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
              child: Text(k,
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: scheme.onSurfaceVariant))),
          Text(v,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

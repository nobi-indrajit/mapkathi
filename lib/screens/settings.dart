import 'package:flutter/material.dart';

import '../l10n.dart';
import '../store.dart';
import '../tokens.dart';
import '../widgets.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final l = store.l;
    final scheme = Theme.of(context).colorScheme;
    return ListView(
      key: const PageStorageKey('settings'),
      padding: kPagePadding,
      children: [
        Text(l.settings,
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 18),
        SectionTitle(l.language),
        SoftCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SegmentedButton<AppLang>(
                segments: const [
                  ButtonSegment(value: AppLang.bn, label: Text('বাংলা')),
                  ButtonSegment(value: AppLang.en, label: Text('English')),
                ],
                selected: {store.lang},
                onSelectionChanged: (v) => store.setLang(v.first),
              ),
              const SizedBox(height: 10),
              Text(l.languageHint,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant)),
            ],
          ),
        ),
        const SizedBox(height: 22),
        SectionTitle(l.theme),
        SoftCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SegmentedButton<ThemeMode>(
                segments: [
                  ButtonSegment(
                      value: ThemeMode.light,
                      icon: const Icon(Icons.light_mode_rounded),
                      label: Text(l.day)),
                  ButtonSegment(
                      value: ThemeMode.dark,
                      icon: const Icon(Icons.dark_mode_rounded),
                      label: Text(l.night)),
                  ButtonSegment(
                      value: ThemeMode.system,
                      icon: const Icon(Icons.brightness_auto_rounded),
                      label: Text(l.automatic)),
                ],
                selected: {store.themeMode},
                onSelectionChanged: (v) => store.setTheme(v.first),
              ),
              const SizedBox(height: 10),
              Text(l.themeHint,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant)),
            ],
          ),
        ),
        const SizedBox(height: 22),
        SectionTitle(l.backupRestore, subtitle: l.backupRestoreSub),
        SoftCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.save_alt_rounded, color: scheme.primary),
                title: Text(l.backupCreate),
                subtitle: Text(
                    '${l.backupCreateSub}\n${l.lastBackup}: ${store.lastBackupAt == null ? l.neverBackedUp : l.date(store.lastBackupAt!)}'),
                onTap: () async {
                  final result = await store.exportBackup();
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(result == 'ok'
                          ? l.backupMade
                          : l.t('এই পেজ থেকে ফাইল নামানো যাচ্ছে না। পেজটি নতুন ট্যাবে খুলে আবার চেষ্টা করুন।',
                              'The page could not save a file. Open it in a new tab and try again.'))));
                },
              ),
              const Divider(),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.restore_rounded, color: scheme.tertiary),
                title: Text(l.restore),
                subtitle: Text(l.restoreSub),
                onTap: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: Text(l.restoreConfirmTitle),
                      content: Text(l.restoreConfirmBody),
                      actions: [
                        TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: Text(l.no)),
                        FilledButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: Text(l.restoreYes)),
                      ],
                    ),
                  );
                  if (confirm != true) return;
                  final err = await store.importBackup();
                  if (!context.mounted) return;
                  if (err == null) return;
                  final message = switch (err) {
                    'ok' => l.restored,
                    'notmapkathi' => l.restoreNotMine,
                    _ => l.restoreFailed,
                  };
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(message)));
                },
              ),
              // Only there when there is something to put back, so the screen
              // never offers an undo that does nothing.
              if (store.restorePoint != null) ...[
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading:
                      Icon(Icons.history_rounded, color: scheme.secondary),
                  title: Text(l.undoRestore),
                  subtitle: Text(l.undoRestoreSub(
                      store.restorePointAt == null
                          ? ''
                          : l.shortDate(store.restorePointAt!))),
                  onTap: () async {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: Text(l.undoRestoreTitle),
                        content: Text(l.undoRestoreBody),
                        actions: [
                          TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: Text(l.no)),
                          FilledButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              child: Text(l.undoRestoreYes)),
                        ],
                      ),
                    );
                    if (ok != true) return;
                    final done = await store.undoRestore();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text(
                            done ? l.undoRestoreDone : l.restoreFailed)));
                  },
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 22),
        SectionTitle(l.data),
        SoftCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _row(context, l.students, l.n(store.students.length)),
              _row(context, l.batches, l.n(store.batches.length)),
              _row(context, l.notes,
                  l.n(store.students.fold<int>(0, (a, s) => a + s.notes.length))),
              _row(context, l.behaviourEntries,
                  l.n(store.students.fold<int>(0, (a, s) => a + s.behaviour.length))),
            ],
          ),
        ),
        const SizedBox(height: 22),
        SoftCard(
          tint: scheme.errorContainer.withOpacity(0.35),
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.delete_forever_rounded, color: scheme.error),
            title: Text(l.clearAll,
                style: TextStyle(color: scheme.error, fontWeight: FontWeight.w600)),
            subtitle: Text(l.clearAllSub),
            onTap: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: Text(l.clearAllTitle),
                  content: Text(l.clearAllBody),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: Text(l.no)),
                    FilledButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: Text(l.clearAllYes)),
                  ],
                ),
              );
              if (ok == true) {
                await store.clearAll();
                if (context.mounted) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(l.cleared)));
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
              Text(l.appName,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text(l.about,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant, height: 1.5)),
              const SizedBox(height: 10),
              Text('${l.version} 1.0.0',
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

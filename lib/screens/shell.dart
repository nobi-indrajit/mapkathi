import 'dart:ui';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../l10n.dart';
import '../store.dart';
import '../tokens.dart';
import 'batches.dart';
import 'dashboard.dart';
import 'settings.dart';
import 'students.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  List<String> _titles(L l) => [l.dashboard, l.students, l.batches, l.settings];

  List<Widget> get _pages => const [
        DashboardScreen(),
        StudentsScreen(),
        BatchesScreen(),
        SettingsScreen(),
      ];

  void _go(int i) {
    setState(() => _index = i);
    if (_scaffoldKey.currentState?.isEndDrawerOpen ?? false) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    if (!store.ready) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final l = store.l;
    final showStorageWarning = !store.storageAvailable;

    if (kIsWeb) {
      return Scaffold(
        key: _scaffoldKey,
        endDrawer: _WebMenu(index: _index, onSelect: _go, l: l),
        body: SafeArea(
          child: Column(
            children: [
              _WebTopBar(
                title: _titles(l)[_index],
                l: l,
                onMenu: () => _scaffoldKey.currentState?.openEndDrawer(),
              ),
              if (showStorageWarning) _StorageBanner(message: l.storageBlocked),
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1100),
                    child: _pages[_index],
                  ),
                ),
              ),
              // The notice sits under a hairline so a list that is mid-scroll
              // reads as clipped by the edge, not as sliding under the notice.
              Container(
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                        color: Theme.of(context).colorScheme.outlineVariant.withOpacity(0.6)),
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(24, Sp.sm, 24, Sp.sm),
                child: Text(
                  l.webFooter,
                  textAlign: TextAlign.center,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            if (showStorageWarning) _StorageBanner(message: l.storageBlocked),
            Expanded(child: _pages[_index]),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _go,
        destinations: [
          NavigationDestination(
              icon: const Icon(Icons.dashboard_outlined),
              selectedIcon: const Icon(Icons.dashboard_rounded),
              label: l.dashboard),
          NavigationDestination(
              icon: const Icon(Icons.people_outline_rounded),
              selectedIcon: const Icon(Icons.people_rounded),
              label: l.students),
          NavigationDestination(
              icon: const Icon(Icons.groups_outlined),
              selectedIcon: const Icon(Icons.groups_rounded),
              label: l.batches),
          NavigationDestination(
              icon: const Icon(Icons.settings_outlined),
              selectedIcon: const Icon(Icons.settings_rounded),
              label: l.settings),
        ],
      ),
    );
  }
}

class _WebTopBar extends StatelessWidget {
  final String title;
  final L l;
  final VoidCallback onMenu;

  const _WebTopBar({required this.title, required this.l, required this.onMenu});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          decoration: BoxDecoration(
            color: scheme.surface.withOpacity(0.82),
            border: Border(
              bottom: BorderSide(color: scheme.outlineVariant.withOpacity(0.5)),
            ),
          ),
          child: Row(
            children: [
              Icon(Icons.straighten_rounded, color: scheme.primary),
              const SizedBox(width: 10),
              Text(l.appName,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700, letterSpacing: 0.2)),
              const SizedBox(width: 14),
              Container(width: 1, height: 18, color: scheme.outlineVariant),
              const SizedBox(width: 14),
              Text(title,
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: scheme.onSurfaceVariant)),
              const Spacer(),
              IconButton(
                tooltip: l.menu,
                onPressed: onMenu,
                icon: const Icon(Icons.more_vert_rounded),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WebMenu extends StatelessWidget {
  final int index;
  final void Function(int) onSelect;
  final L l;

  const _WebMenu({required this.index, required this.onSelect, required this.l});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final items = [
      (l.dashboard, Icons.dashboard_outlined),
      (l.students, Icons.people_outline_rounded),
      (l.batches, Icons.groups_outlined),
      (l.settingsAndBackup, Icons.settings_outlined),
    ];
    return Drawer(
      backgroundColor: scheme.surface,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.appName,
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(l.tagline,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: scheme.onSurfaceVariant)),
                ],
              ),
            ),
            const Divider(),
            for (var i = 0; i < items.length; i++)
              ListTile(
                leading: Icon(items[i].$2,
                    color: i == index ? scheme.primary : scheme.onSurfaceVariant),
                title: Text(items[i].$1),
                selected: i == index,
                onTap: () => onSelect(i),
              ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Text(l.about,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant)),
            ),
          ],
        ),
      ),
    );
  }
}

class _StorageBanner extends StatelessWidget {
  final String message;

  const _StorageBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      color: scheme.errorContainer,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.warning_amber_rounded, size: 20, color: scheme.onErrorContainer),
          const SizedBox(width: 10),
          Expanded(
            child: Text(message,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: scheme.onErrorContainer, height: 1.5)),
          ),
        ],
      ),
    );
  }
}

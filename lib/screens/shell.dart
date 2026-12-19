import 'dart:ui';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../store.dart';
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

  static const List<String> _titles = [
    'ড্যাশবোর্ড',
    'ছাত্রছাত্রী',
    'ব্যাচ',
    'সেটিংস',
  ];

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
    final warning = store.storageWarning;

    if (kIsWeb) {
      return Scaffold(
        key: _scaffoldKey,
        endDrawer: _WebMenu(
          index: _index,
          onSelect: _go,
        ),
        body: SafeArea(
          child: Column(
            children: [
              _WebTopBar(
                title: _titles[_index],
                onMenu: () => _scaffoldKey.currentState?.openEndDrawer(),
              ),
              if (warning != null) _StorageBanner(message: warning),
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1100),
                    child: _pages[_index],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 4, 24, 12),
                child: Text(
                  'সব তথ্য শুধু আপনার ব্রাউজারে জমা থাকে, কোথাও পাঠানো হয় না। '
                  'তাই অন্য কারও দেখা পেজে সত্যিকারের ছাত্রের নাম না লেখাই ভালো।',
                  textAlign: TextAlign.center,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant),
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
            if (warning != null) _StorageBanner(message: warning),
            Expanded(child: _pages[_index]),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _go,
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard_rounded),
              label: 'ড্যাশবোর্ড'),
          NavigationDestination(
              icon: Icon(Icons.people_outline_rounded),
              selectedIcon: Icon(Icons.people_rounded),
              label: 'ছাত্রছাত্রী'),
          NavigationDestination(
              icon: Icon(Icons.groups_outlined),
              selectedIcon: Icon(Icons.groups_rounded),
              label: 'ব্যাচ'),
          NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings_rounded),
              label: 'সেটিংস'),
        ],
      ),
    );
  }
}

class _WebTopBar extends StatelessWidget {
  final String title;
  final VoidCallback onMenu;

  const _WebTopBar({required this.title, required this.onMenu});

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
          Text('মাপকাঠি',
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
                tooltip: 'মেনু',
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

  const _WebMenu({required this.index, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    const items = [
      ('ড্যাশবোর্ড', Icons.dashboard_outlined),
      ('ছাত্রছাত্রী', Icons.people_outline_rounded),
      ('ব্যাচ', Icons.groups_outlined),
      ('সেটিংস ও ব্যাকআপ', Icons.settings_outlined),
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
                  Text('মাপকাঠি',
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text('ছাত্রের খুঁটিনাটি, একনজরে',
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
              child: Text('সব তথ্য শুধু আপনার ডিভাইসে থাকে।',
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

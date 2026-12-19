import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/material.dart';

import 'screens/shell.dart';
import 'store.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = AppStore();
  await store.init();
  runApp(MapkathiApp(store: store));
}

class MapkathiApp extends StatelessWidget {
  final AppStore store;

  const MapkathiApp({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return AppScope(
      store: store,
      child: AnimatedBuilder(
        animation: store,
        builder: (context, _) {
          return DynamicColorBuilder(
            builder: (lightDynamic, darkDynamic) {
              return MaterialApp(
                title: 'মাপকাঠি',
                debugShowCheckedModeBanner: false,
                theme: buildTheme(Brightness.light, lightDynamic?.harmonized()),
                darkTheme: buildTheme(Brightness.dark, darkDynamic?.harmonized()),
                themeMode: store.themeMode,
                home: const HomeShell(),
              );
            },
          );
        },
      ),
    );
  }
}

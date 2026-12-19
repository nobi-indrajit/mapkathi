import 'package:flutter/material.dart';

import 'l10n.dart';

const Color kSeed = Color(0xFF2F6F5E);

ThemeData buildTheme(Brightness brightness, ColorScheme? dynamicScheme) {
  final scheme = dynamicScheme ??
      ColorScheme.fromSeed(seedColor: kSeed, brightness: brightness);
  final base = ThemeData(useMaterial3: true, colorScheme: scheme, fontFamily: 'Bengali');
  return base.copyWith(
    scaffoldBackgroundColor: scheme.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: 'Bengali',
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerHighest.withOpacity(0.45),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: scheme.primary, width: 1.4),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    dividerTheme: DividerThemeData(
      color: scheme.outlineVariant.withOpacity(0.5),
      thickness: 1,
      space: 1,
    ),
  );
}

Color attentionColor(int score) {
  if (score >= 55) return const Color(0xFFD04B4B);
  if (score >= 30) return const Color(0xFFCE8A15);
  return const Color(0xFF2E9168);
}

String attentionLabel(L l, int score) {
  if (score >= 55) return l.attentionNow;
  if (score >= 30) return l.attentionSoon;
  return l.goingWell;
}

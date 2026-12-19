import 'package:flutter/material.dart';

import 'l10n.dart';
import 'models.dart';

const Color kSeed = Color(0xFF2F6F5E);

ThemeData buildTheme(Brightness brightness, ColorScheme? dynamicScheme) {
  final scheme = dynamicScheme ??
      ColorScheme.fromSeed(seedColor: kSeed, brightness: brightness);
  final base = ThemeData(useMaterial3: true, colorScheme: scheme, fontFamily: 'Bengali');
  // Bengali needs a little more room than Latin: taller lines, no clipped
  // ascenders on য/র/৺ combinations.
  final text = base.textTheme.copyWith(
    bodySmall: base.textTheme.bodySmall?.copyWith(height: 1.5),
    bodyMedium: base.textTheme.bodyMedium?.copyWith(height: 1.5),
    bodyLarge: base.textTheme.bodyLarge?.copyWith(height: 1.45),
    titleSmall: base.textTheme.titleSmall?.copyWith(height: 1.35),
    titleMedium: base.textTheme.titleMedium?.copyWith(height: 1.3),
    titleLarge: base.textTheme.titleLarge?.copyWith(height: 1.25),
  );
  return base.copyWith(
    textTheme: text,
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

/// What we can honestly say about a student right now. A name with nothing
/// written about it gets no verdict at all — "good going" would be a claim
/// the app cannot back up.
String studentAttentionLabel(L l, Student s) =>
    s.hasScoreEvidence ? attentionLabel(l, s.attention) : l.notEnoughInfo;

Color studentAttentionColor(Student s) =>
    s.hasScoreEvidence ? attentionColor(s.attention) : const Color(0xFF6B7A75);

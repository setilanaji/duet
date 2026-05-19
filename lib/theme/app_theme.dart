import 'package:flutter/material.dart';

import '../domain/models.dart';
import 'tokens.dart';

class DuetAppTheme {
  static ThemeData fromThemeName(ThemeName themeName) {
    final palette = DuetThemePalette.byId[themeName.id] ?? DuetThemePalette.byId['duet-pink']!;
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: palette.primary,
        brightness: Brightness.light,
        primary: palette.primary,
        primaryContainer: palette.primaryContainer,
        secondary: palette.secondary,
        surface: Colors.white,
      ),
      scaffoldBackgroundColor: palette.background,
      fontFamily: 'Roboto',
    );
    return base.copyWith(
      textTheme: base.textTheme
          .apply(
            bodyColor: DuetTokens.cInk,
            displayColor: DuetTokens.cInk,
          )
          .copyWith(
            displayLarge: base.textTheme.displayLarge?.copyWith(
              fontWeight: FontWeight.w900,
              color: DuetTokens.cCharcoal,
            ),
            headlineLarge: base.textTheme.headlineLarge?.copyWith(
              fontWeight: FontWeight.w900,
              color: DuetTokens.cCharcoal,
              fontSize: 36,
              height: 1.05,
            ),
            headlineMedium: base.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w900,
              color: DuetTokens.cCharcoal,
            ),
            headlineSmall: base.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: DuetTokens.cCharcoal,
            ),
            titleLarge: base.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: DuetTokens.cCharcoal,
            ),
            titleMedium: base.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
            bodyMedium: base.textTheme.bodyMedium?.copyWith(
              color: DuetTokens.cSubtle,
              height: 1.45,
            ),
            labelLarge: base.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: DuetTokens.cMist,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DuetTokens.radiusMd),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DuetTokens.radiusMd),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DuetTokens.radiusMd),
          borderSide: BorderSide(color: palette.primary, width: 1.5),
        ),
        labelStyle: const TextStyle(color: DuetTokens.cSubtle, fontWeight: FontWeight.w700),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: palette.primary,
          foregroundColor: Colors.white,
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 18),
          elevation: 0,
          textStyle: const TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: DuetTokens.cInk,
          backgroundColor: Colors.white,
          side: const BorderSide(color: DuetTokens.cBorder),
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: palette.primary,
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      cardTheme: const CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(DuetTokens.radiusLg)),
        ),
      ),
      dividerColor: DuetTokens.cBorder,
    );
  }
}

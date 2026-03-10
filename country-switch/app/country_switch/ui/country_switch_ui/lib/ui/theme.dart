import 'package:flutter/material.dart';

class AppTheme {
  // Palette A+C : noir profond, surfaces douces, ambre premium
  static const Color bg = Color(0xFF0B0D10);
  static const Color surface = Color(0xFF12161C);
  static const Color surface2 = Color(0xFF161B22);
  static const Color stroke = Color(0xFF222A35);

  static const Color amber = Color(0xFFFFB300);
  static const Color amber2 = Color(0xFFFFA000);

  static const Color text = Color(0xFFEFF2F7);
  static const Color text2 = Color(0xFF9AA4B2);

  static const Color ok = Color(0xFF19E6A0);
  static const Color warn = Color(0xFFFF5252);

  static ThemeData build() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bg,
      fontFamily: null, // garde la police système (propre)
      colorScheme: ColorScheme.fromSeed(
        seedColor: amber,
        brightness: Brightness.dark,
        background: bg,
        surface: surface,
      ),
    );

    return base.copyWith(
      cardTheme: const CardThemeData(
        elevation: 0,
        color: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(18)),
          side: BorderSide(color: stroke, width: 1),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      dividerTheme: const DividerThemeData(
        color: stroke,
        thickness: 1,
        space: 1,
      ),
      textTheme: base.textTheme.copyWith(
        titleLarge: base.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
          color: text,
        ),
        titleMedium: base.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: text,
        ),
        bodyMedium: base.textTheme.bodyMedium?.copyWith(
          color: text,
        ),
        bodySmall: base.textTheme.bodySmall?.copyWith(
          color: text2,
        ),
      ),
    );
  }
}

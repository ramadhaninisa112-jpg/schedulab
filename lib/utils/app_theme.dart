import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData build(String key) {
    final palette = palettes[key] ?? palettes['softBlue']!;
    final colorScheme = ColorScheme.fromSeed(
      seedColor: palette.seed,
      brightness: Brightness.light,
      primary: palette.primary,
      surface: palette.surface,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: palette.background,
      fontFamily: 'Roboto',
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        backgroundColor: palette.background,
        foregroundColor: const Color(0xFF263238),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: palette.surface,
        selectedItemColor: palette.primary,
        unselectedItemColor: const Color(0xFF7B8A8B),
        type: BottomNavigationBarType.fixed,
        elevation: 10,
      ),
      cardTheme: CardThemeData(
        color: palette.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: palette.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
    );
  }

  static final palettes = <String, AppPalette>{
    'softBlue': const AppPalette(
      seed: Color(0xFF8DB7E8),
      primary: Color(0xFF6E9FD6),
      background: Color(0xFFF4F9FF),
      surface: Color(0xFFFFFFFF),
    ),
    'softPurple': const AppPalette(
      seed: Color(0xFFB39DDB),
      primary: Color(0xFF9575CD),
      background: Color(0xFFFAF7FF),
      surface: Color(0xFFFFFFFF),
    ),
    'softGreen': const AppPalette(
      seed: Color(0xFFA5D6A7),
      primary: Color(0xFF78B97C),
      background: Color(0xFFF6FBF4),
      surface: Color(0xFFFFFFFF),
    ),
    'peach': const AppPalette(
      seed: Color(0xFFFFB99C),
      primary: Color(0xFFE69A78),
      background: Color(0xFFFFF7F2),
      surface: Color(0xFFFFFFFF),
    ),
    'cream': const AppPalette(
      seed: Color(0xFFD8CFA8),
      primary: Color(0xFFB7AA77),
      background: Color(0xFFFFFCF0),
      surface: Color(0xFFFFFFFF),
    ),
    'softPink': const AppPalette(
      seed: Color(0xFFF4AFC4),
      primary: Color(0xFFD983A2),
      background: Color(0xFFFFF6FA),
      surface: Color(0xFFFFFFFF),
    ),
  };
}

class AppPalette {
  const AppPalette({
    required this.seed,
    required this.primary,
    required this.background,
    required this.surface,
  });

  final Color seed;
  final Color primary;
  final Color background;
  final Color surface;
}

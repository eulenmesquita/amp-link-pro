import 'package:flutter/material.dart';

final class AppTheme {
  static ThemeData dark() {
    const Color seed = Color(0xffd7ff4f);
    final ColorScheme colors = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: Brightness.dark,
      surface: const Color(0xff111311),
    );
    return ThemeData(
      colorScheme: colors,
      scaffoldBackgroundColor: const Color(0xff0b0d0c),
      useMaterial3: true,
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.8,
        ),
        titleMedium: TextStyle(fontWeight: FontWeight.w600),
      ),
      cardTheme: CardThemeData(
        color: const Color(0xff151815),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0xff292d29)),
        ),
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: Color(0xff111311),
        indicatorColor: Color(0xff303b20),
      ),
    );
  }
}

import 'package:flutter/material.dart';

/// Sonic Luxe design tokens shared by themed and custom controls.
abstract final class SonicLuxe {
  static const Color surface = Color(0xff131313);
  static const Color surfaceLowest = Color(0xff0e0e0e);
  static const Color surfaceLow = Color(0xff1c1b1b);
  static const Color surfaceContainer = Color(0xff201f1f);
  static const Color surfaceHigh = Color(0xff2a2a2a);
  static const Color surfaceHighest = Color(0xff353534);
  static const Color onSurface = Color(0xffe5e2e1);
  static const Color onSurfaceVariant = Color(0xffd0c5af);
  static const Color outline = Color(0xff99907c);
  static const Color outlineVariant = Color(0xff4d4635);
  static const Color primary = Color(0xfff2ca50);
  static const Color primaryContainer = Color(0xffd4af37);
  static const Color signalRed = Color(0xffe02020);

  static const double pageMargin = 20;
  static const double panelRadius = 16;
}

final class AppTheme {
  static ThemeData dark() {
    const ColorScheme colors = ColorScheme.dark(
      primary: SonicLuxe.primary,
      onPrimary: Color(0xff3c2f00),
      primaryContainer: SonicLuxe.primaryContainer,
      onPrimaryContainer: Color(0xff241a00),
      secondary: Color(0xffc8c6c5),
      onSecondary: Color(0xff313030),
      secondaryContainer: Color(0xff474746),
      onSecondaryContainer: Color(0xffe5e2e1),
      tertiary: Color(0xffbfcdff),
      onTertiary: Color(0xff082b72),
      tertiaryContainer: Color(0xff97b0ff),
      onTertiaryContainer: Color(0xff00174b),
      error: Color(0xffffb4ab),
      onError: Color(0xff690005),
      errorContainer: Color(0xff93000a),
      onErrorContainer: Color(0xffffdad6),
      surface: SonicLuxe.surface,
      onSurface: SonicLuxe.onSurface,
      onSurfaceVariant: SonicLuxe.onSurfaceVariant,
      outline: SonicLuxe.outline,
      outlineVariant: SonicLuxe.outlineVariant,
      inverseSurface: SonicLuxe.onSurface,
      onInverseSurface: Color(0xff313030),
      inversePrimary: Color(0xff735c00),
      surfaceTint: SonicLuxe.primary,
    );

    final TextTheme textTheme = const TextTheme(
      displaySmall: TextStyle(
        fontSize: 40,
        height: 1.2,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.8,
      ),
      headlineMedium: TextStyle(
        fontSize: 32,
        height: 1.25,
        fontWeight: FontWeight.w600,
      ),
      headlineSmall: TextStyle(
        fontSize: 24,
        height: 1.33,
        fontWeight: FontWeight.w600,
      ),
      titleMedium: TextStyle(
        fontSize: 20,
        height: 1.4,
        fontWeight: FontWeight.w500,
      ),
      bodyLarge: TextStyle(fontSize: 18, height: 1.55),
      bodyMedium: TextStyle(fontSize: 16, height: 1.5),
      labelLarge: TextStyle(
        fontSize: 14,
        height: 1.43,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.7,
      ),
      labelMedium: TextStyle(
        fontSize: 12,
        height: 1.33,
        fontWeight: FontWeight.w500,
      ),
    ).apply(
      bodyColor: SonicLuxe.onSurface,
      displayColor: SonicLuxe.onSurface,
    );

    return ThemeData(
      brightness: Brightness.dark,
      useMaterial3: true,
      colorScheme: colors,
      scaffoldBackgroundColor: SonicLuxe.surfaceLowest,
      textTheme: textTheme,
      appBarTheme: const AppBarTheme(
        toolbarHeight: 52,
        backgroundColor: SonicLuxe.surfaceLowest,
        foregroundColor: SonicLuxe.onSurface,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(
          color: SonicLuxe.primary,
          fontSize: 14,
          fontWeight: FontWeight.w700,
          letterSpacing: 2,
        ),
        shape: Border(
          bottom: BorderSide(color: SonicLuxe.outlineVariant),
        ),
      ),
      cardTheme: const CardThemeData(
        color: SonicLuxe.surfaceContainer,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(
            Radius.circular(SonicLuxe.panelRadius),
          ),
          side: BorderSide(color: SonicLuxe.outlineVariant),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        backgroundColor: SonicLuxe.surfaceLow.withValues(alpha: 0.96),
        indicatorColor: SonicLuxe.primaryContainer,
        indicatorShape: const StadiumBorder(),
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => textTheme.labelMedium!.copyWith(
            color: states.contains(WidgetState.selected)
                ? SonicLuxe.primary
                : SonicLuxe.onSurfaceVariant,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? const Color(0xff241a00)
                : SonicLuxe.onSurfaceVariant,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(44, 48),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          backgroundColor: SonicLuxe.primary,
          foregroundColor: const Color(0xff241a00),
          disabledBackgroundColor: SonicLuxe.surfaceHighest,
          disabledForegroundColor: SonicLuxe.onSurfaceVariant,
          textStyle: textTheme.labelLarge,
          shape: const StadiumBorder(),
        ),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: SonicLuxe.surfaceLow,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: SonicLuxe.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: SonicLuxe.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: SonicLuxe.primary, width: 2),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: SonicLuxe.surfaceHigh,
        selectedColor: SonicLuxe.primaryContainer,
        labelStyle: textTheme.labelMedium,
        side: BorderSide.none,
        shape: const StadiumBorder(),
      ),
      dividerColor: SonicLuxe.outlineVariant,
    );
  }
}

import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Application-specific tokens extracted from the Stitch Sonic Luxe system.
///
/// Standard Material roles live in [ThemeData] and [ColorScheme]. Values that
/// Material cannot express directly (surface tiers, gradients, glass borders,
/// tactile shadows, glows, spacing, and motion) live here.
@immutable
final class SonicLuxeTheme extends ThemeExtension<SonicLuxeTheme> {
  const SonicLuxeTheme({
    required this.colors,
    required this.spacing,
    required this.radii,
    required this.effects,
    required this.gradients,
    required this.motion,
  });

  final SonicLuxeColors colors;
  final SonicLuxeSpacing spacing;
  final SonicLuxeRadii radii;
  final SonicLuxeEffects effects;
  final SonicLuxeGradients gradients;
  final SonicLuxeMotion motion;

  static const SonicLuxeTheme dark = SonicLuxeTheme(
    colors: SonicLuxeColors(),
    spacing: SonicLuxeSpacing(),
    radii: SonicLuxeRadii(),
    effects: SonicLuxeEffects(),
    gradients: SonicLuxeGradients(),
    motion: SonicLuxeMotion(),
  );

  @override
  SonicLuxeTheme copyWith({
    SonicLuxeColors? colors,
    SonicLuxeSpacing? spacing,
    SonicLuxeRadii? radii,
    SonicLuxeEffects? effects,
    SonicLuxeGradients? gradients,
    SonicLuxeMotion? motion,
  }) => SonicLuxeTheme(
    colors: colors ?? this.colors,
    spacing: spacing ?? this.spacing,
    radii: radii ?? this.radii,
    effects: effects ?? this.effects,
    gradients: gradients ?? this.gradients,
    motion: motion ?? this.motion,
  );

  @override
  SonicLuxeTheme lerp(covariant SonicLuxeTheme? other, double t) {
    if (other == null) return this;
    return t < 0.5 ? this : other;
  }
}

extension SonicLuxeThemeContext on BuildContext {
  SonicLuxeTheme get sonicLuxe =>
      Theme.of(this).extension<SonicLuxeTheme>() ?? SonicLuxeTheme.dark;
}

@immutable
final class SonicLuxeColors {
  const SonicLuxeColors();

  Color get canvas => const Color(0xff121212);
  Color get background => const Color(0xff131313);
  Color get surface => const Color(0xff131313);
  Color get surfaceDim => const Color(0xff131313);
  Color get surfaceBright => const Color(0xff393939);
  Color get surfaceLowest => const Color(0xff0e0e0e);
  Color get surfaceLow => const Color(0xff1c1b1b);
  Color get surfaceContainer => const Color(0xff201f1f);
  Color get surfaceHigh => const Color(0xff2a2a2a);
  Color get surfaceHighest => const Color(0xff353534);
  Color get surfaceElevated => const Color(0xff1e1e1e);
  Color get primaryText => const Color(0xffe5e2e1);
  Color get secondaryText => const Color(0xffd0c5af);
  Color get cleanWhite => const Color(0xfff5f5f5);
  Color get primary => const Color(0xfff2ca50);
  Color get brushedGold => const Color(0xffd4af37);
  Color get inverseGold => const Color(0xff735c00);
  Color get pressedGold => const Color(0xffc49a2a);
  Color get outline => const Color(0xff99907c);
  Color get outlineVariant => const Color(0xff4d4635);
  Color get available => const Color(0xff10b981);
  Color get signalRed => const Color(0xffe02020);
  Color get panelBorder => const Color(0x0dffffff);
  Color get strongBorder => const Color(0x1affffff);
  Color get appBarBorder => const Color(0x1affffff);
  Color get glassBottomBorder => const Color(0x80000000);
  Color get hoverGoldBorder => const Color(0x4dd4af37);
  Color get disabledSurface => const Color(0xff201f1f);
  Color get disabledText => const Color(0xffd0c5af);
  double get disabledOpacity => 0.6;
}

@immutable
final class SonicLuxeSpacing {
  const SonicLuxeSpacing();

  double get tight => 4;
  double get compact => 8;
  double get small => 12;
  double get gutter => 16;
  double get mobileMargin => 20;
  double get large => 24;
  double get section => 32;
  double get desktopMargin => 40;
  double get sectionLarge => 48;
  double get appBarHeight => 64;
  double get maximumContentWidth => 1200;
  double get minimumHitTarget => 44;
  double get minimumButtonHeight => 48;
}

@immutable
final class SonicLuxeRadii {
  const SonicLuxeRadii();

  double get small => 4;
  double get control => 8;
  double get card => 12;
  double get large => 16;
  double get extraLarge => 24;
  double get full => 9999;
}

@immutable
final class SonicLuxeEffects {
  const SonicLuxeEffects();

  List<BoxShadow> get glass => const <BoxShadow>[
    BoxShadow(color: Color(0x80000000), offset: Offset(0, 4), blurRadius: 12),
  ];

  List<BoxShadow> get bottomNavigation => const <BoxShadow>[
    BoxShadow(color: Color(0x80000000), offset: Offset(0, -4), blurRadius: 12),
  ];

  List<BoxShadow> get deviceCard => const <BoxShadow>[
    BoxShadow(color: Color(0x4d000000), offset: Offset(4, 4), blurRadius: 10),
  ];

  List<BoxShadow> get deviceCardHover => const <BoxShadow>[
    BoxShadow(color: Color(0x66000000), offset: Offset(0, 8), blurRadius: 24),
    BoxShadow(color: Color(0x1ad4af37), blurRadius: 15),
  ];

  List<BoxShadow> get primaryButton => const <BoxShadow>[
    BoxShadow(color: Color(0x80000000), offset: Offset(0, 2), blurRadius: 4),
  ];

  List<BoxShadow> get availableGlow => const <BoxShadow>[
    BoxShadow(color: Color(0x8010b981), blurRadius: 8),
  ];

  List<BoxShadow> get activeGlow => const <BoxShadow>[
    BoxShadow(color: Color(0x99f2ca50), blurRadius: 8),
  ];

  List<BoxShadow> get learningGlow => const <BoxShadow>[
    BoxShadow(color: Color(0xccf2ca50), blurRadius: 12),
  ];

  List<BoxShadow> get hardwareGlow => const <BoxShadow>[
    BoxShadow(color: Color(0x4dd4af37), blurRadius: 15),
  ];

  double get glassBlur => 20;
}

@immutable
final class SonicLuxeGradients {
  const SonicLuxeGradients();

  LinearGradient get deviceCard => const LinearGradient(
    transform: GradientRotation(145 * math.pi / 180),
    colors: <Color>[Color(0xff1e1e1e), Color(0xff151515)],
  );

  LinearGradient get primaryButton => const LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: <Color>[Color(0xfff2ca50), Color(0xffd4af37)],
  );

  LinearGradient get primaryButtonPressed => const LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: <Color>[Color(0xffd4af37), Color(0xffc49a2a)],
  );

  LinearGradient get majorAction => const LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: <Color>[Color(0xffd4af37), Color(0xff735c00)],
  );

  LinearGradient get footswitch => const LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: <Color>[Color(0xff393939), Color(0xff131313)],
  );

  LinearGradient get sheen => const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[Color(0x0dffffff), Color(0x00ffffff)],
  );
}

@immutable
final class SonicLuxeMotion {
  const SonicLuxeMotion();

  Duration get fast => const Duration(milliseconds: 150);
  Duration get standard => const Duration(milliseconds: 200);
  Duration get emphasis => const Duration(milliseconds: 300);
  Duration get learningPulse => const Duration(milliseconds: 1500);
  Duration get scanningPulse => const Duration(seconds: 2);
  double get pressedScale => 0.95;
  double get cardPressedScale => 0.98;
  double get navigationPressedScale => 0.9;
}

/// Compatibility facade for existing presentation widgets. New code should
/// prefer `context.sonicLuxe` so token overrides can participate in theming.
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
  static const double panelRadius = 12;
}

final class AppTheme {
  static ThemeData dark() {
    const SonicLuxeTheme tokens = SonicLuxeTheme.dark;
    final SonicLuxeColors colors = tokens.colors;
    final SonicLuxeRadii radii = tokens.radii;
    final SonicLuxeSpacing spacing = tokens.spacing;

    const ColorScheme colorScheme = ColorScheme.dark(
      primary: Color(0xfff2ca50),
      onPrimary: Color(0xff3c2f00),
      primaryContainer: Color(0xffd4af37),
      onPrimaryContainer: Color(0xff554300),
      secondary: Color(0xffc8c6c5),
      onSecondary: Color(0xff313030),
      secondaryContainer: Color(0xff474746),
      onSecondaryContainer: Color(0xffb7b5b4),
      tertiary: Color(0xffbfcdff),
      onTertiary: Color(0xff082b72),
      tertiaryContainer: Color(0xff97b0ff),
      onTertiaryContainer: Color(0xff254188),
      error: Color(0xffffb4ab),
      onError: Color(0xff690005),
      errorContainer: Color(0xff93000a),
      onErrorContainer: Color(0xffffdad6),
      surface: Color(0xff131313),
      onSurface: Color(0xffe5e2e1),
      onSurfaceVariant: Color(0xffd0c5af),
      outline: Color(0xff99907c),
      outlineVariant: Color(0xff4d4635),
      inverseSurface: Color(0xffe5e2e1),
      onInverseSurface: Color(0xff313030),
      inversePrimary: Color(0xff735c00),
      surfaceTint: Color(0xffe9c349),
    );

    const TextTheme textTheme = TextTheme(
      displaySmall: TextStyle(
        fontFamily: 'Montserrat',
        fontSize: 40,
        height: 1.2,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.8,
      ),
      headlineMedium: TextStyle(
        fontFamily: 'Montserrat',
        fontSize: 32,
        height: 1.25,
        fontWeight: FontWeight.w600,
      ),
      headlineSmall: TextStyle(
        fontFamily: 'Montserrat',
        fontSize: 24,
        height: 4 / 3,
        fontWeight: FontWeight.w600,
      ),
      titleMedium: TextStyle(
        fontFamily: 'Montserrat',
        fontSize: 20,
        height: 1.4,
        fontWeight: FontWeight.w500,
      ),
      bodyLarge: TextStyle(
        fontFamily: 'Inter',
        fontSize: 18,
        height: 14 / 9,
        fontWeight: FontWeight.w400,
      ),
      bodyMedium: TextStyle(
        fontFamily: 'Inter',
        fontSize: 16,
        height: 1.5,
        fontWeight: FontWeight.w400,
      ),
      labelLarge: TextStyle(
        fontFamily: 'Inter',
        fontSize: 14,
        height: 10 / 7,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.7,
      ),
      labelMedium: TextStyle(
        fontFamily: 'Inter',
        fontSize: 12,
        height: 4 / 3,
        fontWeight: FontWeight.w500,
      ),
    );

    return ThemeData(
      brightness: Brightness.dark,
      useMaterial3: true,
      extensions: const <ThemeExtension<dynamic>>[tokens],
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colors.canvas,
      canvasColor: colors.canvas,
      disabledColor: colors.disabledText.withValues(
        alpha: colors.disabledOpacity,
      ),
      textTheme: textTheme.apply(
        bodyColor: colors.primaryText,
        displayColor: colors.primaryText,
      ),
      iconTheme: IconThemeData(color: colors.secondaryText),
      dividerColor: colors.panelBorder,
      appBarTheme: AppBarTheme(
        toolbarHeight: spacing.appBarHeight,
        backgroundColor: colors.canvas,
        foregroundColor: colors.secondaryText,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: textTheme.titleMedium?.copyWith(
          color: colors.primary,
          fontWeight: FontWeight.w700,
        ),
        shape: Border(bottom: BorderSide(color: colors.appBarBorder)),
      ),
      cardTheme: CardThemeData(
        color: colors.surfaceElevated,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radii.card),
          side: BorderSide(color: colors.panelBorder),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        backgroundColor: colors.surfaceElevated.withValues(alpha: 0.7),
        indicatorColor: const Color(0x0dffffff),
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radii.card),
        ),
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => textTheme.labelMedium?.copyWith(
            color: states.contains(WidgetState.selected)
                ? colors.primary
                : colors.secondaryText,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? colors.primary
                : colors.secondaryText,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          minimumSize: WidgetStatePropertyAll(
            Size(spacing.minimumHitTarget, spacing.minimumButtonHeight),
          ),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? colors.disabledSurface
                : colors.primary,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? colors.disabledText
                : colorScheme.onPrimary,
          ),
          textStyle: WidgetStatePropertyAll(textTheme.labelLarge),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(radii.control),
            ),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: Size(
            spacing.minimumHitTarget,
            spacing.minimumButtonHeight,
          ),
          foregroundColor: colors.primaryText,
          backgroundColor: colors.surfaceContainer,
          side: BorderSide(color: colors.outlineVariant),
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radii.control),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surfaceHighest,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        labelStyle: textTheme.labelMedium?.copyWith(
          color: colors.secondaryText,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radii.control),
          borderSide: BorderSide(color: colors.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radii.control),
          borderSide: BorderSide(color: colors.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radii.control),
          borderSide: BorderSide(color: colors.primary, width: 2),
        ),
      ),
      chipTheme: ChipThemeData(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        backgroundColor: colors.surfaceContainer,
        selectedColor: colors.primary.withValues(alpha: 0.2),
        labelStyle: textTheme.labelMedium?.copyWith(
          color: colors.primaryText,
        ),
        secondaryLabelStyle: textTheme.labelMedium?.copyWith(
          color: colors.primary,
        ),
        side: BorderSide(color: colors.outlineVariant),
        shape: const StadiumBorder(),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.surfaceElevated,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radii.card),
          side: BorderSide(color: colors.panelBorder),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.surfaceElevated,
        modalBackgroundColor: colors.surfaceElevated,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(radii.large),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: colors.surfaceHigh,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: colors.primaryText,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radii.control),
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

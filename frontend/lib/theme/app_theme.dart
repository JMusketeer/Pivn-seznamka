import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:flutter/material.dart';

class AppTheme {
  // Define custom light theme colors
  static final FlexSchemeColor _lightScheme = FlexSchemeColor.from(
    primary: const Color(0xFFD97706), // Amber/beer color
    primaryContainer: const Color(0xFFFFE4B5), // Light amber
    secondary: const Color(0xFF92400E), // Dark amber
    secondaryContainer: const Color(0xFFFFF4E6), // Very light amber
    tertiary: const Color(0xFFF59E0B), // Bright amber
    tertiaryContainer: const Color(0xFFFEF3C7), // Pale amber
    appBarColor: const Color(0xFFD97706), // AppBar color
    error: const Color(0xFFDC2626), // Red for errors
  );

  // Define custom dark theme colors
  static final FlexSchemeColor _darkScheme = FlexSchemeColor.from(
    primary: const Color(0xFFF59E0B), // Bright amber for dark mode
    primaryContainer: const Color(0xFF92400E), // Dark amber container
    secondary: const Color(0xFFFFE4B5), // Light amber
    secondaryContainer: const Color(0xFF78350F), // Darker amber
    tertiary: const Color(0xFFFCD34D), // Light yellow-amber
    tertiaryContainer: const Color(0xFF92400E), // Dark amber container
    appBarColor: const Color(0xFF78350F), // Darker AppBar for dark mode
    error: const Color(0xFFEF4444), // Lighter red for dark mode
  );

  // Generate light theme
  static ThemeData light() {
    return FlexThemeData.light(
      colors: _lightScheme,
      surfaceMode: FlexSurfaceMode.highScaffoldLowSurface,
      blendLevel: 7,
      subThemesData: const FlexSubThemesData(
        blendOnLevel: 10,
        blendOnColors: true,
        useTextTheme: true,
        useM2StyleDividerInM3: true,
        alignedDropdown: true,
        useInputDecoratorThemeInDialogs: true,
      ),
      visualDensity: FlexColorScheme.comfortablePlatformDensity,
      useMaterial3: true,
    );
  }

  // Generate dark theme
  static ThemeData dark() {
    return FlexThemeData.dark(
      colors: _darkScheme,
      surfaceMode: FlexSurfaceMode.highScaffoldLowSurface,
      blendLevel: 13,
      subThemesData: const FlexSubThemesData(
        blendOnLevel: 20,
        blendOnColors: true,
        useTextTheme: true,
        useM2StyleDividerInM3: true,
        alignedDropdown: true,
        useInputDecoratorThemeInDialogs: true,
      ),
      visualDensity: FlexColorScheme.comfortablePlatformDensity,
      useMaterial3: true,
    );
  }
}


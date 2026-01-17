import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:flutter/material.dart';

class AppTheme {
  // Define custom light theme colors
  static final FlexSchemeColor _lightScheme = FlexSchemeColor.from(
    primary: const Color(0xFFFBB117), // Primary Color
    primaryContainer: const Color(0xFFF6F6E3), // White Background
    secondary: const Color(0xFFF0640D), // Secondary Color
    secondaryContainer: const Color(0x4DF6F6E3), // White Background 30%
    tertiary: const Color(0xFF2B1D1A), // Tertiary Color
    tertiaryContainer: const Color(0xFFFEF3C7), // Not Needed?
    appBarColor: const Color(0xFFFBB117), // Not Needed?
    error: const Color(0xFFB40000), // Red for errors

  );

  // Define custom dark theme colors
  static final FlexSchemeColor _darkScheme = FlexSchemeColor.from(
    primary: const Color(0xFF2B1D1A), // Primary Color
    primaryContainer: const Color(0xFFD4C5B0), // White Background
    secondary: const Color(0xFF55301D), // Secondary Color
    secondaryContainer: const Color(0xFFF6F6E3), // White Background 30%
    tertiary: const Color(0xFFFFFFFF), // Tertiary Color
    tertiaryContainer: const Color(0xFF92400E), // Not Needed?
    appBarColor: const Color(0xFF78350F), // Not Needed?
    error: const Color(0xFFB40000), // Red for errors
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


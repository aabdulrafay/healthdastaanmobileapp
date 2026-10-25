import 'package:flutter/material.dart';

/// Central theme definition for HealthDastaan patient mobile application.
/// Uses Material 3 with a calm, healthcare-centric teal & soothing slate palette.
class AppTheme {
  const AppTheme._();

  static const String urduFontFamily = 'NotoNastaliqUrdu';

  // Core Palette Tokens
  static const Color primaryColor = Color(0xFF006A71);
  static const Color onPrimaryColor = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFF9EF2FA);
  static const Color onPrimaryContainer = Color(0xFF002022);

  static const Color secondaryColor = Color(0xFF4A6264);
  static const Color onSecondaryColor = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFFCDE7E9);
  static const Color onSecondaryContainer = Color(0xFF051F21);

  static const Color tertiaryColor = Color(0xFF4B607B);
  static const Color surfaceColor = Color(0xFFFAFDFC);
  static const Color onSurfaceColor = Color(0xFF191C1C);
  static const Color surfaceContainerLow = Color(0xFFF1F5F4);
  static const Color surfaceContainer = Color(0xFFEBF0EF);

  static const Color outlineColor = Color(0xFF6F7979);
  static const Color outlineVariant = Color(0xFFBFC8C8);
  static const Color errorColor = Color(0xFFBA1A1A);

  /// Generates the light theme, conditionally applying [urduFontFamily]
  /// only when the current locale is Urdu (Arabic script).
  static ThemeData lightTheme({Locale? locale}) {
    final isUrdu = locale?.languageCode == 'ur' && locale?.scriptCode != 'Latn';
    final fontFamily = isUrdu ? urduFontFamily : null;

    const colorScheme = ColorScheme.light(
      primary: primaryColor,
      primaryContainer: primaryContainer,
      onPrimaryContainer: onPrimaryContainer,
      secondary: secondaryColor,
      secondaryContainer: secondaryContainer,
      onSecondaryContainer: onSecondaryContainer,
      tertiary: tertiaryColor,
      surface: surfaceColor,
      onSurface: onSurfaceColor,
      outline: outlineColor,
      outlineVariant: outlineVariant,
      error: errorColor,
    );

    // Apply adjusted height for Urdu Nastaliq font to avoid vertical clipping
    var baseTextTheme = Typography.material2021().black;
    if (isUrdu) {
      baseTextTheme = baseTextTheme.apply(
        fontFamily: urduFontFamily,
      ).copyWith(
        displayLarge: baseTextTheme.displayLarge?.copyWith(fontFamily: urduFontFamily, height: 1.8),
        displayMedium: baseTextTheme.displayMedium?.copyWith(fontFamily: urduFontFamily, height: 1.8),
        displaySmall: baseTextTheme.displaySmall?.copyWith(fontFamily: urduFontFamily, height: 1.8),
        headlineLarge: baseTextTheme.headlineLarge?.copyWith(fontFamily: urduFontFamily, height: 1.8),
        headlineMedium: baseTextTheme.headlineMedium?.copyWith(fontFamily: urduFontFamily, height: 1.8),
        headlineSmall: baseTextTheme.headlineSmall?.copyWith(fontFamily: urduFontFamily, height: 1.8),
        titleLarge: baseTextTheme.titleLarge?.copyWith(fontFamily: urduFontFamily, height: 1.7),
        titleMedium: baseTextTheme.titleMedium?.copyWith(fontFamily: urduFontFamily, height: 1.7),
        titleSmall: baseTextTheme.titleSmall?.copyWith(fontFamily: urduFontFamily, height: 1.7),
        bodyLarge: baseTextTheme.bodyLarge?.copyWith(fontFamily: urduFontFamily, height: 1.7),
        bodyMedium: baseTextTheme.bodyMedium?.copyWith(fontFamily: urduFontFamily, height: 1.7),
        bodySmall: baseTextTheme.bodySmall?.copyWith(fontFamily: urduFontFamily, height: 1.7),
        labelLarge: baseTextTheme.labelLarge?.copyWith(fontFamily: urduFontFamily, height: 1.7),
        labelMedium: baseTextTheme.labelMedium?.copyWith(fontFamily: urduFontFamily, height: 1.7),
        labelSmall: baseTextTheme.labelSmall?.copyWith(fontFamily: urduFontFamily, height: 1.7),
      );
    }

    return ThemeData(
      colorScheme: colorScheme,
      scaffoldBackgroundColor: surfaceColor,
      fontFamily: fontFamily,
      textTheme: baseTextTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: surfaceColor,
        foregroundColor: onSurfaceColor,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: (baseTextTheme.titleLarge ?? const TextStyle()).copyWith(
          color: onSurfaceColor,
          fontWeight: FontWeight.w600,
          fontFamily: fontFamily,
        ),
      ),
      cardTheme: CardThemeData(
        color: surfaceContainerLow,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: outlineVariant, width: 0.5),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surfaceColor,
        indicatorColor: primaryContainer,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected ? primaryColor : secondaryColor,
            fontFamily: fontFamily,
            height: isUrdu ? 1.6 : 1.2,
          );
        }),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: onPrimaryColor,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          textStyle: TextStyle(
            fontWeight: FontWeight.w600,
            fontFamily: fontFamily,
          ),
        ),
      ),
    );
  }
}

/// Explicitly enforce inherit: true on GoogleFonts text themes to prevent TextStyle lerp inherit mismatch.
// ignore_for_file: avoid_redundant_argument_values
library;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Clinical Vitality Design System ThemeExtension
/// Holds specialized clinical status colors, gradient tracks, and telemetry tokens.
@immutable
class ClinicalVitalityColors extends ThemeExtension<ClinicalVitalityColors> {
  const ClinicalVitalityColors({
    required this.brandPrimary,
    required this.brandSecondary,
    required this.brandAccent,
    required this.brandCyan,
    required this.brandEmerald,
    required this.brandSlate,
    required this.brandGradient,
    required this.statusClearedBg,
    required this.statusClearedText,
    required this.statusClearedBorder,
    required this.statusReviewBg,
    required this.statusReviewText,
    required this.statusReviewBorder,
    required this.statusUrgentBg,
    required this.statusUrgentText,
    required this.statusUrgentBorder,
    required this.cardBorder,
    required this.accentCleared,
    required this.accentMonitoring,
    required this.accentAttention,
    required this.vitalsTrackBg,
  });

  final Color brandPrimary;
  final Color brandSecondary;
  final Color brandAccent;
  final Color brandCyan;
  final Color brandEmerald;
  final Color brandSlate;
  final LinearGradient brandGradient;

  // Status Chips & Badges
  final Color statusClearedBg;
  final Color statusClearedText;
  final Color statusClearedBorder;

  final Color statusReviewBg;
  final Color statusReviewText;
  final Color statusReviewBorder;

  final Color statusUrgentBg;
  final Color statusUrgentText;
  final Color statusUrgentBorder;

  // Structural Boundaries & Telemetry Bars
  final Color cardBorder;
  final Color accentCleared;
  final Color accentMonitoring;
  final Color accentAttention;
  final Color vitalsTrackBg;

  @override
  ClinicalVitalityColors copyWith({
    Color? brandPrimary,
    Color? brandSecondary,
    Color? brandAccent,
    Color? brandCyan,
    Color? brandEmerald,
    Color? brandSlate,
    LinearGradient? brandGradient,
    Color? statusClearedBg,
    Color? statusClearedText,
    Color? statusClearedBorder,
    Color? statusReviewBg,
    Color? statusReviewText,
    Color? statusReviewBorder,
    Color? statusUrgentBg,
    Color? statusUrgentText,
    Color? statusUrgentBorder,
    Color? cardBorder,
    Color? accentCleared,
    Color? accentMonitoring,
    Color? accentAttention,
    Color? vitalsTrackBg,
  }) {
    return ClinicalVitalityColors(
      brandPrimary: brandPrimary ?? this.brandPrimary,
      brandSecondary: brandSecondary ?? this.brandSecondary,
      brandAccent: brandAccent ?? this.brandAccent,
      brandCyan: brandCyan ?? this.brandCyan,
      brandEmerald: brandEmerald ?? this.brandEmerald,
      brandSlate: brandSlate ?? this.brandSlate,
      brandGradient: brandGradient ?? this.brandGradient,
      statusClearedBg: statusClearedBg ?? this.statusClearedBg,
      statusClearedText: statusClearedText ?? this.statusClearedText,
      statusClearedBorder: statusClearedBorder ?? this.statusClearedBorder,
      statusReviewBg: statusReviewBg ?? this.statusReviewBg,
      statusReviewText: statusReviewText ?? this.statusReviewText,
      statusReviewBorder: statusReviewBorder ?? this.statusReviewBorder,
      statusUrgentBg: statusUrgentBg ?? this.statusUrgentBg,
      statusUrgentText: statusUrgentText ?? this.statusUrgentText,
      statusUrgentBorder: statusUrgentBorder ?? this.statusUrgentBorder,
      cardBorder: cardBorder ?? this.cardBorder,
      accentCleared: accentCleared ?? this.accentCleared,
      accentMonitoring: accentMonitoring ?? this.accentMonitoring,
      accentAttention: accentAttention ?? this.accentAttention,
      vitalsTrackBg: vitalsTrackBg ?? this.vitalsTrackBg,
    );
  }

  @override
  ClinicalVitalityColors lerp(ThemeExtension<ClinicalVitalityColors>? other, double t) {
    if (other is! ClinicalVitalityColors) {
      return this;
    }
    return ClinicalVitalityColors(
      brandPrimary: Color.lerp(brandPrimary, other.brandPrimary, t)!,
      brandSecondary: Color.lerp(brandSecondary, other.brandSecondary, t)!,
      brandAccent: Color.lerp(brandAccent, other.brandAccent, t)!,
      brandCyan: Color.lerp(brandCyan, other.brandCyan, t)!,
      brandEmerald: Color.lerp(brandEmerald, other.brandEmerald, t)!,
      brandSlate: Color.lerp(brandSlate, other.brandSlate, t)!,
      brandGradient: brandGradient,
      statusClearedBg: Color.lerp(statusClearedBg, other.statusClearedBg, t)!,
      statusClearedText: Color.lerp(statusClearedText, other.statusClearedText, t)!,
      statusClearedBorder: Color.lerp(statusClearedBorder, other.statusClearedBorder, t)!,
      statusReviewBg: Color.lerp(statusReviewBg, other.statusReviewBg, t)!,
      statusReviewText: Color.lerp(statusReviewText, other.statusReviewText, t)!,
      statusReviewBorder: Color.lerp(statusReviewBorder, other.statusReviewBorder, t)!,
      statusUrgentBg: Color.lerp(statusUrgentBg, other.statusUrgentBg, t)!,
      statusUrgentText: Color.lerp(statusUrgentText, other.statusUrgentText, t)!,
      statusUrgentBorder: Color.lerp(statusUrgentBorder, other.statusUrgentBorder, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      accentCleared: Color.lerp(accentCleared, other.accentCleared, t)!,
      accentMonitoring: Color.lerp(accentMonitoring, other.accentMonitoring, t)!,
      accentAttention: Color.lerp(accentAttention, other.accentAttention, t)!,
      vitalsTrackBg: Color.lerp(vitalsTrackBg, other.vitalsTrackBg, t)!,
    );
  }
}

/// Central theme definition for HealthDastaan implementing the "Clinical Vitality" design system.
/// Primary: #002654 | Secondary: #006B5F | Tertiary: #002E1C | Background: #F7F9FF | Main Text: #121D27
class AppTheme {
  const AppTheme._();

  // Canonical Brand Tokens
  static const Color brandPrimary = Color(0xFF002654);
  static const Color brandSecondary = Color(0xFF006B5F);
  static const Color brandAccent = Color(0xFFD29538);
  static const Color brandCyan = Color(0xFF006B5F);
  static const Color brandEmerald = Color(0xFF00875A);
  static const Color brandSlate = Color(0xFF121D27);

  static const LinearGradient brandGradient = LinearGradient(
    colors: [Color(0xFF002654), Color(0xFF006B5F), Color(0xFF00875A)],
    stops: [0.0, 0.5, 1.0],
  );

  // ---------------------------------------------------------------------------
  // LIGHT THEME TOKENS
  // ---------------------------------------------------------------------------
  static const Color lightSurface = Color(0xFFF7F9FF);
  static const Color lightSurfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color lightSurfaceContainerLow = Color(0xFFEDF4FF);
  static const Color lightSurfaceContainer = Color(0xFFE4EFFD);
  static const Color lightSurfaceContainerHigh = Color(0xFFDEE9F8);
  static const Color lightSurfaceContainerHighest = Color(0xFFD8E4F2);
  static const Color lightOnSurface = Color(0xFF121D27);
  static const Color lightOnSurfaceVariant = Color(0xFF434750);
  static const Color lightOutline = Color(0xFF737781);
  static const Color lightOutlineVariant = Color(0xFFC3C6D1);

  static const Color lightPrimary = Color(0xFF002654);
  static const Color lightOnPrimary = Color(0xFFFFFFFF);
  static const Color lightPrimaryContainer = Color(0xFF1F3D6B);
  static const Color lightOnPrimaryContainer = Color(0xFFFFFFFF);

  static const Color lightSecondary = Color(0xFF006B5F);
  static const Color lightOnSecondary = Color(0xFFFFFFFF);
  static const Color lightSecondaryContainer = Color(0xFF9CEFDF);
  static const Color lightOnSecondaryContainer = Color(0xFF006B5F);

  static const Color lightTertiary = Color(0xFF002E1C);
  static const Color lightOnTertiary = Color(0xFFFFFFFF);

  static const Color lightError = Color(0xFFBA1A1A);
  static const Color lightOnError = Color(0xFFFFFFFF);
  static const Color lightErrorContainer = Color(0xFFFFDAD6);
  static const Color lightOnErrorContainer = Color(0xFF93000A);

  // ---------------------------------------------------------------------------
  // DARK THEME TOKENS
  // ---------------------------------------------------------------------------
  static const Color darkCanvas = Color(0xFF0B131E);
  static const Color darkContainer = Color(0xFF111C2A);
  static const Color darkElevated = Color(0xFF162436);
  static const Color darkBorder = Color(0xFF1E3046);
  static const Color darkOnSurface = Color(0xFFF1F5F9);
  static const Color darkOnSurfaceVariant = Color(0xFFCBD5E1);

  static const Color darkPrimary = Color(0xFF8DA8DE);
  static const Color darkOnPrimary = Color(0xFF002654);
  static const Color darkSecondary = Color(0xFF9CEFDF);
  static const Color darkOnSecondary = Color(0xFF003831);
  static const Color darkTertiary = Color(0xFF86B299);
  static const Color darkOnTertiary = Color(0xFF003920);

  static const Color darkError = Color(0xFFFF6B6B);
  static const Color darkOnError = Color(0xFF5C0004);
  static const Color darkErrorContainer = Color(0xFF93000A);
  static const Color darkOnErrorContainer = Color(0xFFFFDAD6);

  // ---------------------------------------------------------------------------
  // TYPOGRAPHY FACTORY (Plus Jakarta Sans)
  // ---------------------------------------------------------------------------
  static TextTheme _buildTextTheme({required Color onSurfaceColor}) {
    return TextTheme(
      displayLarge: GoogleFonts.plusJakartaSans(
        textStyle: const TextStyle(inherit: true),
        fontSize: 28,
        fontWeight: FontWeight.w800,
        height: 36 / 28,
        letterSpacing: -0.02 * 28,
        color: onSurfaceColor,
      ),
      displayMedium: GoogleFonts.plusJakartaSans(
        textStyle: const TextStyle(inherit: true),
        fontSize: 26,
        fontWeight: FontWeight.w800,
        height: 34 / 26,
        color: onSurfaceColor,
      ),
      displaySmall: GoogleFonts.plusJakartaSans(
        textStyle: const TextStyle(inherit: true),
        fontSize: 24,
        fontWeight: FontWeight.w700,
        height: 32 / 24,
        color: onSurfaceColor,
      ),
      headlineLarge: GoogleFonts.plusJakartaSans(
        textStyle: const TextStyle(inherit: true),
        fontSize: 22,
        fontWeight: FontWeight.w700,
        height: 28 / 22,
        color: onSurfaceColor,
      ),
      headlineMedium: GoogleFonts.plusJakartaSans(
        textStyle: const TextStyle(inherit: true),
        fontSize: 20,
        fontWeight: FontWeight.w700,
        height: 26 / 20,
        color: onSurfaceColor,
      ),
      headlineSmall: GoogleFonts.plusJakartaSans(
        textStyle: const TextStyle(inherit: true),
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 24 / 18,
        color: onSurfaceColor,
      ),
      titleLarge: GoogleFonts.plusJakartaSans(
        textStyle: const TextStyle(inherit: true),
        fontSize: 18,
        fontWeight: FontWeight.w700,
        height: 24 / 18,
        color: onSurfaceColor,
      ),
      titleMedium: GoogleFonts.plusJakartaSans(
        textStyle: const TextStyle(inherit: true),
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 22 / 16,
        color: onSurfaceColor,
      ),
      titleSmall: GoogleFonts.plusJakartaSans(
        textStyle: const TextStyle(inherit: true),
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 20 / 14,
        color: onSurfaceColor,
      ),
      bodyLarge: GoogleFonts.plusJakartaSans(
        textStyle: const TextStyle(inherit: true),
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 24 / 16,
        color: onSurfaceColor,
      ),
      bodyMedium: GoogleFonts.plusJakartaSans(
        textStyle: const TextStyle(inherit: true),
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 20 / 14,
        color: onSurfaceColor,
      ),
      bodySmall: GoogleFonts.plusJakartaSans(
        textStyle: const TextStyle(inherit: true),
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 16 / 12,
        color: onSurfaceColor.withValues(alpha: 0.75),
      ),
      labelLarge: GoogleFonts.plusJakartaSans(
        textStyle: const TextStyle(inherit: true),
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 20 / 14,
        color: onSurfaceColor,
      ),
      labelMedium: GoogleFonts.plusJakartaSans(
        textStyle: const TextStyle(inherit: true),
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: 16 / 12,
        color: onSurfaceColor,
      ),
      labelSmall: GoogleFonts.plusJakartaSans(
        textStyle: const TextStyle(inherit: true),
        fontSize: 11,
        fontWeight: FontWeight.w700,
        height: 14 / 11,
        color: onSurfaceColor,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // LIGHT THEME CREATOR
  // ---------------------------------------------------------------------------
  static ThemeData lightTheme({Locale? locale}) {
    final textTheme = _buildTextTheme(onSurfaceColor: lightOnSurface);

    const colorScheme = ColorScheme.light(
      primary: lightPrimary,
      primaryContainer: lightPrimaryContainer,
      onPrimaryContainer: lightOnPrimaryContainer,
      secondary: lightSecondary,
      secondaryContainer: lightSecondaryContainer,
      onSecondaryContainer: lightOnSecondaryContainer,
      tertiary: lightTertiary,
      onTertiary: lightOnTertiary,
      surface: lightSurface,
      onSurface: lightOnSurface,
      onSurfaceVariant: lightOnSurfaceVariant,
      outline: lightOutline,
      outlineVariant: lightOutlineVariant,
      error: lightError,
      errorContainer: lightErrorContainer,
      onErrorContainer: lightOnErrorContainer,
      surfaceContainerLowest: lightSurfaceContainerLowest,
      surfaceContainerLow: lightSurfaceContainerLow,
      surfaceContainer: lightSurfaceContainer,
      surfaceContainerHigh: lightSurfaceContainerHigh,
      surfaceContainerHighest: lightSurfaceContainerHighest,
    );

    const vitalityColors = ClinicalVitalityColors(
      brandPrimary: brandPrimary,
      brandSecondary: brandSecondary,
      brandAccent: brandAccent,
      brandCyan: brandCyan,
      brandEmerald: brandEmerald,
      brandSlate: brandSlate,
      brandGradient: brandGradient,
      statusClearedBg: Color(0x1A00875A),
      statusClearedText: Color(0xFF00875A),
      statusClearedBorder: Colors.transparent,
      statusReviewBg: Color(0x1F006B5F),
      statusReviewText: Color(0xFF006B5F),
      statusReviewBorder: Colors.transparent,
      statusUrgentBg: Color(0x1ABA1A1A),
      statusUrgentText: Color(0xFFBA1A1A),
      statusUrgentBorder: Colors.transparent,
      cardBorder: Color(0x14002654),
      accentCleared: Color(0xFF00875A),
      accentMonitoring: Color(0xFF006B5F),
      accentAttention: Color(0xFFBA1A1A),
      vitalsTrackBg: Color(0x14002654),
    );

    return ThemeData(
      colorScheme: colorScheme,
      scaffoldBackgroundColor: lightSurface,
      textTheme: textTheme,
      extensions: const [vitalityColors],
      appBarTheme: AppBarTheme(
        backgroundColor: lightSurface,
        foregroundColor: lightOnSurface,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: lightOnSurface,
          fontWeight: FontWeight.w700,
          inherit: true,
        ),
      ),
      cardTheme: CardThemeData(
        color: lightSurfaceContainerLowest,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0x14002654)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: lightSurfaceContainerLowest,
        indicatorColor: lightSurfaceContainerLow,
        height: 68,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return (textTheme.labelMedium ?? const TextStyle()).copyWith(
            inherit: true,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? lightPrimary : lightOutline,
            height: 1.2,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected ? lightPrimary : lightOutline,
            size: 24,
          );
        }),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: lightPrimary,
          foregroundColor: lightOnPrimary,
          elevation: 0,
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
            inherit: true,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: lightSurfaceContainerLowest,
          foregroundColor: lightSecondary,
          minimumSize: const Size.fromHeight(48),
          side: const BorderSide(color: lightSecondary, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
            inherit: true,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: lightSurfaceContainerLowest,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: lightPrimary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: lightError),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        labelStyle: textTheme.labelMedium,
      ),
      dividerTheme: const DividerThemeData(
        color: lightOutlineVariant,
        thickness: 0.5,
        space: 24,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // DARK THEME CREATOR
  // ---------------------------------------------------------------------------
  static ThemeData darkTheme({Locale? locale}) {
    final textTheme = _buildTextTheme(onSurfaceColor: darkOnSurface);

    const colorScheme = ColorScheme.dark(
      primary: darkPrimary,
      primaryContainer: Color(0xFF162436),
      onPrimaryContainer: Color(0xFFABC7FE),
      secondary: darkSecondary,
      secondaryContainer: Color(0xFF1E3046),
      onSecondaryContainer: Color(0xFF8DA8DE),
      tertiary: darkTertiary,
      onTertiary: darkOnTertiary,
      surface: darkCanvas,
      onSurface: darkOnSurface,
      onSurfaceVariant: darkOnSurfaceVariant,
      outline: Color(0xFF8D929D),
      outlineVariant: darkBorder,
      error: darkError,
      errorContainer: darkErrorContainer,
      onErrorContainer: darkOnErrorContainer,
      surfaceContainerLowest: Color(0xFF060C14),
      surfaceContainerLow: Color(0xFF0E1826),
      surfaceContainer: darkContainer,
      surfaceContainerHigh: darkElevated,
      surfaceContainerHighest: Color(0xFF1E3046),
    );

    const vitalityColors = ClinicalVitalityColors(
      brandPrimary: brandPrimary,
      brandSecondary: brandSecondary,
      brandAccent: brandAccent,
      brandCyan: Color(0xFF9CEFDF),
      brandEmerald: Color(0xFF10B981),
      brandSlate: brandSlate,
      brandGradient: brandGradient,
      statusClearedBg: Color(0x2910B981),
      statusClearedText: Color(0xFF10B981),
      statusClearedBorder: Color(0x4D10B981),
      statusReviewBg: Color(0x269CEFDF),
      statusReviewText: Color(0xFF9CEFDF),
      statusReviewBorder: Color(0x409CEFDF),
      statusUrgentBg: Color(0x2EFF5A5F),
      statusUrgentText: Color(0xFFFF6B6B),
      statusUrgentBorder: Color(0x4DFF6B6B),
      cardBorder: darkBorder,
      accentCleared: Color(0xFF10B981),
      accentMonitoring: Color(0xFF9CEFDF),
      accentAttention: Color(0xFFFF6B6B),
      vitalsTrackBg: Color(0x14FFFFFF),
    );

    return ThemeData(
      colorScheme: colorScheme,
      scaffoldBackgroundColor: darkCanvas,
      textTheme: textTheme,
      extensions: const [vitalityColors],
      appBarTheme: AppBarTheme(
        backgroundColor: darkCanvas,
        foregroundColor: darkOnSurface,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: darkOnSurface,
          fontWeight: FontWeight.w700,
          inherit: true,
        ),
      ),
      cardTheme: CardThemeData(
        color: darkContainer,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: darkBorder),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: darkContainer,
        indicatorColor: darkElevated,
        height: 68,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return (textTheme.labelMedium ?? const TextStyle()).copyWith(
            inherit: true,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? darkSecondary : const Color(0xFF8D929D),
            height: 1.2,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected ? darkSecondary : const Color(0xFF8D929D),
            size: 24,
          );
        }),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF002654),
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
            inherit: true,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: darkContainer,
          foregroundColor: const Color(0xFF9CEFDF),
          minimumSize: const Size.fromHeight(48),
          side: const BorderSide(color: Color(0xFF9CEFDF), width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
            inherit: true,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkContainer,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF9CEFDF), width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: darkError),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        labelStyle: textTheme.labelMedium,
      ),
      dividerTheme: const DividerThemeData(
        color: darkBorder,
        thickness: 0.5,
        space: 24,
      ),
    );
  }
}

/// Extension on [BuildContext] for ergonomic access to Clinical Vitality tokens.
extension ClinicalVitalityContext on BuildContext {
  ClinicalVitalityColors get vitality =>
      Theme.of(this).extension<ClinicalVitalityColors>() ??
      const ClinicalVitalityColors(
        brandPrimary: AppTheme.brandPrimary,
        brandSecondary: AppTheme.brandSecondary,
        brandAccent: AppTheme.brandAccent,
        brandCyan: AppTheme.brandCyan,
        brandEmerald: AppTheme.brandEmerald,
        brandSlate: AppTheme.brandSlate,
        brandGradient: AppTheme.brandGradient,
        statusClearedBg: Color(0x1A00875A),
        statusClearedText: Color(0xFF00875A),
        statusClearedBorder: Colors.transparent,
        statusReviewBg: Color(0x1F006B5F),
        statusReviewText: Color(0xFF006B5F),
        statusReviewBorder: Colors.transparent,
        statusUrgentBg: Color(0x1ABA1A1A),
        statusUrgentText: Color(0xFFBA1A1A),
        statusUrgentBorder: Colors.transparent,
        cardBorder: Color(0x14002654),
        accentCleared: Color(0xFF00875A),
        accentMonitoring: Color(0xFF006B5F),
        accentAttention: Color(0xFFBA1A1A),
        vitalsTrackBg: Color(0x14002654),
      );
}

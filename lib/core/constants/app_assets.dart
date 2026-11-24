import 'package:flutter/widgets.dart';

/// Central asset constants for HealthDastaan logos and imagery.
abstract class AppAssets {
  const AppAssets._();

  static const String logo = 'assets/images/logo.png';
  static const String logoBlack = 'assets/images/logo-black.png';
  static const String logoWhite = 'assets/images/logo-white.png';
  static const String emblem = 'assets/images/emblem.png';
  static const String favicon = 'assets/images/favicon.ico';

  /// Helper returning the appropriate branding logo based on dark mode state.
  /// Always uses [emblem] (assets/images/emblem.png) in light mode.
  static String logoForTheme({required bool isDark}) {
    return isDark ? logoWhite : emblem;
  }

  /// Helper returning themed logo image widget with fallback to emblem logo.
  static Widget logoWidget({
    required bool isDark,
    double? height = 32,
    double? width,
    BoxFit fit = BoxFit.contain,
  }) {
    return Image.asset(
      logoForTheme(isDark: isDark),
      height: height,
      width: width,
      fit: fit,
      errorBuilder: (context, error, stackTrace) {
        return Image.asset(
          emblem,
          height: height,
          width: width,
          fit: fit,
        );
      },
    );
  }
}

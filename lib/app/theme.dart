import 'package:flutter/material.dart';

/// App colors: neutral near-black surfaces with a neon lime accent.
/// (ColorScheme.fromSeed with lime tinted every surface olive/yellow.)
class AppColors {
  static const lime = Color(0xFFC6F24E);
  static const mint = Color(0xFF6EE7B7);
  static const amber = Color(0xFFFFB547);
  static const sky = Color(0xFF7CC8FF);
}

ThemeData buildAppTheme() {
  final colors =
      ColorScheme.fromSeed(
        seedColor: AppColors.lime,
        brightness: Brightness.dark,
      ).copyWith(
        primary: AppColors.lime,
        onPrimary: const Color(0xFF1A2200),
        secondary: AppColors.sky,
        tertiary: AppColors.amber,
        secondaryContainer: const Color(0xFF23272C),
        onSecondaryContainer: AppColors.lime,
        surface: const Color(0xFF0E0F11),
        onSurface: const Color(0xFFF2F4F5),
        onSurfaceVariant: const Color(0xFF9AA0A8),
        surfaceContainerLowest: const Color(0xFF0A0B0C),
        surfaceContainerLow: const Color(0xFF131518),
        surfaceContainer: const Color(0xFF17191C),
        surfaceContainerHigh: const Color(0xFF1E2125),
        surfaceContainerHighest: const Color(0xFF272B30),
        outline: const Color(0xFF3B4047),
        outlineVariant: const Color(0xFF2A2E33),
        error: const Color(0xFFFF6B6B),
        errorContainer: const Color(0xFF3A1517),
        onErrorContainer: const Color(0xFFFFB4B4),
        inverseSurface: const Color(0xFFE9EBEE),
        onInverseSurface: const Color(0xFF111315),
        inversePrimary: const Color(0xFF4F6B00),
      );

  return ThemeData(
    colorScheme: colors,
    scaffoldBackgroundColor: colors.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: colors.surface,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: colors.onSurface,
      ),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}

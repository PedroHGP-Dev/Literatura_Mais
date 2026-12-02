import 'package:flutter/material.dart';

import 'colors.dart';

final appTheme = _buildTheme();

ThemeData _buildTheme() {
  const scheme = ColorScheme.dark(
    primary: AppColors.accent,
    onPrimary: AppColors.primary,
    secondary: AppColors.purpleLight,
    surface: AppColors.background,
    onSurface: AppColors.textPrimary,
    onSurfaceVariant: AppColors.textSecondary,
    surfaceContainerLow: AppColors.background,
    surfaceContainer: AppColors.secondary,
    surfaceContainerHigh: AppColors.secondary,
    surfaceContainerHighest: AppColors.secondary,
    outline: AppColors.purpleLight,
    outlineVariant: Colors.white12,
  );
  final base = ThemeData(colorScheme: scheme, useMaterial3: true);
  final buttonShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(8),
  );
  final cardShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(16),
    side: const BorderSide(color: Colors.white12),
  );
  final inputBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(8),
    borderSide: const BorderSide(color: Colors.white24),
  );

  return base.copyWith(
    scaffoldBackgroundColor: AppColors.colorScaffold,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.colorAppBar,
      foregroundColor: AppColors.textPrimary,
      surfaceTintColor: Colors.transparent,
    ),
    cardTheme: CardThemeData(
      color: AppColors.secondary,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: cardShape,
      clipBehavior: Clip.antiAlias,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.secondary,
      surfaceTintColor: Colors.transparent,
      shape: cardShape,
    ),
    listTileTheme: const ListTileThemeData(
      iconColor: AppColors.purpleLight,
      selectedColor: AppColors.purpleLight,
      selectedTileColor: Colors.white12,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.accent,
      linearTrackColor: AppColors.primary,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: buttonShape,
        textStyle: const TextStyle(fontWeight: FontWeight.bold),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.purpleLight,
        side: const BorderSide(color: Colors.white24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.secondary,
      border: inputBorder,
      enabledBorder: inputBorder,
      focusedBorder: inputBorder.copyWith(
        borderSide: const BorderSide(color: AppColors.accent),
      ),
    ),
    textTheme: base.textTheme.copyWith(
      headlineSmall: base.textTheme.headlineSmall?.copyWith(
        fontSize: 22,
        fontWeight: FontWeight.bold,
      ),
    ),
  );
}

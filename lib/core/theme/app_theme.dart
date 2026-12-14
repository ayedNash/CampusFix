import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_spacing.dart';

abstract final class AppTheme {
  static final light = _build(Brightness.light);
  static final dark = _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: brightness,
        ).copyWith(
          primary: isDark ? AppColors.darkAccent : AppColors.primary,
          onPrimary: isDark ? AppColors.darkBackground : Colors.white,
          secondary: isDark ? AppColors.accent : AppColors.secondary,
          onSecondary: isDark ? AppColors.darkBackground : Colors.white,
          primaryContainer: isDark
              ? AppColors.secondary
              : AppColors.lightPrimarySurface,
          onPrimaryContainer: isDark ? AppColors.darkText : AppColors.secondary,
          surface: isDark
              ? AppColors.darkBackground
              : AppColors.lightBackground,
          surfaceContainerLow: isDark
              ? AppColors.darkSurface
              : AppColors.lightCard,
          onSurface: isDark ? AppColors.darkText : AppColors.primaryText,
          onSurfaceVariant: isDark
              ? AppColors.darkSecondaryText
              : AppColors.secondaryText,
          outlineVariant: isDark ? AppColors.darkBorder : AppColors.border,
          error: isDark ? AppColors.darkError : AppColors.error,
          onError: isDark ? AppColors.darkBackground : Colors.white,
        );
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
    );
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
    );
    final fieldBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppSpacing.textFieldRadius),
    );
    final text = base.textTheme;
    return base.copyWith(
      scaffoldBackgroundColor: scheme.surface,
      textTheme: text.copyWith(
        displaySmall: text.displaySmall!.copyWith(
          fontSize: 32,
          fontWeight: FontWeight.bold,
        ),
        headlineSmall: text.headlineSmall!.copyWith(
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
        titleLarge: text.titleLarge!.copyWith(
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: text.bodyLarge!.copyWith(fontSize: 16),
        bodyMedium: text.bodyMedium!.copyWith(fontSize: 14),
        bodySmall: text.bodySmall!.copyWith(fontSize: 12),
      ),
      appBarTheme: AppBarThemeData(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        centerTitle: false,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: buttonShape,
          minimumSize: const Size(
            AppSpacing.touchTarget,
            AppSpacing.primaryButtonHeight,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: buttonShape,
          minimumSize: const Size(
            AppSpacing.touchTarget,
            AppSpacing.primaryButtonHeight,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        border: fieldBorder,
        enabledBorder: fieldBorder.copyWith(
          borderSide: BorderSide(color: scheme.outline),
        ),
        filled: true,
        fillColor: scheme.surface,
      ),
      cardTheme: CardThemeData(
        margin: EdgeInsets.zero,
        elevation: 0,
        color: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        indicatorColor: scheme.primaryContainer,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: text.bodyMedium!.copyWith(
          color: scheme.onInverseSurface,
        ),
      ),
    );
  }
}

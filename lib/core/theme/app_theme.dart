import 'package:material_ui/material_ui.dart';

import '../constants/app_spacing.dart';
import 'app_colors.dart';
import 'app_typography.dart';

/// Builds Labbaik's Material 3 themes from the colour palette and fonts.
///
/// Because the theme styles buttons, cards and inputs globally, ordinary
/// Flutter widgets already look like Labbaik without extra styling.
abstract final class AppTheme {
  static ThemeData light({bool useGoogleFonts = true}) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.emerald,
      primary: AppColors.emerald,
      onPrimary: AppColors.white,
      secondary: AppColors.darkGreen,
      onSecondary: AppColors.white,
      tertiary: AppColors.mutedGold,
      surface: AppColors.white,
      onSurface: AppColors.darkGrey,
      error: AppColors.error,
    );
    return _build(
      colorScheme: colorScheme,
      scaffold: AppColors.cream,
      textColor: AppColors.darkGrey,
      useGoogleFonts: useGoogleFonts,
    );
  }

  /// A first version of dark mode. Phase 7 will refine it.
  static ThemeData dark({bool useGoogleFonts = true}) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.emerald,
      brightness: Brightness.dark,
      primary: AppColors.emeraldLight,
      secondary: AppColors.goldLight,
      tertiary: AppColors.mutedGold,
      surface: AppColors.darkSurface,
    );
    return _build(
      colorScheme: colorScheme,
      scaffold: AppColors.darkBackground,
      textColor: const Color(0xFFF1EDE4),
      useGoogleFonts: useGoogleFonts,
    );
  }

  static ThemeData _build({
    required ColorScheme colorScheme,
    required Color scaffold,
    required Color textColor,
    required bool useGoogleFonts,
  }) {
    final textTheme = AppTypography.textTheme(
      textColor,
      useGoogleFonts: useGoogleFonts,
    );
    final roundedPill = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.pill),
    );
    const buttonPadding = EdgeInsets.symmetric(
      horizontal: AppSpacing.lg,
      vertical: AppSpacing.md,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffold,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: scaffold,
        foregroundColor: textColor,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: colorScheme.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: BorderSide(
            color: colorScheme.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colorScheme.surface,
        elevation: 0,
        indicatorColor: colorScheme.primary.withValues(alpha: 0.14),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => textTheme.labelSmall?.copyWith(
            // A long label (or a large system font) is cut with "..." instead
            // of breaking into two lines.
            overflow: TextOverflow.ellipsis,
            color: states.contains(WidgetState.selected)
                ? colorScheme.primary
                : colorScheme.onSurface.withValues(alpha: 0.7),
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w600
                : FontWeight.w400,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: roundedPill,
          padding: buttonPadding,
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: roundedPill,
          padding: buttonPadding,
          textStyle: textTheme.labelLarge,
          side: BorderSide(color: colorScheme.primary),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        contentPadding: const EdgeInsets.all(AppSpacing.md),
      ),
      // Page transitions use Flutter's platform defaults for now.
      // Custom transitions are added in Phase 7.
    );
  }
}

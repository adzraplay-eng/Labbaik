import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Fonts used by Labbaik, the same three as the HTML prototype:
/// - Poppins for body text and buttons (clear and modern)
/// - Cormorant Garamond for large headings (elegant)
/// - Amiri for Arabic text (a classic Naskh face that reads well)
///
/// The fonts are downloaded once by the google_fonts package and then cached.
/// In Phase 7 (Arabic typography) they will be bundled in the app so they
/// also work offline on first launch.
///
/// [useGoogleFonts] is false in automated tests, because tests have no
/// internet. The app then falls back to the system font.
abstract final class AppTypography {
  static const String bodyFont = 'Poppins';
  static const String headingFont = 'Cormorant Garamond';
  static const String arabicFont = 'Amiri';

  static TextTheme textTheme(Color textColor, {required bool useGoogleFonts}) {
    final base = TextTheme(
      displaySmall: TextStyle(
        fontSize: 34,
        fontWeight: FontWeight.w700,
        color: textColor,
      ),
      headlineMedium: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: textColor,
      ),
      headlineSmall: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: textColor,
      ),
      titleLarge: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
      titleSmall: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
      bodyLarge: TextStyle(fontSize: 16, height: 1.5, color: textColor),
      bodyMedium: TextStyle(fontSize: 14, height: 1.5, color: textColor),
      bodySmall: TextStyle(
        fontSize: 12,
        height: 1.4,
        color: AppColors.greyText,
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
    );
    if (!useGoogleFonts) return base;

    TextStyle heading(TextStyle? style) =>
        GoogleFonts.getFont(headingFont, textStyle: style);

    return GoogleFonts.getTextTheme(bodyFont, base).copyWith(
      displaySmall: heading(base.displaySmall),
      headlineMedium: heading(base.headlineMedium),
      headlineSmall: heading(base.headlineSmall),
    );
  }

  /// Style for Arabic text. Arabic needs a bigger size and taller lines than
  /// Latin text so the harakat (vowel marks) do not collide.
  static TextStyle arabic({
    double fontSize = 26,
    Color color = AppColors.darkGrey,
    required bool useGoogleFonts,
  }) {
    final style = TextStyle(fontSize: fontSize, height: 2.0, color: color);
    return useGoogleFonts
        ? GoogleFonts.getFont(arabicFont, textStyle: style)
        : style;
  }
}

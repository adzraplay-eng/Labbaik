import 'package:material_ui/material_ui.dart';

/// Labbaik colour palette (CLAUDE.md section 3.1), matched to the
/// "isi app" HTML prototype.
///
/// Always use these names instead of typing hex codes in widgets, so the
/// whole app can be restyled from this one file.
abstract final class AppColors {
  // Brand colours
  static const Color emerald = Color(0xFF0B7A62); // Primary
  static const Color emeraldLight = Color(0xFF14A37F);
  static const Color darkGreen = Color(0xFF0A4A3C); // Secondary
  static const Color cream = Color(0xFFFFFAF0); // Background
  static const Color mutedGold = Color(0xFFC9A44C); // Accent
  static const Color goldLight = Color(0xFFF6E2A0);
  static const Color goldDeep = Color(0xFFB98A2E); // Gold text on light
  static const Color white = Color(0xFFFFFFFF); // Cards and surfaces
  static const Color darkGrey = Color(0xFF2D2D2D); // Main text

  // Supporting colours
  static const Color greyText = Color(0xFF6B6B6B); // Secondary text
  static const Color border = Color(0xFFE9E2D0);
  static const Color error = Color(0xFFB3261E);
  static const Color success = Color(0xFF2E7D32);

  // Dark mode surfaces (full dark mode arrives in Phase 7)
  static const Color darkBackground = Color(0xFF0F1A17);
  static const Color darkSurface = Color(0xFF16241F);

  /// Strong emerald gradient, for small highlights.
  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0A5E4D), emerald, emeraldLight],
  );

  /// Light mint-to-sand gradient for the big pattern banners.
  static const LinearGradient lightHeroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFD9F2E7), Color(0xFFEAF6EE), Color(0xFFFBF0D6)],
  );

  /// Soft gold gradient for the profile avatar and gold badges.
  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [goldLight, mutedGold],
  );
}

/// Light colour "tones" for cards. Giving each section its own soft colour
/// makes the app lively without being crowded.
///
/// Each tone has a pastel [background], a darker [foreground] for icons and
/// titles (dark enough to stay readable), and a [pattern] colour for the
/// Islamic star pattern.
enum AppTone {
  mint(Color(0xFFE2F4EC), Color(0xFF0B6B56)),
  sand(Color(0xFFFBF1D9), Color(0xFF8A6418)),
  rose(Color(0xFFFBE7E4), Color(0xFF9A3F3A)),
  sky(Color(0xFFE1EFF5), Color(0xFF256A82)),
  lilac(Color(0xFFEEE9F7), Color(0xFF5E4C94));

  const AppTone(this.background, this.foreground);

  final Color background;
  final Color foreground;

  Color get pattern => foreground.withValues(alpha: 0.10);
  Color get border => foreground.withValues(alpha: 0.18);

  /// Soft gradient for page header banners in this tone.
  LinearGradient get gradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [background, Color.lerp(background, AppColors.cream, 0.7)!],
  );
}

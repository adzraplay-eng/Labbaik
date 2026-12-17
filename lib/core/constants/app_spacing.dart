/// Spacing and corner-radius scale, so every screen uses the same rhythm.
///
/// Example: `Padding(padding: EdgeInsets.all(AppSpacing.md))`.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}

abstract final class AppRadius {
  static const double sm = 8;
  static const double md = 16; // Cards
  static const double lg = 24; // Large banners
  static const double pill = 999; // Buttons and chips
}

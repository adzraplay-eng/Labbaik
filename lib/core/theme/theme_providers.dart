import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Whether to load fonts with google_fonts. Tests override this to false
/// because they run without internet.
final useGoogleFontsProvider = Provider<bool>((ref) => true);

/// The app's light/dark mode choice.
///
/// This is our first Riverpod "Notifier": it holds a value (the ThemeMode)
/// and has methods that change it. Any widget that calls
/// `ref.watch(themeModeProvider)` rebuilds automatically when it changes.
/// The settings switch for it comes in Phase 7 (personalisation).
class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.light;

  void setMode(ThemeMode mode) => state = mode;
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

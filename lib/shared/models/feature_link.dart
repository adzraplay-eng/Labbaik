import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

/// One feature that can be opened from a main page: its text, icon, colour and
/// route. The same list builds both the menu tiles and the routes, so they can
/// never get out of step.
class FeatureLink {
  const FeatureLink({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.route,
    required this.tone,
    this.plannedPhase = 'Fase 5',
    this.available = false,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String route;
  final AppTone tone;

  /// The development phase that builds the real screen.
  final String plannedPhase;

  /// True once the real screen exists. Hides the "Segera" badge.
  final bool available;
}

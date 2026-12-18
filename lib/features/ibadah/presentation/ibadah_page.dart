import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_features.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/feature_tile.dart';
import '../../../shared/widgets/tab_page.dart';

/// The Ibadah tab: every worship feature in one place.
/// Each item opens a "coming soon" page until Phase 5 builds it.
class IbadahPage extends StatelessWidget {
  const IbadahPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const TabPage(
      title: AppStrings.ibadah,
      subtitle: 'Salat, doa, dzikir, dan jurnal harianmu.',
      tone: AppTone.mint,
      children: [FeatureLinkList(links: ibadahFeatures)],
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_features.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/feature_tile.dart';
import '../../../shared/widgets/tab_page.dart';

/// The Pengetahuan Islami tab: daily verse and hadith, prophet stories, PAI
/// materials, and the consultation service with its FAQ.
class KnowledgePage extends StatelessWidget {
  const KnowledgePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const TabPage(
      title: AppStrings.knowledge,
      subtitle: 'Belajar dan bertanya seputar Islam.',
      tone: AppTone.sand,
      children: [FeatureLinkList(links: knowledgeFeatures)],
    );
  }
}

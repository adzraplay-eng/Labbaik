import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_colors.dart';
import '../application/tasbih_provider.dart';
import 'tasbih_strings.dart';

class SettingsView extends ConsumerWidget {
  const SettingsView({super.key});

  Future<void> _confirmReset(BuildContext context, WidgetRef ref) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: const Text(TasbihStrings.resetQuestion),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(TasbihStrings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(TasbihStrings.reset),
          ),
        ],
      ),
    );
    if (yes ?? false) await ref.read(tasbihProvider.notifier).resetToday();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vibration = ref.watch(tasbihProvider.select((s) => s.vibration));
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Row(
            children: [
              const BackButton(color: AppColors.darkGreen),
              Expanded(
                child: Text(
                  TasbihStrings.settings,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              const SizedBox(width: 48),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          SwitchListTile(
            title: const Text(TasbihStrings.vibration),
            subtitle: const Text(TasbihStrings.vibrationHint),
            value: vibration,
            onChanged: ref.read(tasbihProvider.notifier).setVibration,
          ),
          ListTile(
            leading: const Icon(Icons.restart_alt),
            title: const Text(TasbihStrings.resetToday),
            onTap: () => _confirmReset(context, ref),
          ),
        ],
      ),
    );
  }
}

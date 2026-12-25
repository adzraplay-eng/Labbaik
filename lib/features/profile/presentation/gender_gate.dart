import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/labbaik_button.dart';
import '../application/gender_provider.dart';

/// Asks once, on first opening, whether the user is laki-laki or perempuan.
class GenderGate extends ConsumerWidget {
  const GenderGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    var show = false;
    if (ref.watch(genderQuestionProvider)) {
      final answer = ref.watch(genderProvider);
      show = answer.ready && answer.gender == null;
    }
    return Stack(
      children: [
        ExcludeSemantics(excluding: show, child: child),
        if (show) Positioned.fill(child: _question(context, ref)),
      ],
    );
  }

  Widget _question(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.waving_hand_outlined,
                  size: 72,
                  color: AppColors.emerald,
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  "Assalamu'alaikum",
                  style: text.headlineMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Kamu laki-laki atau perempuan? Jawabanmu dipakai untuk '
                  'menyesuaikan jurnal ibadah dan hanya disimpan di ponsel '
                  'ini.',
                  style: text.bodyLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Pilih dengan benar: setelah ini hanya bisa diubah satu '
                  'kali.',
                  style: text.bodyMedium?.copyWith(color: AppColors.goldDeep),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xl),
                for (final gender in Gender.values) ...[
                  LabbaikButton(
                    label: gender.label,
                    outlined: true,
                    onPressed: () =>
                        ref.read(genderProvider.notifier).choose(gender),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

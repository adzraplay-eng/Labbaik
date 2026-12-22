import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/arabic_text.dart';
import '../application/tasbih_provider.dart';
import '../data/tasbih_data.dart';
import '../domain/tasbih.dart';
import 'tasbih_strings.dart';

Future<void> showTargetSheet(BuildContext context, Dhikr dhikr) =>
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppColors.cream,
      builder: (_) => _TargetSheet(dhikr: dhikr),
    );

/// '1000' → '1,000'.
String _grouped(int n) =>
    n >= 1000 ? '${n ~/ 1000},${(n % 1000).toString().padLeft(3, '0')}' : '$n';

class _TargetSheet extends ConsumerStatefulWidget {
  const _TargetSheet({required this.dhikr});

  final Dhikr dhikr;

  @override
  ConsumerState<_TargetSheet> createState() => _TargetSheetState();
}

class _TargetSheetState extends ConsumerState<_TargetSheet> {
  late int _value = ref.read(tasbihProvider).targetFor(widget.dhikr);

  void _set(int v) => setState(() => _value = v.clamp(1, 100000));

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final fallback = widget.dhikr.defaultTarget;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(TasbihStrings.roundTarget, style: text.titleMedium),
            ArabicText(
              widget.dhikr.arabic,
              fontSize: 18,
              color: AppColors.goldDeep,
              textAlign: TextAlign.center,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton.filledTonal(
                  tooltip: 'Less',
                  onPressed: _value > 1 ? () => _set(_value - 1) : null,
                  icon: const Icon(Icons.remove),
                ),
                Text(
                  _grouped(_value),
                  key: const Key('tasbih-target-value'),
                  style: text.titleLarge?.copyWith(
                    fontSize: 52,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkGreen,
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: 'More',
                  onPressed: () => _set(_value + 1),
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            Text(
              'A round completes every ${_grouped(_value)} — you\'ll feel it.',
              textAlign: TextAlign.center,
              style: text.bodySmall,
            ),
            const SizedBox(height: AppSpacing.md),
            for (var row = 0; row < 2; row++) ...[
              Row(
                children: [
                  for (final preset in targetPresets.skip(row * 3).take(3))
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.xs),
                        child: _Preset(
                          label: _grouped(preset),
                          selected: preset == _value,
                          onTap: () => _set(preset),
                        ),
                      ),
                    ),
                ],
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                if (_value != fallback)
                  TextButton(
                    onPressed: () => _set(fallback),
                    child: Text('Reset to ${_grouped(fallback)}'),
                  ),
                const Spacer(),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.emerald,
                    minimumSize: const Size(104, 44),
                  ),
                  onPressed: () {
                    ref
                        .read(tasbihProvider.notifier)
                        .setTarget(widget.dhikr.id, _value);
                    Navigator.of(context).pop();
                  },
                  child: const Text(TasbihStrings.done),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Preset extends StatelessWidget {
  const _Preset({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.mutedGold : AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
      ),
    );
  }
}

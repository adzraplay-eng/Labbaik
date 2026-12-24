import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_format.dart';
import '../../../shared/widgets/labbaik_card.dart';
import '../../dhikr/application/tasbih_provider.dart';
import '../../prayer_schedule/domain/prayer.dart';
import '../../profile/application/gender_provider.dart';
import '../application/journal_provider.dart';
import '../domain/journal.dart';

/// One day of the journal.
class DayView extends ConsumerWidget {
  const DayView({
    super.key,
    required this.uid,
    required this.date,
    required this.today,
    required this.onDate,
  });

  final String uid;
  final DateTime date;
  final DateTime today;
  final ValueChanged<DateTime> onDate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final day = ref.watch(journalProvider(uid)).day(date);
    final text = Theme.of(context).textTheme;
    final isToday = dateKey(date) == dateKey(today);
    // Only for perempuan. A day already marked keeps the switch, so it can
    // still be turned off.
    final offerExcused =
        ref.watch(genderProvider).gender == Gender.female || day.excused;
    void edit(DayRecord Function(DayRecord) change) =>
        ref.read(journalProvider(uid).notifier).edit(date, change);
    DateTime shifted(int by) => DateTime(date.year, date.month, date.day + by);

    Widget check(
      String title,
      bool value,
      DayRecord Function(DayRecord, bool) change, {
      String? subtitle,
    }) => SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle),
      value: value,
      onChanged: (on) => edit((d) => change(d, on)),
    );

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Hari sebelumnya',
              onPressed: () => onDate(shifted(-1)),
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: Column(
                children: [
                  if (isToday) Text('Hari ini', style: text.titleMedium),
                  Text(
                    AppDateFormat.fullDate(date),
                    style: text.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Hari berikutnya',
              onPressed: isToday ? null : () => onDate(shifted(1)),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        if (offerExcused) ...[
          const SizedBox(height: AppSpacing.sm),
          LabbaikCard(
            child: check(
              'Sedang berhalangan',
              day.excused,
              (d, on) => d.copyWith(excused: on),
              subtitle: 'Misalnya haid. Salat dan puasa tidak dihitung.',
            ),
          ),
        ],
        if (!day.excused) ...[
          const SizedBox(height: AppSpacing.md),
          LabbaikCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Salat ${day.salatDone}/5', style: text.titleMedium),
                for (final prayer in Prayer.values)
                  _SalatRow(
                    prayer: prayer,
                    label:
                        prayer == Prayer.dzuhur &&
                            date.weekday == DateTime.friday
                        ? 'Jumat'
                        : prayer.label,
                    entry: day.salatOf(prayer),
                    onChanged: (status, jamaah) => edit(
                      (d) => d.withSalat(prayer, status, jamaah: jamaah),
                    ),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        LabbaikCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!day.excused)
                check('Puasa', day.fasting, (d, on) => d.copyWith(fasting: on)),
              check(
                'Dzikir pagi',
                day.dzikirPagi,
                (d, on) => d.copyWith(dzikirPagi: on),
              ),
              check(
                'Dzikir petang',
                day.dzikirPetang,
                (d, on) => d.copyWith(dzikirPetang: on),
              ),
              Text(
                'Tasbih digital: '
                '${ref.watch(tasbihProvider).totalOn(date)} hitungan',
                style: text.bodySmall,
              ),
              const Divider(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(
                    child: Text('Tilawah (halaman)', style: text.bodyLarge),
                  ),
                  IconButton(
                    tooltip: 'Kurangi halaman',
                    onPressed: day.pages == 0
                        ? null
                        : () => edit(
                            (d) =>
                                d.copyWith(pages: (d.pages - 1).clamp(0, 604)),
                          ),
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  Text(
                    '${day.pages}',
                    key: const Key('journal-pages'),
                    style: text.titleMedium,
                  ),
                  IconButton(
                    tooltip: 'Tambah halaman',
                    onPressed: day.pages >= 604
                        ? null
                        : () => edit(
                            (d) =>
                                d.copyWith(pages: (d.pages + 1).clamp(0, 604)),
                          ),
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        TextFormField(
          // A new field for each day, so notes never move between days.
          key: ValueKey('note-${dateKey(date)}'),
          initialValue: day.note,
          maxLength: 1000,
          minLines: 3,
          maxLines: 8,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Catatan pribadi',
            alignLabelWithHint: true,
          ),
          onChanged: (value) => edit((d) => d.copyWith(note: value)),
        ),
      ],
    );
  }
}

class _SalatRow extends StatelessWidget {
  const _SalatRow({
    required this.prayer,
    required this.label,
    required this.entry,
    required this.onChanged,
  });

  final Prayer prayer;
  final String label;
  final SalatEntry entry;
  final void Function(SalatStatus status, bool jamaah) onChanged;

  @override
  Widget build(BuildContext context) {
    Widget status(String text, SalatStatus value) => ChoiceChip(
      key: Key('${prayer.name}-${value.name}'),
      label: Text(text),
      showCheckmark: false,
      visualDensity: VisualDensity.compact,
      labelPadding: const EdgeInsets.symmetric(horizontal: 2),
      selected: entry.status == value,
      // A second tap takes the mark away.
      onSelected: (on) =>
          onChanged(on ? value : SalatStatus.none, entry.jamaah),
    );

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.titleSmall
                ?.copyWith(color: AppColors.darkGreen),
          ),
          Wrap(
            spacing: AppSpacing.xs + 2,
            children: [
              status('Tepat waktu', SalatStatus.onTime),
              status('Terlambat', SalatStatus.late),
              FilterChip(
                key: Key('${prayer.name}-jamaah'),
                label: const Text('Berjamaah'),
                showCheckmark: false,
                visualDensity: VisualDensity.compact,
                labelPadding: const EdgeInsets.symmetric(horizontal: 2),
                selected: entry.jamaah,
                onSelected: entry.status == SalatStatus.none
                    ? null
                    : (on) => onChanged(entry.status, on),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

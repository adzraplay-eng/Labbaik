import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/labbaik_card.dart';
import '../../prayer_schedule/domain/prayer.dart' show dateKey;
import '../application/journal_provider.dart';
import '../domain/journal.dart';

const _months = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

String _short(DateTime d) => '${d.day} ${_months[d.month - 1].substring(0, 3)}';

/// Weekly and monthly progress.
class SummaryView extends ConsumerStatefulWidget {
  const SummaryView({
    super.key,
    required this.uid,
    required this.today,
    required this.onDate,
  });

  final String uid;
  final DateTime today;

  /// Opens one day of the calendar.
  final ValueChanged<DateTime> onDate;

  @override
  ConsumerState<SummaryView> createState() => _SummaryViewState();
}

class _SummaryViewState extends ConsumerState<SummaryView> {
  var _monthly = false;

  /// Periods before the current one.
  var _back = 0;

  Period get _period {
    final t = widget.today;
    return _monthly
        ? monthOf(DateTime(t.year, t.month - _back))
        : weekOf(DateTime(t.year, t.month, t.day - 7 * _back));
  }

  @override
  Widget build(BuildContext context) {
    final records = ref.watch(journalProvider(widget.uid)).records;
    final text = Theme.of(context).textTheme;
    final period = _period;
    final s = summarise(records, period, widget.today);
    final title = _monthly
        ? '${_months[period.from.month - 1]} ${period.from.year}'
        : '${_short(period.from)} – ${_short(period.to)} ${period.to.year}';
    final percent = s.percent;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: false, label: Text('Minggu')),
            ButtonSegment(value: true, label: Text('Bulan')),
          ],
          selected: {_monthly},
          onSelectionChanged: (value) => setState(() {
            _monthly = value.first;
            _back = 0;
          }),
        ),
        Row(
          children: [
            IconButton(
              tooltip: 'Periode sebelumnya',
              onPressed: () => setState(() => _back++),
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: Text(
                title,
                style: text.titleMedium,
                textAlign: TextAlign.center,
              ),
            ),
            IconButton(
              tooltip: 'Periode berikutnya',
              onPressed: _back == 0 ? null : () => setState(() => _back--),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        LabbaikCard(
          tone: AppTone.mint,
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              Text(
                percent == null ? '–' : '$percent%',
                key: const Key('journal-percent'),
                style: text.titleLarge?.copyWith(
                  fontSize: 32,
                  color: AppColors.darkGreen,
                ),
              ),
              Text(
                percent == null
                    ? s.excusedDays > 0
                          ? 'Berhalangan di periode ini'
                          : 'Belum ada catatan di periode ini'
                    : 'salat tercatat dikerjakan',
                style: text.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        LabbaikCard(
          child: Column(
            children: [
              _Line('Tepat waktu', '${s.onTime}'),
              _Line('Terlambat', '${s.late}'),
              _Line('Belum ditandai', '${s.unmarked}'),
              _Line('Hari puasa', '${s.fastingDays}'),
              _Line('Hari berdzikir', '${s.dzikirDays}'),
              _Line('Halaman tilawah', '${s.pages}'),
              if (s.excusedDays > 0)
                _Line('Hari berhalangan', '${s.excusedDays}'),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        _Calendar(
          period: period,
          today: widget.today,
          records: records,
          onDate: widget.onDate,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Warna makin tua berarti makin banyak salat ditandai. '
          'Garis emas: berhalangan.',
          style: text.bodySmall,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
    child: Row(
      children: [
        Expanded(child: Text(label)),
        Text(value, style: Theme.of(context).textTheme.titleSmall),
      ],
    ),
  );
}

class _Calendar extends StatelessWidget {
  const _Calendar({
    required this.period,
    required this.today,
    required this.records,
    required this.onDate,
  });

  final Period period;
  final DateTime today;
  final Map<String, DayRecord> records;
  final ValueChanged<DateTime> onDate;

  @override
  Widget build(BuildContext context) {
    // Empty boxes before the first day, so the columns stay Monday to Sunday.
    final blanks = period.from.weekday - DateTime.monday;
    // Counted in UTC, where every day has 24 hours.
    final length =
        DateTime.utc(period.to.year, period.to.month, period.to.day)
            .difference(
              DateTime.utc(
                period.from.year,
                period.from.month,
                period.from.day,
              ),
            )
            .inDays +
        1;
    return LabbaikCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: GridView.count(
        crossAxisCount: 7,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: AppSpacing.xs,
        crossAxisSpacing: AppSpacing.xs,
        children: [
          for (final name in ['Sn', 'Sl', 'Rb', 'Km', 'Jm', 'Sb', 'Mg'])
            Center(child: Text(name, textScaler: TextScaler.noScaling)),
          for (var i = 0; i < blanks; i++) const SizedBox(),
          for (var i = 0; i < length; i++)
            _cell(
              DateTime(
                period.from.year,
                period.from.month,
                period.from.day + i,
              ),
            ),
        ],
      ),
    );
  }

  Widget _cell(DateTime date) {
    final key = dateKey(date);
    final record = records[key];
    final future = key.compareTo(dateKey(today)) > 0;
    final done = record == null || record.excused ? 0 : record.salatDone;
    final excused = record?.excused ?? false;
    final label =
        '${date.day} ${_months[date.month - 1]}, '
        '${excused ? 'berhalangan' : '$done dari 5 salat'}';
    return Semantics(
      label: label,
      button: !future,
      excludeSemantics: true,
      child: InkWell(
        key: Key('day-$key'),
        onTap: future ? null : () => onDate(date),
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: done == 0
                ? null
                : AppColors.emerald.withValues(alpha: 0.18 * done),
            border: Border.all(
              color: excused ? AppColors.mutedGold : AppColors.border,
              width: excused ? 2 : 1,
            ),
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Text(
            '${date.day}',
            textScaler: TextScaler.noScaling,
            style: TextStyle(
              color: future
                  ? AppColors.greyText.withValues(alpha: 0.4)
                  : done >= 4
                  ? AppColors.white
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}

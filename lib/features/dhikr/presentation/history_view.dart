import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/theme/app_colors.dart';
import '../application/tasbih_provider.dart';
import '../data/tasbih_data.dart';
import '../domain/tasbih.dart';
import 'tasbih_dates.dart';
import 'tasbih_ring.dart';
import 'tasbih_strings.dart';

/// Streak, one day's dhikr and a month calendar.
class HistoryView extends ConsumerStatefulWidget {
  const HistoryView({super.key});

  @override
  ConsumerState<HistoryView> createState() => _HistoryViewState();
}

class _HistoryViewState extends ConsumerState<HistoryView> {
  DateTime? _day;
  DateTime? _month;
  bool _open = true;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(tasbihProvider);
    ref.watch(tasbihDayProvider);
    final now = ref.watch(tasbihClockProvider)();
    final today = DateTime(now.year, now.month, now.day);
    final day = _day ?? today;
    final month = _month ?? DateTime(today.year, today.month);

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
                  TasbihStrings.history,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              // Balances the back button so the title stays centred.
              const SizedBox(width: 48),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          _Card(child: _streak(context, state, today)),
          const SizedBox(height: AppSpacing.sm),
          _Card(child: _dayCard(context, state, day, today)),
          const SizedBox(height: AppSpacing.sm),
          _Card(child: _monthCard(context, state, month, day, today)),
        ],
      ),
    );
  }

  Widget _streak(BuildContext context, TasbihState state, DateTime today) {
    final text = Theme.of(context).textTheme;
    final sunday = DateTime(
      today.year,
      today.month,
      today.day - today.weekday % 7,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            StarBadge(label: '${state.streak(today)}', size: 58),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(TasbihStrings.daysStreak, style: text.titleSmall),
                  Text(
                    state.totalOn(today) > 0
                        ? TasbihStrings.counted
                        : TasbihStrings.notCounted,
                    style: text.bodySmall,
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('${state.totalOn(today)}', style: text.titleLarge),
                Text(TasbihStrings.todayColumn, style: text.bodySmall),
              ],
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Text(TasbihStrings.thisWeek, style: text.bodySmall),
        const SizedBox(height: AppSpacing.sm),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var i = 0; i < 7; i++)
              _weekDot(
                context,
                state,
                DateTime(sunday.year, sunday.month, sunday.day + i),
                today,
              ),
          ],
        ),
      ],
    );
  }

  Widget _weekDot(
    BuildContext context,
    TasbihState state,
    DateTime d,
    DateTime today,
  ) {
    final text = Theme.of(context).textTheme;
    final done = state.totalOn(d) > 0;
    final isToday = d == today;
    return Column(
      children: [
        Text(TasbihStrings.weekdays[d.weekday - 1][0], style: text.bodySmall),
        const SizedBox(height: AppSpacing.xs),
        Container(
          width: 32,
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: done ? AppColors.mutedGold : AppColors.border,
            border: isToday
                ? Border.all(color: AppColors.darkGreen, width: 2)
                : null,
          ),
          child: done
              ? const Icon(Icons.check, size: 16, color: AppColors.darkGreen)
              : Text('${d.day}', style: text.bodySmall),
        ),
      ],
    );
  }

  Widget _dayCard(
    BuildContext context,
    TasbihState state,
    DateTime day,
    DateTime today,
  ) {
    final text = Theme.of(context).textTheme;
    final rows = [
      for (final d in tasbihDhikr)
        if (state.countOn(day, d.id) > 0) (d, state.countOn(day, d.id)),
    ]..sort((a, b) => b.$2.compareTo(a.$2));

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    day == today ? TasbihStrings.todayTitle : dayLabel(day),
                    style: text.titleSmall,
                  ),
                  Text(
                    hijriLabel(day),
                    style: text.bodySmall?.copyWith(color: AppColors.goldDeep),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('${state.totalOn(day)}', style: text.titleLarge),
                Text(TasbihStrings.total, style: text.bodySmall),
              ],
            ),
          ],
        ),
        if (rows.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.md),
            child: Text(TasbihStrings.nothing, style: text.bodySmall),
          ),
        for (final (dhikr, count) in rows) ...[
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Text(dhikr.name, style: text.titleSmall),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  dhikr.arabic,
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodySmall?.copyWith(color: AppColors.goldDeep),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              if (state.roundsOn(day, dhikr.id) >= 2) ...[
                Text(
                  '×${state.roundsOn(day, dhikr.id)}',
                  style: text.bodySmall,
                ),
                const SizedBox(width: AppSpacing.sm),
              ],
              Text('$count', style: text.titleSmall),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: count / rows.first.$2),
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOutCubic,
            builder: (context, v, _) => LinearProgressIndicator(
              value: v,
              minHeight: 5,
              borderRadius: BorderRadius.circular(3),
              backgroundColor: AppColors.border,
              color: AppColors.mutedGold,
            ),
          ),
        ],
      ],
    );
  }

  Widget _monthCard(
    BuildContext context,
    TasbihState state,
    DateTime month,
    DateTime selected,
    DateTime today,
  ) {
    final text = Theme.of(context).textTheme;
    final length = DateTime(month.year, month.month + 1, 0).day;
    final totals = [
      for (var i = 1; i <= length; i++)
        state.totalOn(DateTime(month.year, month.month, i)),
    ];
    final best = totals.fold<int>(0, (a, b) => b > a ? b : a);
    final current = month.year == today.year && month.month == today.month;
    final lead = month.weekday - 1;

    Widget stat(int value, String label) => Column(
      children: [
        Text('$value', style: text.titleSmall),
        Text(label, style: text.bodySmall),
      ],
    );

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '${TasbihStrings.months[month.month - 1]} ${month.year}',
                style: text.titleSmall,
              ),
            ),
            IconButton(
              tooltip: 'Previous month',
              icon: const Icon(Icons.chevron_left),
              onPressed: () => setState(
                () => _month = DateTime(month.year, month.month - 1),
              ),
            ),
            IconButton(
              tooltip: 'Next month',
              icon: const Icon(Icons.chevron_right),
              onPressed: current
                  ? null
                  : () => setState(
                      () => _month = DateTime(month.year, month.month + 1),
                    ),
            ),
            IconButton(
              tooltip: _open ? 'Hide calendar' : 'Show calendar',
              icon: Icon(_open ? Icons.expand_less : Icons.expand_more),
              onPressed: () => setState(() => _open = !_open),
            ),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            stat(totals.fold(0, (a, b) => a + b), TasbihStrings.thisMonth),
            stat(totals.where((t) => t > 0).length, TasbihStrings.activeDays),
            stat(best, TasbihStrings.bestDay),
          ],
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 250),
          alignment: Alignment.topCenter,
          child: !_open
              ? const SizedBox(width: double.infinity)
              : GridView.count(
                  crossAxisCount: 7,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  mainAxisSpacing: AppSpacing.xs,
                  crossAxisSpacing: AppSpacing.xs,
                  children: [
                    for (final d in TasbihStrings.weekdays)
                      Center(child: Text(d[0], style: text.bodySmall)),
                    for (var i = 0; i < lead; i++) const SizedBox(),
                    for (var i = 0; i < length; i++)
                      _dayCell(
                        context,
                        DateTime(month.year, month.month, i + 1),
                        totals[i],
                        best,
                        selected,
                        today,
                      ),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _dayCell(
    BuildContext context,
    DateTime d,
    int total,
    int best,
    DateTime selected,
    DateTime today,
  ) {
    final future = d.isAfter(today);
    return GestureDetector(
      onTap: future ? null : () => setState(() => _day = d),
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          color: total == 0
              ? AppColors.cream
              : AppColors.mutedGold.withValues(alpha: 0.3 + 0.7 * total / best),
          border: d == selected
              ? Border.all(color: AppColors.darkGreen, width: 2)
              : null,
        ),
        child: Text(
          '${d.day}',
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: future ? AppColors.border : AppColors.darkGrey),
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.md),
    decoration: BoxDecoration(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(AppRadius.md),
      border: Border.all(color: AppColors.border),
    ),
    child: child,
  );
}

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/tasbih_data.dart';
import '../domain/tasbih.dart';

/// The clock, replaced in tests.
final tasbihClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

/// Bumped when the date may have changed, so the screens read the clock again.
final tasbihDayProvider = NotifierProvider<TasbihDayNotifier, int>(
  TasbihDayNotifier.new,
);

class TasbihDayNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void refresh() => state++;
}

/// Counts, targets and settings of the tasbih. Kept on the phone for now; in
/// Phase 6 they move to the user's account.
final tasbihProvider = NotifierProvider<TasbihNotifier, TasbihState>(
  TasbihNotifier.new,
);

/// What the ring shows for the dhikr on screen.
RingValue ringValue(TasbihState s, DateTime now) {
  final dhikr = tasbihDhikr[s.selected];
  final total = s.countOn(now, dhikr.id);
  final guided = s.guided;
  if (guided == null || guided.day != dayKey(now)) {
    return RingValue(total, s.targetFor(dhikr));
  }
  final done = total - guided.base;
  return RingValue(done < 0 ? 0 : done, afterPrayerTargets[guided.index]);
}

class TasbihNotifier extends Notifier<TasbihState> {
  static const storageKey = 'tasbih_state';

  late final Future<void> _loaded;

  DateTime get _now => ref.read(tasbihClockProvider)();

  @override
  TasbihState build() {
    _loaded = _load();
    return const TasbihState();
  }

  /// Counts one. Returns true when this tap completed a round.
  Future<bool> count() async {
    await _loaded;
    if (!ref.mounted) return false;
    if (state.guided != null && state.guided!.day != dayKey(_now)) {
      state = state.copyWith(endGuided: true);
    }
    final dhikr = tasbihDhikr[state.selected];
    _add(dhikr.id, 1);
    final ring = ringValue(state, _now);
    final completed = ring.count > 0 && ring.count % ring.target == 0;
    final guided = state.guided;
    if (completed) _addRound(dhikr.id, 1);
    if (completed && guided != null) {
      final next = guided.index + 1;
      if (next < afterPrayerTargets.length) {
        _startStep(next);
      } else {
        state = state.copyWith(endGuided: true);
      }
    }
    await _save();
    return completed;
  }

  /// Takes back one count of the dhikr on screen.
  Future<void> undo() async {
    await _loaded;
    if (!ref.mounted) return;
    final ring = ringValue(state, _now);
    if (ring.count == 0) return;
    final id = tasbihDhikr[state.selected].id;
    if (ring.count % ring.target == 0) _addRound(id, -1);
    _add(id, -1);
    await _save();
  }

  /// Shows another dhikr. This leaves the "After prayer" run.
  Future<void> select(int index) async {
    if (index < 0 || index >= tasbihDhikr.length) return;
    await _loaded;
    if (!ref.mounted) return;
    if (index == state.selected && state.guided == null) return;
    state = state.copyWith(selected: index, endGuided: true);
    await _save();
  }

  Future<void> startAfterPrayer() async {
    await _loaded;
    if (!ref.mounted) return;
    // A second tap on the badge stops the run.
    if (state.guided != null) {
      state = state.copyWith(endGuided: true);
      return;
    }
    _startStep(0);
    await _save();
  }

  Future<void> setTarget(String id, int target) async {
    await _loaded;
    if (!ref.mounted) return;
    state = state.copyWith(
      targets: {...state.targets, id: target.clamp(1, 100000)},
    );
    await _save();
  }

  Future<void> setVibration(bool on) async {
    await _loaded;
    if (!ref.mounted) return;
    state = state.copyWith(vibration: on);
    await _save();
  }

  Future<void> resetToday() async {
    await _loaded;
    if (!ref.mounted) return;
    state = state.copyWith(
      days: {...state.days}..remove(dayKey(_now)),
      rounds: {...state.rounds}..remove(dayKey(_now)),
      endGuided: true,
    );
    await _save();
  }

  void _startStep(int index) {
    state = state.copyWith(
      selected: index,
      guided: GuidedStep(
        index,
        state.countOn(_now, tasbihDhikr[index].id),
        dayKey(_now),
      ),
    );
  }

  void _add(String id, int delta) =>
      state = state.copyWith(days: _bumped(state.days, id, delta));

  void _addRound(String id, int delta) =>
      state = state.copyWith(rounds: _bumped(state.rounds, id, delta));

  Map<String, Map<String, int>> _bumped(
    Map<String, Map<String, int>> map,
    String id,
    int delta,
  ) {
    final key = dayKey(_now);
    final day = {...?map[key]};
    final value = (day[id] ?? 0) + delta;
    if (value > 0) {
      day[id] = value;
    } else {
      day.remove(id);
    }
    return {...map, key: day};
  }

  Future<void> _save() async {
    final json = jsonEncode({
      'selected': state.selected,
      'days': state.days,
      'rounds': state.rounds,
      'targets': state.targets,
      'vibration': state.vibration,
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(storageKey, json);
    } catch (_) {
      // Saving to the phone failed. The counts stay until the app closes.
    }
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final text = prefs.getString(storageKey);
      if (text == null || !ref.mounted) return;
      final data = jsonDecode(text) as Map<String, dynamic>;
      final selected = data['selected'] as int? ?? 0;
      state = TasbihState(
        selected: selected.clamp(0, tasbihDhikr.length - 1),
        days: {
          for (final e in (data['days'] as Map<String, dynamic>).entries)
            e.key: Map<String, int>.from(e.value as Map),
        },
        rounds: {
          for (final e
              in ((data['rounds'] ?? {}) as Map<String, dynamic>).entries)
            e.key: Map<String, int>.from(e.value as Map),
        },
        targets: Map<String, int>.from(data['targets'] as Map),
        vibration: data['vibration'] as bool? ?? true,
      );
    } catch (_) {
      // Unreadable data: start from zero.
    }
  }
}

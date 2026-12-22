import 'dart:math' as math;

/// The animated background that belongs to a dhikr.
enum TasbihScene {
  hands,
  garden,
  lanterns,
  heart(dark: true),
  moon(dark: true),
  madinah;

  const TasbihScene({this.dark = false});

  /// Night scenes need light text on top.
  final bool dark;
}

/// How far a scene has come, from 0 to 1. The square root makes the first
/// counts change it visibly.
double sceneLevel(int count, int target) =>
    math.sqrt((count / target).clamp(0.0, 1.0));

class Dhikr {
  const Dhikr({
    required this.id,
    required this.name,
    required this.arabic,
    required this.translation,
    required this.defaultTarget,
    required this.scene,
  });

  final String id;
  final String name;
  final String arabic;
  final String translation;
  final int defaultTarget;
  final TasbihScene scene;
}

/// The "After prayer" run: which step it is on, and how much had already
/// been counted today when that step started.
class GuidedStep {
  const GuidedStep(this.index, this.base, this.day);

  /// The day the step started. A run does not carry over midnight.
  final String day;

  final int index;
  final int base;
}

/// 'yyyy-MM-dd', the key one day's counts are stored under.
String dayKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

class TasbihState {
  const TasbihState({
    this.selected = 0,
    this.days = const {},
    this.rounds = const {},
    this.targets = const {},
    this.vibration = true,
    this.guided,
  });

  /// Index of the dhikr on screen.
  final int selected;

  /// Day key → dhikr id → times counted.
  final Map<String, Map<String, int>> days;

  /// Day key → dhikr id → rounds completed, with the target of that time.
  final Map<String, Map<String, int>> rounds;

  /// Targets the user changed. Others use the dhikr's default.
  final Map<String, int> targets;
  final bool vibration;
  final GuidedStep? guided;

  int targetFor(Dhikr d) => targets[d.id] ?? d.defaultTarget;

  int countOn(DateTime day, String id) => days[dayKey(day)]?[id] ?? 0;

  int roundsOn(DateTime day, String id) => rounds[dayKey(day)]?[id] ?? 0;

  int totalOn(DateTime day) =>
      days[dayKey(day)]?.values.fold<int>(0, (a, b) => a + b) ?? 0;

  /// Days in a row with at least one count, ending today. A day that has not
  /// been counted yet does not break the streak until it is over.
  int streak(DateTime today) {
    // Noon avoids skipping a day where clocks change.
    var day = DateTime(today.year, today.month, today.day, 12);
    if (totalOn(day) == 0) day = DateTime(day.year, day.month, day.day - 1, 12);
    var count = 0;
    while (totalOn(day) > 0) {
      count++;
      day = DateTime(day.year, day.month, day.day - 1, 12);
    }
    return count;
  }

  TasbihState copyWith({
    int? selected,
    Map<String, Map<String, int>>? days,
    Map<String, Map<String, int>>? rounds,
    Map<String, int>? targets,
    bool? vibration,
    GuidedStep? guided,
    bool endGuided = false,
  }) => TasbihState(
    selected: selected ?? this.selected,
    days: days ?? this.days,
    rounds: rounds ?? this.rounds,
    targets: targets ?? this.targets,
    vibration: vibration ?? this.vibration,
    guided: endGuided ? null : guided ?? this.guided,
  );
}

/// What the ring shows.
class RingValue {
  const RingValue(this.count, this.target);

  final int count;
  final int target;

  int get round => count ~/ target + 1;

  /// How far the current round is, from 0 to 1.
  double get progress => (count % target) / target;
}

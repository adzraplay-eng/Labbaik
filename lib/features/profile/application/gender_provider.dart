import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum Gender {
  male('Laki-laki'),
  female('Perempuan');

  const Gender(this.label);

  final String label;
}

/// Whether to ask for the gender on first opening. Switched on in main.
final genderQuestionProvider = Provider<bool>((ref) => false);

typedef GenderAnswer = ({bool ready, Gender? gender, bool changed});

/// The answer, kept on the phone only. It decides whether the journal offers
/// "Sedang berhalangan". It can be changed once. `ready` is false until it
/// has been read.
final genderProvider = NotifierProvider<GenderNotifier, GenderAnswer>(
  GenderNotifier.new,
);

class GenderNotifier extends Notifier<GenderAnswer> {
  static const storageKey = 'user_gender';
  static const changedKey = 'user_gender_changed';

  @override
  GenderAnswer build() {
    unawaited(_load());
    return (ready: false, gender: null, changed: false);
  }

  Future<void> _load() async {
    Gender? gender;
    var changed = false;
    try {
      final prefs = await SharedPreferences.getInstance();
      gender = Gender.values.asNameMap()[prefs.getString(storageKey)];
      changed = prefs.getBool(changedKey) ?? false;
    } catch (_) {
      // Unreadable: stays unknown.
      return;
    }
    // A choice made while reading wins.
    if (ref.mounted && !state.ready) {
      state = (ready: true, gender: gender, changed: changed);
    }
  }

  /// The first answer, or the one change allowed after it.
  Future<void> choose(Gender gender) async {
    final isChange = state.gender != null;
    if (gender == state.gender || (isChange && state.changed)) return;
    state = (ready: true, gender: gender, changed: isChange);
    try {
      final prefs = await SharedPreferences.getInstance();
      if (isChange) await prefs.setBool(changedKey, true);
      await prefs.setString(storageKey, gender.name);
    } catch (_) {
      // Asked again next time.
    }
  }
}

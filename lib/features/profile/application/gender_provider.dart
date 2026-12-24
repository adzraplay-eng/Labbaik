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

/// The answer, kept on the phone only. It decides whether the journal offers
/// "Sedang berhalangan". `ready` is false until it has been read.
final genderProvider =
    NotifierProvider<GenderNotifier, ({bool ready, Gender? gender})>(
      GenderNotifier.new,
    );

class GenderNotifier extends Notifier<({bool ready, Gender? gender})> {
  static const storageKey = 'user_gender';

  @override
  ({bool ready, Gender? gender}) build() {
    unawaited(_load());
    return (ready: false, gender: null);
  }

  Future<void> _load() async {
    Gender? gender;
    try {
      final prefs = await SharedPreferences.getInstance();
      gender = Gender.values.asNameMap()[prefs.getString(storageKey)];
    } catch (_) {
      // Unreadable: stays unknown.
      return;
    }
    // A choice made while reading wins.
    if (ref.mounted && !state.ready) state = (ready: true, gender: gender);
  }

  Future<void> choose(Gender gender) async {
    state = (ready: true, gender: gender);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(storageKey, gender.name);
    } catch (_) {
      // Asked again next time.
    }
  }
}

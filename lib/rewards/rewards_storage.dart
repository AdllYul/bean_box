import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'rewards_state.dart';

/// Saves the rewards balance and stats to disk (survives restarts).
class RewardsStorage {
  static const String rewardsKey = 'rewards_json';

  final SharedPreferences _prefs;

  RewardsStorage(this._prefs);

  RewardsState load() {
    final jsonString = _prefs.getString(rewardsKey);
    if (jsonString == null || jsonString.isEmpty) return const RewardsState();
    try {
      return RewardsState.fromJson(
          jsonDecode(jsonString) as Map<String, dynamic>);
    } catch (_) {
      return const RewardsState();
    }
  }

  Future<void> save(RewardsState state) =>
      _prefs.setString(rewardsKey, jsonEncode(state.toJson()));
}

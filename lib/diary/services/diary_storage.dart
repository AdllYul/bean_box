import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/diary_entry.dart';

/// Diary metadata is stored like the LW11 notes:
/// `List<DiaryEntry>` -> toJson -> jsonEncode -> one String in SharedPreferences.
/// The photos themselves are files (see PhotoService.savePermanently).
class DiaryStorage {
  static const String entriesKey = 'diary_entries_json';

  final SharedPreferences _prefs;

  DiaryStorage(this._prefs);

  List<DiaryEntry> load() {
    final jsonString = _prefs.getString(entriesKey);
    if (jsonString == null || jsonString.isEmpty) return [];
    try {
      final decoded = jsonDecode(jsonString) as List<dynamic>;
      return decoded
          .map((item) => DiaryEntry.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return []; // corrupted data must not crash the app
    }
  }

  Future<void> save(List<DiaryEntry> entries) {
    final jsonString = jsonEncode(entries.map((e) => e.toJson()).toList());
    return _prefs.setString(entriesKey, jsonString);
  }
}

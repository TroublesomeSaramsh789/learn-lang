import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/flashcard.dart';

class FlashcardProgressRepository {
  FlashcardProgressRepository({SharedPreferencesAsync? preferences})
      : _preferences = preferences ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _preferences;

  String _storageKey(String languageId) => 'review_progress_v1_$languageId';

  Future<Map<String, FlashcardProgress>> load(String languageId) async {
    final raw = await _preferences.getString(_storageKey(languageId));
    if (raw == null || raw.isEmpty) return {};

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return {};
      final progress = <String, FlashcardProgress>{};
      for (final entry in decoded.entries) {
        try {
          progress[entry.key] = FlashcardProgress.fromJson(entry.value);
        } on FormatException {
          // Ignore one malformed review instead of losing the entire deck.
        }
      }
      return progress;
    } on FormatException {
      return {};
    }
  }

  Future<void> save(
    String languageId,
    Map<String, FlashcardProgress> progress,
  ) async {
    final encoded = {
      for (final entry in progress.entries) entry.key: entry.value.toJson(),
    };
    await _preferences.setString(_storageKey(languageId), jsonEncode(encoded));
  }
}

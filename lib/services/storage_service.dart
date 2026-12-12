import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/player_progress.dart';

class StorageService {
  StorageService(this._prefs);

  static const String _progressKey = 'braintwist_player_progress_v1';

  final SharedPreferences _prefs;

  static Future<StorageService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService(prefs);
  }

  PlayerProgress loadProgress() {
    final raw = _prefs.getString(_progressKey);
    if (raw == null || raw.isEmpty) {
      return const PlayerProgress();
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return PlayerProgress.fromJson(decoded);
      }
    } catch (_) {
      // Fallback cleanly to default progress if stored JSON is malformed.
    }
    return const PlayerProgress();
  }

  Future<void> saveProgress(PlayerProgress progress) async {
    final encoded = jsonEncode(progress.toJson());
    await _prefs.setString(_progressKey, encoded);
  }

  Future<void> clearAll() async {
    await _prefs.remove(_progressKey);
  }
}

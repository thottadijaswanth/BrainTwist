import 'package:flutter/services.dart';

class FeedbackService {
  FeedbackService._();

  static Future<void> tap({
    required bool sound,
    required bool haptics,
  }) async {
    if (haptics) {
      try {
        await HapticFeedback.selectionClick();
      } catch (_) {}
    }
    if (sound) {
      try {
        await SystemSound.play(SystemSoundType.click);
      } catch (_) {}
    }
  }

  static Future<void> success({
    required bool sound,
    required bool haptics,
  }) async {
    if (haptics) {
      try {
        await HapticFeedback.mediumImpact();
      } catch (_) {}
    }
    if (sound) {
      try {
        await SystemSound.play(SystemSoundType.click);
      } catch (_) {}
    }
  }

  static Future<void> error({
    required bool haptics,
  }) async {
    if (haptics) {
      try {
        await HapticFeedback.lightImpact();
      } catch (_) {}
    }
  }
}

import '../core/constants/app_constants.dart';
import '../core/utilities/date_utils.dart';
import '../models/player_progress.dart';
import '../models/question.dart';

enum HintRequestStatus {
  revealed,
  alreadyRevealed,
  exhausted,
}

class HintRequestOutcome {
  const HintRequestOutcome({
    required this.status,
    required this.updatedProgress,
    required this.revealedLevel,
    this.hintText,
    this.message,
  });

  final HintRequestStatus status;
  final PlayerProgress updatedProgress;
  final int revealedLevel;
  final String? hintText;
  final String? message;
}

class HintManager {
  HintManager._();

  /// Normalizes hint counters to the supplied local calendar date.
  static PlayerProgress syncForDate(
    PlayerProgress progress, {
    DateTime? now,
  }) {
    final todayKey = BrainDateUtils.localDateKey(now ?? DateTime.now());
    if (progress.hintDateKey == todayKey) {
      final clamped =
          progress.hintsUsedToday.clamp(0, AppConstants.maxDailyHints);
      if (clamped == progress.hintsUsedToday) return progress;
      return progress.copyWith(hintsUsedToday: clamped);
    }
    return progress.copyWith(
      hintDateKey: todayKey,
      hintsUsedToday: 0,
    );
  }

  static int remainingHints(PlayerProgress progress, {DateTime? now}) {
    final synced = syncForDate(progress, now: now);
    return (AppConstants.maxDailyHints - synced.hintsUsedToday)
        .clamp(0, AppConstants.maxDailyHints);
  }

  static int revealedLevelFor(PlayerProgress progress, String questionId) {
    return (progress.revealedHints[questionId] ?? 0).clamp(0, 2);
  }

  static HintRequestOutcome requestNextHint(
    PlayerProgress progress,
    Question question, {
    DateTime? now,
  }) {
    final synced = syncForDate(progress, now: now);
    final currentRevealed = revealedLevelFor(synced, question.id);
    if (currentRevealed >= 2) {
      return HintRequestOutcome(
        status: HintRequestStatus.alreadyRevealed,
        updatedProgress: synced,
        revealedLevel: 2,
        hintText: question.hint2,
        message: 'Both hints for this puzzle are already revealed.',
      );
    }

    final remaining = remainingHints(synced, now: now);
    if (remaining <= 0) {
      return HintRequestOutcome(
        status: HintRequestStatus.exhausted,
        updatedProgress: synced,
        revealedLevel: currentRevealed,
        message:
            "You've used all ${AppConstants.maxDailyHints} hints for today. Your next ${AppConstants.maxDailyHints} hints will be available tomorrow.",
      );
    }

    final nextLevel = currentRevealed + 1;
    final updatedRevealed = Map<String, int>.from(synced.revealedHints)
      ..[question.id] = nextLevel;
    final updatedProgress = synced.copyWith(
      hintsUsedToday:
          (synced.hintsUsedToday + 1).clamp(0, AppConstants.maxDailyHints),
      revealedHints: updatedRevealed,
    );

    return HintRequestOutcome(
      status: HintRequestStatus.revealed,
      updatedProgress: updatedProgress,
      revealedLevel: nextLevel,
      hintText: question.hintAt(nextLevel),
    );
  }
}

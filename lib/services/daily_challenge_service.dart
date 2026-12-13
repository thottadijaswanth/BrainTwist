import 'dart:math';

import '../core/constants/app_constants.dart';
import '../core/utilities/date_utils.dart';
import '../engines/question_manager.dart';
import '../engines/visual_puzzle_engine.dart';
import '../models/daily_challenge.dart';
import '../models/player_progress.dart';

class DailyChallengeService {
  DailyChallengeService._();

  /// Ensures today's Daily Challenge state and questions exist and updates streak status.
  static PlayerProgress syncForDate(
    PlayerProgress progress, {
    DateTime? now,
  }) {
    final currentNow = now ?? DateTime.now();
    final todayKey = BrainDateUtils.localDateKey(currentNow);
    final refreshedStreak = _computeActiveStreak(
      progress.completedDailyDates,
      progress.currentDailyStreak,
      todayKey,
    );

    final existing = progress.dailyChallenge;
    if (existing != null &&
        existing.dateKey == todayKey &&
        existing.version == AppConstants.questionBankVersion &&
        progress.dailyQuestions.length == AppConstants.dailyQuestionCount) {
      return progress.copyWith(
        dailyQuestions: progress.dailyQuestions
            .map(VisualPuzzleEngine.ensureVisual)
            .toList(),
        currentDailyStreak: refreshedStreak == progress.currentDailyStreak
            ? null
            : refreshedStreak,
      );
    }

    final questions = QuestionManager.getDailyChallengeQuestions(todayKey);
    final newState = DailyChallengeState(
      dateKey: todayKey,
      version: AppConstants.questionBankVersion,
      questionIds: questions.map((q) => q.id).toList(),
      completedIndices: const [],
      firstTryIndices: const [],
      startedAtMillis: currentNow.millisecondsSinceEpoch,
    );

    return progress.copyWith(
      dailyChallenge: newState,
      dailyQuestions: questions,
      currentDailyStreak: refreshedStreak,
    );
  }

  static int _computeActiveStreak(
    List<String> completedDates,
    int storedStreak,
    String todayKey,
  ) {
    if (completedDates.isEmpty) return 0;
    final sorted = List<String>.from(completedDates)..sort();
    final lastCompleted = sorted.last;
    if (lastCompleted == todayKey ||
        BrainDateUtils.isNextCalendarDay(lastCompleted, todayKey)) {
      return storedStreak > 0 ? storedStreak : _recalculateStreak(sorted);
    }
    return 0;
  }

  static int _recalculateStreak(List<String> sortedUniqueDates) {
    if (sortedUniqueDates.isEmpty) return 0;
    var streak = 1;
    for (var i = sortedUniqueDates.length - 1; i > 0; i--) {
      if (BrainDateUtils.isNextCalendarDay(
        sortedUniqueDates[i - 1],
        sortedUniqueDates[i],
      )) {
        streak++;
      } else {
        break;
      }
    }
    return streak;
  }

  static PlayerProgress markQuestionSolved(
    PlayerProgress progress,
    int questionIndex, {
    required bool wasFirstTry,
    DateTime? now,
  }) {
    final currentNow = now ?? DateTime.now();
    final synced = syncForDate(progress, now: currentNow);
    final state = synced.dailyChallenge!;
    if (questionIndex < 0 || questionIndex >= state.questionIds.length) {
      return synced;
    }

    final updatedCompleted = List<int>.from(state.completedIndices);
    if (!updatedCompleted.contains(questionIndex)) {
      updatedCompleted.add(questionIndex);
      updatedCompleted.sort();
    }

    final updatedFirstTry = List<int>.from(state.firstTryIndices);
    if (wasFirstTry && !updatedFirstTry.contains(questionIndex)) {
      updatedFirstTry.add(questionIndex);
      updatedFirstTry.sort();
    }

    final isNowComplete = updatedCompleted.length >= state.questionIds.length;
    final updatedState = state.copyWith(
      completedIndices: updatedCompleted,
      firstTryIndices: updatedFirstTry,
      completedAtMillis: isNowComplete
          ? (state.completedAtMillis ?? currentNow.millisecondsSinceEpoch)
          : null,
    );

    if (!isNowComplete) {
      return synced.copyWith(dailyChallenge: updatedState);
    }

    final dates = Set<String>.from(synced.completedDailyDates);
    final alreadyCountedToday = dates.contains(state.dateKey);
    dates.add(state.dateKey);
    final sortedDates = dates.toList()..sort();

    var newStreak = synced.currentDailyStreak;
    if (!alreadyCountedToday) {
      newStreak = _recalculateStreak(sortedDates);
    } else if (newStreak == 0) {
      newStreak = _recalculateStreak(sortedDates);
    }
    final newLongest = max(synced.longestDailyStreak, newStreak);

    return synced.copyWith(
      dailyChallenge: updatedState,
      completedDailyDates: sortedDates,
      currentDailyStreak: newStreak,
      longestDailyStreak: newLongest,
    );
  }
}

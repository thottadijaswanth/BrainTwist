import 'dart:math';

import 'package:flutter/foundation.dart';

import '../core/constants/app_constants.dart';
import '../engines/answer_validator.dart';
import '../engines/difficulty_manager.dart';
import '../engines/hint_manager.dart';
import '../engines/question_manager.dart';
import '../engines/visual_interaction_engine.dart';
import '../engines/visual_puzzle_engine.dart';
import '../models/achievement.dart';
import '../models/player_progress.dart';
import '../models/question.dart';
import 'daily_challenge_service.dart';
import 'storage_service.dart';

enum PlayMode { main, category, daily }

class SubmissionResult {
  const SubmissionResult({
    required this.validation,
    required this.newlyUnlockedAchievements,
    required this.wasFirstTry,
  });

  final AnswerValidationResult validation;
  final List<AchievementDefinition> newlyUnlockedAchievements;
  final bool wasFirstTry;
}

class ProgressService extends ChangeNotifier {
  ProgressService(this._storage, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now {
    _progress = _storage.loadProgress();
    _syncDateBoundState();
  }

  final StorageService _storage;
  final DateTime Function() _clock;
  late PlayerProgress _progress;

  // Per-session wrong attempt counters keyed by question ID for first-try accuracy
  final Map<String, int> _sessionWrongAttempts = {};

  PlayerProgress get progress => _progress;

  int get remainingHints =>
      HintManager.remainingHints(_progress, now: _clock());

  int revealedHintsFor(String questionId) =>
      HintManager.revealedLevelFor(_progress, questionId);

  DifficultyStage get currentMainDifficulty =>
      DifficultyManager.stageForMainLevel(_progress.currentLevel);

  void _syncDateBoundState() {
    final now = _clock();
    var next = HintManager.syncForDate(_progress, now: now);
    next = DailyChallengeService.syncForDate(next, now: now);
    _progress = next;
  }

  Future<void> refreshDateBoundState() async {
    final before = _progress;
    _syncDateBoundState();
    if (before.hintDateKey != _progress.hintDateKey ||
        before.dailyChallenge?.dateKey != _progress.dailyChallenge?.dateKey ||
        before.currentDailyStreak != _progress.currentDailyStreak) {
      await _storage.saveProgress(_progress);
      notifyListeners();
    }
  }

  /// Returns the current active unanswered Main question, creating it deterministically if absent.
  Future<Question> ensureMainQuestion() async {
    _syncDateBoundState();
    if (_progress.activeMainQuestion != null) {
      return VisualPuzzleEngine.sanitize(_progress.activeMainQuestion!);
    }

    final completedCurated = <String>[
      ..._progress.progressFor(PuzzleCategory.trickyQuestions).completedCuratedIds,
      ..._progress.progressFor(PuzzleCategory.lateralThinking).completedCuratedIds,
    ];

    final question = VisualPuzzleEngine.sanitize(
      QuestionManager.getForMainLevel(
        level: _progress.currentLevel,
        recentQuestionIds: _progress.recentQuestionIds,
        completedCuratedIds: completedCurated,
      ),
    );

    _progress = _progress.copyWith(
      activeMainQuestion: question,
      activeQuestionWrongAttempts: 0,
    );
    await _storage.saveProgress(_progress);
    notifyListeners();
    return question;
  }

  /// Returns the active unanswered question for [category], creating it deterministically if absent.
  Future<Question> ensureCategoryQuestion(PuzzleCategory category) async {
    _syncDateBoundState();
    final catProg = _progress.progressFor(category);
    if (catProg.activeQuestion != null) {
      return VisualPuzzleEngine.sanitize(catProg.activeQuestion!);
    }

    final question = VisualPuzzleEngine.sanitize(
      QuestionManager.getForCategoryLevel(
        category: category,
        categoryLevel: catProg.categoryLevel,
        recentQuestionIds: _progress.recentQuestionIds,
        completedCuratedIds: catProg.completedCuratedIds,
      ),
    );

    final updatedMap =
        Map<PuzzleCategory, CategoryProgress>.from(_progress.categoryProgress)
          ..[category] = catProg.copyWith(activeQuestion: question);

    _progress = _progress.copyWith(categoryProgress: updatedMap);
    await _storage.saveProgress(_progress);
    notifyListeners();
    return question;
  }

  /// Ensures today's Daily Challenge is initialized and returns its 4 questions.
  Future<List<Question>> ensureDailyChallenge() async {
    final beforeDate = _progress.dailyChallenge?.dateKey;
    _syncDateBoundState();
    if (beforeDate != _progress.dailyChallenge?.dateKey) {
      await _storage.saveProgress(_progress);
      notifyListeners();
    }
    return _progress.dailyQuestions;
  }

  Future<HintRequestOutcome> requestHint(Question question) async {
    final outcome =
        HintManager.requestNextHint(_progress, question, now: _clock());
    _progress = outcome.updatedProgress;
    if (outcome.status == HintRequestStatus.revealed) {
      await _storage.saveProgress(_progress);
      notifyListeners();
    }
    return outcome;
  }

  Future<SubmissionResult> submitAnswer({
    required PlayMode mode,
    required Question question,
    required String rawInput,
    int? dailyIndex,
  }) async {
    _syncDateBoundState();
    final validation = AnswerValidator.validate(question, rawInput);
    return _recordSubmission(
      mode: mode,
      question: question,
      validation: validation,
      dailyIndex: dailyIndex,
    );
  }

  Future<SubmissionResult> submitInteractiveAnswer({
    required PlayMode mode,
    required Question question,
    required InteractiveAnswerState state,
    int? dailyIndex,
  }) async {
    _syncDateBoundState();
    final interaction = question.interaction;
    if (interaction == null) {
      return SubmissionResult(
        validation: AnswerValidator.validate(question, ''),
        newlyUnlockedAchievements: const [],
        wasFirstTry: false,
      );
    }
    final validation = VisualInteractionEngine.validate(interaction, state);
    return _recordSubmission(
      mode: mode,
      question: question,
      validation: validation,
      dailyIndex: dailyIndex,
    );
  }

  Future<SubmissionResult> _recordSubmission({
    required PlayMode mode,
    required Question question,
    required AnswerValidationResult validation,
    int? dailyIndex,
  }) async {
    if (validation.isEmpty) {
      return SubmissionResult(
        validation: validation,
        newlyUnlockedAchievements: const [],
        wasFirstTry: false,
      );
    }

    final cat = question.category;
    final diff = question.difficulty;
    final catProg = _progress.progressFor(cat);
    final diffStat = _progress.statsForDifficulty(diff);

    if (!validation.isCorrect) {
      _sessionWrongAttempts[question.id] =
          (_sessionWrongAttempts[question.id] ?? 0) + 1;

      final updatedCatMap =
          Map<PuzzleCategory, CategoryProgress>.from(_progress.categoryProgress)
            ..[cat] = catProg.copyWith(totalAttempts: catProg.totalAttempts + 1);
      final updatedDiffMap =
          Map<DifficultyStage, DifficultyStats>.from(_progress.difficultyStats)
            ..[diff] = diffStat.copyWith(totalAttempts: diffStat.totalAttempts + 1);

      _progress = _progress.copyWith(
        totalAttempts: _progress.totalAttempts + 1,
        consecutiveFirstTryCorrect: 0,
        categoryProgress: updatedCatMap,
        difficultyStats: updatedDiffMap,
        activeQuestionWrongAttempts:
            mode == PlayMode.main ? _progress.activeQuestionWrongAttempts + 1 : null,
      );
      await _storage.saveProgress(_progress);
      notifyListeners();

      return SubmissionResult(
        validation: validation,
        newlyUnlockedAchievements: const [],
        wasFirstTry: false,
      );
    }

    // Correct answer!
    final wrongCount = mode == PlayMode.main
        ? max(_progress.activeQuestionWrongAttempts,
            _sessionWrongAttempts[question.id] ?? 0)
        : (_sessionWrongAttempts[question.id] ?? 0);
    final wasFirstTry = wrongCount == 0;
    _sessionWrongAttempts.remove(question.id);

    final updatedCuratedIds = List<String>.from(catProg.completedCuratedIds);
    if (question.source == QuestionSource.curated &&
        !updatedCuratedIds.contains(question.id)) {
      updatedCuratedIds.add(question.id);
    }

    final updatedCatProgress = catProg.copyWith(
      categoryLevel: mode == PlayMode.category
          ? catProg.categoryLevel + 1
          : catProg.categoryLevel,
      completedCount: catProg.completedCount + 1,
      firstTryCount: catProg.firstTryCount + (wasFirstTry ? 1 : 0),
      totalAttempts: catProg.totalAttempts + 1,
      clearActiveQuestion: mode == PlayMode.category,
      completedCuratedIds: updatedCuratedIds,
    );

    final updatedCatMap =
        Map<PuzzleCategory, CategoryProgress>.from(_progress.categoryProgress)
          ..[cat] = updatedCatProgress;

    final updatedDiffMap =
        Map<DifficultyStage, DifficultyStats>.from(_progress.difficultyStats)
          ..[diff] = diffStat.copyWith(
            completedCount: diffStat.completedCount + 1,
            firstTryCount: diffStat.firstTryCount + (wasFirstTry ? 1 : 0),
            totalAttempts: diffStat.totalAttempts + 1,
          );

    final updatedRecent = List<String>.from(_progress.recentQuestionIds)
      ..remove(question.id)
      ..add(question.id);
    if (updatedRecent.length > AppConstants.recentHistoryWindow) {
      updatedRecent.removeRange(
        0,
        updatedRecent.length - AppConstants.recentHistoryWindow,
      );
    }

    final nextMainLevel =
        mode == PlayMode.main ? _progress.currentLevel + 1 : _progress.currentLevel;
    final nextHighest = max(_progress.highestLevelReached, nextMainLevel);

    _progress = _progress.copyWith(
      currentLevel: nextMainLevel,
      highestLevelReached: nextHighest,
      clearActiveMainQuestion: mode == PlayMode.main,
      activeQuestionWrongAttempts:
          mode == PlayMode.main ? 0 : _progress.activeQuestionWrongAttempts,
      totalCompleted: _progress.totalCompleted + 1,
      totalFirstTryCorrect:
          _progress.totalFirstTryCorrect + (wasFirstTry ? 1 : 0),
      totalAttempts: _progress.totalAttempts + 1,
      consecutiveFirstTryCorrect: wasFirstTry
          ? _progress.consecutiveFirstTryCorrect + 1
          : 0,
      categoryProgress: updatedCatMap,
      difficultyStats: updatedDiffMap,
      recentQuestionIds: updatedRecent,
    );

    if (mode == PlayMode.daily && dailyIndex != null) {
      _progress = DailyChallengeService.markQuestionSolved(
        _progress,
        dailyIndex,
        wasFirstTry: wasFirstTry,
        now: _clock(),
      );
    }

    final unlocked = _evaluateAchievements();
    await _storage.saveProgress(_progress);
    notifyListeners();

    return SubmissionResult(
      validation: validation,
      newlyUnlockedAchievements: unlocked,
      wasFirstTry: wasFirstTry,
    );
  }

  List<AchievementDefinition> _evaluateAchievements() {
    final nowMs = _clock().millisecondsSinceEpoch;
    final unlockedMap = Map<String, int>.from(_progress.unlockedAchievements);
    final newlyUnlocked = <AchievementDefinition>[];

    void check(AchievementId id, bool condition) {
      if (!condition || unlockedMap.containsKey(id.key)) return;
      unlockedMap[id.key] = nowMs;
      newlyUnlocked.add(AchievementDefinition.byId(id));
    }

    check(AchievementId.firstSteps, _progress.totalCompleted >= 1);
    check(AchievementId.gettingStarted, _progress.totalCompleted >= 10);
    check(AchievementId.thinker, _progress.totalCompleted >= 50);
    check(AchievementId.brainMaster, _progress.totalCompleted >= 100);
    check(
      AchievementId.perfectLogic,
      _progress.consecutiveFirstTryCorrect >= 10,
    );
    check(
      AchievementId.dailyDedication,
      _progress.completedDailyDates.length >= 7,
    );

    final exploredAll = PuzzleCategory.values.every(
      (cat) => _progress.progressFor(cat).completedCount >= 1,
    );
    check(AchievementId.categoryExplorer, exploredAll);

    final reachedMaster =
        DifficultyManager.stageForMainLevel(_progress.highestLevelReached) ==
                DifficultyStage.master ||
            PuzzleCategory.values.any((cat) =>
                DifficultyManager.stageForCategoryLevel(
                  _progress.progressFor(cat).categoryLevel,
                ) ==
                DifficultyStage.master) ||
            _progress.statsForDifficulty(DifficultyStage.master).completedCount >=
                1;
    check(AchievementId.mastermind, reachedMaster);

    if (newlyUnlocked.isNotEmpty) {
      _progress = _progress.copyWith(unlockedAchievements: unlockedMap);
    }
    return newlyUnlocked;
  }

  Future<void> setSoundEnabled(bool enabled) async {
    _progress = _progress.copyWith(soundEnabled: enabled);
    await _storage.saveProgress(_progress);
    notifyListeners();
  }

  Future<void> setHapticsEnabled(bool enabled) async {
    _progress = _progress.copyWith(hapticsEnabled: enabled);
    await _storage.saveProgress(_progress);
    notifyListeners();
  }

  Future<void> setThemePreference(AppThemePreference preference) async {
    _progress = _progress.copyWith(themePreference: preference);
    await _storage.saveProgress(_progress);
    notifyListeners();
  }

  /// Permanently resets gameplay progress, stats, streaks, and achievements.
  /// Preserves daily hint usage for today so resetting cannot bypass the 5-hints/day cap.
  Future<void> resetProgress() async {
    final syncedHints = HintManager.syncForDate(_progress, now: _clock());
    _sessionWrongAttempts.clear();
    _progress = PlayerProgress(
      hintDateKey: syncedHints.hintDateKey,
      hintsUsedToday: syncedHints.hintsUsedToday,
      soundEnabled: _progress.soundEnabled,
      hapticsEnabled: _progress.hapticsEnabled,
      themePreference: _progress.themePreference,
    );
    _syncDateBoundState();
    await _storage.saveProgress(_progress);
    notifyListeners();
  }
}

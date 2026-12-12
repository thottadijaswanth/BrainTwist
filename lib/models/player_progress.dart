import 'daily_challenge.dart';
import 'question.dart';

enum AppThemePreference {
  system,
  light,
  dark;

  String get displayName {
    switch (this) {
      case AppThemePreference.system:
        return 'System Default';
      case AppThemePreference.light:
        return 'Warm Paper (Light)';
      case AppThemePreference.dark:
        return 'Charcoal (Dark)';
    }
  }

  static AppThemePreference fromKey(String? key) {
    return AppThemePreference.values.firstWhere(
      (e) => e.name == key,
      orElse: () => AppThemePreference.system,
    );
  }
}

class CategoryProgress {
  const CategoryProgress({
    this.categoryLevel = 1,
    this.completedCount = 0,
    this.firstTryCount = 0,
    this.totalAttempts = 0,
    this.activeQuestion,
    this.completedCuratedIds = const [],
  });

  final int categoryLevel;
  final int completedCount;
  final int firstTryCount;
  final int totalAttempts;
  final Question? activeQuestion;
  final List<String> completedCuratedIds;

  double get accuracyPercent {
    if (totalAttempts <= 0) return 0;
    return (completedCount / totalAttempts * 100).clamp(0, 100);
  }

  CategoryProgress copyWith({
    int? categoryLevel,
    int? completedCount,
    int? firstTryCount,
    int? totalAttempts,
    Question? activeQuestion,
    bool clearActiveQuestion = false,
    List<String>? completedCuratedIds,
  }) {
    return CategoryProgress(
      categoryLevel: categoryLevel ?? this.categoryLevel,
      completedCount: completedCount ?? this.completedCount,
      firstTryCount: firstTryCount ?? this.firstTryCount,
      totalAttempts: totalAttempts ?? this.totalAttempts,
      activeQuestion:
          clearActiveQuestion ? null : (activeQuestion ?? this.activeQuestion),
      completedCuratedIds: completedCuratedIds ?? this.completedCuratedIds,
    );
  }

  Map<String, dynamic> toJson() => {
        'categoryLevel': categoryLevel,
        'completedCount': completedCount,
        'firstTryCount': firstTryCount,
        'totalAttempts': totalAttempts,
        if (activeQuestion != null) 'activeQuestion': activeQuestion!.toJson(),
        'completedCuratedIds': completedCuratedIds,
      };

  factory CategoryProgress.fromJson(Map<String, dynamic> json) {
    return CategoryProgress(
      categoryLevel: (json['categoryLevel'] as num?)?.toInt() ?? 1,
      completedCount: (json['completedCount'] as num?)?.toInt() ?? 0,
      firstTryCount: (json['firstTryCount'] as num?)?.toInt() ?? 0,
      totalAttempts: (json['totalAttempts'] as num?)?.toInt() ?? 0,
      activeQuestion: json['activeQuestion'] is Map<String, dynamic>
          ? Question.fromJson(json['activeQuestion'] as Map<String, dynamic>)
          : null,
      completedCuratedIds: (json['completedCuratedIds'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
    );
  }
}

class DifficultyStats {
  const DifficultyStats({
    this.completedCount = 0,
    this.firstTryCount = 0,
    this.totalAttempts = 0,
  });

  final int completedCount;
  final int firstTryCount;
  final int totalAttempts;

  double get accuracyPercent {
    if (totalAttempts <= 0) return 0;
    return (completedCount / totalAttempts * 100).clamp(0, 100);
  }

  DifficultyStats copyWith({
    int? completedCount,
    int? firstTryCount,
    int? totalAttempts,
  }) {
    return DifficultyStats(
      completedCount: completedCount ?? this.completedCount,
      firstTryCount: firstTryCount ?? this.firstTryCount,
      totalAttempts: totalAttempts ?? this.totalAttempts,
    );
  }

  Map<String, dynamic> toJson() => {
        'completedCount': completedCount,
        'firstTryCount': firstTryCount,
        'totalAttempts': totalAttempts,
      };

  factory DifficultyStats.fromJson(Map<String, dynamic> json) {
    return DifficultyStats(
      completedCount: (json['completedCount'] as num?)?.toInt() ?? 0,
      firstTryCount: (json['firstTryCount'] as num?)?.toInt() ?? 0,
      totalAttempts: (json['totalAttempts'] as num?)?.toInt() ?? 0,
    );
  }
}

class PlayerProgress {
  const PlayerProgress({
    this.currentLevel = 1,
    this.highestLevelReached = 1,
    this.activeMainQuestion,
    this.totalCompleted = 0,
    this.totalFirstTryCorrect = 0,
    this.totalAttempts = 0,
    this.consecutiveFirstTryCorrect = 0,
    this.categoryProgress = const {},
    this.difficultyStats = const {},
    this.recentQuestionIds = const [],
    this.revealedHints = const {},
    this.hintDateKey = '',
    this.hintsUsedToday = 0,
    this.dailyChallenge,
    this.dailyQuestions = const [],
    this.completedDailyDates = const [],
    this.currentDailyStreak = 0,
    this.longestDailyStreak = 0,
    this.unlockedAchievements = const {},
    this.soundEnabled = true,
    this.hapticsEnabled = true,
    this.themePreference = AppThemePreference.system,
    this.activeQuestionWrongAttempts = 0,
  });

  final int currentLevel;
  final int highestLevelReached;
  final Question? activeMainQuestion;
  final int totalCompleted;
  final int totalFirstTryCorrect;
  final int totalAttempts;
  final int consecutiveFirstTryCorrect;
  final Map<PuzzleCategory, CategoryProgress> categoryProgress;
  final Map<DifficultyStage, DifficultyStats> difficultyStats;
  final List<String> recentQuestionIds;
  final Map<String, int> revealedHints;
  final String hintDateKey;
  final int hintsUsedToday;
  final DailyChallengeState? dailyChallenge;
  final List<Question> dailyQuestions;
  final List<String> completedDailyDates;
  final int currentDailyStreak;
  final int longestDailyStreak;
  final Map<String, int> unlockedAchievements;
  final bool soundEnabled;
  final bool hapticsEnabled;
  final AppThemePreference themePreference;
  final int activeQuestionWrongAttempts;

  double get accuracyPercent {
    if (totalAttempts <= 0) return 0;
    return (totalCompleted / totalAttempts * 100).clamp(0, 100);
  }

  CategoryProgress progressFor(PuzzleCategory category) =>
      categoryProgress[category] ?? const CategoryProgress();

  DifficultyStats statsForDifficulty(DifficultyStage stage) =>
      difficultyStats[stage] ?? const DifficultyStats();

  PlayerProgress copyWith({
    int? currentLevel,
    int? highestLevelReached,
    Question? activeMainQuestion,
    bool clearActiveMainQuestion = false,
    int? totalCompleted,
    int? totalFirstTryCorrect,
    int? totalAttempts,
    int? consecutiveFirstTryCorrect,
    Map<PuzzleCategory, CategoryProgress>? categoryProgress,
    Map<DifficultyStage, DifficultyStats>? difficultyStats,
    List<String>? recentQuestionIds,
    Map<String, int>? revealedHints,
    String? hintDateKey,
    int? hintsUsedToday,
    DailyChallengeState? dailyChallenge,
    bool clearDailyChallenge = false,
    List<Question>? dailyQuestions,
    List<String>? completedDailyDates,
    int? currentDailyStreak,
    int? longestDailyStreak,
    Map<String, int>? unlockedAchievements,
    bool? soundEnabled,
    bool? hapticsEnabled,
    AppThemePreference? themePreference,
    int? activeQuestionWrongAttempts,
  }) {
    return PlayerProgress(
      currentLevel: currentLevel ?? this.currentLevel,
      highestLevelReached: highestLevelReached ?? this.highestLevelReached,
      activeMainQuestion: clearActiveMainQuestion
          ? null
          : (activeMainQuestion ?? this.activeMainQuestion),
      totalCompleted: totalCompleted ?? this.totalCompleted,
      totalFirstTryCorrect: totalFirstTryCorrect ?? this.totalFirstTryCorrect,
      totalAttempts: totalAttempts ?? this.totalAttempts,
      consecutiveFirstTryCorrect:
          consecutiveFirstTryCorrect ?? this.consecutiveFirstTryCorrect,
      categoryProgress: categoryProgress ?? this.categoryProgress,
      difficultyStats: difficultyStats ?? this.difficultyStats,
      recentQuestionIds: recentQuestionIds ?? this.recentQuestionIds,
      revealedHints: revealedHints ?? this.revealedHints,
      hintDateKey: hintDateKey ?? this.hintDateKey,
      hintsUsedToday: hintsUsedToday ?? this.hintsUsedToday,
      dailyChallenge: clearDailyChallenge
          ? null
          : (dailyChallenge ?? this.dailyChallenge),
      dailyQuestions: dailyQuestions ?? this.dailyQuestions,
      completedDailyDates: completedDailyDates ?? this.completedDailyDates,
      currentDailyStreak: currentDailyStreak ?? this.currentDailyStreak,
      longestDailyStreak: longestDailyStreak ?? this.longestDailyStreak,
      unlockedAchievements: unlockedAchievements ?? this.unlockedAchievements,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      themePreference: themePreference ?? this.themePreference,
      activeQuestionWrongAttempts:
          activeQuestionWrongAttempts ?? this.activeQuestionWrongAttempts,
    );
  }

  Map<String, dynamic> toJson() => {
        'currentLevel': currentLevel,
        'highestLevelReached': highestLevelReached,
        if (activeMainQuestion != null)
          'activeMainQuestion': activeMainQuestion!.toJson(),
        'totalCompleted': totalCompleted,
        'totalFirstTryCorrect': totalFirstTryCorrect,
        'totalAttempts': totalAttempts,
        'consecutiveFirstTryCorrect': consecutiveFirstTryCorrect,
        'categoryProgress': {
          for (final entry in categoryProgress.entries)
            entry.key.name: entry.value.toJson(),
        },
        'difficultyStats': {
          for (final entry in difficultyStats.entries)
            entry.key.name: entry.value.toJson(),
        },
        'recentQuestionIds': recentQuestionIds,
        'revealedHints': revealedHints,
        'hintDateKey': hintDateKey,
        'hintsUsedToday': hintsUsedToday,
        if (dailyChallenge != null) 'dailyChallenge': dailyChallenge!.toJson(),
        'dailyQuestions': dailyQuestions.map((q) => q.toJson()).toList(),
        'completedDailyDates': completedDailyDates,
        'currentDailyStreak': currentDailyStreak,
        'longestDailyStreak': longestDailyStreak,
        'unlockedAchievements': unlockedAchievements,
        'soundEnabled': soundEnabled,
        'hapticsEnabled': hapticsEnabled,
        'themePreference': themePreference.name,
        'activeQuestionWrongAttempts': activeQuestionWrongAttempts,
      };

  factory PlayerProgress.fromJson(Map<String, dynamic> json) {
    final rawCat = json['categoryProgress'] as Map<String, dynamic>? ?? {};
    final catMap = <PuzzleCategory, CategoryProgress>{};
    for (final entry in rawCat.entries) {
      if (entry.value is Map<String, dynamic>) {
        catMap[PuzzleCategory.fromKey(entry.key)] =
            CategoryProgress.fromJson(entry.value as Map<String, dynamic>);
      }
    }

    final rawDiff = json['difficultyStats'] as Map<String, dynamic>? ?? {};
    final diffMap = <DifficultyStage, DifficultyStats>{};
    for (final entry in rawDiff.entries) {
      if (entry.value is Map<String, dynamic>) {
        diffMap[DifficultyStage.fromKey(entry.key)] =
            DifficultyStats.fromJson(entry.value as Map<String, dynamic>);
      }
    }

    final rawHints = json['revealedHints'] as Map<String, dynamic>? ?? {};
    final hintsMap = <String, int>{};
    for (final entry in rawHints.entries) {
      hintsMap[entry.key] = (entry.value as num).toInt();
    }

    final rawAchievements =
        json['unlockedAchievements'] as Map<String, dynamic>? ?? {};
    final achievementsMap = <String, int>{};
    for (final entry in rawAchievements.entries) {
      achievementsMap[entry.key] = (entry.value as num).toInt();
    }

    return PlayerProgress(
      currentLevel: (json['currentLevel'] as num?)?.toInt() ?? 1,
      highestLevelReached:
          (json['highestLevelReached'] as num?)?.toInt() ?? 1,
      activeMainQuestion: json['activeMainQuestion'] is Map<String, dynamic>
          ? Question.fromJson(
              json['activeMainQuestion'] as Map<String, dynamic>)
          : null,
      totalCompleted: (json['totalCompleted'] as num?)?.toInt() ?? 0,
      totalFirstTryCorrect:
          (json['totalFirstTryCorrect'] as num?)?.toInt() ?? 0,
      totalAttempts: (json['totalAttempts'] as num?)?.toInt() ?? 0,
      consecutiveFirstTryCorrect:
          (json['consecutiveFirstTryCorrect'] as num?)?.toInt() ?? 0,
      categoryProgress: catMap,
      difficultyStats: diffMap,
      recentQuestionIds: (json['recentQuestionIds'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      revealedHints: hintsMap,
      hintDateKey: json['hintDateKey'] as String? ?? '',
      hintsUsedToday: (json['hintsUsedToday'] as num?)?.toInt() ?? 0,
      dailyChallenge: json['dailyChallenge'] is Map<String, dynamic>
          ? DailyChallengeState.fromJson(
              json['dailyChallenge'] as Map<String, dynamic>)
          : null,
      dailyQuestions: (json['dailyQuestions'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(Question.fromJson)
          .toList(),
      completedDailyDates:
          (json['completedDailyDates'] as List<dynamic>? ?? [])
              .map((e) => e.toString())
              .toList(),
      currentDailyStreak:
          (json['currentDailyStreak'] as num?)?.toInt() ?? 0,
      longestDailyStreak:
          (json['longestDailyStreak'] as num?)?.toInt() ?? 0,
      unlockedAchievements: achievementsMap,
      soundEnabled: json['soundEnabled'] as bool? ?? true,
      hapticsEnabled: json['hapticsEnabled'] as bool? ?? true,
      themePreference:
          AppThemePreference.fromKey(json['themePreference'] as String?),
      activeQuestionWrongAttempts:
          (json['activeQuestionWrongAttempts'] as num?)?.toInt() ?? 0,
    );
  }
}

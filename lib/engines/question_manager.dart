import 'dart:math';

import '../core/constants/app_constants.dart';
import '../core/utilities/date_utils.dart';
import '../data/question_bank/lateral_questions.dart';
import '../data/question_bank/tricky_questions.dart';
import '../models/question.dart';
import 'difficulty_manager.dart';
import 'math_puzzle_engine.dart';
import 'sequence_puzzle_engine.dart';
import 'visual_puzzle_engine.dart';

class QuestionManager {
  QuestionManager._();

  static List<Question> curatedBankFor(PuzzleCategory category) {
    switch (category) {
      case PuzzleCategory.trickyQuestions:
        return trickyQuestionBank;
      case PuzzleCategory.lateralThinking:
        return lateralQuestionBank;
      case PuzzleCategory.mathematicalPuzzles:
      case PuzzleCategory.sequencePuzzles:
        return const [];
    }
  }

  static Question? findCuratedById(String id) {
    for (final q in trickyQuestionBank) {
      if (q.id == id) return q;
    }
    for (final q in lateralQuestionBank) {
      if (q.id == id) return q;
    }
    return null;
  }

  /// Generates or selects the deterministic puzzle for Main Endless Level [level].
  static Question getForMainLevel({
    required int level,
    List<String> recentQuestionIds = const [],
    List<String> completedCuratedIds = const [],
  }) {
    final safeLevel = level < 1 ? 1 : level;
    final category = DifficultyManager.categoryForMainLevel(safeLevel);
    final difficulty = DifficultyManager.stageForMainLevel(safeLevel);
    final seed = BrainDateUtils.deterministicSeed([
      'main',
      AppConstants.questionBankVersion,
      safeLevel,
      category.name,
      difficulty.name,
    ]);

    return getQuestion(
      category: category,
      difficulty: difficulty,
      seed: seed,
      idPrefix: 'main_lvl$safeLevel',
      recentQuestionIds: recentQuestionIds,
      completedCuratedIds: completedCuratedIds,
    );
  }

  /// Generates or selects the deterministic puzzle for Category Mode.
  static Question getForCategoryLevel({
    required PuzzleCategory category,
    required int categoryLevel,
    List<String> recentQuestionIds = const [],
    List<String> completedCuratedIds = const [],
  }) {
    final safeLevel = categoryLevel < 1 ? 1 : categoryLevel;
    final difficulty = DifficultyManager.stageForCategoryLevel(safeLevel);
    final seed = BrainDateUtils.deterministicSeed([
      'cat',
      AppConstants.questionBankVersion,
      category.name,
      safeLevel,
      difficulty.name,
    ]);

    return getQuestion(
      category: category,
      difficulty: difficulty,
      seed: seed,
      idPrefix: 'cat_${category.name}_lvl$safeLevel',
      recentQuestionIds: recentQuestionIds,
      completedCuratedIds: completedCuratedIds,
    );
  }

  /// Generates or selects the 4 Daily Challenge questions (one per category)
  /// deterministically from [dateKey] and [AppConstants.questionBankVersion].
  static List<Question> getDailyChallengeQuestions(String dateKey) {
    // Fixed balanced difficulties across the 4 daily categories
    final categories = PuzzleCategory.values;
    final difficulties = [
      DifficultyStage.easy,
      DifficultyStage.medium,
      DifficultyStage.medium,
      DifficultyStage.hard,
    ];

    final result = <Question>[];
    for (var i = 0; i < categories.length; i++) {
      final cat = categories[i];
      final diff = difficulties[i];
      final seed = BrainDateUtils.deterministicSeed([
        'daily',
        dateKey,
        AppConstants.questionBankVersion,
        cat.name,
      ]);

      result.add(
        getQuestion(
          category: cat,
          difficulty: diff,
          seed: seed,
          idPrefix: 'daily_${dateKey}_${cat.name}',
          allowAnyDifficultyForCurated: true,
        ),
      );
    }
    return result;
  }

  static Question getQuestion({
    required PuzzleCategory category,
    required DifficultyStage difficulty,
    required int seed,
    String? idPrefix,
    List<String> recentQuestionIds = const [],
    List<String> completedCuratedIds = const [],
    bool allowAnyDifficultyForCurated = false,
  }) {
    final Question raw;
    switch (category) {
      case PuzzleCategory.mathematicalPuzzles:
        raw = MathPuzzleEngine.generate(
          difficulty: difficulty,
          seed: seed,
          customId: idPrefix != null ? '${idPrefix}_math_$seed' : null,
        );
      case PuzzleCategory.sequencePuzzles:
        raw = SequencePuzzleEngine.generate(
          difficulty: difficulty,
          seed: seed,
          customId: idPrefix != null ? '${idPrefix}_seq_$seed' : null,
        );
      case PuzzleCategory.trickyQuestions:
      case PuzzleCategory.lateralThinking:
        raw = _selectCurated(
          category: category,
          difficulty: difficulty,
          seed: seed,
          recentQuestionIds: recentQuestionIds,
          completedCuratedIds: completedCuratedIds,
          allowAnyDifficulty: allowAnyDifficultyForCurated,
        );
    }
    return VisualPuzzleEngine.ensureVisual(raw);
  }

  static Question _selectCurated({
    required PuzzleCategory category,
    required DifficultyStage difficulty,
    required int seed,
    required List<String> recentQuestionIds,
    required List<String> completedCuratedIds,
    bool allowAnyDifficulty = false,
  }) {
    final bank = curatedBankFor(category);
    final recentSet = recentQuestionIds.toSet();
    final completedSet = completedCuratedIds.toSet();

    // Tier 1: matching difficulty, not completed, not recent
    var pool = bank
        .where((q) =>
            q.difficulty == difficulty &&
            !completedSet.contains(q.id) &&
            !recentSet.contains(q.id))
        .toList();

    // Tier 2: any uncompleted in same category, preferring nearest difficulty
    if (pool.isEmpty) {
      pool = bank
          .where((q) => !completedSet.contains(q.id) && !recentSet.contains(q.id))
          .toList();
      if (pool.isNotEmpty && !allowAnyDifficulty) {
        pool.sort((a, b) =>
            (a.difficulty.rank - difficulty.rank)
                .abs()
                .compareTo((b.difficulty.rank - difficulty.rank).abs()));
        final bestDist = (pool.first.difficulty.rank - difficulty.rank).abs();
        pool = pool
            .where((q) => (q.difficulty.rank - difficulty.rank).abs() == bestDist)
            .toList();
      }
    }

    // Tier 3: endless cycling after exhausting curated bank — match difficulty & avoid recent
    if (pool.isEmpty) {
      pool = bank
          .where((q) => q.difficulty == difficulty && !recentSet.contains(q.id))
          .toList();
    }

    // Tier 4: any question in category not recently shown
    if (pool.isEmpty) {
      pool = bank.where((q) => !recentSet.contains(q.id)).toList();
    }

    // Tier 5: full bank fallback
    if (pool.isEmpty) {
      pool = bank;
    }

    final rng = Random(seed);
    return pool[rng.nextInt(pool.length)];
  }
}

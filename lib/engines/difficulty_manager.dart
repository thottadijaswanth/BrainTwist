import 'dart:math';

import '../core/utilities/date_utils.dart';
import '../models/question.dart';

class DifficultyManager {
  DifficultyManager._();

  /// Maps global endless level (1..∞) to a gradual internal difficulty stage.
  static DifficultyStage stageForMainLevel(int level) {
    if (level <= 8) return DifficultyStage.beginner;
    if (level <= 20) return DifficultyStage.easy;
    if (level <= 40) return DifficultyStage.medium;
    if (level <= 70) return DifficultyStage.hard;
    if (level <= 110) return DifficultyStage.expert;
    return DifficultyStage.master;
  }

  /// Maps category-specific level (1..∞) to a category difficulty stage.
  static DifficultyStage stageForCategoryLevel(int categoryLevel) {
    if (categoryLevel <= 3) return DifficultyStage.beginner;
    if (categoryLevel <= 7) return DifficultyStage.easy;
    if (categoryLevel <= 12) return DifficultyStage.medium;
    if (categoryLevel <= 18) return DifficultyStage.hard;
    if (categoryLevel <= 25) return DifficultyStage.expert;
    return DifficultyStage.master;
  }

  /// Balanced deterministic category rotation for endless main progression.
  /// Every 4-level block contains all four puzzle categories exactly once.
  static PuzzleCategory categoryForMainLevel(int level) {
    final safeLevel = level < 1 ? 1 : level;
    final blockIndex = (safeLevel - 1) ~/ 4;
    final posInBlock = (safeLevel - 1) % 4;
    final categories = List<PuzzleCategory>.from(PuzzleCategory.values);

    // Deterministic Fisher-Yates shuffle per 4-level block
    final rng = Random(
      BrainDateUtils.deterministicSeed(['main_cat_block', blockIndex]),
    );
    for (var i = categories.length - 1; i > 0; i--) {
      final j = rng.nextInt(i + 1);
      final tmp = categories[i];
      categories[i] = categories[j];
      categories[j] = tmp;
    }
    return categories[posInBlock];
  }

  /// Progress fraction (0.0 .. 1.0) within the current difficulty tier.
  static double tierProgressForMainLevel(int level) {
    if (level <= 8) return level / 8;
    if (level <= 20) return (level - 8) / 12;
    if (level <= 40) return (level - 20) / 20;
    if (level <= 70) return (level - 40) / 30;
    if (level <= 110) return (level - 70) / 40;
    return 1.0;
  }
}

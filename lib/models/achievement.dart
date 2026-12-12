enum AchievementId {
  firstSteps,
  gettingStarted,
  thinker,
  brainMaster,
  perfectLogic,
  dailyDedication,
  categoryExplorer,
  mastermind;

  String get key => name;
}

class AchievementDefinition {
  const AchievementDefinition({
    required this.id,
    required this.title,
    required this.description,
  });

  final AchievementId id;
  final String title;
  final String description;

  static const List<AchievementDefinition> all = [
    AchievementDefinition(
      id: AchievementId.firstSteps,
      title: 'First Steps',
      description: 'Complete your very first puzzle.',
    ),
    AchievementDefinition(
      id: AchievementId.gettingStarted,
      title: 'Getting Started',
      description: 'Complete 10 puzzles across any mode.',
    ),
    AchievementDefinition(
      id: AchievementId.thinker,
      title: 'Thinker',
      description: 'Complete 50 puzzles.',
    ),
    AchievementDefinition(
      id: AchievementId.brainMaster,
      title: 'Brain Master',
      description: 'Complete 100 puzzles.',
    ),
    AchievementDefinition(
      id: AchievementId.perfectLogic,
      title: 'Perfect Logic',
      description: 'Solve 10 puzzles in a row on the first attempt.',
    ),
    AchievementDefinition(
      id: AchievementId.dailyDedication,
      title: 'Daily Dedication',
      description: 'Complete 7 Daily Challenges.',
    ),
    AchievementDefinition(
      id: AchievementId.categoryExplorer,
      title: 'Category Explorer',
      description: 'Complete at least one puzzle in all four categories.',
    ),
    AchievementDefinition(
      id: AchievementId.mastermind,
      title: 'Mastermind',
      description: 'Reach the Master difficulty stage.',
    ),
  ];

  static AchievementDefinition byId(AchievementId id) {
    return all.firstWhere((item) => item.id == id);
  }
}

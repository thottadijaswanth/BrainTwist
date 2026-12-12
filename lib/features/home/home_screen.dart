import 'package:material_ui/material_ui.dart';

import '../../app/theme/colors.dart';
import '../../app/theme/typography.dart';
import '../../core/constants/app_constants.dart';
import '../../engines/difficulty_manager.dart';
import '../../models/achievement.dart';
import '../../models/question.dart';
import '../../services/progress_service.dart';
import '../achievements/achievements_screen.dart';
import '../categories/categories_screen.dart';
import '../common/editorial_widgets.dart';
import '../daily_challenge/daily_challenge_screen.dart';
import '../gameplay/gameplay_screen.dart';
import '../progress/progress_screen.dart';
import '../settings/settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.progressService});

  final ProgressService progressService;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: progressService,
          builder: (context, _) {
            final progress = progressService.progress;
            final currentLevel = progress.currentLevel;
            final stage = DifficultyManager.stageForMainLevel(currentLevel);
            final hintsLeft = progressService.remainingHints;
            final daily = progress.dailyChallenge;
            final dailySolved = daily?.solvedCount ?? 0;
            final dailyComplete = daily?.isCompleted ?? false;
            final exploredCategories = PuzzleCategory.values
                .where((c) => progress.progressFor(c).completedCount > 0)
                .length;

            final welcomeLine = progress.totalCompleted == 0
                ? 'Welcome. Ready to sharpen your reasoning?'
                : 'Welcome back. Pick up right where you left off.';

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Top editorial masthead
                      Row(
                        children: [
                          _BrandEmblem(palette: p),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppConstants.appName,
                                  style: BrainTypography.brandWordmark(
                                    p.inkPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Settings',
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => SettingsScreen(
                                    progressService: progressService,
                                  ),
                                ),
                              );
                            },
                            icon: Icon(
                              Icons.settings_outlined,
                              color: p.inkPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        welcomeLine,
                        style: BrainTypography.body(p.inkSecondary),
                      ),
                      const SizedBox(height: 22),

                      // Compact daily status strip (hints + streak)
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        children: [
                          EditorialPill(
                            icon: Icons.lightbulb_outline,
                            label:
                                '$hintsLeft/${AppConstants.maxDailyHints} hints today',
                            highlighted: hintsLeft > 0,
                          ),
                          EditorialPill(
                            icon: Icons.local_fire_department_outlined,
                            label: '${progress.currentDailyStreak} day streak',
                            highlighted: progress.currentDailyStreak > 0,
                          ),
                        ],
                      ),

                      const SizedBox(height: 26),
                      const HairlineDivider(),
                      const SizedBox(height: 24),

                      // Primary endless level CTA block
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'ENDLESS PROGRESSION',
                              style: BrainTypography.sectionEyebrow(p.accent),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            stage.displayName,
                            style: BrainTypography.caption(p.inkSecondary),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 12,
                        runSpacing: 4,
                        children: [
                          Text(
                            'Level $currentLevel',
                            style: BrainTypography.screenTitle(p.inkPrimary),
                          ),
                          Text(
                            '${progress.totalCompleted} solved overall',
                            style: BrainTypography.caption(p.inkSecondary),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      BrainProgressLine(
                        value: DifficultyManager.tierProgressForMainLevel(
                          currentLevel,
                        ),
                      ),
                      const SizedBox(height: 18),
                      FilledButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => GameplayScreen(
                                progressService: progressService,
                                mode: PlayMode.main,
                              ),
                            ),
                          );
                        },
                        child: Text(
                          progress.activeMainQuestion != null ||
                                  currentLevel > 1
                              ? 'Continue Playing'
                              : 'Start Level 1',
                        ),
                      ),

                      const SizedBox(height: 28),
                      const HairlineDivider(),

                      // Editorial navigation rows
                      _HomeNavRow(
                        icon: Icons.today_outlined,
                        title: 'Daily Challenge',
                        subtitle: dailyComplete
                            ? 'Completed today • Streak ${progress.currentDailyStreak}d'
                            : '$dailySolved of ${AppConstants.dailyQuestionCount} puzzles solved today',
                        trailingBadge: dailyComplete ? 'Done' : null,
                        trailingSuccess: dailyComplete,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => DailyChallengeScreen(
                                progressService: progressService,
                              ),
                            ),
                          );
                        },
                      ),
                      const HairlineDivider(),

                      _HomeNavRow(
                        icon: Icons.grid_view_outlined,
                        title: 'Categories',
                        subtitle:
                            'Tricky, Math, Sequences & Lateral • $exploredCategories/4 explored',
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => CategoriesScreen(
                                progressService: progressService,
                              ),
                            ),
                          );
                        },
                      ),
                      const HairlineDivider(),

                      _HomeNavRow(
                        icon: Icons.insights_outlined,
                        title: 'Progress & Statistics',
                        subtitle: progress.totalCompleted == 0
                            ? 'Track accuracy, streaks, and mastery'
                            : '${progress.totalCompleted} solved • ${progress.accuracyPercent.round()}% accuracy',
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => ProgressScreen(
                                progressService: progressService,
                              ),
                            ),
                          );
                        },
                      ),
                      const HairlineDivider(),

                      _HomeNavRow(
                        icon: Icons.workspace_premium_outlined,
                        title: 'Achievements',
                        subtitle:
                            '${progress.unlockedAchievements.length} of ${AchievementDefinition.all.length} unlocked',
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => AchievementsScreen(
                                progressService: progressService,
                              ),
                            ),
                          );
                        },
                      ),
                      const HairlineDivider(),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _BrandEmblem extends StatelessWidget {
  const _BrandEmblem({required this.palette});

  final BrainPalette palette;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: palette.divider),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(Icons.all_inclusive, size: 20, color: palette.inkPrimary),
          Positioned(
            top: 6,
            right: 6,
            child: Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: palette.accent,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeNavRow extends StatelessWidget {
  const _HomeNavRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailingBadge,
    this.trailingSuccess = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final String? trailingBadge;
  final bool trailingSuccess;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 17),
        child: Row(
          children: [
            Icon(icon, size: 22, color: p.inkPrimary),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w600,
                      color: p.inkPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: BrainTypography.caption(p.inkSecondary),
                  ),
                ],
              ),
            ),
            if (trailingBadge != null) ...[
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: trailingSuccess ? p.successSoft : p.surface,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  trailingBadge!,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: trailingSuccess ? p.success : p.inkSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 6),
            ],
            Icon(Icons.chevron_right, size: 20, color: p.inkMuted),
          ],
        ),
      ),
    );
  }
}

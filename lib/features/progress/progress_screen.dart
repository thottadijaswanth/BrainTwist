import 'package:material_ui/material_ui.dart';

import '../../app/theme/colors.dart';
import '../../app/theme/typography.dart';
import '../../engines/difficulty_manager.dart';
import '../../models/question.dart';
import '../../services/progress_service.dart';
import '../common/editorial_widgets.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, required this.progressService});

  final ProgressService progressService;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Progress & Statistics'),
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: progressService,
          builder: (context, _) {
            final progress = progressService.progress;
            final accuracyText = progress.totalAttempts == 0
                ? '—'
                : '${progress.accuracyPercent.round()}%';

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 36),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'OVERALL PERFORMANCE',
                        style: BrainTypography.sectionEyebrow(p.accent),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _StatCell(
                              label: 'Completed',
                              value: '${progress.totalCompleted}',
                            ),
                          ),
                          Expanded(
                            child: _StatCell(
                              label: 'First-Try Solved',
                              value: '${progress.totalFirstTryCorrect}',
                            ),
                          ),
                          Expanded(
                            child: _StatCell(
                              label: 'Accuracy',
                              value: accuracyText,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: _StatCell(
                              label: 'Current Level',
                              value: '${progress.currentLevel}',
                            ),
                          ),
                          Expanded(
                            child: _StatCell(
                              label: 'Highest Level',
                              value: '${progress.highestLevelReached}',
                            ),
                          ),
                          Expanded(
                            child: _StatCell(
                              label: 'Current Stage',
                              value: DifficultyManager.stageForMainLevel(
                                progress.currentLevel,
                              ).displayName,
                              compactValue: true,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 28),
                      const HairlineDivider(),
                      const SizedBox(height: 22),

                      Text(
                        'DAILY CHALLENGE',
                        style: BrainTypography.sectionEyebrow(p.accent),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _StatCell(
                              label: 'Days Completed',
                              value: '${progress.completedDailyDates.length}',
                            ),
                          ),
                          Expanded(
                            child: _StatCell(
                              label: 'Current Streak',
                              value: '${progress.currentDailyStreak}d',
                            ),
                          ),
                          Expanded(
                            child: _StatCell(
                              label: 'Longest Streak',
                              value: '${progress.longestDailyStreak}d',
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 28),
                      const HairlineDivider(),
                      const SizedBox(height: 22),

                      Text(
                        'BY CATEGORY',
                        style: BrainTypography.sectionEyebrow(p.accent),
                      ),
                      const SizedBox(height: 14),
                      for (final cat in PuzzleCategory.values) ...[
                        _CategoryStatRow(
                          category: cat,
                          completed: progress.progressFor(cat).completedCount,
                          accuracy: progress.progressFor(cat).totalAttempts == 0
                              ? null
                              : progress.progressFor(cat).accuracyPercent,
                          stage: DifficultyManager.stageForCategoryLevel(
                            progress.progressFor(cat).categoryLevel,
                          ),
                          totalSolved: progress.totalCompleted,
                        ),
                        const SizedBox(height: 14),
                      ],

                      const SizedBox(height: 14),
                      const HairlineDivider(),
                      const SizedBox(height: 22),

                      Text(
                        'BY DIFFICULTY',
                        style: BrainTypography.sectionEyebrow(p.accent),
                      ),
                      const SizedBox(height: 12),
                      for (final stage in DifficultyStage.values) ...[
                        _DifficultyRow(
                          stage: stage,
                          completed:
                              progress.statsForDifficulty(stage).completedCount,
                          accuracy: progress
                                      .statsForDifficulty(stage)
                                      .totalAttempts ==
                                  0
                              ? null
                              : progress
                                  .statsForDifficulty(stage)
                                  .accuracyPercent,
                        ),
                        const HairlineDivider(),
                      ],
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

class _StatCell extends StatelessWidget {
  const _StatCell({
    required this.label,
    required this.value,
    this.compactValue = false,
  });

  final String label;
  final String value;
  final bool compactValue;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: compactValue
              ? TextStyle(
                  fontFamily: BrainTypography.editorialSerif,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: p.inkPrimary,
                )
              : BrainTypography.metricValue(p.inkPrimary),
        ),
        const SizedBox(height: 4),
        Text(label, style: BrainTypography.caption(p.inkSecondary)),
      ],
    );
  }
}

class _CategoryStatRow extends StatelessWidget {
  const _CategoryStatRow({
    required this.category,
    required this.completed,
    required this.accuracy,
    required this.stage,
    required this.totalSolved,
  });

  final PuzzleCategory category;
  final int completed;
  final double? accuracy;
  final DifficultyStage stage;
  final int totalSolved;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final share = totalSolved == 0 ? 0.0 : completed / totalSolved;
    final accLabel = accuracy == null ? 'No attempts' : '${accuracy!.round()}% acc';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(categoryIcon(category), size: 17, color: p.inkSecondary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                category.displayName,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: p.inkPrimary,
                ),
              ),
            ),
            Text(
              '$completed • ${stage.displayName} • $accLabel',
              style: BrainTypography.caption(p.inkSecondary),
            ),
          ],
        ),
        const SizedBox(height: 7),
        BrainProgressLine(value: share),
      ],
    );
  }
}

class _DifficultyRow extends StatelessWidget {
  const _DifficultyRow({
    required this.stage,
    required this.completed,
    required this.accuracy,
  });

  final DifficultyStage stage;
  final int completed;
  final double? accuracy;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final accText = accuracy == null ? '—' : '${accuracy!.round()}%';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              stage.displayName,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: p.inkPrimary,
              ),
            ),
          ),
          Text(
            '$completed solved',
            style: BrainTypography.caption(p.inkSecondary),
          ),
          const SizedBox(width: 18),
          SizedBox(
            width: 52,
            child: Text(
              accText,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: p.inkPrimary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

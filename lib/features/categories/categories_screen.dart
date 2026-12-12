import 'package:material_ui/material_ui.dart';

import '../../app/theme/colors.dart';
import '../../app/theme/typography.dart';
import '../../engines/difficulty_manager.dart';
import '../../models/question.dart';
import '../../services/progress_service.dart';
import '../common/editorial_widgets.dart';
import '../gameplay/gameplay_screen.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key, required this.progressService});

  final ProgressService progressService;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Categories'),
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: progressService,
          builder: (context, _) {
            final progress = progressService.progress;
            return ListView(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
              children: [
                Text(
                  'Choose a discipline to practice at its own pace and difficulty track.',
                  style: BrainTypography.body(p.inkSecondary),
                ),
                const SizedBox(height: 20),
                const HairlineDivider(),
                for (final category in PuzzleCategory.values) ...[
                  _CategoryRow(
                    category: category,
                    completed: progress.progressFor(category).completedCount,
                    categoryLevel: progress.progressFor(category).categoryLevel,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => GameplayScreen(
                            progressService: progressService,
                            mode: PlayMode.category,
                            category: category,
                          ),
                        ),
                      );
                    },
                  ),
                  const HairlineDivider(),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.category,
    required this.completed,
    required this.categoryLevel,
    required this.onTap,
  });

  final PuzzleCategory category;
  final int completed;
  final int categoryLevel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final stage = DifficultyManager.stageForCategoryLevel(categoryLevel);
    // Progress fraction within current 30-level mastery arc (or toward Master at 26)
    final progressPct = (completed / 26).clamp(0.0, 1.0);
    final pctLabel = '${(progressPct * 100).round()}%';
    final explored = completed > 0;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: explored ? p.accentSoft : p.surface,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    categoryIcon(category),
                    size: 21,
                    color: explored ? p.accent : p.inkSecondary,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              category.displayName,
                              style: TextStyle(
                                fontFamily: BrainTypography.editorialSerif,
                                fontSize: 18.5,
                                fontWeight: FontWeight.w600,
                                color: p.inkPrimary,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.chevron_right,
                            size: 20,
                            color: p.inkMuted,
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        category.shortDescription,
                        style: BrainTypography.caption(p.inkSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                EditorialPill(
                  label: stage.displayName,
                  highlighted: explored,
                ),
                const SizedBox(width: 10),
                Text(
                  '$completed solved',
                  style: BrainTypography.caption(p.inkSecondary),
                ),
                const Spacer(),
                Text(
                  explored ? '$pctLabel mastery' : 'Unexplored',
                  style: BrainTypography.caption(
                    explored ? p.inkPrimary : p.inkMuted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            BrainProgressLine(value: progressPct),
          ],
        ),
      ),
    );
  }
}

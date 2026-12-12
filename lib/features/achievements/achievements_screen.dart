import 'package:material_ui/material_ui.dart';

import '../../app/theme/colors.dart';
import '../../app/theme/typography.dart';
import '../../core/utilities/date_utils.dart';
import '../../models/achievement.dart';
import '../../services/progress_service.dart';
import '../common/editorial_widgets.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key, required this.progressService});

  final ProgressService progressService;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Achievements'),
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: progressService,
          builder: (context, _) {
            final unlockedMap = progressService.progress.unlockedAchievements;
            final total = AchievementDefinition.all.length;
            final unlockedCount = unlockedMap.length;

            return ListView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
              children: [
                Text(
                  '$unlockedCount of $total Unlocked',
                  style: BrainTypography.screenTitle(p.inkPrimary),
                ),
                const SizedBox(height: 10),
                BrainProgressLine(
                  value: total == 0 ? 0 : unlockedCount / total,
                  height: 3.5,
                ),
                const SizedBox(height: 22),
                const HairlineDivider(),
                for (final item in AchievementDefinition.all) ...[
                  _AchievementRow(
                    definition: item,
                    unlockedAtMillis: unlockedMap[item.id.key],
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

class _AchievementRow extends StatelessWidget {
  const _AchievementRow({
    required this.definition,
    this.unlockedAtMillis,
  });

  final AchievementDefinition definition;
  final int? unlockedAtMillis;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final unlocked = unlockedAtMillis != null;
    final dateText = unlocked
        ? BrainDateUtils.localDateKey(
            DateTime.fromMillisecondsSinceEpoch(unlockedAtMillis!),
          )
        : null;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: unlocked ? p.accentSoft : p.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: unlocked ? p.accent.withValues(alpha: 0.35) : p.divider,
              ),
            ),
            child: Icon(
              unlocked
                  ? Icons.workspace_premium_outlined
                  : Icons.lock_outline,
              size: 20,
              color: unlocked ? p.accent : p.inkMuted,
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
                        definition.title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: unlocked ? p.inkPrimary : p.inkSecondary,
                        ),
                      ),
                    ),
                    if (dateText != null)
                      Text(
                        dateText,
                        style: BrainTypography.caption(p.inkMuted),
                      ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  definition.description,
                  style: BrainTypography.caption(
                    unlocked ? p.inkSecondary : p.inkMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

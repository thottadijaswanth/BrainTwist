import 'package:material_ui/material_ui.dart';

import '../../app/theme/colors.dart';
import '../../models/achievement.dart';
import '../../models/question.dart';

class HairlineDivider extends StatelessWidget {
  const HairlineDivider({super.key, this.verticalMargin = 0});

  final double verticalMargin;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: verticalMargin),
      child: Divider(
        height: 1,
        thickness: 1,
        color: context.palette.divider,
      ),
    );
  }
}

class EditorialPill extends StatelessWidget {
  const EditorialPill({
    super.key,
    required this.label,
    this.highlighted = false,
    this.icon,
    this.compact = false,
  });

  final String label;
  final bool highlighted;
  final IconData? icon;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 7 : 10,
        vertical: compact ? 4 : 5,
      ),
      decoration: BoxDecoration(
        color: highlighted ? p.accentSoft : p.surface,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: highlighted ? p.accent.withValues(alpha: 0.35) : p.divider,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              size: 13.5,
              color: highlighted ? p.accent : p.inkSecondary,
            ),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
              color: highlighted ? p.accent : p.inkSecondary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class BrainProgressLine extends StatelessWidget {
  const BrainProgressLine({
    super.key,
    required this.value,
    this.height = 3,
    this.color,
  });

  final double value;
  final double height;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final clamped = value.clamp(0.0, 1.0);

    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: Container(
        height: height,
        width: double.infinity,
        color: p.surface,
        alignment: Alignment.centerLeft,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: clamped, end: clamped),
          duration: reducedMotion
              ? Duration.zero
              : const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
          builder: (context, animatedValue, _) {
            return FractionallySizedBox(
              widthFactor: animatedValue,
              child: Container(
                height: height,
                color: color ?? p.accent,
              ),
            );
          },
        ),
      ),
    );
  }
}

IconData categoryIcon(PuzzleCategory category) {
  switch (category) {
    case PuzzleCategory.trickyQuestions:
      return Icons.psychology_alt_outlined;
    case PuzzleCategory.mathematicalPuzzles:
      return Icons.calculate_outlined;
    case PuzzleCategory.sequencePuzzles:
      return Icons.timeline_outlined;
    case PuzzleCategory.lateralThinking:
      return Icons.lightbulb_outline;
  }
}

void showAchievementNotifications(
  BuildContext context,
  List<AchievementDefinition> unlocked,
) {
  if (unlocked.isEmpty || !context.mounted) return;
  final messenger = ScaffoldMessenger.of(context);
  for (final achievement in unlocked) {
    messenger.showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 3),
        content: Row(
          children: [
            const Icon(
              Icons.workspace_premium_outlined,
              color: Colors.amberAccent,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Achievement Unlocked: ${achievement.title}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../app/theme/colors.dart';
import '../../app/theme/typography.dart';
import '../../models/daily_challenge.dart';
import '../../models/question.dart';
import '../../services/progress_service.dart';
import '../common/editorial_widgets.dart';
import '../gameplay/gameplay_screen.dart';

class DailyChallengeScreen extends StatefulWidget {
  const DailyChallengeScreen({super.key, required this.progressService});

  final ProgressService progressService;

  @override
  State<DailyChallengeScreen> createState() => _DailyChallengeScreenState();
}

class _DailyChallengeScreenState extends State<DailyChallengeScreen> {
  @override
  void initState() {
    super.initState();
    widget.progressService.ensureDailyChallenge();
  }

  String _formatDuration(int totalSeconds) {
    if (totalSeconds < 60) return '${totalSeconds}s';
    final m = totalSeconds ~/ 60;
    final s = totalSeconds % 60;
    return '${m}m ${s.toString().padLeft(2, '0')}s';
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Challenge'),
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.progressService,
          builder: (context, _) {
            final progress = widget.progressService.progress;
            final daily = progress.dailyChallenge;
            final questions = progress.dailyQuestions;

            if (daily == null || questions.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }

            return ListView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
              children: [
                Row(
                  children: [
                    Text(
                      daily.dateKey,
                      style: BrainTypography.sectionEyebrow(p.accent),
                    ),
                    const Spacer(),
                    EditorialPill(
                      icon: Icons.local_fire_department_outlined,
                      label: '${progress.currentDailyStreak} day streak',
                      highlighted: progress.currentDailyStreak > 0,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (daily.isCompleted)
                  _buildCompletedBanner(context, p, daily, progress.currentDailyStreak)
                else ...[
                  Text(
                    'Four Puzzles for Today',
                    style: BrainTypography.screenTitle(p.inkPrimary),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'One curated or generated puzzle from each discipline. Solve at your own pace — no timer pressure.',
                    style: BrainTypography.body(p.inkSecondary),
                  ),
                ],
                const SizedBox(height: 22),
                BrainProgressLine(
                  value: daily.solvedCount / daily.totalCount,
                  height: 4,
                  color: daily.isCompleted ? p.success : p.accent,
                ),
                const SizedBox(height: 8),
                Text(
                  '${daily.solvedCount} of ${daily.totalCount} solved',
                  style: BrainTypography.caption(p.inkSecondary),
                ),
                const SizedBox(height: 20),
                const HairlineDivider(),
                for (var i = 0; i < questions.length; i++) ...[
                  _DailyQuestionTile(
                    index: i,
                    question: questions[i],
                    isSolved: daily.completedIndices.contains(i),
                    wasFirstTry: daily.firstTryIndices.contains(i),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => GameplayScreen(
                            progressService: widget.progressService,
                            mode: PlayMode.daily,
                            dailyIndex: i,
                          ),
                        ),
                      );
                    },
                  ),
                  const HairlineDivider(),
                ],
                const SizedBox(height: 24),
                if (!daily.isCompleted)
                  FilledButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => GameplayScreen(
                            progressService: widget.progressService,
                            mode: PlayMode.daily,
                            dailyIndex: daily.nextUnsolvedIndex ?? 0,
                          ),
                        ),
                      );
                    },
                    child: Text(
                      daily.solvedCount == 0
                          ? 'Begin Daily Challenge'
                          : 'Continue Daily Challenge',
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildCompletedBanner(
    BuildContext context,
    BrainPalette p,
    DailyChallengeState daily,
    int streak,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: p.successSoft,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: p.success.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.verified_outlined, color: p.success, size: 22),
              const SizedBox(width: 8),
              Text(
                'Daily Challenge Complete',
                style: TextStyle(
                  fontFamily: BrainTypography.editorialSerif,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: p.inkPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'You solved all four disciplines today. Sharp minds grow through steady daily practice — see you tomorrow.',
            style: BrainTypography.body(p.inkPrimary),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _SummaryMetric(
                  label: 'Streak',
                  value: '$streak d',
                ),
              ),
              Expanded(
                child: _SummaryMetric(
                  label: 'First Try',
                  value: '${daily.firstTryCount}/${daily.totalCount}',
                ),
              ),
              Expanded(
                child: _SummaryMetric(
                  label: 'Time',
                  value: _formatDuration(daily.elapsedSeconds),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: BrainTypography.caption(p.inkSecondary)),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontFamily: BrainTypography.editorialSerif,
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: p.inkPrimary,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _DailyQuestionTile extends StatelessWidget {
  const _DailyQuestionTile({
    required this.index,
    required this.question,
    required this.isSolved,
    required this.wasFirstTry,
    required this.onTap,
  });

  final int index;
  final Question question;
  final bool isSolved;
  final bool wasFirstTry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSolved ? p.successSoft : p.surface,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: isSolved ? p.success.withValues(alpha: 0.4) : p.divider,
                ),
              ),
              child: isSolved
                  ? Icon(Icons.check, size: 18, color: p.success)
                  : Text(
                      '${index + 1}',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: p.inkPrimary,
                      ),
                    ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    question.category.displayName,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: p.inkPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isSolved
                        ? (wasFirstTry ? 'Solved on first try' : 'Solved')
                        : '${question.difficulty.displayName} • Ready',
                    style: BrainTypography.caption(
                      isSolved ? p.success : p.inkSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, size: 20, color: p.inkMuted),
          ],
        ),
      ),
    );
  }
}

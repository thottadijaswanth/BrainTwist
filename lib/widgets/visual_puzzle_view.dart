import 'package:material_ui/material_ui.dart';

import '../app/theme/colors.dart';
import '../app/theme/typography.dart';
import '../engines/visual_puzzle_engine.dart';
import '../engines/visual_question_renderer.dart';
import '../models/question.dart';

class VisualPuzzleView extends StatelessWidget {
  const VisualPuzzleView({
    super.key,
    required this.question,
  });

  final Question question;

  @override
  Widget build(BuildContext context) {
    // Always ensure a valid, relevant visual exists — never silently fall back to text-only.
    final safeQuestion = VisualPuzzleEngine.ensureVisual(question);
    final spec = safeQuestion.visual!;

    final p = context.palette;
    final ratio = spec.aspectRatio.clamp(1.1, 3.2);

    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: p.surfaceElevated,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: p.divider, width: 1.1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            RepaintBoundary(
              child: AspectRatio(
                aspectRatio: ratio,
                child: CustomPaint(
                  painter: VisualQuestionRenderer.buildPainter(spec, p),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
            if (spec.caption != null && spec.caption!.trim().isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                spec.caption!,
                textAlign: TextAlign.center,
                style: BrainTypography.caption(p.inkSecondary),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../app/theme/colors.dart';
import '../../app/theme/typography.dart';
import '../../core/constants/app_constants.dart';
import '../../engines/difficulty_manager.dart';
import '../../engines/hint_manager.dart';
import '../../engines/visual_interaction_engine.dart';
import '../../models/question.dart';
import '../../services/feedback_service.dart';
import '../../services/progress_service.dart';
import '../../widgets/interactive_puzzle_view.dart';
import '../../widgets/visual_puzzle_view.dart';
import '../common/editorial_widgets.dart';

class GameplayScreen extends StatefulWidget {
  const GameplayScreen({
    super.key,
    required this.progressService,
    required this.mode,
    this.category,
    this.dailyIndex,
  });

  final ProgressService progressService;
  final PlayMode mode;
  final PuzzleCategory? category;
  final int? dailyIndex;

  @override
  State<GameplayScreen> createState() => _GameplayScreenState();
}

class _GameplayScreenState extends State<GameplayScreen> {
  final TextEditingController _answerController = TextEditingController();
  final FocusNode _inputFocusNode = FocusNode();

  Question? _question;
  InteractiveAnswerState? _interactiveState;
  bool _loading = true;
  bool _isSolved = false;
  bool _wasFirstTry = false;
  String? _inlineFeedback;
  bool _isValidationWarning = false;
  late int _dailyIndex;

  static const List<String> _positiveMessages = [
    'Sharp thinking.',
    'Spot on.',
    'Well reasoned.',
    'Cleanly solved.',
  ];

  @override
  void initState() {
    super.initState();
    _dailyIndex = widget.dailyIndex ?? 0;
    _loadQuestion();
  }

  @override
  void dispose() {
    _answerController.dispose();
    _inputFocusNode.dispose();
    super.dispose();
  }

  Future<void> _loadQuestion() async {
    setState(() {
      _loading = true;
      _isSolved = false;
      _wasFirstTry = false;
      _inlineFeedback = null;
      _isValidationWarning = false;
      _answerController.clear();
    });

    Question q;
    switch (widget.mode) {
      case PlayMode.main:
        q = await widget.progressService.ensureMainQuestion();
        break;
      case PlayMode.category:
        q = await widget.progressService
            .ensureCategoryQuestion(widget.category!);
        break;
      case PlayMode.daily:
        final questions = await widget.progressService.ensureDailyChallenge();
        final dailyState = widget.progressService.progress.dailyChallenge;
        if (widget.dailyIndex == null && dailyState != null) {
          _dailyIndex = dailyState.nextUnsolvedIndex ?? 0;
        }
        _dailyIndex = _dailyIndex.clamp(0, questions.length - 1);
        q = questions[_dailyIndex];
        final alreadyDone =
            dailyState?.completedIndices.contains(_dailyIndex) ?? false;
        if (alreadyDone) {
          _isSolved = true;
        }
        break;
    }

    if (!mounted) return;
    setState(() {
      _question = q;
      _interactiveState = q.interaction != null
          ? VisualInteractionEngine.initialState(q.interaction!)
          : null;
      _loading = false;
    });
  }

  Future<void> _submitAnswer() async {
    final question = _question;
    if (question == null || _isSolved) return;

    final SubmissionResult result;
    if (question.interaction != null) {
      result = await widget.progressService.submitInteractiveAnswer(
        mode: widget.mode,
        question: question,
        state: _interactiveState ??
            VisualInteractionEngine.initialState(question.interaction!),
        dailyIndex: widget.mode == PlayMode.daily ? _dailyIndex : null,
      );
    } else {
      result = await widget.progressService.submitAnswer(
        mode: widget.mode,
        question: question,
        rawInput: _answerController.text,
        dailyIndex: widget.mode == PlayMode.daily ? _dailyIndex : null,
      );
    }

    if (!mounted) return;

    final settings = widget.progressService.progress;
    if (result.validation.isEmpty) {
      setState(() {
        _inlineFeedback = result.validation.feedbackMessage;
        _isValidationWarning = true;
      });
      return;
    }

    if (!result.validation.isCorrect) {
      setState(() {
        _inlineFeedback = result.validation.feedbackMessage;
        _isValidationWarning = false;
      });
      FeedbackService.error(haptics: settings.hapticsEnabled);
      return;
    }

    // Correct!
    _inputFocusNode.unfocus();
    setState(() {
      _isSolved = true;
      _wasFirstTry = result.wasFirstTry;
      _inlineFeedback = null;
    });
    FeedbackService.success(
      sound: settings.soundEnabled,
      haptics: settings.hapticsEnabled,
    );

    showAchievementNotifications(context, result.newlyUnlockedAchievements);
  }

  Future<void> _requestHint() async {
    final question = _question;
    if (question == null || _isSolved) return;

    final settings = widget.progressService.progress;
    FeedbackService.tap(
      sound: settings.soundEnabled,
      haptics: settings.hapticsEnabled,
    );

    final outcome = await widget.progressService.requestHint(question);
    if (!mounted) return;

    if (outcome.status != HintRequestStatus.revealed &&
        outcome.message != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(outcome.message!)),
        );
    }
    setState(() {});
  }

  Future<void> _nextQuestion() async {
    final settings = widget.progressService.progress;
    FeedbackService.tap(
      sound: settings.soundEnabled,
      haptics: settings.hapticsEnabled,
    );

    if (!mounted) return;
    if (widget.mode == PlayMode.daily) {
      final dailyState = widget.progressService.progress.dailyChallenge;
      final nextIdx = dailyState?.nextUnsolvedIndex;
      if (nextIdx == null) {
        Navigator.of(context).pop(true);
        return;
      }
      _dailyIndex = nextIdx;
      await _loadQuestion();
      return;
    }

    await _loadQuestion();
  }

  String _headerTitle() {
    final progress = widget.progressService.progress;
    switch (widget.mode) {
      case PlayMode.main:
        final displayLevel =
            _isSolved ? progress.currentLevel - 1 : progress.currentLevel;
        return 'Level ${displayLevel < 1 ? 1 : displayLevel}';
      case PlayMode.category:
        final cat = widget.category!;
        final catLevel = progress.progressFor(cat).categoryLevel;
        final displayLevel = _isSolved ? catLevel - 1 : catLevel;
        return '${cat.displayName} • Lvl ${displayLevel < 1 ? 1 : displayLevel}';
      case PlayMode.daily:
        return 'Daily • ${_dailyIndex + 1} of ${AppConstants.dailyQuestionCount}';
    }
  }

  double _progressValue() {
    final progress = widget.progressService.progress;
    switch (widget.mode) {
      case PlayMode.main:
        return DifficultyManager.tierProgressForMainLevel(
          progress.currentLevel,
        );
      case PlayMode.category:
        final catLevel =
            progress.progressFor(widget.category!).categoryLevel;
        return (catLevel % 6 == 0 && catLevel > 0) ? 1.0 : (catLevel % 6) / 6;
      case PlayMode.daily:
        final solved =
            progress.dailyChallenge?.solvedCount ?? (_isSolved ? 1 : 0);
        return solved / AppConstants.dailyQuestionCount;
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final reducedMotion = MediaQuery.disableAnimationsOf(context);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Text(
          _headerTitle(),
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          if (_question != null)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: EditorialPill(
                label: _question!.difficulty.displayName,
                compact: true,
              ),
            ),
          ListenableBuilder(
            listenable: widget.progressService,
            builder: (context, _) {
              final hintsLeft = widget.progressService.remainingHints;
              return Padding(
                padding: const EdgeInsets.only(right: 12),
                child: EditorialPill(
                  icon: Icons.lightbulb_outline,
                  label: '$hintsLeft',
                  highlighted: hintsLeft > 0,
                  compact: true,
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: _loading || _question == null
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  BrainProgressLine(value: _progressValue(), height: 2.5),
                  Expanded(
                    child: SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 88),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 620),
                          child: _buildBody(context, p, reducedMotion),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    BrainPalette p,
    bool reducedMotion,
  ) {
    final q = _question!;
    final revealedCount = widget.progressService.revealedHintsFor(q.id);
    final hintsRemaining = widget.progressService.remainingHints;

    final animDuration =
        reducedMotion ? Duration.zero : const Duration(milliseconds: 240);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Category eyebrow + source tag
        Row(
          children: [
            Icon(categoryIcon(q.category), size: 15, color: p.accent),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                q.category.displayName.toUpperCase(),
                style: BrainTypography.sectionEyebrow(p.accent),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),

        // Question prompt with gentle appearance animation
        AnimatedSwitcher(
          duration: animDuration,
          child: Align(
            key: ValueKey(q.id),
            alignment: Alignment.centerLeft,
            child: Text(
              q.prompt,
              style: BrainTypography.questionPrompt(p.inkPrimary),
            ),
          ),
        ),
        const SizedBox(height: 20),

        // Procedural illustration when present (auto-hides if null/text-only)
        VisualPuzzleView(question: q),
        if (q.visual == null) const SizedBox(height: 6),

        // Revealed hints (if any)
        AnimatedSize(
          duration: animDuration,
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: revealedCount > 0
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 1; i <= revealedCount; i++) ...[
                      _HintBox(
                        index: i,
                        text: q.hintAt(i),
                      ),
                      const SizedBox(height: 12),
                    ],
                    const SizedBox(height: 12),
                  ],
                )
              : const SizedBox.shrink(),
        ),

        // Interactive input OR solved "Think Again" state
        AnimatedSwitcher(
          duration: animDuration,
          child: _isSolved
              ? _buildSolvedSection(context, p, q, reducedMotion)
              : _buildInputSection(
                  context,
                  p,
                  q,
                  revealedCount,
                  hintsRemaining,
                ),
        ),
      ],
    );
  }

  Widget _buildInputSection(
    BuildContext context,
    BrainPalette p,
    Question q,
    int revealedCount,
    int hintsRemaining,
  ) {
    final isNumeric = q.inputType == AnswerInputType.numeric;
    final canRevealMore = revealedCount < 2;
    final hintButtonLabel = !canRevealMore
        ? 'All Hints Shown'
        : 'Hint ($hintsRemaining)';

    return Column(
      key: const ValueKey('input_section'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (q.interaction != null)
          InteractivePuzzleView(
            spec: q.interaction!,
            state: _interactiveState ??
                VisualInteractionEngine.initialState(q.interaction!),
            enabled: !_isSolved,
            onChanged: (nextState) {
              setState(() {
                _interactiveState = nextState;
                _inlineFeedback = null;
              });
            },
          )
        else
          TextField(
            controller: _answerController,
            focusNode: _inputFocusNode,
            keyboardType: isNumeric
                ? const TextInputType.numberWithOptions(
                    signed: true,
                    decimal: true,
                  )
                : TextInputType.text,
            textInputAction: TextInputAction.done,
            autocorrect: !isNumeric,
            onSubmitted: (_) => _submitAnswer(),
            onChanged: (_) {
              if (_inlineFeedback != null) {
                setState(() => _inlineFeedback = null);
              }
            },
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w500,
              color: p.inkPrimary,
            ),
            decoration: InputDecoration(
              hintText: isNumeric ? 'Enter a number...' : 'Type your answer...',
            ),
          ),
        if (_inlineFeedback != null) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              color: _isValidationWarning ? p.surface : p.errorSoft,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: _isValidationWarning
                    ? p.divider
                    : p.error.withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  _isValidationWarning
                      ? Icons.info_outline
                      : Icons.refresh_outlined,
                  size: 18,
                  color: _isValidationWarning ? p.inkSecondary : p.error,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _inlineFeedback!,
                    style: TextStyle(
                      fontSize: 14,
                      color: _isValidationWarning ? p.inkPrimary : p.error,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              flex: 3,
              child: FilledButton(
                onPressed: _submitAnswer,
                child: const Text('Submit'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
                ),
                onPressed: _requestHint,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(hintButtonLabel),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          hintsRemaining == 0 && canRevealMore
              ? 'Daily hint allowance reached. Resets at midnight.'
              : q.interaction != null
                  ? 'Complete the interaction above and press Submit.'
                  : isNumeric
                      ? 'Enter the numerical value and press Submit.'
                      : 'Short, direct answers work best.',
          style: BrainTypography.caption(p.inkMuted),
        ),
      ],
    );
  }

  Widget _buildSolvedSection(
    BuildContext context,
    BrainPalette p,
    Question q,
    bool reducedMotion,
  ) {
    final msg = _positiveMessages[q.id.hashCode.abs() % _positiveMessages.length];
    final isDailyLast = widget.mode == PlayMode.daily &&
        (widget.progressService.progress.dailyChallenge?.isCompleted ?? false);

    return Column(
      key: const ValueKey('solved_section'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(begin: reducedMotion ? 1.0 : 0.94, end: 1.0),
          duration: reducedMotion
              ? Duration.zero
              : const Duration(milliseconds: 260),
          curve: Curves.easeOutBack,
          builder: (context, scale, child) {
            return Transform.scale(scale: scale, child: child);
          },
          child: Container(
            padding: const EdgeInsets.all(16),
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
                    Icon(Icons.check_circle_outline, color: p.success, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        msg,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: p.success,
                        ),
                      ),
                    ),
                    if (_wasFirstTry)
                      Text(
                        'First Try',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: p.success,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'Answer: ${q.correctAnswer}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: p.inkPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        const HairlineDivider(),
        const SizedBox(height: 20),
        Text(
          'THINK AGAIN',
          style: BrainTypography.sectionEyebrow(p.accent),
        ),
        const SizedBox(height: 10),
        Text(
          q.explanation,
          style: BrainTypography.body(p.inkPrimary),
        ),
        const SizedBox(height: 28),
        FilledButton(
          onPressed: _nextQuestion,
          child: Text(isDailyLast ? 'View Daily Summary' : 'Next Question'),
        ),
      ],
    );
  }
}

class _HintBox extends StatelessWidget {
  const _HintBox({required this.index, required this.text});

  final int index;
  final String text;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      decoration: BoxDecoration(
        color: p.surfaceElevated,
        border: Border(
          left: BorderSide(color: p.accent, width: 3),
          top: BorderSide(color: p.divider, width: 0.8),
          right: BorderSide(color: p.divider, width: 0.8),
          bottom: BorderSide(color: p.divider, width: 0.8),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'HINT $index',
            style: BrainTypography.sectionEyebrow(p.inkSecondary),
          ),
          const SizedBox(height: 4),
          Text(
            text,
            style: BrainTypography.body(p.inkPrimary),
          ),
        ],
      ),
    );
  }
}

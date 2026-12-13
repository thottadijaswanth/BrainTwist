import 'package:braintwist/app/theme/app_theme.dart';
import 'package:braintwist/data/question_bank/lateral_questions.dart';
import 'package:braintwist/data/question_bank/tricky_questions.dart';
import 'package:braintwist/engines/math_puzzle_engine.dart';
import 'package:braintwist/engines/sequence_puzzle_engine.dart';
import 'package:braintwist/engines/visual_interaction_engine.dart';
import 'package:braintwist/engines/visual_puzzle_engine.dart';
import 'package:braintwist/features/gameplay/gameplay_screen.dart';
import 'package:braintwist/models/interaction_spec.dart';
import 'package:braintwist/models/question.dart';
import 'package:braintwist/models/visual_spec.dart';
import 'package:braintwist/services/progress_service.dart';
import 'package:braintwist/services/storage_service.dart';
import 'package:braintwist/widgets/interactive_puzzle_view.dart';
import 'package:braintwist/widgets/visual_puzzle_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Widget wrapWithTheme(Widget child) {
    return MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );
  }

  group('VisualPuzzleEngine Validation & Sanitization', () {
    test('Rejects invalid numberGrid/sequenceDiagram and replaces with contextual visual (never text-only)', () {
      const brokenGridQuestion = Question(
        id: 'broken_grid',
        category: PuzzleCategory.mathematicalPuzzles,
        prompt: 'Find the missing number between 4 and 8.',
        difficulty: DifficultyStage.easy,
        correctAnswer: '6',
        acceptedAnswers: ['6'],
        inputType: AnswerInputType.numeric,
        hint1: 'h1',
        hint2: 'h2',
        explanation: 'exp',
        source: QuestionSource.generated,
        visual: VisualSpec(
          type: VisualType.numberGrid,
          rows: 3,
          columns: 3,
          gridCells: [
            ['1', '2'], // mismatched column count
            ['4', '5', '6'],
          ],
        ),
      );
      expect(VisualPuzzleEngine.isValid(brokenGridQuestion), isFalse);
      final sanitizedGrid = VisualPuzzleEngine.ensureVisual(brokenGridQuestion);
      expect(sanitizedGrid.visual, isNotNull);
      expect(VisualPuzzleEngine.isValid(sanitizedGrid), isTrue);

      const mismatchedSeqQuestion = Question(
        id: 'broken_seq',
        category: PuzzleCategory.sequencePuzzles,
        prompt: '2, 4, 8, 16, 32, ?',
        difficulty: DifficultyStage.beginner,
        correctAnswer: '64',
        acceptedAnswers: ['64'],
        inputType: AnswerInputType.numeric,
        hint1: 'h1',
        hint2: 'h2',
        explanation: 'exp',
        source: QuestionSource.generated,
        generationMetadata: {
          'terms': [2, 4, 8, 16, 32],
        },
        visual: VisualSpec(
          type: VisualType.sequenceDiagram,
          sequenceNodes: [
            VisualSequenceNode(text: '2'),
            VisualSequenceNode(text: '999'), // mismatch!
            VisualSequenceNode(text: '8'),
            VisualSequenceNode(text: '16'),
            VisualSequenceNode(text: '32'),
            VisualSequenceNode(text: '?', isMissing: true),
          ],
        ),
      );
      expect(VisualPuzzleEngine.isValid(mismatchedSeqQuestion), isFalse);
      final fixedSeq = VisualPuzzleEngine.ensureVisual(mismatchedSeqQuestion);
      expect(fixedSeq.visual, isNotNull);
      expect(fixedSeq.visual!.sequenceNodes![1].text, '4');
      expect(VisualPuzzleEngine.isValid(fixedSeq), isTrue);

      const legacyNoVisual = Question(
        id: 'legacy_q',
        category: PuzzleCategory.lateralThinking,
        prompt: 'A man sees three apples on a table.',
        difficulty: DifficultyStage.beginner,
        correctAnswer: '2',
        acceptedAnswers: ['2'],
        inputType: AnswerInputType.numeric,
        hint1: 'h1',
        hint2: 'h2',
        explanation: 'exp',
        source: QuestionSource.curated,
      );
      expect(VisualPuzzleEngine.isValid(legacyNoVisual), isFalse);
      final upgraded = VisualPuzzleEngine.ensureVisual(legacyNoVisual);
      expect(upgraded.visual, isNotNull);
      expect(VisualPuzzleEngine.isValid(upgraded), isTrue);
    });

    test('Question JSON round-trip preserves visual and interaction specs', () {
      final interactiveQ =
          trickyQuestionBank.firstWhere((q) => q.id == 'tricky_049');
      final decoded = Question.fromJson(interactiveQ.toJson());
      expect(decoded.id, interactiveQ.id);
      expect(decoded.isInteractive, isTrue);
      expect(decoded.interaction!.type, InteractionType.selectOne);
      expect(decoded.interaction!.items.length, 4);
      expect(decoded.interaction!.correctAnswerIds, ['glass_c']);

      final visualQ =
          lateralQuestionBank.firstWhere((q) => q.id == 'lateral_035');
      final decodedVisual = Question.fromJson(visualQ.toJson());
      expect(decodedVisual.visual, isNotNull);
      expect(decodedVisual.visual!.elements.length, 3);
    });
  });

  group('VisualInteractionEngine Logic', () {
    test('Validates selectOne, selectMultiple, reorderSequence, and placeIntoTargets',
        () {
      // selectOne
      final qSelectOne =
          trickyQuestionBank.firstWhere((q) => q.id == 'tricky_049');
      var state = VisualInteractionEngine.initialState(qSelectOne.interaction!);
      expect(
        VisualInteractionEngine.validate(qSelectOne.interaction!, state).isEmpty,
        isTrue,
      );
      expect(
        VisualInteractionEngine.validate(
          qSelectOne.interaction!,
          state.copyWith(selectedIds: {'glass_a'}),
        ).isCorrect,
        isFalse,
      );
      expect(
        VisualInteractionEngine.validate(
          qSelectOne.interaction!,
          state.copyWith(selectedIds: {'glass_c'}),
        ).isCorrect,
        isTrue,
      );

      // selectMultiple
      final qMulti = trickyQuestionBank.firstWhere((q) => q.id == 'tricky_053');
      expect(
        VisualInteractionEngine.validate(
          qMulti.interaction!,
          const InteractiveAnswerState(selectedIds: {'c_b'}),
        ).isCorrect,
        isFalse,
      );
      expect(
        VisualInteractionEngine.validate(
          qMulti.interaction!,
          const InteractiveAnswerState(selectedIds: {'c_b', 'c_d'}),
        ).isCorrect,
        isTrue,
      );

      // reorderSequence
      final qOrder = trickyQuestionBank.firstWhere((q) => q.id == 'tricky_051');
      final initOrder = VisualInteractionEngine.initialState(qOrder.interaction!);
      expect(
        VisualInteractionEngine.validate(qOrder.interaction!, initOrder).isCorrect,
        isFalse,
      );
      expect(
        VisualInteractionEngine.validate(
          qOrder.interaction!,
          initOrder.copyWith(
            orderedIds: ['item_glass', 'item_bottle', 'item_jar'],
          ),
        ).isCorrect,
        isTrue,
      );

      // placeIntoTargets
      final qTargets = trickyQuestionBank.firstWhere((q) => q.id == 'tricky_054');
      expect(
        VisualInteractionEngine.validate(
          qTargets.interaction!,
          const InteractiveAnswerState(
            targetAssignments: {'shelf_a': 'w_2', 'shelf_b': 'w_8'},
          ),
        ).isEmpty,
        isTrue,
      );
      expect(
        VisualInteractionEngine.validate(
          qTargets.interaction!,
          const InteractiveAnswerState(
            targetAssignments: {
              'shelf_a': 'w_2',
              'shelf_b': 'w_8',
              'shelf_c': 'w_5',
            },
          ),
        ).isCorrect,
        isTrue,
      );
    });
  });

  group('Visual & Interactive Widget Rendering', () {
    testWidgets('VisualPuzzleView renders 100% of curated & generated visuals without layout exceptions',
        (tester) async {
      // 1. Even a legacy question without visual receives a contextual CustomPaint visual
      const legacyNoVisual = Question(
        id: 'legacy_render',
        category: PuzzleCategory.trickyQuestions,
        prompt: 'A clock reads 3:15.',
        difficulty: DifficultyStage.beginner,
        correctAnswer: '7.5',
        acceptedAnswers: ['7.5'],
        inputType: AnswerInputType.numeric,
        hint1: 'h1',
        hint2: 'h2',
        explanation: 'exp',
        source: QuestionSource.curated,
      );
      await tester.pumpWidget(wrapWithTheme(VisualPuzzleView(question: legacyNoVisual)));
      expect(
        find.descendant(
          of: find.byType(VisualPuzzleView),
          matching: find.byType(CustomPaint),
        ),
        findsOneWidget,
      );

      // 2. Render every curated Tricky & Lateral visual
      for (final q in [...trickyQuestionBank, ...lateralQuestionBank]) {
        await tester.pumpWidget(wrapWithTheme(VisualPuzzleView(question: q)));
        expect(
          find.descendant(
            of: find.byType(VisualPuzzleView),
            matching: find.byType(CustomPaint),
          ),
          findsOneWidget,
          reason: '${q.id} failed to render VisualPuzzleView',
        );
        expect(tester.takeException(), isNull, reason: q.id);
      }

      // 3. Render generated Math & Sequence visuals across all difficulty stages
      for (final stage in DifficultyStage.values) {
        final mathQ = MathPuzzleEngine.generate(difficulty: stage, seed: 42);
        await tester.pumpWidget(wrapWithTheme(VisualPuzzleView(question: mathQ)));
        expect(tester.takeException(), isNull);

        final seqQ = SequencePuzzleEngine.generate(difficulty: stage, seed: 42);
        await tester.pumpWidget(wrapWithTheme(VisualPuzzleView(question: seqQ)));
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('Interactive selectOne puzzle solves and persists via GameplayScreen',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      final storage = await StorageService.create();
      final q = trickyQuestionBank.firstWhere((e) => e.id == 'tricky_049');

      // Seed active main question directly as interactive tricky_049
      final baseService = ProgressService(storage);
      await storage.saveProgress(
        baseService.progress.copyWith(activeMainQuestion: q),
      );
      final service = ProgressService(storage);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: GameplayScreen(
            progressService: service,
            mode: PlayMode.main,
          ),
        ),
      );
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pumpAndSettle();

      expect(find.text('Glass C'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);

      // Tap wrong glass first
      await tester.ensureVisible(find.text('Glass A'));
      await tester.tap(find.text('Glass A'));
      await tester.pump();
      await tester.ensureVisible(find.text('Submit'));
      await tester.tap(find.text('Submit'));
      await tester.pump();
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pumpAndSettle();
      expect(find.textContaining('Not quite'), findsOneWidget);

      // Tap correct glass C
      await tester.ensureVisible(find.text('Glass C'));
      await tester.tap(find.text('Glass C'));
      await tester.pump();
      await tester.ensureVisible(find.text('Submit'));
      await tester.tap(find.text('Submit'));
      await tester.pump();
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pumpAndSettle();

      expect(find.text('THINK AGAIN'), findsOneWidget);
      expect(service.progress.totalCompleted, 1);
      expect(service.progress.currentLevel, 2);
    });

    testWidgets('Interactive reorderSequence and placeIntoTargets widgets work via touch',
        (tester) async {
      // Reorder sequence via arrow buttons
      final qOrder = trickyQuestionBank.firstWhere((e) => e.id == 'tricky_051');
      var orderState =
          VisualInteractionEngine.initialState(qOrder.interaction!);

      await tester.pumpWidget(
        wrapWithTheme(
          StatefulBuilder(
            builder: (context, setState) {
              return InteractivePuzzleView(
                spec: qOrder.interaction!,
                state: orderState,
                enabled: true,
                onChanged: (next) => setState(() => orderState = next),
              );
            },
          ),
        ),
      );

      // Initial order: [item_jar, item_glass, item_bottle]
      // Move item_jar down twice to reach [item_glass, item_bottle, item_jar]
      await tester.tap(find.byTooltip('Move down').first);
      await tester.pump();
      await tester.tap(find.byTooltip('Move down').at(1));
      await tester.pump();
      expect(
        VisualInteractionEngine.validate(qOrder.interaction!, orderState)
            .isCorrect,
        isTrue,
      );

      // PlaceIntoTargets via tap-chip-then-tap-target
      final qPlace = trickyQuestionBank.firstWhere((e) => e.id == 'tricky_054');
      var placeState =
          VisualInteractionEngine.initialState(qPlace.interaction!);

      await tester.pumpWidget(
        wrapWithTheme(
          StatefulBuilder(
            builder: (context, setState) {
              return InteractivePuzzleView(
                spec: qPlace.interaction!,
                state: placeState,
                enabled: true,
                onChanged: (next) => setState(() => placeState = next),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('2 kg Box'));
      await tester.pump();
      await tester.tap(find.text('Shelf A (Not heaviest)'));
      await tester.pump();

      await tester.tap(find.text('8 kg Box'));
      await tester.pump();
      await tester.tap(find.text('Shelf B (> Shelf C)'));
      await tester.pump();

      await tester.tap(find.text('5 kg Box'));
      await tester.pump();
      await tester.tap(find.text('Shelf C (Not lightest)'));
      await tester.pump();

      expect(
        VisualInteractionEngine.validate(qPlace.interaction!, placeState)
            .isCorrect,
        isTrue,
      );
    });
  });
}

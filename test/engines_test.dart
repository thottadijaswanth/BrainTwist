import 'package:braintwist/data/question_bank/lateral_questions.dart';
import 'package:braintwist/data/question_bank/tricky_questions.dart';
import 'package:braintwist/engines/answer_validator.dart';
import 'package:braintwist/engines/difficulty_manager.dart';
import 'package:braintwist/engines/math_puzzle_engine.dart';
import 'package:braintwist/engines/question_manager.dart';
import 'package:braintwist/engines/sequence_puzzle_engine.dart';
import 'package:braintwist/engines/visual_puzzle_engine.dart';
import 'package:braintwist/models/question.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Curated Question Banks', () {
    test('Tricky and Lateral banks have unique IDs and cover all stages', () {
      final allCurated = [...trickyQuestionBank, ...lateralQuestionBank];
      final ids = allCurated.map((q) => q.id).toSet();
      expect(ids.length, allCurated.length);
      expect(trickyQuestionBank.length, 54);
      expect(lateralQuestionBank.length, 52);

      for (final stage in DifficultyStage.values) {
        expect(
          trickyQuestionBank.where((q) => q.difficulty == stage).length,
          greaterThanOrEqualTo(6),
        );
        expect(
          lateralQuestionBank.where((q) => q.difficulty == stage).length,
          greaterThanOrEqualTo(6),
        );
      }
    });

    test('Every curated question passes validation on its own canonical and accepted answers', () {
      for (final q in [...trickyQuestionBank, ...lateralQuestionBank]) {
        expect(q.prompt.trim(), isNotEmpty, reason: q.id);
        expect(q.hint1.trim(), isNotEmpty, reason: q.id);
        expect(q.hint2.trim(), isNotEmpty, reason: q.id);
        expect(q.explanation.trim(), isNotEmpty, reason: q.id);
        expect(q.acceptedAnswers, isNotEmpty, reason: q.id);
        expect(q.visual, isNotNull, reason: '${q.id} must have a visual');
        expect(VisualPuzzleEngine.isValid(q), isTrue,
            reason: '${q.id} visual/interaction failed validation');

        if (!q.isInteractive) {
          final canonical = AnswerValidator.validate(q, q.correctAnswer);
          expect(canonical.isCorrect, isTrue,
              reason:
                  '${q.id} canonical "${q.correctAnswer}" failed validation');

          for (final alt in q.acceptedAnswers) {
            final res = AnswerValidator.validate(q, alt);
            expect(res.isCorrect, isTrue,
                reason: '${q.id} accepted "$alt" failed validation');
          }
        }
      }
    });
  });

  group('MathPuzzleEngine', () {
    test('Generates valid deterministic questions across all difficulty stages', () {
      for (final stage in DifficultyStage.values) {
        for (var seed = 100; seed < 130; seed++) {
          final q1 = MathPuzzleEngine.generate(difficulty: stage, seed: seed);
          final q2 = MathPuzzleEngine.generate(difficulty: stage, seed: seed);

          expect(q1.category, PuzzleCategory.mathematicalPuzzles);
          expect(q1.source, QuestionSource.generated);
          expect(q1.inputType, AnswerInputType.numeric);
          expect(q1.visual, isNotNull, reason: '${q1.id} missing visual');
          expect(VisualPuzzleEngine.isValid(q1), isTrue, reason: q1.id);
          expect(MathPuzzleEngine.isValidMathQuestion(q1), isTrue);
          expect(q1.prompt, q2.prompt);
          expect(q1.correctAnswer, q2.correctAnswer);
          expect(q1.explanation, q2.explanation);
          expect(AnswerValidator.validate(q1, q1.correctAnswer).isCorrect, isTrue);
        }
      }
    });

    test('Rejects invalid math outputs', () {
      const invalidEmpty = Question(
        id: 'bad1',
        category: PuzzleCategory.mathematicalPuzzles,
        prompt: '',
        difficulty: DifficultyStage.easy,
        correctAnswer: '10',
        acceptedAnswers: ['10'],
        inputType: AnswerInputType.numeric,
        hint1: 'h1',
        hint2: 'h2',
        explanation: 'exp',
        source: QuestionSource.generated,
      );
      const invalidNonNumeric = Question(
        id: 'bad2',
        category: PuzzleCategory.mathematicalPuzzles,
        prompt: 'What is 2 + 2?',
        difficulty: DifficultyStage.easy,
        correctAnswer: 'not-a-number',
        acceptedAnswers: ['4'],
        inputType: AnswerInputType.numeric,
        hint1: 'h1',
        hint2: 'h2',
        explanation: 'exp',
        source: QuestionSource.generated,
      );
      expect(MathPuzzleEngine.isValidMathQuestion(invalidEmpty), isFalse);
      expect(MathPuzzleEngine.isValidMathQuestion(invalidNonNumeric), isFalse);
    });
  });

  group('SequencePuzzleEngine', () {
    test('Generates valid deterministic sequences across all difficulty stages', () {
      for (final stage in DifficultyStage.values) {
        for (var seed = 200; seed < 230; seed++) {
          final q1 = SequencePuzzleEngine.generate(difficulty: stage, seed: seed);
          final q2 = SequencePuzzleEngine.generate(difficulty: stage, seed: seed);

          expect(q1.category, PuzzleCategory.sequencePuzzles);
          expect(q1.source, QuestionSource.generated);
          expect(VisualPuzzleEngine.isValid(q1), isTrue);
          expect(q1.visual, isNotNull);
          expect(q1.prompt, q2.prompt);
          expect(q1.correctAnswer, q2.correctAnswer);
          expect(q1.explanation, q2.explanation);

          if (!q1.isInteractive) {
            expect(q1.inputType, AnswerInputType.numeric);
            expect(int.tryParse(q1.correctAnswer), isNotNull);
            expect(AnswerValidator.validate(q1, q1.correctAnswer).isCorrect, isTrue);

            final metaTerms = q1.generationMetadata?['terms'];
            if (metaTerms is List<dynamic>) {
              expect(metaTerms.length, greaterThanOrEqualTo(5));
              expect(metaTerms.toSet().length, greaterThan(1));
              expect(
                q1.visual!.sequenceNodes!.length,
                metaTerms.length + 1,
              );
            }
          } else {
            expect(q1.interaction!.items.length, greaterThanOrEqualTo(3));
          }
        }
      }
    });

    test('Rejects degenerate or invalid sequences', () {
      expect(SequencePuzzleEngine.isValidTerms([1, 2, 3, 4], 5), isFalse);
      expect(SequencePuzzleEngine.isValidTerms([5, 5, 5, 5, 5], 5), isFalse);
      expect(
          SequencePuzzleEngine.isValidTerms([1, 2, 3, 4, 5], 5000000), isFalse);
      expect(SequencePuzzleEngine.isValidTerms([2, 4, 8, 16, 32], 64), isTrue);
    });
  });

  group('DifficultyManager & Endless Progression', () {
    test('Exactly four puzzle categories exist', () {
      expect(PuzzleCategory.values.length, 4);
    });

    test('Every 4-level block contains all four categories deterministically', () {
      for (var block = 0; block < 25; block++) {
        final base = block * 4 + 1;
        final cats = {
          DifficultyManager.categoryForMainLevel(base),
          DifficultyManager.categoryForMainLevel(base + 1),
          DifficultyManager.categoryForMainLevel(base + 2),
          DifficultyManager.categoryForMainLevel(base + 3),
        };
        expect(cats.length, 4);
      }
    });

    test('Endless progression continues smoothly past level 10000', () {
      for (final lvl in [1, 15, 50, 250, 1000, 10500]) {
        final q1 = QuestionManager.getForMainLevel(level: lvl);
        final q2 = QuestionManager.getForMainLevel(level: lvl);
        expect(q1.id, q2.id);
        expect(q1.prompt, q2.prompt);
        expect(q1.correctAnswer, q2.correctAnswer);
      }
    });

    test('Difficulty scales cleanly from Beginner to Master', () {
      expect(DifficultyManager.stageForMainLevel(1), DifficultyStage.beginner);
      expect(DifficultyManager.stageForMainLevel(12), DifficultyStage.easy);
      expect(DifficultyManager.stageForMainLevel(25), DifficultyStage.medium);
      expect(DifficultyManager.stageForMainLevel(55), DifficultyStage.hard);
      expect(DifficultyManager.stageForMainLevel(85), DifficultyStage.expert);
      expect(DifficultyManager.stageForMainLevel(120), DifficultyStage.master);
    });
  });
}

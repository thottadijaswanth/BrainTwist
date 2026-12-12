import 'package:braintwist/engines/answer_validator.dart';
import 'package:braintwist/models/question.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const numericQuestion = Question(
    id: 'num_1',
    category: PuzzleCategory.mathematicalPuzzles,
    prompt: 'What is 6 × 7?',
    difficulty: DifficultyStage.beginner,
    correctAnswer: '42',
    acceptedAnswers: ['42'],
    inputType: AnswerInputType.numeric,
    hint1: 'Multiply 6 by 7.',
    hint2: '40 + 2.',
    explanation: '6 × 7 = 42.',
    source: QuestionSource.generated,
  );

  const thousandQuestion = Question(
    id: 'num_2',
    category: PuzzleCategory.sequencePuzzles,
    prompt: 'What is next?',
    difficulty: DifficultyStage.hard,
    correctAnswer: '1000',
    acceptedAnswers: ['1000'],
    inputType: AnswerInputType.numeric,
    hint1: 'Multiply by 10.',
    hint2: 'One thousand.',
    explanation: '100 × 10 = 1000.',
    source: QuestionSource.generated,
  );

  const textQuestion = Question(
    id: 'txt_1',
    category: PuzzleCategory.lateralThinking,
    prompt: 'What becomes wetter the more it dries?',
    difficulty: DifficultyStage.beginner,
    correctAnswer: 'A towel',
    acceptedAnswers: ['towel', 'a towel', 'bath towel'],
    inputType: AnswerInputType.text,
    hint1: 'Used after a shower.',
    hint2: 'Absorbs water.',
    explanation: 'A towel gets wetter as it dries you.',
    source: QuestionSource.curated,
  );

  group('AnswerValidator', () {
    test('Rejects empty and whitespace-only input cleanly', () {
      for (final empty in ['', '   ', '\n\t ']) {
        final res = AnswerValidator.validate(numericQuestion, empty);
        expect(res.isEmpty, isTrue);
        expect(res.isCorrect, isFalse);
      }
    });

    test('Validates equivalent numeric formats', () {
      for (final valid in ['42', ' 42 ', '42.0', '42.00', '+42', 'forty-two', 'forty two']) {
        expect(
          AnswerValidator.validate(numericQuestion, valid).isCorrect,
          isTrue,
          reason: '"$valid" should match 42',
        );
      }
      expect(
        AnswerValidator.validate(thousandQuestion, '1,000').isCorrect,
        isTrue,
      );
      expect(
        AnswerValidator.validate(thousandQuestion, '1000.0').isCorrect,
        isTrue,
      );
    });

    test('Rejects incorrect numeric answers', () {
      for (final wrong in ['41', '42.5', '-42', 'zero', '420']) {
        final res = AnswerValidator.validate(numericQuestion, wrong);
        expect(res.isEmpty, isFalse);
        expect(res.isCorrect, isFalse);
      }
    });

    test('Validates text variations, capitalization, articles, and punctuation', () {
      for (final valid in ['towel', 'TOWEL', 'A Towel!', '  the   towel. ', 'Bath Towel']) {
        expect(
          AnswerValidator.validate(textQuestion, valid).isCorrect,
          isTrue,
          reason: '"$valid" should match A towel',
        );
      }
    });

    test('Rejects incorrect text answers without overly permissive matching', () {
      for (final wrong in ['not a towel', 'a sponge', 'water', 'something about a towel maybe']) {
        expect(
          AnswerValidator.validate(textQuestion, wrong).isCorrect,
          isFalse,
          reason: '"$wrong" should NOT falsely match',
        );
      }
    });
  });
}

import 'package:braintwist/core/constants/app_constants.dart';
import 'package:braintwist/engines/hint_manager.dart';
import 'package:braintwist/engines/question_manager.dart';
import 'package:braintwist/models/achievement.dart';
import 'package:braintwist/models/player_progress.dart';
import 'package:braintwist/models/question.dart';
import 'package:braintwist/services/daily_challenge_service.dart';
import 'package:braintwist/services/progress_service.dart';
import 'package:braintwist/services/storage_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('HintManager', () {
    const sampleQuestion = Question(
      id: 'hint_q1',
      category: PuzzleCategory.sequencePuzzles,
      prompt: '2, 4, 8, 16, ?',
      difficulty: DifficultyStage.beginner,
      correctAnswer: '32',
      acceptedAnswers: ['32'],
      inputType: AnswerInputType.numeric,
      hint1: 'Hint one',
      hint2: 'Hint two',
      explanation: 'Powers of 2.',
      source: QuestionSource.generated,
    );

    const otherQuestions = [
      Question(
        id: 'hint_q2',
        category: PuzzleCategory.mathematicalPuzzles,
        prompt: '1+1?',
        difficulty: DifficultyStage.beginner,
        correctAnswer: '2',
        acceptedAnswers: ['2'],
        inputType: AnswerInputType.numeric,
        hint1: 'h1',
        hint2: 'h2',
        explanation: 'e',
        source: QuestionSource.generated,
      ),
      Question(
        id: 'hint_q3',
        category: PuzzleCategory.mathematicalPuzzles,
        prompt: '2+2?',
        difficulty: DifficultyStage.beginner,
        correctAnswer: '4',
        acceptedAnswers: ['4'],
        inputType: AnswerInputType.numeric,
        hint1: 'h1',
        hint2: 'h2',
        explanation: 'e',
        source: QuestionSource.generated,
      ),
    ];

    test('Allows strictly 5 hints per day, never negative, and resets at local midnight', () {
      var now = DateTime(2026, 12, 12, 10, 0);
      var progress = const PlayerProgress();
      expect(HintManager.remainingHints(progress, now: now), 5);

      // Reveal hint 1 and 2 on sampleQuestion -> deducts 2 hints
      var out = HintManager.requestNextHint(progress, sampleQuestion, now: now);
      expect(out.status, HintRequestStatus.revealed);
      expect(out.revealedLevel, 1);
      progress = out.updatedProgress;
      expect(HintManager.remainingHints(progress, now: now), 4);

      out = HintManager.requestNextHint(progress, sampleQuestion, now: now);
      expect(out.status, HintRequestStatus.revealed);
      expect(out.revealedLevel, 2);
      progress = out.updatedProgress;
      expect(HintManager.remainingHints(progress, now: now), 3);

      // Re-requesting already revealed hints does NOT charge again
      out = HintManager.requestNextHint(progress, sampleQuestion, now: now);
      expect(out.status, HintRequestStatus.alreadyRevealed);
      progress = out.updatedProgress;
      expect(HintManager.remainingHints(progress, now: now), 3);

      // Use remaining 3 hints on other questions
      out = HintManager.requestNextHint(progress, otherQuestions[0], now: now);
      progress = out.updatedProgress;
      out = HintManager.requestNextHint(progress, otherQuestions[0], now: now);
      progress = out.updatedProgress;
      out = HintManager.requestNextHint(progress, otherQuestions[1], now: now);
      progress = out.updatedProgress;
      expect(HintManager.remainingHints(progress, now: now), 0);

      // Next request is exhausted and count never goes negative
      out = HintManager.requestNextHint(progress, otherQuestions[1], now: now);
      expect(out.status, HintRequestStatus.exhausted);
      expect(HintManager.remainingHints(out.updatedProgress, now: now), 0);

      // Midnight rollover resets to 5 without accumulation
      final nextDay = DateTime(2026, 12, 13, 0, 1);
      expect(HintManager.remainingHints(out.updatedProgress, now: nextDay), 5);
    });
  });

  group('DailyChallengeService', () {
    test('Generates exactly 4 deterministic questions, one per category', () {
      final qDay1a = QuestionManager.getDailyChallengeQuestions('2026-12-12');
      final qDay1b = QuestionManager.getDailyChallengeQuestions('2026-12-12');
      final qDay2 = QuestionManager.getDailyChallengeQuestions('2026-12-13');

      expect(qDay1a.length, AppConstants.dailyQuestionCount);
      expect(
        qDay1a.map((q) => q.category).toList(),
        PuzzleCategory.values,
      );
      for (var i = 0; i < 4; i++) {
        expect(qDay1a[i].id, qDay1b[i].id);
        expect(qDay1a[i].prompt, qDay1b[i].prompt);
      }
      // Different day generates different set
      expect(
        qDay1a.map((q) => q.id).toList(),
        isNot(equals(qDay2.map((q) => q.id).toList())),
      );
    });

    test('Tracks completion and consecutive daily streaks accurately', () {
      final day1 = DateTime(2026, 12, 10, 9, 0);
      var p = DailyChallengeService.syncForDate(const PlayerProgress(), now: day1);
      for (var i = 0; i < 4; i++) {
        p = DailyChallengeService.markQuestionSolved(p, i, wasFirstTry: true, now: day1);
      }
      expect(p.dailyChallenge!.isCompleted, isTrue);
      expect(p.currentDailyStreak, 1);
      expect(p.longestDailyStreak, 1);

      // Next consecutive day
      final day2 = DateTime(2026, 12, 11, 9, 0);
      p = DailyChallengeService.syncForDate(p, now: day2);
      expect(p.currentDailyStreak, 1);
      for (var i = 0; i < 4; i++) {
        p = DailyChallengeService.markQuestionSolved(p, i, wasFirstTry: true, now: day2);
      }
      expect(p.currentDailyStreak, 2);
      expect(p.longestDailyStreak, 2);

      // Skip a day -> active streak resets to 0, longest remains 2
      final day4 = DateTime(2026, 12, 13, 9, 0);
      p = DailyChallengeService.syncForDate(p, now: day4);
      expect(p.currentDailyStreak, 0);
      expect(p.longestDailyStreak, 2);
    });
  });

  group('ProgressService Persistence, Stats & Achievements', () {
    test('Persists active question, hints, stats, and achievements across restarts', () async {
      SharedPreferences.setMockInitialValues({});
      var currentNow = DateTime(2026, 12, 12, 12, 0);
      final storage1 = await StorageService.create();
      final service1 = ProgressService(storage1, clock: () => currentNow);

      final q1 = await service1.ensureMainQuestion();
      await service1.requestHint(q1);
      expect(service1.remainingHints, 4);
      expect(service1.revealedHintsFor(q1.id), 1);

      // Simulate app restart
      final storage2 = await StorageService.create();
      final service2 = ProgressService(storage2, clock: () => currentNow);
      final restoredQ = await service2.ensureMainQuestion();
      expect(restoredQ.id, q1.id);
      expect(restoredQ.prompt, q1.prompt);
      expect(service2.remainingHints, 4);
      expect(service2.revealedHintsFor(q1.id), 1);

      // Solve 10 questions in a row on first try -> unlocks First Steps, Getting Started, Perfect Logic, Category Explorer!
      for (var i = 0; i < 10; i++) {
        final q = await service2.ensureMainQuestion();
        final res = await service2.submitAnswer(
          mode: PlayMode.main,
          question: q,
          rawInput: q.correctAnswer,
        );
        expect(res.validation.isCorrect, isTrue);
        expect(res.wasFirstTry, isTrue);
      }

      expect(service2.progress.totalCompleted, 10);
      expect(service2.progress.accuracyPercent, 100);
      expect(service2.progress.currentLevel, 11);
      expect(
        service2.progress.unlockedAchievements.containsKey(AchievementId.firstSteps.key),
        isTrue,
      );
      expect(
        service2.progress.unlockedAchievements.containsKey(AchievementId.gettingStarted.key),
        isTrue,
      );
      expect(
        service2.progress.unlockedAchievements.containsKey(AchievementId.perfectLogic.key),
        isTrue,
      );
      expect(
        service2.progress.unlockedAchievements.containsKey(AchievementId.categoryExplorer.key),
        isTrue,
      );

      // Reset progress clears stats and achievements but preserves today's hint usage
      await service2.resetProgress();
      expect(service2.progress.totalCompleted, 0);
      expect(service2.progress.currentLevel, 1);
      expect(service2.progress.unlockedAchievements, isEmpty);
      expect(service2.remainingHints, 4);
    });
  });
}

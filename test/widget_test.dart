import 'package:braintwist/app/app.dart';
import 'package:braintwist/services/progress_service.dart';
import 'package:braintwist/services/storage_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<ProgressService> createFreshService() async {
    SharedPreferences.setMockInitialValues({});
    final storage = await StorageService.create();
    return ProgressService(storage);
  }

  Future<void> flushAsyncAndSettle(WidgetTester tester) async {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pumpAndSettle();
  }

  testWidgets(
      'Home to Gameplay flow: wrong answer, hint, solve, Think Again, next level',
      (tester) async {
    final service = await createFreshService();
    await tester.pumpWidget(BrainTwistApp(progressService: service));
    await flushAsyncAndSettle(tester);

    expect(find.text('BrainTwist'), findsOneWidget);
    expect(find.text('Start Level 1'), findsOneWidget);
    expect(find.text('5/5 hints today'), findsOneWidget);

    await tester.tap(find.text('Start Level 1'));
    await flushAsyncAndSettle(tester);

    final q1 = service.progress.activeMainQuestion!;
    expect(find.text('Level 1'), findsOneWidget);

    // Submit empty answer
    await tester.ensureVisible(find.text('Submit'));
    await tester.tap(find.text('Submit'));
    await tester.pump();
    await flushAsyncAndSettle(tester);
    expect(find.textContaining('Please enter an answer'), findsOneWidget);

    // Submit wrong answer
    await tester.enterText(find.byType(TextField), 'obviously_wrong_xyz');
    await tester.pump();
    await tester.ensureVisible(find.text('Submit'));
    await tester.tap(find.text('Submit'));
    await tester.pump();
    await flushAsyncAndSettle(tester);
    expect(service.progress.totalAttempts, 1);
    expect(find.textContaining('Not quite'), findsOneWidget);
    expect(find.text('THINK AGAIN'), findsNothing);

    // Request Hint 1
    await tester.ensureVisible(find.text('Hint (5)'));
    await tester.tap(find.text('Hint (5)'));
    await flushAsyncAndSettle(tester);
    expect(find.text('HINT 1'), findsOneWidget);
    expect(find.text(q1.hint1), findsOneWidget);
    expect(find.text('Hint (4)'), findsOneWidget);

    // Submit correct answer
    await tester.enterText(find.byType(TextField), q1.correctAnswer);
    await tester.pump();
    await tester.ensureVisible(find.text('Submit'));
    await tester.tap(find.text('Submit'));
    await flushAsyncAndSettle(tester);

    expect(find.text('THINK AGAIN'), findsOneWidget);
    expect(find.text(q1.explanation), findsOneWidget);
    expect(find.text('Next Question'), findsOneWidget);
    expect(find.textContaining('Achievement Unlocked: First Steps'), findsOneWidget);

    // Let the 3s achievement SnackBar auto-dismiss, then advance to Level 2
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Next Question'));
    await tester.tap(find.text('Next Question'));
    await flushAsyncAndSettle(tester);
    expect(find.text('Level 2'), findsOneWidget);
  });

  testWidgets('Handles small screen size and open soft keyboard without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.view.resetViewInsets();
    });

    final service = await createFreshService();
    await tester.pumpWidget(BrainTwistApp(progressService: service));
    await flushAsyncAndSettle(tester);
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(find.text('Start Level 1'));
    await tester.tap(find.text('Start Level 1'));
    await flushAsyncAndSettle(tester);
    expect(tester.takeException(), isNull);

    // Simulate soft keyboard sliding up on a narrow 320px device
    tester.view.viewInsets = const FakeViewPadding(bottom: 240);
    await tester.pumpAndSettle();

    final longAnswer = 'a very long answer string ' * 6;
    await tester.enterText(find.byType(TextField), longAnswer);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'Navigates across Categories, Daily Challenge, Progress, Achievements, and Settings',
      (tester) async {
    final service = await createFreshService();
    await tester.pumpWidget(BrainTwistApp(progressService: service));
    await flushAsyncAndSettle(tester);

    // Categories
    await tester.tap(find.text('Categories'));
    await flushAsyncAndSettle(tester);
    expect(find.text('Tricky Questions'), findsOneWidget);
    expect(find.text('Mathematical Puzzles'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Lateral Thinking'), 200);
    expect(find.text('Sequence Puzzles'), findsOneWidget);
    expect(find.text('Lateral Thinking'), findsOneWidget);
    await tester.pageBack();
    await flushAsyncAndSettle(tester);

    // Daily Challenge
    await tester.tap(find.text('Daily Challenge'));
    await flushAsyncAndSettle(tester);
    expect(find.text('Four Puzzles for Today'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Begin Daily Challenge'), 200);
    expect(find.text('Begin Daily Challenge'), findsOneWidget);
    await tester.pageBack();
    await flushAsyncAndSettle(tester);

    // Progress & Statistics
    await tester.scrollUntilVisible(find.text('Progress & Statistics'), 200);
    await tester.tap(find.text('Progress & Statistics'));
    await flushAsyncAndSettle(tester);
    expect(find.text('OVERALL PERFORMANCE'), findsOneWidget);
    await tester.pageBack();
    await flushAsyncAndSettle(tester);

    // Achievements
    await tester.scrollUntilVisible(find.text('Achievements'), 200);
    await tester.tap(find.text('Achievements'));
    await flushAsyncAndSettle(tester);
    expect(find.text('0 of 8 Unlocked'), findsOneWidget);
    await tester.pageBack();
    await flushAsyncAndSettle(tester);

    // Settings + Reset Progress dialog
    await tester.ensureVisible(find.byTooltip('Settings'));
    await tester.tap(find.byTooltip('Settings'));
    await flushAsyncAndSettle(tester);
    expect(find.text('Sound Effects'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Reset Progress'), 200);
    await tester.tap(find.text('Reset Progress'));
    await flushAsyncAndSettle(tester);
    expect(find.text('Reset All Progress?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await flushAsyncAndSettle(tester);
    expect(find.text('Reset All Progress?'), findsNothing);
  });
}

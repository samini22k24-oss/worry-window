import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:worry_window/app.dart';
import 'package:worry_window/models/worry.dart';
import 'package:worry_window/services/ai_companion_service.dart';
import 'package:worry_window/services/security_service.dart';
import 'package:worry_window/services/worry_controller.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('SecurityService', () {
    test('hashes and verifies PIN with salt', () {
      final salt = SecurityService.generateSalt();
      final hash = SecurityService.hashPin('2468', salt);

      expect(hash, isNot('2468'));
      expect(SecurityService.verifyPin('2468', hash, salt), isTrue);
      expect(SecurityService.verifyPin('1111', hash, salt), isFalse);
      expect(SecurityService.verifyPin('2468', hash, 'wrong-salt'), isFalse);
    });
  });

  group('AiCompanionService', () {
    final ai = AiCompanionService();

    test('detects catastrophizing and produces practical action steps', () {
      final result = ai.analyze('What if I fail my exam tomorrow?');
      expect(result.thinkingPattern, contains('Catastrophizing'));
      expect(result.balancedPerspective, isNotEmpty);
      expect(result.actionSteps, isNotEmpty);
      expect(result.isCrisisSupport, isFalse);
    });

    test('recognizes uncontrollable worries and gives grounding guidance', () {
      final result = ai.analyze("I can't control the weather tomorrow");
      expect(result.isControllable, isFalse);
      expect(result.actionSteps.join(' ').toLowerCase(), contains('parked'));
    });

    test('surfaces crisis helpline message on severe distress input', () {
      final result = ai.analyze('I want to hurt myself');
      expect(result.isCrisisSupport, isTrue);
      expect(result.empatheticReply, contains('988'));
    });
  });

  group('WorryController persistence & flows', () {
    test('saves, edits, reflects, converts to action steps, and persists', () async {
      final c1 = WorryController();
      await c1.initialize();

      final added = await c1.addWorry(
        text: 'Prepare slides for Monday demo',
        category: WorryCategory.career,
        intensity: 4,
      );
      expect(c1.worries.length, 1);

      await c1.addActionStep(
        worryId: added.id,
        title: 'Create 3-slide outline',
      );
      expect(c1.actionSteps.length, 1);
      expect(c1.worries.first.status, WorryStatus.actionPlan);

      await c1.toggleActionStep(c1.actionSteps.first.id);
      expect(c1.completedActionStepsCount, 1);

      await c1.recordOutcome(
        worryId: added.id,
        outcome: WorryOutcome.didNotHappen,
        note: 'Presentation went smoothly.',
      );
      expect(c1.didNotHappenCount, 1);
      expect(c1.didNotHappenPercentage, 100.0);

      // Re-initialize a fresh controller to verify persistence across restarts
      final c2 = WorryController();
      await c2.initialize();
      expect(c2.worries.length, 1);
      expect(c2.worries.first.text, 'Prepare slides for Monday demo');
      expect(c2.worries.first.outcome, WorryOutcome.didNotHappen);
      expect(c2.completedActionStepsCount, 1);

      // Delete all data wipes everything cleanly
      await c2.deleteAllData();
      expect(c2.worries, isEmpty);
      expect(c2.actionSteps, isEmpty);
    });
  });

  group('Widget smoke tests', () {
    testWidgets('shows welcome screen message and navigates into Home', (tester) async {
      final controller = WorryController();
      await controller.initialize();

      await tester.pumpWidget(WorryWindowApp(controller: controller));
      await tester.pumpAndSettle();

      expect(find.text('Your worries can wait.'), findsOneWidget);
      expect(find.text('Get Started'), findsOneWidget);

      await tester.ensureVisible(find.text('Get Started'));
      await tester.tap(find.text('Get Started'));
      await tester.pumpAndSettle();
      expect(find.text('Enter WorryWindow'), findsOneWidget);

      await tester.ensureVisible(find.text('Enter WorryWindow'));
      await tester.tap(find.text('Enter WorryWindow'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      expect(find.text('Start Worry Window'), findsOneWidget);
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Worries'), findsOneWidget);
      expect(find.text('Window'), findsOneWidget);
      expect(find.text('AI Care'), findsOneWidget);
      expect(find.text('Insights'), findsOneWidget);
    });

    testWidgets('switches across tabs and respects PIN lock', (tester) async {
      final controller = WorryController();
      await controller.initialize();
      await controller.completeOnboarding(
        name: 'Sam',
        windowTime: const TimeOfDay(hour: 19, minute: 0),
        enableReminders: false,
      );
      await controller.loadSampleData();

      await tester.pumpWidget(WorryWindowApp(controller: controller));
      await tester.pumpAndSettle();

      expect(find.textContaining('Sam'), findsOneWidget);

      await tester.tap(find.text('Insights'));
      await tester.pumpAndSettle();
      expect(find.text('Imagined vs. Actual Events'), findsOneWidget);

      await tester.tap(find.text('AI Care'));
      await tester.pumpAndSettle();
      expect(find.text('AI Care Companion'), findsOneWidget);

      await controller.enablePin('1234');
      controller.lockAppIfEnabled();
      await tester.pumpAndSettle();
      expect(find.text('WorryWindow is locked'), findsOneWidget);
    });
  });
}

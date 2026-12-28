import '../models/session_record.dart';
import '../models/worry.dart';

class SampleData {
  static ({
    List<Worry> worries,
    List<ActionStep> actionSteps,
    List<WorryWindowSessionRecord> sessions,
  }) build() {
    final now = DateTime.now();
    DateTime daysAgo(int days, int hour, [int minute = 0]) =>
        DateTime(now.year, now.month, now.day, hour, minute)
            .subtract(Duration(days: days));

    final worries = <Worry>[
      Worry(
        id: 'sample-1',
        text: 'I am worried I will not finish studying for Friday’s exam on time.',
        category: WorryCategory.studies,
        status: WorryStatus.parked,
        intensity: 4,
        isControllable: true,
        isParked: true,
        createdAt: daysAgo(0, 9, 15),
        updatedAt: daysAgo(0, 9, 15),
      ),
      Worry(
        id: 'sample-2',
        text: 'What if my team dislikes the draft presentation I am preparing?',
        category: WorryCategory.career,
        status: WorryStatus.parked,
        intensity: 3,
        isControllable: true,
        isParked: true,
        createdAt: daysAgo(0, 10, 40),
        updatedAt: daysAgo(0, 10, 40),
      ),
      Worry(
        id: 'sample-3',
        text: 'My friend seemed quiet in our chat — maybe they are upset with me.',
        category: WorryCategory.relationships,
        status: WorryStatus.actionPlan,
        outcome: WorryOutcome.didNotHappen,
        intensity: 3,
        isControllable: true,
        isParked: false,
        reframedThought:
            'People often reply briefly when tired or busy. I can check in warmly instead of assuming the worst.',
        reflectionNote: 'They were just busy with work and smiled when I checked in.',
        reviewedAt: daysAgo(1, 19, 10),
        createdAt: daysAgo(1, 14, 20),
        updatedAt: daysAgo(1, 19, 10),
      ),
      Worry(
        id: 'sample-4',
        text: 'Worried about a minor headache turning into something serious.',
        category: WorryCategory.health,
        status: WorryStatus.resolved,
        outcome: WorryOutcome.didNotHappen,
        intensity: 4,
        isControllable: false,
        isParked: false,
        reframedThought:
            'Dehydration and screen fatigue commonly cause headaches. Rest and water help first, and I can see a doctor if it persists.',
        reflectionNote: 'It faded completely after drinking water and sleeping early.',
        reviewedAt: daysAgo(2, 19, 8),
        createdAt: daysAgo(2, 11, 5),
        updatedAt: daysAgo(2, 19, 8),
      ),
      Worry(
        id: 'sample-5',
        text: 'My parents might disagree with my plans for next semester.',
        category: WorryCategory.family,
        status: WorryStatus.actionPlan,
        outcome: WorryOutcome.partiallyHappened,
        intensity: 3,
        isControllable: true,
        isParked: false,
        reframedThought:
            'They care about my future. Sharing my clear plan calmly gives us a respectful conversation.',
        reflectionNote: 'They had a few questions at first, then supported my timeline.',
        reviewedAt: daysAgo(3, 19, 12),
        createdAt: daysAgo(3, 15, 0),
        updatedAt: daysAgo(3, 19, 12),
      ),
      Worry(
        id: 'sample-6',
        text: 'Feeling behind on my personal savings goal this month.',
        category: WorryCategory.personal,
        status: WorryStatus.resolved,
        outcome: WorryOutcome.happened,
        intensity: 2,
        isControllable: true,
        isParked: false,
        reframedThought:
            'One slower month does not erase steady progress. A small budget adjustment puts me back on track.',
        reflectionNote: 'Trimmed two unused subscriptions and restarted automatic saving.',
        reviewedAt: daysAgo(5, 19, 14),
        createdAt: daysAgo(5, 13, 30),
        updatedAt: daysAgo(5, 19, 14),
      ),
      Worry(
        id: 'sample-7',
        text: 'I might miss the deadline for submitting my lab report.',
        category: WorryCategory.studies,
        status: WorryStatus.resolved,
        outcome: WorryOutcome.didNotHappen,
        intensity: 4,
        isControllable: true,
        isParked: false,
        reflectionNote: 'Finished two hours early once I broke it into sections.',
        reviewedAt: daysAgo(6, 19, 9),
        createdAt: daysAgo(6, 8, 45),
        updatedAt: daysAgo(6, 19, 9),
      ),
      Worry(
        id: 'sample-8',
        text: 'What if the weather ruins our weekend family trip?',
        category: WorryCategory.family,
        status: WorryStatus.resolved,
        outcome: WorryOutcome.didNotHappen,
        intensity: 2,
        isControllable: false,
        isParked: false,
        reflectionNote: 'It was partly cloudy and we had a wonderful dinner together.',
        reviewedAt: daysAgo(9, 19, 5),
        createdAt: daysAgo(9, 16, 10),
        updatedAt: daysAgo(9, 19, 5),
      ),
    ];

    final actionSteps = <ActionStep>[
      ActionStep(
        id: 'step-1',
        worryId: 'sample-3',
        title: 'Send a light, kind message asking how their week went',
        isCompleted: true,
        createdAt: daysAgo(1, 19, 5),
      ),
      ActionStep(
        id: 'step-2',
        worryId: 'sample-5',
        title: 'Write down 3 key reasons for my semester plan before calling',
        isCompleted: true,
        createdAt: daysAgo(3, 19, 6),
      ),
      ActionStep(
        id: 'step-3',
        worryId: 'sample-5',
        title: 'Schedule a relaxed 20-minute call this Sunday',
        isCompleted: false,
        createdAt: daysAgo(3, 19, 7),
      ),
      ActionStep(
        id: 'step-4',
        worryId: 'sample-1',
        title: 'Break exam syllabus into 3 short 45-minute study blocks',
        isCompleted: false,
        createdAt: daysAgo(0, 9, 20),
      ),
    ];

    final sessions = <WorryWindowSessionRecord>[
      WorryWindowSessionRecord(
        id: 'sess-1',
        date: daysAgo(1, 19, 0),
        durationSeconds: 780,
        reviewedCount: 2,
        resolvedCount: 1,
        actionPlanCount: 1,
      ),
      WorryWindowSessionRecord(
        id: 'sess-2',
        date: daysAgo(2, 19, 0),
        durationSeconds: 900,
        reviewedCount: 2,
        resolvedCount: 2,
        actionPlanCount: 0,
      ),
      WorryWindowSessionRecord(
        id: 'sess-3',
        date: daysAgo(3, 19, 0),
        durationSeconds: 660,
        reviewedCount: 1,
        resolvedCount: 0,
        actionPlanCount: 1,
      ),
    ];

    return (worries: worries, actionSteps: actionSteps, sessions: sessions);
  }
}

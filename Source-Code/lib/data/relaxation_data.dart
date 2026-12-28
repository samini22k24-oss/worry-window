class BreathingPattern {
  final String id;
  final String name;
  final String subtitle;
  final int inhaleSeconds;
  final int holdAfterInhaleSeconds;
  final int exhaleSeconds;
  final int holdAfterExhaleSeconds;
  final int recommendedCycles;

  const BreathingPattern({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.inhaleSeconds,
    required this.holdAfterInhaleSeconds,
    required this.exhaleSeconds,
    required this.holdAfterExhaleSeconds,
    required this.recommendedCycles,
  });

  int get cycleDurationSeconds =>
      inhaleSeconds +
      holdAfterInhaleSeconds +
      exhaleSeconds +
      holdAfterExhaleSeconds;
}

class RelaxationTechnique {
  final String id;
  final String title;
  final String duration;
  final String summary;
  final List<String> steps;

  const RelaxationTechnique({
    required this.id,
    required this.title,
    required this.duration,
    required this.summary,
    required this.steps,
  });
}

class RelaxationData {
  static const List<BreathingPattern> breathingPatterns = [
    BreathingPattern(
      id: 'box',
      name: 'Box Breathing',
      subtitle: 'Balanced rhythm to steady racing thoughts.',
      inhaleSeconds: 4,
      holdAfterInhaleSeconds: 4,
      exhaleSeconds: 4,
      holdAfterExhaleSeconds: 4,
      recommendedCycles: 4,
    ),
    BreathingPattern(
      id: '478',
      name: '4-7-8 Calm Breath',
      subtitle: 'Longer exhale to release evening tension.',
      inhaleSeconds: 4,
      holdAfterInhaleSeconds: 7,
      exhaleSeconds: 8,
      holdAfterExhaleSeconds: 0,
      recommendedCycles: 4,
    ),
    BreathingPattern(
      id: 'gentle',
      name: 'Gentle 4-6 Reset',
      subtitle: 'Easy, beginner-friendly breath for busy days.',
      inhaleSeconds: 4,
      holdAfterInhaleSeconds: 0,
      exhaleSeconds: 6,
      holdAfterExhaleSeconds: 0,
      recommendedCycles: 5,
    ),
  ];

  static const List<RelaxationTechnique> techniques = [
    RelaxationTechnique(
      id: 'grounding',
      title: '5-4-3-2-1 Sensory Grounding',
      duration: '2 min',
      summary: 'Bring your attention gently back into the present room.',
      steps: [
        'Name 5 things you can see around you right now.',
        'Notice 4 things you can physically feel or touch.',
        'Listen for 3 distinct sounds nearby or in the distance.',
        'Identify 2 subtle scents in the air around you.',
        'Take 1 slow breath and note 1 neutral or pleasant thing about this moment.',
      ],
    ),
    RelaxationTechnique(
      id: 'pmr',
      title: 'Shoulder & Jaw Release',
      duration: '3 min',
      summary: 'Drop hidden muscle tension built up from worrying.',
      steps: [
        'Unclench your jaw and let your tongue rest softly.',
        'Gently shrug your shoulders toward your ears for 4 seconds.',
        'Exhale and drop your shoulders completely down.',
        'Curl both hands loosely into fists for 4 seconds, then open wide.',
        'Sit still for 15 seconds noticing the feeling of heaviness and warmth.',
      ],
    ),
    RelaxationTechnique(
      id: 'desk',
      title: 'Circle of Control Check',
      duration: '2 min',
      summary: 'Separate what you can influence from what you can set down.',
      steps: [
        'Write down the worry in one short, neutral sentence.',
        'Ask: "What part of this can I take a real step on within 24 hours?"',
        'If there is a step, place it in your Action Plan and close the loop.',
        'If there is no step right now, tell yourself: "Not actionable today — parked."',
        'Return to your current activity with one relaxed exhale.',
      ],
    ),
  ];
}

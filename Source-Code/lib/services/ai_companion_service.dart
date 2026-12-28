import '../models/chat_message.dart';
import '../models/worry.dart';

class AiCompanionService {
  static const String supportDisclaimer =
      'WorryWindow Companion offers gentle reflection and practical CBT-inspired '
      'tools. It does not diagnose conditions or replace licensed mental health care.';

  ReframeResult analyze(String rawInput, {WorryCategory? category}) {
    final text = rawInput.trim();
    final lower = text.toLowerCase();

    if (_containsCrisisLanguage(lower)) {
      return const ReframeResult(
        originalThought: '',
        thinkingPattern: 'Extra care needed',
        empatheticReply:
            'It sounds like you are carrying something really heavy right now, and you '
            'do not have to face it alone. I am an automated well-being tool and cannot '
            'provide emergency support — please reach out right now to someone you trust '
            'or a free local helpline (for example, 988 in the US/Canada, 111 in the UK, '
            'or your local emergency service).',
        balancedPerspective:
            'You matter, and reaching out to a real human who cares is a strong, brave step.',
        actionSteps: [
          'Call or message a trusted friend, family member, or counselor today',
          'Move to a safe, comfortable space and take 3 slow breaths',
        ],
        isControllable: true,
        isCrisisSupport: true,
      );
    }

    final pattern = _detectThinkingPattern(lower);
    final detectedCategory = category ?? _inferCategory(lower);
    final isControllable = !_looksUncontrollable(lower);
    final empatheticReply = _buildEmpatheticOpening(lower, detectedCategory, isControllable);
    final balancedPerspective = _buildReframe(pattern, detectedCategory, isControllable);
    final steps = _buildActionSteps(lower, detectedCategory, isControllable);

    return ReframeResult(
      originalThought: text,
      thinkingPattern: pattern,
      empatheticReply: empatheticReply,
      balancedPerspective: balancedPerspective,
      actionSteps: steps,
      isControllable: isControllable,
    );
  }

  String _detectThinkingPattern(String lower) {
    if (lower.contains('what if') ||
        lower.contains('worst') ||
        lower.contains('ruin') ||
        lower.contains('disaster') ||
        lower.contains('terrible')) {
      return 'Catastrophizing / "What if" spiral';
    }
    if (lower.contains('always') ||
        lower.contains('never') ||
        lower.contains('everything') ||
        lower.contains('nothing') ||
        lower.contains('fail')) {
      return 'All-or-nothing thinking';
    }
    if (lower.contains('think i') ||
        lower.contains('hate me') ||
        lower.contains('mad at me') ||
        lower.contains('upset with me') ||
        lower.contains('judge') ||
        lower.contains('dislike')) {
      return 'Mind reading';
    }
    if (lower.contains('should') ||
        lower.contains('must') ||
        lower.contains('have to be perfect') ||
        lower.contains('my fault')) {
      return 'Self-pressure / "Should" statement';
    }
    if (lower.contains('going to') ||
        lower.contains('will happen') ||
        lower.contains('bound to')) {
      return 'Fortune telling';
    }
    return 'Over-responsibility & uncertainty';
  }

  WorryCategory _inferCategory(String lower) {
    if (RegExp(r'\b(exam|test|study|studying|class|grade|assignment|college|school|homework|lab)\b')
        .hasMatch(lower)) {
      return WorryCategory.studies;
    }
    if (RegExp(r'\b(job|work|boss|career|interview|deadline|office|meeting|presentation|salary)\b')
        .hasMatch(lower)) {
      return WorryCategory.career;
    }
    if (RegExp(r'\b(mom|dad|parent|parents|family|sister|brother|home|relative)\b')
        .hasMatch(lower)) {
      return WorryCategory.family;
    }
    if (RegExp(r'\b(friend|partner|relationship|boyfriend|girlfriend|spouse|text|reply|love|breakup)\b')
        .hasMatch(lower)) {
      return WorryCategory.relationships;
    }
    if (RegExp(r'\b(health|sick|pain|headache|sleep|doctor|heart|body|tired|symptom|ill)\b')
        .hasMatch(lower)) {
      return WorryCategory.health;
    }
    return WorryCategory.personal;
  }

  bool _looksUncontrollable(String lower) {
    return RegExp(
      r'\b(weather|rain|economy|traffic|past|yesterday|already happened|luck|future in general|can.?t control|cannot control|out of my hands|other people think|wait for results)\b',
    ).hasMatch(lower);
  }

  bool _containsCrisisLanguage(String lower) {
    return RegExp(
      r'\b(kill myself|end my life|suicide|want to die|hurt myself|self harm|self-harm|no reason to live)\b',
    ).hasMatch(lower);
  }

  String _buildEmpatheticOpening(
    String lower,
    WorryCategory category,
    bool isControllable,
  ) {
    final mood = lower.contains('overwhelm') || lower.contains('anxious') || lower.contains('stress')
        ? 'That sounds genuinely heavy to carry right now.'
        : 'Thank you for sharing that openly — it makes sense that this feels tense.';

    if (!isControllable) {
      return '$mood Some parts of ${category.label.toLowerCase()} worries sit outside '
          'your direct control, and forcing certainty right now only drains your energy.';
    }
    return '$mood Holding onto ${category.label.toLowerCase()} concerns all day is exhausting. '
        'Let’s gently separate the fear from the realistic, practical next step.';
  }

  String _buildReframe(
    String pattern,
    WorryCategory category,
    bool isControllable,
  ) {
    if (!isControllable) {
      return 'Even though I cannot control the outcome right now, I can choose how I care '
          'for myself while waiting. Uncertainty is uncomfortable, not dangerous.';
    }
    switch (pattern) {
      case 'Catastrophizing / "What if" spiral':
        return 'The worst-case scenario is only one remote possibility. Most likely, things '
            'will land somewhere manageable — and even if a bump happens, I can adapt one step at a time.';
      case 'All-or-nothing thinking':
        return 'This does not have to be perfect to be worthwhile. Real progress lives in '
            'partial, steady steps rather than all-or-nothing outcomes.';
      case 'Mind reading':
        return 'I cannot know what someone else is thinking from silence or guesswork. '
            'Their mood may have nothing to do with me, and a kind, clear check-in beats assuming the worst.';
      case 'Self-pressure / "Should" statement':
        return 'Doing what I reasonably can with today’s energy is enough. Replacing harsh '
            'pressure with a realistic plan helps me perform better and feel calmer.';
      case 'Fortune telling':
        return 'Worrying feels like predicting the future, but thoughts are not facts. '
            'Looking at past experience, I have handled unexpected moments far better than I feared.';
      default:
        return 'I do not need to solve everything inside this minute. One small, grounded step '
            'gives me more clarity than hours of replaying the worry.';
    }
  }

  List<String> _buildActionSteps(
    String lower,
    WorryCategory category,
    bool isControllable,
  ) {
    if (!isControllable) {
      return [
        'Write down the one part you truly cannot control and label it "Parked — not actionable today"',
        'Do 2 minutes of gentle breathing or 5-4-3-2-1 grounding to settle your nervous system',
        'Choose one comforting or meaningful activity for the next 30 minutes',
      ];
    }

    switch (category) {
      case WorryCategory.studies:
        return [
          'Pick just the single most important topic or section and outline it in 10 minutes',
          'Set a calm 25-minute focus timer with your phone out of reach',
          'Note one question to ask a classmate, teacher, or tutor if stuck',
        ];
      case WorryCategory.career:
        return [
          'Split the task into one small deliverable you can complete today',
          'Draft a quick bullet outline before worrying about polish',
          'Send a brief, clear update or ask for early feedback if helpful',
        ];
      case WorryCategory.family:
        return [
          'Write down the calm, honest point you want to share before talking',
          'Choose a quiet time for a short, respectful conversation',
          'Focus on listening to their perspective while protecting your own calm',
        ];
      case WorryCategory.relationships:
        return [
          'Pause before assuming intent and write down two neutral explanations',
          'Send one warm, straightforward message instead of waiting in silence',
          'Set a healthy boundary if a conversation feels draining right now',
        ];
      case WorryCategory.health:
        return [
          'Check the basics today: water, a balanced meal, gentle stretch, and sleep window',
          'Avoid repeatedly searching symptoms online — park questions in a short note',
          'Book a routine check-in with a qualified healthcare professional if concerns persist',
        ];
      case WorryCategory.personal:
        return [
          'Pick one tiny 10-minute action that nudges this situation forward',
          'Park the rest until your next 15-minute Worry Window',
          'Acknowledge one thing you handled well today, however small',
        ];
    }
  }

  List<String> uncontrollableGuidance() => const [
        'Name what is outside your control and gently say: "I cannot solve this right now."',
        'Anchor your body with 4-6 breathing or a short walk without your phone.',
        'Shift attention to the next controllable 20 minutes — a task, meal, or message.',
        'Schedule a future check-in date instead of re-checking the worry every hour.',
      ];

  ChatMessage buildWelcomeMessage() => ChatMessage(
        id: 'welcome-ai',
        text:
            'Hi, I am your WorryWindow Companion. Share whatever is on your mind — '
            'no judgment here. I can listen kindly, help you reframe anxious thoughts, '
            'or turn a heavy worry into 2–3 calm, practical steps.',
        isUser: false,
        timestamp: DateTime.now(),
      );
}

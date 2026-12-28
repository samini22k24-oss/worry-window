class ChatMessage {
  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final String? reframedThought;
  final String? thinkingPattern;
  final List<String> suggestedActions;
  final bool isCrisisSupport;

  const ChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.reframedThought,
    this.thinkingPattern,
    this.suggestedActions = const [],
    this.isCrisisSupport = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'isUser': isUser,
        'timestamp': timestamp.toIso8601String(),
        'reframedThought': reframedThought,
        'thinkingPattern': thinkingPattern,
        'suggestedActions': suggestedActions,
        'isCrisisSupport': isCrisisSupport,
      };

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
        id: json['id'] as String,
        text: json['text'] as String? ?? '',
        isUser: json['isUser'] as bool? ?? false,
        timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ??
            DateTime.now(),
        reframedThought: json['reframedThought'] as String?,
        thinkingPattern: json['thinkingPattern'] as String?,
        suggestedActions: (json['suggestedActions'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            const [],
        isCrisisSupport: json['isCrisisSupport'] as bool? ?? false,
      );
}

class ReframeResult {
  final String originalThought;
  final String thinkingPattern;
  final String empatheticReply;
  final String balancedPerspective;
  final List<String> actionSteps;
  final bool isControllable;
  final bool isCrisisSupport;

  const ReframeResult({
    required this.originalThought,
    required this.thinkingPattern,
    required this.empatheticReply,
    required this.balancedPerspective,
    required this.actionSteps,
    required this.isControllable,
    this.isCrisisSupport = false,
  });
}

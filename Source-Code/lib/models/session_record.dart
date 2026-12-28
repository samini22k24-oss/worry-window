class WorryWindowSessionRecord {
  final String id;
  final DateTime date;
  final int durationSeconds;
  final int reviewedCount;
  final int resolvedCount;
  final int actionPlanCount;

  const WorryWindowSessionRecord({
    required this.id,
    required this.date,
    required this.durationSeconds,
    required this.reviewedCount,
    required this.resolvedCount,
    required this.actionPlanCount,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'durationSeconds': durationSeconds,
        'reviewedCount': reviewedCount,
        'resolvedCount': resolvedCount,
        'actionPlanCount': actionPlanCount,
      };

  factory WorryWindowSessionRecord.fromJson(Map<String, dynamic> json) =>
      WorryWindowSessionRecord(
        id: json['id'] as String,
        date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
        durationSeconds: (json['durationSeconds'] as num?)?.toInt() ?? 0,
        reviewedCount: (json['reviewedCount'] as num?)?.toInt() ?? 0,
        resolvedCount: (json['resolvedCount'] as num?)?.toInt() ?? 0,
        actionPlanCount: (json['actionPlanCount'] as num?)?.toInt() ?? 0,
      );
}

import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

enum WorryCategory {
  studies,
  career,
  family,
  relationships,
  health,
  personal;

  String get label {
    switch (this) {
      case WorryCategory.studies:
        return 'Studies';
      case WorryCategory.career:
        return 'Career';
      case WorryCategory.family:
        return 'Family';
      case WorryCategory.relationships:
        return 'Relationships';
      case WorryCategory.health:
        return 'Health';
      case WorryCategory.personal:
        return 'Personal';
    }
  }

  IconData get icon {
    switch (this) {
      case WorryCategory.studies:
        return Icons.menu_book_rounded;
      case WorryCategory.career:
        return Icons.work_outline_rounded;
      case WorryCategory.family:
        return Icons.home_outlined;
      case WorryCategory.relationships:
        return Icons.favorite_outline_rounded;
      case WorryCategory.health:
        return Icons.spa_outlined;
      case WorryCategory.personal:
        return Icons.self_improvement_rounded;
    }
  }

  Color get color {
    switch (this) {
      case WorryCategory.studies:
        return AppColors.sky;
      case WorryCategory.career:
        return AppColors.lavender;
      case WorryCategory.family:
        return AppColors.peach;
      case WorryCategory.relationships:
        return AppColors.blush;
      case WorryCategory.health:
        return AppColors.sage;
      case WorryCategory.personal:
        return AppColors.butter;
    }
  }

  Color softColor(bool isDark) {
    if (isDark) {
      return color.withValues(alpha: 0.2);
    }
    switch (this) {
      case WorryCategory.studies:
        return AppColors.skySoft;
      case WorryCategory.career:
        return AppColors.lavenderSoft;
      case WorryCategory.family:
        return AppColors.peachSoft;
      case WorryCategory.relationships:
        return AppColors.blushSoft;
      case WorryCategory.health:
        return AppColors.sageSoft;
      case WorryCategory.personal:
        return AppColors.butterSoft;
    }
  }
}

enum WorryStatus {
  parked,
  unresolved,
  resolved,
  actionPlan;

  String get label {
    switch (this) {
      case WorryStatus.parked:
        return 'Parked';
      case WorryStatus.unresolved:
        return 'Unresolved';
      case WorryStatus.resolved:
        return 'Resolved';
      case WorryStatus.actionPlan:
        return 'Action Steps';
    }
  }

  Color get color {
    switch (this) {
      case WorryStatus.parked:
        return AppColors.lavender;
      case WorryStatus.unresolved:
        return AppColors.peach;
      case WorryStatus.resolved:
        return AppColors.sage;
      case WorryStatus.actionPlan:
        return AppColors.sky;
    }
  }

  IconData get icon {
    switch (this) {
      case WorryStatus.parked:
        return Icons.bookmark_added_outlined;
      case WorryStatus.unresolved:
        return Icons.hourglass_bottom_rounded;
      case WorryStatus.resolved:
        return Icons.check_circle_outline_rounded;
      case WorryStatus.actionPlan:
        return Icons.checklist_rounded;
    }
  }
}

enum WorryOutcome {
  notReviewed,
  happened,
  didNotHappen,
  partiallyHappened;

  String get label {
    switch (this) {
      case WorryOutcome.notReviewed:
        return 'Not Reviewed';
      case WorryOutcome.happened:
        return 'Happened';
      case WorryOutcome.didNotHappen:
        return "Didn't Happen";
      case WorryOutcome.partiallyHappened:
        return 'Partially Happened';
    }
  }

  Color get color {
    switch (this) {
      case WorryOutcome.notReviewed:
        return Colors.grey;
      case WorryOutcome.happened:
        return AppColors.peach;
      case WorryOutcome.didNotHappen:
        return AppColors.sage;
      case WorryOutcome.partiallyHappened:
        return AppColors.sky;
    }
  }
}

class ActionStep {
  final String id;
  final String worryId;
  final String title;
  final bool isCompleted;
  final DateTime createdAt;

  const ActionStep({
    required this.id,
    required this.worryId,
    required this.title,
    this.isCompleted = false,
    required this.createdAt,
  });

  ActionStep copyWith({
    String? title,
    bool? isCompleted,
  }) {
    return ActionStep(
      id: id,
      worryId: worryId,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'worryId': worryId,
        'title': title,
        'isCompleted': isCompleted,
        'createdAt': createdAt.toIso8601String(),
      };

  factory ActionStep.fromJson(Map<String, dynamic> json) => ActionStep(
        id: json['id'] as String,
        worryId: json['worryId'] as String? ?? '',
        title: json['title'] as String? ?? '',
        isCompleted: json['isCompleted'] as bool? ?? false,
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
      );
}

class Worry {
  final String id;
  final String text;
  final WorryCategory category;
  final WorryStatus status;
  final WorryOutcome outcome;
  final int intensity; // 1 to 5
  final bool isControllable;
  final bool isParked;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? reframedThought;
  final String? reflectionNote;
  final DateTime? reviewedAt;

  const Worry({
    required this.id,
    required this.text,
    required this.category,
    this.status = WorryStatus.parked,
    this.outcome = WorryOutcome.notReviewed,
    this.intensity = 3,
    this.isControllable = true,
    this.isParked = true,
    required this.createdAt,
    required this.updatedAt,
    this.reframedThought,
    this.reflectionNote,
    this.reviewedAt,
  });

  Worry copyWith({
    String? text,
    WorryCategory? category,
    WorryStatus? status,
    WorryOutcome? outcome,
    int? intensity,
    bool? isControllable,
    bool? isParked,
    DateTime? updatedAt,
    String? reframedThought,
    String? reflectionNote,
    DateTime? reviewedAt,
  }) {
    return Worry(
      id: id,
      text: text ?? this.text,
      category: category ?? this.category,
      status: status ?? this.status,
      outcome: outcome ?? this.outcome,
      intensity: intensity ?? this.intensity,
      isControllable: isControllable ?? this.isControllable,
      isParked: isParked ?? this.isParked,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      reframedThought: reframedThought ?? this.reframedThought,
      reflectionNote: reflectionNote ?? this.reflectionNote,
      reviewedAt: reviewedAt ?? this.reviewedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'category': category.name,
        'status': status.name,
        'outcome': outcome.name,
        'intensity': intensity,
        'isControllable': isControllable,
        'isParked': isParked,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'reframedThought': reframedThought,
        'reflectionNote': reflectionNote,
        'reviewedAt': reviewedAt?.toIso8601String(),
      };

  factory Worry.fromJson(Map<String, dynamic> json) => Worry(
        id: json['id'] as String,
        text: json['text'] as String? ?? '',
        category: WorryCategory.values.firstWhere(
          (e) => e.name == json['category'],
          orElse: () => WorryCategory.personal,
        ),
        status: WorryStatus.values.firstWhere(
          (e) => e.name == json['status'],
          orElse: () => WorryStatus.parked,
        ),
        outcome: WorryOutcome.values.firstWhere(
          (e) => e.name == json['outcome'],
          orElse: () => WorryOutcome.notReviewed,
        ),
        intensity: (json['intensity'] as num?)?.toInt().clamp(1, 5) ?? 3,
        isControllable: json['isControllable'] as bool? ?? true,
        isParked: json['isParked'] as bool? ?? true,
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
        updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
            DateTime.now(),
        reframedThought: json['reframedThought'] as String?,
        reflectionNote: json['reflectionNote'] as String?,
        reviewedAt: json['reviewedAt'] != null
            ? DateTime.tryParse(json['reviewedAt'] as String)
            : null,
      );
}

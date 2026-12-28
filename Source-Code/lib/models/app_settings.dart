import 'package:material_ui/material_ui.dart';

class AppSettings {
  final bool hasCompletedOnboarding;
  final String userName;
  final int windowHour;
  final int windowMinute;
  final int windowDurationMinutes;
  final bool dailyReminderEnabled;
  final bool motivationReminderEnabled;
  final int motivationHour;
  final int motivationMinute;
  final ThemeMode themeMode;
  final bool pinEnabled;
  final String? pinHash;
  final String? pinSalt;
  final int peekCountToday;
  final String? lastPeekDate;
  final String backendUrl;
  final String? lastSyncedAt;

  const AppSettings({
    this.hasCompletedOnboarding = false,
    this.userName = '',
    this.windowHour = 19,
    this.windowMinute = 0,
    this.windowDurationMinutes = 15,
    this.dailyReminderEnabled = true,
    this.motivationReminderEnabled = true,
    this.motivationHour = 9,
    this.motivationMinute = 30,
    this.themeMode = ThemeMode.light,
    this.pinEnabled = false,
    this.pinHash,
    this.pinSalt,
    this.peekCountToday = 0,
    this.lastPeekDate,
    this.backendUrl = '',
    this.lastSyncedAt,
  });

  TimeOfDay get windowTime => TimeOfDay(hour: windowHour, minute: windowMinute);
  TimeOfDay get motivationTime =>
      TimeOfDay(hour: motivationHour, minute: motivationMinute);

  AppSettings copyWith({
    bool? hasCompletedOnboarding,
    String? userName,
    int? windowHour,
    int? windowMinute,
    int? windowDurationMinutes,
    bool? dailyReminderEnabled,
    bool? motivationReminderEnabled,
    int? motivationHour,
    int? motivationMinute,
    ThemeMode? themeMode,
    bool? pinEnabled,
    String? pinHash,
    String? pinSalt,
    bool clearPin = false,
    int? peekCountToday,
    String? lastPeekDate,
    String? backendUrl,
    String? lastSyncedAt,
  }) {
    return AppSettings(
      hasCompletedOnboarding:
          hasCompletedOnboarding ?? this.hasCompletedOnboarding,
      userName: userName ?? this.userName,
      windowHour: windowHour ?? this.windowHour,
      windowMinute: windowMinute ?? this.windowMinute,
      windowDurationMinutes:
          windowDurationMinutes ?? this.windowDurationMinutes,
      dailyReminderEnabled: dailyReminderEnabled ?? this.dailyReminderEnabled,
      motivationReminderEnabled:
          motivationReminderEnabled ?? this.motivationReminderEnabled,
      motivationHour: motivationHour ?? this.motivationHour,
      motivationMinute: motivationMinute ?? this.motivationMinute,
      themeMode: themeMode ?? this.themeMode,
      pinEnabled: clearPin ? false : (pinEnabled ?? this.pinEnabled),
      pinHash: clearPin ? null : (pinHash ?? this.pinHash),
      pinSalt: clearPin ? null : (pinSalt ?? this.pinSalt),
      peekCountToday: peekCountToday ?? this.peekCountToday,
      lastPeekDate: lastPeekDate ?? this.lastPeekDate,
      backendUrl: backendUrl ?? this.backendUrl,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'hasCompletedOnboarding': hasCompletedOnboarding,
        'userName': userName,
        'windowHour': windowHour,
        'windowMinute': windowMinute,
        'windowDurationMinutes': windowDurationMinutes,
        'dailyReminderEnabled': dailyReminderEnabled,
        'motivationReminderEnabled': motivationReminderEnabled,
        'motivationHour': motivationHour,
        'motivationMinute': motivationMinute,
        'themeMode': themeMode.name,
        'pinEnabled': pinEnabled,
        'pinHash': pinHash,
        'pinSalt': pinSalt,
        'peekCountToday': peekCountToday,
        'lastPeekDate': lastPeekDate,
        'backendUrl': backendUrl,
        'lastSyncedAt': lastSyncedAt,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
        hasCompletedOnboarding:
            json['hasCompletedOnboarding'] as bool? ?? false,
        userName: json['userName'] as String? ?? '',
        windowHour: (json['windowHour'] as num?)?.toInt() ?? 19,
        windowMinute: (json['windowMinute'] as num?)?.toInt() ?? 0,
        windowDurationMinutes:
            (json['windowDurationMinutes'] as num?)?.toInt() ?? 15,
        dailyReminderEnabled: json['dailyReminderEnabled'] as bool? ?? true,
        motivationReminderEnabled:
            json['motivationReminderEnabled'] as bool? ?? true,
        motivationHour: (json['motivationHour'] as num?)?.toInt() ?? 9,
        motivationMinute: (json['motivationMinute'] as num?)?.toInt() ?? 30,
        themeMode: ThemeMode.values.firstWhere(
          (e) => e.name == json['themeMode'],
          orElse: () => ThemeMode.light,
        ),
        pinEnabled: json['pinEnabled'] as bool? ?? false,
        pinHash: json['pinHash'] as String?,
        pinSalt: json['pinSalt'] as String?,
        peekCountToday: (json['peekCountToday'] as num?)?.toInt() ?? 0,
        lastPeekDate: json['lastPeekDate'] as String?,
        backendUrl: json['backendUrl'] as String? ?? '',
        lastSyncedAt: json['lastSyncedAt'] as String?,
      );
}

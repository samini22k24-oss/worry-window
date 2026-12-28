import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';
import '../data/local_storage.dart';
import '../data/quotes.dart';
import '../data/sample_data.dart';
import '../models/app_settings.dart';
import '../models/chat_message.dart';
import '../models/session_record.dart';
import '../models/worry.dart';
import 'ai_companion_service.dart';
import 'backend_api_service.dart';
import 'notification_service.dart';
import 'security_service.dart';

class WorryController extends ChangeNotifier {
  WorryController({
    LocalStorage? storage,
    AiCompanionService? aiService,
    NotificationService? notificationService,
    BackendApiService? backendApi,
  })  : _storage = storage ?? LocalStorage(),
        _aiService = aiService ?? AiCompanionService(),
        _notificationService = notificationService ?? NotificationService(),
        _backendApi = backendApi ?? BackendApiService();

  final LocalStorage _storage;
  final AiCompanionService _aiService;
  final NotificationService _notificationService;
  final BackendApiService _backendApi;
  final Uuid _uuid = const Uuid();

  List<Worry> _worries = [];
  List<ActionStep> _actionSteps = [];
  List<ChatMessage> _messages = [];
  List<WorryWindowSessionRecord> _sessions = [];
  AppSettings _settings = const AppSettings();

  bool _isLoaded = false;
  bool _isUnlocked = false;
  bool _emergencyPeekUnlocked = false;
  int _selectedNavIndex = 0;

  bool get isLoaded => _isLoaded;
  bool get isUnlocked => _isUnlocked;
  bool get emergencyPeekUnlocked => _emergencyPeekUnlocked;
  int get selectedNavIndex => _selectedNavIndex;

  List<Worry> get worries => List.unmodifiable(_worries);
  List<ActionStep> get actionSteps => List.unmodifiable(_actionSteps);
  List<ChatMessage> get messages => List.unmodifiable(_messages);
  List<WorryWindowSessionRecord> get sessions => List.unmodifiable(_sessions);
  AppSettings get settings => _settings;
  AiCompanionService get aiService => _aiService;

  Future<void> initialize() async {
    final data = await _storage.loadAll();
    _worries = data.worries..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    _actionSteps = data.actionSteps;
    _messages = data.messages.isEmpty
        ? [_aiService.buildWelcomeMessage()]
        : data.messages;
    _sessions = data.sessions..sort((a, b) => b.date.compareTo(a.date));
    _settings = data.settings;

    // Reset daily peek counter on a new calendar day.
    final todayKey = _dateKey(DateTime.now());
    if (_settings.lastPeekDate != todayKey) {
      _settings = _settings.copyWith(peekCountToday: 0, lastPeekDate: todayKey);
      await _storage.saveSettings(_settings);
    }

    _isUnlocked = !_settings.pinEnabled;
    _isLoaded = true;
    notifyListeners();
  }

  void setNavIndex(int index) {
    if (_selectedNavIndex == index) return;
    _selectedNavIndex = index;
    notifyListeners();
  }

  // ---- Time window helpers ----

  DateTime get nextWindowStart {
    final now = DateTime.now();
    final todayStart = DateTime(
      now.year,
      now.month,
      now.day,
      _settings.windowHour,
      _settings.windowMinute,
    );
    final todayEnd =
        todayStart.add(Duration(minutes: _settings.windowDurationMinutes));
    if (now.isBefore(todayEnd)) {
      return todayStart;
    }
    return todayStart.add(const Duration(days: 1));
  }

  bool get isWindowCurrentlyOpen {
    final now = DateTime.now();
    final start = DateTime(
      now.year,
      now.month,
      now.day,
      _settings.windowHour,
      _settings.windowMinute,
    );
    final end = start.add(Duration(minutes: _settings.windowDurationMinutes));
    return !now.isBefore(start) && now.isBefore(end);
  }

  Duration get timeUntilWindow {
    final now = DateTime.now();
    final start = nextWindowStart;
    if (now.isAfter(start)) return Duration.zero;
    return start.difference(now);
  }

  bool get canViewParkedWorries =>
      isWindowCurrentlyOpen || _emergencyPeekUnlocked;

  Future<void> recordPeekAndTemporarilyUnlock() async {
    final todayKey = _dateKey(DateTime.now());
    final current = _settings.lastPeekDate == todayKey
        ? _settings.peekCountToday
        : 0;
    _settings = _settings.copyWith(
      peekCountToday: current + 1,
      lastPeekDate: todayKey,
    );
    _emergencyPeekUnlocked = true;
    await _storage.saveSettings(_settings);
    notifyListeners();
  }

  void relockParkedWorries() {
    _emergencyPeekUnlocked = false;
    notifyListeners();
  }

  int get peekCountToday {
    final todayKey = _dateKey(DateTime.now());
    return _settings.lastPeekDate == todayKey ? _settings.peekCountToday : 0;
  }

  // ---- Filtered getters & analytics ----

  List<Worry> get todayWorries {
    final now = DateTime.now();
    return _worries
        .where((w) => _isSameDay(w.createdAt, now))
        .toList();
  }

  List<Worry> get parkedWorries =>
      _worries.where((w) => w.status == WorryStatus.parked).toList();

  List<Worry> get pendingReviewWorries {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    return _worries
        .where((w) =>
            w.outcome == WorryOutcome.notReviewed &&
            w.createdAt.isBefore(todayStart))
        .toList();
  }

  List<ActionStep> stepsForWorry(String worryId) =>
      _actionSteps.where((s) => s.worryId == worryId).toList();

  int get resolvedCount =>
      _worries.where((w) => w.status == WorryStatus.resolved).length;

  int get actionPlanWorryCount =>
      _worries.where((w) => w.status == WorryStatus.actionPlan).length;

  int get unresolvedCount =>
      _worries.where((w) => w.status == WorryStatus.unresolved).length;

  int get happenedCount =>
      _worries.where((w) => w.outcome == WorryOutcome.happened).length;

  int get didNotHappenCount =>
      _worries.where((w) => w.outcome == WorryOutcome.didNotHappen).length;

  int get partiallyHappenedCount =>
      _worries.where((w) => w.outcome == WorryOutcome.partiallyHappened).length;

  int get reviewedCount =>
      happenedCount + didNotHappenCount + partiallyHappenedCount;

  int get completedActionStepsCount =>
      _actionSteps.where((s) => s.isCompleted).length;

  int get totalActionStepsCount => _actionSteps.length;

  double get didNotHappenPercentage {
    if (reviewedCount == 0) return 0;
    return (didNotHappenCount / reviewedCount) * 100;
  }

  int get sessionStreakDays {
    if (_sessions.isEmpty) return 0;
    final uniqueDays = <String>{
      for (final s in _sessions) _dateKey(s.date),
    };
    var streak = 0;
    var cursor = DateTime.now();
    if (!uniqueDays.contains(_dateKey(cursor))) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    while (uniqueDays.contains(_dateKey(cursor))) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  DailyQuote get todaysQuote => AppQuotes.forDate(DateTime.now());

  Map<WorryCategory, int> get categoryCounts {
    final map = <WorryCategory, int>{
      for (final c in WorryCategory.values) c: 0,
    };
    for (final w in _worries) {
      map[w.category] = (map[w.category] ?? 0) + 1;
    }
    return map;
  }

  /// Daily worry counts for the last [days] days (oldest first).
  List<({DateTime date, int total, int resolved})> dailySeries(int days) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return List.generate(days, (i) {
      final d = today.subtract(Duration(days: days - 1 - i));
      final matching = _worries.where((w) => _isSameDay(w.createdAt, d));
      final total = matching.length;
      final resolved = matching
          .where((w) =>
              w.status == WorryStatus.resolved ||
              w.status == WorryStatus.actionPlan)
          .length;
      return (date: d, total: total, resolved: resolved);
    });
  }

  // ---- Worry CRUD ----

  Future<Worry> addWorry({
    required String text,
    required WorryCategory category,
    int intensity = 3,
    bool isControllable = true,
    bool parkImmediately = true,
  }) async {
    final now = DateTime.now();
    final shouldPark = parkImmediately && !isWindowCurrentlyOpen;
    final worry = Worry(
      id: _uuid.v4(),
      text: text.trim(),
      category: category,
      status: shouldPark ? WorryStatus.parked : WorryStatus.unresolved,
      intensity: intensity.clamp(1, 5),
      isControllable: isControllable,
      isParked: shouldPark,
      createdAt: now,
      updatedAt: now,
    );
    _worries.insert(0, worry);
    await _storage.saveWorries(_worries);
    notifyListeners();
    return worry;
  }

  Future<void> updateWorry(Worry updated) async {
    final idx = _worries.indexWhere((w) => w.id == updated.id);
    if (idx == -1) return;
    _worries[idx] = updated.copyWith(updatedAt: DateTime.now());
    await _storage.saveWorries(_worries);
    notifyListeners();
  }

  Future<void> deleteWorry(String id) async {
    _worries.removeWhere((w) => w.id == id);
    _actionSteps.removeWhere((s) => s.worryId == id);
    await _storage.saveWorries(_worries);
    await _storage.saveActionSteps(_actionSteps);
    notifyListeners();
  }

  Future<void> setWorryStatus(String id, WorryStatus status) async {
    final idx = _worries.indexWhere((w) => w.id == id);
    if (idx == -1) return;
    _worries[idx] = _worries[idx].copyWith(
      status: status,
      isParked: status == WorryStatus.parked,
      updatedAt: DateTime.now(),
    );
    await _storage.saveWorries(_worries);
    notifyListeners();
  }

  Future<void> recordOutcome({
    required String worryId,
    required WorryOutcome outcome,
    String? note,
  }) async {
    final idx = _worries.indexWhere((w) => w.id == worryId);
    if (idx == -1) return;
    final current = _worries[idx];
    _worries[idx] = current.copyWith(
      outcome: outcome,
      reflectionNote: note?.trim().isEmpty ?? true ? current.reflectionNote : note!.trim(),
      reviewedAt: DateTime.now(),
      status: current.status == WorryStatus.parked
          ? WorryStatus.resolved
          : current.status,
      isParked: false,
      updatedAt: DateTime.now(),
    );
    await _storage.saveWorries(_worries);
    notifyListeners();
  }

  // ---- Action Steps ----

  Future<ActionStep> addActionStep({
    required String worryId,
    required String title,
  }) async {
    final step = ActionStep(
      id: _uuid.v4(),
      worryId: worryId,
      title: title.trim(),
      isCompleted: false,
      createdAt: DateTime.now(),
    );
    _actionSteps.insert(0, step);

    final wIdx = _worries.indexWhere((w) => w.id == worryId);
    if (wIdx != -1 && _worries[wIdx].status != WorryStatus.resolved) {
      _worries[wIdx] = _worries[wIdx].copyWith(
        status: WorryStatus.actionPlan,
        isParked: false,
        updatedAt: DateTime.now(),
      );
      await _storage.saveWorries(_worries);
    }
    await _storage.saveActionSteps(_actionSteps);
    notifyListeners();
    return step;
  }

  Future<void> toggleActionStep(String stepId) async {
    final idx = _actionSteps.indexWhere((s) => s.id == stepId);
    if (idx == -1) return;
    final current = _actionSteps[idx];
    _actionSteps[idx] = current.copyWith(isCompleted: !current.isCompleted);
    await _storage.saveActionSteps(_actionSteps);
    notifyListeners();
  }

  Future<void> deleteActionStep(String stepId) async {
    _actionSteps.removeWhere((s) => s.id == stepId);
    await _storage.saveActionSteps(_actionSteps);
    notifyListeners();
  }

  // ---- Worry Window Sessions ----

  Future<void> saveSession({
    required int durationSeconds,
    required int reviewedCount,
    required int resolvedCount,
    required int actionPlanCount,
  }) async {
    final record = WorryWindowSessionRecord(
      id: _uuid.v4(),
      date: DateTime.now(),
      durationSeconds: durationSeconds,
      reviewedCount: reviewedCount,
      resolvedCount: resolvedCount,
      actionPlanCount: actionPlanCount,
    );
    _sessions.insert(0, record);
    await _storage.saveSessions(_sessions);
    notifyListeners();
  }

  // ---- AI Assistant Chat ----

  Future<ReframeResult> sendChatMessage(String text, {WorryCategory? category}) async {
    final trimmed = text.trim();
    final userMsg = ChatMessage(
      id: _uuid.v4(),
      text: trimmed,
      isUser: true,
      timestamp: DateTime.now(),
    );
    _messages.add(userMsg);

    final analysis = _aiService.analyze(trimmed, category: category);
    final aiMsg = ChatMessage(
      id: _uuid.v4(),
      text: analysis.empatheticReply,
      isUser: false,
      timestamp: DateTime.now(),
      reframedThought: analysis.balancedPerspective,
      thinkingPattern: analysis.thinkingPattern,
      suggestedActions: analysis.actionSteps,
      isCrisisSupport: analysis.isCrisisSupport,
    );
    _messages.add(aiMsg);
    await _storage.saveMessages(_messages);
    notifyListeners();
    return analysis;
  }

  Future<void> clearChat() async {
    _messages = [_aiService.buildWelcomeMessage()];
    await _storage.saveMessages(_messages);
    notifyListeners();
  }

  // ---- Settings, Notifications, Onboarding & Privacy ----

  Future<void> completeOnboarding({
    required String name,
    required TimeOfDay windowTime,
    bool enableReminders = true,
  }) async {
    _settings = _settings.copyWith(
      hasCompletedOnboarding: true,
      userName: name.trim(),
      windowHour: windowTime.hour,
      windowMinute: windowTime.minute,
      dailyReminderEnabled: enableReminders,
    );
    await _storage.saveSettings(_settings);
    notifyListeners();
    if (enableReminders) {
      final granted = await _notificationService.requestPermission();
      if (granted) {
        await _notificationService.syncSchedules(_settings);
      }
    }
  }

  Future<void> updateSettings(AppSettings updated) async {
    _settings = updated;
    await _storage.saveSettings(_settings);
    if (updated.dailyReminderEnabled || updated.motivationReminderEnabled) {
      await _notificationService.syncSchedules(updated);
    } else {
      await _notificationService.cancelAll();
    }
    notifyListeners();
  }

  Future<bool> requestNotificationPermission() async {
    final granted = await _notificationService.requestPermission();
    if (granted) {
      await _notificationService.syncSchedules(_settings);
    }
    return granted;
  }

  Future<bool> sendTestNotification() =>
      _notificationService.sendTestNotification();

  String get effectiveBackendUrl => _settings.backendUrl.trim().isEmpty
      ? BackendApiService.defaultBaseUrl()
      : _settings.backendUrl.trim();

  Future<BackendHealth> checkBackendHealth() =>
      _backendApi.checkHealth(effectiveBackendUrl);

  Future<String> syncWithBackend() async {
    try {
      final result = await _backendApi.syncAll(
        baseUrl: effectiveBackendUrl,
        worries: _worries,
        actionSteps: _actionSteps,
        sessions: _sessions,
      );
      if (result == null) {
        return 'Backend returned an unexpected error.';
      }
      _worries = result.worries..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      _actionSteps = result.actionSteps;
      _sessions = result.sessions..sort((a, b) => b.date.compareTo(a.date));
      _settings = _settings.copyWith(
        lastSyncedAt: result.syncedAt.toIso8601String(),
      );
      await _storage.saveWorries(_worries);
      await _storage.saveActionSteps(_actionSteps);
      await _storage.saveSessions(_sessions);
      await _storage.saveSettings(_settings);
      notifyListeners();
      return 'Synced ${_worries.length} worries, ${_actionSteps.length} steps, and ${_sessions.length} sessions.';
    } catch (_) {
      return 'Could not reach backend at $effectiveBackendUrl.';
    }
  }

  Future<void> enablePin(String pin) async {
    final salt = SecurityService.generateSalt();
    final hash = SecurityService.hashPin(pin, salt);
    _settings = _settings.copyWith(
      pinEnabled: true,
      pinHash: hash,
      pinSalt: salt,
    );
    _isUnlocked = true;
    await _storage.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> disablePin() async {
    _settings = _settings.copyWith(clearPin: true);
    _isUnlocked = true;
    await _storage.saveSettings(_settings);
    notifyListeners();
  }

  bool verifyAndUnlock(String pin) {
    final ok = SecurityService.verifyPin(
      pin,
      _settings.pinHash,
      _settings.pinSalt,
    );
    if (ok) {
      _isUnlocked = true;
      notifyListeners();
    }
    return ok;
  }

  void lockAppIfEnabled() {
    if (_settings.pinEnabled) {
      _isUnlocked = false;
      notifyListeners();
    }
  }

  Future<void> loadSampleData() async {
    final sample = SampleData.build();
    final existingIds = _worries.map((w) => w.id).toSet();
    for (final w in sample.worries) {
      if (!existingIds.contains(w.id)) {
        _worries.add(w);
      }
    }
    _worries.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    final existingSteps = _actionSteps.map((s) => s.id).toSet();
    for (final s in sample.actionSteps) {
      if (!existingSteps.contains(s.id)) {
        _actionSteps.add(s);
      }
    }

    final existingSessions = _sessions.map((s) => s.id).toSet();
    for (final s in sample.sessions) {
      if (!existingSessions.contains(s.id)) {
        _sessions.add(s);
      }
    }
    _sessions.sort((a, b) => b.date.compareTo(a.date));

    await _storage.saveWorries(_worries);
    await _storage.saveActionSteps(_actionSteps);
    await _storage.saveSessions(_sessions);
    notifyListeners();
  }

  Future<void> deleteAllData() async {
    await _storage.clearAllData();
    _worries = [];
    _actionSteps = [];
    _sessions = [];
    _messages = [_aiService.buildWelcomeMessage()];
    _settings = const AppSettings(hasCompletedOnboarding: true);
    _isUnlocked = true;
    _emergencyPeekUnlocked = false;
    await _notificationService.cancelAll();
    await _storage.saveSettings(_settings);
    notifyListeners();
  }

  String _dateKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

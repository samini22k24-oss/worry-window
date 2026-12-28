import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_settings.dart';
import '../models/chat_message.dart';
import '../models/session_record.dart';
import '../models/worry.dart';

class StoredAppData {
  final List<Worry> worries;
  final List<ActionStep> actionSteps;
  final List<ChatMessage> messages;
  final List<WorryWindowSessionRecord> sessions;
  final AppSettings settings;

  const StoredAppData({
    required this.worries,
    required this.actionSteps,
    required this.messages,
    required this.sessions,
    required this.settings,
  });
}

class LocalStorage {
  static const int _schemaVersion = 1;
  static const String _keyVersion = 'ww_schema_version';
  static const String _keyWorries = 'ww_worries';
  static const String _keyActionSteps = 'ww_action_steps';
  static const String _keyMessages = 'ww_chat_messages';
  static const String _keySessions = 'ww_sessions';
  static const String _keySettings = 'ww_settings';

  SharedPreferences? _prefs;

  Future<SharedPreferences> _instance() async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  Future<StoredAppData> loadAll() async {
    final prefs = await _instance();
    final worries = _decodeList(prefs.getString(_keyWorries), Worry.fromJson);
    final actionSteps =
        _decodeList(prefs.getString(_keyActionSteps), ActionStep.fromJson);
    final messages =
        _decodeList(prefs.getString(_keyMessages), ChatMessage.fromJson);
    final sessions = _decodeList(
      prefs.getString(_keySessions),
      WorryWindowSessionRecord.fromJson,
    );
    final settings = _decodeSettings(prefs.getString(_keySettings));

    return StoredAppData(
      worries: worries,
      actionSteps: actionSteps,
      messages: messages,
      sessions: sessions,
      settings: settings,
    );
  }

  Future<void> saveWorries(List<Worry> worries) async {
    final prefs = await _instance();
    await prefs.setInt(_keyVersion, _schemaVersion);
    await prefs.setString(
      _keyWorries,
      jsonEncode(worries.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> saveActionSteps(List<ActionStep> steps) async {
    final prefs = await _instance();
    await prefs.setString(
      _keyActionSteps,
      jsonEncode(steps.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> saveMessages(List<ChatMessage> messages) async {
    final prefs = await _instance();
    await prefs.setString(
      _keyMessages,
      jsonEncode(messages.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> saveSessions(List<WorryWindowSessionRecord> sessions) async {
    final prefs = await _instance();
    await prefs.setString(
      _keySessions,
      jsonEncode(sessions.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> saveSettings(AppSettings settings) async {
    final prefs = await _instance();
    await prefs.setString(_keySettings, jsonEncode(settings.toJson()));
  }

  Future<void> clearAllData() async {
    final prefs = await _instance();
    await prefs.remove(_keyWorries);
    await prefs.remove(_keyActionSteps);
    await prefs.remove(_keyMessages);
    await prefs.remove(_keySessions);
    await prefs.remove(_keySettings);
  }

  List<T> _decodeList<T>(
    String? raw,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      final items = <T>[];
      for (final entry in decoded) {
        if (entry is Map<String, dynamic>) {
          items.add(fromJson(entry));
        } else if (entry is Map) {
          items.add(fromJson(Map<String, dynamic>.from(entry)));
        }
      }
      return items;
    } catch (_) {
      return [];
    }
  }

  AppSettings _decodeSettings(String? raw) {
    if (raw == null || raw.isEmpty) return const AppSettings();
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return AppSettings.fromJson(decoded);
      }
      if (decoded is Map) {
        return AppSettings.fromJson(Map<String, dynamic>.from(decoded));
      }
    } catch (_) {
      // Recover safely with defaults if stored JSON is corrupted.
    }
    return const AppSettings();
  }
}

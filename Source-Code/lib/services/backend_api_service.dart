import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/session_record.dart';
import '../models/worry.dart';

class BackendHealth {
  final bool ok;
  final String message;
  final int worryCount;
  final int actionCount;
  final int sessionCount;

  const BackendHealth({
    required this.ok,
    required this.message,
    this.worryCount = 0,
    this.actionCount = 0,
    this.sessionCount = 0,
  });
}

class SyncPayload {
  final List<Worry> worries;
  final List<ActionStep> actionSteps;
  final List<WorryWindowSessionRecord> sessions;
  final DateTime syncedAt;

  const SyncPayload({
    required this.worries,
    required this.actionSteps,
    required this.sessions,
    required this.syncedAt,
  });
}

class BackendApiService {
  static String defaultBaseUrl() {
    if (kIsWeb) return 'http://127.0.0.1:8081';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8081';
    }
    return 'http://127.0.0.1:8081';
  }

  String _normalize(String baseUrl) {
    final trimmed = baseUrl.trim();
    if (trimmed.isEmpty) return defaultBaseUrl();
    return trimmed.endsWith('/')
        ? trimmed.substring(0, trimmed.length - 1)
        : trimmed;
  }

  Future<BackendHealth> checkHealth(String baseUrl) async {
    final url = Uri.parse('${_normalize(baseUrl)}/api/health');
    try {
      final res = await http.get(url).timeout(const Duration(seconds: 5));
      if (res.statusCode != 200) {
        return BackendHealth(
          ok: false,
          message: 'Server responded with HTTP ${res.statusCode}',
        );
      }
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final counts = (data['counts'] as Map<String, dynamic>?) ?? {};
      return BackendHealth(
        ok: true,
        message: 'Connected to ${data['service'] ?? 'WorryWindow Backend'}',
        worryCount: (counts['worries'] as num?)?.toInt() ?? 0,
        actionCount: (counts['actionSteps'] as num?)?.toInt() ?? 0,
        sessionCount: (counts['sessions'] as num?)?.toInt() ?? 0,
      );
    } catch (e) {
      return BackendHealth(
        ok: false,
        message: 'Could not reach backend ($url). Is the server running?',
      );
    }
  }

  Future<SyncPayload?> syncAll({
    required String baseUrl,
    required List<Worry> worries,
    required List<ActionStep> actionSteps,
    required List<WorryWindowSessionRecord> sessions,
  }) async {
    final url = Uri.parse('${_normalize(baseUrl)}/api/sync');
    final res = await http
        .post(
          url,
          headers: const {'Content-Type': 'application/json'},
          body: jsonEncode({
            'worries': worries.map((w) => w.toJson()).toList(),
            'actionSteps': actionSteps.map((s) => s.toJson()).toList(),
            'sessions': sessions.map((s) => s.toJson()).toList(),
          }),
        )
        .timeout(const Duration(seconds: 8));

    if (res.statusCode != 200) return null;
    final data = jsonDecode(res.body) as Map<String, dynamic>;

    final mergedWorries = ((data['worries'] as List<dynamic>?) ?? [])
        .whereType<Map>()
        .map((e) => Worry.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    final mergedActions = ((data['actionSteps'] as List<dynamic>?) ?? [])
        .whereType<Map>()
        .map((e) => ActionStep.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    final mergedSessions = ((data['sessions'] as List<dynamic>?) ?? [])
        .whereType<Map>()
        .map(
          (e) => WorryWindowSessionRecord.fromJson(
            Map<String, dynamic>.from(e),
          ),
        )
        .toList();

    return SyncPayload(
      worries: mergedWorries,
      actionSteps: mergedActions,
      sessions: mergedSessions,
      syncedAt: DateTime.tryParse(data['syncedAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}

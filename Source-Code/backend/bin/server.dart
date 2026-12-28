import 'dart:convert';
import 'dart:io';

/// WorryWindow local REST API backend server.
///
/// Runs with zero external dependencies using the Dart SDK:
///   dart run bin/server.dart
///
/// Optional environment variables:
///   PORT=8081            Port to listen on (default: 8081)
///   HOST=127.0.0.1       Bind address (use 0.0.0.0 to reach from a phone on LAN)
///   DATA_FILE=...        Path to JSON database file
void main() async {
  final port = int.tryParse(Platform.environment['PORT'] ?? '') ?? 8081;
  final host = Platform.environment['HOST'] ?? '127.0.0.1';
  final dataPath = Platform.environment['DATA_FILE'] ??
      '${Directory.current.path}${Platform.pathSeparator}data${Platform.pathSeparator}worry_window_db.json';

  final store = WorryStore(File(dataPath));
  await store.load();

  final startedAt = DateTime.now().toUtc();
  final server = await HttpServer.bind(host, port);
  stdout.writeln(
    'WorryWindow Backend listening on http://${server.address.address}:${server.port}',
  );
  stdout.writeln('Data file: ${store.file.path}');

  await for (final request in server) {
    await _handleRequest(request, store, startedAt);
  }
}

class WorryStore {
  WorryStore(this.file);

  final File file;
  List<Map<String, dynamic>> worries = [];
  List<Map<String, dynamic>> actionSteps = [];
  List<Map<String, dynamic>> sessions = [];

  Future<void> load() async {
    if (!await file.exists()) {
      await file.parent.create(recursive: true);
      await save();
      return;
    }
    try {
      final raw = await file.readAsString();
      if (raw.trim().isEmpty) return;
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      worries = _listOfMaps(decoded['worries']);
      actionSteps = _listOfMaps(decoded['actionSteps']);
      sessions = _listOfMaps(decoded['sessions']);
    } catch (e) {
      stderr.writeln('Warning: Could not parse DB file ($e). Starting fresh.');
      worries = [];
      actionSteps = [];
      sessions = [];
    }
  }

  Future<void> save() async {
    await file.parent.create(recursive: true);
    final payload = const JsonEncoder.withIndent('  ').convert({
      'schemaVersion': 1,
      'updatedAt': DateTime.now().toUtc().toIso8601String(),
      'worries': worries,
      'actionSteps': actionSteps,
      'sessions': sessions,
    });
    final tmp = File('${file.path}.tmp');
    await tmp.writeAsString(payload, flush: true);
    if (await file.exists()) {
      await file.delete();
    }
    await tmp.rename(file.path);
  }

  Map<String, dynamic> insights() {
    var resolved = 0;
    var unresolved = 0;
    var parked = 0;
    var actionPlan = 0;
    var happened = 0;
    var didNotHappen = 0;
    var partiallyHappened = 0;
    final categories = <String, int>{};

    for (final w in worries) {
      final status = (w['status'] ?? 'parked').toString();
      if (status == 'resolved') resolved++;
      if (status == 'unresolved') unresolved++;
      if (status == 'parked') parked++;
      if (status == 'actionPlan') actionPlan++;

      final outcome = (w['outcome'] ?? 'notReviewed').toString();
      if (outcome == 'happened') happened++;
      if (outcome == 'didNotHappen') didNotHappen++;
      if (outcome == 'partiallyHappened') partiallyHappened++;

      final cat = (w['category'] ?? 'personal').toString();
      categories[cat] = (categories[cat] ?? 0) + 1;
    }

    final reviewed = happened + didNotHappen + partiallyHappened;
    final completedActions =
        actionSteps.where((s) => s['isCompleted'] == true).length;

    return {
      'totalWorries': worries.length,
      'parked': parked,
      'unresolved': unresolved,
      'resolved': resolved,
      'actionPlan': actionPlan,
      'happened': happened,
      'didNotHappen': didNotHappen,
      'partiallyHappened': partiallyHappened,
      'reviewedCount': reviewed,
      'didNotHappenPercent':
          reviewed == 0 ? 0 : ((didNotHappen / reviewed) * 100).round(),
      'totalActionSteps': actionSteps.length,
      'completedActionSteps': completedActions,
      'totalSessions': sessions.length,
      'categoryCounts': categories,
    };
  }

  void mergeSnapshot({
    required List<Map<String, dynamic>> incomingWorries,
    required List<Map<String, dynamic>> incomingActions,
    required List<Map<String, dynamic>> incomingSessions,
  }) {
    // Merge worries by id keeping the newer updatedAt.
    final worryMap = <String, Map<String, dynamic>>{
      for (final w in worries)
        if (w['id'] != null) w['id'].toString(): w,
    };
    for (final incoming in incomingWorries) {
      final id = incoming['id']?.toString();
      if (id == null || id.isEmpty) continue;
      final existing = worryMap[id];
      if (existing == null) {
        worryMap[id] = incoming;
      } else {
        final existingTime =
            DateTime.tryParse(existing['updatedAt']?.toString() ?? '') ??
                DateTime.fromMillisecondsSinceEpoch(0);
        final incomingTime =
            DateTime.tryParse(incoming['updatedAt']?.toString() ?? '') ??
                DateTime.now();
        if (!incomingTime.isBefore(existingTime)) {
          worryMap[id] = incoming;
        }
      }
    }
    worries = worryMap.values.toList()
      ..sort((a, b) => (b['createdAt']?.toString() ?? '')
          .compareTo(a['createdAt']?.toString() ?? ''));

    // Merge action steps by id.
    final stepMap = <String, Map<String, dynamic>>{
      for (final s in actionSteps)
        if (s['id'] != null) s['id'].toString(): s,
    };
    for (final s in incomingActions) {
      final id = s['id']?.toString();
      if (id != null && id.isNotEmpty) {
        stepMap[id] = s;
      }
    }
    actionSteps = stepMap.values.toList();

    // Merge sessions by id.
    final sessMap = <String, Map<String, dynamic>>{
      for (final s in sessions)
        if (s['id'] != null) s['id'].toString(): s,
    };
    for (final s in incomingSessions) {
      final id = s['id']?.toString();
      if (id != null && id.isNotEmpty) {
        sessMap[id] = s;
      }
    }
    sessions = sessMap.values.toList()
      ..sort((a, b) =>
          (b['date']?.toString() ?? '').compareTo(a['date']?.toString() ?? ''));
  }

  static List<Map<String, dynamic>> _listOfMaps(dynamic raw) {
    if (raw is! List) return [];
    return raw
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }
}

Future<void> _handleRequest(
  HttpRequest req,
  WorryStore store,
  DateTime startedAt,
) async {
  // CORS headers for Flutter Web & mobile clients
  final res = req.response;
  res.headers
    ..set('Access-Control-Allow-Origin', '*')
    ..set('Access-Control-Allow-Methods', 'GET, POST, PUT, PATCH, DELETE, OPTIONS')
    ..set('Access-Control-Allow-Headers', 'Content-Type, Authorization');

  if (req.method == 'OPTIONS') {
    res.statusCode = HttpStatus.noContent;
    await res.close();
    return;
  }

  final segments = req.uri.pathSegments;
  try {
    // Health
    if (req.method == 'GET' && _is(segments, ['api', 'health'])) {
      return await _sendJson(res, HttpStatus.ok, {
        'status': 'ok',
        'service': 'WorryWindow Backend API',
        'version': '1.0.0',
        'uptimeSeconds': DateTime.now().toUtc().difference(startedAt).inSeconds,
        'counts': {
          'worries': store.worries.length,
          'actionSteps': store.actionSteps.length,
          'sessions': store.sessions.length,
        },
      });
    }

    // Worries CRUD
    if (req.method == 'GET' && _is(segments, ['api', 'worries'])) {
      return await _sendJson(res, HttpStatus.ok, {'worries': store.worries});
    }

    if (req.method == 'POST' && _is(segments, ['api', 'worries'])) {
      final body = await _readJsonObject(req);
      final text = body['text']?.toString().trim() ?? '';
      if (text.isEmpty) {
        return await _sendJson(res, HttpStatus.badRequest, {'error': 'text is required'});
      }
      final now = DateTime.now().toIso8601String();
      final worry = <String, dynamic>{
        'id': body['id']?.toString() ?? 'srv-${DateTime.now().microsecondsSinceEpoch}',
        'text': text,
        'category': body['category']?.toString() ?? 'personal',
        'status': body['status']?.toString() ?? 'parked',
        'outcome': body['outcome']?.toString() ?? 'notReviewed',
        'intensity': (body['intensity'] as num?)?.toInt().clamp(1, 5) ?? 3,
        'isControllable': body['isControllable'] as bool? ?? true,
        'isParked': body['isParked'] as bool? ?? true,
        'createdAt': body['createdAt']?.toString() ?? now,
        'updatedAt': now,
        'reframedThought': body['reframedThought'],
        'reflectionNote': body['reflectionNote'],
        'reviewedAt': body['reviewedAt'],
      };
      store.worries.removeWhere((w) => w['id'] == worry['id']);
      store.worries.insert(0, worry);
      await store.save();
      return await _sendJson(res, HttpStatus.created, worry);
    }

    if (req.method == 'PUT' &&
        segments.length == 3 &&
        segments[0] == 'api' &&
        segments[1] == 'worries') {
      final id = segments[2];
      final idx = store.worries.indexWhere((w) => w['id']?.toString() == id);
      if (idx == -1) {
        return await _sendJson(res, HttpStatus.notFound, {'error': 'worry not found'});
      }
      final body = await _readJsonObject(req);
      final updated = <String, dynamic>{
        ...store.worries[idx],
        ...body,
        'id': id,
        'updatedAt': DateTime.now().toIso8601String(),
      };
      store.worries[idx] = updated;
      await store.save();
      return await _sendJson(res, HttpStatus.ok, updated);
    }

    if (req.method == 'DELETE' &&
        segments.length == 3 &&
        segments[0] == 'api' &&
        segments[1] == 'worries') {
      final id = segments[2];
      store.worries.removeWhere((w) => w['id']?.toString() == id);
      store.actionSteps.removeWhere((s) => s['worryId']?.toString() == id);
      await store.save();
      return await _sendJson(res, HttpStatus.ok, {'deleted': id});
    }

    // Action steps CRUD
    if (req.method == 'GET' && _is(segments, ['api', 'actions'])) {
      return await _sendJson(res, HttpStatus.ok, {'actionSteps': store.actionSteps});
    }

    if (req.method == 'POST' && _is(segments, ['api', 'actions'])) {
      final body = await _readJsonObject(req);
      final title = body['title']?.toString().trim() ?? '';
      if (title.isEmpty) {
        return await _sendJson(res, HttpStatus.badRequest, {'error': 'title is required'});
      }
      final step = <String, dynamic>{
        'id': body['id']?.toString() ?? 'act-${DateTime.now().microsecondsSinceEpoch}',
        'worryId': body['worryId']?.toString() ?? '',
        'title': title,
        'isCompleted': body['isCompleted'] as bool? ?? false,
        'createdAt': body['createdAt']?.toString() ?? DateTime.now().toIso8601String(),
      };
      store.actionSteps.insert(0, step);
      await store.save();
      return await _sendJson(res, HttpStatus.created, step);
    }

    if (req.method == 'PATCH' &&
        segments.length == 4 &&
        segments[0] == 'api' &&
        segments[1] == 'actions' &&
        segments[3] == 'toggle') {
      final id = segments[2];
      final idx = store.actionSteps.indexWhere((s) => s['id']?.toString() == id);
      if (idx == -1) {
        return await _sendJson(res, HttpStatus.notFound, {'error': 'action step not found'});
      }
      final current = store.actionSteps[idx]['isCompleted'] == true;
      store.actionSteps[idx] = {
        ...store.actionSteps[idx],
        'isCompleted': !current,
      };
      await store.save();
      return await _sendJson(res, HttpStatus.ok, store.actionSteps[idx]);
    }

    if (req.method == 'DELETE' &&
        segments.length == 3 &&
        segments[0] == 'api' &&
        segments[1] == 'actions') {
      final id = segments[2];
      store.actionSteps.removeWhere((s) => s['id']?.toString() == id);
      await store.save();
      return await _sendJson(res, HttpStatus.ok, {'deleted': id});
    }

    // Sessions
    if (req.method == 'GET' && _is(segments, ['api', 'sessions'])) {
      return await _sendJson(res, HttpStatus.ok, {'sessions': store.sessions});
    }

    if (req.method == 'POST' && _is(segments, ['api', 'sessions'])) {
      final body = await _readJsonObject(req);
      final record = <String, dynamic>{
        'id': body['id']?.toString() ?? 'ses-${DateTime.now().microsecondsSinceEpoch}',
        'date': body['date']?.toString() ?? DateTime.now().toIso8601String(),
        'durationSeconds': (body['durationSeconds'] as num?)?.toInt() ?? 0,
        'reviewedCount': (body['reviewedCount'] as num?)?.toInt() ?? 0,
        'resolvedCount': (body['resolvedCount'] as num?)?.toInt() ?? 0,
        'actionPlanCount': (body['actionPlanCount'] as num?)?.toInt() ?? 0,
      };
      store.sessions.insert(0, record);
      await store.save();
      return await _sendJson(res, HttpStatus.created, record);
    }

    // Insights
    if (req.method == 'GET' && _is(segments, ['api', 'insights'])) {
      return await _sendJson(res, HttpStatus.ok, store.insights());
    }

    // AI Reframe endpoint (local CBT helper, crisis-safe)
    if (req.method == 'POST' && _is(segments, ['api', 'ai', 'reframe'])) {
      final body = await _readJsonObject(req);
      final thought = body['text']?.toString().trim() ?? '';
      if (thought.isEmpty) {
        return await _sendJson(res, HttpStatus.badRequest, {'error': 'text is required'});
      }
      return await _sendJson(res, HttpStatus.ok, _analyzeThought(thought));
    }

    // Full bidirectional sync endpoint
    if (req.method == 'POST' && _is(segments, ['api', 'sync'])) {
      final body = await _readJsonObject(req);
      store.mergeSnapshot(
        incomingWorries: WorryStore._listOfMaps(body['worries']),
        incomingActions: WorryStore._listOfMaps(body['actionSteps']),
        incomingSessions: WorryStore._listOfMaps(body['sessions']),
      );
      await store.save();
      return await _sendJson(res, HttpStatus.ok, {
        'syncedAt': DateTime.now().toUtc().toIso8601String(),
        'worries': store.worries,
        'actionSteps': store.actionSteps,
        'sessions': store.sessions,
        'insights': store.insights(),
      });
    }

    // Delete all stored server data
    if (req.method == 'DELETE' && _is(segments, ['api', 'data'])) {
      store.worries = [];
      store.actionSteps = [];
      store.sessions = [];
      await store.save();
      return await _sendJson(res, HttpStatus.ok, {'cleared': true});
    }

    return await _sendJson(res, HttpStatus.notFound, {
      'error': 'Route not found',
      'path': req.uri.path,
    });
  } catch (e) {
    return await _sendJson(res, HttpStatus.internalServerError, {
      'error': 'Server error',
      'detail': e.toString(),
    });
  }
}

bool _is(List<String> segments, List<String> expected) {
  if (segments.length != expected.length) return false;
  for (var i = 0; i < segments.length; i++) {
    if (segments[i] != expected[i]) return false;
  }
  return true;
}

Future<Map<String, dynamic>> _readJsonObject(HttpRequest req) async {
  final raw = await utf8.decoder.bind(req).join();
  if (raw.trim().isEmpty) return {};
  final decoded = jsonDecode(raw);
  if (decoded is Map<String, dynamic>) return decoded;
  if (decoded is Map) return Map<String, dynamic>.from(decoded);
  return {};
}

Future<void> _sendJson(
  HttpResponse res,
  int statusCode,
  Map<String, dynamic> body,
) async {
  res
    ..statusCode = statusCode
    ..headers.contentType = ContentType.json
    ..write(jsonEncode(body));
  await res.close();
}

Map<String, dynamic> _analyzeThought(String text) {
  final lower = text.toLowerCase();
  final isCrisis = RegExp(
    r'\b(kill myself|end my life|suicide|want to die|hurt myself|self harm|self-harm|no reason to live)\b',
  ).hasMatch(lower);

  if (isCrisis) {
    return {
      'thinkingPattern': 'Extra care needed',
      'empatheticReply':
          'It sounds like you are carrying something very heavy. Please reach out to someone you trust or a local helpline right away (988 in US/Canada, 111 in UK, or local emergency services).',
      'balancedPerspective':
          'You do not have to carry this alone — real support is available.',
      'actionSteps': [
        'Reach out to a trusted friend, family member, or helpline now',
        'Move to a safe space and take three slow breaths',
      ],
      'isControllable': true,
      'isCrisisSupport': true,
    };
  }

  final pattern = lower.contains('what if') || lower.contains('worst')
      ? 'Catastrophizing / "What if" spiral'
      : lower.contains('always') || lower.contains('never') || lower.contains('fail')
          ? 'All-or-nothing thinking'
          : lower.contains('upset') || lower.contains('hate') || lower.contains('judge')
              ? 'Mind reading'
              : 'Uncertainty & over-responsibility';

  final controllable = !RegExp(
    r'\b(weather|traffic|past|yesterday|can.?t control|cannot control|out of my hands)\b',
  ).hasMatch(lower);

  return {
    'thinkingPattern': pattern,
    'empatheticReply':
        'Thank you for writing this down. Holding onto worries all day is exhausting — let us separate the fear from one gentle next step.',
    'balancedPerspective': controllable
        ? 'A single worry is a possibility, not a certainty. One calm 10-minute step gives more clarity than hours of overthinking.'
        : 'Since this part sits outside your direct control right now, focusing on self-care and grounding helps protect your peace.',
    'actionSteps': controllable
        ? [
            'Break the worry into one tiny 10-minute action you can do today',
            'Park the remaining "what ifs" for your next 15-minute Worry Window',
          ]
        : [
            'Take 2 minutes for slow 4-6 breathing',
            'Label the worry "Not actionable right now" and return to your day',
          ],
    'isControllable': controllable,
    'isCrisisSupport': false,
    'disclaimer':
        'Supportive well-being tool only; does not diagnose or replace professional care.',
  };
}

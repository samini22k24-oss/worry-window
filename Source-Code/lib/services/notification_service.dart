import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../models/app_settings.dart';

class NotificationService {
  static const MethodChannel _channel =
      MethodChannel('com.worrywindow.app/notifications');

  bool get _isAndroid => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<bool> requestPermission() async {
    if (!_isAndroid) return false;
    try {
      final result = await _channel.invokeMethod<bool>('requestPermission');
      return result ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> syncSchedules(AppSettings settings) async {
    if (!_isAndroid) return false;
    try {
      final result = await _channel.invokeMethod<bool>('scheduleReminders', {
        'dailyEnabled': settings.dailyReminderEnabled,
        'dailyHour': settings.windowHour,
        'dailyMinute': settings.windowMinute,
        'motivationEnabled': settings.motivationReminderEnabled,
        'motivationHour': settings.motivationHour,
        'motivationMinute': settings.motivationMinute,
      });
      return result ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> cancelAll() async {
    if (!_isAndroid) return;
    try {
      await _channel.invokeMethod('cancelReminders');
    } catch (_) {}
  }

  Future<bool> sendTestNotification({
    String title = 'WorryWindow Reminder',
    String body = 'Your worries can wait. Give them just 15 minutes today.',
  }) async {
    if (!_isAndroid) return false;
    try {
      final result = await _channel.invokeMethod<bool>('showTestNotification', {
        'title': title,
        'body': body,
      });
      return result ?? false;
    } catch (_) {
      return false;
    }
  }
}

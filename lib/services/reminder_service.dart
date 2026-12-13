import 'package:flutter/services.dart';

class ReminderService {
  const ReminderService._();

  static const _channel = MethodChannel('lebar_book/reminder');

  static Future<void> scheduleDaily({
    required int hour,
    required int minute,
    required String title,
    required String body,
  }) async {
    try {
      await _channel.invokeMethod<bool>('scheduleDaily', {
        'hour': hour,
        'minute': minute,
        'title': title,
        'body': body,
      });
    } on MissingPluginException {
      // Ignored in tests or unsupported platforms.
    } on PlatformException {
      // Ignore transient permission denials gracefully.
    }
  }

  static Future<void> cancelDaily() async {
    try {
      await _channel.invokeMethod<bool>('cancelDaily');
    } on MissingPluginException {
      // Ignored in tests.
    } on PlatformException {
      // Ignore gracefully.
    }
  }

  static Future<void> showTest({
    required String title,
    required String body,
  }) async {
    try {
      await _channel.invokeMethod<bool>('showTest', {
        'title': title,
        'body': body,
      });
    } on MissingPluginException {
      // Ignored in tests.
    } on PlatformException {
      // Ignore gracefully.
    }
  }
}

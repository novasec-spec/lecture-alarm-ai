import 'package:alarm/alarm.dart';
import 'package:flutter/foundation.dart';

class AlarmManagerService {
  static Future<void> init() async {
    try {
      await Alarm.init();
    } catch (e) {
      debugPrint('Error initializing alarm: $e');
    }
  }

  static Future<void> setLectureAlarm({
    required int id,
    required DateTime dateTime,
    required String title,
    required String body,
  }) async {
    try {
      final alarmSettings = AlarmSettings(
        id: id,
        dateTime: dateTime,
        assetAudioPath: 'assets/alarm.mp3',
        loopAudio: true,
        vibrate: true,
        fadeDuration: 3.0,
        notificationSettings: NotificationSettings(
          title: title,
          body: body,
          stopButton: 'Stop',
        ),
      );
      await Alarm.set(alarmSettings: alarmSettings);
    } catch (e) {
      debugPrint('Error setting alarm: $e');
    }
  }

  static Future<void> stopAlarm(int id) async {
    try {
      await Alarm.stop(id);
    } catch (e) {
      debugPrint('Error stopping alarm: $e');
    }
  }
}

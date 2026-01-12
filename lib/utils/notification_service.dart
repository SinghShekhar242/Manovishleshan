import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tzdata;

class NotificationService {
  static final _notifications = FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    tzdata.initializeTimeZones();

    const androidSettings =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const settings = InitializationSettings(android: androidSettings);

    await _notifications.initialize(settings);
  }

  // ☀️ Morning Diary Reminder
  static Future<void> scheduleMorningReminder() async {
    await _notifications.zonedSchedule(
      1,
      'Good Morning ☀️',
      'Start your day with a calm thought. Write today’s diary.',
      _nextTime(hour: 9),
      _details(),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
      UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  // 🌙 Night Diary Reminder
  static Future<void> scheduleNightReminder() async {
    await _notifications.zonedSchedule(
      2,
      'Good Night 🌙',
      'Before you sleep, take a moment to reflect on your day.',
      _nextTime(hour: 21),
      _details(),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
      UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  // 💙 Random Motivation
  static Future<void> showMotivation() async {
    final messages = [
      'You are doing better than you think 💙',
      'Small steps every day matter 🌱',
      'Your feelings are valid.',
      'Take a deep breath. You’re not alone.',
    ];

    messages.shuffle();

    await _notifications.show(
      3,
      'Manovishleshan',
      messages.first,
      _details(),
    );
  }

  static NotificationDetails _details() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        'manovishleshan_channel',
        'Daily Reminders',
        importance: Importance.high,
        priority: Priority.high,
      ),
    );
  }

  static tz.TZDateTime _nextTime({required int hour}) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled =
    tz.TZDateTime(tz.local, now.year, now.month, now.day, hour);

    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }
}

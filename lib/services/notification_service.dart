import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import 'database_service.dart';

class NotificationService {
  static final NotificationService instance = NotificationService._internal();

  NotificationService._internal();

  final FlutterLocalNotificationsPlugin notifications =
  FlutterLocalNotificationsPlugin();

  // Set up Android notifications and the device time zone.
  Future<void> initialize() async {
    tz.initializeTimeZones();

    final timeZone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(timeZone.identifier));

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    const settings = InitializationSettings(
      android: androidSettings,
    );

    await notifications.initialize(settings: settings);
  }

  // Read the saved reminder preference from SQLite.
  Future<bool> areBreakRemindersEnabled() async {
    try {
      final settings = await DatabaseService.instance.getUserSettings();
      return settings['notifications_enabled'] == 1;
    } catch (error) {
      // If settings cannot be read, let the timer run quietly.
      return false;
    }
  }

  // Ask for Android permission only when reminders are enabled.
  Future<bool> requestPermission() async {
    final remindersEnabled = await areBreakRemindersEnabled();

    if (!remindersEnabled) {
      return false;
    }

    final android = notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    if (android == null) {
      return false;
    }

    final allowed = await android.requestNotificationsPermission();
    return allowed ?? false;
  }

  // Schedule a reminder using the latest saved preference.
  Future<void> scheduleBreakReminder(int seconds) async {
    if (seconds <= 0) return;

    final remindersEnabled = await areBreakRemindersEnabled();
    if (!remindersEnabled) return;

    const androidDetails = AndroidNotificationDetails(
      'break_reminders',
      'Break Reminders',
      channelDescription: 'Reminders to take healthy breaks',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
    );

    const details = NotificationDetails(android: androidDetails);
    final reminderTime = tz.TZDateTime.now(tz.local).add(
      Duration(seconds: seconds),
    );

    await notifications.zonedSchedule(
      id: 1,
      title: 'Time to Take a Break!',
      body: 'Stand up, stretch and relax your eyes.',
      scheduledDate: reminderTime,
      notificationDetails: details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  // Cancel the pending reminder when the timer pauses or resets.
  Future<void> cancelBreakReminder() async {
    await notifications.cancel(id: 1);
  }
}
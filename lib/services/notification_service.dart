import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

// Notification service
class NotificationService {

  static final NotificationService instance =
  NotificationService._internal();

  NotificationService._internal();

  final FlutterLocalNotificationsPlugin notifications =
  FlutterLocalNotificationsPlugin();

  // Initialize notification service
  Future<void> initialize() async {

    tz.initializeTimeZones();

    final timeZone = await FlutterTimezone.getLocalTimezone();

    tz.setLocalLocation(
      tz.getLocation(timeZone.identifier),
    );

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    const settings = InitializationSettings(
      android: androidSettings,
    );

    await notifications.initialize(
      settings: settings,
    );
  }

  // Request notification permission
  Future<bool> requestPermission() async {

    final android = notifications
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    if (android != null) {

      final allowed =
      await android.requestNotificationsPermission();

      return allowed ?? false;

    } else {

      return false;
    }
  }

  // Schedule break reminder
  Future<void> scheduleBreakReminder(int seconds) async {

    if (seconds <= 0) {
      return;
    }

    const androidDetails = AndroidNotificationDetails(
      'break_reminders',
      'Break Reminders',
      channelDescription: 'Reminders to take healthy breaks',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
    );

    await notifications.zonedSchedule(
      id: 1,
      title: 'Time to Take a Break!',
      body: 'Stand up, stretch and relax your eyes.',
      scheduledDate: tz.TZDateTime.now(tz.local).add(
        Duration(seconds: seconds),
      ),
      notificationDetails: details,
      androidScheduleMode:
      AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  // Cancel break reminder
  Future<void> cancelBreakReminder() async {

    await notifications.cancel(id: 1);
  }
}
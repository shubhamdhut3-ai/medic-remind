import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:intl/intl.dart';
import '../models/medicine.dart';
import '../models/reminder_notification.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) return;

    tz.initializeTimeZones();
    
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    await _flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    _isInitialized = true;
  }

  Future<bool> requestPermissions() async {
    final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
        _flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    if (androidImplementation != null) {
      final bool? granted = await androidImplementation.requestNotificationsPermission();
      return granted ?? false;
    }

    // For iOS, permissions are requested during initialization
    // Return true as a default for other platforms

    return false;
  }

  Future<void> scheduleReminderForMedicine(Medicine medicine) async {
    try {
      if (!_isInitialized) await initialize();

      // Cancel existing notifications for this medicine
      await cancelRemindersForMedicine(medicine.id);

      for (String timeString in medicine.reminderTimes) {
        await _scheduleNotification(
          medicine.id.hashCode + timeString.hashCode,
          medicine.name,
          'Time to take your ${medicine.dosage}',
          timeString,
          medicine.id,
        );
      }
    } catch (e, stackTrace) {
      print('Error scheduling reminders for medicine ${medicine.name}: $e');
      print('Stack trace: $stackTrace');
      // Don't rethrow - notification scheduling failure shouldn't prevent medicine creation
    }
  }

  Future<void> _scheduleNotification(
    int id,
    String title,
    String body,
    String timeString,
    String medicineId,
  ) async {
    try {
      final DateTime scheduledTime = _parseTimeString(timeString);
      final tz.TZDateTime tzScheduledTime = tz.TZDateTime.from(scheduledTime, tz.local);

      const AndroidNotificationDetails androidPlatformChannelSpecifics =
          AndroidNotificationDetails(
        'medicine_reminders',
        'Medicine Reminders',
        channelDescription: 'Notifications for medicine reminders',
        importance: Importance.high,
        priority: Priority.high,
        showWhen: true,
      );

      const DarwinNotificationDetails iosPlatformChannelSpecifics =
          DarwinNotificationDetails(
        categoryIdentifier: 'medicine_reminder',
      );

      const NotificationDetails platformChannelSpecifics = NotificationDetails(
        android: androidPlatformChannelSpecifics,
        iOS: iosPlatformChannelSpecifics,
      );

      await _flutterLocalNotificationsPlugin.zonedSchedule(
        id,
        title,
        body,
        tzScheduledTime,
        platformChannelSpecifics,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
        payload: medicineId,
      );
    } catch (e, stackTrace) {
      print('Error scheduling notification: $e');
      print('Stack trace: $stackTrace');
      // Don't rethrow here as notification failure shouldn't prevent medicine creation
    }
  }

  DateTime _parseTimeString(String timeString) {
    try {
      final DateFormat format = DateFormat('HH:mm');
      final DateTime parsedTime = format.parse(timeString);
      
      final DateTime now = DateTime.now();
      DateTime scheduledTime = DateTime(
        now.year,
        now.month,
        now.day,
        parsedTime.hour,
        parsedTime.minute,
      );

      // If the scheduled time has already passed today, schedule for tomorrow
      if (scheduledTime.isBefore(now)) {
        scheduledTime = scheduledTime.add(const Duration(days: 1));
      }

      return scheduledTime;
    } catch (e) {
      print('Error parsing time string: $e');
      // Default to current time + 1 hour if parsing fails
      return DateTime.now().add(const Duration(hours: 1));
    }
  }

  Future<void> cancelRemindersForMedicine(String medicineId) async {
    // This is a simplified approach. In a real app, you'd want to store
    // notification IDs to cancel them properly
    final List<PendingNotificationRequest> pendingNotifications =
        await _flutterLocalNotificationsPlugin.pendingNotificationRequests();

    for (final notification in pendingNotifications) {
      if (notification.payload == medicineId) {
        await _flutterLocalNotificationsPlugin.cancel(notification.id);
      }
    }
  }

  Future<void> cancelAllNotifications() async {
    await _flutterLocalNotificationsPlugin.cancelAll();
  }

  void _onNotificationTapped(NotificationResponse notificationResponse) {
    final String? payload = notificationResponse.payload;
    if (payload != null) {
      // Handle notification tap - could navigate to medicine details
      print('Notification tapped for medicine: $payload');
    }
  }

  Future<List<ReminderNotification>> getUpcomingReminders(List<Medicine> medicines) async {
    final List<ReminderNotification> reminders = [];

    for (final medicine in medicines) {
      if (!medicine.isActive) continue;

      for (final timeString in medicine.reminderTimes) {
        final DateTime nextReminder = _parseTimeString(timeString);
        
        reminders.add(ReminderNotification(
          id: '${medicine.id}_$timeString',
          medicineId: medicine.id,
          medicineName: medicine.name,
          time: timeString,
          isEnabled: true,
          nextReminder: nextReminder,
        ));
      }
    }

    // Sort by next reminder time
    reminders.sort((a, b) => a.nextReminder.compareTo(b.nextReminder));
    return reminders;
  }
}
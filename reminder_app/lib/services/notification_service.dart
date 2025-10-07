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

    // Initialize timezone data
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

    final bool? initialized = await _flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    print('Notifications initialized: $initialized');
    
    // Request permissions explicitly for Android 13+
    if (initialized ?? false) {
      await _requestNotificationPermissions();
    }

    _isInitialized = true;
  }

  Future<void> _requestNotificationPermissions() async {
    final androidImplementation =
        _flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    if (androidImplementation != null) {
      final bool? granted = await androidImplementation.requestNotificationsPermission();
      print('Notification permission granted: ${granted ?? false}');
    }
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
    return true;
  }

  Future<void> showTestNotification() async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'test_channel',
      'Test Notifications',
      channelDescription: 'Test notifications for debugging',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    try {
      // Show immediate notification
      await _flutterLocalNotificationsPlugin.show(
        999,
        'Test Notification - Immediate',
        'This is an immediate test notification',
        notificationDetails,
      );
      print('Immediate test notification shown');

      // Schedule notification for 5 seconds from now
      final scheduledDate = tz.TZDateTime.now(tz.local).add(const Duration(seconds: 5));
      
      await _flutterLocalNotificationsPlugin.zonedSchedule(
        998,
        'Test Notification - Scheduled',
        'This notification was scheduled for 5 seconds from now',
        scheduledDate,
        notificationDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
      print('Scheduled test notification for: $scheduledDate');
      
    } catch (e) {
      print('Error showing test notification: $e');
      rethrow;
    }
  }

  Future<bool> checkNotificationPermissions() async {
    final androidImplementation =
        _flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    
    if (androidImplementation != null) {
      final bool? granted = await androidImplementation.areNotificationsEnabled();
      print('Notifications enabled: ${granted ?? false}');
      return granted ?? false;
    }
    
    return true; // Assume enabled for other platforms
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

      final AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
        'medicine_channel',
        'Medicine Reminders',
        channelDescription: 'Notifications for medicine reminders',
        importance: Importance.high,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
        showWhen: true,
        icon: '@mipmap/ic_launcher',
        actions: <AndroidNotificationAction>[
          AndroidNotificationAction(
            'mark_taken',
            'Taken ✓',
          ),
          AndroidNotificationAction(
            'snooze',
            'Snooze 10min',
          ),
        ],
      );

      const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      final NotificationDetails notificationDetails = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      print('Scheduling notification for: ${tzScheduledTime.toString()}');
      print('Current time: ${tz.TZDateTime.now(tz.local).toString()}');
      
      await _flutterLocalNotificationsPlugin.zonedSchedule(
        id,
        title,
        body,
        tzScheduledTime,
        notificationDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
        payload: medicineId,
      );
      print('Notification scheduled successfully with ID: $id');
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
    try {
      final payload = notificationResponse.payload;
      print('Handling notification response with payload: $payload, actionId: ${notificationResponse.actionId}');
      
      if (payload != null) {
        if (notificationResponse.actionId == 'mark_taken') {
          // Mark the medicine as taken
          print('Medicine $payload marked as taken from notification');
          // This should trigger the app to update the UI accordingly
          _handleMedicineTaken(payload);
        } else if (notificationResponse.actionId == 'snooze') {
          // Handle snooze
          print('Medicine $payload snoozed for 10 minutes');
          _handleSnooze(payload);
        } else {
          // Regular notification tap
          print('Notification tapped for medicine: $payload');
        }
      } else {
        print('Notification response has no payload');
      }
    } catch (e) {
      print('Error handling notification response: $e');
    }
  }

  Future<void> _handleMedicineTaken(String medicineId) async {
    try {
      // Cancel any pending notifications for this medicine
      await cancelRemindersForMedicine(medicineId);
      print('Medicine $medicineId marked as taken and notifications cancelled');
    } catch (e) {
      print('Error handling medicine taken: $e');
    }
  }

  Future<void> _handleSnooze(String medicineId) async {
    try {
      // Schedule a new notification 10 minutes from now
      final snoozeTime = tz.TZDateTime.now(tz.local).add(const Duration(minutes: 10));
      
      final AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
        'medicine_channel',
        'Medicine Reminders',
        channelDescription: 'Notifications for medicine reminders',
        importance: Importance.high,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
        showWhen: true,
        icon: '@mipmap/ic_launcher',
        actions: <AndroidNotificationAction>[
          AndroidNotificationAction(
            'mark_taken',
            'Taken ✓',
          ),
          AndroidNotificationAction(
            'snooze',
            'Snooze 10min',
          ),
        ],
      );

      const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      final NotificationDetails notificationDetails = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _flutterLocalNotificationsPlugin.zonedSchedule(
        DateTime.now().millisecondsSinceEpoch % 2147483647, // Generate unique ID
        'Medicine Reminder (Snoozed)',
        'Time to take your medicine',
        snoozeTime,
        notificationDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: medicineId,
      );
      
      print('Medicine $medicineId snoozed for 10 minutes');
    } catch (e) {
      print('Error handling snooze: $e');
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
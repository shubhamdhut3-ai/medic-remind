import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'services/auth_service.dart';
import 'widgets/auth_wrapper.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print('Firebase initialized successfully');
  } catch (e) {
    print('Firebase initialization failed: $e');
    // Continue without Firebase - the app will show a mock login
  }

  // Initialize timezone
  tz.initializeTimeZones();

  // Initialize notifications
  await _initializeNotifications();

  runApp(const MyApp());
}

Future<void> _initializeNotifications() async {
  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher');

  const DarwinInitializationSettings initializationSettingsIOS =
      DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

  const InitializationSettings initializationSettings = InitializationSettings(
    android: initializationSettingsAndroid,
    iOS: initializationSettingsIOS,
  );

  final bool? initialized = await flutterLocalNotificationsPlugin.initialize(
    initializationSettings,
    onDidReceiveNotificationResponse: (NotificationResponse response) {
      print('Notification tapped: ${response.payload}');
      _handleNotificationResponse(response);
    },
  );
  
  print('Notifications initialized: $initialized');
  
  // Request permissions explicitly for Android 13+
  if (initialized ?? false) {
    await _requestNotificationPermissions();
  }
}

Future<void> _requestNotificationPermissions() async {
  final androidImplementation =
      flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
  if (androidImplementation != null) {
    final bool? granted = await androidImplementation.requestNotificationsPermission();
    print('Notification permission granted: ${granted ?? false}');
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => AuthService(),
      child: MaterialApp(
        title: 'Medic Reminder',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
          useMaterial3: true,
        ),
        home: const AuthWrapper(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

class MedicineReminderPage extends StatefulWidget {
  const MedicineReminderPage({super.key});

  @override
  State<MedicineReminderPage> createState() => _MedicineReminderPageState();
}

class _MedicineReminderPageState extends State<MedicineReminderPage> {
  final TextEditingController _medicineNameController = TextEditingController();
  DateTime? _selectedDateTime;
  final List<MedicineReminder> _reminders = [];
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    // Set up a timer to refresh UI every 2 seconds to show updated status
    _refreshTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      try {
        if (mounted) {
          setState(() {
            // This will refresh the UI to show updated taken status
          });
        }
      } catch (e) {
        print('Timer setState error: $e');
      }
    });
  }
  static int _notificationCounter = 0;

  int _generateNotificationId() {
    _notificationCounter = (_notificationCounter + 1) % 2147483647; // Keep within 32-bit signed int range
    return _notificationCounter;
  }

  @override
  void dispose() {
    _medicineNameController.dispose();
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _selectDateTime() async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (pickedDate != null && mounted) {
      final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );

      if (pickedTime != null && mounted) {
        setState(() {
          _selectedDateTime = DateTime(
            pickedDate.year,
            pickedDate.month,
            pickedDate.day,
            pickedTime.hour,
            pickedTime.minute,
          );
        });
      }
    }
  }

  Future<void> _scheduleNotification(MedicineReminder reminder) async {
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

    final scheduledDate = tz.TZDateTime.from(reminder.dateTime, tz.local);
    print('Scheduling notification for: ${scheduledDate.toString()}');
    print('Current time: ${tz.TZDateTime.now(tz.local).toString()}');
    
    try {
      await flutterLocalNotificationsPlugin.zonedSchedule(
        reminder.id,
        'Medicine Reminder',
        'Time to take your ${reminder.medicineName}',
        scheduledDate,
        notificationDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: reminder.id.toString(),
      );
      print('Notification scheduled successfully with ID: ${reminder.id}');
    } catch (e) {
      print('Error scheduling notification: $e');
    }
  }

  Future<void> _showTestNotification() async {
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

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
    );

    try {
      // Show immediate notification
      await flutterLocalNotificationsPlugin.show(
        999,
        'Test Notification - Immediate',
        'This is an immediate test notification',
        notificationDetails,
      );
      print('Immediate test notification shown');

      // Schedule notification for 5 seconds from now
      final scheduledDate = tz.TZDateTime.now(tz.local).add(const Duration(seconds: 5));
      
      await flutterLocalNotificationsPlugin.zonedSchedule(
        998,
        'Test Notification - Scheduled',
        'This notification was scheduled for 5 seconds from now',
        scheduledDate,
        notificationDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
      print('Scheduled test notification for: $scheduledDate');
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Test notifications sent! One immediate, one in 5 seconds.'),
            duration: Duration(seconds: 6),
          ),
        );
      }
    } catch (e) {
      print('Error showing test notification: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  void _addReminder() async {
    if (_medicineNameController.text.isNotEmpty && _selectedDateTime != null) {
      final reminder = MedicineReminder(
        id: _generateNotificationId(),
        medicineName: _medicineNameController.text,
        dateTime: _selectedDateTime!,
      );

      print('Adding reminder: ${reminder.medicineName} at ${reminder.dateTime}');
      
      await _scheduleNotification(reminder);

      if (mounted) {
        setState(() {
          _reminders.add(reminder);
          globalReminders.add(reminder); // Add to global list for notification callbacks
          _medicineNameController.clear();
          _selectedDateTime = null;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Reminder set for ${_formatDateTime(reminder.dateTime)}!')),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Please fill all fields')));
      }
    }
  }

  void _markReminderTaken(MedicineReminder reminder) {
    setState(() {
      reminder.markAsTaken();
    });
    // Cancel the notification since it's been taken
    flutterLocalNotificationsPlugin.cancel(reminder.id);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${reminder.medicineName} marked as taken!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _removeReminder(MedicineReminder reminder) async {
    await flutterLocalNotificationsPlugin.cancel(reminder.id);
    if (mounted) {
      setState(() {
        _reminders.remove(reminder);
        globalReminders.removeWhere((r) => r.id == reminder.id);
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Reminder cancelled')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Medicine Reminder'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Add New Reminder',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _medicineNameController,
                      decoration: const InputDecoration(
                        labelText: 'Medicine Name',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.medical_services),
                      ),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: _selectDateTime,
                      icon: const Icon(Icons.access_time),
                      label: Text(
                        _selectedDateTime == null
                            ? 'Select Date & Time'
                            : 'Selected: ${_formatDateTime(_selectedDateTime!)}',
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: _addReminder,
                      icon: const Icon(Icons.add_alert),
                      label: const Text('Set Reminder'),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: _showTestNotification,
                      icon: const Icon(Icons.notification_important),
                      label: const Text('Test Notification'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Active Reminders',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _reminders.isEmpty
                  ? const Center(
                      child: Text(
                        'No reminders set yet',
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _reminders.length,
                      itemBuilder: (context, index) {
                        final reminder = _reminders[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: Icon(
                              reminder.isTaken ? Icons.check_circle : Icons.medication,
                              color: reminder.isTaken ? Colors.green : Colors.blue,
                            ),
                            title: Text(
                              reminder.medicineName,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                decoration: reminder.isTaken ? TextDecoration.lineThrough : null,
                                color: reminder.isTaken ? Colors.grey : null,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(_formatDateTime(reminder.dateTime)),
                                if (reminder.isTaken)
                                  Text(
                                    'Taken at: ${_formatDateTime(reminder.takenAt!)}',
                                    style: const TextStyle(
                                      color: Colors.green,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                              ],
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (!reminder.isTaken)
                                  IconButton(
                                    icon: const Icon(Icons.check, color: Colors.green),
                                    onPressed: () => _markReminderTaken(reminder),
                                    tooltip: 'Mark as taken',
                                  ),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () => _removeReminder(reminder),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} at ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}

// Global list to track reminders across the app
List<MedicineReminder> globalReminders = [];

void _handleNotificationResponse(NotificationResponse response) {
  try {
    final payload = response.payload;
    print('Handling notification response with payload: $payload, actionId: ${response.actionId}');
    
    if (payload != null) {
      final reminderId = int.tryParse(payload);
      if (reminderId != null) {
        final reminderIndex = globalReminders.indexWhere((r) => r.id == reminderId);
        if (reminderIndex != -1) {
          if (response.actionId == 'mark_taken') {
            // Mark the reminder as taken
            globalReminders[reminderIndex].markAsTaken();
            print('Reminder ${reminderId} marked as taken');
          } else if (response.actionId == 'snooze') {
            // Handle snooze - just mark it for now
            print('Reminder ${reminderId} snoozed for 10 minutes');
            // The snoozing will be handled when the UI refreshes
          }
        } else {
          print('Reminder with ID $reminderId not found in global list');
        }
      } else {
        print('Could not parse reminder ID from payload: $payload');
      }
    } else {
      print('Notification response has no payload');
    }
  } catch (e) {
    print('Error handling notification response: $e');
  }
}

class MedicineReminder {
  final int id;
  final String medicineName;
  final DateTime dateTime;
  bool isTaken;
  DateTime? takenAt;

  MedicineReminder({
    required this.id,
    required this.medicineName,
    required this.dateTime,
    this.isTaken = false,
    this.takenAt,
  });

  void markAsTaken() {
    isTaken = true;
    takenAt = DateTime.now();
  }
}

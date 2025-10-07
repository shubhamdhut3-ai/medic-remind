import 'package:flutter/material.dart';
import 'package:flutter_redux/flutter_redux.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../redux/app_state.dart';
import '../redux/actions.dart';
import '../models/medicine.dart';
import '../models/reminder_notification.dart';
import '../models/taken_medicine.dart';
import '../services/notification_service.dart';
import '../services/taken_medicine_service.dart';

class RemindersScreen extends StatefulWidget {
  const RemindersScreen({super.key});

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> with TickerProviderStateMixin {
  final NotificationService _notificationService = NotificationService();
  final TakenMedicineService _takenMedicineService = TakenMedicineService();
  List<ReminderNotification> _upcomingReminders = [];
  List<TakenMedicine> _takenMedicines = [];
  bool _isLoading = true;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    
    try {
      final store = StoreProvider.of<AppState>(context);
      final medicines = store.state.medicines;
      
      // Load upcoming reminders
      final reminders = await _notificationService.getUpcomingReminders(medicines);
      
      // Load taken medicines
      final takenMedicines = await _takenMedicineService.getTakenMedicines();
      
      setState(() {
        _upcomingReminders = reminders;
        _takenMedicines = takenMedicines;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading data: $e')),
        );
      }
    }
  }

  Future<void> _showTestNotification() async {
    try {
      // Check permissions first
      final hasPermission = await _notificationService.checkNotificationPermissions();
      
      if (!hasPermission) {
        if (mounted) {
          final shouldRequest = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Notification Permission'),
              content: const Text('Notifications are not enabled. Would you like to request permission?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Request Permission'),
                ),
              ],
            ),
          );
          
          if (shouldRequest == true) {
            await _notificationService.requestPermissions();
          } else {
            return;
          }
        }
      }
      
      await _notificationService.showTestNotification();
      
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



  Future<void> _markAsTaken(ReminderNotification reminder) async {
    try {
      // Show confirmation
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Mark as Taken'),
          content: Text('Mark "${reminder.medicineName}" as taken?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Mark as Taken'),
            ),
          ],
        ),
      );

      if (confirmed == true) {
        final store = StoreProvider.of<AppState>(context);
        final medicine = store.state.medicines.firstWhere(
          (m) => m.id == reminder.medicineId,
          orElse: () => Medicine(
            id: reminder.medicineId,
            name: reminder.medicineName,
            dosage: '',
            frequency: '',
            instructions: '',
            reminderTimes: [reminder.time],
            color: Colors.blue,
            createdAt: DateTime.now(),
          ),
        );

        // Mark medicine as taken using the service
        final takenMedicine = await _takenMedicineService.markMedicineAsTaken(
          medicine,
          reminder.time,
        );

        // Update Redux store
        store.dispatch(AddTakenMedicineAction(takenMedicine));

        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${reminder.medicineName} marked as taken!'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
        
        // Reload data
        _loadData();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error marking as taken: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  String _getTimeUntilReminder(DateTime reminderTime) {
    final now = DateTime.now();
    final difference = reminderTime.difference(now);
    
    if (difference.isNegative) {
      return 'Overdue';
    }
    
    final days = difference.inDays;
    final hours = difference.inHours % 24;
    final minutes = difference.inMinutes % 60;
    
    if (days > 0) {
      return '$days day${days == 1 ? '' : 's'}';
    } else if (hours > 0) {
      return '$hours hour${hours == 1 ? '' : 's'}';
    } else if (minutes > 0) {
      return '$minutes minute${minutes == 1 ? '' : 's'}';
    } else {
      return 'Now';
    }
  }

  Color _getReminderColor(DateTime reminderTime) {
    final now = DateTime.now();
    final difference = reminderTime.difference(now);
    
    if (difference.isNegative) {
      return Colors.red; // Overdue
    } else if (difference.inMinutes <= 30) {
      return Colors.orange; // Within 30 minutes
    } else if (difference.inHours <= 2) {
      return Colors.blue; // Within 2 hours
    } else {
      return Colors.green; // Future
    }
  }

  @override
  Widget build(BuildContext context) {
    return StoreConnector<AppState, List<Medicine>>(
      converter: (store) => store.state.medicines,
      builder: (context, medicines) {
        return Scaffold(
          appBar: AppBar(
            title: Text(
              'Reminders',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
              ),
            ),
            backgroundColor: Colors.transparent,
            elevation: 0,
            actions: [
              IconButton(
                icon: const Icon(Icons.notification_important),
                onPressed: _showTestNotification,
                tooltip: 'Test Notification',
              ),
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: _loadData,
              ),
            ],
            bottom: TabBar(
              controller: _tabController,
              tabs: const [
                Tab(
                  icon: Icon(Icons.schedule),
                  text: 'Upcoming',
                ),
                Tab(
                  icon: Icon(Icons.check_circle),
                  text: 'Taken',
                ),
              ],
            ),
          ),
          body: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : TabBarView(
                  controller: _tabController,
                  children: [
                    // Upcoming Reminders Tab
                    RefreshIndicator(
                      onRefresh: _loadData,
                      child: _upcomingReminders.isEmpty
                          ? _buildEmptyState('No upcoming reminders', 'Add medicines with reminder times to see them here')
                          : ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: _upcomingReminders.length,
                              itemBuilder: (context, index) {
                                final reminder = _upcomingReminders[index];
                                final medicine = medicines.firstWhere(
                                  (m) => m.id == reminder.medicineId,
                                  orElse: () => Medicine(
                                    id: '',
                                    name: reminder.medicineName,
                                    dosage: '',
                                    frequency: '',
                                    instructions: '',
                                    reminderTimes: [],
                                    color: Colors.grey,
                                    createdAt: DateTime.now(),
                                  ),
                                );
                                
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: _ReminderCard(
                                    reminder: reminder,
                                    medicine: medicine,
                                    timeUntilReminder: _getTimeUntilReminder(reminder.nextReminder),
                                    reminderColor: _getReminderColor(reminder.nextReminder),
                                    onMarkAsTaken: () => _markAsTaken(reminder),
                                  ),
                                );
                              },
                            ),
                    ),
                    // Taken Medicines Tab
                    RefreshIndicator(
                      onRefresh: _loadData,
                      child: _takenMedicines.isEmpty
                          ? _buildEmptyState('No medicines taken', 'Medicines you mark as taken will appear here')
                          : ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: _takenMedicines.length,
                              itemBuilder: (context, index) {
                                final takenMedicine = _takenMedicines[index];
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: _TakenMedicineCard(
                                    takenMedicine: takenMedicine,
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
        );
      },
    );
  }

  Widget _buildEmptyState(String title, String subtitle) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              title.contains('upcoming') ? Icons.notifications_off_outlined : Icons.check_circle_outline,
              size: 80,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: Colors.grey[500],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _ReminderCard extends StatelessWidget {
  final ReminderNotification reminder;
  final Medicine medicine;
  final String timeUntilReminder;
  final Color reminderColor;
  final VoidCallback onMarkAsTaken;

  const _ReminderCard({
    required this.reminder,
    required this.medicine,
    required this.timeUntilReminder,
    required this.reminderColor,
    required this.onMarkAsTaken,
  });

  @override
  Widget build(BuildContext context) {
    final DateFormat timeFormat = DateFormat('h:mm a');
    final DateFormat dateFormat = DateFormat('MMM d');
    
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: reminderColor.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: medicine.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      reminder.medicineName,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[800],
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: reminderColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      timeUntilReminder,
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              
              // Time and date
              Row(
                children: [
                  Icon(
                    Icons.access_time,
                    size: 16,
                    color: Colors.grey[600],
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${timeFormat.format(reminder.nextReminder)} • ${dateFormat.format(reminder.nextReminder)}',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
              
              // Dosage info if available
              if (medicine.dosage.isNotEmpty) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.medication,
                      size: 16,
                      color: Colors.grey[600],
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Dosage: ${medicine.dosage}',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ],
              
              // Instructions if available
              if (medicine.instructions.isNotEmpty) ...[
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 16,
                      color: Colors.grey[600],
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        medicine.instructions,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              
              const SizedBox(height: 12),
              
              // Action button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: onMarkAsTaken,
                  icon: const Icon(Icons.check, size: 16),
                  label: const Text('Mark as Taken'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: reminderColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TakenMedicineCard extends StatelessWidget {
  final TakenMedicine takenMedicine;

  const _TakenMedicineCard({
    required this.takenMedicine,
  });

  @override
  Widget build(BuildContext context) {
    final DateFormat timeFormat = DateFormat('h:mm a');
    final DateFormat dateFormat = DateFormat('MMM d, yyyy');
    
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.green.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: takenMedicine.medicineColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      takenMedicine.medicineName,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[800],
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.check,
                          size: 12,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Taken',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              
              // Dosage
              if (takenMedicine.dosage.isNotEmpty) ...[
                Row(
                  children: [
                    Icon(
                      Icons.medication,
                      size: 16,
                      color: Colors.grey[600],
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Dosage: ${takenMedicine.dosage}',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
              
              // Scheduled vs Actual time
              Row(
                children: [
                  Icon(
                    Icons.schedule,
                    size: 16,
                    color: Colors.grey[600],
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Scheduled: ${takenMedicine.scheduledTime}',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              
              // Taken time
              Row(
                children: [
                  Icon(
                    Icons.check_circle,
                    size: 16,
                    color: Colors.green,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Taken: ${timeFormat.format(takenMedicine.takenAt)} • ${dateFormat.format(takenMedicine.takenAt)}',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
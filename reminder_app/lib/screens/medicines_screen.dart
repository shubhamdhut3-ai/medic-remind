import 'package:flutter/material.dart';
import 'package:flutter_redux/flutter_redux.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../redux/app_state.dart';
import '../redux/actions.dart';
import '../models/medicine.dart';
import '../services/data_service.dart';
import '../services/notification_service.dart';
import '../widgets/add_medicine_modal.dart';
import '../widgets/medicine_card.dart';

class MedicinesScreen extends StatefulWidget {
  const MedicinesScreen({super.key});

  @override
  State<MedicinesScreen> createState() => _MedicinesScreenState();
}

class _MedicinesScreenState extends State<MedicinesScreen> {
  final NotificationService _notificationService = NotificationService();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMedicines();
    _requestNotificationPermissions();
  }

  Future<void> _loadMedicines() async {
    try {
      final medicines = await DataService.loadMedicines();
      if (mounted) {
        final store = StoreProvider.of<AppState>(context);
        store.dispatch(SetMedicinesAction(medicines));
        
        // Schedule notifications for all medicines
        for (final medicine in medicines) {
          await _notificationService.scheduleReminderForMedicine(medicine);
        }
        
        setState(() => _isLoading = false);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading medicines: $e')),
        );
      }
    }
  }

  Future<void> _requestNotificationPermissions() async {
    await _notificationService.initialize();
    await _notificationService.requestPermissions();
  }

  void _showAddMedicineModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AddMedicineModal(),
    ).then((_) => _loadMedicines());
  }

  Future<void> _deleteMedicine(Medicine medicine) async {
    try {
      final store = StoreProvider.of<AppState>(context);
      final updatedMedicines = store.state.medicines
          .where((m) => m.id != medicine.id)
          .toList();
      
      await DataService.saveMedicines(updatedMedicines);
      await _notificationService.cancelRemindersForMedicine(medicine.id);
      
      store.dispatch(DeleteMedicineAction(medicine.id));
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${medicine.name} deleted')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error deleting medicine: $e')),
        );
      }
    }
  }

  String _getNextReminderText(Medicine medicine) {
    if (medicine.reminderTimes.isEmpty) return 'No reminders set';
    
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    DateTime? nextReminder;
    
    for (final timeString in medicine.reminderTimes) {
      try {
        final parts = timeString.split(':');
        final hour = int.parse(parts[0]);
        final minute = int.parse(parts[1]);
        
        var reminderTime = DateTime(today.year, today.month, today.day, hour, minute);
        
        // If the reminder time has passed today, schedule for tomorrow
        if (reminderTime.isBefore(now)) {
          reminderTime = reminderTime.add(const Duration(days: 1));
        }
        
        if (nextReminder == null || reminderTime.isBefore(nextReminder)) {
          nextReminder = reminderTime;
        }
      } catch (e) {
        continue;
      }
    }
    
    if (nextReminder == null) return 'Invalid reminder time';
    
    final formatter = DateFormat('MMM d, h:mm a');
    return 'Next: ${formatter.format(nextReminder)}';
  }

  @override
  Widget build(BuildContext context) {
    return StoreConnector<AppState, List<Medicine>>(
      converter: (store) => store.state.medicines,
      builder: (context, medicines) {
        return Scaffold(
          appBar: AppBar(
            title: Text(
              'My Medicines',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
              ),
            ),
            backgroundColor: Colors.transparent,
            elevation: 0,
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: _loadMedicines,
              ),
            ],
          ),
          body: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : medicines.isEmpty
                  ? _buildEmptyState()
                  : RefreshIndicator(
                      onRefresh: _loadMedicines,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: medicines.length,
                        itemBuilder: (context, index) {
                          final medicine = medicines[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: MedicineCard(
                              medicine: medicine,
                              nextReminderText: _getNextReminderText(medicine),
                              onDelete: () => _deleteMedicine(medicine),
                            ),
                          );
                        },
                      ),
                    ),
          floatingActionButton: FloatingActionButton(
            onPressed: _showAddMedicineModal,
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.medical_services_outlined,
              size: 80,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No medicines added yet',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tap the + button to add your first medicine and set up reminders',
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: Colors.grey[500],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _showAddMedicineModal,
              icon: const Icon(Icons.add),
              label: const Text('Add Medicine'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
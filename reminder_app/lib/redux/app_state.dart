import 'package:reminder_app/models/user.dart';
import 'package:reminder_app/models/medicine.dart';
import 'package:reminder_app/models/reminder_notification.dart';
import 'package:reminder_app/models/taken_medicine.dart';

class AppState {
  final User? user;
  final bool isLoading;
  final String? error;
  final List<Medicine> medicines;
  final List<ReminderNotification> reminders;
  final List<TakenMedicine> takenMedicines;
  final bool isAuthenticated;
  final String? pendingNotificationMedicineId;

  AppState({
    this.user,
    this.isLoading = false,
    this.error,
    this.medicines = const [],
    this.reminders = const [],
    this.takenMedicines = const [],
    this.isAuthenticated = false,
    this.pendingNotificationMedicineId,
  });

  AppState copyWith({
    User? user,
    bool? isLoading,
    String? error,
    List<Medicine>? medicines,
    List<ReminderNotification>? reminders,
    List<TakenMedicine>? takenMedicines,
    bool? isAuthenticated,
    String? pendingNotificationMedicineId,
  }) {
    return AppState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      medicines: medicines ?? this.medicines,
      reminders: reminders ?? this.reminders,
      takenMedicines: takenMedicines ?? this.takenMedicines,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      pendingNotificationMedicineId: pendingNotificationMedicineId,
    );
  }
}
import 'package:reminder_app/models/user.dart';
import 'package:reminder_app/models/medicine.dart';
import 'package:reminder_app/models/reminder_notification.dart';

class AppState {
  final User? user;
  final bool isLoading;
  final String? error;
  final List<Medicine> medicines;
  final List<ReminderNotification> reminders;
  final bool isAuthenticated;

  AppState({
    this.user,
    this.isLoading = false,
    this.error,
    this.medicines = const [],
    this.reminders = const [],
    this.isAuthenticated = false,
  });

  AppState copyWith({
    User? user,
    bool? isLoading,
    String? error,
    List<Medicine>? medicines,
    List<ReminderNotification>? reminders,
    bool? isAuthenticated,
  }) {
    return AppState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      medicines: medicines ?? this.medicines,
      reminders: reminders ?? this.reminders,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
    );
  }
}
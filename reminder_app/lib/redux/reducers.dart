import 'package:redux/redux.dart';
import 'package:reminder_app/redux/app_state.dart';
import 'package:reminder_app/redux/actions.dart';
import 'package:reminder_app/models/medicine.dart';
import 'package:reminder_app/models/reminder_notification.dart';
import 'package:reminder_app/models/taken_medicine.dart';

AppState appReducer(AppState state, action) {
  return AppState(
    user: userReducer(state.user, action),
    isLoading: loadingReducer(state.isLoading, action),
    error: errorReducer(state.error, action),
    medicines: medicinesReducer(state.medicines, action),
    reminders: remindersReducer(state.reminders, action),
    takenMedicines: takenMedicinesReducer(state.takenMedicines, action),
    isAuthenticated: authReducer(state.isAuthenticated, action),
    pendingNotificationMedicineId: pendingNotificationReducer(state.pendingNotificationMedicineId, action),
  );
}

final userReducer = combineReducers([
  TypedReducer<dynamic, LoginUserAction>(_loginUser),
  TypedReducer<dynamic, LogoutUserAction>(_logoutUser),
]);

final loadingReducer = combineReducers<bool>([
  TypedReducer<bool, SetLoadingAction>(_setLoading),
]);

final errorReducer = combineReducers<String?>([
  TypedReducer<String?, SetErrorAction>(_setError),
]);

final medicinesReducer = combineReducers<List<Medicine>>([
  TypedReducer<List<Medicine>, AddMedicineAction>(_addMedicine),
  TypedReducer<List<Medicine>, UpdateMedicineAction>(_updateMedicine),
  TypedReducer<List<Medicine>, DeleteMedicineAction>(_deleteMedicine),
  TypedReducer<List<Medicine>, SetMedicinesAction>(_setMedicines),
]);

final remindersReducer = combineReducers<List<ReminderNotification>>([
  TypedReducer<List<ReminderNotification>, AddReminderAction>(_addReminder),
  TypedReducer<List<ReminderNotification>, UpdateReminderAction>(_updateReminder),
  TypedReducer<List<ReminderNotification>, DeleteReminderAction>(_deleteReminder),
  TypedReducer<List<ReminderNotification>, SetRemindersAction>(_setReminders),
]);

final takenMedicinesReducer = combineReducers<List<TakenMedicine>>([
  TypedReducer<List<TakenMedicine>, AddTakenMedicineAction>(_addTakenMedicine),
  TypedReducer<List<TakenMedicine>, SetTakenMedicinesAction>(_setTakenMedicines),
]);

final pendingNotificationReducer = combineReducers<String?>([
  TypedReducer<String?, SetPendingNotificationAction>(_setPendingNotification),
]);

final authReducer = combineReducers<bool>([
  TypedReducer<bool, LoginUserAction>(_setAuthenticated),
  TypedReducer<bool, LogoutUserAction>(_setUnauthenticated),
]);

// User Reducers
dynamic _loginUser(dynamic user, LoginUserAction action) {
  return action.user;
}

dynamic _logoutUser(dynamic user, LogoutUserAction action) {
  return null;
}

// Loading Reducer
bool _setLoading(bool isLoading, SetLoadingAction action) {
  return action.isLoading;
}

// Error Reducer
String? _setError(String? error, SetErrorAction action) {
  return action.error;
}

// Medicine Reducers
List<Medicine> _addMedicine(List<Medicine> medicines, AddMedicineAction action) {
  return [...medicines, action.medicine];
}

List<Medicine> _updateMedicine(List<Medicine> medicines, UpdateMedicineAction action) {
  return medicines.map((medicine) {
    return medicine.id == action.medicine.id ? action.medicine : medicine;
  }).toList();
}

List<Medicine> _deleteMedicine(List<Medicine> medicines, DeleteMedicineAction action) {
  return medicines.where((medicine) => medicine.id != action.medicineId).toList();
}

List<Medicine> _setMedicines(List<Medicine> medicines, SetMedicinesAction action) {
  return action.medicines;
}

// Reminder Reducers
List<ReminderNotification> _addReminder(List<ReminderNotification> reminders, AddReminderAction action) {
  return [...reminders, action.reminder];
}

List<ReminderNotification> _updateReminder(List<ReminderNotification> reminders, UpdateReminderAction action) {
  return reminders.map((reminder) {
    return reminder.id == action.reminder.id ? action.reminder : reminder;
  }).toList();
}

List<ReminderNotification> _deleteReminder(List<ReminderNotification> reminders, DeleteReminderAction action) {
  return reminders.where((reminder) => reminder.id != action.reminderId).toList();
}

List<ReminderNotification> _setReminders(List<ReminderNotification> reminders, SetRemindersAction action) {
  return action.reminders;
}

// Taken Medicine Reducers
List<TakenMedicine> _addTakenMedicine(List<TakenMedicine> takenMedicines, AddTakenMedicineAction action) {
  return [...takenMedicines, action.takenMedicine];
}

List<TakenMedicine> _setTakenMedicines(List<TakenMedicine> takenMedicines, SetTakenMedicinesAction action) {
  return action.takenMedicines;
}

// Notification Reducers
String? _setPendingNotification(String? pendingId, SetPendingNotificationAction action) {
  return action.medicineId;
}

// Auth Reducers
bool _setAuthenticated(bool isAuthenticated, LoginUserAction action) {
  return true;
}

bool _setUnauthenticated(bool isAuthenticated, LogoutUserAction action) {
  return false;
}
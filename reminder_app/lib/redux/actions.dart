import 'package:reminder_app/models/user.dart';
import 'package:reminder_app/models/medicine.dart';
import 'package:reminder_app/models/reminder_notification.dart';

// Auth Actions
class LoginUserAction {
  final User user;
  LoginUserAction(this.user);
}

class LogoutUserAction {}

class SetLoadingAction {
  final bool isLoading;
  SetLoadingAction(this.isLoading);
}

class SetErrorAction {
  final String? error;
  SetErrorAction(this.error);
}

// Medicine Actions
class AddMedicineAction {
  final Medicine medicine;
  AddMedicineAction(this.medicine);
}

class UpdateMedicineAction {
  final Medicine medicine;
  UpdateMedicineAction(this.medicine);
}

class DeleteMedicineAction {
  final String medicineId;
  DeleteMedicineAction(this.medicineId);
}

class SetMedicinesAction {
  final List<Medicine> medicines;
  SetMedicinesAction(this.medicines);
}

// Reminder Actions
class AddReminderAction {
  final ReminderNotification reminder;
  AddReminderAction(this.reminder);
}

class UpdateReminderAction {
  final ReminderNotification reminder;
  UpdateReminderAction(this.reminder);
}

class DeleteReminderAction {
  final String reminderId;
  DeleteReminderAction(this.reminderId);
}

class SetRemindersAction {
  final List<ReminderNotification> reminders;
  SetRemindersAction(this.reminders);
}
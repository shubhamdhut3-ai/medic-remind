import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/medicine.dart';
import '../models/reminder_notification.dart';
import '../models/taken_medicine.dart';

class DataService {
  static const String _medicinesKey = 'medicines';
  static const String _remindersKey = 'reminders';
  static const String _takenMedicinesKey = 'taken_medicines';

  static Future<List<Medicine>> loadMedicines() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final medicinesJson = prefs.getString(_medicinesKey);
      
      if (medicinesJson != null) {
        final List<dynamic> medicinesList = json.decode(medicinesJson);
        return medicinesList.map((json) => Medicine.fromJson(json)).toList();
      }
      
      // Return sample data if no medicines are saved
      return _getSampleMedicines();
    } catch (e) {
      print('Error loading medicines: $e');
      return _getSampleMedicines();
    }
  }

  static Future<void> saveMedicines(List<Medicine> medicines) async {
    try {
      print('DataService: Getting SharedPreferences instance...');
      final prefs = await SharedPreferences.getInstance();
      
      print('DataService: Converting ${medicines.length} medicines to JSON...');
      final medicinesJson = json.encode(medicines.map((m) {
        print('DataService: Converting medicine: ${m.name}');
        return m.toJson();
      }).toList());
      
      print('DataService: Saving to SharedPreferences...');
      await prefs.setString(_medicinesKey, medicinesJson);
      print('DataService: Successfully saved medicines');
    } catch (e, stackTrace) {
      print('Error saving medicines: $e');
      print('Stack trace: $stackTrace');
      rethrow; // Re-throw the error so it can be caught by the calling function
    }
  }

  static Future<List<ReminderNotification>> loadReminders() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final remindersJson = prefs.getString(_remindersKey);
      
      if (remindersJson != null) {
        final List<dynamic> remindersList = json.decode(remindersJson);
        return remindersList.map((json) => ReminderNotification.fromJson(json)).toList();
      }
    } catch (e) {
      print('Error loading reminders: $e');
    }
    return [];
  }

  static Future<void> saveReminders(List<ReminderNotification> reminders) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final remindersJson = json.encode(reminders.map((r) => r.toJson()).toList());
      await prefs.setString(_remindersKey, remindersJson);
    } catch (e) {
      print('Error saving reminders: $e');
    }
  }

  static Future<List<TakenMedicine>> loadTakenMedicines() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final takenMedicinesJson = prefs.getString(_takenMedicinesKey);
      
      if (takenMedicinesJson != null) {
        final List<dynamic> takenMedicinesList = json.decode(takenMedicinesJson);
        return takenMedicinesList.map((json) => TakenMedicine.fromJson(json)).toList();
      }
    } catch (e) {
      print('Error loading taken medicines: $e');
    }
    return [];
  }

  static Future<void> saveTakenMedicines(List<TakenMedicine> takenMedicines) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final takenMedicinesJson = json.encode(takenMedicines.map((t) => t.toJson()).toList());
      await prefs.setString(_takenMedicinesKey, takenMedicinesJson);
    } catch (e) {
      print('Error saving taken medicines: $e');
      rethrow;
    }
  }

  static List<Medicine> _getSampleMedicines() {
    final DateTime now = DateTime.now();
    return [
      Medicine(
        id: 'med_1',
        name: 'Vitamin D',
        dosage: '1000 IU',
        frequency: 'Once daily',
        instructions: 'Take with food in the morning',
        reminderTimes: ['09:00'],
        color: Colors.orange,
        createdAt: now.subtract(const Duration(days: 7)),
      ),
      Medicine(
        id: 'med_2',
        name: 'Omega-3',
        dosage: '1000mg',
        frequency: 'Twice daily',
        instructions: 'Take with meals',
        reminderTimes: ['08:00', '20:00'],
        color: Colors.blue,
        createdAt: now.subtract(const Duration(days: 5)),
      ),
      Medicine(
        id: 'med_3',
        name: 'Multivitamin',
        dosage: '1 tablet',
        frequency: 'Once daily',
        instructions: 'Take with breakfast',
        reminderTimes: ['08:30'],
        color: Colors.green,
        createdAt: now.subtract(const Duration(days: 3)),
      ),
    ];
  }
}
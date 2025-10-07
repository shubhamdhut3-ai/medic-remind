import '../models/medicine.dart';
import '../models/taken_medicine.dart';
import 'data_service.dart';

class TakenMedicineService {
  static final TakenMedicineService _instance = TakenMedicineService._internal();
  factory TakenMedicineService() => _instance;
  TakenMedicineService._internal();

  Future<TakenMedicine> markMedicineAsTaken(
    Medicine medicine,
    String scheduledTime,
  ) async {
    try {
      final takenMedicine = TakenMedicine(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        medicineId: medicine.id,
        medicineName: medicine.name,
        dosage: medicine.dosage,
        takenAt: DateTime.now(),
        scheduledTime: scheduledTime,
        medicineColor: medicine.color,
      );

      // Load existing taken medicines
      final existingTakenMedicines = await DataService.loadTakenMedicines();
      
      // Add new taken medicine
      final updatedTakenMedicines = [...existingTakenMedicines, takenMedicine];
      
      // Save updated list
      await DataService.saveTakenMedicines(updatedTakenMedicines);
      
      return takenMedicine;
    } catch (e) {
      print('Error marking medicine as taken: $e');
      rethrow;
    }
  }

  Future<List<TakenMedicine>> getTakenMedicines() async {
    try {
      final takenMedicines = await DataService.loadTakenMedicines();
      
      // Sort by taken date (most recent first)
      takenMedicines.sort((a, b) => b.takenAt.compareTo(a.takenAt));
      
      return takenMedicines;
    } catch (e) {
      print('Error loading taken medicines: $e');
      return [];
    }
  }

  Future<List<TakenMedicine>> getTakenMedicinesToday() async {
    try {
      final allTakenMedicines = await getTakenMedicines();
      final today = DateTime.now();
      
      return allTakenMedicines.where((takenMedicine) {
        final takenDate = takenMedicine.takenAt;
        return takenDate.year == today.year &&
               takenDate.month == today.month &&
               takenDate.day == today.day;
      }).toList();
    } catch (e) {
      print('Error loading today\'s taken medicines: $e');
      return [];
    }
  }

  Future<List<TakenMedicine>> getTakenMedicinesForPeriod({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final allTakenMedicines = await getTakenMedicines();
      
      return allTakenMedicines.where((takenMedicine) {
        final takenDate = takenMedicine.takenAt;
        return takenDate.isAfter(startDate.subtract(const Duration(days: 1))) &&
               takenDate.isBefore(endDate.add(const Duration(days: 1)));
      }).toList();
    } catch (e) {
      print('Error loading taken medicines for period: $e');
      return [];
    }
  }

  Future<bool> wasMedicineTakenAt(String medicineId, String scheduledTime) async {
    try {
      final todayTakenMedicines = await getTakenMedicinesToday();
      
      return todayTakenMedicines.any((takenMedicine) =>
        takenMedicine.medicineId == medicineId &&
        takenMedicine.scheduledTime == scheduledTime
      );
    } catch (e) {
      print('Error checking if medicine was taken: $e');
      return false;
    }
  }
}
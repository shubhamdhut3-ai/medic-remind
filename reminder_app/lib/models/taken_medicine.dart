import 'package:flutter/material.dart';

class TakenMedicine {
  final String id;
  final String medicineId;
  final String medicineName;
  final String dosage;
  final DateTime takenAt;
  final String scheduledTime;
  final Color medicineColor;

  TakenMedicine({
    required this.id,
    required this.medicineId,
    required this.medicineName,
    required this.dosage,
    required this.takenAt,
    required this.scheduledTime,
    required this.medicineColor,
  });

  TakenMedicine copyWith({
    String? id,
    String? medicineId,
    String? medicineName,
    String? dosage,
    DateTime? takenAt,
    String? scheduledTime,
    Color? medicineColor,
  }) {
    return TakenMedicine(
      id: id ?? this.id,
      medicineId: medicineId ?? this.medicineId,
      medicineName: medicineName ?? this.medicineName,
      dosage: dosage ?? this.dosage,
      takenAt: takenAt ?? this.takenAt,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      medicineColor: medicineColor ?? this.medicineColor,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'medicineId': medicineId,
      'medicineName': medicineName,
      'dosage': dosage,
      'takenAt': takenAt.millisecondsSinceEpoch,
      'scheduledTime': scheduledTime,
      'medicineColor': medicineColor.value,
    };
  }

  factory TakenMedicine.fromJson(Map<String, dynamic> json) {
    return TakenMedicine(
      id: json['id'],
      medicineId: json['medicineId'],
      medicineName: json['medicineName'],
      dosage: json['dosage'],
      takenAt: DateTime.fromMillisecondsSinceEpoch(json['takenAt']),
      scheduledTime: json['scheduledTime'],
      medicineColor: Color(json['medicineColor'] ?? Colors.blue.value),
    );
  }
}
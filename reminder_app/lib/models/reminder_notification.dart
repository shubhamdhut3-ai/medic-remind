class ReminderNotification {
  final String id;
  final String medicineId;
  final String medicineName;
  final String time;
  final bool isEnabled;
  final DateTime nextReminder;

  ReminderNotification({
    required this.id,
    required this.medicineId,
    required this.medicineName,
    required this.time,
    this.isEnabled = true,
    required this.nextReminder,
  });

  ReminderNotification copyWith({
    String? id,
    String? medicineId,
    String? medicineName,
    String? time,
    bool? isEnabled,
    DateTime? nextReminder,
  }) {
    return ReminderNotification(
      id: id ?? this.id,
      medicineId: medicineId ?? this.medicineId,
      medicineName: medicineName ?? this.medicineName,
      time: time ?? this.time,
      isEnabled: isEnabled ?? this.isEnabled,
      nextReminder: nextReminder ?? this.nextReminder,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'medicineId': medicineId,
      'medicineName': medicineName,
      'time': time,
      'isEnabled': isEnabled,
      'nextReminder': nextReminder.millisecondsSinceEpoch,
    };
  }

  factory ReminderNotification.fromJson(Map<String, dynamic> json) {
    return ReminderNotification(
      id: json['id'],
      medicineId: json['medicineId'],
      medicineName: json['medicineName'],
      time: json['time'],
      isEnabled: json['isEnabled'] ?? true,
      nextReminder: DateTime.fromMillisecondsSinceEpoch(json['nextReminder'] ?? 0),
    );
  }
}
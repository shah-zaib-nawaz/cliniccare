import 'package:cloud_firestore/cloud_firestore.dart';

class AppointmentModel {
  final String appointmentId;
  final String patientId;
  final String doctorId;
  final DateTime appointmentDate;
  final String startTime;
  final String endTime;
  final String reason;
  final String status;
  final double consultationFee;
  final DateTime createdAt;

  const AppointmentModel({
    required this.appointmentId,
    required this.patientId,
    required this.doctorId,
    required this.appointmentDate,
    required this.startTime,
    required this.endTime,
    required this.reason,
    required this.status,
    required this.consultationFee,
    required this.createdAt,
  });

  factory AppointmentModel.fromMap(Map<String, dynamic> map, String id) {
    return AppointmentModel(
      appointmentId: map['appointmentId'] as String? ?? id,
      patientId: map['patientId'] as String? ?? '',
      doctorId: map['doctorId'] as String? ?? '',
      appointmentDate: _parseDate(map['appointmentDate']),
      startTime: map['startTime'] as String? ?? '09:00',
      endTime: map['endTime'] as String? ?? '09:30',
      reason: map['reason'] as String? ?? '',
      status: map['status'] as String? ?? 'Pending',
      consultationFee: (map['consultationFee'] as num?)?.toDouble() ?? 0.0,
      createdAt: _parseDate(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'appointmentId': appointmentId,
      'patientId': patientId,
      'doctorId': doctorId,
      'appointmentDate': Timestamp.fromDate(appointmentDate),
      'startTime': startTime,
      'endTime': endTime,
      'reason': reason,
      'status': status,
      'consultationFee': consultationFee,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  AppointmentModel copyWith({
    DateTime? appointmentDate,
    String? startTime,
    String? endTime,
    String? reason,
    String? status,
    double? consultationFee,
  }) {
    return AppointmentModel(
      appointmentId: appointmentId,
      patientId: patientId,
      doctorId: doctorId,
      appointmentDate: appointmentDate ?? this.appointmentDate,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      reason: reason ?? this.reason,
      status: status ?? this.status,
      consultationFee: consultationFee ?? this.consultationFee,
      createdAt: createdAt,
    );
  }

  static DateTime _parseDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    return DateTime.now();
  }
}

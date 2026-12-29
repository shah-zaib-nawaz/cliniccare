import 'package:cloud_firestore/cloud_firestore.dart';

class VisitModel {
  final String visitId;
  final String appointmentId;
  final String patientId;
  final String doctorId;
  final String complaint;
  final String symptoms;
  final String diagnosis;
  final String treatmentNotes;
  final DateTime? followUpDate;
  final String? remarks;
  final DateTime createdAt;

  const VisitModel({
    required this.visitId,
    required this.appointmentId,
    required this.patientId,
    required this.doctorId,
    required this.complaint,
    required this.symptoms,
    required this.diagnosis,
    required this.treatmentNotes,
    this.followUpDate,
    this.remarks,
    required this.createdAt,
  });

  factory VisitModel.fromMap(Map<String, dynamic> map, String id) {
    return VisitModel(
      visitId: map['visitId'] as String? ?? id,
      appointmentId: map['appointmentId'] as String? ?? '',
      patientId: map['patientId'] as String? ?? '',
      doctorId: map['doctorId'] as String? ?? '',
      complaint: map['complaint'] as String? ?? '',
      symptoms: map['symptoms'] as String? ?? '',
      diagnosis: map['diagnosis'] as String? ?? '',
      treatmentNotes: map['treatmentNotes'] as String? ?? '',
      followUpDate: _parseNullableDate(map['followUpDate']),
      remarks: map['remarks'] as String?,
      createdAt: _parseDate(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'visitId': visitId,
      'appointmentId': appointmentId,
      'patientId': patientId,
      'doctorId': doctorId,
      'complaint': complaint,
      'symptoms': symptoms,
      'diagnosis': diagnosis,
      'treatmentNotes': treatmentNotes,
      'followUpDate':
          followUpDate != null ? Timestamp.fromDate(followUpDate!) : null,
      'remarks': remarks,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  static DateTime _parseDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return DateTime.now();
  }

  static DateTime? _parseNullableDate(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }
}

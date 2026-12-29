import 'package:cloud_firestore/cloud_firestore.dart';

class PatientModel {
  final String patientId;
  final String fullName;
  final DateTime dateOfBirth;
  final String gender;
  final String phone;
  final String? email;
  final String address;
  final String? bloodGroup;
  final String? emergencyContact;
  final DateTime createdAt;

  const PatientModel({
    required this.patientId,
    required this.fullName,
    required this.dateOfBirth,
    required this.gender,
    required this.phone,
    this.email,
    required this.address,
    this.bloodGroup,
    this.emergencyContact,
    required this.createdAt,
  });

  factory PatientModel.fromMap(Map<String, dynamic> map, String id) {
    return PatientModel(
      patientId: map['patientId'] as String? ?? id,
      fullName: map['fullName'] as String? ?? '',
      dateOfBirth: _parseDate(map['dateOfBirth']),
      gender: map['gender'] as String? ?? 'Male',
      phone: map['phone'] as String? ?? '',
      email: map['email'] as String?,
      address: map['address'] as String? ?? '',
      bloodGroup: map['bloodGroup'] as String?,
      emergencyContact: map['emergencyContact'] as String?,
      createdAt: _parseDate(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'patientId': patientId,
      'fullName': fullName,
      'dateOfBirth': Timestamp.fromDate(dateOfBirth),
      'gender': gender,
      'phone': phone,
      'email': email,
      'address': address,
      'bloodGroup': bloodGroup,
      'emergencyContact': emergencyContact,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  PatientModel copyWith({
    String? fullName,
    DateTime? dateOfBirth,
    String? gender,
    String? phone,
    String? email,
    String? address,
    String? bloodGroup,
    String? emergencyContact,
  }) {
    return PatientModel(
      patientId: patientId,
      fullName: fullName ?? this.fullName,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      address: address ?? this.address,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      emergencyContact: emergencyContact ?? this.emergencyContact,
      createdAt: createdAt,
    );
  }

  static DateTime _parseDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value) ?? DateTime(1995, 1, 1);
    return DateTime(1995, 1, 1);
  }
}

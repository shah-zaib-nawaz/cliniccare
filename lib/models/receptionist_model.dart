import 'package:cloud_firestore/cloud_firestore.dart';

class ReceptionistModel {
  final String receptionistId;
  final String userId;
  final String fullName;
  final String email;
  final String phone;
  final bool isActive;
  final DateTime createdAt;

  const ReceptionistModel({
    required this.receptionistId,
    required this.userId,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.isActive,
    required this.createdAt,
  });

  factory ReceptionistModel.fromMap(Map<String, dynamic> map, String id) {
    return ReceptionistModel(
      receptionistId: map['receptionistId'] as String? ?? id,
      userId: map['userId'] as String? ?? '',
      fullName: map['fullName'] as String? ?? '',
      email: map['email'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      isActive: map['isActive'] as bool? ?? true,
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'receptionistId': receptionistId,
      'userId': userId,
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  ReceptionistModel copyWith({
    String? fullName,
    String? email,
    String? phone,
    bool? isActive,
  }) {
    return ReceptionistModel(
      receptionistId: receptionistId,
      userId: userId,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt,
    );
  }
}

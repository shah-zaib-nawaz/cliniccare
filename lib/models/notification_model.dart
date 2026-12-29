import 'package:cloud_firestore/cloud_firestore.dart';

class AppNotificationModel {
  final String notificationId;
  final String userId;
  final String title;
  final String message;
  final bool isRead;
  final DateTime createdAt;

  const AppNotificationModel({
    required this.notificationId,
    required this.userId,
    required this.title,
    required this.message,
    required this.isRead,
    required this.createdAt,
  });

  factory AppNotificationModel.fromMap(Map<String, dynamic> map, String id) {
    return AppNotificationModel(
      notificationId: map['notificationId'] as String? ?? id,
      userId: map['userId'] as String? ?? '',
      title: map['title'] as String? ?? '',
      message: map['message'] as String? ?? '',
      isRead: map['isRead'] as bool? ?? false,
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'notificationId': notificationId,
      'userId': userId,
      'title': title,
      'message': message,
      'isRead': isRead,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}

class ClinicSettingsModel {
  final String clinicName;
  final String address;
  final String phone;
  final String email;
  final String openingHours;
  final int defaultSlotDuration;

  const ClinicSettingsModel({
    required this.clinicName,
    required this.address,
    required this.phone,
    required this.email,
    required this.openingHours,
    required this.defaultSlotDuration,
  });

  factory ClinicSettingsModel.defaults() => const ClinicSettingsModel(
        clinicName: 'ClinicCare Medical Center',
        address: '120 Healthcare Avenue, Suite 200',
        phone: '+1 (555) 234-5678',
        email: 'contact@cliniccare.example',
        openingHours: 'Mon - Sat: 09:00 AM - 06:00 PM',
        defaultSlotDuration: 30,
      );

  factory ClinicSettingsModel.fromMap(Map<String, dynamic> map) {
    return ClinicSettingsModel(
      clinicName: map['clinicName'] as String? ?? 'ClinicCare Medical Center',
      address: map['address'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      email: map['email'] as String? ?? '',
      openingHours: map['openingHours'] as String? ?? '',
      defaultSlotDuration: (map['defaultSlotDuration'] as num?)?.toInt() ?? 30,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'clinicName': clinicName,
      'address': address,
      'phone': phone,
      'email': email,
      'openingHours': openingHours,
      'defaultSlotDuration': defaultSlotDuration,
    };
  }
}

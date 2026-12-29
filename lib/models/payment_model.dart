import 'package:cloud_firestore/cloud_firestore.dart';

class PaymentModel {
  final String paymentId;
  final String patientId;
  final String appointmentId;
  final String doctorId;
  final double amount;
  final double discount;
  final String paymentMethod;
  final String paymentStatus;
  final DateTime paymentDate;

  const PaymentModel({
    required this.paymentId,
    required this.patientId,
    required this.appointmentId,
    required this.doctorId,
    required this.amount,
    required this.discount,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.paymentDate,
  });

  double get totalAmount => (amount - discount).clamp(0, double.infinity);

  factory PaymentModel.fromMap(Map<String, dynamic> map, String id) {
    return PaymentModel(
      paymentId: map['paymentId'] as String? ?? id,
      patientId: map['patientId'] as String? ?? '',
      appointmentId: map['appointmentId'] as String? ?? '',
      doctorId: map['doctorId'] as String? ?? '',
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      discount: (map['discount'] as num?)?.toDouble() ?? 0.0,
      paymentMethod: map['paymentMethod'] as String? ?? 'Cash',
      paymentStatus: map['paymentStatus'] as String? ?? 'Paid',
      paymentDate: map['paymentDate'] is Timestamp
          ? (map['paymentDate'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'paymentId': paymentId,
      'patientId': patientId,
      'appointmentId': appointmentId,
      'doctorId': doctorId,
      'amount': amount,
      'discount': discount,
      'paymentMethod': paymentMethod,
      'paymentStatus': paymentStatus,
      'paymentDate': Timestamp.fromDate(paymentDate),
    };
  }

  PaymentModel copyWith({
    double? amount,
    double? discount,
    String? paymentMethod,
    String? paymentStatus,
  }) {
    return PaymentModel(
      paymentId: paymentId,
      patientId: patientId,
      appointmentId: appointmentId,
      doctorId: doctorId,
      amount: amount ?? this.amount,
      discount: discount ?? this.discount,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      paymentDate: paymentDate,
    );
  }
}

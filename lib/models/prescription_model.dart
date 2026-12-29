import 'package:cloud_firestore/cloud_firestore.dart';

class MedicineItem {
  final String name;
  final String dosage;
  final String frequency;
  final String duration;

  const MedicineItem({
    required this.name,
    required this.dosage,
    required this.frequency,
    required this.duration,
  });

  factory MedicineItem.fromMap(Map<String, dynamic> map) {
    return MedicineItem(
      name: map['name'] as String? ?? '',
      dosage: map['dosage'] as String? ?? '',
      frequency: map['frequency'] as String? ?? '',
      duration: map['duration'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'dosage': dosage,
      'frequency': frequency,
      'duration': duration,
    };
  }
}

class PrescriptionModel {
  final String prescriptionId;
  final String visitId;
  final String patientId;
  final String doctorId;
  final List<MedicineItem> medicines;
  final String instructions;
  final DateTime createdAt;

  const PrescriptionModel({
    required this.prescriptionId,
    required this.visitId,
    required this.patientId,
    required this.doctorId,
    required this.medicines,
    required this.instructions,
    required this.createdAt,
  });

  factory PrescriptionModel.fromMap(Map<String, dynamic> map, String id) {
    final rawMeds = map['medicines'] as List<dynamic>? ?? [];
    return PrescriptionModel(
      prescriptionId: map['prescriptionId'] as String? ?? id,
      visitId: map['visitId'] as String? ?? '',
      patientId: map['patientId'] as String? ?? '',
      doctorId: map['doctorId'] as String? ?? '',
      medicines: rawMeds
          .map((e) => MedicineItem.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList(),
      instructions: map['instructions'] as String? ?? '',
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'prescriptionId': prescriptionId,
      'visitId': visitId,
      'patientId': patientId,
      'doctorId': doctorId,
      'medicines': medicines.map((e) => e.toMap()).toList(),
      'instructions': instructions,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  PrescriptionModel copyWith({
    List<MedicineItem>? medicines,
    String? instructions,
  }) {
    return PrescriptionModel(
      prescriptionId: prescriptionId,
      visitId: visitId,
      patientId: patientId,
      doctorId: doctorId,
      medicines: medicines ?? this.medicines,
      instructions: instructions ?? this.instructions,
      createdAt: createdAt,
    );
  }
}

import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/constants/app_constants.dart';
import '../core/services/demo_store.dart';
import '../firebase_options.dart';
import '../models/prescription_model.dart';

class PrescriptionService {
  final bool _useDemo = !DefaultFirebaseOptions.isConfigured;
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  Future<List<PrescriptionModel>> fetchPrescriptions({
    String? patientId,
    String? doctorId,
  }) async {
    if (_useDemo) {
      var list = List<PrescriptionModel>.of(DemoStore.instance.prescriptions);
      if (patientId != null) {
        list = list.where((p) => p.patientId == patientId).toList();
      }
      if (doctorId != null) {
        list = list.where((p) => p.doctorId == doctorId).toList();
      }
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    }

    Query<Map<String, dynamic>> query =
        _db.collection(ClinicCollections.prescriptions);
    if (patientId != null) {
      query = query.where('patientId', isEqualTo: patientId);
    } else if (doctorId != null) {
      query = query.where('doctorId', isEqualTo: doctorId);
    }
    final snapshot = await query.get();
    final list = snapshot.docs
        .map((d) => PrescriptionModel.fromMap(d.data(), d.id))
        .toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  Future<PrescriptionModel> createPrescription(
      PrescriptionModel prescription) async {
    if (_useDemo) {
      DemoStore.instance.prescriptions.insert(0, prescription);
      return prescription;
    }
    await _db
        .collection(ClinicCollections.prescriptions)
        .doc(prescription.prescriptionId)
        .set(prescription.toMap());
    return prescription;
  }

  Future<void> updatePrescription(PrescriptionModel prescription) async {
    if (_useDemo) {
      final idx = DemoStore.instance.prescriptions
          .indexWhere((p) => p.prescriptionId == prescription.prescriptionId);
      if (idx != -1) DemoStore.instance.prescriptions[idx] = prescription;
      return;
    }
    await _db
        .collection(ClinicCollections.prescriptions)
        .doc(prescription.prescriptionId)
        .update(prescription.toMap());
  }
}
